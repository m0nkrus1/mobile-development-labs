import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  final repo = FakeItemsRepository(items: const ['Alpha', 'Beta', 'Gamma']);
  runApp(
    ChangeNotifierProvider(
      create: (_) => ItemsModel(repo)..load(),
      child: const MyApp(),
    ),
  );
}

abstract interface class ItemsRepository {
  Future<List<String>> fetchItems();
}

class FakeItemsRepository implements ItemsRepository {
  FakeItemsRepository({this.items = const [], this.shouldFail = false});

  List<String> items;
  bool shouldFail;

  @override
  Future<List<String>> fetchItems() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (shouldFail) throw Exception('Simulated failure');
    return items;
  }
}

sealed class ListState {
  const ListState();
}

class LoadingState extends ListState {
  const LoadingState();
}

class ErrorState extends ListState {
  const ErrorState(this.message);
  final String message;
}

class EmptyState extends ListState {
  const EmptyState();
}

class DataState extends ListState {
  const DataState(this.items);
  final List<String> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);

  final ItemsRepository _repo;
  ListState _state = const LoadingState();
  ListState get state => _state;

  Future<void> load() async {
    _state = const LoadingState();
    notifyListeners();
    try {
      final result = await _repo.fetchItems();
      _state = result.isEmpty ? const EmptyState() : DataState(result);
    } on Exception catch (e) {
      _state = ErrorState(e.toString());
    }
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warmup 2 List',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const ItemsScreen(),
    );
  }
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ItemsModel>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Items')),
      body: switch (state) {
        LoadingState() => const Center(child: CircularProgressIndicator()),
        ErrorState(:final message) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.read<ItemsModel>().load(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        EmptyState() => const Center(child: Text('No items')),
        DataState(:final items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) => ListTile(title: Text(items[i])),
        ),
      },
    );
  }
}
