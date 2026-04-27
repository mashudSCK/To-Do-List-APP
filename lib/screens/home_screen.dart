// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.showDetailOnTap = false});

  /// When true (desktop), tapping a card selects it in the detail panel
  /// instead of opening a bottom sheet.
  final bool showDetailOnTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.activeTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Do your tasks, lazyass!',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Category filter
          PopupMenuButton<String?>(
            tooltip: 'Filter by category',
            icon: Badge(
              isLabelVisible: provider.selectedCategory != null,
              child: const Icon(Icons.filter_list_rounded),
            ),
            initialValue: provider.selectedCategory,
            onSelected: (val) =>
                provider.setSelectedCategory(val == '__all__' ? null : val),
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: '__all__', child: Text('All categories')),
              ...TaskCategory.values.map(
                (cat) => PopupMenuItem(
                  value: cat.name,
                  child: Text('${cat.emoji} ${cat.label}'),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search tasks…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      body: tasks.isEmpty
          ? _EmptyState(
              query: provider.searchQuery,
              category: provider.selectedCategory,
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: tasks.length,
              itemBuilder: (context, index) => TaskCard(
                task: tasks[index],
                showDetailOnTap: widget.showDetailOnTap,
              ),
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({this.query = '', this.category});

  final String query;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasFilter = query.isNotEmpty || category != null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasFilter
                  ? Icons.search_off_rounded
                  : Icons.checklist_rtl_rounded,
              size: 80,
              color: scheme.onSurface.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 16),
            Text(
              hasFilter ? 'No tasks match your filter' : 'No tasks yet!',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.4),
                  ),
            ),
            if (!hasFilter) ...[
              const SizedBox(height: 6),
              Text(
                'Tap + below to add your first task.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurface.withValues(alpha: 0.3),
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
