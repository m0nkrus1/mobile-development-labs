import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../user.dart';
import '../user_detail_screen.dart';
import '../users_model.dart';
import 'user_tile.dart';
import 'users_empty_view.dart';
import 'users_error_view.dart';

class UsersBody extends StatelessWidget {
  const UsersBody({super.key, required this.model, required this.shown});

  final UsersModel model;
  final List<User> shown;

  @override
  Widget build(BuildContext context) {
    if (model.loading && model.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = model.error;
    if (error != null) {
      final offline = error is NoConnectionException;
      return UsersErrorView(
        icon: offline ? Icons.wifi_off : Icons.error_outline,
        title: offline ? 'No connection' : 'Something went wrong',
        onRetry: model.load,
      );
    }
    if (shown.isEmpty) return const UsersEmptyView();
    return ListView.builder(
      itemCount: shown.length,
      itemBuilder: (context, i) => UserTile(
        user: shown[i],
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => UserDetailScreen(user: shown[i]),
          ),
        ),
      ),
    );
  }
}
