import 'package:flutter/widgets.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

/// How far the centre cart button rises above the bottom bar: half of a
/// 56dp floating action button docked on the bar's edge.
const double shellFabOverhang = 28;

/// Bottom padding for a scrolling tab of `MainLayout`, so its last item
/// stops above the bottom bar and the raised cart button.
///
/// `MainLayout` extends its body under the bar, which hands the tabs the
/// bar's height (and the system navigation inset) as bottom padding. A
/// list that sets its own padding loses that inset unless it adds this.
double shellBottomClearance(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom + shellFabOverhang + AppSpacing.lg;
