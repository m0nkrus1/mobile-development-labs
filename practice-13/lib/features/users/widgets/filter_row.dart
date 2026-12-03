import 'package:flutter/material.dart';

class FilterRow extends StatelessWidget {
  const FilterRow({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        onChanged: onChanged,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Filter by name or email',
          border: OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}
