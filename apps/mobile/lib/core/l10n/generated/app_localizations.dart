import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack'**
  String get appTitle;

  /// No description provided for @protoRibbon.
  ///
  /// In en, this message translates to:
  /// **'PROTO'**
  String get protoRibbon;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriver;

  /// No description provided for @roleAdjuster.
  ///
  /// In en, this message translates to:
  /// **'Adjuster'**
  String get roleAdjuster;

  /// No description provided for @roleTowDriver.
  ///
  /// In en, this message translates to:
  /// **'Tow Operator'**
  String get roleTowDriver;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabClaims.
  ///
  /// In en, this message translates to:
  /// **'Claims'**
  String get tabClaims;

  /// No description provided for @tabEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get tabEmergency;

  /// No description provided for @tabStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get tabStorage;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @tabQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get tabQueue;

  /// No description provided for @tabInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get tabInbox;

  /// No description provided for @tabJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get tabJobs;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabStats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get tabStats;

  /// No description provided for @tabCases.
  ///
  /// In en, this message translates to:
  /// **'Cases'**
  String get tabCases;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Design System Gallery'**
  String get galleryTitle;

  /// No description provided for @galleryButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get galleryButtons;

  /// No description provided for @galleryChips.
  ///
  /// In en, this message translates to:
  /// **'Status Chips'**
  String get galleryChips;

  /// No description provided for @galleryPlates.
  ///
  /// In en, this message translates to:
  /// **'Plate Badges'**
  String get galleryPlates;

  /// No description provided for @galleryFields.
  ///
  /// In en, this message translates to:
  /// **'Text Fields'**
  String get galleryFields;

  /// No description provided for @gallerySkeletons.
  ///
  /// In en, this message translates to:
  /// **'Skeletons'**
  String get gallerySkeletons;

  /// No description provided for @galleryStates.
  ///
  /// In en, this message translates to:
  /// **'Async & Empty States'**
  String get galleryStates;

  /// No description provided for @galleryTimeline.
  ///
  /// In en, this message translates to:
  /// **'Stepper Timeline'**
  String get galleryTimeline;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'You are currently offline. Actions will be synced when connected.'**
  String get offlineBannerMessage;

  /// No description provided for @emptyStateDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get emptyStateDefaultTitle;

  /// No description provided for @emptyStateDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When data is available, it will show up here.'**
  String get emptyStateDefaultSubtitle;

  /// No description provided for @errorStateDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorStateDefaultTitle;

  /// No description provided for @errorStateDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We could not complete your request. Please try again.'**
  String get errorStateDefaultSubtitle;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network connection error. Check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The operation timed out. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthenticated;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get errorPermissionDenied;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested item was not found.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'A conflict occurred with the current state.'**
  String get errorConflict;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait before trying again.'**
  String get errorRateLimited;

  /// No description provided for @errorEntitlementRequired.
  ///
  /// In en, this message translates to:
  /// **'This feature requires an active subscription.'**
  String get errorEntitlementRequired;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the entered values and correct any errors.'**
  String get errorValidation;

  /// No description provided for @errorSchemaOutdated.
  ///
  /// In en, this message translates to:
  /// **'The form definition has been updated. Please reload.'**
  String get errorSchemaOutdated;

  /// No description provided for @errorEvidenceHashMismatch.
  ///
  /// In en, this message translates to:
  /// **'Evidence image integrity verification failed.'**
  String get errorEvidenceHashMismatch;

  /// No description provided for @errorEvidenceTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The photo file exceeds the maximum allowed size (2 MB).'**
  String get errorEvidenceTooLarge;

  /// No description provided for @errorLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GPS location could not be determined.'**
  String get errorLocationUnavailable;

  /// No description provided for @errorClaimClosed.
  ///
  /// In en, this message translates to:
  /// **'This claim has already been closed and cannot be modified.'**
  String get errorClaimClosed;

  /// No description provided for @errorIllegalTransition.
  ///
  /// In en, this message translates to:
  /// **'This status change is not allowed.'**
  String get errorIllegalTransition;

  /// No description provided for @errorTenantMismatch.
  ///
  /// In en, this message translates to:
  /// **'Access to another insurer\'s data is forbidden.'**
  String get errorTenantMismatch;

  /// No description provided for @errorOfferTaken.
  ///
  /// In en, this message translates to:
  /// **'This tow request was already accepted by another operator.'**
  String get errorOfferTaken;

  /// No description provided for @errorOfferExpired.
  ///
  /// In en, this message translates to:
  /// **'The tow offer has expired.'**
  String get errorOfferExpired;

  /// No description provided for @errorMaintenance.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack is undergoing scheduled maintenance.'**
  String get errorMaintenance;

  /// No description provided for @errorUpdateRequired.
  ///
  /// In en, this message translates to:
  /// **'A newer version of AcciTrack is required to continue.'**
  String get errorUpdateRequired;

  /// No description provided for @errorAppCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Device integrity verification failed.'**
  String get errorAppCheckFailed;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again later.'**
  String get errorUnknown;

  /// No description provided for @ac01SplashTitle.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack'**
  String get ac01SplashTitle;

  /// No description provided for @ac01SplashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Accident & Insurance Companion'**
  String get ac01SplashSubtitle;

  /// No description provided for @ac01SplashLoading.
  ///
  /// In en, this message translates to:
  /// **'Initializing application...'**
  String get ac01SplashLoading;

  /// No description provided for @ac01SplashError.
  ///
  /// In en, this message translates to:
  /// **'Failed to start AcciTrack. Please verify your connection.'**
  String get ac01SplashError;

  /// No description provided for @ac01SplashRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get ac01SplashRetry;

  /// No description provided for @ac02LanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get ac02LanguageTitle;

  /// No description provided for @ac02LanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'اختر لغتك المفضلة • Choisissez votre langue'**
  String get ac02LanguageSubtitle;

  /// No description provided for @ac02LanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية (Arabic)'**
  String get ac02LanguageArabic;

  /// No description provided for @ac02LanguageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français (French)'**
  String get ac02LanguageFrench;

  /// No description provided for @ac02LanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get ac02LanguageEnglish;

  /// No description provided for @ac02Feature1Title.
  ///
  /// In en, this message translates to:
  /// **'Instant Declaration'**
  String get ac02Feature1Title;

  /// No description provided for @ac02Feature1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your official constat declaration step-by-step with guided assistance.'**
  String get ac02Feature1Subtitle;

  /// No description provided for @ac02Feature2Title.
  ///
  /// In en, this message translates to:
  /// **'Verified Evidence'**
  String get ac02Feature2Title;

  /// No description provided for @ac02Feature2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Capture timestamped, GPS-stamped accident photos directly into secure storage.'**
  String get ac02Feature2Subtitle;

  /// No description provided for @ac02Feature3Title.
  ///
  /// In en, this message translates to:
  /// **'Track in Real-time'**
  String get ac02Feature3Title;

  /// No description provided for @ac02Feature3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow every stage of your claim from submission to insurer approval.'**
  String get ac02Feature3Subtitle;

  /// No description provided for @ac02Continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get ac02Continue;

  /// No description provided for @ac03LoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AcciTrack'**
  String get ac03LoginTitle;

  /// No description provided for @ac03LoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you would like to sign in to your account'**
  String get ac03LoginSubtitle;

  /// No description provided for @ac03PhoneLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver Phone Sign-in'**
  String get ac03PhoneLoginTitle;

  /// No description provided for @ac03PhoneLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Instant sign-in with your Algerian mobile number (+213)'**
  String get ac03PhoneLoginSubtitle;

  /// No description provided for @ac03CompanyLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Company ID Sign-in'**
  String get ac03CompanyLoginTitle;

  /// No description provided for @ac03CompanyLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For claims adjusters, fleet drivers & partners'**
  String get ac03CompanyLoginSubtitle;

  /// No description provided for @ac03EmergencyNotice.
  ///
  /// In en, this message translates to:
  /// **'In an emergency? Access immediate roadside assistance without logging in.'**
  String get ac03EmergencyNotice;

  /// No description provided for @ac03EmergencyAction.
  ///
  /// In en, this message translates to:
  /// **'Emergency Help'**
  String get ac03EmergencyAction;

  /// No description provided for @ac03ProtoBypass.
  ///
  /// In en, this message translates to:
  /// **'Quick Demo: Sign In as Karim (Driver)'**
  String get ac03ProtoBypass;

  /// No description provided for @ac11UpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Required'**
  String get ac11UpdateTitle;

  /// No description provided for @ac11UpdateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A newer version of AcciTrack is required to continue using the service.'**
  String get ac11UpdateSubtitle;

  /// No description provided for @ac11MaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Maintenance'**
  String get ac11MaintenanceTitle;

  /// No description provided for @ac11MaintenanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack is currently undergoing scheduled maintenance. Please check back shortly.'**
  String get ac11MaintenanceSubtitle;

  /// No description provided for @ac11ActionUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update AcciTrack'**
  String get ac11ActionUpdate;

  /// No description provided for @ac11ActionContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get ac11ActionContact;

  /// No description provided for @ac11VersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Current version: 1.0.0'**
  String get ac11VersionLabel;

  /// No description provided for @dr01Greeting.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get dr01Greeting;

  /// No description provided for @dr01UserName.
  ///
  /// In en, this message translates to:
  /// **'Amine'**
  String get dr01UserName;

  /// No description provided for @dr01HeroTitle.
  ///
  /// In en, this message translates to:
  /// **'I had an accident'**
  String get dr01HeroTitle;

  /// No description provided for @dr01HeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get help, take photos, start your claim.'**
  String get dr01HeroSubtitle;

  /// No description provided for @dr01QuickSceneTitle.
  ///
  /// In en, this message translates to:
  /// **'Scene photos'**
  String get dr01QuickSceneTitle;

  /// No description provided for @dr01QuickSceneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No typing'**
  String get dr01QuickSceneSubtitle;

  /// No description provided for @dr01QuickTowTitle.
  ///
  /// In en, this message translates to:
  /// **'Tow truck'**
  String get dr01QuickTowTitle;

  /// No description provided for @dr01QuickTowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find operators'**
  String get dr01QuickTowSubtitle;

  /// No description provided for @dr01ContinueClaimHeader.
  ///
  /// In en, this message translates to:
  /// **'Continue your claim'**
  String get dr01ContinueClaimHeader;

  /// No description provided for @dr01DaysLeftToDeclare.
  ///
  /// In en, this message translates to:
  /// **'{days} days left to declare'**
  String dr01DaysLeftToDeclare(int days);

  /// No description provided for @dr01StepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String dr01StepOf(int current, int total);

  /// No description provided for @dr01DraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Collision with a vehicle'**
  String get dr01DraftTitle;

  /// No description provided for @dr01SavedAt.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device at {time}'**
  String dr01SavedAt(String time);

  /// No description provided for @dr01ContinueClaimButton.
  ///
  /// In en, this message translates to:
  /// **'Continue claim'**
  String get dr01ContinueClaimButton;

  /// No description provided for @dr01EmergencyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Need immediate accident or roadside assistance?'**
  String get dr01EmergencyPrompt;

  /// No description provided for @dr01EmergencyButton.
  ///
  /// In en, this message translates to:
  /// **'Emergency Help'**
  String get dr01EmergencyButton;

  /// No description provided for @dr01PrimaryVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'My Vehicle'**
  String get dr01PrimaryVehicleTitle;

  /// No description provided for @dr01PolicyVerified.
  ///
  /// In en, this message translates to:
  /// **'Policy verified'**
  String get dr01PolicyVerified;

  /// No description provided for @dr01SubscriptionInfo.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack Plus · until 30 Jun 2027'**
  String get dr01SubscriptionInfo;

  /// No description provided for @dr01SubscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get dr01SubscriptionActive;

  /// No description provided for @dr01NoVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicle registered'**
  String get dr01NoVehicleTitle;

  /// No description provided for @dr01NoVehicleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your primary vehicle to enable one-tap claims.'**
  String get dr01NoVehicleSubtitle;

  /// No description provided for @dr01AddVehicleButton.
  ///
  /// In en, this message translates to:
  /// **'Add Vehicle'**
  String get dr01AddVehicleButton;

  /// No description provided for @dr01ActiveClaimTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Claim'**
  String get dr01ActiveClaimTitle;

  /// No description provided for @dr01NoActiveClaimTitle.
  ///
  /// In en, this message translates to:
  /// **'No active claims'**
  String get dr01NoActiveClaimTitle;

  /// No description provided for @dr01NoActiveClaimSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have no claims under review or awaiting information.'**
  String get dr01NoActiveClaimSubtitle;

  /// No description provided for @dr01NewClaimButton.
  ///
  /// In en, this message translates to:
  /// **'Declare an Accident'**
  String get dr01NewClaimButton;

  /// No description provided for @dr01SceneCaptureButton.
  ///
  /// In en, this message translates to:
  /// **'Take Scene Photos'**
  String get dr01SceneCaptureButton;

  /// No description provided for @dr01ViewAllClaims.
  ///
  /// In en, this message translates to:
  /// **'View all claims'**
  String get dr01ViewAllClaims;

  /// No description provided for @dr02Title.
  ///
  /// In en, this message translates to:
  /// **'Emergency help'**
  String get dr02Title;

  /// No description provided for @dr02DangerAlert.
  ///
  /// In en, this message translates to:
  /// **'If you are in danger, move to safety and call emergency services first.'**
  String get dr02DangerAlert;

  /// No description provided for @dr02Police.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get dr02Police;

  /// No description provided for @dr02Gendarmerie.
  ///
  /// In en, this message translates to:
  /// **'Gendarmerie'**
  String get dr02Gendarmerie;

  /// No description provided for @dr02CivilProtection.
  ///
  /// In en, this message translates to:
  /// **'Civil protection'**
  String get dr02CivilProtection;

  /// No description provided for @dr02Ambulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get dr02Ambulance;

  /// No description provided for @dr02WhatToDoTitle.
  ///
  /// In en, this message translates to:
  /// **'What to do now'**
  String get dr02WhatToDoTitle;

  /// No description provided for @dr02ChecklistStep1.
  ///
  /// In en, this message translates to:
  /// **'Switch on hazard lights and place the warning triangle.'**
  String get dr02ChecklistStep1;

  /// No description provided for @dr02ChecklistStep2.
  ///
  /// In en, this message translates to:
  /// **'Check on everyone. Do not move an injured person.'**
  String get dr02ChecklistStep2;

  /// No description provided for @dr02ChecklistStep3.
  ///
  /// In en, this message translates to:
  /// **'Take photos of the scene with the app.'**
  String get dr02ChecklistStep3;

  /// No description provided for @dr02ChecklistStep4.
  ///
  /// In en, this message translates to:
  /// **'Exchange details and fill in the paper constat together.'**
  String get dr02ChecklistStep4;

  /// No description provided for @dr02ChecklistStep5.
  ///
  /// In en, this message translates to:
  /// **'Do not admit fault. Describe only the facts.'**
  String get dr02ChecklistStep5;

  /// No description provided for @dr02CallPolice.
  ///
  /// In en, this message translates to:
  /// **'Police Secours (17)'**
  String get dr02CallPolice;

  /// No description provided for @dr02CallGendarmerie.
  ///
  /// In en, this message translates to:
  /// **'Gendarmerie Nationale (1055)'**
  String get dr02CallGendarmerie;

  /// No description provided for @dr02CallProtection.
  ///
  /// In en, this message translates to:
  /// **'Civil Protection (14)'**
  String get dr02CallProtection;

  /// No description provided for @dr02CallAmbulance.
  ///
  /// In en, this message translates to:
  /// **'SAMU Ambulance (115)'**
  String get dr02CallAmbulance;

  /// No description provided for @dr02ChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'What to do right now'**
  String get dr02ChecklistTitle;

  /// No description provided for @dr02Step1.
  ///
  /// In en, this message translates to:
  /// **'1. Turn on hazard lights and ensure all passengers are safe.'**
  String get dr02Step1;

  /// No description provided for @dr02Step2.
  ///
  /// In en, this message translates to:
  /// **'2. Put on reflective safety vests and place the warning triangle.'**
  String get dr02Step2;

  /// No description provided for @dr02Step3.
  ///
  /// In en, this message translates to:
  /// **'3. Check for any injuries and call 14 or 115 immediately if needed.'**
  String get dr02Step3;

  /// No description provided for @dr02Step4.
  ///
  /// In en, this message translates to:
  /// **'4. Take photos of both vehicles, plates, and the full scene.'**
  String get dr02Step4;

  /// No description provided for @dr02Step5.
  ///
  /// In en, this message translates to:
  /// **'5. Fill out the joint accident declaration (constat).'**
  String get dr02Step5;

  /// No description provided for @dr02ActionScene.
  ///
  /// In en, this message translates to:
  /// **'Take scene photos'**
  String get dr02ActionScene;

  /// No description provided for @dr02ActionTow.
  ///
  /// In en, this message translates to:
  /// **'Request a tow'**
  String get dr02ActionTow;

  /// No description provided for @dr02OfflineCallDirect.
  ///
  /// In en, this message translates to:
  /// **'Emergency numbers work offline without mobile data.'**
  String get dr02OfflineCallDirect;

  /// No description provided for @pp08Title.
  ///
  /// In en, this message translates to:
  /// **'Offline Notice'**
  String get pp08Title;

  /// No description provided for @pp08NoConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get pp08NoConnectionTitle;

  /// No description provided for @pp08NoConnectionMessage.
  ///
  /// In en, this message translates to:
  /// **'You can keep taking photos and filling your claim. Everything is sent when you are online. A tow needs a connection, so call for help now:'**
  String get pp08NoConnectionMessage;

  /// No description provided for @pp08CivilProt.
  ///
  /// In en, this message translates to:
  /// **'Civil prot.'**
  String get pp08CivilProt;

  /// No description provided for @pp08OkButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get pp08OkButton;

  /// No description provided for @pp08Subtitle.
  ///
  /// In en, this message translates to:
  /// **'You are currently working offline without internet access. Actions will sync automatically when connectivity is restored.'**
  String get pp08Subtitle;

  /// No description provided for @pp08DirectNumbersTitle.
  ///
  /// In en, this message translates to:
  /// **'Direct Emergency Lines'**
  String get pp08DirectNumbersTitle;

  /// No description provided for @pp08Close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pp08Close;

  /// No description provided for @dr11Title.
  ///
  /// In en, this message translates to:
  /// **'My storage'**
  String get dr11Title;

  /// No description provided for @dr11PhotoCountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} photos · kept on this device'**
  String dr11PhotoCountSubtitle(int count);

  /// No description provided for @dr11StorageNotice.
  ///
  /// In en, this message translates to:
  /// **'Only photos taken in AcciTrack are kept here. They cannot be imported or edited.'**
  String get dr11StorageNotice;

  /// No description provided for @dr11FilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dr11FilterAll;

  /// No description provided for @dr11FilterScene.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get dr11FilterScene;

  /// No description provided for @dr11FilterPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get dr11FilterPlate;

  /// No description provided for @dr11FilterDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get dr11FilterDamage;

  /// No description provided for @dr11FilterConstat.
  ///
  /// In en, this message translates to:
  /// **'Constat'**
  String get dr11FilterConstat;

  /// No description provided for @dr11FilterOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get dr11FilterOther;

  /// No description provided for @dr11FilterOtherParty.
  ///
  /// In en, this message translates to:
  /// **'Other party'**
  String get dr11FilterOtherParty;

  /// No description provided for @dr11FilterDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get dr11FilterDocument;

  /// No description provided for @dr11RetentionWarning.
  ///
  /// In en, this message translates to:
  /// **'Photos are retained for 30 days unless linked to a submitted claim.'**
  String get dr11RetentionWarning;

  /// No description provided for @dr11BadgeUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get dr11BadgeUsed;

  /// No description provided for @dr11DaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String dr11DaysLeft(int days);

  /// No description provided for @dr11ExpiringWarning.
  ///
  /// In en, this message translates to:
  /// **'{count} photos will be removed in {days} days if unused.'**
  String dr11ExpiringWarning(int count, int days);

  /// No description provided for @dr11EmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No stored photos'**
  String get dr11EmptyTitle;

  /// No description provided for @dr11EmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photos taken in-app will appear here for 30 days.'**
  String get dr11EmptySubtitle;

  /// No description provided for @dr11AddPhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get dr11AddPhotoButton;

  /// No description provided for @dr11TakeAPhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get dr11TakeAPhotoButton;

  /// No description provided for @dr12Title.
  ///
  /// In en, this message translates to:
  /// **'Photo Details'**
  String get dr12Title;

  /// No description provided for @dr12ScenePhoto.
  ///
  /// In en, this message translates to:
  /// **'Scene photo'**
  String get dr12ScenePhoto;

  /// No description provided for @dr12FieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get dr12FieldType;

  /// No description provided for @dr12FieldVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get dr12FieldVehicle;

  /// No description provided for @dr12FieldPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get dr12FieldPlate;

  /// No description provided for @dr12FieldPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get dr12FieldPlace;

  /// No description provided for @dr12FieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get dr12FieldStatus;

  /// No description provided for @dr12StatusNotUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used in a claim'**
  String get dr12StatusNotUsed;

  /// No description provided for @dr12StatusUsed.
  ///
  /// In en, this message translates to:
  /// **'Used in a claim'**
  String get dr12StatusUsed;

  /// No description provided for @dr12IntegrityNote.
  ///
  /// In en, this message translates to:
  /// **'Original photo. Time and place were recorded by the app and cannot be changed.'**
  String get dr12IntegrityNote;

  /// No description provided for @dr12MetadataTitle.
  ///
  /// In en, this message translates to:
  /// **'Evidence Stamp & Metadata'**
  String get dr12MetadataTitle;

  /// No description provided for @dr12CapturedAt.
  ///
  /// In en, this message translates to:
  /// **'Captured: {date}'**
  String dr12CapturedAt(String date);

  /// No description provided for @dr12Location.
  ///
  /// In en, this message translates to:
  /// **'GPS Location: {lat}, {lng}'**
  String dr12Location(String lat, String lng);

  /// No description provided for @dr12Vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle: {vehicle}'**
  String dr12Vehicle(String vehicle);

  /// No description provided for @dr12Hash.
  ///
  /// In en, this message translates to:
  /// **'Original SHA-256: {hash}'**
  String dr12Hash(String hash);

  /// No description provided for @dr12ActionAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach to a claim'**
  String get dr12ActionAttach;

  /// No description provided for @dr12ActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get dr12ActionDelete;

  /// No description provided for @pp03Title.
  ///
  /// In en, this message translates to:
  /// **'Select from My Storage'**
  String get pp03Title;

  /// No description provided for @pp03ChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose from My storage'**
  String get pp03ChooseTitle;

  /// No description provided for @pp03ForSlot.
  ///
  /// In en, this message translates to:
  /// **'For: {slot}'**
  String pp03ForSlot(String slot);

  /// No description provided for @pp03SelectedNote.
  ///
  /// In en, this message translates to:
  /// **'{count} selected · only photos taken in AcciTrack are listed'**
  String pp03SelectedNote(int count);

  /// No description provided for @pp03AttachCount.
  ///
  /// In en, this message translates to:
  /// **'Attach {count} photos'**
  String pp03AttachCount(int count);

  /// No description provided for @pp03TakeNewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a new photo'**
  String get pp03TakeNewPhoto;

  /// No description provided for @pp03Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a previously captured photo for this claim slot'**
  String get pp03Subtitle;

  /// No description provided for @pp03SelectAction.
  ///
  /// In en, this message translates to:
  /// **'Select Photo'**
  String get pp03SelectAction;

  /// No description provided for @pp03NoMatchingPhotos.
  ///
  /// In en, this message translates to:
  /// **'No matching photos found in My Storage.'**
  String get pp03NoMatchingPhotos;

  /// No description provided for @pp11Title.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get pp11Title;

  /// No description provided for @pp11DeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get pp11DeleteTitle;

  /// No description provided for @pp11DeleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from My storage for good. This photo is not used in any claim.'**
  String get pp11DeleteSubtitle;

  /// No description provided for @pp11DeletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get pp11DeletePhoto;

  /// No description provided for @pp11KeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get pp11KeepIt;

  /// No description provided for @pp11Message.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this photo? If it is already attached to an active claim, it cannot be deleted.'**
  String get pp11Message;

  /// No description provided for @pp11ConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get pp11ConfirmButton;

  /// No description provided for @pp11CancelButton.
  ///
  /// In en, this message translates to:
  /// **'Keep Photo'**
  String get pp11CancelButton;

  /// No description provided for @dr13ModePlate.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get dr13ModePlate;

  /// No description provided for @dr13ModeScene.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get dr13ModeScene;

  /// No description provided for @dr13ModeDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get dr13ModeDocument;

  /// No description provided for @dr13ModeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get dr13ModeOther;

  /// No description provided for @dr13PlateGuideText.
  ///
  /// In en, this message translates to:
  /// **'Fit the whole plate inside the frame'**
  String get dr13PlateGuideText;

  /// No description provided for @dr13DocGuideText.
  ///
  /// In en, this message translates to:
  /// **'Align document edges inside guidelines'**
  String get dr13DocGuideText;

  /// No description provided for @dr13GpsAccuracy.
  ///
  /// In en, this message translates to:
  /// **'GPS: ±{meters}m'**
  String dr13GpsAccuracy(String meters);

  /// No description provided for @dr13ShutterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Capture photo'**
  String get dr13ShutterTooltip;

  /// No description provided for @dr13PermissionButton.
  ///
  /// In en, this message translates to:
  /// **'Grant Camera Permissions'**
  String get dr13PermissionButton;

  /// No description provided for @pp04Title.
  ///
  /// In en, this message translates to:
  /// **'Photo Verification'**
  String get pp04Title;

  /// No description provided for @pp04RetakeButton.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get pp04RetakeButton;

  /// No description provided for @pp04UsePhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Use Photo'**
  String get pp04UsePhotoButton;

  /// No description provided for @pp04QualityCheckPass.
  ///
  /// In en, this message translates to:
  /// **'Quality check passed: clarity and lighting verified.'**
  String get pp04QualityCheckPass;

  /// No description provided for @pp04QualityCheckFail.
  ///
  /// In en, this message translates to:
  /// **'Quality check warning: photo may be blurry or poorly lit.'**
  String get pp04QualityCheckFail;

  /// No description provided for @pp06Title.
  ///
  /// In en, this message translates to:
  /// **'Camera & Location Access'**
  String get pp06Title;

  /// No description provided for @pp06Message.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack captures photos exclusively through the in-app camera with tamper-evident timestamp and GPS location stamps for official insurance verification.'**
  String get pp06Message;

  /// No description provided for @pp06GrantButton.
  ///
  /// In en, this message translates to:
  /// **'Enable Camera & GPS'**
  String get pp06GrantButton;

  /// No description provided for @pp06NotNowButton.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pp06NotNowButton;

  /// No description provided for @dr13TitlePlate.
  ///
  /// In en, this message translates to:
  /// **'Plate close-up'**
  String get dr13TitlePlate;

  /// No description provided for @dr13TitleScene.
  ///
  /// In en, this message translates to:
  /// **'Scene overview'**
  String get dr13TitleScene;

  /// No description provided for @dr13TitleDocument.
  ///
  /// In en, this message translates to:
  /// **'Document photo'**
  String get dr13TitleDocument;

  /// No description provided for @dr13TitleOther.
  ///
  /// In en, this message translates to:
  /// **'Other photo'**
  String get dr13TitleOther;

  /// No description provided for @dr13PhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'1 photo required'**
  String get dr13PhotoRequired;

  /// No description provided for @dr13PhotosCaptured.
  ///
  /// In en, this message translates to:
  /// **'{count} photos captured'**
  String dr13PhotosCaptured(int count);

  /// No description provided for @dr13ExpectedPlate.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get dr13ExpectedPlate;

  /// No description provided for @dr13UseCount.
  ///
  /// In en, this message translates to:
  /// **'Use {count}'**
  String dr13UseCount(int count);

  /// No description provided for @dr13FooterNotice.
  ///
  /// In en, this message translates to:
  /// **'Photos can only be taken here. Time and place are added automatically and cannot be edited.'**
  String get dr13FooterNotice;

  /// No description provided for @pp04PlateReadable.
  ///
  /// In en, this message translates to:
  /// **'Is the plate readable?'**
  String get pp04PlateReadable;

  /// No description provided for @pp04PhotoClear.
  ///
  /// In en, this message translates to:
  /// **'Is the photo clear?'**
  String get pp04PhotoClear;

  /// No description provided for @pp04Subtitle.
  ///
  /// In en, this message translates to:
  /// **'{type} · photo {current} of {total}'**
  String pp04Subtitle(String type, int current, int total);

  /// No description provided for @pp04Retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get pp04Retake;

  /// No description provided for @pp04UsePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get pp04UsePhoto;

  /// No description provided for @pp06AllowCameraAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access'**
  String get pp06AllowCameraAccess;

  /// No description provided for @pp06CameraExplanation.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack needs the camera to take evidence photos. Nothing is taken unless you press the shutter.'**
  String get pp06CameraExplanation;

  /// No description provided for @pp06AllowButton.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get pp06AllowButton;

  /// No description provided for @dr03Title.
  ///
  /// In en, this message translates to:
  /// **'My vehicles'**
  String get dr03Title;

  /// No description provided for @dr03Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Used to check your photos'**
  String get dr03Subtitle;

  /// No description provided for @dr03AddVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle'**
  String get dr03AddVehicle;

  /// No description provided for @dr03Primary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get dr03Primary;

  /// No description provided for @dr03Insurer.
  ///
  /// In en, this message translates to:
  /// **'Insurer'**
  String get dr03Insurer;

  /// No description provided for @dr03Policy.
  ///
  /// In en, this message translates to:
  /// **'Policy'**
  String get dr03Policy;

  /// No description provided for @dr03PolicyVerified.
  ///
  /// In en, this message translates to:
  /// **'Policy verified'**
  String get dr03PolicyVerified;

  /// No description provided for @dr03ToBeVerified.
  ///
  /// In en, this message translates to:
  /// **'To be verified'**
  String get dr03ToBeVerified;

  /// No description provided for @dr03ExpiresInDays.
  ///
  /// In en, this message translates to:
  /// **'Expires in {days} days'**
  String dr03ExpiresInDays(int days);

  /// No description provided for @dr03ExpiresInMonths.
  ///
  /// In en, this message translates to:
  /// **'Expires in {months} months'**
  String dr03ExpiresInMonths(int months);

  /// No description provided for @dr03Expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get dr03Expired;

  /// No description provided for @dr03FooterNotice.
  ///
  /// In en, this message translates to:
  /// **'These details are used only to compare your claim photos with your plate. Your insurer verifies the policy.'**
  String get dr03FooterNotice;

  /// No description provided for @dr03EmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicles yet'**
  String get dr03EmptyTitle;

  /// No description provided for @dr03EmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your vehicle to start filing claims and tracking your policies.'**
  String get dr03EmptySubtitle;

  /// No description provided for @dr03SetPrimary.
  ///
  /// In en, this message translates to:
  /// **'Set as primary'**
  String get dr03SetPrimary;

  /// No description provided for @dr03Edit.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get dr03Edit;

  /// No description provided for @dr03Delete.
  ///
  /// In en, this message translates to:
  /// **'Delete vehicle'**
  String get dr03Delete;

  /// No description provided for @dr04TitleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle'**
  String get dr04TitleAdd;

  /// No description provided for @dr04TitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get dr04TitleEdit;

  /// No description provided for @dr04PlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get dr04PlateNumber;

  /// No description provided for @dr04PlateHint.
  ///
  /// In en, this message translates to:
  /// **'12345 116 16'**
  String get dr04PlateHint;

  /// No description provided for @dr04Make.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get dr04Make;

  /// No description provided for @dr04MakeHint.
  ///
  /// In en, this message translates to:
  /// **'Renault'**
  String get dr04MakeHint;

  /// No description provided for @dr04Model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get dr04Model;

  /// No description provided for @dr04ModelHint.
  ///
  /// In en, this message translates to:
  /// **'Clio'**
  String get dr04ModelHint;

  /// No description provided for @dr04Year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get dr04Year;

  /// No description provided for @dr04YearHint.
  ///
  /// In en, this message translates to:
  /// **'2021'**
  String get dr04YearHint;

  /// No description provided for @dr04TechInspection.
  ///
  /// In en, this message translates to:
  /// **'Technical inspection (optional)'**
  String get dr04TechInspection;

  /// No description provided for @dr04TechInspectionHint.
  ///
  /// In en, this message translates to:
  /// **'dd/mm/yyyy'**
  String get dr04TechInspectionHint;

  /// No description provided for @dr04InsuranceCompany.
  ///
  /// In en, this message translates to:
  /// **'Insurance company'**
  String get dr04InsuranceCompany;

  /// No description provided for @dr04PolicyNumber.
  ///
  /// In en, this message translates to:
  /// **'Policy number'**
  String get dr04PolicyNumber;

  /// No description provided for @dr04PolicyNumberHint.
  ///
  /// In en, this message translates to:
  /// **'POL-2041'**
  String get dr04PolicyNumberHint;

  /// No description provided for @dr04PolicyExpires.
  ///
  /// In en, this message translates to:
  /// **'Policy expires'**
  String get dr04PolicyExpires;

  /// No description provided for @dr04PolicyExpiresHint.
  ///
  /// In en, this message translates to:
  /// **'dd/mm/yyyy'**
  String get dr04PolicyExpiresHint;

  /// No description provided for @dr04PrimaryVehicle.
  ///
  /// In en, this message translates to:
  /// **'Primary vehicle'**
  String get dr04PrimaryVehicle;

  /// No description provided for @dr04PrimarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used first when you start a claim.'**
  String get dr04PrimarySubtitle;

  /// No description provided for @dr04FooterNotice.
  ///
  /// In en, this message translates to:
  /// **'Your insurer will verify this policy. Changing the insurer or policy resets verification.'**
  String get dr04FooterNotice;

  /// No description provided for @dr04SaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save vehicle'**
  String get dr04SaveButton;

  /// No description provided for @dr04ErrorPlate.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid plate (e.g. 12345 116 16)'**
  String get dr04ErrorPlate;

  /// No description provided for @dr04ErrorMake.
  ///
  /// In en, this message translates to:
  /// **'Make is required'**
  String get dr04ErrorMake;

  /// No description provided for @dr04ErrorModel.
  ///
  /// In en, this message translates to:
  /// **'Model is required'**
  String get dr04ErrorModel;

  /// No description provided for @dr04ErrorYear.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid year'**
  String get dr04ErrorYear;

  /// No description provided for @dr04ErrorInsurer.
  ///
  /// In en, this message translates to:
  /// **'Insurance company is required'**
  String get dr04ErrorInsurer;

  /// No description provided for @dr04ErrorPolicy.
  ///
  /// In en, this message translates to:
  /// **'Policy number is required'**
  String get dr04ErrorPolicy;

  /// No description provided for @dr04ErrorExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry date is required'**
  String get dr04ErrorExpiry;

  /// No description provided for @pp10Title.
  ///
  /// In en, this message translates to:
  /// **'Delete this vehicle?'**
  String get pp10Title;

  /// No description provided for @pp10Message.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} will be removed from your garage. Vehicles with an open claim cannot be deleted.'**
  String pp10Message(String vehicle);

  /// No description provided for @pp10Confirm.
  ///
  /// In en, this message translates to:
  /// **'Delete vehicle'**
  String get pp10Confirm;

  /// No description provided for @pp10Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pp10Cancel;

  /// No description provided for @claimFormNewClaim.
  ///
  /// In en, this message translates to:
  /// **'New claim'**
  String get claimFormNewClaim;

  /// No description provided for @claimFormStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 11 · Saved on this device'**
  String claimFormStepOf(int step);

  /// No description provided for @claimFormSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get claimFormSaved;

  /// No description provided for @claimFormNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get claimFormNext;

  /// No description provided for @claimFormBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get claimFormBack;

  /// No description provided for @claimFormSend.
  ///
  /// In en, this message translates to:
  /// **'Send claim'**
  String get claimFormSend;

  /// No description provided for @claimFormRequiredMissing.
  ///
  /// In en, this message translates to:
  /// **'{count} required items are missing.'**
  String claimFormRequiredMissing(int count);

  /// No description provided for @pp02Title.
  ///
  /// In en, this message translates to:
  /// **'Leave the claim form?'**
  String get pp02Title;

  /// No description provided for @pp02Message.
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved on this device. You can continue later, within the declaration deadline.'**
  String get pp02Message;

  /// No description provided for @pp02SaveExit.
  ///
  /// In en, this message translates to:
  /// **'Save and exit'**
  String get pp02SaveExit;

  /// No description provided for @pp02KeepFilling.
  ///
  /// In en, this message translates to:
  /// **'Keep filling'**
  String get pp02KeepFilling;

  /// No description provided for @pp02Discard.
  ///
  /// In en, this message translates to:
  /// **'Discard this draft'**
  String get pp02Discard;

  /// No description provided for @dr14Title.
  ///
  /// In en, this message translates to:
  /// **'Accident location'**
  String get dr14Title;

  /// No description provided for @dr14DragPin.
  ///
  /// In en, this message translates to:
  /// **'Drag the map to place the pin'**
  String get dr14DragPin;

  /// No description provided for @dr14Address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get dr14Address;

  /// No description provided for @dr14Suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested from the map. You can edit it.'**
  String get dr14Suggested;

  /// No description provided for @dr14UseLocation.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get dr14UseLocation;

  /// No description provided for @dr14GpsAccuracyPill.
  ///
  /// In en, this message translates to:
  /// **'GPS ±{accuracy} m'**
  String dr14GpsAccuracyPill(int accuracy);

  /// No description provided for @reviewDeadlineStrip.
  ///
  /// In en, this message translates to:
  /// **'Declare within 7 days of the accident · 5 days left'**
  String get reviewDeadlineStrip;

  /// No description provided for @reviewDeclaration.
  ///
  /// In en, this message translates to:
  /// **'I declare that the information given is true and complete.'**
  String get reviewDeclaration;

  /// No description provided for @reviewSignHere.
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get reviewSignHere;

  /// No description provided for @reviewClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get reviewClear;

  /// No description provided for @dr05Title.
  ///
  /// In en, this message translates to:
  /// **'My claims'**
  String get dr05Title;

  /// No description provided for @dr05TabInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get dr05TabInProgress;

  /// No description provided for @dr05TabClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get dr05TabClosed;

  /// No description provided for @dr05EmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No claims in this tab'**
  String get dr05EmptyTitle;

  /// No description provided for @dr05EmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'When you report an accident, your claims will appear here.'**
  String get dr05EmptySubtitle;

  /// No description provided for @dr05NewClaimButton.
  ///
  /// In en, this message translates to:
  /// **'New claim'**
  String get dr05NewClaimButton;

  /// No description provided for @dr05DeadlineDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days left to declare'**
  String dr05DeadlineDays(int days);

  /// No description provided for @dr06Title.
  ///
  /// In en, this message translates to:
  /// **'Claim {claimNumber}'**
  String dr06Title(String claimNumber);

  /// No description provided for @dr06TimelineSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get dr06TimelineSubmitted;

  /// No description provided for @dr06TimelineReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get dr06TimelineReview;

  /// No description provided for @dr06TimelineAction.
  ///
  /// In en, this message translates to:
  /// **'Inspection / Info'**
  String get dr06TimelineAction;

  /// No description provided for @dr06TimelineDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get dr06TimelineDecision;

  /// No description provided for @dr06InfoRequestedBanner.
  ///
  /// In en, this message translates to:
  /// **'Action required: Additional information requested'**
  String get dr06InfoRequestedBanner;

  /// No description provided for @dr06InfoReplyButton.
  ///
  /// In en, this message translates to:
  /// **'Reply now'**
  String get dr06InfoReplyButton;

  /// No description provided for @dr06OfficeVisitBanner.
  ///
  /// In en, this message translates to:
  /// **'Office visit scheduled'**
  String get dr06OfficeVisitBanner;

  /// No description provided for @dr06OfficeVisitButton.
  ///
  /// In en, this message translates to:
  /// **'View appointment'**
  String get dr06OfficeVisitButton;

  /// No description provided for @dr06SectionVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle & Insurance'**
  String get dr06SectionVehicle;

  /// No description provided for @dr06SectionEvidence.
  ///
  /// In en, this message translates to:
  /// **'Attached evidence'**
  String get dr06SectionEvidence;

  /// No description provided for @dr06AddDocumentsButton.
  ///
  /// In en, this message translates to:
  /// **'Add more documents'**
  String get dr06AddDocumentsButton;

  /// No description provided for @dr06SectionChat.
  ///
  /// In en, this message translates to:
  /// **'Adjuster discussion'**
  String get dr06SectionChat;

  /// No description provided for @dr06OpenChatButton.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get dr06OpenChatButton;

  /// No description provided for @dr06WithdrawOption.
  ///
  /// In en, this message translates to:
  /// **'Withdraw claim'**
  String get dr06WithdrawOption;

  /// No description provided for @dr07Title.
  ///
  /// In en, this message translates to:
  /// **'Add documents'**
  String get dr07Title;

  /// No description provided for @dr07Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Add complementary photos or receipts to your claim.'**
  String get dr07Subtitle;

  /// No description provided for @dr07NotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Document notes'**
  String get dr07NotesLabel;

  /// No description provided for @dr07SubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Send documents'**
  String get dr07SubmitButton;

  /// No description provided for @dr08Title.
  ///
  /// In en, this message translates to:
  /// **'Information request'**
  String get dr08Title;

  /// No description provided for @dr08AdjusterMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjuster\'s request'**
  String get dr08AdjusterMessageTitle;

  /// No description provided for @dr08YourReplyLabel.
  ///
  /// In en, this message translates to:
  /// **'Your response'**
  String get dr08YourReplyLabel;

  /// No description provided for @dr08SendReplyButton.
  ///
  /// In en, this message translates to:
  /// **'Send response'**
  String get dr08SendReplyButton;

  /// No description provided for @dr09Title.
  ///
  /// In en, this message translates to:
  /// **'Office visit'**
  String get dr09Title;

  /// No description provided for @dr09AppointmentWindow.
  ///
  /// In en, this message translates to:
  /// **'Appointment window'**
  String get dr09AppointmentWindow;

  /// No description provided for @dr09BranchDetails.
  ///
  /// In en, this message translates to:
  /// **'Agency details'**
  String get dr09BranchDetails;

  /// No description provided for @dr09DocumentsRequired.
  ///
  /// In en, this message translates to:
  /// **'Documents to bring'**
  String get dr09DocumentsRequired;

  /// No description provided for @dr09AcknowledgeButton.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge appointment'**
  String get dr09AcknowledgeButton;

  /// No description provided for @dr09AcknowledgedBadge.
  ///
  /// In en, this message translates to:
  /// **'Appointment confirmed'**
  String get dr09AcknowledgedBadge;

  /// No description provided for @dr10Title.
  ///
  /// In en, this message translates to:
  /// **'Claim chat'**
  String get dr10Title;

  /// No description provided for @dr10Placeholder.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get dr10Placeholder;

  /// No description provided for @dr10Send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get dr10Send;

  /// No description provided for @pp05SentTitle.
  ///
  /// In en, this message translates to:
  /// **'Claim submitted!'**
  String get pp05SentTitle;

  /// No description provided for @pp05QueuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Claim queued offline'**
  String get pp05QueuedTitle;

  /// No description provided for @pp05SentBody.
  ///
  /// In en, this message translates to:
  /// **'Your claim has been submitted to your insurer. Claim number: {claimNumber}'**
  String pp05SentBody(String claimNumber);

  /// No description provided for @pp05QueuedBody.
  ///
  /// In en, this message translates to:
  /// **'You are currently offline. Your claim has been saved safely on your device and will be sent automatically once reconnected.'**
  String get pp05QueuedBody;

  /// No description provided for @pp05ViewClaims.
  ///
  /// In en, this message translates to:
  /// **'View My Claims'**
  String get pp05ViewClaims;

  /// No description provided for @pp12Title.
  ///
  /// In en, this message translates to:
  /// **'Confirm appointment'**
  String get pp12Title;

  /// No description provided for @pp12Body.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your availability for the scheduled appointment at the agency.'**
  String get pp12Body;

  /// No description provided for @pp12Confirm.
  ///
  /// In en, this message translates to:
  /// **'I confirm'**
  String get pp12Confirm;

  /// No description provided for @pp12Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pp12Cancel;

  /// No description provided for @pp14Title.
  ///
  /// In en, this message translates to:
  /// **'Withdraw claim'**
  String get pp14Title;

  /// No description provided for @pp14Warning.
  ///
  /// In en, this message translates to:
  /// **'A withdrawn claim cannot be reopened. You can file a new one while the declaration deadline is open.'**
  String get pp14Warning;

  /// No description provided for @pp14ReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for withdrawal (optional)'**
  String get pp14ReasonLabel;

  /// No description provided for @pp14Confirm.
  ///
  /// In en, this message translates to:
  /// **'Withdraw claim'**
  String get pp14Confirm;

  /// No description provided for @pp14Cancel.
  ///
  /// In en, this message translates to:
  /// **'Keep claim'**
  String get pp14Cancel;

  /// No description provided for @dr15Title.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get dr15Title;

  /// No description provided for @dr15EmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get dr15EmptyTitle;

  /// No description provided for @dr15EmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Important claim updates and inspection alerts will appear here.'**
  String get dr15EmptySubtitle;

  /// No description provided for @dr15MarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get dr15MarkAllRead;

  /// No description provided for @dr15LoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notifications'**
  String get dr15LoadError;

  /// No description provided for @dr15Today.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get dr15Today;

  /// No description provided for @dr15Earlier.
  ///
  /// In en, this message translates to:
  /// **'EARLIER'**
  String get dr15Earlier;

  /// No description provided for @dr15Yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dr15Yesterday;

  /// No description provided for @dr15MarkReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update notification status'**
  String get dr15MarkReadFailed;

  /// No description provided for @notifInfoRequestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Action required'**
  String get notifInfoRequestedTitle;

  /// No description provided for @notifInfoRequestedBody.
  ///
  /// In en, this message translates to:
  /// **'Adjuster requested details for claim {claimNumber}'**
  String notifInfoRequestedBody(String claimNumber);

  /// No description provided for @notifClaimApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Claim approved'**
  String get notifClaimApprovedTitle;

  /// No description provided for @notifClaimApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Claim {claimNumber} has been approved.'**
  String notifClaimApprovedBody(String claimNumber);

  /// No description provided for @dr16Title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get dr16Title;

  /// No description provided for @dr16SectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get dr16SectionAccount;

  /// No description provided for @dr16EditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get dr16EditProfile;

  /// No description provided for @dr16MyVehicles.
  ///
  /// In en, this message translates to:
  /// **'My vehicles'**
  String get dr16MyVehicles;

  /// No description provided for @dr16MySubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get dr16MySubscription;

  /// No description provided for @dr16SectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get dr16SectionPreferences;

  /// No description provided for @dr16Language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get dr16Language;

  /// No description provided for @dr16AppLock.
  ///
  /// In en, this message translates to:
  /// **'App PIN lock'**
  String get dr16AppLock;

  /// No description provided for @dr16SectionLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal & About'**
  String get dr16SectionLegal;

  /// No description provided for @dr16PrivacyData.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get dr16PrivacyData;

  /// No description provided for @dr16HelpAbout.
  ///
  /// In en, this message translates to:
  /// **'Help & about'**
  String get dr16HelpAbout;

  /// No description provided for @dr16Logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get dr16Logout;

  /// No description provided for @dr17Title.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get dr17Title;

  /// No description provided for @dr17FullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get dr17FullName;

  /// No description provided for @dr17Phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get dr17Phone;

  /// No description provided for @dr17Wilaya.
  ///
  /// In en, this message translates to:
  /// **'Wilaya / City'**
  String get dr17Wilaya;

  /// No description provided for @dr17LicenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Driving licence number'**
  String get dr17LicenceNumber;

  /// No description provided for @dr17SaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get dr17SaveButton;

  /// No description provided for @dr17SuccessNotice.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get dr17SuccessNotice;

  /// No description provided for @dr18Title.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get dr18Title;

  /// No description provided for @dr18ExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get dr18ExportTitle;

  /// No description provided for @dr18ExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download a copy of your personal data and claim records.'**
  String get dr18ExportSubtitle;

  /// No description provided for @dr18ExportButton.
  ///
  /// In en, this message translates to:
  /// **'Request data export'**
  String get dr18ExportButton;

  /// No description provided for @dr18ExportRequested.
  ///
  /// In en, this message translates to:
  /// **'Export request queued. You will be notified when ready.'**
  String get dr18ExportRequested;

  /// No description provided for @dr18ClearCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Local cache'**
  String get dr18ClearCacheTitle;

  /// No description provided for @dr18ClearCacheSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clear temporary offline images and form drafts.'**
  String get dr18ClearCacheSubtitle;

  /// No description provided for @dr18ClearCacheButton.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get dr18ClearCacheButton;

  /// No description provided for @dr18CacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Local cache cleared.'**
  String get dr18CacheCleared;

  /// No description provided for @dr18DeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get dr18DeleteAccount;

  /// No description provided for @dr19Title.
  ///
  /// In en, this message translates to:
  /// **'Help & about'**
  String get dr19Title;

  /// No description provided for @dr19FaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get dr19FaqTitle;

  /// No description provided for @dr19Faq1Q.
  ///
  /// In en, this message translates to:
  /// **'How do I report an accident?'**
  String get dr19Faq1Q;

  /// No description provided for @dr19Faq1A.
  ///
  /// In en, this message translates to:
  /// **'Tap \'New claim\' on the home or claims screen. Complete the 11 steps and take required photos directly in the app camera.'**
  String get dr19Faq1A;

  /// No description provided for @dr19Faq2Q.
  ///
  /// In en, this message translates to:
  /// **'Can I use photos from my gallery?'**
  String get dr19Faq2Q;

  /// No description provided for @dr19Faq2A.
  ///
  /// In en, this message translates to:
  /// **'No. To ensure authenticity and fraud prevention, AcciTrack only accepts photos captured live through the in-app camera or stored in My Storage.'**
  String get dr19Faq2A;

  /// No description provided for @dr19Faq3Q.
  ///
  /// In en, this message translates to:
  /// **'What happens when I am offline?'**
  String get dr19Faq3Q;

  /// No description provided for @dr19Faq3A.
  ///
  /// In en, this message translates to:
  /// **'Your claim and photos are securely saved on your device. As soon as you regain internet connection, they are sent automatically.'**
  String get dr19Faq3A;

  /// No description provided for @dr19ContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get dr19ContactSupport;

  /// No description provided for @dr19SupportEmail.
  ///
  /// In en, this message translates to:
  /// **'support@accitrack.dz'**
  String get dr19SupportEmail;

  /// No description provided for @dr19AppVersion.
  ///
  /// In en, this message translates to:
  /// **'Version 0.1.0 (Proto)'**
  String get dr19AppVersion;

  /// No description provided for @ac12Title.
  ///
  /// In en, this message translates to:
  /// **'My subscription'**
  String get ac12Title;

  /// No description provided for @ac12PlanName.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack Driver Pro'**
  String get ac12PlanName;

  /// No description provided for @ac12StatusNone.
  ///
  /// In en, this message translates to:
  /// **'No active subscription'**
  String get ac12StatusNone;

  /// No description provided for @ac12StatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ac12StatusActive;

  /// No description provided for @ac12StatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get ac12StatusExpired;

  /// No description provided for @ac12StatusGrace.
  ///
  /// In en, this message translates to:
  /// **'Grace period'**
  String get ac12StatusGrace;

  /// No description provided for @ac12StatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get ac12StatusSuspended;

  /// No description provided for @ac12NoRenewal.
  ///
  /// In en, this message translates to:
  /// **'No renewal date'**
  String get ac12NoRenewal;

  /// No description provided for @ac12SoftWarning.
  ///
  /// In en, this message translates to:
  /// **'Subscription inactive. Running in grace mode.'**
  String get ac12SoftWarning;

  /// No description provided for @ac12RenewalDate.
  ///
  /// In en, this message translates to:
  /// **'Renews on: {date}'**
  String ac12RenewalDate(String date);

  /// No description provided for @ac12ManagedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is managed directly by your fleet manager or insurance company. No payments are processed in the app.'**
  String get ac12ManagedNotice;

  /// No description provided for @ac12FeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Included benefits'**
  String get ac12FeaturesTitle;

  /// No description provided for @ac12Feature1.
  ///
  /// In en, this message translates to:
  /// **'Unlimited accident declarations'**
  String get ac12Feature1;

  /// No description provided for @ac12Feature2.
  ///
  /// In en, this message translates to:
  /// **'Cryptographic photo watermarking & tamper check'**
  String get ac12Feature2;

  /// No description provided for @ac12Feature3.
  ///
  /// In en, this message translates to:
  /// **'Direct adjuster messaging'**
  String get ac12Feature3;

  /// No description provided for @ac12Feature4.
  ///
  /// In en, this message translates to:
  /// **'Assistance & roadside towing coordination'**
  String get ac12Feature4;

  /// No description provided for @pp07Title.
  ///
  /// In en, this message translates to:
  /// **'Subscription required'**
  String get pp07Title;

  /// No description provided for @pp07Body.
  ///
  /// In en, this message translates to:
  /// **'An active subscription or employer entitlement is required to declare new claims. Please contact your fleet manager or insurer.'**
  String get pp07Body;

  /// No description provided for @pp07ContactManager.
  ///
  /// In en, this message translates to:
  /// **'View subscription'**
  String get pp07ContactManager;

  /// No description provided for @pp07Close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pp07Close;

  /// No description provided for @pp09Title.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get pp09Title;

  /// No description provided for @pp09Body.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of AcciTrack? Unsaved drafts will remain safely on this device.'**
  String get pp09Body;

  /// No description provided for @pp09Confirm.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get pp09Confirm;

  /// No description provided for @pp09Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pp09Cancel;

  /// No description provided for @pp13Title.
  ///
  /// In en, this message translates to:
  /// **'Session expired'**
  String get pp13Title;

  /// No description provided for @pp13Body.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired for your security. Please log in again to continue.'**
  String get pp13Body;

  /// No description provided for @pp13Login.
  ///
  /// In en, this message translates to:
  /// **'Log in again'**
  String get pp13Login;

  /// No description provided for @pp15Title.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get pp15Title;

  /// No description provided for @pp15Body.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent. All your local data, vehicles and profile information will be deleted. Open claims cannot be deleted.'**
  String get pp15Body;

  /// No description provided for @pp15Confirm.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get pp15Confirm;

  /// No description provided for @pp15Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pp15Cancel;

  /// No description provided for @ac04Title.
  ///
  /// In en, this message translates to:
  /// **'Sign in with phone'**
  String get ac04Title;

  /// No description provided for @ac04Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your Algerian mobile number to receive a verification code'**
  String get ac04Subtitle;

  /// No description provided for @ac04PhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get ac04PhoneLabel;

  /// No description provided for @ac04PhoneHint.
  ///
  /// In en, this message translates to:
  /// **'0550 12 34 56'**
  String get ac04PhoneHint;

  /// No description provided for @ac04SendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get ac04SendCode;

  /// No description provided for @ac04UseCompanyId.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Company ID instead'**
  String get ac04UseCompanyId;

  /// No description provided for @ac04InvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Algerian mobile number (05, 06, or 07)'**
  String get ac04InvalidPhone;

  /// No description provided for @ac04CooldownMessage.
  ///
  /// In en, this message translates to:
  /// **'Please wait {seconds}s before requesting another code'**
  String ac04CooldownMessage(int seconds);

  /// No description provided for @ac04RateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many verification requests. Please try again later.'**
  String get ac04RateLimited;

  /// No description provided for @ac05Title.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get ac05Title;

  /// No description provided for @ac05Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {phone}'**
  String ac05Subtitle(String phone);

  /// No description provided for @ac05CodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get ac05CodeLabel;

  /// No description provided for @ac05Verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get ac05Verify;

  /// No description provided for @ac05ResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get ac05ResendCode;

  /// No description provided for @ac05ResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String ac05ResendIn(int seconds);

  /// No description provided for @ac05InvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Incorrect code. {remaining} attempts remaining.'**
  String ac05InvalidCode(int remaining);

  /// No description provided for @ac05TooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect attempts. Returning to phone entry...'**
  String get ac05TooManyAttempts;

  /// No description provided for @ac05ChangePhone.
  ///
  /// In en, this message translates to:
  /// **'Change phone number'**
  String get ac05ChangePhone;

  /// No description provided for @ac06Title.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Company ID'**
  String get ac06Title;

  /// No description provided for @ac06Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your company-issued identifier and access code'**
  String get ac06Subtitle;

  /// No description provided for @ac06IdLabel.
  ///
  /// In en, this message translates to:
  /// **'Company ID'**
  String get ac06IdLabel;

  /// No description provided for @ac06IdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ADJ-001 or CUS-102'**
  String get ac06IdHint;

  /// No description provided for @ac06CodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Access Code'**
  String get ac06CodeLabel;

  /// No description provided for @ac06CodeHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get ac06CodeHint;

  /// No description provided for @ac06SignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get ac06SignIn;

  /// No description provided for @ac06ForgotCode.
  ///
  /// In en, this message translates to:
  /// **'Forgot your access code?'**
  String get ac06ForgotCode;

  /// No description provided for @ac06ForgotCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Access codes are managed by your fleet manager or insurance company. Please contact your company administrator to request or reset your code.'**
  String get ac06ForgotCodeBody;

  /// No description provided for @ac06UsePhone.
  ///
  /// In en, this message translates to:
  /// **'Sign in with phone instead'**
  String get ac06UsePhone;

  /// No description provided for @ac06InvalidId.
  ///
  /// In en, this message translates to:
  /// **'Company ID cannot contain @ or be empty'**
  String get ac06InvalidId;

  /// No description provided for @ac07Title.
  ///
  /// In en, this message translates to:
  /// **'Consent & Privacy'**
  String get ac07Title;

  /// No description provided for @ac07Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Please review and accept our data processing terms'**
  String get ac07Subtitle;

  /// No description provided for @ac07TermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy & Law 18-07 Compliance'**
  String get ac07TermsTitle;

  /// No description provided for @ac07TermsBody.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack collects only the data strictly necessary to process your automotive insurance claims. Photos are stamped with GPS and timestamp for integrity. Subscriptions are read-only and no payment details are handled.'**
  String get ac07TermsBody;

  /// No description provided for @ac07Checkbox.
  ///
  /// In en, this message translates to:
  /// **'I agree to the processing of my claim data and vehicle photos in accordance with Law 18-07.'**
  String get ac07Checkbox;

  /// No description provided for @ac07Accept.
  ///
  /// In en, this message translates to:
  /// **'Accept & Continue'**
  String get ac07Accept;

  /// No description provided for @ac07Decline.
  ///
  /// In en, this message translates to:
  /// **'Decline & Exit'**
  String get ac07Decline;

  /// No description provided for @ac08Title.
  ///
  /// In en, this message translates to:
  /// **'Complete Profile'**
  String get ac08Title;

  /// No description provided for @ac08Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your personal details to complete account setup'**
  String get ac08Subtitle;

  /// No description provided for @ac08NameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get ac08NameLabel;

  /// No description provided for @ac08NameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Karim Benali'**
  String get ac08NameHint;

  /// No description provided for @ac08LangLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Language'**
  String get ac08LangLabel;

  /// No description provided for @ac08Continue.
  ///
  /// In en, this message translates to:
  /// **'Continue to App'**
  String get ac08Continue;

  /// No description provided for @ac08InvalidName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid full name (at least 2 characters)'**
  String get ac08InvalidName;

  /// No description provided for @ac09Title.
  ///
  /// In en, this message translates to:
  /// **'Set up App PIN'**
  String get ac09Title;

  /// No description provided for @ac09Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit PIN to secure your claims and photos'**
  String get ac09Subtitle;

  /// No description provided for @ac09ConfirmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your 4-digit PIN'**
  String get ac09ConfirmSubtitle;

  /// No description provided for @ac09TrivialPinError.
  ///
  /// In en, this message translates to:
  /// **'Choose a less predictable PIN (avoid 1234, 0000, etc.)'**
  String get ac09TrivialPinError;

  /// No description provided for @ac09MismatchError.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match. Please try again.'**
  String get ac09MismatchError;

  /// No description provided for @ac09EnableBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Enable biometric unlock'**
  String get ac09EnableBiometrics;

  /// No description provided for @ac09Save.
  ///
  /// In en, this message translates to:
  /// **'Save PIN'**
  String get ac09Save;

  /// No description provided for @ac09Skip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get ac09Skip;

  /// No description provided for @ac10Title.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get ac10Title;

  /// No description provided for @ac10Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock AcciTrack to continue'**
  String get ac10Subtitle;

  /// No description provided for @ac10WrongPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get ac10WrongPin;

  /// No description provided for @ac10RemainingAttempts.
  ///
  /// In en, this message translates to:
  /// **'{count} attempts remaining'**
  String ac10RemainingAttempts(int count);

  /// No description provided for @ac10LockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Try again in {seconds}s'**
  String ac10LockedOut(int seconds);

  /// No description provided for @ac10ForgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get ac10ForgotPin;

  /// No description provided for @ac10ForgotPinDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset PIN by signing out?'**
  String get ac10ForgotPinDialogTitle;

  /// No description provided for @ac10ForgotPinDialogBody.
  ///
  /// In en, this message translates to:
  /// **'For your security, resetting your PIN requires signing in again. Your saved offline claims and photos on this device will be preserved.'**
  String get ac10ForgotPinDialogBody;

  /// No description provided for @ac10ForgotPinSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out and reset'**
  String get ac10ForgotPinSignOut;

  /// No description provided for @ac10UseBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint / face'**
  String get ac10UseBiometrics;

  /// No description provided for @dr13OpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get dr13OpenSettings;

  /// No description provided for @dr13PermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is disabled in system settings. Enable it to take photos.'**
  String get dr13PermissionPermanentlyDenied;

  /// No description provided for @dr13GpsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GPS unavailable'**
  String get dr13GpsUnavailable;

  /// No description provided for @dr13OfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: photos are saved locally to My Storage'**
  String get dr13OfflineBanner;

  /// No description provided for @dr13SceneGuideText.
  ///
  /// In en, this message translates to:
  /// **'Capture the accident scene and road context'**
  String get dr13SceneGuideText;

  /// No description provided for @dr13OtherGuideText.
  ///
  /// In en, this message translates to:
  /// **'Fit damage area clearly inside guidelines'**
  String get dr13OtherGuideText;

  /// No description provided for @dr11AllVehicles.
  ///
  /// In en, this message translates to:
  /// **'All vehicles'**
  String get dr11AllVehicles;

  /// No description provided for @dr11OfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: showing photos stored on this device'**
  String get dr11OfflineBanner;

  /// No description provided for @pp11UsedWarning.
  ///
  /// In en, this message translates to:
  /// **'This photo is attached to a draft or claim. Deleting it will remove the attachment too.'**
  String get pp11UsedWarning;

  /// No description provided for @dr13Done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dr13Done;

  /// No description provided for @dr13SceneLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum 20 photos per scene session'**
  String get dr13SceneLimitReached;

  /// No description provided for @dr13SceneSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Scene photos saved'**
  String get dr13SceneSavedTitle;

  /// No description provided for @dr13SceneSavedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} photos saved to My Storage on this device.'**
  String dr13SceneSavedSubtitle(int count);

  /// No description provided for @dr13StartClaimNow.
  ///
  /// In en, this message translates to:
  /// **'Start claim now'**
  String get dr13StartClaimNow;

  /// No description provided for @dr13Later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get dr13Later;

  /// No description provided for @pp01Title.
  ///
  /// In en, this message translates to:
  /// **'New claim'**
  String get pp01Title;

  /// No description provided for @pp01StepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total} · Saved on this device'**
  String pp01StepProgress(int step, int total);

  /// No description provided for @pp01Back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get pp01Back;

  /// No description provided for @pp01Next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get pp01Next;

  /// No description provided for @pp01SendClaim.
  ///
  /// In en, this message translates to:
  /// **'Send claim'**
  String get pp01SendClaim;

  /// No description provided for @pp01DeadlineDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last day to declare} =1{1 day left to declare} other{{days} days left to declare}}'**
  String pp01DeadlineDaysLeft(int days);

  /// No description provided for @pp01DeadlineExpired.
  ///
  /// In en, this message translates to:
  /// **'Declaration deadline passed ({days}d overdue)'**
  String pp01DeadlineExpired(int days);

  /// No description provided for @pp01HitAndRunNote.
  ///
  /// In en, this message translates to:
  /// **'Hit-and-run selected: other vehicle details and papers are skipped.'**
  String get pp01HitAndRunNote;

  /// No description provided for @pp01Camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get pp01Camera;

  /// No description provided for @pp01MyStorage.
  ///
  /// In en, this message translates to:
  /// **'My Storage'**
  String get pp01MyStorage;

  /// No description provided for @pp01Step10Reassurance.
  ///
  /// In en, this message translates to:
  /// **'Your notes are shown to your adjuster exactly as you type them. We do not add or change anything.'**
  String get pp01Step10Reassurance;

  /// No description provided for @pp01Step10Optional.
  ///
  /// In en, this message translates to:
  /// **'Optional. You can leave this empty.'**
  String get pp01Step10Optional;

  /// No description provided for @pp01Step11Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Check everything. You can still edit any step.'**
  String get pp01Step11Subtitle;

  /// No description provided for @pp01Step11SummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary of answers'**
  String get pp01Step11SummaryTitle;

  /// No description provided for @pp01Step11Edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get pp01Step11Edit;

  /// No description provided for @pp01Step11SignatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver signature'**
  String get pp01Step11SignatureTitle;

  /// No description provided for @pp01Step11SignatureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign below using your finger. This signature will be affixed to your joint accident declaration.'**
  String get pp01Step11SignatureSubtitle;

  /// No description provided for @pp01Step11SignHint.
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get pp01Step11SignHint;

  /// No description provided for @pp01Step11Clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get pp01Step11Clear;

  /// No description provided for @pp01Step11SignatureLimit.
  ///
  /// In en, this message translates to:
  /// **'Signature size limit (20 KB) reached.'**
  String get pp01Step11SignatureLimit;

  /// No description provided for @pp01Step9Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Take them here, or choose ones from My storage.'**
  String get pp01Step9Subtitle;

  /// No description provided for @pp01Step9MissingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 required item is missing.} other{{count} required items are missing.}}'**
  String pp01Step9MissingCount(int count);

  /// No description provided for @pp01SlotAddedProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} added · at least {min}'**
  String pp01SlotAddedProgress(int count, int min);

  /// No description provided for @pp01SlotDone.
  ///
  /// In en, this message translates to:
  /// **'Done · {count} / {max}'**
  String pp01SlotDone(int count, int max);

  /// No description provided for @pp01SlotOptional.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max} · optional'**
  String pp01SlotOptional(int count, int max);

  /// No description provided for @pp01SlotRequiredChip.
  ///
  /// In en, this message translates to:
  /// **'Required ({count}/{min})'**
  String pp01SlotRequiredChip(int count, int min);

  /// No description provided for @pp02Body.
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved on this device. You can continue later, within the declaration deadline.'**
  String get pp02Body;

  /// No description provided for @dr05DraftsHeader.
  ///
  /// In en, this message translates to:
  /// **'Saved drafts'**
  String get dr05DraftsHeader;

  /// No description provided for @dr05SubmittedHeader.
  ///
  /// In en, this message translates to:
  /// **'Submitted claims'**
  String get dr05SubmittedHeader;

  /// No description provided for @dr05DraftStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 11'**
  String dr05DraftStep(int step);

  /// No description provided for @dr05DraftResume.
  ///
  /// In en, this message translates to:
  /// **'Continue draft'**
  String get dr05DraftResume;

  /// No description provided for @notifPermTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow deadline reminders'**
  String get notifPermTitle;

  /// No description provided for @notifPermBody.
  ///
  /// In en, this message translates to:
  /// **'AcciTrack uses local notifications to remind you before your mandatory accident declaration deadline expires.'**
  String get notifPermBody;

  /// No description provided for @notifPermAllow.
  ///
  /// In en, this message translates to:
  /// **'Enable reminders'**
  String get notifPermAllow;

  /// No description provided for @notifPermNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notifPermNotNow;

  /// No description provided for @pp05SendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sending your claim...'**
  String get pp05SendingTitle;

  /// No description provided for @pp05UploadProgress.
  ///
  /// In en, this message translates to:
  /// **'{uploaded} of {total} photos uploaded'**
  String pp05UploadProgress(int uploaded, int total);

  /// No description provided for @pp05SendingForm.
  ///
  /// In en, this message translates to:
  /// **'Registering claim with your insurer...'**
  String get pp05SendingForm;

  /// No description provided for @pp05QueuedOfflineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Your claim and photos are saved safely and will upload automatically when you reconnect.'**
  String get pp05QueuedOfflineSubtitle;

  /// No description provided for @pp05EntitlementBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription required to submit'**
  String get pp05EntitlementBlockedTitle;

  /// No description provided for @pp05EntitlementBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Your draft and photos remain safely saved in the queue. Once your plan is active, tap Retry to send.'**
  String get pp05EntitlementBlockedBody;

  /// No description provided for @pp05SendFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not send claim'**
  String get pp05SendFailedTitle;

  /// No description provided for @pp05RetryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get pp05RetryButton;

  /// No description provided for @pp05CloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pp05CloseButton;

  /// No description provided for @dr05QueuedHeader.
  ///
  /// In en, this message translates to:
  /// **'Queued & sending'**
  String get dr05QueuedHeader;

  /// No description provided for @dr05EntitlementBadge.
  ///
  /// In en, this message translates to:
  /// **'Subscription required'**
  String get dr05EntitlementBadge;

  /// No description provided for @dr05LoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load claims'**
  String get dr05LoadError;

  /// No description provided for @dr05LoadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Could not load more claims'**
  String get dr05LoadMoreError;

  /// No description provided for @dr05StatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get dr05StatusSubmitted;

  /// No description provided for @dr05StatusAwaitingReview.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get dr05StatusAwaitingReview;

  /// No description provided for @dr05StatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get dr05StatusUnderReview;

  /// No description provided for @dr05StatusRequiresInfo.
  ///
  /// In en, this message translates to:
  /// **'Information requested'**
  String get dr05StatusRequiresInfo;

  /// No description provided for @dr05StatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get dr05StatusApproved;

  /// No description provided for @dr05StatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get dr05StatusRejected;

  /// No description provided for @dr05StatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get dr05StatusClosed;

  /// No description provided for @dr05StatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get dr05StatusWithdrawn;

  /// No description provided for @dr05StatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get dr05StatusDraft;

  /// No description provided for @dr05DeclaredLateBadge.
  ///
  /// In en, this message translates to:
  /// **'Declared late'**
  String get dr05DeclaredLateBadge;

  /// No description provided for @dr06DetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Claim Details'**
  String get dr06DetailsTitle;

  /// No description provided for @dr06NotFound.
  ///
  /// In en, this message translates to:
  /// **'Claim not found'**
  String get dr06NotFound;

  /// No description provided for @dr06LoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load claim details'**
  String get dr06LoadError;

  /// No description provided for @dr06TimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Status timeline'**
  String get dr06TimelineTitle;

  /// No description provided for @dr06TimelineOfficeVisit.
  ///
  /// In en, this message translates to:
  /// **'Office visit'**
  String get dr06TimelineOfficeVisit;

  /// No description provided for @dr06PhotosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} photos'**
  String dr06PhotosCount(int count);

  /// No description provided for @dr06AddedLaterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} added later'**
  String dr06AddedLaterCount(int count);

  /// No description provided for @dr06ChatComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get dr06ChatComingSoon;

  /// No description provided for @dr06ChatComingSoonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Direct adjuster messaging will be available in the next update.'**
  String get dr06ChatComingSoonSubtitle;

  /// No description provided for @dr06AnswersTitle.
  ///
  /// In en, this message translates to:
  /// **'Claim answers'**
  String get dr06AnswersTitle;

  /// No description provided for @dr06AnswersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View what you sent'**
  String get dr06AnswersSubtitle;

  /// No description provided for @dr06AnswersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No submitted answers found.'**
  String get dr06AnswersEmpty;

  /// No description provided for @dr06DeadlineRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days} days left to declare'**
  String dr06DeadlineRemaining(int days);

  /// No description provided for @dr06DeclaredLate.
  ///
  /// In en, this message translates to:
  /// **'Declared after 7-day deadline'**
  String get dr06DeclaredLate;

  /// No description provided for @dr06EventSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Claim sent'**
  String get dr06EventSubmitted;

  /// No description provided for @dr06EventAwaitingReview.
  ///
  /// In en, this message translates to:
  /// **'Received by insurer'**
  String get dr06EventAwaitingReview;

  /// No description provided for @dr06EventUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get dr06EventUnderReview;

  /// No description provided for @dr06EventRequiresInfo.
  ///
  /// In en, this message translates to:
  /// **'Information requested'**
  String get dr06EventRequiresInfo;

  /// No description provided for @dr06EventApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get dr06EventApproved;

  /// No description provided for @dr06EventRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get dr06EventRejected;

  /// No description provided for @dr06EventClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get dr06EventClosed;

  /// No description provided for @dr06EventWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get dr06EventWithdrawn;

  /// No description provided for @dr06EventEvidenceAdded.
  ///
  /// In en, this message translates to:
  /// **'Document added later'**
  String get dr06EventEvidenceAdded;

  /// No description provided for @dr06EventIntegrityMismatch.
  ///
  /// In en, this message translates to:
  /// **'Photo check flagged'**
  String get dr06EventIntegrityMismatch;

  /// No description provided for @dr06AddedLaterBadge.
  ///
  /// In en, this message translates to:
  /// **'Added later'**
  String get dr06AddedLaterBadge;

  /// No description provided for @dr06SendingPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get dr06SendingPhotoLabel;

  /// No description provided for @dr06AttachRollbackBanner.
  ///
  /// In en, this message translates to:
  /// **'Could not attach photo(s). Removed from claim.'**
  String get dr06AttachRollbackBanner;

  /// No description provided for @dr07InfoBanner.
  ///
  /// In en, this message translates to:
  /// **'Photos you add now are marked added later and shown to your adjuster.'**
  String get dr07InfoBanner;

  /// No description provided for @dr07TakePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo now'**
  String get dr07TakePhotoTitle;

  /// No description provided for @dr07TakePhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'With the in-app camera'**
  String get dr07TakePhotoSubtitle;

  /// No description provided for @dr07StorageGridTitle.
  ///
  /// In en, this message translates to:
  /// **'Or choose from My storage'**
  String get dr07StorageGridTitle;

  /// No description provided for @dr07UnusedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unused'**
  String dr07UnusedCount(int count);

  /// No description provided for @dr07CategoryQuestion.
  ///
  /// In en, this message translates to:
  /// **'What are these?'**
  String get dr07CategoryQuestion;

  /// No description provided for @dr07CatOtherPapers.
  ///
  /// In en, this message translates to:
  /// **'Other driver\'s papers'**
  String get dr07CatOtherPapers;

  /// No description provided for @dr07CatDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get dr07CatDamage;

  /// No description provided for @dr07CatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get dr07CatOther;

  /// No description provided for @pp14ReasonMistake.
  ///
  /// In en, this message translates to:
  /// **'I made a mistake'**
  String get pp14ReasonMistake;

  /// No description provided for @pp14ReasonSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled directly with the other driver'**
  String get pp14ReasonSettled;

  /// No description provided for @pp14ReasonNoLonger.
  ///
  /// In en, this message translates to:
  /// **'I no longer want to claim'**
  String get pp14ReasonNoLonger;

  /// No description provided for @pp14ReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get pp14ReasonOther;

  /// No description provided for @pp14ErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not withdraw claim. Please check your connection and try again.'**
  String get pp14ErrorFailed;

  /// No description provided for @pp14WithdrawnSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Claim withdrawn.'**
  String get pp14WithdrawnSnackbar;

  /// No description provided for @ad01Title.
  ///
  /// In en, this message translates to:
  /// **'Claims queue'**
  String get ad01Title;

  /// No description provided for @ad01SearchHint.
  ///
  /// In en, this message translates to:
  /// **'Claim number or plate'**
  String get ad01SearchHint;

  /// No description provided for @ad01TabNew.
  ///
  /// In en, this message translates to:
  /// **'New · {count}'**
  String ad01TabNew(int count);

  /// No description provided for @ad01TabMine.
  ///
  /// In en, this message translates to:
  /// **'Mine · {count}'**
  String ad01TabMine(int count);

  /// No description provided for @ad01TabAll.
  ///
  /// In en, this message translates to:
  /// **'All · {count}'**
  String ad01TabAll(int count);

  /// No description provided for @ad01FilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get ad01FilterStatus;

  /// No description provided for @ad01FilterDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get ad01FilterDate;

  /// No description provided for @ad01FilterBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get ad01FilterBranch;

  /// No description provided for @ad01FilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ad01FilterAll;

  /// No description provided for @ad01ClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get ad01ClearFilters;

  /// No description provided for @ad01StatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get ad01StatusNew;

  /// No description provided for @ad01StatusAnswerReceived.
  ///
  /// In en, this message translates to:
  /// **'Answer received'**
  String get ad01StatusAnswerReceived;

  /// No description provided for @ad01StatusInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get ad01StatusInReview;

  /// No description provided for @ad01StatusInfoRequested.
  ///
  /// In en, this message translates to:
  /// **'Information requested'**
  String get ad01StatusInfoRequested;

  /// No description provided for @ad01StatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get ad01StatusApproved;

  /// No description provided for @ad01StatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get ad01StatusRejected;

  /// No description provided for @ad01StatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get ad01StatusClosed;

  /// No description provided for @ad01StatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get ad01StatusWithdrawn;

  /// No description provided for @ad01BadgeAddedLater.
  ///
  /// In en, this message translates to:
  /// **'Added later'**
  String get ad01BadgeAddedLater;

  /// No description provided for @ad01BadgeInjury.
  ///
  /// In en, this message translates to:
  /// **'Injury'**
  String get ad01BadgeInjury;

  /// No description provided for @ad01BadgeUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String ad01BadgeUnread(int count);

  /// No description provided for @ad01TakeCaseCta.
  ///
  /// In en, this message translates to:
  /// **'Take this case'**
  String get ad01TakeCaseCta;

  /// No description provided for @ad01EmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No claims in this queue'**
  String get ad01EmptyTitle;

  /// No description provided for @ad01EmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Claims matching your insurer and filters will appear here.'**
  String get ad01EmptySubtitle;

  /// No description provided for @ad01SentAgo.
  ///
  /// In en, this message translates to:
  /// **'Sent {ago}'**
  String ad01SentAgo(String ago);

  /// No description provided for @ad01UpdatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {ago}'**
  String ad01UpdatedAgo(String ago);

  /// No description provided for @ad02PlateCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Plate check'**
  String get ad02PlateCheckTitle;

  /// No description provided for @ad02PlateCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare by eye'**
  String get ad02PlateCheckSubtitle;

  /// No description provided for @ad02RegisteredInApp.
  ///
  /// In en, this message translates to:
  /// **'Registered in the app'**
  String get ad02RegisteredInApp;

  /// No description provided for @ad02PlatePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Plate photo'**
  String get ad02PlatePhotoLabel;

  /// No description provided for @ad02PlateMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get ad02PlateMatches;

  /// No description provided for @ad02PlateMismatch.
  ///
  /// In en, this message translates to:
  /// **'Does not match'**
  String get ad02PlateMismatch;

  /// No description provided for @ad02PlateMatchedBadge.
  ///
  /// In en, this message translates to:
  /// **'Plate matches'**
  String get ad02PlateMatchedBadge;

  /// No description provided for @ad02PlateMismatchedBadge.
  ///
  /// In en, this message translates to:
  /// **'Plate does not match'**
  String get ad02PlateMismatchedBadge;

  /// No description provided for @ad02PolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Policy {number}'**
  String ad02PolicyTitle(String number);

  /// No description provided for @ad02PolicyToVerify.
  ///
  /// In en, this message translates to:
  /// **'To be verified'**
  String get ad02PolicyToVerify;

  /// No description provided for @ad02PolicyVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get ad02PolicyVerified;

  /// No description provided for @ad02PolicyRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get ad02PolicyRejected;

  /// No description provided for @ad02ConfirmPolicy.
  ///
  /// In en, this message translates to:
  /// **'Confirm policy'**
  String get ad02ConfirmPolicy;

  /// No description provided for @ad02PhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos · {count}'**
  String ad02PhotosTitle(int count);

  /// No description provided for @ad02ViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get ad02ViewAll;

  /// No description provided for @ad02TakenAtClaimTime.
  ///
  /// In en, this message translates to:
  /// **'Taken at claim time'**
  String get ad02TakenAtClaimTime;

  /// No description provided for @ad02IntegrityMismatch.
  ///
  /// In en, this message translates to:
  /// **'Hash mismatch'**
  String get ad02IntegrityMismatch;

  /// No description provided for @ad02DeclaredFacts.
  ///
  /// In en, this message translates to:
  /// **'Declared facts'**
  String get ad02DeclaredFacts;

  /// No description provided for @ad02InfoResponsesTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver responses'**
  String get ad02InfoResponsesTitle;

  /// No description provided for @ad02TimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get ad02TimelineTitle;

  /// No description provided for @ad02ActionRequestInfo.
  ///
  /// In en, this message translates to:
  /// **'Request info'**
  String get ad02ActionRequestInfo;

  /// No description provided for @ad02ActionReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get ad02ActionReject;

  /// No description provided for @ad02ActionApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get ad02ActionApprove;

  /// No description provided for @ad02ActionClose.
  ///
  /// In en, this message translates to:
  /// **'Close claim'**
  String get ad02ActionClose;

  /// No description provided for @ad02ReadOnlyBanner.
  ///
  /// In en, this message translates to:
  /// **'Read-only view'**
  String get ad02ReadOnlyBanner;

  /// No description provided for @ad02CallDriver.
  ///
  /// In en, this message translates to:
  /// **'Call driver'**
  String get ad02CallDriver;

  /// No description provided for @ad03PhotoCounter.
  ///
  /// In en, this message translates to:
  /// **'{type} · {index} of {total}'**
  String ad03PhotoCounter(String type, int index, int total);

  /// No description provided for @ad03TakenLabel.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get ad03TakenLabel;

  /// No description provided for @ad03UploadedLabel.
  ///
  /// In en, this message translates to:
  /// **'Server upload'**
  String get ad03UploadedLabel;

  /// No description provided for @ad03GpsLabel.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get ad03GpsLabel;

  /// No description provided for @ad03DeclaredPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Declared place'**
  String get ad03DeclaredPlaceLabel;

  /// No description provided for @ad03DistanceFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'{distance} from the photo'**
  String ad03DistanceFromPhoto(String distance);

  /// No description provided for @ad03RegisteredPlateLabel.
  ///
  /// In en, this message translates to:
  /// **'Registered plate'**
  String get ad03RegisteredPlateLabel;

  /// No description provided for @ad03ButtonPlateMatches.
  ///
  /// In en, this message translates to:
  /// **'Plate matches'**
  String get ad03ButtonPlateMatches;

  /// No description provided for @ad03ButtonDoesNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Does not match'**
  String get ad03ButtonDoesNotMatch;

  /// No description provided for @ad03GpsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get ad03GpsUnavailable;

  /// No description provided for @pp19Title.
  ///
  /// In en, this message translates to:
  /// **'Take this case?'**
  String get pp19Title;

  /// No description provided for @pp19Body.
  ///
  /// In en, this message translates to:
  /// **'{claimNumber} · {driverName} will be assigned to you, and the driver will see you as the adjuster.'**
  String pp19Body(String claimNumber, String driverName);

  /// No description provided for @pp19Confirm.
  ///
  /// In en, this message translates to:
  /// **'Take this case'**
  String get pp19Confirm;

  /// No description provided for @pp19Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pp19Cancel;

  /// No description provided for @pp20Title.
  ///
  /// In en, this message translates to:
  /// **'Request information'**
  String get pp20Title;

  /// No description provided for @pp20ItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Item {index}'**
  String pp20ItemLabel(int index);

  /// No description provided for @pp20TypeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get pp20TypeAnswer;

  /// No description provided for @pp20TypePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get pp20TypePhoto;

  /// No description provided for @pp20ItemHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what the driver needs to provide'**
  String get pp20ItemHint;

  /// No description provided for @pp20AddItem.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get pp20AddItem;

  /// No description provided for @pp20MessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message to the driver (optional)'**
  String get pp20MessageLabel;

  /// No description provided for @pp20UseTemplate.
  ///
  /// In en, this message translates to:
  /// **'Use a template'**
  String get pp20UseTemplate;

  /// No description provided for @pp20Send.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get pp20Send;

  /// No description provided for @pp21Title.
  ///
  /// In en, this message translates to:
  /// **'Reject claim'**
  String get pp21Title;

  /// No description provided for @pp21ReasonHeader.
  ///
  /// In en, this message translates to:
  /// **'REASON'**
  String get pp21ReasonHeader;

  /// No description provided for @pp21ReasonPolicyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Policy not valid on the date'**
  String get pp21ReasonPolicyInvalid;

  /// No description provided for @pp21ReasonPlateMismatch.
  ///
  /// In en, this message translates to:
  /// **'Plate does not match the photos'**
  String get pp21ReasonPlateMismatch;

  /// No description provided for @pp21ReasonDocsIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Documents still incomplete'**
  String get pp21ReasonDocsIncomplete;

  /// No description provided for @pp21ReasonNotCovered.
  ///
  /// In en, this message translates to:
  /// **'Not covered by the policy'**
  String get pp21ReasonNotCovered;

  /// No description provided for @pp21ReasonLate.
  ///
  /// In en, this message translates to:
  /// **'Declared after the deadline'**
  String get pp21ReasonLate;

  /// No description provided for @pp21ReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get pp21ReasonOther;

  /// No description provided for @pp21NoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note for the file (required)'**
  String get pp21NoteLabel;

  /// No description provided for @pp21NoteHint.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters explaining the decision'**
  String get pp21NoteHint;

  /// No description provided for @pp21NoteValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least 10 characters.'**
  String get pp21NoteValidation;

  /// No description provided for @pp21Notice.
  ///
  /// In en, this message translates to:
  /// **'The driver is told the decision and the reason.'**
  String get pp21Notice;

  /// No description provided for @pp21Confirm.
  ///
  /// In en, this message translates to:
  /// **'Reject claim'**
  String get pp21Confirm;

  /// No description provided for @pp22Title.
  ///
  /// In en, this message translates to:
  /// **'Approve and schedule visit'**
  String get pp22Title;

  /// No description provided for @pp22BranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get pp22BranchLabel;

  /// No description provided for @pp22DateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get pp22DateLabel;

  /// No description provided for @pp22DocumentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Documents to bring'**
  String get pp22DocumentsLabel;

  /// No description provided for @pp22DocConstat.
  ///
  /// In en, this message translates to:
  /// **'Signed paper constat'**
  String get pp22DocConstat;

  /// No description provided for @pp22DocLicence.
  ///
  /// In en, this message translates to:
  /// **'Driving licence'**
  String get pp22DocLicence;

  /// No description provided for @pp22DocRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration card'**
  String get pp22DocRegistration;

  /// No description provided for @pp22DocInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance certificate'**
  String get pp22DocInsurance;

  /// No description provided for @pp22InstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Instructions (optional)'**
  String get pp22InstructionsLabel;

  /// No description provided for @pp22AmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount for the file (optional, DZD)'**
  String get pp22AmountLabel;

  /// No description provided for @pp22RecordedOnly.
  ///
  /// In en, this message translates to:
  /// **'Recorded only. No money moves in the app.'**
  String get pp22RecordedOnly;

  /// No description provided for @pp22Confirm.
  ///
  /// In en, this message translates to:
  /// **'Approve and notify'**
  String get pp22Confirm;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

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
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
