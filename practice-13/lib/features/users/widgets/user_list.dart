import 'package:flutter/material.dart';

import '../user.dart';
import '../user_detail_screen.dart';
import 'user_tile.dart';
import 'users_header.dart';

class UserList extends StatelessWidget {
  const UserList({super.key, required this.items});

  final List<User> items;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        if (i == 0) return UsersHeader(count: items.length);
        final u = items[i - 1];
        return UserTile(
          user: u,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => UserDetailScreen(user: u)),
          ),
        );
      },
    );
  }
}
