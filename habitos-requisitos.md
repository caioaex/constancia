# Constância: app de hábitos em Flutter

> Projeto de estudo. Objetivo: dominar **estado local, persistência offline, notificações locais e testes** em Flutter.
> Sem backend: tudo roda e fica salvo no aparelho.

---

## 1. Visão do produto

O usuário cadastra hábitos que quer manter (ex.: "Ler 10 páginas", "Beber água", "Estudar Flutter"), marca na tela do dia o que fez e acompanha a **sequência (streak)** e o **histórico** de cada hábito.

**Público:** a pessoa que usa o próprio celular. Um usuário, sem login.

**Fora do escopo do MVP:** login, sincronização em nuvem, compartilhamento, hábitos com meta numérica (ex.: "2 litros"), widget de tela inicial. Esses itens ficam no backlog (seção 9).

---

## 2. Glossário

| Termo | Significado |
|---|---|
| **Hábito** | Algo que o usuário quer repetir, com nome, ícone, cor, frequência e lembrete opcional |
| **Frequência** | Em quais dias o hábito é esperado: *todos os dias* ou *dias específicos da semana* |
| **Dia agendado** | Dia em que, pela frequência, o hábito deveria ser feito |
| **Check-in** | Registro de que o hábito foi feito em uma data |
| **Streak atual** | Quantidade de dias agendados consecutivos com check-in, contando para trás a partir de hoje |
| **Melhor streak** | Maior streak já alcançado pelo hábito |
| **Taxa de conclusão** | Check-ins ÷ dias agendados, num período |
| **Arquivar** | Tirar o hábito da tela do dia sem apagar o histórico |

---

## 3. Regras de negócio

### 3.1 Hábito
- **RN01:** o nome é obrigatório, tem de 1 a 40 caracteres e não aceita só espaços (fazer *trim* antes de validar).
- **RN02:** não pode haver dois hábitos **ativos** com o mesmo nome, sem diferenciar maiúsculas de minúsculas e ignorando espaços nas pontas.
- **RN03:** ícone e cor são obrigatórios e vêm com um padrão pré-selecionado. Paleta fixa com 8 cores e lista fixa de cerca de 20 ícones.
- **RN04:** a frequência é **Todos os dias** ou **Dias específicos**, e nesse caso pelo menos 1 dia da semana precisa estar marcado.
- **RN05:** a data de criação é gravada automaticamente. Dias anteriores à criação **nunca** contam como dia agendado.
- **RN06:** hábitos aparecem por ordem manual (arrastar para reordenar). Hábito novo entra no fim da lista.

### 3.2 Check-in
- **RN07:** um hábito tem no máximo **1 check-in por data**.
- **RN08:** só é possível marcar ou desmarcar **hoje e ontem**. Datas mais antigas ficam só para leitura, para o histórico ser confiável.
- **RN09:** não é possível marcar data futura.
- **RN10:** é possível marcar check-in num dia **não agendado** (fez um extra). Ele aparece no histórico, mas **não conta e não quebra** o streak.
- **RN11:** marcar e desmarcar funcionam como toggle. Desmarcar apaga o registro.
- **RN12:** hábito arquivado não aceita check-in.

### 3.3 Streak (o coração do app; deve ter testes unitários)
- **RN13:** o streak atual conta os **dias agendados consecutivos com check-in**, voltando a partir de hoje.
- **RN14:** se **hoje** é dia agendado e ainda **não** tem check-in, o streak **não quebra**: conta a partir de ontem. O dia só "falha" quando termina.
- **RN15:** dias não agendados são **pulados** na contagem; não quebram nem somam.
- **RN16:** o streak quebra no primeiro dia agendado **passado** (antes de hoje) sem check-in.
- **RN17:** o melhor streak é o maior valor de streak já alcançado em todo o histórico, calculado a partir dos check-ins e não guardado como contador solto.
- **RN18:** quando a frequência muda, o histórico é recalculado **com a frequência nova** (simplificação consciente; registre isso no README).

**Casos de exemplo** (viram testes; "hoje" = quarta):

