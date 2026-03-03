// class DeepLinkService {
//   final FirebaseDynamicLinks _dynamicLinks;
//   Uri? _deepLinkIsActive;
//   DeepLinkService(this._dynamicLinks);

//   Future<void> initDynamicLinks() async {
//     final response = await _dynamicLinks.getInitialLink();
//     _deepLinkIsActive = response?.link;
//     final dyanamicLinkData = response?.link;
//     if (dyanamicLinkData != null) {
//       final String? mode = dyanamicLinkData.queryParameters['mode'];
//       final String? oobCode = dyanamicLinkData.queryParameters['oobCode'];
//       if (mode == 'resetPassword' && oobCode != null) {
//         handleDeepLink(oobCode);
//       }
//     }
//     _dynamicLinks.onLink.listen((PendingDynamicLinkData? event) {
//       final Uri? deepLink = event?.link;
//       if (deepLink != null) {
//         final String? mode = deepLink.queryParameters['mode'];
//         final String? oobCode = deepLink.queryParameters['oobCode'];
//         if (mode == 'resetPassword' && oobCode != null) {
//           handleDeepLink(oobCode);
//         }
//       }
//     });
//   }

//   Uri? get getInitialDeepLink => _deepLinkIsActive;

//   void handleDeepLink(String code) {
//     final context = RouteGenerator.navigatorKey.currentContext;

//     if (context != null) {
//       debugPrint('Navigating to reset password with code: $code');
//       Navigator.pushNamedAndRemoveUntil(
//           context, Routes.resetPassword, (route) => false,
//           arguments: code);
//     } else {
//       debugPrint('Navigation failed: Context is null');
//     }
//   }
// }
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uni_links5/uni_links.dart';
import 'package:wac_sports/config/routes/route_generator.dart';

import '../../../config/routes/routes.dart';

class DeepLinkService {
  Uri? _initialLink;
  StreamSubscription? _sub;

  Future<void> init() async {
    try {
      _initialLink = await getInitialUri();
      _handleLink(_initialLink);

      _sub = uriLinkStream.listen((Uri? uri) {
        _handleLink(uri);
      }, onError: (err) {
        debugPrint("Deep link error: $err");
      });
    } catch (e) {
      debugPrint("Deep link init error: $e");
    }
  }

  Uri? get getInitialDeepLink => _initialLink;

  void _handleLink(Uri? uri) {
    if (uri == null) return;

    debugPrint("Handling deep link: $uri");

    if (uri.pathSegments.contains('reset')) {
      final oobCode = uri.queryParameters['oobCode'];
      if (oobCode != null) {
        // Save somewhere or directly navigate
        WidgetsBinding.instance.addPostFrameCallback((_) {
          RouteGenerator.navigatorKey.currentState?.pushNamed(
            Routes.resetPassword,
            arguments: oobCode,
          );
        });
      }
    }
  }

  void dispose() {
    _sub?.cancel();
  }
}
