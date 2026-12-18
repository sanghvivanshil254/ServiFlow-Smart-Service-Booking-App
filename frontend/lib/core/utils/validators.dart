import 'package:serviflow/l10n/app_localizations.dart';

class Validators {
  static final _emailRegex = RegExp(r'^[\w\.\-+]+@[\w\-]+(\.[\w\-]+)+$');
  static final _digitRegex = RegExp(r'\d');

  static String? requiredField(
    String? value, {
    String label = 'This field',
    AppLocalizations? l10n,
  }) {
    if (value == null || value.trim().isEmpty) {
      return l10n?.valFieldRequired(label) ?? '$label is required';
    }
    return null;
  }

  static String? email(String? value, {AppLocalizations? l10n}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n?.valEmailRequired ?? 'Email is required';
    if (!_emailRegex.hasMatch(v)) {
      return l10n?.valEmailInvalid ?? 'Enter a valid email address';
    }
    return null;
  }

  static String? password(
    String? value, {
    bool optional = false,
    AppLocalizations? l10n,
  }) {
    final v = value ?? '';
    if (v.isEmpty) {
      return optional ? null : (l10n?.valPasswordRequired ?? 'Password is required');
    }
    if (v.length < 8 || !_digitRegex.hasMatch(v)) {
      return l10n?.valPasswordRule ?? 'Use at least 8 characters including a number';
    }
    return null;
  }

  static String? phone(String? value, {AppLocalizations? l10n}) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      return l10n?.valPhoneInvalid ?? 'Phone number must be exactly 10 digits';
    }
    return null;
  }

  static String? positiveNumber(
    String? value, {
    String label = 'Value',
    AppLocalizations? l10n,
  }) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return l10n?.valPositiveNumber(label) ?? '$label must be greater than 0';
    }
    return null;
  }

  static String? positiveInt(
    String? value, {
    String label = 'Value',
    AppLocalizations? l10n,
  }) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return l10n?.valPositiveInt(label) ?? '$label must be a positive whole number';
    }
    return null;
  }
}
