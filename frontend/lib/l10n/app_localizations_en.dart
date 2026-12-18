// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ServiFlow';

  @override
  String get loginTitle => 'Welcome Back';

  @override
  String get loginSubtitle => 'Sign in to book trusted home services';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle => 'Join ServiFlow in seconds';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get newPasswordOptionalLabel => 'New Password (optional)';

  @override
  String get nameLabel => 'Full Name';

  @override
  String get phoneLabel => 'Phone Number (10 digits)';

  @override
  String get loginButton => 'Log In';

  @override
  String get registerButton => 'Create Account';

  @override
  String get logoutButton => 'Log Out';

  @override
  String get saveProfileButton => 'Save Changes';

  @override
  String get noAccountPrompt => 'Don\'t have an account? Register';

  @override
  String get haveAccountPrompt => 'Already have an account? Log In';

  @override
  String get navHome => 'Home';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navProfile => 'Profile';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navServices => 'Services';

  @override
  String get searchHint => 'Search services (e.g. AC, plumbing)...';

  @override
  String get recentSearches => 'Recent Searches';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get allCategory => 'All';

  @override
  String get bookNow => 'Book Now';

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String get selectDate => 'Select Date';

  @override
  String get selectTimeSlot => 'Select Time Slot';

  @override
  String get takenLabel => 'Booked';

  @override
  String get addressLabel => 'Service Address';

  @override
  String get notesLabel => 'Notes for Technician (optional)';

  @override
  String get bookingConfirmedTitle => 'Booking Confirmed!';

  @override
  String get bookingConfirmedSubtitle =>
      'Your request is pending admin approval.';

  @override
  String get viewBookings => 'View My Bookings';

  @override
  String get tabUpcoming => 'Upcoming';

  @override
  String get tabCompleted => 'Completed';

  @override
  String get tabCancelled => 'Cancelled';

  @override
  String get cancelBooking => 'Cancel Booking';

  @override
  String get cancelConfirmTitle => 'Cancel this booking?';

  @override
  String get cancelConfirmBody =>
      'Only pending bookings can be cancelled. This action frees your slot.';

  @override
  String get keepBooking => 'Keep';

  @override
  String get yesCancel => 'Yes, Cancel';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get offlineBanner =>
      'Offline — showing saved data. Booking actions are disabled.';

  @override
  String get retryButton => 'Retry';

  @override
  String get emptyServices => 'No services found';

  @override
  String get emptyBookings => 'No bookings in this tab';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageTitle => 'Language';

  @override
  String get adminDashboardTitle => 'Admin Dashboard';

  @override
  String get manageServicesTitle => 'Services Manager';

  @override
  String get manageBookingsTitle => 'Bookings Manager';

  @override
  String get approveAction => 'Approve';

  @override
  String get rejectAction => 'Reject';

  @override
  String get completeAction => 'Complete';

  @override
  String get addService => 'Add Service';

  @override
  String get editService => 'Edit Service';

  @override
  String get deleteService => 'Deactivate Service';

  @override
  String get inactiveBadge => 'Inactive';

  @override
  String get slotTakenError => 'That slot was just taken, pick another.';

  @override
  String get cannotReachServer =>
      'Cannot reach server. Check your connection and try again.';
}
