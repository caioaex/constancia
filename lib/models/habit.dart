import 'package:material_ui/material_ui.dart';

class Habit {
  final int id;
  final IconData icon;
  final String nome;
  final Color color;
  final int streak;
  final String frequency;
  final bool done;
  
  const new({
    required this.id,
    required this.icon,
    required this.nome,
    required this.color,
    this.streak = 0,
    required this.frequency,
    this.done = false,
  });
}
