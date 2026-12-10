import 'package:flutter/material.dart';

class UsersEmptyState extends StatelessWidget {
  const UsersEmptyState({required this.city, super.key});

  final String? city;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 120),
        Center(
          child: Text(city == null ? 'No users found.' : 'No users in $city.'),
        ),
      ],
    );
  }
}
