import '../models/checkout_options.dart';

/// Signed-in customer, until the profile API exists.
class MockAccount {
  MockAccount._();

  static const name = 'John Olamide';
  static const handle = '@johnolamide';
  static const email = 'johnola@gmail.com';
  static const card = SavedCard(brand: 'Visa', last4: '4242');

  static String get initials =>
      name.split(' ').where((w) => w.isNotEmpty).map((w) => w[0]).join();
}
