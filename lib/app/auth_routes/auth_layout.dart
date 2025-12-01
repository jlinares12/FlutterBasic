import 'package:flutter/cupertino.dart';
import 'package:flutter_bootstrap/app/auth_routes/sign_in_route.dart';

import '../auth_service.dart';
import '../main_routes/loading_page.dart';
import '../main_routes/task_list.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    this.pageIfNotConnected,
  });

  final Widget? pageIfNotConnected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: authService,
      builder: (context, authService, child) {
        return StreamBuilder(
          stream: authService.authStateChanges,
          builder: (context, snapshot) {
            Widget widget;
            if (snapshot.connectionState == ConnectionState.waiting) {
              widget = AppLoadingPage();
            } else if (snapshot.hasData) {
              widget = const TaskList();
            } else {
              widget = pageIfNotConnected ?? const LoginPage();
            }
            return widget;
          },
        );
      },
    );
  }
}
