import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom-bar tabs of the customer shell, in bar order.
abstract final class MainTab {
  static const int home = 0;
  static const int search = 1;
  static const int wishlist = 2;
  static const int account = 3;
}

/// The latest tap on the tab that was already open; [serial] makes every tap
/// a new value. The tab's screen reacts, e.g. home scrolls back to the top.
typedef TabReselect = ({int tab, int serial});

class TabReselectController extends AutoDisposeNotifier<TabReselect?> {
  @override
  TabReselect? build() => null;

  void reselect(int tab) =>
      state = (tab: tab, serial: (state?.serial ?? 0) + 1);
}
