import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/task_tile.dart';
import 'add_task_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>();
    final themeMode = context.watch<ThemeProvider>();
    final visible = tasks.visibleTasks;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              total: tasks.totalCount,
              completed: tasks.completedCount,
              isDark: themeMode.isDark,
              onToggleTheme: () => context.read<ThemeProvider>().toggle(),
            ),
            const SizedBox(height: 8),
            _CategoryRow(active: tasks.categoryFilter),
            const SizedBox(height: 12),
            Expanded(
              child: visible.isEmpty
                  ? _EmptyState(filter: tasks.categoryFilter)
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: visible.length,
                      itemBuilder: (context, i) {
                        final t = visible[i];
                        return TaskTile(
                          task: t,
                          onToggle: () =>
                              context.read<TaskProvider>().toggleComplete(t.id),
                          onDelete: () =>
                              context.read<TaskProvider>().deleteTask(t.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const AddTaskSheet(),
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'New task',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int total;
  final int completed;
  final bool isDark;
  final VoidCallback onToggleTheme;

  const _Header({
    required this.total,
    required this.completed,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pending = total - completed;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Tasks',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  total == 0
                      ? 'No tasks yet — tap + to start.'
                      : '$pending pending · $completed completed',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onToggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            tooltip: isDark ? 'Light mode' : 'Dark mode',
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final String? active;
  const _CategoryRow({required this.active});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TaskProvider>();
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          CategoryChip(
            label: 'All',
            icon: Icons.apps_rounded,
            color: const Color(0xFF6366F1),
            selected: active == null,
            onTap: () => provider.setCategoryFilter(null),
          ),
          const SizedBox(width: 8),
          ...TaskCategory.all.map(
            (c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CategoryChip(
                label: c,
                icon: TaskCategory.iconFor(c),
                color: TaskCategory.colorFor(c),
                selected: active == c,
                onTap: () => provider.setCategoryFilter(c),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String? filter;
  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt_rounded,
                size: 56,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              filter == null ? 'All clear!' : 'Nothing in $filter',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              filter == null
                  ? 'Tap the + button to add your first task.'
                  : 'Try a different category, or add a new task here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
