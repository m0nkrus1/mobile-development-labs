import 'package:flutter/material.dart';

class UsersHeader extends StatelessWidget {
  const UsersHeader({super.key, required this.count, this.city});

  final int count;
  final String? city;

  @override
  Widget build(BuildContext context) {
    final where = city == null ? '' : ' · $city';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '$count users$where',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }
}
