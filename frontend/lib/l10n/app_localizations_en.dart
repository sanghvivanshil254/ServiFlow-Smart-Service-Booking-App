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
  String get loginSubtitle => 'Sign in to your job book';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle => 'Open your job book in seconds';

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
  String get navBookings => 'My jobs';

  @override
  String get navProfile => 'Me';

  @override
  String get navDashboard => 'Board';

  @override
  String get navServices => 'Rate card';

  @override
  String get navAdminJobs => 'Jobs';

  @override
  String get searchHint => 'leaking tap, fan noise...';

  @override
  String get recentSearches => 'Recent Searches';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get allCategory => 'All';

  @override
  String get bookNow => 'Book now';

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
  String get bookingConfirmedTitle => 'Your job card';

  @override
  String get bookingConfirmedSubtitle => 'Dispatcher is reviewing';

  @override
  String get viewBookings => 'Track this job';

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
  String get emptyServices =>
      'Toolbox is empty. Nothing broken yet, touch wood.';

  @override
  String get emptyBookings => 'Toolbox is empty. No jobs in this tab yet.';

  @override
  String get appearanceTitle => 'Shift Theme';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeLight => 'Day shift';

  @override
  String get themeDark => 'Night shift';

  @override
  String get languageTitle => 'Language';

  @override
  String get adminDashboardTitle => 'Dispatch Board';

  @override
  String get manageServicesTitle => 'Rate card';

  @override
  String get manageBookingsTitle => 'Jobs';

  @override
  String get approveAction => 'Approve';

  @override
  String get rejectAction => 'Reject';

  @override
  String get completeAction => 'Complete';

  @override
  String get addService => 'New service';

  @override
  String get editService => 'Edit Service';

  @override
  String get deleteService => 'Deactivate Service';

  @override
  String get inactiveBadge => 'OFF SHELF';

  @override
  String get slotTakenError => 'That slot was just taken, pick another.';

  @override
  String get cannotReachServer =>
      'Cannot reach server. Check your connection and try again.';

  @override
  String valFieldRequired(String label) {
    return '$label is required';
  }

  @override
  String get valEmailRequired => 'Email is required';

  @override
  String get valEmailInvalid => 'Enter a valid email address';

  @override
  String get valPasswordRequired => 'Password is required';

  @override
  String get valPasswordRule => 'Use at least 8 characters including a number';

  @override
  String get valPhoneInvalid => 'Phone number must be exactly 10 digits';

  @override
  String valPositiveNumber(String label) {
    return '$label must be greater than 0';
  }

  @override
  String valPositiveInt(String label) {
    return '$label must be a positive whole number';
  }

  @override
  String get valAddressMin =>
      'Enter a complete service address (min 5 characters)';

  @override
  String get valDescriptionMin => 'Description must be at least 5 characters';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String deactivateConfirmBody(String title) {
    return 'Deactivate \"$title\"? Past bookings remain intact.';
  }

  @override
  String notePrefix(String notes) {
    return 'Note: $notes';
  }

  @override
  String noServicesMatch(String query) {
    return 'No services match \"$query\"';
  }

  @override
  String get toolboxEmptyTitle =>
      'Toolbox is empty. Nothing broken yet, touch wood.';

  @override
  String get jobCardHeader => 'JOB CARD';

  @override
  String get whenLabel => 'WHEN';

  @override
  String get whereLabel => 'WHERE';

  @override
  String get showToPro => 'SHOW THIS TO YOUR PRO';

  @override
  String get dispatcherReviewing => 'Dispatcher is reviewing';

  @override
  String get trackThisJob => 'Track this job';

  @override
  String get backHome => 'Back home';

  @override
  String get pipelineTitle => 'Track the job';

  @override
  String get stageRequested => 'Requested';

  @override
  String get stageDispatcherApproved => 'Dispatcher approved';

  @override
  String get stageScheduled => 'Pro scheduled';

  @override
  String get stageFixed => 'Fixed';

  @override
  String get stageRateYourPro => 'RATE YOUR PRO';

  @override
  String get cancelOnlyPendingHint => 'Cancel is only possible while pending';

  @override
  String greetingNamaste(String name) {
    return 'Namaste, $name';
  }

  @override
  String get homeHeadlineLead => 'What\'s broken';

  @override
  String get homeHeadlineAccent => 'at home today?';

  @override
  String get orTapRoom => 'OR TAP THE ROOM';

  @override
  String get quickJobs => 'QUICK JOBS';

  @override
  String get browseByTrade => 'Browse by trade';

  @override
  String get pickWhatsWrong => 'Pick what\'s going wrong';

  @override
  String fixesCount(int count) {
    return '$count FIXES';
  }

  @override
  String get roomKitchen => 'Kitchen';

  @override
  String get roomBathroom => 'Bathroom';

  @override
  String get roomLiving => 'Living room';

  @override
  String get roomBedroom => 'Bedroom';

  @override
  String get allRoomsBack => 'All rooms';

  @override
  String get whenProCome => 'When can the pro come by?';

  @override
  String get whereProCome => 'Where should the pro come?';

  @override
  String get periodMorning => 'MORNING';

  @override
  String get periodAfternoon => 'AFTERNOON';

  @override
  String get periodEvening => 'EVENING';

  @override
  String lockSlotCta(String date, String time) {
    return 'Lock $date · $time →';
  }

  @override
  String get selectSlotFirst => 'Pick a time slot first';

  @override
  String get dispatchBoardHeader => 'DISPATCH BOARD';

  @override
  String get swipeHint => 'SWIPE → APPROVE · ← REJECT';

  @override
  String get swipeCompleteHint => 'SWIPE → COMPLETE · ← REJECT';

  @override
  String get rateCardSubtitle => 'What\'s on your shelf';

  @override
  String get onShelf => 'ON SHELF';

  @override
  String get offShelf => 'OFF SHELF';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldPriceInr => 'Price (INR)';

  @override
  String get fieldDurationMins => 'Duration (mins)';

  @override
  String get fieldImageUrl => 'Image URL';

  @override
  String get fieldDescription => 'Description';

  @override
  String get specTrade => 'TRADE';

  @override
  String get specDuration => 'DURATION';

  @override
  String get specRate => 'RATE';

  @override
  String get aboutThisJob => 'JOB DETAILS';

  @override
  String get bookingSummaryLabel => 'JOB SUMMARY';

  @override
  String get selectSlotButtonHint => 'Pick a time slot to lock';

  @override
  String get workerIdHeader => 'JOB BOOK ID';

  @override
  String get profileEditHeader => 'CONTACT DETAILS';

  @override
  String get roleCustomer => 'CUSTOMER';

  @override
  String get roleAdmin => 'ADMIN';

  @override
  String get counterDone => 'Done';

  @override
  String get tapCounterHint => 'TAP A COUNTER TO FILTER JOBS';

  @override
  String serviceNumberFallback(String id) {
    return 'Service #$id';
  }

  @override
  String get customerFallback => 'Customer';

  @override
  String barcodeSemanticLabel(String code) {
    return 'Barcode $code';
  }

  @override
  String get toolboxSemanticsLabel => 'Toolbox illustration';

  @override
  String notificationBookingStatusTitle(String status) {
    return 'Booking $status';
  }

  @override
  String notificationBookingStatusBody(String service, String status) {
    return 'Your booking for $service is now $status.';
  }

  @override
  String get addToBag => 'Add to bag';

  @override
  String get addedToBag => 'In bag';

  @override
  String bookSelectedCta(int count) {
    return 'Book $count';
  }

  @override
  String selectedServicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs selected',
      one: '1 job selected',
    );
    return '$_temp0';
  }

  @override
  String get clearBag => 'Clear bag';

  @override
  String moreServicesCount(int count) {
    return '+$count more';
  }

  @override
  String bundleSummaryCount(int count, String duration) {
    return '$count SERVICES · $duration';
  }

  @override
  String toggleServiceSelection(String title) {
    return 'Select $title';
  }

  @override
  String get totalLabel => 'TOTAL';

  @override
  String get jobBagTitle => 'Your Job Bag';

  @override
  String get reviewBagHint => 'Tap to review & edit';

  @override
  String removeService(String title) {
    return 'Remove $title';
  }

  @override
  String get pickDateAndSlot => 'Pick date & slot →';

  @override
  String get appTourReplay => 'App tour';

  @override
  String get appTourReplaySub => 'Walk through every feature step-by-step';

  @override
  String tourStepBadge(int current, int total) {
    return 'STEP $current OF $total';
  }

  @override
  String get tourSkip => 'Skip tour';

  @override
  String get tourNext => 'Next →';

  @override
  String get tourDone => 'Got it!';

  @override
  String get tourBack => 'Back';

  @override
  String get tourCustSearchTitle => 'Search by symptom or service';

  @override
  String get tourCustSearchBody =>
      'Type what went wrong (like \"leaking tap\" or \"AC\") for smart ranked suggestions and recent searches.';

  @override
  String get tourCustRoomsTitle => 'Tap where it hurts';

  @override
  String get tourCustRoomsBody =>
      'Pick Kitchen, Bathroom, Living room, or Bedroom to jump straight to fixes for that room.';

  @override
  String get tourCustBagTitle => 'Select multiple services (+)';

  @override
  String get tourCustBagBody =>
      'Tap + on any card across rooms or categories to add jobs to your Job Bag. Each booked service still gets its own ticket for easy single cancellation.';

  @override
  String get tourCustTradesTitle => 'Filter by trade';

  @override
  String get tourCustTradesBody =>
      'Switch trade chips anytime to narrow services by Plumbing, Electrical, Home Cleaning, and more.';

  @override
  String get tourCustBookTitle => 'Inspect details & lock a slot';

  @override
  String get tourCustBookBody =>
      'Tap any card to check duration and price, then pick a date on the tape ruler and an open hourly slot. Taken slots appear hatched and locked.';

  @override
  String get tourCustJobsTitle => 'Track live progress or cancel';

  @override
  String get tourCustJobsBody =>
      'Open My jobs to view every ticket\'s pipeline tracker (Requested → Approved → Scheduled → Fixed) or cancel pending jobs in one tap.';

  @override
  String get tourAdminBoardTitle => 'Live Dispatch Board';

  @override
  String get tourAdminBoardBody =>
      'Split-flap counters show Pending, Approved, Done, Rejected, and Cancelled jobs at a glance. Tap any tile to open that filtered queue.';

  @override
  String get tourAdminRateTitle => 'Manage your Rate Card';

  @override
  String get tourAdminRateBody =>
      'Add new services, update prices or durations, and toggle On shelf / Off shelf without breaking historical bookings.';

  @override
  String get tourAdminJobsTitle => 'Swipe to dispatch jobs';

  @override
  String get tourAdminJobsBody =>
      'Swipe right to approve or complete a booking, swipe left to reject, or tap the action buttons. Invalid status transitions are blocked.';

  @override
  String get tourAdminProfileTitle => 'Theme, language & replay tour';

  @override
  String get tourAdminProfileBody =>
      'Switch between Day shift and Night shift, change English or Gujarati anytime, or replay this walkthrough from Me.';

  @override
  String get quickDemoLoginLabel => 'QUICK DEMO LOGIN';

  @override
  String get demoUserLabel => 'Demo User';

  @override
  String get demoAdminLabel => 'Demo Admin';
}
