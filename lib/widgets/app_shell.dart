// lib/widgets/app_shell.dart
//
// Navigation shell that adapts to:
//   Mobile  → BottomNavigationBar
//   Tablet  → NavigationRail + content
//   Desktop → Permanent sidebar + content (3-column on Home)

import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../screens/home_screen.dart';
import '../screens/add_task_screen.dart';
import '../screens/completed_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/task_card.dart';
import 'responsive_layout.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.add_circle_outline,
      selectedIcon: Icons.add_circle_rounded,
      label: 'Add Task',
    ),
    _NavItem(
      icon: Icons.check_circle_outline,
      selectedIcon: Icons.check_circle_rounded,
      label: 'Completed',
    ),
    _NavItem(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      label: 'Settings',
    ),
  ];

  // IndexedStack keeps page state alive
  late final List<Widget> _pages = [
    const HomeScreen(),
    const AddTaskScreen(),
    const CompletedScreen(),
    const SettingsScreen(),
  ];

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _MobileShell(
        currentIndex: _currentIndex,
        navItems: _navItems,
        pages: _pages,
        onTap: _onNavTap,
      ),
      tablet: _TabletShell(
        currentIndex: _currentIndex,
        navItems: _navItems,
        pages: _pages,
        onTap: _onNavTap,
      ),
      desktop: _DesktopShell(
        currentIndex: _currentIndex,
        navItems: _navItems,
        pages: _pages,
        onTap: _onNavTap,
      ),
    );
  }
}

// ── Mobile Layout ─────────────────────────────────────────────────────────────

class _MobileShell extends StatelessWidget {
  const _MobileShell({
    required this.currentIndex,
    required this.navItems,
    required this.pages,
    required this.onTap,
  });

  final int currentIndex;
  final List<_NavItem> navItems;
  final List<Widget> pages;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: IndexedStack(index: currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        backgroundColor: scheme.surface,
        destinations: navItems
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

// ── Tablet Layout ─────────────────────────────────────────────────────────────

class _TabletShell extends StatelessWidget {
  const _TabletShell({
    required this.currentIndex,
    required this.navItems,
    required this.pages,
    required this.onTap,
  });

  final int currentIndex;
  final List<_NavItem> navItems;
  final List<Widget> pages;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: currentIndex,
            onDestinationSelected: onTap,
            labelType: NavigationRailLabelType.selected,
            backgroundColor: scheme.surface,
            useIndicator: true,
            destinations: navItems
                .map(
                  (item) => NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: Text(item.label),
                  ),
                )
                .toList(),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: IndexedStack(index: currentIndex, children: pages),
          ),
        ],
      ),
    );
  }
}

// ── Desktop Layout ────────────────────────────────────────────────────────────

class _DesktopShell extends StatelessWidget {
  const _DesktopShell({
    required this.currentIndex,
    required this.navItems,
    required this.pages,
    required this.onTap,
  });

  final int currentIndex;
  final List<_NavItem> navItems;
  final List<Widget> pages;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Permanent sidebar
          SizedBox(
            width: 220,
            child: _DesktopSidebar(
              currentIndex: currentIndex,
              navItems: navItems,
              onTap: onTap,
            ),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          // Main content (3-column only on Home tab)
          Expanded(
            child: currentIndex == 0
                ? _DesktopHomeLayout()
                : IndexedStack(index: currentIndex, children: pages),
          ),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.currentIndex,
    required this.navItems,
    required this.onTap,
  });

  final int currentIndex;
  final List<_NavItem> navItems;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.task_alt_rounded, color: scheme.primary, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ...List.generate(navItems.length, (i) {
            final item = navItems[i];
            final selected = i == currentIndex;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: ListTile(
                leading: Icon(
                  selected ? item.selectedIcon : item.icon,
                  color: selected ? scheme.primary : null,
                ),
                title: Text(
                  item.label,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                    color: selected ? scheme.primary : null,
                  ),
                ),
                selected: selected,
                selectedTileColor:
                    scheme.primaryContainer.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () => onTap(i),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _DesktopHomeLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Task list column
        const SizedBox(
          width: 420,
          child: HomeScreen(showDetailOnTap: true),
        ),
        const VerticalDivider(thickness: 1, width: 1),
        // Task detail column
        const Expanded(child: TaskDetailPanel()),
      ],
    );
  }
}

// ── Data class ────────────────────────────────────────────────────────────────

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
