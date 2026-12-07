import 'package:flutter_riverpod/flutter_riverpod.dart';

class NavigationNotifier extends Notifier<int> {

  @override
  int build() {
    return 0; // Default page: Home
  }

  void changeTab(int index) {
    state = index;
  }
}

final navigationProvider =
NotifierProvider<NavigationNotifier, int>(
  NavigationNotifier.new,
);
