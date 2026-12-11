/// Changes sent to `PATCH /api/customers`. A null field is left unchanged.
class ProfileUpdate {
  const ProfileUpdate({
    this.firstname,
    this.lastname,
    this.phone,
    this.email,
    this.currentPassword,
  });

  final String? firstname;
  final String? lastname;

  /// International format (+33612345678). An empty string removes it.
  final String? phone;

  /// A new email is only applied once confirmed from the emailed link.
  final String? email;

  /// Required by the backend when [email] differs from the current one.
  final String? currentPassword;

  bool get isEmpty =>
      firstname == null &&
      lastname == null &&
      phone == null &&
      email == null &&
      currentPassword == null;
}
