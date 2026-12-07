import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import 'user.dart';
import 'users_model.dart';
import 'widgets/city_filter_row.dart';
import 'widgets/offline_banner.dart';
import 'widgets/users_body.dart';
import 'widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key, this.city, this.onCityChanged});

  final String? city;
  final ValueChanged<String?>? onCityChanged;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final List<User> shown = [
      for (final u in model.items)
        if (city == null || u.address.city == city) u,
    ];
    final onChanged = onCityChanged;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (model.fromCache) OfflineBanner(onRetry: model.load),
          UsersHeader(count: shown.length, city: city),
          if (onChanged != null && model.cities.isNotEmpty)
            CityFilterRow(
              cities: model.cities,
              selected: city,
              onChanged: onChanged,
            ),
          Expanded(
            child: UsersBody(model: model, shown: shown),
          ),
        ],
      ),
    );
  }
}