| Frequência | Check-ins | Streak esperado | Por quê |
|---|---|---|---|
| Todo dia | seg, ter, qua | 3 | 3 dias seguidos |
| Todo dia | seg, ter (qua sem marcar) | 2 | RN14: hoje ainda não acabou |
| Todo dia | seg, qua | 1 | ter falhou e quebrou (RN16) |
| Seg/Qua/Sex | sex passada, seg, qua | 3 | ter, sáb e dom não são agendados (RN15) |
| Seg/Qua/Sex | sex passada, qua | 1 | seg falhou |
| Todo dia | nenhum | 0 | — |
| Todo dia, criado hoje | nenhum | 0 | RN05 + RN14 |
| Seg/Qua/Sex | seg, ter (extra), qua | 2 | ter não soma (RN10) |

### 3.4 Datas e fuso
- **RN19:** uma data é sempre um **dia do calendário local** (sem hora). Guarde como `AAAA-MM-DD` ou equivalente, nunca como timestamp com hora.
- **RN20:** a semana começa na **segunda-feira** (padrão brasileiro) nas telas de semana e no calendário.
- **RN21:** quando o app volta do segundo plano num novo dia, a tela "Hoje" mostra a data atual. Não pode ficar presa em ontem.

### 3.5 Lembretes
- **RN22:** cada hábito pode ter **um** horário de lembrete opcional.
- **RN23:** o lembrete só dispara em **dias agendados**.
- **RN24:** se o hábito já tem check-in no dia, o lembrete daquele dia é **cancelado** (ou não exibido).
- **RN25:** arquivar ou excluir o hábito cancela os lembretes dele.
- **RN26:** se o usuário negar a permissão de notificação, o app continua funcionando e mostra um aviso na tela do hábito com um atalho para as configurações.

### 3.6 Arquivar e excluir
- **RN27:** arquivar tira o hábito de "Hoje" e das estatísticas gerais, mas mantém o histórico. Dá para desarquivar.
- **RN28:** excluir é **permanente**, apaga hábito e check-ins e exige confirmação em diálogo.
- **RN29:** desarquivar um hábito cujo nome conflita com um ativo (RN02) gera erro com mensagem clara.

---

## 4. Telas

| # | Tela | Conteúdo principal |
|---|---|---|
| T1 | **Hoje** (home) | Data do dia, faixa com a semana atual, lista dos hábitos agendados para o dia com toggle de check-in e streak, progresso do dia (ex.: 3/5), FAB "+" |
| T2 | **Criar/Editar hábito** | Nome, ícone, cor, frequência (todos os dias ou dias da semana), lembrete (on/off + horário), botão salvar |
| T3 | **Detalhe do hábito** | Cabeçalho com ícone e nome, cards de streak atual, melhor streak e taxa em 30 dias, calendário mensal com os dias marcados, ações de editar, arquivar e excluir |
| T4 | **Todos os hábitos** | Lista com os ativos (reordenáveis) e uma seção recolhível de arquivados |
| T5 | **Estatísticas** | Taxa geral da semana e do mês, gráfico de barras dos últimos 7 dias e ranking dos hábitos por taxa |
| T6 | **Configurações** | Tema (claro, escuro ou do sistema), permissão de notificação, sobre |

**Navegação:** bottom navigation com **Hoje · Hábitos · Estatísticas**; Configurações fica num ícone no app bar da Hoje.

**Estados obrigatórios em cada lista:** carregando, vazio (com ilustração e CTA) e com dados.

---

## 5. Requisitos não funcionais
- **RNF01:** funciona 100% offline.
- **RNF02:** suporte a tema claro e escuro, com Material 3.
- **RNF03:** textos em pt-BR, centralizados (preparar para i18n).
- **RNF04:** acessibilidade: área de toque ≥ 48dp, `Semantics` nos toggles e contraste AA.
- **RNF05:** a lógica de negócio (streak, agendamento, validações) não depende de Flutter: é Dart puro e testável sem widget.
- **RNF06:** cobertura de testes ≥ 80% na camada de domínio.
- **RNF07:** CI roda análise estática, formatação e testes a cada push/PR.

---

