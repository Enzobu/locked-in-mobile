import '../config/app_config.dart';

class ApiConstants {
  ApiConstants._();

  /// Root URL of the API, from `config/<env>.json` (#105). No default value.
  static String get baseUrl => AppConfig.current.apiBaseUrl;

  /// Stripe publishable key, from `config/<env>.json` (#105).
  static String get stripePublishableKey =>
      AppConfig.current.stripePublishableKey;

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 15);

  // Endpoints
  static const reservations = '/api/reservations';
  static String reservationById(int id) => '/api/reservations/$id';
  static String customerIri(int id) => '/api/customers/$id';
  static String lockerIri(int id) => '/api/lockers/$id';
  static String lockerById(int id) => '/api/lockers/$id';
  static String customerMe = '/api/customers/me';

  // Locker endpoints
  static String openLocker(int id) => '/api/locker/$id/open';

  // Payment endpoints
  static const paymentIntents = '/api/payments/intents';
  static String closeReservation(int id) => '/api/reservations/$id/close';
}
