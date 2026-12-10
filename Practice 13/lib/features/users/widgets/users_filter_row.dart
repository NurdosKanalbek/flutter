import 'dart:async';

import 'package:flutter/material.dart';

class UsersFilterRow extends StatelessWidget {
  const UsersFilterRow({
    required this.cities,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<String> cities;
  final String? value;
  final Future<void> Function(String? value) onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: DropdownButtonFormField<String?>(
        initialValue: value,
        decoration: const InputDecoration(
          labelText: 'City',
          border: OutlineInputBorder(),
          isDense: true,
        ),
        items: [
          const DropdownMenuItem(value: null, child: Text('All cities')),
          for (final city in cities)
            DropdownMenuItem(value: city, child: Text(city)),
        ],
        onChanged: (city) => unawaited(onChanged(city)),
      ),
    );
  }
}