## 6. Decisões técnicas (você escolhe; registre o porquê)
Cada decisão vira uma issue do tipo **ADR** (Architecture Decision Record): um arquivo curto em `docs/adr/` com contexto, opções, decisão e consequências.

- **Gerência de estado:** Riverpod **ou** Bloc
- **Persistência:** Drift (SQL), Isar **ou** Hive
- **Navegação:** go_router **ou** Navigator 2 puro
- **Estrutura de pastas:** por feature **ou** por camada
- **Notificações:** flutter_local_notifications (+ timezone)

---

## 7. Modelo de dados (conceitual)

**Habit**
- id, name, iconKey, colorKey
- frequencyType (`daily` | `weekdays`), weekdays (conjunto de 1–7)
- reminderTime (opcional, hora:minuto)
- sortOrder, createdAt (data), archivedAt (opcional)

**CheckIn**
- id, habitId, date (dia do calendário)
- chave única: (habitId, date)

Streak, melhor streak e taxa são **calculados** e não ficam salvos.

---

## 8. Issues

**Convenções**
- Labels: `setup`, `adr`, `domain`, `data`, `ui`, `feature`, `test`, `ci`, `a11y`, `chore`
- Estimativa: **P** (≤ 2h), **M** (meio dia), **G** (1 dia ou mais)
- Uma issue = um PR. Toda issue tem **critérios de aceite** verificáveis.

---

### Épico 0: Fundação

#### #1 · Criar o projeto e configurar o lint · `setup` · P
**Descrição:** criar o projeto Flutter, definir nome e package id, configurar regras de lint mais rígidas que o padrão e organizar o README inicial.
**Critérios de aceite**
- [ ] O projeto roda em emulador Android e/ou simulador iOS
- [ ] `flutter analyze` passa sem avisos
- [ ] O README tem: objetivo do projeto, como rodar e link para este documento
- [ ] `.gitignore` adequado e primeiro commit no GitHub

#### #2 · ADR: gerência de estado · `adr` · P
**Descrição:** comparar Riverpod e Bloc para este projeto (curva de aprendizado, testabilidade, quantidade de boilerplate, mercado) e decidir.
**Critérios de aceite**
- [ ] `docs/adr/0001-gerencia-de-estado.md` com contexto, opções, decisão e consequências
- [ ] Dependência adicionada ao projeto

#### #3 · ADR: persistência local · `adr` · P
**Descrição:** comparar Drift, Isar e Hive pensando nas consultas que o app vai precisar (check-ins por hábito e intervalo de datas, unicidade habitId+date).
**Critérios de aceite**
- [ ] `docs/adr/0002-persistencia.md`
- [ ] A justificativa cita como a opção escolhida garante a unicidade da RN07

#### #4 · ADR: arquitetura e estrutura de pastas · `adr` · P
**Descrição:** definir as camadas (ex.: domain / data / presentation) e se as pastas se organizam por feature ou por camada. Deixar claro que o domínio não importa Flutter (RNF05).
**Critérios de aceite**
- [ ] `docs/adr/0003-arquitetura.md` com um diagrama simples (pode ser ASCII ou Mermaid)
- [ ] Esqueleto de pastas criado no projeto

#### #5 · CI no GitHub Actions · `ci` · P
**Descrição:** pipeline que roda em todo push e PR: checagem de formatação, análise estática e testes com cobertura.
**Critérios de aceite**
- [ ] Workflow falha se a formatação estiver errada
- [ ] Workflow falha se `analyze` acusar problema
- [ ] Workflow falha se algum teste falhar
- [ ] O relatório de cobertura é gerado como artefato do job
- [ ] Badge de status no README

#### #6 · Tema, cores e tipografia · `ui` · M
**Descrição:** configurar o tema Material 3 claro e escuro a partir de uma cor semente, definir a paleta fixa das 8 cores de hábito (RN03) e a escala tipográfica. Seguir o protótipo.
**Critérios de aceite**
- [ ] Alternar o tema do sistema muda o app
- [ ] As 8 cores de hábito têm contraste AA nos dois temas
- [ ] Nenhuma cor "solta" nos widgets; tudo vem do tema ou dos tokens

