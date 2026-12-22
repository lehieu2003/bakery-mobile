import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/pages/presentation/widgets/page_templates/page_section_widgets.dart';
import 'package:bakery_mobile/src/features/pages/presentation/widgets/page_templates/page_template_bodies.dart';
import 'package:bakery_mobile/src/features/pages/presentation/widgets/page_templates/page_sections_data.dart';

class PageTemplateData {
  const PageTemplateData({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.body,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget body;
}

/// Slugs of the built-in pages, in the order the pages list shows them.
/// Their content lives in this file: the app no longer reads pages from
/// bakery-web.
const builtInPageSlugs = <String>[
  've-chung-toi',
  'thanh-vien',
  'store',
  'chinh-sach-bao-mat',
  'chinh-sach-giao-hang',
  'chinh-sach-doi-tra',
  'dieu-khoan-su-dung',
];

PageTemplateData? builtInPageTemplate(String slug) {
  switch (slug) {
    case 've-chung-toi':
      return const PageTemplateData(
        eyebrow: 'Giới thiệu',
        title: 'Về chúng tôi',
        subtitle: 'Câu chuyện thương hiệu và cửa hàng Phương Loan Bakery.',
        icon: Icons.bakery_dining_rounded,
        body: AboutPageBody(),
      );
    case 'thanh-vien':
      return const PageTemplateData(
        eyebrow: 'Thành viên',
        title: 'Chương trình thành viên',
        subtitle: 'Tích điểm, thăng hạng và mở khóa ưu đãi theo cấp bậc.',
        icon: Icons.workspace_premium_rounded,
        body: MembershipPageBody(),
      );
    case 'store':
    case 'cua-hang':
      return const PageTemplateData(
        eyebrow: 'Cửa hàng',
        title: 'Cửa hàng',
        subtitle: 'Địa chỉ, thời gian hoạt động và thông tin liên hệ.',
        icon: Icons.storefront_rounded,
        body: StorePageBody(),
      );
    case 'chinh-sach-bao-mat':
      return const PageTemplateData(
        eyebrow: 'Thông tin',
        title: 'Chính sách bảo mật',
        subtitle: 'Cách chúng tôi thu thập và bảo vệ dữ liệu cá nhân.',
        icon: Icons.shield_rounded,
        body: PageSectionListBody(sections: privacyPageSections),
      );
    case 'chinh-sach-giao-hang':
      return const PageTemplateData(
        eyebrow: 'Thông tin',
        title: 'Chính sách giao hàng',
        subtitle: 'Phí vận chuyển, thời gian giao và khu vực áp dụng.',
        icon: Icons.local_shipping_rounded,
        body: ShippingPageBody(),
      );
    case 'chinh-sach-doi-tra':
      return const PageTemplateData(
        eyebrow: 'Thông tin',
        title: 'Chính sách đổi trả',
        subtitle: 'Điều kiện, quy trình và hình thức bồi hoàn.',
        icon: Icons.assignment_return_rounded,
        body: PageSectionListBody(sections: returnPageSections),
      );
    case 'dieu-khoan-su-dung':
      return const PageTemplateData(
        eyebrow: 'Thông tin',
        title: 'Điều khoản sử dụng',
        subtitle: 'Quy định khi sử dụng website/app và dịch vụ.',
        icon: Icons.description_rounded,
        body: PageSectionListBody(sections: termsPageSections),
      );
    default:
      return null;
  }
}

class BuiltInPageBody extends StatelessWidget {
  const BuiltInPageBody({super.key, required this.template});

  final PageTemplateData template;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.x3l,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            gradient: LinearGradient(
              colors: [
                scheme.primary.withValues(alpha: 0.16),
                scheme.primaryContainer.withValues(alpha: 0.42),
              ],
            ),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppTheme.surfaceFrostedAvatar,
                    child: Icon(template.icon, color: scheme.primary),
                  ),
                  const Gap(AppSpacing.md),
                  Text(
                    template.eyebrow.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Gap(AppSpacing.md),
              Text(
                template.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Gap(AppSpacing.sm),
              Text(
                template.subtitle,
                style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
              ),
            ],
          ),
        ),
        const Gap(AppSpacing.lg),
        template.body,
      ],
    );
  }
}
