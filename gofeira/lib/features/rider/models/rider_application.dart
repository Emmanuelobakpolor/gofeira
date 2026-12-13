/// Details a rider gives at sign-up, carried through the signup screens
/// until the rider API exists.
class RiderApplication {
  const RiderApplication({
    required this.fullName,
    required this.phone,
    required this.email,
  });

  /// As it appears on the rider's identity document.
  final String fullName;

  /// Local number without the country code, e.g. "803 456 7801".
  final String phone;
  final String email;

  /// "+234 803 456 7801"
  String get internationalPhone => '+234 $phone';

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;
}
