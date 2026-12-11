import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import 'app/app.dart';
import 'app/session_scope.dart';
import 'core/network/api_constants.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Stripe.publishableKey = ApiConstants.stripePublishableKey;
  Stripe.urlScheme = 'lockedin';
  runApp(const SessionScope(child: LockedInApp()));
}
