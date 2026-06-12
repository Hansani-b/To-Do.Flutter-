import 'package:flutter/material.dart';
import '../theme.dart';

class FocusZoneWidget extends StatelessWidget {
  final String zone;
  const FocusZoneWidget({super.key, required this.zone});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.6), borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(zone, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8), LinearProgressIndicator(value: 0.4, color: kPrimary, backgroundColor: kPrimary.withOpacity(0.16))]),
    );
  }
}
