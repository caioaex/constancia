import 'package:material_ui/material_ui.dart';

class HabitCard extends StatelessWidget {
  final IconData icon;
  final String nome;
  final Color color;
  final int streak;
  final String frequency;
  final bool done;

  // final void onToggle;

  const new({
    super.key,
    required this.icon,
    required this.nome,
    required this.color,
    this.streak = 0,
    required this.frequency,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(8.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: colorScheme.onPrimary,
        border: BoxBorder.all(color: colorScheme.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: color.withValues(alpha: 0.5),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (streak >= 3)
                        Icon(
                          Icons.local_fire_department_outlined,
                          size: 18,
                          color: Colors.deepOrange,
                        ),
                      Expanded(
                        child: Text(
                          " $streak - $frequency",
                          style: TextStyle(fontWeight: FontWeight.w300),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Transform.scale(
            scale: 3,
            child: Checkbox(
              value: done,
              shape: CircleBorder(),
              side: BorderSide(color: color.withValues(alpha: 0.5)),
              checkColor: Colors.white,
              activeColor: color,
              onChanged: (done) {},
            ),
          ),
        ],
      ),
    );
  }
}
