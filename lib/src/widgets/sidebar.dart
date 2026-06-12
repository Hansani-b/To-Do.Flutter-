import 'package:flutter/material.dart';
import '../theme.dart';

class SidebarNav extends StatelessWidget {
  const SidebarNav({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withValues(alpha: 0.03),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.all(12.0), child: Row(children: [Container(width: 44, height: 44, decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(10))), const SizedBox(width: 12), Text('Daily Planner', style: Theme.of(context).textTheme.titleLarge)])),
        const SizedBox(height: 12),
        _navItem(Icons.dashboard, 'Dashboard', selected: true),
        _navItem(Icons.check_box, 'Tasks'),
        _navItem(Icons.flag, 'Goals'),
        _navItem(Icons.calendar_month, 'Calendar'),
        _navItem(Icons.analytics, 'Analytics'),
        _navItem(Icons.settings, 'Settings'),
        const Spacer(),
        Padding(padding: const EdgeInsets.all(12.0), child: Text('v0.1', style: Theme.of(context).textTheme.bodySmall))
      ]),
    );
  }

  Widget _navItem(IconData icon, String label, {bool selected = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Row(children: [Icon(icon, color: selected ? kPrimary : Colors.grey), const SizedBox(width: 12), Text(label, style: TextStyle(color: selected ? kPrimary : Colors.grey))]),
    );
  }
}
