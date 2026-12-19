import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('gu')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ServiFlow'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your job book'**
  String get loginSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open your job book in seconds'**
  String get registerSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @newPasswordOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password (optional)'**
  String get newPasswordOptionalLabel;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (10 digits)'**
  String get phoneLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerButton;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logoutButton;

  /// No description provided for @saveProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveProfileButton;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get noAccountPrompt;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log In'**
  String get haveAccountPrompt;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBookings.
  ///
  /// In en, this message translates to:
  /// **'My jobs'**
  String get navBookings;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navProfile;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get navDashboard;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Rate card'**
  String get navServices;

  /// No description provided for @navAdminJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get navAdminJobs;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'leaking tap, fan noise...'**
  String get searchHint;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent Searches'**
  String get recentSearches;

  /// No description provided for @suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestions;

  /// No description provided for @allCategory.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategory;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get bookNow;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get confirmBooking;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @selectTimeSlot.
  ///
  /// In en, this message translates to:
  /// **'Select Time Slot'**
  String get selectTimeSlot;

  /// No description provided for @takenLabel.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get takenLabel;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Service Address'**
  String get addressLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes for Technician (optional)'**
  String get notesLabel;

  /// No description provided for @bookingConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your job card'**
  String get bookingConfirmedTitle;

  /// No description provided for @bookingConfirmedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dispatcher is reviewing'**
  String get bookingConfirmedSubtitle;

  /// No description provided for @viewBookings.
  ///
  /// In en, this message translates to:
  /// **'Track this job'**
  String get viewBookings;

  /// No description provided for @tabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tabUpcoming;

  /// No description provided for @tabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tabCompleted;

  /// No description provided for @tabCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tabCancelled;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel Booking'**
  String get cancelBooking;

  /// No description provided for @cancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancelConfirmTitle;

  /// No description provided for @cancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Only pending bookings can be cancelled. This action frees your slot.'**
  String get cancelConfirmBody;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keepBooking;

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, Cancel'**
  String get yesCancel;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing saved data. Booking actions are disabled.'**
  String get offlineBanner;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @emptyServices.
  ///
  /// In en, this message translates to:
  /// **'Toolbox is empty. Nothing broken yet, touch wood.'**
  String get emptyServices;

  /// No description provided for @emptyBookings.
  ///
  /// In en, this message translates to:
  /// **'Toolbox is empty. No jobs in this tab yet.'**
  String get emptyBookings;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift Theme'**
  String get appearanceTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Day shift'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Night shift'**
  String get themeDark;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispatch Board'**
  String get adminDashboardTitle;

  /// No description provided for @manageServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate card'**
  String get manageServicesTitle;

  /// No description provided for @manageBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get manageBookingsTitle;

  /// No description provided for @approveAction.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveAction;

  /// No description provided for @rejectAction.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectAction;

  /// No description provided for @completeAction.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get completeAction;

  /// No description provided for @addService.
  ///
  /// In en, this message translates to:
  /// **'New service'**
  String get addService;

  /// No description provided for @editService.
  ///
  /// In en, this message translates to:
  /// **'Edit Service'**
  String get editService;

  /// No description provided for @deleteService.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Service'**
  String get deleteService;

  /// No description provided for @inactiveBadge.
  ///
  /// In en, this message translates to:
  /// **'OFF SHELF'**
  String get inactiveBadge;

  /// No description provided for @slotTakenError.
  ///
  /// In en, this message translates to:
  /// **'That slot was just taken, pick another.'**
  String get slotTakenError;

  /// No description provided for @cannotReachServer.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach server. Check your connection and try again.'**
  String get cannotReachServer;

  /// No description provided for @valFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'{label} is required'**
  String valFieldRequired(String label);

  /// No description provided for @valEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get valEmailRequired;

  /// No description provided for @valEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get valEmailInvalid;

  /// No description provided for @valPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get valPasswordRequired;

  /// No description provided for @valPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters including a number'**
  String get valPasswordRule;

  /// No description provided for @valPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be exactly 10 digits'**
  String get valPhoneInvalid;

  /// No description provided for @valPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'{label} must be greater than 0'**
  String valPositiveNumber(String label);

  /// No description provided for @valPositiveInt.
  ///
  /// In en, this message translates to:
  /// **'{label} must be a positive whole number'**
  String valPositiveInt(String label);

  /// No description provided for @valAddressMin.
  ///
  /// In en, this message translates to:
  /// **'Enter a complete service address (min 5 characters)'**
  String get valAddressMin;

  /// No description provided for @valDescriptionMin.
  ///
  /// In en, this message translates to:
  /// **'Description must be at least 5 characters'**
  String get valDescriptionMin;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @deactivateConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Deactivate \"{title}\"? Past bookings remain intact.'**
  String deactivateConfirmBody(String title);

  /// No description provided for @notePrefix.
  ///
  /// In en, this message translates to:
  /// **'Note: {notes}'**
  String notePrefix(String notes);

  /// No description provided for @noServicesMatch.
  ///
  /// In en, this message translates to:
  /// **'No services match \"{query}\"'**
  String noServicesMatch(String query);

  /// No description provided for @toolboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Toolbox is empty. Nothing broken yet, touch wood.'**
  String get toolboxEmptyTitle;

  /// No description provided for @jobCardHeader.
  ///
  /// In en, this message translates to:
  /// **'JOB CARD'**
  String get jobCardHeader;

  /// No description provided for @whenLabel.
  ///
  /// In en, this message translates to:
  /// **'WHEN'**
  String get whenLabel;

  /// No description provided for @whereLabel.
  ///
  /// In en, this message translates to:
  /// **'WHERE'**
  String get whereLabel;

  /// No description provided for @showToPro.
  ///
  /// In en, this message translates to:
  /// **'SHOW THIS TO YOUR PRO'**
  String get showToPro;

  /// No description provided for @dispatcherReviewing.
  ///
  /// In en, this message translates to:
  /// **'Dispatcher is reviewing'**
  String get dispatcherReviewing;

  /// No description provided for @trackThisJob.
  ///
  /// In en, this message translates to:
  /// **'Track this job'**
  String get trackThisJob;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back home'**
  String get backHome;

  /// No description provided for @pipelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Track the job'**
  String get pipelineTitle;

  /// No description provided for @stageRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get stageRequested;

  /// No description provided for @stageDispatcherApproved.
  ///
  /// In en, this message translates to:
  /// **'Dispatcher approved'**
  String get stageDispatcherApproved;

  /// No description provided for @stageScheduled.
  ///
  /// In en, this message translates to:
  /// **'Pro scheduled'**
  String get stageScheduled;

  /// No description provided for @stageFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get stageFixed;

  /// No description provided for @stageRateYourPro.
  ///
  /// In en, this message translates to:
  /// **'RATE YOUR PRO'**
  String get stageRateYourPro;

  /// No description provided for @cancelOnlyPendingHint.
  ///
  /// In en, this message translates to:
  /// **'Cancel is only possible while pending'**
  String get cancelOnlyPendingHint;

  /// No description provided for @greetingNamaste.
  ///
  /// In en, this message translates to:
  /// **'Namaste, {name}'**
  String greetingNamaste(String name);

  /// No description provided for @homeHeadlineLead.
  ///
  /// In en, this message translates to:
  /// **'What\'s broken'**
  String get homeHeadlineLead;

  /// No description provided for @homeHeadlineAccent.
  ///
  /// In en, this message translates to:
  /// **'at home today?'**
  String get homeHeadlineAccent;

  /// No description provided for @orTapRoom.
  ///
  /// In en, this message translates to:
  /// **'OR TAP THE ROOM'**
  String get orTapRoom;

  /// No description provided for @quickJobs.
  ///
  /// In en, this message translates to:
  /// **'QUICK JOBS'**
  String get quickJobs;

  /// No description provided for @browseByTrade.
  ///
  /// In en, this message translates to:
  /// **'Browse by trade'**
  String get browseByTrade;

  /// No description provided for @pickWhatsWrong.
  ///
  /// In en, this message translates to:
  /// **'Pick what\'s going wrong'**
  String get pickWhatsWrong;

  /// No description provided for @fixesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} FIXES'**
  String fixesCount(int count);

  /// No description provided for @roomKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get roomKitchen;

  /// No description provided for @roomBathroom.
  ///
  /// In en, this message translates to:
  /// **'Bathroom'**
  String get roomBathroom;

  /// No description provided for @roomLiving.
  ///
  /// In en, this message translates to:
  /// **'Living room'**
  String get roomLiving;

  /// No description provided for @roomBedroom.
  ///
  /// In en, this message translates to:
  /// **'Bedroom'**
  String get roomBedroom;

  /// No description provided for @allRoomsBack.
  ///
  /// In en, this message translates to:
  /// **'All rooms'**
  String get allRoomsBack;

  /// No description provided for @whenProCome.
  ///
  /// In en, this message translates to:
  /// **'When can the pro come by?'**
  String get whenProCome;

  /// No description provided for @whereProCome.
  ///
  /// In en, this message translates to:
  /// **'Where should the pro come?'**
  String get whereProCome;

  /// No description provided for @periodMorning.
  ///
  /// In en, this message translates to:
  /// **'MORNING'**
  String get periodMorning;

  /// No description provided for @periodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'AFTERNOON'**
  String get periodAfternoon;

  /// No description provided for @periodEvening.
  ///
  /// In en, this message translates to:
  /// **'EVENING'**
  String get periodEvening;

  /// No description provided for @lockSlotCta.
  ///
  /// In en, this message translates to:
  /// **'Lock {date} · {time} →'**
  String lockSlotCta(String date, String time);

  /// No description provided for @selectSlotFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a time slot first'**
  String get selectSlotFirst;

  /// No description provided for @dispatchBoardHeader.
  ///
  /// In en, this message translates to:
  /// **'DISPATCH BOARD'**
  String get dispatchBoardHeader;

  /// No description provided for @swipeHint.
  ///
  /// In en, this message translates to:
  /// **'SWIPE → APPROVE · ← REJECT'**
  String get swipeHint;

  /// No description provided for @swipeCompleteHint.
  ///
  /// In en, this message translates to:
  /// **'SWIPE → COMPLETE · ← REJECT'**
  String get swipeCompleteHint;

  /// No description provided for @rateCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your shelf'**
  String get rateCardSubtitle;

  /// No description provided for @onShelf.
  ///
  /// In en, this message translates to:
  /// **'ON SHELF'**
  String get onShelf;

  /// No description provided for @offShelf.
  ///
  /// In en, this message translates to:
  /// **'OFF SHELF'**
  String get offShelf;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldPriceInr.
  ///
  /// In en, this message translates to:
  /// **'Price (INR)'**
  String get fieldPriceInr;

  /// No description provided for @fieldDurationMins.
  ///
  /// In en, this message translates to:
  /// **'Duration (mins)'**
  String get fieldDurationMins;

  /// No description provided for @fieldImageUrl.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get fieldImageUrl;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @specTrade.
  ///
  /// In en, this message translates to:
  /// **'TRADE'**
  String get specTrade;

  /// No description provided for @specDuration.
  ///
  /// In en, this message translates to:
  /// **'DURATION'**
  String get specDuration;

  /// No description provided for @specRate.
  ///
  /// In en, this message translates to:
  /// **'RATE'**
  String get specRate;

  /// No description provided for @aboutThisJob.
  ///
  /// In en, this message translates to:
  /// **'JOB DETAILS'**
  String get aboutThisJob;

  /// No description provided for @bookingSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'JOB SUMMARY'**
  String get bookingSummaryLabel;

  /// No description provided for @selectSlotButtonHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a time slot to lock'**
  String get selectSlotButtonHint;

  /// No description provided for @workerIdHeader.
  ///
  /// In en, this message translates to:
  /// **'JOB BOOK ID'**
  String get workerIdHeader;

  /// No description provided for @profileEditHeader.
  ///
  /// In en, this message translates to:
  /// **'CONTACT DETAILS'**
  String get profileEditHeader;

  /// No description provided for @roleCustomer.
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER'**
  String get roleCustomer;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'ADMIN'**
  String get roleAdmin;

  /// No description provided for @counterDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get counterDone;

  /// No description provided for @tapCounterHint.
  ///
  /// In en, this message translates to:
  /// **'TAP A COUNTER TO FILTER JOBS'**
  String get tapCounterHint;

  /// No description provided for @serviceNumberFallback.
  ///
  /// In en, this message translates to:
  /// **'Service #{id}'**
  String serviceNumberFallback(String id);

  /// No description provided for @customerFallback.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerFallback;

  /// No description provided for @barcodeSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode {code}'**
  String barcodeSemanticLabel(String code);

  /// No description provided for @toolboxSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Toolbox illustration'**
  String get toolboxSemanticsLabel;

  /// No description provided for @notificationBookingStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking {status}'**
  String notificationBookingStatusTitle(String status);

  /// No description provided for @notificationBookingStatusBody.
  ///
  /// In en, this message translates to:
  /// **'Your booking for {service} is now {status}.'**
  String notificationBookingStatusBody(String service, String status);

  /// No description provided for @addToBag.
  ///
  /// In en, this message translates to:
  /// **'Add to bag'**
  String get addToBag;

  /// No description provided for @addedToBag.
  ///
  /// In en, this message translates to:
  /// **'In bag'**
  String get addedToBag;

  /// No description provided for @bookSelectedCta.
  ///
  /// In en, this message translates to:
  /// **'Book {count}'**
  String bookSelectedCta(int count);

  /// No description provided for @selectedServicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 job selected} other{{count} jobs selected}}'**
  String selectedServicesCount(int count);

  /// No description provided for @clearBag.
  ///
  /// In en, this message translates to:
  /// **'Clear bag'**
  String get clearBag;

  /// No description provided for @moreServicesCount.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String moreServicesCount(int count);

  /// No description provided for @bundleSummaryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} SERVICES · {duration}'**
  String bundleSummaryCount(int count, String duration);

  /// No description provided for @toggleServiceSelection.
  ///
  /// In en, this message translates to:
  /// **'Select {title}'**
  String toggleServiceSelection(String title);

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get totalLabel;

  /// No description provided for @jobBagTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Job Bag'**
  String get jobBagTitle;

  /// No description provided for @reviewBagHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to review & edit'**
  String get reviewBagHint;

  /// No description provided for @removeService.
  ///
  /// In en, this message translates to:
  /// **'Remove {title}'**
  String removeService(String title);

  /// No description provided for @pickDateAndSlot.
  ///
  /// In en, this message translates to:
  /// **'Pick date & slot →'**
  String get pickDateAndSlot;

  /// No description provided for @appTourReplay.
  ///
  /// In en, this message translates to:
  /// **'App tour'**
  String get appTourReplay;

  /// No description provided for @appTourReplaySub.
  ///
  /// In en, this message translates to:
  /// **'Walk through every feature step-by-step'**
  String get appTourReplaySub;

  /// No description provided for @tourStepBadge.
  ///
  /// In en, this message translates to:
  /// **'STEP {current} OF {total}'**
  String tourStepBadge(int current, int total);

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip tour'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next →'**
  String get tourNext;

  /// No description provided for @tourDone.
  ///
  /// In en, this message translates to:
  /// **'Got it!'**
  String get tourDone;

  /// No description provided for @tourBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tourBack;

  /// No description provided for @tourCustSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search by symptom or service'**
  String get tourCustSearchTitle;

  /// No description provided for @tourCustSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Type what went wrong (like \"leaking tap\" or \"AC\") for smart ranked suggestions and recent searches.'**
  String get tourCustSearchBody;

  /// No description provided for @tourCustRoomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap where it hurts'**
  String get tourCustRoomsTitle;

  /// No description provided for @tourCustRoomsBody.
  ///
  /// In en, this message translates to:
  /// **'Pick Kitchen, Bathroom, Living room, or Bedroom to jump straight to fixes for that room.'**
  String get tourCustRoomsBody;

  /// No description provided for @tourCustBagTitle.
  ///
  /// In en, this message translates to:
  /// **'Select multiple services (+)'**
  String get tourCustBagTitle;

  /// No description provided for @tourCustBagBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + on any card across rooms or categories to add jobs to your Job Bag. Each booked service still gets its own ticket for easy single cancellation.'**
  String get tourCustBagBody;

  /// No description provided for @tourCustTradesTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter by trade'**
  String get tourCustTradesTitle;

  /// No description provided for @tourCustTradesBody.
  ///
  /// In en, this message translates to:
  /// **'Switch trade chips anytime to narrow services by Plumbing, Electrical, Home Cleaning, and more.'**
  String get tourCustTradesBody;

  /// No description provided for @tourCustBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspect details & lock a slot'**
  String get tourCustBookTitle;

  /// No description provided for @tourCustBookBody.
  ///
  /// In en, this message translates to:
  /// **'Tap any card to check duration and price, then pick a date on the tape ruler and an open hourly slot. Taken slots appear hatched and locked.'**
  String get tourCustBookBody;

  /// No description provided for @tourCustJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Track live progress or cancel'**
  String get tourCustJobsTitle;

  /// No description provided for @tourCustJobsBody.
  ///
  /// In en, this message translates to:
  /// **'Open My jobs to view every ticket\'s pipeline tracker (Requested → Approved → Scheduled → Fixed) or cancel pending jobs in one tap.'**
  String get tourCustJobsBody;

  /// No description provided for @tourAdminBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Dispatch Board'**
  String get tourAdminBoardTitle;

  /// No description provided for @tourAdminBoardBody.
  ///
  /// In en, this message translates to:
  /// **'Split-flap counters show Pending, Approved, Done, Rejected, and Cancelled jobs at a glance. Tap any tile to open that filtered queue.'**
  String get tourAdminBoardBody;

  /// No description provided for @tourAdminRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your Rate Card'**
  String get tourAdminRateTitle;

  /// No description provided for @tourAdminRateBody.
  ///
  /// In en, this message translates to:
  /// **'Add new services, update prices or durations, and toggle On shelf / Off shelf without breaking historical bookings.'**
  String get tourAdminRateBody;

  /// No description provided for @tourAdminJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Swipe to dispatch jobs'**
  String get tourAdminJobsTitle;

  /// No description provided for @tourAdminJobsBody.
  ///
  /// In en, this message translates to:
  /// **'Swipe right to approve or complete a booking, swipe left to reject, or tap the action buttons. Invalid status transitions are blocked.'**
  String get tourAdminJobsBody;

  /// No description provided for @tourAdminProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, language & replay tour'**
  String get tourAdminProfileTitle;

  /// No description provided for @tourAdminProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Switch between Day shift and Night shift, change English or Gujarati anytime, or replay this walkthrough from Me.'**
  String get tourAdminProfileBody;

  /// No description provided for @quickDemoLoginLabel.
  ///
  /// In en, this message translates to:
  /// **'QUICK DEMO LOGIN'**
  String get quickDemoLoginLabel;

  /// No description provided for @demoUserLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo User'**
  String get demoUserLabel;

  /// No description provided for @demoAdminLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo Admin'**
  String get demoAdminLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
