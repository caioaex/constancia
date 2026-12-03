import 'package:constancia/theme/themes.dart';
import 'package:constancia/widgets/habit_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: lightTheme,
      darkTheme: darkTheme,
      home: Scaffold(
        appBar: AppBar(title: Text('teste')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              HabitCard(
                icon: Icons.water,
                description: 'Beber Água',
                color: Colors.blue,
                frequency: 'Todos os dias',
                done: false,
              ),
              Divider(),
              HabitCard(icon: Icons.abc_outlined, description: 'Academia', color: Colors.purpleAccent, frequency: 'Segunda, Quarta e Sexta', done: true)
            ],
          ),
        ),
      ),
    );
  }
}
