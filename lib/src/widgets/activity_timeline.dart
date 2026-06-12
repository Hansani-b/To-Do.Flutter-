import 'package:flutter/material.dart';

class ActivityTimeline extends StatelessWidget {
  final List<Map<String, String>> activities;
  const ActivityTimeline({super.key, this.activities = const []});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Recent Activity'),
          const SizedBox(height: 12),
          Column(children: activities.map((a) => _row(a)).toList())
        ]),
      ),
    );
  }

  Widget _row(Map<String, String> a) {
    return ListTile(leading: const Icon(Icons.circle, size: 12), title: Text(a['text'] ?? ''), trailing: Text(a['timeAgo'] ?? ''));
  }
}
