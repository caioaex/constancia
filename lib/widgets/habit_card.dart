import 'package:material_ui/material_ui.dart';

class HabitCard extends StatelessWidget {
  final IconData icon;
  final String description;
  final Color color;
  final int streak;
  final String frequency;
  final bool done;

  const new({
    super.key,
    required this.icon,
    required this.description,
    required this.color,
    this.streak = 0,
    required this.frequency,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.blueGrey,
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                Row(
                  children: [
                    if (streak >= 3)
                      Icon(
                        Icons.local_fire_department_outlined,
                        size: 18,
                        color: Colors.deepOrange,
                      ),
                    Text(
                      " $streak - $frequency",
                      style: TextStyle(fontWeight: FontWeight.w300),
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
            side: BorderSide(color: color),
            onChanged: (done) {},
            checkColor: Colors.white,
            activeColor: color,
          ),
        ),
      ],
    );
  }
}