#### #7 · Navegação base e shell com bottom navigation · `ui` · M
**Descrição:** estrutura de rotas com as abas Hoje, Hábitos e Estatísticas, mais as rotas de Criar/Editar, Detalhe e Configurações. As telas podem ser placeholders.
**Critérios de aceite**
- [ ] Trocar de aba preserva o estado de cada aba
- [ ] É possível navegar para Detalhe passando o id do hábito
- [ ] O botão voltar do Android funciona como esperado

---

### Épico 1: Domínio (Dart puro, guiado por testes)

#### #8 · Entidades Habit e CheckIn + validações · `domain` · M
**Descrição:** modelar as entidades e os value objects (ex.: nome do hábito, data do calendário, frequência) com as validações RN01, RN03, RN04 e RN19. Objetos imutáveis.
**Critérios de aceite**
- [ ] Nome vazio, só espaços ou com mais de 40 caracteres gera erro de validação tipado (não `Exception` genérica)
- [ ] Frequência "dias específicos" sem nenhum dia gera erro
- [ ] A data do calendário ignora hora e minuto; duas datas no mesmo dia são iguais
- [ ] Testes unitários cobrindo cada regra

#### #9 · Regra de agendamento ("é dia agendado?") · `domain` · P
**Descrição:** função ou serviço que, dado um hábito e uma data, diz se a data é agendada (RN04, RN05).
**Critérios de aceite**
- [ ] Data anterior à criação → não agendado
- [ ] Hábito diário → todo dia a partir da criação
- [ ] Dias específicos → só os dias da semana marcados
- [ ] Testes parametrizados para os 7 dias da semana

#### #10 · Cálculo do streak atual e do melhor streak · `domain` · G
**Descrição:** implementar RN13 a RN17. Receber os check-ins e uma data "hoje" **injetada** (nada de pegar o relógio dentro da função) para ser testável.
**Critérios de aceite**
- [ ] Todos os casos da tabela da seção 3.3 viram testes e passam
- [ ] Casos extras: virada de mês, virada de ano, ano bissexto (29/02)
- [ ] Check-in extra em dia não agendado não altera o streak
- [ ] O "relógio" é uma abstração injetável (ex.: interface `Clock`)

#### #11 · Taxa de conclusão por período · `domain` · M
**Descrição:** calcular check-ins em dias agendados ÷ dias agendados num intervalo (ex.: últimos 7 ou 30 dias), respeitando a data de criação. Usado no Detalhe e nas Estatísticas.
**Critérios de aceite**
- [ ] Período sem nenhum dia agendado retorna "sem dados", e não divisão por zero
- [ ] Check-ins extras não entram no numerador
- [ ] Testes com hábito criado no meio do período

#### #12 · Regras de check-in (janela de edição) · `domain` · P
**Descrição:** validar RN07 a RN09 e RN12 antes de marcar ou desmarcar.
**Critérios de aceite**
- [ ] Marcar hoje ✅, ontem ✅, anteontem ❌, amanhã ❌
- [ ] Marcar hábito arquivado ❌
- [ ] Marcar duas vezes na mesma data funciona como toggle (RN11)
- [ ] Testes para cada cenário

---

### Épico 2: Dados

#### #13 · Banco local e esquema · `data` · M
**Descrição:** criar as tabelas ou coleções de Habit e CheckIn conforme a seção 7, com unicidade (habitId, date) e índice por habitId+date.
**Critérios de aceite**
- [ ] Inserir check-in duplicado é barrado pelo banco
- [ ] Excluir o hábito remove os check-ins dele (cascata ou feito manualmente)
- [ ] Teste de integração do banco rodando em memória

#### #14 · Repositório de hábitos · `data` · M
**Descrição:** implementar a interface definida no domínio: criar, editar, listar ativos (ordenados), listar arquivados, arquivar, desarquivar, excluir e reordenar. Expor a lista de ativos como **stream** para a UI reagir sozinha.
**Critérios de aceite**
- [ ] RN02 e RN29 (nome duplicado) validadas no salvar e no desarquivar
- [ ] Reordenar persiste o `sortOrder`
- [ ] Testes cobrindo cada operação

