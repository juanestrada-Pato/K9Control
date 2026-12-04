import 'package:flutter/material.dart';
import '../theme.dart';

enum UserRole { cliente, especialista, administrador }

class K9Header extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBack;
  final Widget? action;

  const K9Header({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBack = false,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: k9Blue,
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showBack)
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold)),
              ),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 8),
          Text(subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 15)),
        ],
      ),
    );
  }
}

class K9Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;

  const K9Card({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(17),
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(17),
      ),
      child: child,
    );
  }
}

class K9Button extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool secondary;

  const K9Button({
    super.key,
    required this.text,
    required this.onPressed,
    this.secondary = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: secondary ? Colors.white : k9Orange,
          foregroundColor: secondary ? k9Blue : Colors.white,
        ),
        onPressed: onPressed,
        child: Text(text),
      ),
    );
  }
}

class PlaceholderPhoto extends StatelessWidget {
  final String label;
  final double height;

  const PlaceholderPhoto({super.key, this.label = 'Fotografía', this.height = 105});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: height,
      decoration: BoxDecoration(
        color: k9Background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_outlined, color: k9Blue, size: 32),
          const SizedBox(height: 5),
          Text(label, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  final int selected;
  final List<({String label, IconData icon})> items;
  final ValueChanged<int> onTap;

  const BottomNav({
    super.key,
    required this.selected,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selected,
      onDestinationSelected: onTap,
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFEDEFF8),
      destinations: items
          .map((item) => NavigationDestination(
                icon: Icon(item.icon, color: k9Blue),
                label: item.label,
              ))
          .toList(),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text,
            style: const TextStyle(
                color: k9Blue, fontSize: 20, fontWeight: FontWeight.bold)),
      );
}

void showK9Message(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}
