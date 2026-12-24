// AdminShell — the shell every ADMIN lands in after login (mobile admin):
// app bar, account menu and the section drawer around the current section's
// screen. The router owns the sections (`adminRoutes`): each has a path, and
// picking one in the drawer goes there.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/features/admin/shell/domain/admin_section.dart';
import 'package:bakery_mobile/src/shared/widgets/initial_avatar_widget.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.section, required this.child});

  /// The section [child] belongs to: titles the app bar, marks the drawer.
  final AdminSection section;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authViewModelProvider);

    void selectSection(AdminSection selected) {
      Navigator.of(context).pop(); // close the drawer
      if (selected != section) context.go(selected.path);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(section.vietnameseTitle),
        actions: [
          PopupMenuButton<String>(
            key: const Key('admin_shell_avatar'),
            tooltip: 'Tài khoản',
            onSelected: (value) {
              if (value == 'logout') {
                ref.read(authViewModelProvider.notifier).logout();
              }
            },
            itemBuilder: (_) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    Gap(AppSpacing.sm),
                    Text('Đăng xuất'),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: InitialAvatarWidget(name: auth.user?.name, fallback: 'A'),
            ),
          ),
        ],
      ),
      drawer: _AdminDrawer(
        currentSection: section,
        userName: auth.user?.name,
        userEmail: auth.user?.email,
        onSelect: selectSection,
      ),
      body: child,
    );
  }
}

class _AdminDrawer extends StatelessWidget {
  const _AdminDrawer({
    required this.currentSection,
    required this.userName,
    required this.userEmail,
    required this.onSelect,
  });

  final AdminSection currentSection;
  final String? userName;
  final String? userEmail;
  final ValueChanged<AdminSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final displayName = (userName?.trim().isNotEmpty ?? false)
        ? userName!.trim()
        : 'Quản trị viên';
    final displayEmail = (userEmail?.trim().isNotEmpty ?? false)
        ? userEmail!.trim()
        : '';

    return Drawer(
      child: SafeArea(
        // SingleChildScrollView (not a lazy ListView) so every group header and
        // entry is materialised regardless of viewport height.
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.bakery_dining_rounded,
                      color: AppTheme.primaryPink,
                    ),
                    const Gap(AppSpacing.sm),
                    Text(
                      'Bakery Admin',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.inkBrown,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              for (final group in AdminSectionGroup.values) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.xs,
                  ),
                  child: Text(
                    group.vietnameseTitle,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.warmBrown.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                for (final section in group.sections)
                  ListTile(
                    leading: Icon(
                      section.icon,
                      color: section == currentSection
                          ? AppTheme.primaryPink
                          : null,
                    ),
                    title: Text(section.vietnameseTitle),
                    selected: section == currentSection,
                    selectedColor: AppTheme.primaryPink,
                    onTap: () => onSelect(section),
                  ),
              ],
              const Divider(height: 24),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Row(
                  children: [
                    InitialAvatarWidget(
                      name: displayName,
                      radius: 16,
                      fallback: 'A',
                    ),
                    const Gap(AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (displayEmail.isNotEmpty)
                            Text(
                              displayEmail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
