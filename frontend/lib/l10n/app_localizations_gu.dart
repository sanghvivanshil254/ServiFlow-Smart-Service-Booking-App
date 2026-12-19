// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'ServiFlow';

  @override
  String get loginTitle => 'ફરી સ્વાગત છે';

  @override
  String get loginSubtitle => 'તમારી જોબ બુકમાં સાઇન ઇન કરો';

  @override
  String get registerTitle => 'નવું ખાતું ખોલો';

  @override
  String get registerSubtitle => 'સેકન્ડોમાં તમારી જોબ બુક શરૂ કરો';

  @override
  String get emailLabel => 'ઇમેઇલ';

  @override
  String get passwordLabel => 'પાસવર્ડ';

  @override
  String get newPasswordOptionalLabel => 'નવો પાસવર્ડ (વૈકલ્પિક)';

  @override
  String get nameLabel => 'પૂરું નામ';

  @override
  String get phoneLabel => 'ફોન નંબર (૧૦ અંક)';

  @override
  String get loginButton => 'લૉગ ઇન';

  @override
  String get registerButton => 'ખાતું બનાવો';

  @override
  String get logoutButton => 'લૉગ આઉટ';

  @override
  String get saveProfileButton => 'ફેરફારો સાચવો';

  @override
  String get noAccountPrompt => 'ખાતું નથી? રજિસ્ટર કરો';

  @override
  String get haveAccountPrompt => 'પહેલેથી ખાતું છે? લૉગ ઇન કરો';

  @override
  String get navHome => 'હોમ';

  @override
  String get navBookings => 'મારા કામ';

  @override
  String get navProfile => 'હું';

  @override
  String get navDashboard => 'બોર્ડ';

  @override
  String get navServices => 'ભાવપત્રક';

  @override
  String get navAdminJobs => 'કામ';

  @override
  String get searchHint => 'નળ ટપકે છે, પંખાનો અવાજ...';

  @override
  String get recentSearches => 'તાજેતરની શોધ';

  @override
  String get suggestions => 'સૂચનો';

  @override
  String get allCategory => 'બધા';

  @override
  String get bookNow => 'હવે બુક કરો';

  @override
  String get confirmBooking => 'બુકિંગ પાક્કું કરો';

  @override
  String get selectDate => 'તારીખ પસંદ કરો';

  @override
  String get selectTimeSlot => 'સમય પસંદ કરો';

  @override
  String get takenLabel => 'બુક';

  @override
  String get addressLabel => 'સેવાનું સરનામું';

  @override
  String get notesLabel => 'કારીગર માટે નોંધ (વૈકલ્પિક)';

  @override
  String get bookingConfirmedTitle => 'તમારું જોબ કાર્ડ';

  @override
  String get bookingConfirmedSubtitle => 'ડિસ્પેચર તપાસ કરી રહ્યા છે';

  @override
  String get viewBookings => 'આ કામ ટ્રેક કરો';

  @override
  String get tabUpcoming => 'આગામી';

  @override
  String get tabCompleted => 'પૂર્ણ';

  @override
  String get tabCancelled => 'રદ';

  @override
  String get cancelBooking => 'બુકિંગ રદ કરો';

  @override
  String get cancelConfirmTitle => 'આ કામ રદ કરવું છે?';

  @override
  String get cancelConfirmBody =>
      'ફક્ત પેન્ડિંગ બુકિંગ જ રદ થઈ શકે છે, જેથી સ્લોટ ખાલી થશે.';

  @override
  String get keepBooking => 'રાખો';

  @override
  String get yesCancel => 'હા, રદ કરો';

  @override
  String get statusPending => 'પેન્ડિંગ';

  @override
  String get statusApproved => 'મંજૂર';

  @override
  String get statusCompleted => 'પૂર્ણ';

  @override
  String get statusRejected => 'નામંજૂર';

  @override
  String get statusCancelled => 'રદ';

  @override
  String get offlineBanner =>
      'ઑફલાઇન — સાચવેલ વિગતો દેખાય છે. બુકિંગ બદલી શકાશે નહીં.';

  @override
  String get retryButton => 'ફરી પ્રયાસ કરો';

  @override
  String get emptyServices =>
      'ટૂલબૉક્સ ખાલી છે. હમણાં કંઈ બગડ્યું નથી, નજર ન લાગે!';

  @override
  String get emptyBookings => 'ટૂલબૉક્સ ખાલી છે. આ વિભાગમાં કોઈ કામ નથી.';

  @override
  String get appearanceTitle => 'શિફ્ટ થીમ';

  @override
  String get themeSystem => 'ઓટો';

  @override
  String get themeLight => 'ડે શિફ્ટ';

  @override
  String get themeDark => 'નાઇટ શિફ્ટ';

  @override
  String get languageTitle => 'ભાષા';

  @override
  String get adminDashboardTitle => 'ડિસ્પેચ બોર્ડ';

  @override
  String get manageServicesTitle => 'ભાવપત્રક';

  @override
  String get manageBookingsTitle => 'કામ';

  @override
  String get approveAction => 'મંજૂર કરો';

  @override
  String get rejectAction => 'નામંજૂર કરો';

  @override
  String get completeAction => 'પૂર્ણ કરો';

  @override
  String get addService => 'નવી સેવા';

  @override
  String get editService => 'સેવા સુધારો';

  @override
  String get deleteService => 'સેવા બંધ કરો';

  @override
  String get inactiveBadge => 'શેલ્ફ બહાર';

  @override
  String get slotTakenError => 'આ સમય હમણાં જ બુક થઈ ગયો, બીજો પસંદ કરો.';

  @override
  String get cannotReachServer => 'સર્વર સાથે સંપર્ક થયો નથી. ઇન્ટરનેટ તપાસો.';

  @override
  String valFieldRequired(String label) {
    return '$label લખવું જરૂરી છે';
  }

  @override
  String get valEmailRequired => 'ઇમેઇલ લખવો જરૂરી છે';

  @override
  String get valEmailInvalid => 'સાચો ઇમેઇલ લખો';

  @override
  String get valPasswordRequired => 'પાસવર્ડ લખવો જરૂરી છે';

  @override
  String get valPasswordRule => 'ઓછામાં ઓછા ૮ અક્ષર અને એક આંકડો રાખો';

  @override
  String get valPhoneInvalid => 'ફોન નંબર બરાબર ૧૦ આંકડાનો હોવો જોઈએ';

  @override
  String valPositiveNumber(String label) {
    return '$label ૦ કરતાં વધારે હોવું જોઈએ';
  }

  @override
  String valPositiveInt(String label) {
    return '$label પૂર્ણ આંકડો હોવો જોઈએ';
  }

  @override
  String get valAddressMin => 'પૂરું સરનામું લખો (ઓછામાં ઓછા ૫ અક્ષર)';

  @override
  String get valDescriptionMin => 'વિગત ઓછામાં ઓછા ૫ અક્ષરની લખો';

  @override
  String get profileUpdated => 'પ્રોફાઇલ અપડેટ થઈ ગઈ';

  @override
  String deactivateConfirmBody(String title) {
    return '\"$title\" બંધ કરવી છે? જૂના બુકિંગ્સ સચવાયેલા રહેશે.';
  }

  @override
  String notePrefix(String notes) {
    return 'નોંધ: $notes';
  }

  @override
  String noServicesMatch(String query) {
    return '\"$query\" માટે કોઈ સેવા મળી નથી';
  }

  @override
  String get toolboxEmptyTitle =>
      'ટૂલબૉક્સ ખાલી છે. હમણાં કંઈ બગડ્યું નથી, નજર ન લાગે!';

  @override
  String get jobCardHeader => 'જોબ કાર્ડ';

  @override
  String get whenLabel => 'ક્યારે';

  @override
  String get whereLabel => 'ક્યાં';

  @override
  String get showToPro => 'કારીગરને આ કાર્ડ બતાવો';

  @override
  String get dispatcherReviewing => 'ડિસ્પેચર મંજૂરી માટે તપાસે છે';

  @override
  String get trackThisJob => 'આ કામ ટ્રેક કરો';

  @override
  String get backHome => 'હોમ પર જાઓ';

  @override
  String get pipelineTitle => 'કામની સ્થિતિ';

  @override
  String get stageRequested => 'વિનંતી મોકલાઈ';

  @override
  String get stageDispatcherApproved => 'ડિસ્પેચરે મંજૂર કર્યું';

  @override
  String get stageScheduled => 'કારીગર નક્કી થયો';

  @override
  String get stageFixed => 'કામ પૂર્ણ';

  @override
  String get stageRateYourPro => 'કારીગરને રેટિંગ આપો';

  @override
  String get cancelOnlyPendingHint =>
      'ફક્ત પેન્ડિંગ હોય ત્યાં સુધી જ રદ કરી શકાય';

  @override
  String greetingNamaste(String name) {
    return 'નમસ્તે, $name';
  }

  @override
  String get homeHeadlineLead => 'આજે ઘરમાં';

  @override
  String get homeHeadlineAccent => 'શું રિપેર કરવાનું છે?';

  @override
  String get orTapRoom => 'અથવા રૂમ પસંદ કરો';

  @override
  String get quickJobs => 'ઝડપી કામ';

  @override
  String get browseByTrade => 'કેટેગરી મુજબ જુઓ';

  @override
  String get pickWhatsWrong => 'કઈ સેવા જોઈએ છે તે પસંદ કરો';

  @override
  String fixesCount(int count) {
    return '$count સેવાઓ';
  }

  @override
  String get roomKitchen => 'રસોડું';

  @override
  String get roomBathroom => 'બાથરૂમ';

  @override
  String get roomLiving => 'લિવિંગ રૂમ';

  @override
  String get roomBedroom => 'બેડરૂમ';

  @override
  String get allRoomsBack => 'બધા રૂમ';

  @override
  String get whenProCome => 'કારીગર ક્યારે આવી શકે?';

  @override
  String get whereProCome => 'કારીગરને ક્યાં મોકલવા?';

  @override
  String get periodMorning => 'સવાર';

  @override
  String get periodAfternoon => 'બપોર';

  @override
  String get periodEvening => 'સાંજ';

  @override
  String lockSlotCta(String date, String time) {
    return '$date · $time પાક્કું કરો →';
  }

  @override
  String get selectSlotFirst => 'પહેલાં સમય પસંદ કરો';

  @override
  String get dispatchBoardHeader => 'ડિસ્પેચ બોર્ડ';

  @override
  String get swipeHint => 'જમણે સ્વાઇપ → મંજૂર · ડાબે → નામંજૂર';

  @override
  String get swipeCompleteHint => 'જમણે સ્વાઇપ → પૂર્ણ · ડાબે → નામંજૂર';

  @override
  String get rateCardSubtitle => 'તમારી યાદીમાં ઉપલબ્ધ સેવાઓ';

  @override
  String get onShelf => 'ચાલુ છે';

  @override
  String get offShelf => 'બંધ છે';

  @override
  String get fieldTitle => 'સેવાનું નામ';

  @override
  String get fieldCategory => 'કેટેગરી';

  @override
  String get fieldPriceInr => 'ભાવ (₹)';

  @override
  String get fieldDurationMins => 'સમય (મિનિટ)';

  @override
  String get fieldImageUrl => 'ઇમેજ URL';

  @override
  String get fieldDescription => 'વિગત';

  @override
  String get specTrade => 'શ્રેણી';

  @override
  String get specDuration => 'સમયગાળો';

  @override
  String get specRate => 'દર';

  @override
  String get aboutThisJob => 'કામની વિગત';

  @override
  String get bookingSummaryLabel => 'કામનો સારાંશ';

  @override
  String get selectSlotButtonHint => 'સમય પસંદ કરો';

  @override
  String get workerIdHeader => 'ઓળખ કાર્ડ';

  @override
  String get profileEditHeader => 'સંપર્ક વિગતો';

  @override
  String get roleCustomer => 'ગ્રાહક';

  @override
  String get roleAdmin => 'એડમિન';

  @override
  String get counterDone => 'પૂર્ણ';

  @override
  String get tapCounterHint => 'કામ ફિલ્ટર કરવા કાઉન્ટર પર ટેપ કરો';

  @override
  String serviceNumberFallback(String id) {
    return 'સેવા #$id';
  }

  @override
  String get customerFallback => 'ગ્રાહક';

  @override
  String barcodeSemanticLabel(String code) {
    return 'બારકોડ $code';
  }

  @override
  String get toolboxSemanticsLabel => 'ટૂલબોક્સ ચિત્ર';

  @override
  String notificationBookingStatusTitle(String status) {
    return 'કામની સ્થિતિ: $status';
  }

  @override
  String notificationBookingStatusBody(String service, String status) {
    return 'તમારી $service બુકિંગ હવે $status છે.';
  }

  @override
  String get addToBag => 'બેગમાં ઉમેરો';

  @override
  String get addedToBag => 'બેગમાં છે';

  @override
  String bookSelectedCta(int count) {
    return '$count બુક કરો';
  }

  @override
  String selectedServicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count કામ પસંદ',
      one: '1 કામ પસંદ',
    );
    return '$_temp0';
  }

  @override
  String get clearBag => 'બેગ ખાલી કરો';

  @override
  String moreServicesCount(int count) {
    return '+$count વધુ';
  }

  @override
  String bundleSummaryCount(int count, String duration) {
    return '$count સેવાઓ · $duration';
  }

  @override
  String toggleServiceSelection(String title) {
    return '$title પસંદ કરો';
  }

  @override
  String get totalLabel => 'કુલ';

  @override
  String get jobBagTitle => 'તમારી જોબ બેગ';

  @override
  String get reviewBagHint => 'તપાસવા અને ફેરફાર કરવા ટેપ કરો';

  @override
  String removeService(String title) {
    return '$title દૂર કરો';
  }

  @override
  String get pickDateAndSlot => 'તારીખ અને સ્લોટ પસંદ કરો →';

  @override
  String get appTourReplay => 'એપ ટૂર';

  @override
  String get appTourReplaySub => 'દરેક ફીચર સ્ટેપ-બાય-સ્ટેપ સમજો';

  @override
  String tourStepBadge(int current, int total) {
    return 'પગલું $current / $total';
  }

  @override
  String get tourSkip => 'ટૂર છોડો';

  @override
  String get tourNext => 'આગળ →';

  @override
  String get tourDone => 'સમજાઈ ગયું!';

  @override
  String get tourBack => 'પાછળ';

  @override
  String get tourCustSearchTitle => 'સમસ્યા કે સેવા શોધો';

  @override
  String get tourCustSearchBody =>
      '\"ટપકતો નળ\" કે \"AC\" જેવું કંઈ પણ લખો — તમને તરત જ સૂચનો અને જૂની શોધ દેખાશે.';

  @override
  String get tourCustRoomsTitle => 'રૂમ પ્રમાણે પસંદ કરો';

  @override
  String get tourCustRoomsBody =>
      'રસોડું, બાથરૂમ, લિવિંગ રૂમ કે બેડરૂમ પર ટેપ કરો અને એ રૂમ માટેની સેવાઓ સીધી જુઓ.';

  @override
  String get tourCustBagTitle => 'એકસાથે વધુ સેવાઓ પસંદ કરો (+)';

  @override
  String get tourCustBagBody =>
      'કોઈ પણ કાર્ડ પર + ટેપ કરીને તમારી જોબ બેગમાં ઉમેરો. બુકિંગ પછી દરેક કામની અલગ ટિકિટ બનશે જેથી એક કામ રદ કરવું સરળ રહે.';

  @override
  String get tourCustTradesTitle => 'કેટેગરી મુજબ ફિલ્ટર કરો';

  @override
  String get tourCustTradesBody =>
      'પ્લમ્બિંગ, ઇલેક્ટ્રિકલ કે ક્લીનિંગ જેવી ચિપ્સ પર ટેપ કરીને જરૂરી સેવાઓ જલ્દી શોધો.';

  @override
  String get tourCustBookTitle => 'વિગતો જુઓ અને સ્લોટ લોક કરો';

  @override
  String get tourCustBookBody =>
      'કોઈ પણ કાર્ડ ખોલી ભાવ અને સમય જુઓ, પછી તારીખ પટ્ટી અને ખાલી સ્લોટ પસંદ કરો. ભરાયેલા સ્લોટ BOOKED દેખાશે.';

  @override
  String get tourCustJobsTitle => 'લાઇવ ટ્રેકિંગ અને રદ સુવિધા';

  @override
  String get tourCustJobsBody =>
      'મારા કામ ટેબમાં દરેક ટિકિટની લાઇવ સ્થિતિ જુઓ અથવા બાકી (Pending) બુકિંગ એક ટેપમાં રદ કરો.';

  @override
  String get tourAdminBoardTitle => 'લાઇવ ડિસ્પેચ બોર્ડ';

  @override
  String get tourAdminBoardBody =>
      'અહીં બાકી, મંજૂર અને પૂર્ણ થયેલા કામના લાઇવ કાઉન્ટર દેખાય છે. કોઈ પણ કાઉન્ટર પર ટેપ કરીને સીધી એ યાદી ખોલો.';

  @override
  String get tourAdminRateTitle => 'રેટ કાર્ડ મેનેજ કરો';

  @override
  String get tourAdminRateBody =>
      'નવી સેવાઓ ઉમેરો, ભાવ બદલો અથવા જૂના બુકિંગ તોડ્યા વગર સેવા ઓન/ઓફ શેલ્ફ કરો.';

  @override
  String get tourAdminJobsTitle => 'સ્વાઇપથી કામ મંજૂર કરો';

  @override
  String get tourAdminJobsBody =>
      'મંજૂર કે પૂર્ણ કરવા કાર્ડ જમણી બાજુ સ્વાઇપ કરો અને નકારવા ડાબી બાજુ, અથવા નીચેના બટનો વાપરો.';

  @override
  String get tourAdminProfileTitle => 'થીમ, ભાષા અને ટૂર';

  @override
  String get tourAdminProfileBody =>
      'ડે શિફ્ટ / નાઇટ શિફ્ટ, ગુજરાતી / અંગ્રેજી બદલો અથવા ગમે ત્યારે અહીંથી એપ ટૂર ફરી જુઓ.';

  @override
  String get quickDemoLoginLabel => 'ઝડપી ડેમો લૉગ ઇન';

  @override
  String get demoUserLabel => 'ડેમો યુઝર';

  @override
  String get demoAdminLabel => 'ડેમો એડમિન';
}
