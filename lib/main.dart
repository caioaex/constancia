import 'package:constancia/theme/themes.dart';
import 'package:constancia/widgets/habit_card.dart';
import 'package:material_ui/material_ui.dart';

import 'samples/sample_habits.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const new({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: lightTheme,
      darkTheme: darkTheme,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Text('Quarta, 2 de dezembro'),
                Expanded(
                  child: ListView.separated(
                    itemBuilder: (context, index) => HabitCard(
                      icon: habits[index].icon,
                      nome: habits[index].nome,
                      color: habits[index].color,
                      frequency: habits[index].frequency,
                      done: habits[index].done,
                    ),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemCount: habits.length,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
