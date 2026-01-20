import 'package:flutter/material.dart';

enum AppFlavor { royalGroup, seaPalace }

class AppConfig {
  final String appName;
  final AppFlavor flavor;
  final String apiBaseUrl;

  AppConfig({
    required this.appName,
    required this.flavor,
    required this.apiBaseUrl,
  });
}

class AppConfigProvider extends InheritedWidget {
  final AppConfig config;

  const AppConfigProvider({
    super.key,
    required this.config,
    required super.child,
  });

  static AppConfig? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppConfigProvider>()?.config;
  }

  @override
  bool updateShouldNotify(covariant AppConfigProvider oldWidget) {
    return config != oldWidget.config;
  }
}
