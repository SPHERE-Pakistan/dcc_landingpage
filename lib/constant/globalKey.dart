import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class KeyConstants {
  const KeyConstants._();

  static const String accessToken = 'token';
  static const String userId      = 'id';
}
