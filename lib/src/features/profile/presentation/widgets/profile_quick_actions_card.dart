import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/features/profile/presentation/widgets/profile_action_tile.dart';

class ProfileQuickActionsCard extends StatelessWidget {
  const ProfileQuickActionsCard({
    super.key,
    required this.unreadNotifications,
    required this.onOpenNotifications,
    required this.onOpenBlog,
    required this.onOpenPages,
  });

  final int unreadNotifications;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenBlog;
  final VoidCallback onOpenPages;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ProfileActionTile(
            icon: Icons.notifications_outlined,
            title: 'Thông báo',
            subtitle: '$unreadNotifications chưa đọc',
            onTap: onOpenNotifications,
          ),
          ProfileActionTile(
            icon: Icons.article_outlined,
            title: 'Blog',
            subtitle: 'Đọc tin tức và cập nhật',
            onTap: onOpenBlog,
          ),
          ProfileActionTile(
            icon: Icons.menu_book_outlined,
            title: 'Chính sách & Trang',
            subtitle: 'Điều khoản, chính sách và giới thiệu',
            onTap: onOpenPages,
            hideDivider: true,
          ),
        ],
      ),
    );
  }
}
