import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'models.dart';
import 'screens/admin_shell.dart';
import 'screens/status_screens.dart';
import 'screens/user_shell.dart';
import 'screens/welcome_screen.dart';
import 'services.dart';

/// Decides which screen to show: welcome, waiting for approval, user app or admin app.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const SplashScreen();
        final user = snap.data;
        if (user == null) return const WelcomeScreen();

        return StreamBuilder<AppUser?>(
          stream: Svc.userStream(user.uid),
          builder: (context, s) {
            if (s.hasError) {
              return StatusScreen(
                icon: Icons.error_outline,
                title: 'Something went wrong',
                message: friendlyError(s.error!),
              );
            }
            final me = s.data;
            if (me == null) return const SplashScreen();
            switch (me.status) {
              case 'approved':
                return me.isAdmin ? AdminShell(me: me) : UserShell(me: me);
              case 'pending':
                return const StatusScreen(
                  icon: Icons.hourglass_top,
                  title: 'Waiting for approval',
                  message:
                      'Your profile has been sent to the admin. You can use the app as soon as it is approved.',
                );
              case 'rejected':
                return const StatusScreen(
                  icon: Icons.block,
                  title: 'Profile not approved',
                  message:
                      'The admin did not approve your profile. Please contact the admin for help.',
                );
              default:
                return const StatusScreen(
                  icon: Icons.block,
                  title: 'Account removed',
                  message: 'Your account was removed by the admin.',
                );
            }
          },
        );
      },
    );
  }
}
