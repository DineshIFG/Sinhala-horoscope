import 'package:flutter/widgets.dart';

import '../data/profile_store.dart';

/// Gives every screen access to the saved profiles.
class AppScope extends InheritedNotifier<ProfileStore> {
  const AppScope({super.key, required ProfileStore store, required super.child})
      : super(notifier: store);

  static ProfileStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
