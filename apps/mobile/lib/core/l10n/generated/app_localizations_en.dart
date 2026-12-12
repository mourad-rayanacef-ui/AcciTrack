// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AcciTrack';

  @override
  String get protoRibbon => 'PROTO';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonDone => 'Done';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get roleDriver => 'Driver';

  @override
  String get roleAdjuster => 'Adjuster';

  @override
  String get roleTowDriver => 'Tow Operator';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get tabHome => 'Home';

  @override
  String get tabClaims => 'Claims';

  @override
  String get tabEmergency => 'Emergency';

  @override
  String get tabStorage => 'Storage';

  @override
  String get tabSettings => 'Settings';

  @override
  String get tabQueue => 'Queue';

  @override
  String get tabInbox => 'Inbox';

  @override
  String get tabJobs => 'Jobs';

  @override
  String get tabHistory => 'History';

  @override
  String get tabStats => 'Statistics';

  @override
  String get tabCases => 'Cases';

  @override
  String get galleryTitle => 'Design System Gallery';

  @override
  String get galleryButtons => 'Buttons';

  @override
  String get galleryChips => 'Status Chips';

  @override
  String get galleryPlates => 'Plate Badges';

  @override
  String get galleryFields => 'Text Fields';

  @override
  String get gallerySkeletons => 'Skeletons';

  @override
  String get galleryStates => 'Async & Empty States';

  @override
  String get galleryTimeline => 'Stepper Timeline';

  @override
  String get offlineBannerMessage =>
      'You are currently offline. Actions will be synced when connected.';

  @override
  String get emptyStateDefaultTitle => 'No items yet';

  @override
  String get emptyStateDefaultSubtitle =>
      'When data is available, it will show up here.';

  @override
  String get errorStateDefaultTitle => 'Something went wrong';

  @override
  String get errorStateDefaultSubtitle =>
      'We could not complete your request. Please try again.';

  @override
  String get errorNetwork => 'Network connection error. Check your connection.';

  @override
  String get errorTimeout => 'The operation timed out. Please try again.';

  @override
  String get errorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorPermissionDenied =>
      'You do not have permission to perform this action.';

  @override
  String get errorNotFound => 'The requested item was not found.';

  @override
  String get errorConflict => 'A conflict occurred with the current state.';

  @override
  String get errorRateLimited =>
      'Too many requests. Please wait before trying again.';

  @override
  String get errorEntitlementRequired =>
      'This feature requires an active subscription.';

  @override
  String get errorValidation =>
      'Please check the entered values and correct any errors.';

  @override
  String get errorSchemaOutdated =>
      'The form definition has been updated. Please reload.';

  @override
  String get errorEvidenceHashMismatch =>
      'Evidence image integrity verification failed.';

  @override
  String get errorEvidenceTooLarge =>
      'The photo file exceeds the maximum allowed size (2 MB).';

  @override
  String get errorLocationUnavailable =>
      'GPS location could not be determined.';

  @override
  String get errorClaimClosed =>
      'This claim has already been closed and cannot be modified.';

  @override
  String get errorIllegalTransition => 'This status change is not allowed.';

  @override
  String get errorTenantMismatch =>
      'Access to another insurer\'s data is forbidden.';

  @override
  String get errorOfferTaken =>
      'This tow request was already accepted by another operator.';

  @override
  String get errorOfferExpired => 'The tow offer has expired.';

  @override
  String get errorMaintenance =>
      'AcciTrack is undergoing scheduled maintenance.';

  @override
  String get errorUpdateRequired =>
      'A newer version of AcciTrack is required to continue.';

  @override
  String get errorAppCheckFailed => 'Device integrity verification failed.';

  @override
  String get errorUnknown =>
      'An unexpected error occurred. Please try again later.';

  @override
  String get ac01SplashTitle => 'AcciTrack';

  @override
  String get ac01SplashSubtitle => 'Digital Accident & Insurance Companion';

  @override
  String get ac01SplashLoading => 'Initializing application...';

  @override
  String get ac01SplashError =>
      'Failed to start AcciTrack. Please verify your connection.';

  @override
  String get ac01SplashRetry => 'Retry';

  @override
  String get ac02LanguageTitle => 'Choose your language';

  @override
  String get ac02LanguageSubtitle =>
      'اختر لغتك المفضلة • Choisissez votre langue';

  @override
  String get ac02LanguageArabic => 'العربية (Arabic)';

  @override
  String get ac02LanguageFrench => 'Français (French)';

  @override
  String get ac02LanguageEnglish => 'English';

  @override
  String get ac02Feature1Title => 'Instant Declaration';

  @override
  String get ac02Feature1Subtitle =>
      'Complete your official constat declaration step-by-step with guided assistance.';

  @override
  String get ac02Feature2Title => 'Verified Evidence';

  @override
  String get ac02Feature2Subtitle =>
      'Capture timestamped, GPS-stamped accident photos directly into secure storage.';

  @override
  String get ac02Feature3Title => 'Track in Real-time';

  @override
  String get ac02Feature3Subtitle =>
      'Follow every stage of your claim from submission to insurer approval.';

  @override
  String get ac02Continue => 'Continue';

  @override
  String get ac03LoginTitle => 'Welcome to AcciTrack';

  @override
  String get ac03LoginSubtitle =>
      'Choose how you would like to sign in to your account';

  @override
  String get ac03PhoneLoginTitle => 'Driver Phone Sign-in';

  @override
  String get ac03PhoneLoginSubtitle =>
      'Instant sign-in with your Algerian mobile number (+213)';

  @override
  String get ac03CompanyLoginTitle => 'Company ID Sign-in';

  @override
  String get ac03CompanyLoginSubtitle =>
      'For claims adjusters, fleet drivers & partners';

  @override
  String get ac03EmergencyNotice =>
      'In an emergency? Access immediate roadside assistance without logging in.';

  @override
  String get ac03EmergencyAction => 'Emergency Help';

  @override
  String get ac03ProtoBypass => 'Quick Demo: Sign In as Karim (Driver)';

  @override
  String get ac11UpdateTitle => 'Update Required';

  @override
  String get ac11UpdateSubtitle =>
      'A newer version of AcciTrack is required to continue using the service.';

  @override
  String get ac11MaintenanceTitle => 'Scheduled Maintenance';

  @override
  String get ac11MaintenanceSubtitle =>
      'AcciTrack is currently undergoing scheduled maintenance. Please check back shortly.';

  @override
  String get ac11ActionUpdate => 'Update AcciTrack';

  @override
  String get ac11ActionContact => 'Contact Support';

  @override
  String get ac11VersionLabel => 'Current version: 1.0.0';

  @override
  String get dr01Greeting => 'Good morning';

  @override
  String get dr01UserName => 'Amine';

  @override
  String get dr01HeroTitle => 'I had an accident';

  @override
  String get dr01HeroSubtitle => 'Get help, take photos, start your claim.';

  @override
  String get dr01QuickSceneTitle => 'Scene photos';

  @override
  String get dr01QuickSceneSubtitle => 'No typing';

  @override
  String get dr01QuickTowTitle => 'Tow truck';

  @override
  String get dr01QuickTowSubtitle => 'Find operators';

  @override
  String get dr01ContinueClaimHeader => 'Continue your claim';

  @override
  String dr01DaysLeftToDeclare(int days) {
    return '$days days left to declare';
  }

  @override
  String dr01StepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get dr01DraftTitle => 'Collision with a vehicle';

  @override
  String dr01SavedAt(String time) {
    return 'Saved on this device at $time';
  }

  @override
  String get dr01ContinueClaimButton => 'Continue claim';

  @override
  String get dr01EmergencyPrompt =>
      'Need immediate accident or roadside assistance?';

  @override
  String get dr01EmergencyButton => 'Emergency Help';

  @override
  String get dr01PrimaryVehicleTitle => 'My Vehicle';

  @override
  String get dr01PolicyVerified => 'Policy verified';

  @override
  String get dr01SubscriptionInfo => 'AcciTrack Plus · until 30 Jun 2027';

  @override
  String get dr01SubscriptionActive => 'Active';

  @override
  String get dr01NoVehicleTitle => 'No vehicle registered';

  @override
  String get dr01NoVehicleSubtitle =>
      'Add your primary vehicle to enable one-tap claims.';

  @override
  String get dr01AddVehicleButton => 'Add Vehicle';

  @override
  String get dr01ActiveClaimTitle => 'Active Claim';

  @override
  String get dr01NoActiveClaimTitle => 'No active claims';

  @override
  String get dr01NoActiveClaimSubtitle =>
      'You have no claims under review or awaiting information.';

  @override
  String get dr01NewClaimButton => 'Declare an Accident';

  @override
  String get dr01SceneCaptureButton => 'Take Scene Photos';

  @override
  String get dr01ViewAllClaims => 'View all claims';

  @override
  String get dr02Title => 'Emergency help';

  @override
  String get dr02DangerAlert =>
      'If you are in danger, move to safety and call emergency services first.';

  @override
  String get dr02Police => 'Police';

  @override
  String get dr02Gendarmerie => 'Gendarmerie';

  @override
  String get dr02CivilProtection => 'Civil protection';

  @override
  String get dr02Ambulance => 'Ambulance';

  @override
  String get dr02WhatToDoTitle => 'What to do now';

  @override
  String get dr02ChecklistStep1 =>
      'Switch on hazard lights and place the warning triangle.';

  @override
  String get dr02ChecklistStep2 =>
      'Check on everyone. Do not move an injured person.';

  @override
  String get dr02ChecklistStep3 => 'Take photos of the scene with the app.';

  @override
  String get dr02ChecklistStep4 =>
      'Exchange details and fill in the paper constat together.';

  @override
  String get dr02ChecklistStep5 =>
      'Do not admit fault. Describe only the facts.';

  @override
  String get dr02CallPolice => 'Police Secours (17)';

  @override
  String get dr02CallGendarmerie => 'Gendarmerie Nationale (1055)';

  @override
  String get dr02CallProtection => 'Civil Protection (14)';

  @override
  String get dr02CallAmbulance => 'SAMU Ambulance (115)';

  @override
  String get dr02ChecklistTitle => 'What to do right now';

  @override
  String get dr02Step1 =>
      '1. Turn on hazard lights and ensure all passengers are safe.';

  @override
  String get dr02Step2 =>
      '2. Put on reflective safety vests and place the warning triangle.';

  @override
  String get dr02Step3 =>
      '3. Check for any injuries and call 14 or 115 immediately if needed.';

  @override
  String get dr02Step4 =>
      '4. Take photos of both vehicles, plates, and the full scene.';

  @override
  String get dr02Step5 =>
      '5. Fill out the joint accident declaration (constat).';

  @override
  String get dr02ActionScene => 'Take scene photos';

  @override
  String get dr02ActionTow => 'Request a tow';

  @override
  String get dr02OfflineCallDirect =>
      'Emergency numbers work offline without mobile data.';

  @override
  String get pp08Title => 'Offline Notice';

  @override
  String get pp08NoConnectionTitle => 'No connection';

  @override
  String get pp08NoConnectionMessage =>
      'You can keep taking photos and filling your claim. Everything is sent when you are online. A tow needs a connection, so call for help now:';

  @override
  String get pp08CivilProt => 'Civil prot.';

  @override
  String get pp08OkButton => 'OK';

  @override
  String get pp08Subtitle =>
      'You are currently working offline without internet access. Actions will sync automatically when connectivity is restored.';

  @override
  String get pp08DirectNumbersTitle => 'Direct Emergency Lines';

  @override
  String get pp08Close => 'Close';

  @override
  String get dr11Title => 'My storage';

  @override
  String dr11PhotoCountSubtitle(int count) {
    return '$count photos · kept on this device';
  }

  @override
  String get dr11StorageNotice =>
      'Only photos taken in AcciTrack are kept here. They cannot be imported or edited.';

  @override
  String get dr11FilterAll => 'All';

  @override
  String get dr11FilterScene => 'Scene';

  @override
  String get dr11FilterPlate => 'Plate';

  @override
  String get dr11FilterDamage => 'Damage';

  @override
  String get dr11FilterConstat => 'Constat';

  @override
  String get dr11FilterOther => 'Other';

  @override
  String get dr11FilterOtherParty => 'Other party';

  @override
  String get dr11FilterDocument => 'Document';

  @override
  String get dr11RetentionWarning =>
      'Photos are retained for 30 days unless linked to a submitted claim.';

  @override
  String get dr11BadgeUsed => 'Used';

  @override
  String dr11DaysLeft(int days) {
    return '$days days';
  }

  @override
  String dr11ExpiringWarning(int count, int days) {
    return '$count photos will be removed in $days days if unused.';
  }

  @override
  String get dr11EmptyTitle => 'No stored photos';

  @override
  String get dr11EmptySubtitle =>
      'Photos taken in-app will appear here for 30 days.';

  @override
  String get dr11AddPhotoButton => 'Take Photo';

  @override
  String get dr11TakeAPhotoButton => 'Take a photo';

  @override
  String get dr12Title => 'Photo Details';

  @override
  String get dr12ScenePhoto => 'Scene photo';

  @override
  String get dr12FieldType => 'Type';

  @override
  String get dr12FieldVehicle => 'Vehicle';

  @override
  String get dr12FieldPlate => 'Plate';

  @override
  String get dr12FieldPlace => 'Place';

  @override
  String get dr12FieldStatus => 'Status';

  @override
  String get dr12StatusNotUsed => 'Not used in a claim';

  @override
  String get dr12StatusUsed => 'Used in a claim';

  @override
  String get dr12IntegrityNote =>
      'Original photo. Time and place were recorded by the app and cannot be changed.';

  @override
  String get dr12MetadataTitle => 'Evidence Stamp & Metadata';

  @override
  String dr12CapturedAt(String date) {
    return 'Captured: $date';
  }

  @override
  String dr12Location(String lat, String lng) {
    return 'GPS Location: $lat, $lng';
  }

  @override
  String dr12Vehicle(String vehicle) {
    return 'Vehicle: $vehicle';
  }

  @override
  String dr12Hash(String hash) {
    return 'Original SHA-256: $hash';
  }

  @override
  String get dr12ActionAttach => 'Attach to a claim';

  @override
  String get dr12ActionDelete => 'Delete photo';

  @override
  String get pp03Title => 'Select from My Storage';

  @override
  String get pp03ChooseTitle => 'Choose from My storage';

  @override
  String pp03ForSlot(String slot) {
    return 'For: $slot';
  }

  @override
  String pp03SelectedNote(int count) {
    return '$count selected · only photos taken in AcciTrack are listed';
  }

  @override
  String pp03AttachCount(int count) {
    return 'Attach $count photos';
  }

  @override
  String get pp03TakeNewPhoto => 'Take a new photo';

  @override
  String get pp03Subtitle =>
      'Choose a previously captured photo for this claim slot';

  @override
  String get pp03SelectAction => 'Select Photo';

  @override
  String get pp03NoMatchingPhotos => 'No matching photos found in My Storage.';

  @override
  String get pp11Title => 'Delete this photo?';

  @override
  String get pp11DeleteTitle => 'Delete this photo?';

  @override
  String get pp11DeleteSubtitle =>
      'It will be removed from My storage for good. This photo is not used in any claim.';

  @override
  String get pp11DeletePhoto => 'Delete photo';

  @override
  String get pp11KeepIt => 'Keep it';

  @override
  String get pp11Message =>
      'Are you sure you want to delete this photo? If it is already attached to an active claim, it cannot be deleted.';

  @override
  String get pp11ConfirmButton => 'Delete';

  @override
  String get pp11CancelButton => 'Keep Photo';

  @override
  String get dr13ModePlate => 'Plate';

  @override
  String get dr13ModeScene => 'Scene';

  @override
  String get dr13ModeDocument => 'Document';

  @override
  String get dr13ModeOther => 'Other';

  @override
  String get dr13PlateGuideText => 'Fit the whole plate inside the frame';

  @override
  String get dr13DocGuideText => 'Align document edges inside guidelines';

  @override
  String dr13GpsAccuracy(String meters) {
    return 'GPS: ±${meters}m';
  }

  @override
  String get dr13ShutterTooltip => 'Capture photo';

  @override
  String get dr13PermissionButton => 'Grant Camera Permissions';

  @override
  String get pp04Title => 'Photo Verification';

  @override
  String get pp04RetakeButton => 'Retake';

  @override
  String get pp04UsePhotoButton => 'Use Photo';

  @override
  String get pp04QualityCheckPass =>
      'Quality check passed: clarity and lighting verified.';

  @override
  String get pp04QualityCheckFail =>
      'Quality check warning: photo may be blurry or poorly lit.';

  @override
  String get pp06Title => 'Camera & Location Access';

  @override
  String get pp06Message =>
      'AcciTrack captures photos exclusively through the in-app camera with tamper-evident timestamp and GPS location stamps for official insurance verification.';

  @override
  String get pp06GrantButton => 'Enable Camera & GPS';

  @override
  String get pp06NotNowButton => 'Not now';

  @override
  String get dr13TitlePlate => 'Plate close-up';

  @override
  String get dr13TitleScene => 'Scene overview';

  @override
  String get dr13TitleDocument => 'Document photo';

  @override
  String get dr13TitleOther => 'Other photo';

  @override
  String get dr13PhotoRequired => '1 photo required';

  @override
  String dr13PhotosCaptured(int count) {
    return '$count photos captured';
  }

  @override
  String get dr13ExpectedPlate => 'Expected';

  @override
  String dr13UseCount(int count) {
    return 'Use $count';
  }

  @override
  String get dr13FooterNotice =>
      'Photos can only be taken here. Time and place are added automatically and cannot be edited.';

  @override
  String get pp04PlateReadable => 'Is the plate readable?';

  @override
  String get pp04PhotoClear => 'Is the photo clear?';

  @override
  String pp04Subtitle(String type, int current, int total) {
    return '$type · photo $current of $total';
  }

  @override
  String get pp04Retake => 'Retake';

  @override
  String get pp04UsePhoto => 'Use photo';

  @override
  String get pp06AllowCameraAccess => 'Allow camera access';

  @override
  String get pp06CameraExplanation =>
      'AcciTrack needs the camera to take evidence photos. Nothing is taken unless you press the shutter.';

  @override
  String get pp06AllowButton => 'Allow camera';

  @override
  String get dr03Title => 'My vehicles';

  @override
  String get dr03Subtitle => 'Used to check your photos';

  @override
  String get dr03AddVehicle => 'Add a vehicle';

  @override
  String get dr03Primary => 'Primary';

  @override
  String get dr03Insurer => 'Insurer';

  @override
  String get dr03Policy => 'Policy';

  @override
  String get dr03PolicyVerified => 'Policy verified';

  @override
  String get dr03ToBeVerified => 'To be verified';

  @override
  String dr03ExpiresInDays(int days) {
    return 'Expires in $days days';
  }

  @override
  String dr03ExpiresInMonths(int months) {
    return 'Expires in $months months';
  }

  @override
  String get dr03Expired => 'Expired';

  @override
  String get dr03FooterNotice =>
      'These details are used only to compare your claim photos with your plate. Your insurer verifies the policy.';

  @override
  String get dr03EmptyTitle => 'No vehicles yet';

  @override
  String get dr03EmptySubtitle =>
      'Add your vehicle to start filing claims and tracking your policies.';

  @override
  String get dr03SetPrimary => 'Set as primary';

  @override
  String get dr03Edit => 'Edit vehicle';

  @override
  String get dr03Delete => 'Delete vehicle';

  @override
  String get dr04TitleAdd => 'Add a vehicle';

  @override
  String get dr04TitleEdit => 'Edit vehicle';

  @override
  String get dr04PlateNumber => 'Plate number';

  @override
  String get dr04PlateHint => '12345 116 16';

  @override
  String get dr04Make => 'Make';

  @override
  String get dr04MakeHint => 'Renault';

  @override
  String get dr04Model => 'Model';

  @override
  String get dr04ModelHint => 'Clio';

  @override
  String get dr04Year => 'Year';

  @override
  String get dr04YearHint => '2021';

  @override
  String get dr04TechInspection => 'Technical inspection (optional)';

  @override
  String get dr04TechInspectionHint => 'dd/mm/yyyy';

  @override
  String get dr04InsuranceCompany => 'Insurance company';

  @override
  String get dr04PolicyNumber => 'Policy number';

  @override
  String get dr04PolicyNumberHint => 'POL-2041';

  @override
  String get dr04PolicyExpires => 'Policy expires';

  @override
  String get dr04PolicyExpiresHint => 'dd/mm/yyyy';

  @override
  String get dr04PrimaryVehicle => 'Primary vehicle';

  @override
  String get dr04PrimarySubtitle => 'Used first when you start a claim.';

  @override
  String get dr04FooterNotice =>
      'Your insurer will verify this policy. Changing the insurer or policy resets verification.';

  @override
  String get dr04SaveButton => 'Save vehicle';

  @override
  String get dr04ErrorPlate => 'Please enter a valid plate (e.g. 12345 116 16)';

  @override
  String get dr04ErrorMake => 'Make is required';

  @override
  String get dr04ErrorModel => 'Model is required';

  @override
  String get dr04ErrorYear => 'Please enter a valid year';

  @override
  String get dr04ErrorInsurer => 'Insurance company is required';

  @override
  String get dr04ErrorPolicy => 'Policy number is required';

  @override
  String get dr04ErrorExpiry => 'Expiry date is required';

  @override
  String get pp10Title => 'Delete this vehicle?';

  @override
  String pp10Message(String vehicle) {
    return '$vehicle will be removed from your garage. Vehicles with an open claim cannot be deleted.';
  }

  @override
  String get pp10Confirm => 'Delete vehicle';

  @override
  String get pp10Cancel => 'Cancel';

  @override
  String get claimFormNewClaim => 'New claim';

  @override
  String claimFormStepOf(int step) {
    return 'Step $step of 11 · Saved on this device';
  }

  @override
  String get claimFormSaved => 'Saved on this device';

  @override
  String get claimFormNext => 'Next';

  @override
  String get claimFormBack => 'Back';

  @override
  String get claimFormSend => 'Send claim';

  @override
  String claimFormRequiredMissing(int count) {
    return '$count required items are missing.';
  }

  @override
  String get pp02Title => 'Leave the claim form?';

  @override
  String get pp02Message =>
      'Your answers are saved on this device. You can continue later, within the declaration deadline.';

  @override
  String get pp02SaveExit => 'Save and exit';

  @override
  String get pp02KeepFilling => 'Keep filling';

  @override
  String get pp02Discard => 'Discard this draft';

  @override
  String get dr14Title => 'Accident location';

  @override
  String get dr14DragPin => 'Drag the map to place the pin';

  @override
  String get dr14Address => 'Address';

  @override
  String get dr14Suggested => 'Suggested from the map. You can edit it.';

  @override
  String get dr14UseLocation => 'Use this location';

  @override
  String dr14GpsAccuracyPill(int accuracy) {
    return 'GPS ±$accuracy m';
  }

  @override
  String get reviewDeadlineStrip =>
      'Declare within 7 days of the accident · 5 days left';

  @override
  String get reviewDeclaration =>
      'I declare that the information given is true and complete.';

  @override
  String get reviewSignHere => 'Sign here';

  @override
  String get reviewClear => 'Clear';

  @override
  String get dr05Title => 'My claims';

  @override
  String get dr05TabInProgress => 'In progress';

  @override
  String get dr05TabClosed => 'Closed';

  @override
  String get dr05EmptyTitle => 'No claims in this tab';

  @override
  String get dr05EmptySubtitle =>
      'When you report an accident, your claims will appear here.';

  @override
  String get dr05NewClaimButton => 'New claim';

  @override
  String dr05DeadlineDays(int days) {
    return '$days days left to declare';
  }

  @override
  String dr06Title(String claimNumber) {
    return 'Claim $claimNumber';
  }

  @override
  String get dr06TimelineSubmitted => 'Submitted';

  @override
  String get dr06TimelineReview => 'Under review';

  @override
  String get dr06TimelineAction => 'Inspection / Info';

  @override
  String get dr06TimelineDecision => 'Decision';

  @override
  String get dr06InfoRequestedBanner =>
      'Action required: Additional information requested';

  @override
  String get dr06InfoReplyButton => 'Reply now';

  @override
  String get dr06OfficeVisitBanner => 'Office visit scheduled';

  @override
  String get dr06OfficeVisitButton => 'View appointment';

  @override
  String get dr06SectionVehicle => 'Vehicle & Insurance';

  @override
  String get dr06SectionEvidence => 'Attached evidence';

  @override
  String get dr06AddDocumentsButton => 'Add more documents';

  @override
  String get dr06SectionChat => 'Adjuster discussion';

  @override
  String get dr06OpenChatButton => 'Open chat';

  @override
  String get dr06WithdrawOption => 'Withdraw claim';

  @override
  String get dr07Title => 'Add documents';

  @override
  String get dr07Subtitle =>
      'Add complementary photos or receipts to your claim.';

  @override
  String get dr07NotesLabel => 'Document notes';

  @override
  String get dr07SubmitButton => 'Send documents';

  @override
  String get dr08Title => 'Information request';

  @override
  String get dr08AdjusterMessageTitle => 'Adjuster\'s request';

  @override
  String get dr08YourReplyLabel => 'Your response';

  @override
  String get dr08SendReplyButton => 'Send response';

  @override
  String get dr09Title => 'Office visit';

  @override
  String get dr09AppointmentWindow => 'Appointment window';

  @override
  String get dr09BranchDetails => 'Agency details';

  @override
  String get dr09DocumentsRequired => 'Documents to bring';

  @override
  String get dr09AcknowledgeButton => 'Acknowledge appointment';

  @override
  String get dr09AcknowledgedBadge => 'Appointment confirmed';

  @override
  String get dr10Title => 'Claim chat';

  @override
  String get dr10Placeholder => 'Type a message...';

  @override
  String get dr10Send => 'Send';

  @override
  String get pp05SentTitle => 'Claim submitted!';

  @override
  String get pp05QueuedTitle => 'Claim queued offline';

  @override
  String pp05SentBody(String claimNumber) {
    return 'Your claim has been submitted to your insurer. Claim number: $claimNumber';
  }

  @override
  String get pp05QueuedBody =>
      'You are currently offline. Your claim has been saved safely on your device and will be sent automatically once reconnected.';

  @override
  String get pp05ViewClaims => 'View My Claims';

  @override
  String get pp12Title => 'Confirm appointment';

  @override
  String get pp12Body =>
      'Please confirm your availability for the scheduled appointment at the agency.';

  @override
  String get pp12Confirm => 'I confirm';

  @override
  String get pp12Cancel => 'Cancel';

  @override
  String get pp14Title => 'Withdraw claim';

  @override
  String get pp14Warning =>
      'A withdrawn claim cannot be reopened. You can file a new one while the declaration deadline is open.';

  @override
  String get pp14ReasonLabel => 'Reason for withdrawal (optional)';

  @override
  String get pp14Confirm => 'Withdraw claim';

  @override
  String get pp14Cancel => 'Keep claim';

  @override
  String get dr15Title => 'Notifications';

  @override
  String get dr15EmptyTitle => 'No notifications yet';

  @override
  String get dr15EmptySubtitle =>
      'Important claim updates and inspection alerts will appear here.';

  @override
  String get dr15MarkAllRead => 'Mark all read';

  @override
  String get dr15LoadError => 'Failed to load notifications';

  @override
  String get dr15Today => 'TODAY';

  @override
  String get dr15Earlier => 'EARLIER';

  @override
  String get dr15Yesterday => 'Yesterday';

  @override
  String get dr15MarkReadFailed => 'Could not update notification status';

  @override
  String get notifInfoRequestedTitle => 'Action required';

  @override
  String notifInfoRequestedBody(String claimNumber) {
    return 'Adjuster requested details for claim $claimNumber';
  }

  @override
  String get notifClaimApprovedTitle => 'Claim approved';

  @override
  String notifClaimApprovedBody(String claimNumber) {
    return 'Claim $claimNumber has been approved.';
  }

  @override
  String get dr16Title => 'Settings';

  @override
  String get dr16SectionAccount => 'Account';

  @override
  String get dr16EditProfile => 'Edit profile';

  @override
  String get dr16MyVehicles => 'My vehicles';

  @override
  String get dr16MySubscription => 'Subscription';

  @override
  String get dr16SectionPreferences => 'Preferences';

  @override
  String get dr16Language => 'Language';

  @override
  String get dr16AppLock => 'App PIN lock';

  @override
  String get dr16SectionLegal => 'Legal & About';

  @override
  String get dr16PrivacyData => 'Privacy & data';

  @override
  String get dr16HelpAbout => 'Help & about';

  @override
  String get dr16Logout => 'Log out';

  @override
  String get dr17Title => 'Edit profile';

  @override
  String get dr17FullName => 'Full name';

  @override
  String get dr17Phone => 'Phone number';

  @override
  String get dr17Wilaya => 'Wilaya / City';

  @override
  String get dr17LicenceNumber => 'Driving licence number';

  @override
  String get dr17SaveButton => 'Save changes';

  @override
  String get dr17SuccessNotice => 'Profile updated successfully.';

  @override
  String get dr18Title => 'Privacy & data';

  @override
  String get dr18ExportTitle => 'Export my data';

  @override
  String get dr18ExportSubtitle =>
      'Download a copy of your personal data and claim records.';

  @override
  String get dr18ExportButton => 'Request data export';

  @override
  String get dr18ExportRequested =>
      'Export request queued. You will be notified when ready.';

  @override
  String get dr18ClearCacheTitle => 'Local cache';

  @override
  String get dr18ClearCacheSubtitle =>
      'Clear temporary offline images and form drafts.';

  @override
  String get dr18ClearCacheButton => 'Clear cache';

  @override
  String get dr18CacheCleared => 'Local cache cleared.';

  @override
  String get dr18DeleteAccount => 'Delete account';

  @override
  String get dr19Title => 'Help & about';

  @override
  String get dr19FaqTitle => 'Frequently Asked Questions';

  @override
  String get dr19Faq1Q => 'How do I report an accident?';

  @override
  String get dr19Faq1A =>
      'Tap \'New claim\' on the home or claims screen. Complete the 11 steps and take required photos directly in the app camera.';

  @override
  String get dr19Faq2Q => 'Can I use photos from my gallery?';

  @override
  String get dr19Faq2A =>
      'No. To ensure authenticity and fraud prevention, AcciTrack only accepts photos captured live through the in-app camera or stored in My Storage.';

  @override
  String get dr19Faq3Q => 'What happens when I am offline?';

  @override
  String get dr19Faq3A =>
      'Your claim and photos are securely saved on your device. As soon as you regain internet connection, they are sent automatically.';

  @override
  String get dr19ContactSupport => 'Contact support';

  @override
  String get dr19SupportEmail => 'support@accitrack.dz';

  @override
  String get dr19AppVersion => 'Version 0.1.0 (Proto)';

  @override
  String get ac12Title => 'My subscription';

  @override
  String get ac12PlanName => 'AcciTrack Driver Pro';

  @override
  String get ac12StatusNone => 'No active subscription';

  @override
  String get ac12StatusActive => 'Active';

  @override
  String get ac12StatusExpired => 'Expired';

  @override
  String get ac12StatusGrace => 'Grace period';

  @override
  String get ac12StatusSuspended => 'Suspended';

  @override
  String get ac12NoRenewal => 'No renewal date';

  @override
  String get ac12SoftWarning => 'Subscription inactive. Running in grace mode.';

  @override
  String ac12RenewalDate(String date) {
    return 'Renews on: $date';
  }

  @override
  String get ac12ManagedNotice =>
      'Your subscription is managed directly by your fleet manager or insurance company. No payments are processed in the app.';

  @override
  String get ac12FeaturesTitle => 'Included benefits';

  @override
  String get ac12Feature1 => 'Unlimited accident declarations';

  @override
  String get ac12Feature2 => 'Cryptographic photo watermarking & tamper check';

  @override
  String get ac12Feature3 => 'Direct adjuster messaging';

  @override
  String get ac12Feature4 => 'Assistance & roadside towing coordination';

  @override
  String get pp07Title => 'Subscription required';

  @override
  String get pp07Body =>
      'An active subscription or employer entitlement is required to declare new claims. Please contact your fleet manager or insurer.';

  @override
  String get pp07ContactManager => 'View subscription';

  @override
  String get pp07Close => 'Close';

  @override
  String get pp09Title => 'Log out?';

  @override
  String get pp09Body =>
      'Are you sure you want to log out of AcciTrack? Unsaved drafts will remain safely on this device.';

  @override
  String get pp09Confirm => 'Log out';

  @override
  String get pp09Cancel => 'Cancel';

  @override
  String get pp13Title => 'Session expired';

  @override
  String get pp13Body =>
      'Your session has expired for your security. Please log in again to continue.';

  @override
  String get pp13Login => 'Log in again';

  @override
  String get pp15Title => 'Delete account?';

  @override
  String get pp15Body =>
      'This action is permanent. All your local data, vehicles and profile information will be deleted. Open claims cannot be deleted.';

  @override
  String get pp15Confirm => 'Delete my account';

  @override
  String get pp15Cancel => 'Cancel';

  @override
  String get ac04Title => 'Sign in with phone';

  @override
  String get ac04Subtitle =>
      'Enter your Algerian mobile number to receive a verification code';

  @override
  String get ac04PhoneLabel => 'Phone number';

  @override
  String get ac04PhoneHint => '0550 12 34 56';

  @override
  String get ac04SendCode => 'Send Code';

  @override
  String get ac04UseCompanyId => 'Sign in with Company ID instead';

  @override
  String get ac04InvalidPhone =>
      'Please enter a valid Algerian mobile number (05, 06, or 07)';

  @override
  String ac04CooldownMessage(int seconds) {
    return 'Please wait ${seconds}s before requesting another code';
  }

  @override
  String get ac04RateLimited =>
      'Too many verification requests. Please try again later.';

  @override
  String get ac05Title => 'Verify Code';

  @override
  String ac05Subtitle(String phone) {
    return 'Enter the 6-digit code sent to $phone';
  }

  @override
  String get ac05CodeLabel => 'Verification Code';

  @override
  String get ac05Verify => 'Verify';

  @override
  String get ac05ResendCode => 'Resend Code';

  @override
  String ac05ResendIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String ac05InvalidCode(int remaining) {
    return 'Incorrect code. $remaining attempts remaining.';
  }

  @override
  String get ac05TooManyAttempts =>
      'Too many incorrect attempts. Returning to phone entry...';

  @override
  String get ac05ChangePhone => 'Change phone number';

  @override
  String get ac06Title => 'Sign in with Company ID';

  @override
  String get ac06Subtitle =>
      'Enter your company-issued identifier and access code';

  @override
  String get ac06IdLabel => 'Company ID';

  @override
  String get ac06IdHint => 'e.g. ADJ-001 or CUS-102';

  @override
  String get ac06CodeLabel => 'Access Code';

  @override
  String get ac06CodeHint => '••••••••';

  @override
  String get ac06SignIn => 'Sign In';

  @override
  String get ac06ForgotCode => 'Forgot your access code?';

  @override
  String get ac06ForgotCodeBody =>
      'Access codes are managed by your fleet manager or insurance company. Please contact your company administrator to request or reset your code.';

  @override
  String get ac06UsePhone => 'Sign in with phone instead';

  @override
  String get ac06InvalidId => 'Company ID cannot contain @ or be empty';

  @override
  String get ac07Title => 'Consent & Privacy';

  @override
  String get ac07Subtitle =>
      'Please review and accept our data processing terms';

  @override
  String get ac07TermsTitle => 'Privacy Policy & Law 18-07 Compliance';

  @override
  String get ac07TermsBody =>
      'AcciTrack collects only the data strictly necessary to process your automotive insurance claims. Photos are stamped with GPS and timestamp for integrity. Subscriptions are read-only and no payment details are handled.';

  @override
  String get ac07Checkbox =>
      'I agree to the processing of my claim data and vehicle photos in accordance with Law 18-07.';

  @override
  String get ac07Accept => 'Accept & Continue';

  @override
  String get ac07Decline => 'Decline & Exit';

  @override
  String get ac08Title => 'Complete Profile';

  @override
  String get ac08Subtitle =>
      'Enter your personal details to complete account setup';

  @override
  String get ac08NameLabel => 'Full Name';

  @override
  String get ac08NameHint => 'e.g. Karim Benali';

  @override
  String get ac08LangLabel => 'Preferred Language';

  @override
  String get ac08Continue => 'Continue to App';

  @override
  String get ac08InvalidName =>
      'Please enter a valid full name (at least 2 characters)';

  @override
  String get ac09Title => 'Set up App PIN';

  @override
  String get ac09Subtitle =>
      'Choose a 4-digit PIN to secure your claims and photos';

  @override
  String get ac09ConfirmSubtitle => 'Confirm your 4-digit PIN';

  @override
  String get ac09TrivialPinError =>
      'Choose a less predictable PIN (avoid 1234, 0000, etc.)';

  @override
  String get ac09MismatchError => 'PINs do not match. Please try again.';

  @override
  String get ac09EnableBiometrics => 'Enable biometric unlock';

  @override
  String get ac09Save => 'Save PIN';

  @override
  String get ac09Skip => 'Skip for now';

  @override
  String get ac10Title => 'Enter your PIN';

  @override
  String get ac10Subtitle => 'Unlock AcciTrack to continue';

  @override
  String get ac10WrongPin => 'Incorrect PIN';

  @override
  String ac10RemainingAttempts(int count) {
    return '$count attempts remaining';
  }

  @override
  String ac10LockedOut(int seconds) {
    return 'Too many failed attempts. Try again in ${seconds}s';
  }

  @override
  String get ac10ForgotPin => 'Forgot PIN?';

  @override
  String get ac10ForgotPinDialogTitle => 'Reset PIN by signing out?';

  @override
  String get ac10ForgotPinDialogBody =>
      'For your security, resetting your PIN requires signing in again. Your saved offline claims and photos on this device will be preserved.';

  @override
  String get ac10ForgotPinSignOut => 'Sign out and reset';

  @override
  String get ac10UseBiometrics => 'Use fingerprint / face';

  @override
  String get dr13OpenSettings => 'Open Settings';

  @override
  String get dr13PermissionPermanentlyDenied =>
      'Camera access is disabled in system settings. Enable it to take photos.';

  @override
  String get dr13GpsUnavailable => 'GPS unavailable';

  @override
  String get dr13OfflineBanner =>
      'Offline mode: photos are saved locally to My Storage';

  @override
  String get dr13SceneGuideText =>
      'Capture the accident scene and road context';

  @override
  String get dr13OtherGuideText => 'Fit damage area clearly inside guidelines';

  @override
  String get dr11AllVehicles => 'All vehicles';

  @override
  String get dr11OfflineBanner =>
      'Offline mode: showing photos stored on this device';

  @override
  String get pp11UsedWarning =>
      'This photo is attached to a draft or claim. Deleting it will remove the attachment too.';

  @override
  String get dr13Done => 'Done';

  @override
  String get dr13SceneLimitReached => 'Maximum 20 photos per scene session';

  @override
  String get dr13SceneSavedTitle => 'Scene photos saved';

  @override
  String dr13SceneSavedSubtitle(int count) {
    return '$count photos saved to My Storage on this device.';
  }

  @override
  String get dr13StartClaimNow => 'Start claim now';

  @override
  String get dr13Later => 'Later';

  @override
  String get pp01Title => 'New claim';

  @override
  String pp01StepProgress(int step, int total) {
    return 'Step $step of $total · Saved on this device';
  }

  @override
  String get pp01Back => 'Back';

  @override
  String get pp01Next => 'Next';

  @override
  String get pp01SendClaim => 'Send claim';

  @override
  String pp01DeadlineDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left to declare',
      one: '1 day left to declare',
      zero: 'Last day to declare',
    );
    return '$_temp0';
  }

  @override
  String pp01DeadlineExpired(int days) {
    return 'Declaration deadline passed (${days}d overdue)';
  }

  @override
  String get pp01HitAndRunNote =>
      'Hit-and-run selected: other vehicle details and papers are skipped.';

  @override
  String get pp01Camera => 'Camera';

  @override
  String get pp01MyStorage => 'My Storage';

  @override
  String get pp01Step10Reassurance =>
      'Your notes are shown to your adjuster exactly as you type them. We do not add or change anything.';

  @override
  String get pp01Step10Optional => 'Optional. You can leave this empty.';

  @override
  String get pp01Step11Subtitle =>
      'Check everything. You can still edit any step.';

  @override
  String get pp01Step11SummaryTitle => 'Summary of answers';

  @override
  String get pp01Step11Edit => 'Edit';

  @override
  String get pp01Step11SignatureTitle => 'Driver signature';

  @override
  String get pp01Step11SignatureSubtitle =>
      'Sign below using your finger. This signature will be affixed to your joint accident declaration.';

  @override
  String get pp01Step11SignHint => 'Sign here';

  @override
  String get pp01Step11Clear => 'Clear';

  @override
  String get pp01Step11SignatureLimit =>
      'Signature size limit (20 KB) reached.';

  @override
  String get pp01Step9Subtitle =>
      'Take them here, or choose ones from My storage.';

  @override
  String pp01Step9MissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count required items are missing.',
      one: '1 required item is missing.',
    );
    return '$_temp0';
  }

  @override
  String pp01SlotAddedProgress(int count, int min) {
    return '$count added · at least $min';
  }

  @override
  String pp01SlotDone(int count, int max) {
    return 'Done · $count / $max';
  }

  @override
  String pp01SlotOptional(int count, int max) {
    return '$count / $max · optional';
  }

  @override
  String pp01SlotRequiredChip(int count, int min) {
    return 'Required ($count/$min)';
  }

  @override
  String get pp02Body =>
      'Your answers are saved on this device. You can continue later, within the declaration deadline.';

  @override
  String get dr05DraftsHeader => 'Saved drafts';

  @override
  String get dr05SubmittedHeader => 'Submitted claims';

  @override
  String dr05DraftStep(int step) {
    return 'Step $step of 11';
  }

  @override
  String get dr05DraftResume => 'Continue draft';

  @override
  String get notifPermTitle => 'Allow deadline reminders';

  @override
  String get notifPermBody =>
      'AcciTrack uses local notifications to remind you before your mandatory accident declaration deadline expires.';

  @override
  String get notifPermAllow => 'Enable reminders';

  @override
  String get notifPermNotNow => 'Not now';

  @override
  String get pp05SendingTitle => 'Sending your claim...';

  @override
  String pp05UploadProgress(int uploaded, int total) {
    return '$uploaded of $total photos uploaded';
  }

  @override
  String get pp05SendingForm => 'Registering claim with your insurer...';

  @override
  String get pp05QueuedOfflineSubtitle =>
      'You are offline. Your claim and photos are saved safely and will upload automatically when you reconnect.';

  @override
  String get pp05EntitlementBlockedTitle => 'Subscription required to submit';

  @override
  String get pp05EntitlementBlockedBody =>
      'Your draft and photos remain safely saved in the queue. Once your plan is active, tap Retry to send.';

  @override
  String get pp05SendFailedTitle => 'Could not send claim';

  @override
  String get pp05RetryButton => 'Retry';

  @override
  String get pp05CloseButton => 'Close';

  @override
  String get dr05QueuedHeader => 'Queued & sending';

  @override
  String get dr05EntitlementBadge => 'Subscription required';

  @override
  String get dr05LoadError => 'Failed to load claims';

  @override
  String get dr05LoadMoreError => 'Could not load more claims';

  @override
  String get dr05StatusSubmitted => 'Submitted';

  @override
  String get dr05StatusAwaitingReview => 'New';

  @override
  String get dr05StatusUnderReview => 'In review';

  @override
  String get dr05StatusRequiresInfo => 'Information requested';

  @override
  String get dr05StatusApproved => 'Approved';

  @override
  String get dr05StatusRejected => 'Rejected';

  @override
  String get dr05StatusClosed => 'Closed';

  @override
  String get dr05StatusWithdrawn => 'Withdrawn';

  @override
  String get dr05StatusDraft => 'Draft';

  @override
  String get dr05DeclaredLateBadge => 'Declared late';

  @override
  String get dr06DetailsTitle => 'Claim Details';

  @override
  String get dr06NotFound => 'Claim not found';

  @override
  String get dr06LoadError => 'Failed to load claim details';

  @override
  String get dr06TimelineTitle => 'Status timeline';

  @override
  String get dr06TimelineOfficeVisit => 'Office visit';

  @override
  String dr06PhotosCount(int count) {
    return '$count photos';
  }

  @override
  String dr06AddedLaterCount(int count) {
    return '$count added later';
  }

  @override
  String get dr06ChatComingSoon => 'Coming soon';

  @override
  String get dr06ChatComingSoonSubtitle =>
      'Direct adjuster messaging will be available in the next update.';

  @override
  String get dr06AnswersTitle => 'Claim answers';

  @override
  String get dr06AnswersSubtitle => 'View what you sent';

  @override
  String get dr06AnswersEmpty => 'No submitted answers found.';

  @override
  String dr06DeadlineRemaining(int days) {
    return '$days days left to declare';
  }

  @override
  String get dr06DeclaredLate => 'Declared after 7-day deadline';

  @override
  String get dr06EventSubmitted => 'Claim sent';

  @override
  String get dr06EventAwaitingReview => 'Received by insurer';

  @override
  String get dr06EventUnderReview => 'Under review';

  @override
  String get dr06EventRequiresInfo => 'Information requested';

  @override
  String get dr06EventApproved => 'Approved';

  @override
  String get dr06EventRejected => 'Rejected';

  @override
  String get dr06EventClosed => 'Closed';

  @override
  String get dr06EventWithdrawn => 'Withdrawn';

  @override
  String get dr06EventEvidenceAdded => 'Document added later';

  @override
  String get dr06EventIntegrityMismatch => 'Photo check flagged';

  @override
  String get dr06AddedLaterBadge => 'Added later';

  @override
  String get dr06SendingPhotoLabel => 'Sending...';

  @override
  String get dr06AttachRollbackBanner =>
      'Could not attach photo(s). Removed from claim.';

  @override
  String get dr07InfoBanner =>
      'Photos you add now are marked added later and shown to your adjuster.';

  @override
  String get dr07TakePhotoTitle => 'Take a photo now';

  @override
  String get dr07TakePhotoSubtitle => 'With the in-app camera';

  @override
  String get dr07StorageGridTitle => 'Or choose from My storage';

  @override
  String dr07UnusedCount(int count) {
    return '$count unused';
  }

  @override
  String get dr07CategoryQuestion => 'What are these?';

  @override
  String get dr07CatOtherPapers => 'Other driver\'s papers';

  @override
  String get dr07CatDamage => 'Damage';

  @override
  String get dr07CatOther => 'Other';

  @override
  String get pp14ReasonMistake => 'I made a mistake';

  @override
  String get pp14ReasonSettled => 'Settled directly with the other driver';

  @override
  String get pp14ReasonNoLonger => 'I no longer want to claim';

  @override
  String get pp14ReasonOther => 'Other';

  @override
  String get pp14ErrorFailed =>
      'Could not withdraw claim. Please check your connection and try again.';

  @override
  String get pp14WithdrawnSnackbar => 'Claim withdrawn.';

  @override
  String get ad01Title => 'Claims queue';

  @override
  String get ad01SearchHint => 'Claim number or plate';

  @override
  String ad01TabNew(int count) {
    return 'New · $count';
  }

  @override
  String ad01TabMine(int count) {
    return 'Mine · $count';
  }

  @override
  String ad01TabAll(int count) {
    return 'All · $count';
  }

  @override
  String get ad01FilterStatus => 'Status';

  @override
  String get ad01FilterDate => 'Date';

  @override
  String get ad01FilterBranch => 'Branch';

  @override
  String get ad01FilterAll => 'All';

  @override
  String get ad01ClearFilters => 'Clear';

  @override
  String get ad01StatusNew => 'New';

  @override
  String get ad01StatusAnswerReceived => 'Answer received';

  @override
  String get ad01StatusInReview => 'In review';

  @override
  String get ad01StatusInfoRequested => 'Information requested';

  @override
  String get ad01StatusApproved => 'Approved';

  @override
  String get ad01StatusRejected => 'Rejected';

  @override
  String get ad01StatusClosed => 'Closed';

  @override
  String get ad01StatusWithdrawn => 'Withdrawn';

  @override
  String get ad01BadgeAddedLater => 'Added later';

  @override
  String get ad01BadgeInjury => 'Injury';

  @override
  String ad01BadgeUnread(int count) {
    return '$count unread';
  }

  @override
  String get ad01TakeCaseCta => 'Take this case';

  @override
  String get ad01EmptyTitle => 'No claims in this queue';

  @override
  String get ad01EmptySubtitle =>
      'Claims matching your insurer and filters will appear here.';

  @override
  String ad01SentAgo(String ago) {
    return 'Sent $ago';
  }

  @override
  String ad01UpdatedAgo(String ago) {
    return 'Updated $ago';
  }

  @override
  String get ad02PlateCheckTitle => 'Plate check';

  @override
  String get ad02PlateCheckSubtitle => 'Compare by eye';

  @override
  String get ad02RegisteredInApp => 'Registered in the app';

  @override
  String get ad02PlatePhotoLabel => 'Plate photo';

  @override
  String get ad02PlateMatches => 'Matches';

  @override
  String get ad02PlateMismatch => 'Does not match';

  @override
  String get ad02PlateMatchedBadge => 'Plate matches';

  @override
  String get ad02PlateMismatchedBadge => 'Plate does not match';

  @override
  String ad02PolicyTitle(String number) {
    return 'Policy $number';
  }

  @override
  String get ad02PolicyToVerify => 'To be verified';

  @override
  String get ad02PolicyVerified => 'Verified';

  @override
  String get ad02PolicyRejected => 'Rejected';

  @override
  String get ad02ConfirmPolicy => 'Confirm policy';

  @override
  String ad02PhotosTitle(int count) {
    return 'Photos · $count';
  }

  @override
  String get ad02ViewAll => 'View all';

  @override
  String get ad02TakenAtClaimTime => 'Taken at claim time';

  @override
  String get ad02IntegrityMismatch => 'Hash mismatch';

  @override
  String get ad02DeclaredFacts => 'Declared facts';

  @override
  String get ad02InfoResponsesTitle => 'Driver responses';

  @override
  String get ad02TimelineTitle => 'Timeline';

  @override
  String get ad02ActionRequestInfo => 'Request info';

  @override
  String get ad02ActionReject => 'Reject';

  @override
  String get ad02ActionApprove => 'Approve';

  @override
  String get ad02ActionClose => 'Close claim';

  @override
  String get ad02ReadOnlyBanner => 'Read-only view';

  @override
  String get ad02CallDriver => 'Call driver';

  @override
  String ad03PhotoCounter(String type, int index, int total) {
    return '$type · $index of $total';
  }

  @override
  String get ad03TakenLabel => 'Taken';

  @override
  String get ad03UploadedLabel => 'Server upload';

  @override
  String get ad03GpsLabel => 'GPS';

  @override
  String get ad03DeclaredPlaceLabel => 'Declared place';

  @override
  String ad03DistanceFromPhoto(String distance) {
    return '$distance from the photo';
  }

  @override
  String get ad03RegisteredPlateLabel => 'Registered plate';

  @override
  String get ad03ButtonPlateMatches => 'Plate matches';

  @override
  String get ad03ButtonDoesNotMatch => 'Does not match';

  @override
  String get ad03GpsUnavailable => 'Unavailable';

  @override
  String get pp19Title => 'Take this case?';

  @override
  String pp19Body(String claimNumber, String driverName) {
    return '$claimNumber · $driverName will be assigned to you, and the driver will see you as the adjuster.';
  }

  @override
  String get pp19Confirm => 'Take this case';

  @override
  String get pp19Cancel => 'Cancel';

  @override
  String get pp20Title => 'Request information';

  @override
  String pp20ItemLabel(int index) {
    return 'Item $index';
  }

  @override
  String get pp20TypeAnswer => 'Answer';

  @override
  String get pp20TypePhoto => 'Photo';

  @override
  String get pp20ItemHint => 'Describe what the driver needs to provide';

  @override
  String get pp20AddItem => 'Add an item';

  @override
  String get pp20MessageLabel => 'Message to the driver (optional)';

  @override
  String get pp20UseTemplate => 'Use a template';

  @override
  String get pp20Send => 'Send request';

  @override
  String get pp21Title => 'Reject claim';

  @override
  String get pp21ReasonHeader => 'REASON';

  @override
  String get pp21ReasonPolicyInvalid => 'Policy not valid on the date';

  @override
  String get pp21ReasonPlateMismatch => 'Plate does not match the photos';

  @override
  String get pp21ReasonDocsIncomplete => 'Documents still incomplete';

  @override
  String get pp21ReasonNotCovered => 'Not covered by the policy';

  @override
  String get pp21ReasonLate => 'Declared after the deadline';

  @override
  String get pp21ReasonOther => 'Other';

  @override
  String get pp21NoteLabel => 'Note for the file (required)';

  @override
  String get pp21NoteHint => 'At least 10 characters explaining the decision';

  @override
  String get pp21NoteValidation => 'Please enter at least 10 characters.';

  @override
  String get pp21Notice => 'The driver is told the decision and the reason.';

  @override
  String get pp21Confirm => 'Reject claim';

  @override
  String get pp22Title => 'Approve and schedule visit';

  @override
  String get pp22BranchLabel => 'Branch';

  @override
  String get pp22DateLabel => 'Date';

  @override
  String get pp22DocumentsLabel => 'Documents to bring';

  @override
  String get pp22DocConstat => 'Signed paper constat';

  @override
  String get pp22DocLicence => 'Driving licence';

  @override
  String get pp22DocRegistration => 'Registration card';

  @override
  String get pp22DocInsurance => 'Insurance certificate';

  @override
  String get pp22InstructionsLabel => 'Instructions (optional)';

  @override
  String get pp22AmountLabel => 'Amount for the file (optional, DZD)';

  @override
  String get pp22RecordedOnly => 'Recorded only. No money moves in the app.';

  @override
  String get pp22Confirm => 'Approve and notify';
}
