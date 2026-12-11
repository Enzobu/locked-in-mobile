import 'legal_document.dart';

class RegistrationRequest {
  const RegistrationRequest({
    required this.email,
    required this.password,
    required this.firstname,
    required this.lastname,
    required this.acceptedDocuments,
  });

  final String email;
  final String password;
  final String firstname;
  final String lastname;

  /// Documents displayed to the user and accepted, in their current version.
  final List<LegalDocument> acceptedDocuments;
}
