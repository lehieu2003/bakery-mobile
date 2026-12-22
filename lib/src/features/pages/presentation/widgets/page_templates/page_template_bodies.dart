import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/pages/presentation/widgets/page_templates/page_section_widgets.dart';
import 'package:bakery_mobile/src/features/pages/presentation/widgets/page_templates/page_sections_data.dart';

class AboutPageBody extends StatelessWidget {
  const AboutPageBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PageCardSection(
          title: 'Câu chuyện',
          child: Text(
            'Phương Loan Bakery được xây dựng từ tình yêu bánh thủ công. Chúng tôi tập trung vào chất lượng nguyên liệu, quy trình kỹ lưỡng và trải nghiệm thân thiện.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ),
        const Gap(AppSpacing.md),
        const PageCardSection(
          title: 'Hệ thống chi nhánh',
          child: Column(
            children: [
              PageMetaRow(
                icon: Icons.location_on_rounded,
                label: 'Quảng Ngãi',
                value: 'ĐT624, TT. Chợ Chùa, Nghĩa Hành, Quảng Ngãi',
              ),
              Gap(AppSpacing.sm),
              PageMetaRow(
                icon: Icons.schedule_rounded,
                label: 'Giờ mở cửa',
                value: 'Thứ 2 - Chủ nhật: 8:00 - 21:00',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MembershipPageBody extends StatelessWidget {
  const MembershipPageBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PageCardSection(
          title: 'Hạng thành viên',
          child: Column(
            children: const [
              _MembershipTierTile(
                name: 'Bạc',
                points: '0 - 299 điểm',
                discount: 'Giảm 3%',
              ),
              Gap(AppSpacing.md),
              _MembershipTierTile(
                name: 'Vàng',
                points: '300 - 899 điểm',
                discount: 'Giảm 7%',
              ),
              Gap(AppSpacing.md),
              _MembershipTierTile(
                name: 'Bạch kim',
                points: 'Từ 900 điểm',
                discount: 'Giảm 12%',
              ),
            ],
          ),
        ),
        const Gap(AppSpacing.md),
        const PageSectionListBody(sections: membershipPageSections),
      ],
    );
  }
}

class _MembershipTierTile extends StatelessWidget {
  const _MembershipTierTile({
    required this.name,
    required this.points,
    required this.discount,
  });

  final String name;
  final String points;
  final String discount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.28),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                const Gap(AppSpacing.xxs),
                Text(points, style: TextStyle(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              color: scheme.primary.withValues(alpha: 0.12),
            ),
            child: Text(
              discount,
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StorePageBody extends StatelessWidget {
  const StorePageBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageCardSection(
      title: 'Thông tin cửa hàng',
      child: Column(
        children: [
          PageMetaRow(
            icon: Icons.location_on_rounded,
            label: 'Địa chỉ',
            value: '2QXG+RXV, ĐT624, TT. Chợ Chùa, Nghĩa Hành, Quảng Ngãi',
          ),
          Gap(AppSpacing.sm),
          PageMetaRow(
            icon: Icons.phone_rounded,
            label: 'Điện thoại',
            // The shop hotline, same number as the web footer and policies.
            value: '1900 779907',
          ),
          Gap(AppSpacing.sm),
          PageMetaRow(
            icon: Icons.schedule_rounded,
            label: 'Giờ mở cửa',
            value: '08:00 - 21:00 (Thứ Hai - Chủ Nhật)',
          ),
        ],
      ),
    );
  }
}

class ShippingPageBody extends StatelessWidget {
  const ShippingPageBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        PageCardSection(
          title: 'Bảng phí giao hàng',
          child: Column(
            children: [
              PageMetaRow(
                icon: Icons.local_shipping_rounded,
                label: 'Trong bán kính 10km từ cửa hàng',
                value: '2 - 4 tiếng | 20.000đ - 35.000đ | Miễn phí từ 500.000đ',
              ),
              Gap(AppSpacing.sm),
              PageMetaRow(
                icon: Icons.local_shipping_rounded,
                label: 'Các khu vực còn lại của Quảng Ngãi',
                value: '4 - 8 tiếng | 40.000đ - 60.000đ | Miễn phí từ 500.000đ',
              ),
              Gap(AppSpacing.sm),
              PageMetaRow(
                icon: Icons.local_shipping_rounded,
                label: 'Tỉnh thành lân cận',
                value: '1 - 2 ngày | 60.000đ - 100.000đ | Liên hệ tư vấn',
              ),
            ],
          ),
        ),
        Gap(AppSpacing.md),
        PageSectionListBody(sections: shippingPageSections),
      ],
    );
  }
}
