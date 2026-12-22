import 'package:flutter_html/flutter_html.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/core/utils/image_url.dart';
import 'package:bakery_mobile/src/shared/widgets/skeleton_box_widget.dart';
import 'package:bakery_mobile/src/shared/widgets/skeleton_tile_widget.dart';
import 'package:bakery_mobile/src/features/blog/domain/models/blog.dart';
import 'package:bakery_mobile/src/shared/widgets/app_network_image_widget.dart';
import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/blog/presentation/widgets/related_blog_post_tile.dart';

class BlogPostContent extends StatelessWidget {
  const BlogPostContent({
    super.key,
    required this.post,
    required this.relatedPosts,
    required this.isLoadingRelated,
    required this.onShare,
  });

  final BlogPost post;
  final List<BlogPost> relatedPosts;
  final bool isLoadingRelated;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final imageUrl = resolveImageUrl(post.coverUrl);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.x3l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (post.category != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppTheme.blushPink.withValues(alpha: 0.26),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                post.category!.name.toUpperCase(),
                style: const TextStyle(
                  color: AppTheme.warmBrown,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          const Gap(AppSpacing.md),
          Text(
            post.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.inkBrown,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          if ((post.excerpt ?? '').trim().isNotEmpty) ...[
            const Gap(AppSpacing.md),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: AppTheme.blushPink.withValues(alpha: 0.75),
                    width: 4,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.md),
                child: Text(
                  post.excerpt!.trim(),
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 16,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          ],
          const Gap(AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MetaItem(
                icon: Icons.calendar_month_rounded,
                label: _formatDate(post.publishedAt),
              ),
              _MetaItem(
                icon: Icons.remove_red_eye_outlined,
                label: '${post.viewCount} lượt xem',
              ),
              InkWell(
                onTap: onShare,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                  child: _MetaItem(
                    icon: Icons.ios_share_rounded,
                    label: 'Chia sẻ',
                  ),
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.xl),
          if (imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xxl),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: AppNetworkImageWidget(
                  url: imageUrl,
                  placeholder: const SizedBox.shrink(),
                ),
              ),
            ),
          if ((post.content ?? '').isNotEmpty) ...[
            const Gap(AppSpacing.xl),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppTheme.surfaceCream,
                borderRadius: BorderRadius.circular(AppRadius.xxl),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.warmBrown.withValues(alpha: 0.07),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Html(data: post.content ?? ''),
              ),
            ),
          ],
          if (post.tags.isNotEmpty) ...[
            const Gap(AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: post.tags
                  .map(
                    (tag) => Chip(
                      label: Text('#${tag.name}'),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
          const Gap(AppSpacing.xxl),
          if (isLoadingRelated)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBoxWidget(width: 170, height: 18),
                Gap(AppSpacing.md),
                SkeletonTileWidget(),
                SkeletonTileWidget(),
              ],
            )
          else if (relatedPosts.isNotEmpty) ...[
            Text(
              'Bài viết liên quan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.inkBrown,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Gap(AppSpacing.md),
            ...relatedPosts.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: RelatedBlogPostTile(post: item),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime? value) {
    if (value == null) return '--/--/----';
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year.toString();
    return '$day/$month/$year';
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppTheme.textMuted),
        const Gap(AppSpacing.xs),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