#### #15 · Repositório de check-ins · `data` · M
**Descrição:** toggle de check-in, check-ins de um hábito num intervalo e check-ins de todos os hábitos numa data. Saída em stream.
**Critérios de aceite**
- [ ] O toggle respeita as regras da #12
- [ ] A consulta por intervalo usa o índice (não carrega tudo e filtra em memória)
- [ ] Testes cobrindo marcar, desmarcar e consultar

---

### Épico 3: Funcionalidades

#### #16 · Tela "Hoje" · `feature` `ui` · G
**Descrição:** implementar a T1 conforme o protótipo: data, faixa da semana, lista dos hábitos **agendados hoje**, toggle de check-in, streak em cada item e progresso do dia.
**Critérios de aceite**
- [ ] Só aparecem hábitos ativos e agendados para hoje
- [ ] Marcar atualiza na hora o streak e o progresso (UI otimista ou stream)
- [ ] Estado vazio com CTA "Criar primeiro hábito"
- [ ] Ao voltar do segundo plano em outro dia, a tela atualiza (RN21)
- [ ] Feedback tátil leve ao marcar

#### #17 · Marcar "ontem" pela faixa da semana · `feature` · M
**Descrição:** tocar num dia da faixa semanal mostra a lista daquele dia. Ontem é editável; os dias anteriores são só leitura (RN08); os futuros ficam desabilitados.
**Critérios de aceite**
- [ ] O dia selecionado tem destaque visual
- [ ] Em dias só leitura, o toggle aparece desabilitado e com `Semantics` explicando o motivo
- [ ] Botão ou gesto para voltar a "hoje"

#### #18 · Criar hábito · `feature` `ui` · G
**Descrição:** implementar a T2 em modo criação: formulário com nome, seletor de ícone, seletor de cor, frequência (chips de dias da semana) e lembrete.
**Critérios de aceite**
- [ ] Erros de validação aparecem embaixo do campo, em pt-BR
- [ ] O botão salvar só habilita com o formulário válido
- [ ] Nome duplicado mostra erro sem fechar a tela
- [ ] Depois de salvar, volta para a tela anterior e o hábito aparece

