// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Nairobi Central';

  @override
  String get navHome => 'Home';

  @override
  String get navChurch => 'Church';

  @override
  String get navGive => 'Give';

  @override
  String get navMore => 'More';

  @override
  String get sabbathBegins => 'Sabbath begins';

  @override
  String get orderOfService => 'Order of service';

  @override
  String get weeklyBulletin => 'Weekly bulletin';

  @override
  String get continueLabel => 'Continue';

  @override
  String get totalLabel => 'Total';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHelp => 'The number that will receive the payment prompt';

  @override
  String get phoneInvalid => 'Please check the phone number';

  @override
  String payButton(String amount) {
    return 'Pay $amount';
  }

  @override
  String get webCheckoutButton => 'Continue to secure checkout';

  @override
  String get back => 'Back';

  @override
  String payStep(int current, int total) {
    return 'Payment $current of $total';
  }

  @override
  String get payInstruction => 'Check your phone and enter your PIN.';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String get payFailed => 'That payment did not go through.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get skipThis => 'Skip this one';

  @override
  String get thankYou => 'Thank you';

  @override
  String get thankYouBody =>
      'Your giving has been received. A confirmation SMS will arrive on your phone.';

  @override
  String get done => 'Done';

  @override
  String get loadFailed => 'Could not load. Please try again.';

  @override
  String get language => 'Language';

  @override
  String get homeComingUp => 'Coming up';

  @override
  String get homeToday => 'Today';

  @override
  String get homeGiveSubtitle => 'M-Pesa, Airtel Money and bank';

  @override
  String homeLastSabbathOn(String date) {
    return 'Last Sabbath, $date';
  }

  @override
  String homeThisSabbathOn(String date) {
    return 'This Sabbath, $date';
  }

  @override
  String homeNextSabbathOn(String date) {
    return 'Next Sabbath, $date';
  }

  @override
  String get homeProgrammeOutWednesday => 'Programme out Wednesday';

  @override
  String get homeProgrammeIsOut => 'Programme is out';

  @override
  String get progDay => 'Day';

  @override
  String get progWeek => 'Week';

  @override
  String get progMonth => 'Month';

  @override
  String get progYear => 'Year';

  @override
  String get progAllMinistries => 'All ministries';

  @override
  String get progChooseMinistry => 'Choose a ministry';

  @override
  String get progNothingWeek => 'Nothing is scheduled this week.';

  @override
  String get progNothingDay => 'Nothing is scheduled on this day.';

  @override
  String get progSabbath => 'Sabbath';

  @override
  String get progPrevious => 'Previous';

  @override
  String get progNext => 'Next';

  @override
  String get churchCalendar => 'Programme';

  @override
  String get churchService => 'Sabbath';

  @override
  String get churchBulletin => 'Bulletin';

  @override
  String get churchNoOrder =>
      'No order of service has been published for this Sabbath.';

  @override
  String get churchServiceTeams => 'Music and church officers';

  @override
  String get churchBulletinIssue => 'Bulletin issue';

  @override
  String get churchKeyText => 'Key text';

  @override
  String get giveTitle => 'Give';

  @override
  String get giveHowIntro => 'How would you like to give?';

  @override
  String get giveTagInApp => 'Pay in this app';

  @override
  String get giveTagCheckout => 'Opens secure checkout';

  @override
  String get giveTagDetails => 'Account details';

  @override
  String givePaybillValue(String number) {
    return 'Paybill $number';
  }

  @override
  String giveAccountValue(String number) {
    return 'Account $number';
  }

  @override
  String get giveReceiptNote =>
      'Your receipt is the SMS you get from M-Pesa or Airtel. This app does not keep a record of your giving.';

  @override
  String giveBy(String method) {
    return 'Give by $method';
  }

  @override
  String get givePaybill => 'Paybill number';

  @override
  String giveAccountLabel(String account) {
    return 'Account: $account';
  }

  @override
  String get giveAmountsIntro =>
      'Enter an amount next to each reason you would like to give for.';

  @override
  String get giveCheckTitle => 'Check and pay';

  @override
  String get giveSequentialNote =>
      'You will get one prompt for each reason, one after the other. Enter your PIN each time.';

  @override
  String get giveBankTitle => 'Give by bank';

  @override
  String get giveBankName => 'Bank';

  @override
  String get giveBankAccount => 'Account number';

  @override
  String get giveBankReasonTitle => 'Reason for giving';

  @override
  String get giveBankReasonHelp =>
      'Choose a reason and write it as your payment reference.';

  @override
  String get giveBankReference => 'Your payment reference';

  @override
  String get giveBankNote =>
      'Bank giving is done from your bank, not inside this app.';

  @override
  String get giveCopy => 'Copy';

  @override
  String get giveCopied => 'Copied';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeGreetingSabbath => 'Happy Sabbath';

  @override
  String get homeLogoLabel => 'About this app';

  @override
  String get aboutChurchName => 'Nairobi Central SDA Church';

  @override
  String get aboutBlurb =>
      'Your companion for giving and church communication.';

  @override
  String get homeTabQuarter => 'Quarter';

  @override
  String get homeTabMonth => 'Month';

  @override
  String get homeTabSabbath => 'Sabbath';

  @override
  String homeQuarterOf(String number, String year) {
    return 'Quarter $number, $year';
  }

  @override
  String homeEyebrowQuarter(String number, String year) {
    return 'Quarter $number, $year';
  }

  @override
  String homeEyebrowMonth(String month) {
    return '$month';
  }

  @override
  String get homeFactWeek => 'Week';

  @override
  String homeWeekOf(String current, String total) {
    return '$current of $total';
  }

  @override
  String get homeFactEnds => 'Ends';

  @override
  String get homeFactSabbaths => 'Sabbaths';

  @override
  String get homeFactDaysLeft => 'Days left';

  @override
  String get homeFactProgramme => 'Programme';

  @override
  String get homeOutNow => 'Out now';

  @override
  String get homeOutOnWednesday => 'Out Wednesday';
}
