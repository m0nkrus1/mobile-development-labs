import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 120),
        Icon(Icons.people_outline, size: 64),
        SizedBox(height: 16),
        Text('No users', textAlign: TextAlign.center),
      ],
    );
  }
}
