import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @latestProjects.
  ///
  /// In en, this message translates to:
  /// **'Latest Projects'**
  String get latestProjects;

  /// No description provided for @workLocations.
  ///
  /// In en, this message translates to:
  /// **'Work Locations'**
  String get workLocations;

  /// No description provided for @successStories.
  ///
  /// In en, this message translates to:
  /// **'Success Stories'**
  String get successStories;

  /// No description provided for @organizationName.
  ///
  /// In en, this message translates to:
  /// **'Hand in Hand for Relief and Development'**
  String get organizationName;

  /// No description provided for @organizationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Together, we make a difference in the lives of those in need'**
  String get organizationSubtitle;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get myAccount;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @changeLanguageToEnglish.
  ///
  /// In en, this message translates to:
  /// **'Change language to English'**
  String get changeLanguageToEnglish;

  /// No description provided for @changeLanguageToArabic.
  ///
  /// In en, this message translates to:
  /// **'Change language to Arabic'**
  String get changeLanguageToArabic;

  /// No description provided for @locationsLabel.
  ///
  /// In en, this message translates to:
  /// **'work Locations'**
  String get locationsLabel;

  /// No description provided for @statusOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get statusOngoing;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusSeasonal.
  ///
  /// In en, this message translates to:
  /// **'Seasonal'**
  String get statusSeasonal;

  /// No description provided for @yearlyReports.
  ///
  /// In en, this message translates to:
  /// **'Annual Reports'**
  String get yearlyReports;

  /// No description provided for @socialPosts.
  ///
  /// In en, this message translates to:
  /// **'Social Posts'**
  String get socialPosts;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projects;

  /// No description provided for @donate.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get donate;

  /// No description provided for @myChannel.
  ///
  /// In en, this message translates to:
  /// **'MyChannel'**
  String get myChannel;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @errorLoadingProjects.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Projects'**
  String get errorLoadingProjects;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @noProjectsFound.
  ///
  /// In en, this message translates to:
  /// **'No Projects Found'**
  String get noProjectsFound;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @ongoing.
  ///
  /// In en, this message translates to:
  /// **'On Going'**
  String get ongoing;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @seasonal.
  ///
  /// In en, this message translates to:
  /// **'Seasonal'**
  String get seasonal;

  /// No description provided for @projectDetails.
  ///
  /// In en, this message translates to:
  /// **'Project Details'**
  String get projectDetails;

  /// No description provided for @projectLoadError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading project details'**
  String get projectLoadError;

  /// No description provided for @projectLocations.
  ///
  /// In en, this message translates to:
  /// **'Project Locations'**
  String get projectLocations;

  /// No description provided for @projectImages.
  ///
  /// In en, this message translates to:
  /// **'Project Images'**
  String get projectImages;

  /// No description provided for @donateToProject.
  ///
  /// In en, this message translates to:
  /// **'Donate to This Project'**
  String get donateToProject;

  /// No description provided for @organizationDescription.
  ///
  /// In en, this message translates to:
  /// **'We work hand in hand to provide healthcare, emergency relief, and sustainable development support for families most in need.'**
  String get organizationDescription;

  /// No description provided for @newPost.
  ///
  /// In en, this message translates to:
  /// **'New Post'**
  String get newPost;

  /// No description provided for @showProject.
  ///
  /// In en, this message translates to:
  /// **'Show Project'**
  String get showProject;

  /// No description provided for @locationNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Location is not selected'**
  String get locationNotSelected;

  /// No description provided for @projectWithoutName.
  ///
  /// In en, this message translates to:
  /// **'Project is without a name'**
  String get projectWithoutName;

  /// No description provided for @mapLoadError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading the map'**
  String get mapLoadError;

  /// No description provided for @zoomToLocation.
  ///
  /// In en, this message translates to:
  /// **'Zoom to location'**
  String get zoomToLocation;

  /// No description provided for @resetMapZoom.
  ///
  /// In en, this message translates to:
  /// **'Show all locations'**
  String get resetMapZoom;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Hand in Hand for Impact'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Description.
  ///
  /// In en, this message translates to:
  /// **'Working together to support families and communities in need with care and transparency.'**
  String get onboardingStep1Description;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Clear Impact & Transparency'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Description.
  ///
  /// In en, this message translates to:
  /// **'Explore projects on the map, read annual reports, and donate easily with a verified receipt.'**
  String get onboardingStep2Description;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Sponsorship & Safe Connection'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Description.
  ///
  /// In en, this message translates to:
  /// **'Submit a sponsorship request and connect safely through a supervised channel—no account required.'**
  String get onboardingStep3Description;

  /// No description provided for @channelTitle.
  ///
  /// In en, this message translates to:
  /// **'My Channel'**
  String get channelTitle;

  /// No description provided for @channelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sponsorship & Communication'**
  String get channelSubtitle;

  /// No description provided for @channelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Sponsorship'**
  String get channelRequestTitle;

  /// No description provided for @channelRequestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit a new request'**
  String get channelRequestSubtitle;

  /// No description provided for @channelTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Track Request'**
  String get channelTrackTitle;

  /// No description provided for @channelTrackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your request number to check its status'**
  String get channelTrackSubtitle;

  /// No description provided for @channelOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Channel'**
  String get channelOpenTitle;

  /// No description provided for @channelOpenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your secret code'**
  String get channelOpenSubtitle;

  /// No description provided for @channelCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Secret code'**
  String get channelCodeHint;

  /// No description provided for @channelOpenButton.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get channelOpenButton;

  /// No description provided for @channelComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Chat feature is coming soon'**
  String get channelComingSoon;

  /// No description provided for @sponsorshipRequestPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Sponsorship Request'**
  String get sponsorshipRequestPageTitle;

  /// No description provided for @sponsorshipNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get sponsorshipNameLabel;

  /// No description provided for @sponsorshipNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get sponsorshipNameHint;

  /// No description provided for @sponsorshipNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get sponsorshipNameRequired;

  /// No description provided for @sponsorshipPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get sponsorshipPhoneLabel;

  /// No description provided for @sponsorshipPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'+447700900123'**
  String get sponsorshipPhoneHint;

  /// No description provided for @sponsorshipEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get sponsorshipEmailLabel;

  /// No description provided for @sponsorshipEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get sponsorshipEmailHint;

  /// No description provided for @sponsorshipEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get sponsorshipEmailInvalid;

  /// No description provided for @sponsorshipContactHelper.
  ///
  /// In en, this message translates to:
  /// **'Provide a phone number or email (at least one)'**
  String get sponsorshipContactHelper;

  /// No description provided for @sponsorshipContactRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least a phone number or email'**
  String get sponsorshipContactRequired;

  /// No description provided for @sponsorshipOrphansLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of Orphans'**
  String get sponsorshipOrphansLabel;

  /// No description provided for @sponsorshipMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get sponsorshipMessageLabel;

  /// No description provided for @sponsorshipMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write any additional notes...'**
  String get sponsorshipMessageHint;

  /// No description provided for @sponsorshipSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get sponsorshipSubmitButton;

  /// No description provided for @sponsorshipConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Submitted Successfully'**
  String get sponsorshipConfirmTitle;

  /// No description provided for @sponsorshipConfirmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save your request number to track its status later'**
  String get sponsorshipConfirmSubtitle;

  /// No description provided for @sponsorshipRequestNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Request Number'**
  String get sponsorshipRequestNoLabel;

  /// No description provided for @sponsorshipStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get sponsorshipStatusLabel;

  /// No description provided for @sponsorshipCreatedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Submitted On'**
  String get sponsorshipCreatedAtLabel;

  /// No description provided for @sponsorshipDecidedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Decision Date'**
  String get sponsorshipDecidedAtLabel;

  /// No description provided for @sponsorshipCopyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy request number'**
  String get sponsorshipCopyTooltip;

  /// No description provided for @sponsorshipCopiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Request number copied'**
  String get sponsorshipCopiedMessage;

  /// No description provided for @sponsorshipTrackNowButton.
  ///
  /// In en, this message translates to:
  /// **'Track Request'**
  String get sponsorshipTrackNowButton;

  /// No description provided for @sponsorshipBackToChannelButton.
  ///
  /// In en, this message translates to:
  /// **'Back to My Channel'**
  String get sponsorshipBackToChannelButton;

  /// No description provided for @sponsorshipTrackPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Track Request'**
  String get sponsorshipTrackPageTitle;

  /// No description provided for @sponsorshipTrackInputHint.
  ///
  /// In en, this message translates to:
  /// **'SR-2026-XXXXXX'**
  String get sponsorshipTrackInputHint;

  /// No description provided for @sponsorshipTrackCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the request number'**
  String get sponsorshipTrackCodeRequired;

  /// No description provided for @sponsorshipTrackButton.
  ///
  /// In en, this message translates to:
  /// **'Check Status'**
  String get sponsorshipTrackButton;

  /// No description provided for @sponsorshipStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get sponsorshipStatusUnderReview;

  /// No description provided for @sponsorshipStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get sponsorshipStatusApproved;

  /// No description provided for @sponsorshipStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get sponsorshipStatusRejected;

  /// No description provided for @sponsorshipTrackEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the tracking number you received upon submission to check its current status'**
  String get sponsorshipTrackEmptyHint;

  /// No description provided for @sponsorshipBackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get sponsorshipBackTooltip;

  /// No description provided for @channelNoAccountNote.
  ///
  /// In en, this message translates to:
  /// **'No account or donation required.'**
  String get channelNoAccountNote;

  /// No description provided for @imageRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get imageRetry;

  /// No description provided for @imageClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get imageClose;

  /// No description provided for @sponsorshipStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get sponsorshipStatusUnknown;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
