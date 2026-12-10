import 'package:flutter/material.dart';

import '../new_user_screen.dart';
import '../user.dart';
import 'offline_banner.dart';
import 'user_tile.dart';
import 'users_empty_state.dart';
import 'users_filter_row.dart';
import 'users_header.dart';

class UsersContent extends StatelessWidget {
  const UsersContent({
    required this.items,
    required this.city,
    required this.fromCache,
    required this.onRetry,
    required this.onCityChanged,
    super.key,
  });

  final List<User> items;
  final String? city;
  final bool fromCache;
  final Future<void> Function() onRetry;
  final Future<void> Function(String? value) onCityChanged;

  @override
  Widget build(BuildContext context) {
    final visible = city == null
        ? items
        : items.where((user) => user.address.city == city).toList();
    final cities = items.map((user) => user.address.city).toSet().toList()
      ..sort();
    return Scaffold(
      appBar: UsersHeader(city: city),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const NewUserScreen())),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          if (fromCache) OfflineBanner(onRetry: onRetry),
          UsersFilterRow(cities: cities, value: city, onChanged: onCityChanged),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRetry,
              child: visible.isEmpty
                  ? UsersEmptyState(city: city)
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, index) => UserTile(user: visible[index]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
