import 'package:flutter/material.dart';

abstract interface class DonorNavigation {
  void openRequest(int id);
  void openConfirmation(int id);
  void openRegister();
  void back();
  void home();
}

class AppNavigation implements DonorNavigation {
  final key = GlobalKey<NavigatorState>();
  @override
  void openRequest(int id) =>
      key.currentState?.restorablePushNamed('/request', arguments: id);
  @override
  void openConfirmation(int id) =>
      key.currentState?.restorablePushNamed('/confirmation', arguments: id);
  @override
  void openRegister() => key.currentState?.restorablePushNamed('/register');
  @override
  void back() => key.currentState?.maybePop();
  @override
  void home() => key.currentState?.popUntil((route) => route.isFirst);
}
