import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ActionCard extends StatelessWidget {
  final Function? onTap;
  final String? title;
  final Widget? icon;
  final Color? color;

  const ActionCard({super.key, this.onTap, this.title, this.icon, this.color});

  factory ActionCard.withIcon(String title, IconData icon, Function onTap) {
    return ActionCard(
      title: title,
      icon: Icon(icon, size: 55, color: Colors.white24),
      onTap: onTap,
    );
  }

  factory ActionCard.withFaIcon(String title, FaIconData icon, Function onTap) {
    return ActionCard(
      title: title,
      icon: FaIcon(icon, size: 55, color: Colors.white24),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color ?? Theme.of(context).colorScheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      child: InkWell(
        onTap: onTap as void Function()?,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SizedBox(
            width: 80,
            child: Stack(
              children: [
                Center(child: icon),
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Center(
                      child: Text(
                        title!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
