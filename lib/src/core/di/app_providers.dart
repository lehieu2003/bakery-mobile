import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bakery_mobile/src/features/admin/dashboard/presentation/controllers/dashboard_view_model.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/controllers/order_detail_view_model.dart';
import 'package:bakery_mobile/src/features/admin/orders/presentation/controllers/orders_admin_view_model.dart';
import 'package:bakery_mobile/src/features/app_guard/presentation/controllers/app_guard_view_model.dart';
import 'package:bakery_mobile/src/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:bakery_mobile/src/features/addresses/presentation/controllers/addresses_view_model.dart';
import 'package:bakery_mobile/src/features/blog/presentation/controllers/blog_view_model.dart';
import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:bakery_mobile/src/features/cart/presentation/controllers/cart_view_model.dart';
import 'package:bakery_mobile/src/features/catalog/domain/made_to_order.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/controllers/category_view_model.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/controllers/home_view_model.dart';
import 'package:bakery_mobile/src/features/catalog/presentation/controllers/search_view_model.dart';
import 'package:bakery_mobile/src/features/membership/presentation/controllers/membership_view_model.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/controllers/main_tab_controller.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_router.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_startup.dart';
import 'package:bakery_mobile/src/features/notifications/presentation/controllers/notifications_view_model.dart';
import 'package:bakery_mobile/src/features/onboarding/presentation/controllers/onboarding_view_model.dart';
import 'package:bakery_mobile/src/features/orders/presentation/controllers/orders_view_model.dart';
import 'package:bakery_mobile/src/features/reviews/presentation/controllers/reviews_view_model.dart';
import 'package:bakery_mobile/src/features/wishlist/presentation/controllers/wishlist_view_model.dart';

final addressesViewModelProvider =
    NotifierProvider<AddressesViewModel, AddressesState>(
      AddressesViewModel.new,
    );
final appStartupProvider = NotifierProvider<AppStartupController, bool>(
  AppStartupController.new,
);
final appRouterProvider = Provider<GoRouter>(buildAppRouter);
final tabReselectProvider =
    NotifierProvider.autoDispose<TabReselectController, TabReselect?>(
      TabReselectController.new,
    );

/// Opens a web link outside the app (the phone's browser); `false` when no
/// app can open it. Tests replace it to see what would open.
typedef ExternalUrlOpener = Future<bool> Function(Uri uri);
final externalUrlOpenerProvider = Provider<ExternalUrlOpener>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
final authViewModelProvider = NotifierProvider<AuthViewModel, AuthState>(
  AuthViewModel.new,
);
final onboardingViewModelProvider =
    NotifierProvider<OnboardingViewModel, OnboardingState>(
      OnboardingViewModel.new,
    );
final appGuardViewModelProvider =
    NotifierProvider<AppGuardViewModel, AppGuardState>(AppGuardViewModel.new);
final cartViewModelProvider = NotifierProvider<CartViewModel, CartState>(
  CartViewModel.new,
);

/// Root slug of every category id, from the public category tree: tells a
/// cake baked to order from an ingredient (see `isMadeToOrder`). Loaded once
/// and kept for the session.
final categoryRootSlugsProvider = FutureProvider<Map<String, String>>((
  ref,
) async {
  final roots = await ref.watch(catalogRepositoryProvider).getCategories();
  return rootSlugByCategoryId(roots);
});
final membershipViewModelProvider =
    NotifierProvider<MembershipViewModel, MembershipState>(
      MembershipViewModel.new,
    );
final notificationsViewModelProvider =
    NotifierProvider<NotificationsViewModel, NotificationsState>(
      NotificationsViewModel.new,
    );
final ordersViewModelProvider = NotifierProvider<OrdersViewModel, OrdersState>(
  OrdersViewModel.new,
);

final homeViewModelProvider = NotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);

final searchViewModelProvider = NotifierProvider<SearchViewModel, SearchState>(
  SearchViewModel.new,
);

/// Products of one category screen; family arg is the root category id.
/// Disposed with the screen so every visit starts fresh.
final categoryViewModelProvider = NotifierProvider.autoDispose
    .family<CategoryViewModel, CategoryState, String>(CategoryViewModel.new);

final blogViewModelProvider = NotifierProvider<BlogViewModel, BlogState>(
  BlogViewModel.new,
);

final reviewsViewModelProvider =
    NotifierProvider.family<ReviewsViewModel, ReviewsState, String>(
      ReviewsViewModel.new,
    );
final wishlistViewModelProvider =
    NotifierProvider<WishlistViewModel, WishlistState>(WishlistViewModel.new);

final dashboardViewModelProvider =
    NotifierProvider<DashboardViewModel, DashboardState>(
      DashboardViewModel.new,
    );
final ordersAdminViewModelProvider =
    NotifierProvider<OrdersAdminViewModel, OrdersAdminState>(
      OrdersAdminViewModel.new,
    );
final orderDetailViewModelProvider =
    NotifierProvider.family<OrderDetailViewModel, OrderDetailState, String>(
      OrderDetailViewModel.new,
    );
