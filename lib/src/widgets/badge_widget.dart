import 'package:flutter/material.dart';
import '../theme.dart';

class BadgeWidget extends StatelessWidget {
  final String name;
  const BadgeWidget({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(width: 64, height: 64, decoration: BoxDecoration(gradient: LinearGradient(colors: [kPrimary, kAccent]), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.star, color: Colors.white)),
      const SizedBox(height: 8),
      Text(name, style: Theme.of(context).textTheme.bodySmall)
    ]);
  }
}