#### #19 · Editar hábito · `feature` · M
**Descrição:** reaproveitar a T2 em modo edição, com os campos preenchidos.
**Critérios de aceite**
- [ ] Alterar a frequência recalcula o streak (RN18)
- [ ] Alterar o lembrete reagenda as notificações (depende da #24)
- [ ] Sair com alterações não salvas pede confirmação

#### #20 · Detalhe do hábito · `feature` `ui` · G
**Descrição:** implementar a T3: cards de streak atual, melhor streak e taxa em 30 dias, além do calendário mensal navegável (mês anterior e próximo) com dias marcados, falhados e não agendados em estilos diferentes.
**Critérios de aceite**
- [ ] A legenda do calendário explica os estilos
- [ ] Não navega para meses antes da criação nem para depois do mês atual
- [ ] Ações de editar, arquivar e excluir (excluir com diálogo, RN28)

#### #21 · Lista de hábitos, reordenar e arquivados · `feature` · M
**Descrição:** implementar a T4: ativos com arrastar para reordenar e seção recolhível de arquivados com ação de desarquivar.
**Critérios de aceite**
- [ ] A ordem persiste após fechar o app
- [ ] A nova ordem se reflete na tela Hoje
- [ ] Desarquivar com nome em conflito mostra o erro da RN29

#### #22 · Estatísticas · `feature` `ui` · G
**Descrição:** implementar a T5: taxa geral da semana e do mês, gráfico de barras com o percentual dos últimos 7 dias e ranking dos hábitos por taxa em 30 dias. Escolher uma lib de gráficos ou desenhar com `CustomPainter` (bom exercício).
**Critérios de aceite**
- [ ] Os números batem com o cálculo do domínio (#11)
- [ ] Hábitos arquivados não entram
- [ ] Estado vazio quando não há dados

#### #23 · Configurações e tema · `feature` · P
**Descrição:** implementar a T6: escolha de tema (claro, escuro ou sistema) persistida, status da permissão de notificação e tela "Sobre".
**Critérios de aceite**
- [ ] A escolha de tema sobrevive a reiniciar o app
- [ ] Atalho para as configurações do sistema quando a notificação está negada

---

### Épico 4: Lembretes

#### #24 · Notificações locais agendadas · `feature` · G
**Descrição:** agendar lembretes conforme RN22 a RN25. Lidar com fuso horário, permissão no Android 13+ e no iOS e reagendamento após reboot (Android).
**Critérios de aceite**
- [ ] O lembrete dispara só nos dias agendados
- [ ] Fazer check-in cancela o lembrete do dia
- [ ] Arquivar ou excluir cancela todos os lembretes do hábito
- [ ] Permissão negada → aviso na T2/T3 (RN26), sem crash
- [ ] Tocar na notificação abre o app na tela Hoje

---

### Épico 5: Qualidade (seu diferencial de QA)

#### #25 · Testes de widget das telas principais · `test` · G
**Descrição:** testes de widget para Hoje, Criar hábito e Detalhe, usando repositórios falsos (fakes ou mocks).
**Critérios de aceite**
- [ ] Hoje: estado vazio, lista, marcar e desmarcar
- [ ] Criar: validações e salvar
- [ ] Detalhe: os cards mostram os valores certos

#### #26 · Teste de integração ponta a ponta · `test` · M
**Descrição:** fluxo completo com `integration_test`: criar hábito → marcar hoje → ver streak 1 → abrir detalhe → arquivar → sumir de Hoje.
**Critérios de aceite**
- [ ] Roda localmente num emulador
- [ ] Documentado no README como rodar

#### #27 · Golden tests dos componentes visuais · `test` · M
**Descrição:** golden tests do card de hábito (marcado e desmarcado, claro e escuro) e do calendário do Detalhe.
**Critérios de aceite**
- [ ] Goldens versionados no repositório
- [ ] A CI compara os goldens

#### #28 · Acessibilidade · `a11y` · M
**Descrição:** revisar RNF04: `Semantics` nos toggles ("Ler 10 páginas, feito, sequência de 5 dias"), área de toque, escala de fonte grande e leitor de tela.
**Critérios de aceite**
- [ ] Navegação completa com TalkBack/VoiceOver
- [ ] Com a fonte do sistema em 200%, nada quebra nem corta

---

### Épico 6: Entrega

#### #29 · Ícone, splash e nome do app · `chore` · P
**Critérios de aceite**
- [ ] Ícone adaptativo no Android e ícone no iOS
- [ ] Splash nativa sem "flash branco" no tema escuro

#### #30 · README de portfólio · `chore` · M
**Descrição:** transformar o README em vitrine: GIF do app, prints claro e escuro, arquitetura, decisões (link para os ADRs), como os testes estão organizados, cobertura e aprendizados.
**Critérios de aceite**
- [ ] Alguém de fora entende o projeto em 2 minutos
- [ ] Seção "Regras de negócio" resumida com link para este documento

#### #31 · Build de release · `chore` · M
**Descrição:** gerar APK/AAB assinado (e, se possível, build iOS via TestFlight) e publicar como release no GitHub.
**Critérios de aceite**
- [ ] Release no GitHub com changelog
- [ ] Instalável num aparelho físico

---

## 9. Backlog (pós-MVP)
- Frequência "X vezes por semana" (streak contado em semanas)
- Hábitos com meta numérica (ex.: 8 copos de água)
- Widget de tela inicial (Android/iOS)
- Exportar/importar backup em JSON
- "Dias de folga", que pausam o hábito sem quebrar o streak
- Mapa de calor anual estilo GitHub
- Sincronização com backend (bom gancho para reaproveitar NestJS)

---

## 10. Ordem sugerida
1. Épico 0 inteiro (#1–#7)
2. Domínio com TDD (#8–#12)
3. Dados (#13–#15)
4. Hoje → Criar → Detalhe (#16, #18, #20), depois o restante do Épico 3
5. Lembretes (#24)
6. Qualidade em paralelo a partir do passo 4; Entrega por último
