/// Business details shown to customers. Fill these in with the client's real
/// contact details; an empty value hides it from the app.
class AppConfig {
  static const supportEmail = '';
  static const supportPhone = '';

  static String get supportText {
    final parts = [supportEmail, supportPhone].where((s) => s.isNotEmpty).join(' · ');
    return parts.isEmpty ? 'Help ke liye restaurant se rabta karein.' : 'Support: $parts';
  }
}
