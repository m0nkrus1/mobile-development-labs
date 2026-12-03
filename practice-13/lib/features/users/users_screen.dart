import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'user_form_screen.dart';
import 'users_model.dart';
import 'widgets/empty_state.dart';
import 'widgets/error_view.dart';
import 'widgets/filter_row.dart';
import 'widgets/loading_view.dart';
import 'widgets/user_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const UserFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          FilterRow(onChanged: m.setQuery),
          Expanded(
            child: m.loading
                ? const LoadingView()
                : RefreshIndicator(
                    onRefresh: m.load,
                    child: switch (m.error) {
                      null when m.visible.isEmpty => const EmptyState(),
                      null => UserList(items: m.visible),
                      final ApiException e => ErrorView(
                        error: e,
                        onRetry: m.load,
                      ),
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
