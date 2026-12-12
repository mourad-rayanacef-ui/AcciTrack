// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'AcciTrack';

  @override
  String get protoRibbon => 'PROTO';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonNext => 'Suivant';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonLoading => 'Chargement...';

  @override
  String get roleDriver => 'Conducteur';

  @override
  String get roleAdjuster => 'Gestionnaire';

  @override
  String get roleTowDriver => 'Dépanneur';

  @override
  String get roleAdmin => 'Administrateur';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabClaims => 'Sinistres';

  @override
  String get tabEmergency => 'Urgence';

  @override
  String get tabStorage => 'Stockage';

  @override
  String get tabSettings => 'Paramètres';

  @override
  String get tabQueue => 'File d\'attente';

  @override
  String get tabInbox => 'Messagerie';

  @override
  String get tabJobs => 'Missions';

  @override
  String get tabHistory => 'Historique';

  @override
  String get tabStats => 'Statistiques';

  @override
  String get tabCases => 'Dossiers';

  @override
  String get galleryTitle => 'Galerie Design System';

  @override
  String get galleryButtons => 'Boutons';

  @override
  String get galleryChips => 'Badges de statut';

  @override
  String get galleryPlates => 'Plaques d\'immatriculation';

  @override
  String get galleryFields => 'Champs de saisie';

  @override
  String get gallerySkeletons => 'Squelettes';

  @override
  String get galleryStates => 'États Async & Vide';

  @override
  String get galleryTimeline => 'Ligne de progression';

  @override
  String get offlineBannerMessage =>
      'Vous êtes actuellement hors ligne. Vos actions seront synchronisées dès la reconnexion.';

  @override
  String get emptyStateDefaultTitle => 'Aucun élément pour l\'instant';

  @override
  String get emptyStateDefaultSubtitle =>
      'Dès que des données seront disponibles, elles apparaîtront ici.';

  @override
  String get errorStateDefaultTitle => 'Une erreur est survenue';

  @override
  String get errorStateDefaultSubtitle =>
      'Impossible de terminer l\'opération. Veuillez réessayer.';

  @override
  String get errorNetwork =>
      'Erreur de connexion réseau. Vérifiez votre connexion.';

  @override
  String get errorTimeout =>
      'Le délai d\'attente est dépassé. Veuillez réessayer.';

  @override
  String get errorUnauthenticated =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get errorPermissionDenied =>
      'Vous n\'avez pas l\'autorisation d\'effectuer cette action.';

  @override
  String get errorNotFound => 'L\'élément demandé est introuvable.';

  @override
  String get errorConflict => 'Un conflit est survenu avec l\'état actuel.';

  @override
  String get errorRateLimited =>
      'Trop de requêtes. Veuillez patienter un instant.';

  @override
  String get errorEntitlementRequired =>
      'Cette fonctionnalité nécessite un abonnement actif.';

  @override
  String get errorValidation => 'Veuillez vérifier les informations saisies.';

  @override
  String get errorSchemaOutdated =>
      'Le formulaire a été mis à jour. Veuillez recharger.';

  @override
  String get errorEvidenceHashMismatch =>
      'L\'intégrité de la photo n\'a pas pu être vérifiée.';

  @override
  String get errorEvidenceTooLarge =>
      'La photo dépasse la taille maximale autorisée (2 Mo).';

  @override
  String get errorLocationUnavailable =>
      'Impossible d\'obtenir la position GPS.';

  @override
  String get errorClaimClosed =>
      'Ce dossier de sinistre est clôturé et ne peut plus être modifié.';

  @override
  String get errorIllegalTransition =>
      'Ce changement de statut n\'est pas autorisé.';

  @override
  String get errorTenantMismatch =>
      'Accès interdit aux données d\'un autre assureur.';

  @override
  String get errorOfferTaken =>
      'Cette demande de remorquage a déjà été acceptée par un autre opérateur.';

  @override
  String get errorOfferExpired => 'L\'offre de remorquage a expiré.';

  @override
  String get errorMaintenance =>
      'AcciTrack est actuellement en maintenance planifiée.';

  @override
  String get errorUpdateRequired =>
      'Une mise à jour d\'AcciTrack est nécessaire pour continuer.';

  @override
  String get errorAppCheckFailed =>
      'La vérification d\'intégrité de l\'appareil a échoué.';

  @override
  String get errorUnknown =>
      'Une erreur inattendue est survenue. Veuillez réessayer plus tard.';

  @override
  String get ac01SplashTitle => 'AcciTrack';

  @override
  String get ac01SplashSubtitle =>
      'Votre compagnon numérique en cas d\'accident';

  @override
  String get ac01SplashLoading => 'Initialisation de l\'application...';

  @override
  String get ac01SplashError =>
      'Échec du démarrage d\'AcciTrack. Vérifiez votre connexion.';

  @override
  String get ac01SplashRetry => 'Réessayer';

  @override
  String get ac02LanguageTitle => 'Choisissez votre langue';

  @override
  String get ac02LanguageSubtitle => 'اختر لغتك المفضلة • Select your language';

  @override
  String get ac02LanguageArabic => 'العربية (Arabe)';

  @override
  String get ac02LanguageFrench => 'Français';

  @override
  String get ac02LanguageEnglish => 'English (Anglais)';

  @override
  String get ac02Feature1Title => 'Déclaration instantanée';

  @override
  String get ac02Feature1Subtitle =>
      'Remplissez votre constat amiable étape par étape avec assistance guidée.';

  @override
  String get ac02Feature2Title => 'Preuves certifiées';

  @override
  String get ac02Feature2Subtitle =>
      'Capturez des photos horodatées et géolocalisées dans votre stockage sécurisé.';

  @override
  String get ac02Feature3Title => 'Suivi en temps réel';

  @override
  String get ac02Feature3Subtitle =>
      'Suivez chaque étape de votre dossier jusqu\'à l\'accord de l\'assureur.';

  @override
  String get ac02Continue => 'Continuer';

  @override
  String get ac03LoginTitle => 'Bienvenue sur AcciTrack';

  @override
  String get ac03LoginSubtitle =>
      'Choisissez votre mode de connexion à votre compte';

  @override
  String get ac03PhoneLoginTitle => 'Connexion Conducteur (Téléphone)';

  @override
  String get ac03PhoneLoginSubtitle =>
      'Connexion rapide avec votre numéro algérien (+213)';

  @override
  String get ac03CompanyLoginTitle => 'Identifiant Entreprise';

  @override
  String get ac03CompanyLoginSubtitle =>
      'Pour les gestionnaires sinistres, flottes et partenaires';

  @override
  String get ac03EmergencyNotice =>
      'En cas d\'urgence ? Accédez immédiatement aux secours sans vous connecter.';

  @override
  String get ac03EmergencyAction => 'Aide d\'urgence';

  @override
  String get ac03ProtoBypass =>
      'Démo rapide : Se connecter comme Karim (Conducteur)';

  @override
  String get ac11UpdateTitle => 'Mise à jour requise';

  @override
  String get ac11UpdateSubtitle =>
      'Une nouvelle version d\'AcciTrack est obligatoire pour continuer.';

  @override
  String get ac11MaintenanceTitle => 'Maintenance programmée';

  @override
  String get ac11MaintenanceSubtitle =>
      'AcciTrack fait l\'objet d\'une maintenance. Veuillez réessayer sous peu.';

  @override
  String get ac11ActionUpdate => 'Mettre à jour AcciTrack';

  @override
  String get ac11ActionContact => 'Contacter le support';

  @override
  String get ac11VersionLabel => 'Version actuelle : 1.0.0';

  @override
  String get dr01Greeting => 'Bonjour';

  @override
  String get dr01UserName => 'Amine';

  @override
  String get dr01HeroTitle => 'J\'ai eu un accident';

  @override
  String get dr01HeroSubtitle =>
      'Obtenez de l\'aide, prenez des photos, commencez votre déclaration.';

  @override
  String get dr01QuickSceneTitle => 'Photos de la scène';

  @override
  String get dr01QuickSceneSubtitle => 'Sans saisie';

  @override
  String get dr01QuickTowTitle => 'Dépannage';

  @override
  String get dr01QuickTowSubtitle => 'Trouver un dépanneur';

  @override
  String get dr01ContinueClaimHeader => 'Poursuivre votre déclaration';

  @override
  String dr01DaysLeftToDeclare(int days) {
    return '$days jours restants pour déclarer';
  }

  @override
  String dr01StepOf(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get dr01DraftTitle => 'Collision avec un véhicule';

  @override
  String dr01SavedAt(String time) {
    return 'Enregistré sur cet appareil à $time';
  }

  @override
  String get dr01ContinueClaimButton => 'Continuer le constat';

  @override
  String get dr01EmergencyPrompt =>
      'Besoin d\'aide immédiate ou de dépannage ?';

  @override
  String get dr01EmergencyButton => 'Aide d\'urgence';

  @override
  String get dr01PrimaryVehicleTitle => 'Mon véhicule';

  @override
  String get dr01PolicyVerified => 'Police vérifiée';

  @override
  String get dr01SubscriptionInfo => 'AcciTrack Plus · jusqu\'au 30 juin 2027';

  @override
  String get dr01SubscriptionActive => 'Actif';

  @override
  String get dr01NoVehicleTitle => 'Aucun véhicule enregistré';

  @override
  String get dr01NoVehicleSubtitle =>
      'Ajoutez votre véhicule principal pour déclarer vos sinistres en 1 clic.';

  @override
  String get dr01AddVehicleButton => 'Ajouter un véhicule';

  @override
  String get dr01ActiveClaimTitle => 'Sinistre en cours';

  @override
  String get dr01NoActiveClaimTitle => 'Aucun sinistre en cours';

  @override
  String get dr01NoActiveClaimSubtitle =>
      'Vous n\'avez aucun dossier en attente d\'information ou de révision.';

  @override
  String get dr01NewClaimButton => 'Déclarer un accident';

  @override
  String get dr01SceneCaptureButton => 'Photos des lieux';

  @override
  String get dr01ViewAllClaims => 'Voir tous les sinistres';

  @override
  String get dr02Title => 'Aide d\'urgence';

  @override
  String get dr02DangerAlert =>
      'Si vous êtes en danger, mettez-vous en sécurité et appelez les secours en priorité.';

  @override
  String get dr02Police => 'Police';

  @override
  String get dr02Gendarmerie => 'Gendarmerie';

  @override
  String get dr02CivilProtection => 'Protection civile';

  @override
  String get dr02Ambulance => 'Ambulance';

  @override
  String get dr02WhatToDoTitle => 'Que faire maintenant';

  @override
  String get dr02ChecklistStep1 =>
      'Allumez les feux de détresse et placez le triangle de présignalisation.';

  @override
  String get dr02ChecklistStep2 =>
      'Vérifiez l\'état de chacun. Ne déplacez pas une personne blessée.';

  @override
  String get dr02ChecklistStep3 =>
      'Prenez des photos de la scène avec l\'application.';

  @override
  String get dr02ChecklistStep4 =>
      'Échangez les coordonnées et remplissez le constat papier ensemble.';

  @override
  String get dr02ChecklistStep5 =>
      'Ne reconnaissez pas vos torts. Décrivez seulement les faits.';

  @override
  String get dr02CallPolice => 'Police secours (17)';

  @override
  String get dr02CallGendarmerie => 'Gendarmerie nationale (1055)';

  @override
  String get dr02CallProtection => 'Protection civile (14)';

  @override
  String get dr02CallAmbulance => 'SAMU Ambulance (115)';

  @override
  String get dr02ChecklistTitle => 'Que faire immédiatement';

  @override
  String get dr02Step1 =>
      '1. Allumez les feux de détresse et mettez les passagers en sécurité.';

  @override
  String get dr02Step2 =>
      '2. Enfilez les gilets réfléchissants et placez le triangle de signalisation.';

  @override
  String get dr02Step3 =>
      '3. En cas de blessé, contactez immédiatement le 14 ou le 115.';

  @override
  String get dr02Step4 =>
      '4. Photographiez les véhicules, les plaques et la scène globale.';

  @override
  String get dr02Step5 =>
      '5. Remplissez le constat amiable avec l\'autre partie.';

  @override
  String get dr02ActionScene => 'Photos des lieux';

  @override
  String get dr02ActionTow => 'Demander un dépannage';

  @override
  String get dr02OfflineCallDirect =>
      'Les numéros d\'urgence fonctionnent hors ligne sans données mobiles.';

  @override
  String get pp08Title => 'Mode hors ligne';

  @override
  String get pp08NoConnectionTitle => 'Pas de connexion';

  @override
  String get pp08NoConnectionMessage =>
      'Vous pouvez continuer à prendre des photos et remplir votre constat. Tout sera envoyé dès le retour de la connexion. Un dépannage nécessite du réseau, appelez les secours maintenant :';

  @override
  String get pp08CivilProt => 'Prot. civile';

  @override
  String get pp08OkButton => 'OK';

  @override
  String get pp08Subtitle =>
      'Vous êtes actuellement hors connexion internet. Vos actions seront synchronisées automatiquement dès le retour du réseau.';

  @override
  String get pp08DirectNumbersTitle => 'Lignes directes d\'urgence';

  @override
  String get pp08Close => 'Fermer';

  @override
  String get dr11Title => 'Mon stockage';

  @override
  String dr11PhotoCountSubtitle(int count) {
    return '$count photos · conservées sur cet appareil';
  }

  @override
  String get dr11StorageNotice =>
      'Seules les photos prises dans AcciTrack sont conservées ici. Elles ne peuvent être ni importées ni modifiées.';

  @override
  String get dr11FilterAll => 'Tous';

  @override
  String get dr11FilterScene => 'Scène';

  @override
  String get dr11FilterPlate => 'Plaque';

  @override
  String get dr11FilterDamage => 'Dégâts';

  @override
  String get dr11FilterConstat => 'Constat';

  @override
  String get dr11FilterOther => 'Autre';

  @override
  String get dr11FilterOtherParty => 'Autre partie';

  @override
  String get dr11FilterDocument => 'Document';

  @override
  String get dr11RetentionWarning =>
      'Les photos sont conservées 30 jours sauf si elles sont jointes à un sinistre.';

  @override
  String get dr11BadgeUsed => 'Utilisé';

  @override
  String dr11DaysLeft(int days) {
    return '$days jours restants';
  }

  @override
  String dr11ExpiringWarning(int count, int days) {
    return '$count photos seront supprimées dans $days jours si non utilisées.';
  }

  @override
  String get dr11EmptyTitle => 'Aucune photo enregistrée';

  @override
  String get dr11EmptySubtitle =>
      'Les photos prises dans l\'application apparaissent ici pendant 30 jours.';

  @override
  String get dr11AddPhotoButton => 'Prendre une photo';

  @override
  String get dr11TakeAPhotoButton => 'Prendre une photo';

  @override
  String get dr12Title => 'Détails de la photo';

  @override
  String get dr12ScenePhoto => 'Photo de la scène';

  @override
  String get dr12FieldType => 'Type';

  @override
  String get dr12FieldVehicle => 'Véhicule';

  @override
  String get dr12FieldPlate => 'Plaque';

  @override
  String get dr12FieldPlace => 'Lieu';

  @override
  String get dr12FieldStatus => 'Statut';

  @override
  String get dr12StatusNotUsed => 'Non utilisée dans un sinistre';

  @override
  String get dr12StatusUsed => 'Utilisée dans un sinistre';

  @override
  String get dr12IntegrityNote =>
      'Photo originale. La date, l\'heure et le lieu ont été enregistrés par l\'application et sont infalsifiables.';

  @override
  String get dr12MetadataTitle => 'Horodatage et métadonnées';

  @override
  String dr12CapturedAt(String date) {
    return 'Capturé : $date';
  }

  @override
  String dr12Location(String lat, String lng) {
    return 'Position GPS : $lat, $lng';
  }

  @override
  String dr12Vehicle(String vehicle) {
    return 'Véhicule : $vehicle';
  }

  @override
  String dr12Hash(String hash) {
    return 'Empreinte SHA-256 : $hash';
  }

  @override
  String get dr12ActionAttach => 'Associer à un sinistre';

  @override
  String get dr12ActionDelete => 'Supprimer la photo';

  @override
  String get pp03Title => 'Choisir depuis mon stockage';

  @override
  String get pp03ChooseTitle => 'Choisir depuis Mon stockage';

  @override
  String pp03ForSlot(String slot) {
    return 'Pour : $slot';
  }

  @override
  String pp03SelectedNote(int count) {
    return '$count sélectionnée(s) · seules les photos prises dans AcciTrack sont affichées';
  }

  @override
  String pp03AttachCount(int count) {
    return 'Associer $count photos';
  }

  @override
  String get pp03TakeNewPhoto => 'Prendre une nouvelle photo';

  @override
  String get pp03Subtitle =>
      'Sélectionnez une photo déjà enregistrée pour cet emplacement';

  @override
  String get pp03SelectAction => 'Sélectionner la photo';

  @override
  String get pp03NoMatchingPhotos =>
      'Aucune photo correspondante dans votre stockage.';

  @override
  String get pp11Title => 'Supprimer la photo';

  @override
  String get pp11DeleteTitle => 'Supprimer cette photo ?';

  @override
  String get pp11DeleteSubtitle =>
      'Elle sera définitivement supprimée de Mon stockage. Cette photo n\'est associée à aucun dossier.';

  @override
  String get pp11DeletePhoto => 'Supprimer la photo';

  @override
  String get pp11KeepIt => 'La conserver';

  @override
  String get pp11Message =>
      'Êtes-vous sûr de vouloir supprimer cette photo ? Si elle est liée à un sinistre actif, elle ne pourra pas être effacée.';

  @override
  String get pp11ConfirmButton => 'Supprimer';

  @override
  String get pp11CancelButton => 'Conserver';

  @override
  String get dr13ModePlate => 'Plaque';

  @override
  String get dr13ModeScene => 'Scène';

  @override
  String get dr13ModeDocument => 'Document';

  @override
  String get dr13ModeOther => 'Autre';

  @override
  String get dr13PlateGuideText => 'Cadrez toute la plaque dans le repère';

  @override
  String get dr13DocGuideText => 'Alignez les bords du document dans le repère';

  @override
  String dr13GpsAccuracy(String meters) {
    return 'GPS : ±${meters}m';
  }

  @override
  String get dr13ShutterTooltip => 'Prendre la photo';

  @override
  String get dr13PermissionButton => 'Autoriser l\'appareil photo';

  @override
  String get pp04Title => 'Vérification de la photo';

  @override
  String get pp04RetakeButton => 'Reprendre';

  @override
  String get pp04UsePhotoButton => 'Valider la photo';

  @override
  String get pp04QualityCheckPass =>
      'Contrôle qualité réussi : netteté et luminosité conformes.';

  @override
  String get pp04QualityCheckFail =>
      'Avertissement qualité : la photo semble floue ou trop sombre.';

  @override
  String get pp06Title => 'Accès Appareil Photo & GPS';

  @override
  String get pp06Message =>
      'AcciTrack utilise exclusivement l\'appareil photo intégré avec horodatage et géolocalisation inviolables pour certifier vos preuves auprès des assurances.';

  @override
  String get pp06GrantButton => 'Activer Appareil Photo & GPS';

  @override
  String get pp06NotNowButton => 'Pas maintenant';

  @override
  String get dr13TitlePlate => 'Gros plan sur la plaque';

  @override
  String get dr13TitleScene => 'Vue d\'ensemble de la scène';

  @override
  String get dr13TitleDocument => 'Photo de document';

  @override
  String get dr13TitleOther => 'Autre photo';

  @override
  String get dr13PhotoRequired => '1 photo requise';

  @override
  String dr13PhotosCaptured(int count) {
    return '$count photos prises';
  }

  @override
  String get dr13ExpectedPlate => 'Attendue';

  @override
  String dr13UseCount(int count) {
    return 'Valider $count';
  }

  @override
  String get dr13FooterNotice =>
      'Les photos ne peuvent être prises qu\'ici. L\'heure et le lieu sont ajoutés automatiquement et ne peuvent pas être modifiés.';

  @override
  String get pp04PlateReadable => 'La plaque est-elle lisible ?';

  @override
  String get pp04PhotoClear => 'La photo est-elle nette ?';

  @override
  String pp04Subtitle(String type, int current, int total) {
    return '$type · photo $current sur $total';
  }

  @override
  String get pp04Retake => 'Reprendre';

  @override
  String get pp04UsePhoto => 'Valider la photo';

  @override
  String get pp06AllowCameraAccess => 'Autoriser l\'accès à l\'appareil photo';

  @override
  String get pp06CameraExplanation =>
      'AcciTrack a besoin de l\'appareil photo pour enregistrer les preuves. Rien n\'est pris sans que vous appuyiez sur le déclencheur.';

  @override
  String get pp06AllowButton => 'Autoriser l\'appareil photo';

  @override
  String get dr03Title => 'Mes véhicules';

  @override
  String get dr03Subtitle => 'Utilisé pour vérifier vos photos';

  @override
  String get dr03AddVehicle => 'Ajouter un véhicule';

  @override
  String get dr03Primary => 'Principal';

  @override
  String get dr03Insurer => 'Assureur';

  @override
  String get dr03Policy => 'Police';

  @override
  String get dr03PolicyVerified => 'Police vérifiée';

  @override
  String get dr03ToBeVerified => 'À vérifier';

  @override
  String dr03ExpiresInDays(int days) {
    return 'Expire dans $days jours';
  }

  @override
  String dr03ExpiresInMonths(int months) {
    return 'Expire dans $months mois';
  }

  @override
  String get dr03Expired => 'Expiré';

  @override
  String get dr03FooterNotice =>
      'Ces informations ne servent qu\'à comparer vos photos de sinistre avec votre immatriculation. Votre assureur vérifie la police.';

  @override
  String get dr03EmptyTitle => 'Aucun véhicule pour l\'instant';

  @override
  String get dr03EmptySubtitle =>
      'Ajoutez votre véhicule pour commencer à déclarer des sinistres et suivre vos polices.';

  @override
  String get dr03SetPrimary => 'Définir comme principal';

  @override
  String get dr03Edit => 'Modifier le véhicule';

  @override
  String get dr03Delete => 'Supprimer le véhicule';

  @override
  String get dr04TitleAdd => 'Ajouter un véhicule';

  @override
  String get dr04TitleEdit => 'Modifier le véhicule';

  @override
  String get dr04PlateNumber => 'Numéro d\'immatriculation';

  @override
  String get dr04PlateHint => '12345 116 16';

  @override
  String get dr04Make => 'Marque';

  @override
  String get dr04MakeHint => 'Renault';

  @override
  String get dr04Model => 'Modèle';

  @override
  String get dr04ModelHint => 'Clio';

  @override
  String get dr04Year => 'Année';

  @override
  String get dr04YearHint => '2021';

  @override
  String get dr04TechInspection => 'Contrôle technique (facultatif)';

  @override
  String get dr04TechInspectionHint => 'jj/mm/aaaa';

  @override
  String get dr04InsuranceCompany => 'Compagnie d\'assurance';

  @override
  String get dr04PolicyNumber => 'Numéro de police';

  @override
  String get dr04PolicyNumberHint => 'POL-2041';

  @override
  String get dr04PolicyExpires => 'Expiration de la police';

  @override
  String get dr04PolicyExpiresHint => 'jj/mm/aaaa';

  @override
  String get dr04PrimaryVehicle => 'Véhicule principal';

  @override
  String get dr04PrimarySubtitle =>
      'Utilisé en priorité lorsque vous déclarez un sinistre.';

  @override
  String get dr04FooterNotice =>
      'Votre assureur vérifiera cette police. Modifier l\'assureur ou la police réinitialise la vérification.';

  @override
  String get dr04SaveButton => 'Enregistrer le véhicule';

  @override
  String get dr04ErrorPlate =>
      'Veuillez entrer une immatriculation valide (ex. 12345 116 16)';

  @override
  String get dr04ErrorMake => 'La marque est requise';

  @override
  String get dr04ErrorModel => 'Le modèle est requis';

  @override
  String get dr04ErrorYear => 'Veuillez entrer une année valide';

  @override
  String get dr04ErrorInsurer => 'La compagnie d\'assurance est requise';

  @override
  String get dr04ErrorPolicy => 'Le numéro de police est requis';

  @override
  String get dr04ErrorExpiry => 'La date d\'expiration est requise';

  @override
  String get pp10Title => 'Supprimer ce véhicule ?';

  @override
  String pp10Message(String vehicle) {
    return '$vehicle sera supprimé de votre garage. Les véhicules liés à un sinistre ouvert ne peuvent pas être supprimés.';
  }

  @override
  String get pp10Confirm => 'Supprimer le véhicule';

  @override
  String get pp10Cancel => 'Annuler';

  @override
  String get claimFormNewClaim => 'Nouveau sinistre';

  @override
  String claimFormStepOf(int step) {
    return 'Étape $step sur 11 · Enregistré sur cet appareil';
  }

  @override
  String get claimFormSaved => 'Enregistré sur cet appareil';

  @override
  String get claimFormNext => 'Suivant';

  @override
  String get claimFormBack => 'Retour';

  @override
  String get claimFormSend => 'Envoyer la déclaration';

  @override
  String claimFormRequiredMissing(int count) {
    return '$count éléments requis sont manquants.';
  }

  @override
  String get pp02Title => 'Quitter le formulaire ?';

  @override
  String get pp02Message =>
      'Vos réponses sont enregistrées sur cet appareil. Vous pourrez continuer plus tard, dans le délai de déclaration.';

  @override
  String get pp02SaveExit => 'Enregistrer et quitter';

  @override
  String get pp02KeepFilling => 'Continuer à remplir';

  @override
  String get pp02Discard => 'Supprimer ce brouillon';

  @override
  String get dr14Title => 'Lieu de l\'accident';

  @override
  String get dr14DragPin => 'Déplacez la carte pour positionner le repère';

  @override
  String get dr14Address => 'Adresse';

  @override
  String get dr14Suggested =>
      'Suggéré d\'après la carte. Vous pouvez modifier.';

  @override
  String get dr14UseLocation => 'Utiliser ce lieu';

  @override
  String dr14GpsAccuracyPill(int accuracy) {
    return 'GPS ±$accuracy m';
  }

  @override
  String get reviewDeadlineStrip =>
      'Déclarer dans les 7 jours suivant l\'accident · 5 jours restants';

  @override
  String get reviewDeclaration =>
      'Je déclare que les informations fournies sont exactes et complètes.';

  @override
  String get reviewSignHere => 'Signez ici';

  @override
  String get reviewClear => 'Effacer';

  @override
  String get dr05Title => 'Mes déclarations';

  @override
  String get dr05TabInProgress => 'En cours';

  @override
  String get dr05TabClosed => 'Clôturés';

  @override
  String get dr05EmptyTitle => 'Aucun sinistre dans cet onglet';

  @override
  String get dr05EmptySubtitle =>
      'Lorsque vous déclarez un accident, vos sinistres apparaîtront ici.';

  @override
  String get dr05NewClaimButton => 'Nouveau sinistre';

  @override
  String dr05DeadlineDays(int days) {
    return '$days jours pour déclarer';
  }

  @override
  String dr06Title(String claimNumber) {
    return 'Sinistre $claimNumber';
  }

  @override
  String get dr06TimelineSubmitted => 'Déposé';

  @override
  String get dr06TimelineReview => 'En cours';

  @override
  String get dr06TimelineAction => 'Expertise / Info';

  @override
  String get dr06TimelineDecision => 'Décision';

  @override
  String get dr06InfoRequestedBanner =>
      'Action requise : Informations complémentaires demandées';

  @override
  String get dr06InfoReplyButton => 'Répondre';

  @override
  String get dr06OfficeVisitBanner => 'Rendez-vous en agence programmé';

  @override
  String get dr06OfficeVisitButton => 'Voir le rendez-vous';

  @override
  String get dr06SectionVehicle => 'Véhicule & Assurance';

  @override
  String get dr06SectionEvidence => 'Pièces jointes';

  @override
  String get dr06AddDocumentsButton => 'Ajouter des pièces';

  @override
  String get dr06SectionChat => 'Discussion gestionnaire';

  @override
  String get dr06OpenChatButton => 'Ouvrir le chat';

  @override
  String get dr06WithdrawOption => 'Retirer le sinistre';

  @override
  String get dr07Title => 'Ajouter des documents';

  @override
  String get dr07Subtitle =>
      'Ajoutez des photos ou justificatifs complémentaires à votre sinistre.';

  @override
  String get dr07NotesLabel => 'Notes sur les documents';

  @override
  String get dr07SubmitButton => 'Envoyer les documents';

  @override
  String get dr08Title => 'Demande de renseignements';

  @override
  String get dr08AdjusterMessageTitle => 'Demande du gestionnaire';

  @override
  String get dr08YourReplyLabel => 'Votre réponse';

  @override
  String get dr08SendReplyButton => 'Envoyer la réponse';

  @override
  String get dr09Title => 'Visite en agence';

  @override
  String get dr09AppointmentWindow => 'Créneau de rendez-vous';

  @override
  String get dr09BranchDetails => 'Coordonnées de l\'agence';

  @override
  String get dr09DocumentsRequired => 'Documents à apporter';

  @override
  String get dr09AcknowledgeButton => 'Confirmer le rendez-vous';

  @override
  String get dr09AcknowledgedBadge => 'Rendez-vous confirmé';

  @override
  String get dr10Title => 'Messagerie sinistre';

  @override
  String get dr10Placeholder => 'Écrivez un message...';

  @override
  String get dr10Send => 'Envoyer';

  @override
  String get pp05SentTitle => 'Sinistre envoyé !';

  @override
  String get pp05QueuedTitle => 'Sinistre en attente hors ligne';

  @override
  String pp05SentBody(String claimNumber) {
    return 'Votre déclaration a été transmise à votre assureur. N° de sinistre : $claimNumber';
  }

  @override
  String get pp05QueuedBody =>
      'Vous êtes actuellement hors ligne. Votre déclaration est enregistrée sur votre appareil et sera envoyée dès le retour de la connexion.';

  @override
  String get pp05ViewClaims => 'Voir mes sinistres';

  @override
  String get pp12Title => 'Confirmer le rendez-vous';

  @override
  String get pp12Body =>
      'Veuillez confirmer votre présence au créneau prévu à l\'agence avec les documents demandés.';

  @override
  String get pp12Confirm => 'Je confirme';

  @override
  String get pp12Cancel => 'Annuler';

  @override
  String get pp14Title => 'Retirer la déclaration';

  @override
  String get pp14Warning =>
      'Un dossier retiré ne peut pas être rouvert. Vous pouvez en déposer un nouveau tant que le délai de déclaration est ouvert.';

  @override
  String get pp14ReasonLabel => 'Motif du retrait (optionnel)';

  @override
  String get pp14Confirm => 'Retirer le sinistre';

  @override
  String get pp14Cancel => 'Garder le sinistre';

  @override
  String get dr15Title => 'Notifications';

  @override
  String get dr15EmptyTitle => 'Aucune notification pour le moment';

  @override
  String get dr15EmptySubtitle =>
      'Les mises à jour de vos dossiers et alertes apparaîtront ici.';

  @override
  String get dr15MarkAllRead => 'Tout marquer lu';

  @override
  String get dr15LoadError => 'Impossible de charger les notifications';

  @override
  String get dr15Today => 'AUJOURD\'HUI';

  @override
  String get dr15Earlier => 'PLUS TÔT';

  @override
  String get dr15Yesterday => 'Hier';

  @override
  String get dr15MarkReadFailed =>
      'Impossible de mettre à jour la notification';

  @override
  String get notifInfoRequestedTitle => 'Action requise';

  @override
  String notifInfoRequestedBody(String claimNumber) {
    return 'L\'expert a demandé des précisions pour le dossier $claimNumber';
  }

  @override
  String get notifClaimApprovedTitle => 'Dossier approuvé';

  @override
  String notifClaimApprovedBody(String claimNumber) {
    return 'Le dossier $claimNumber a été approuvé.';
  }

  @override
  String get dr16Title => 'Paramètres';

  @override
  String get dr16SectionAccount => 'Compte';

  @override
  String get dr16EditProfile => 'Modifier le profil';

  @override
  String get dr16MyVehicles => 'Mes véhicules';

  @override
  String get dr16MySubscription => 'Abonnement';

  @override
  String get dr16SectionPreferences => 'Préférences';

  @override
  String get dr16Language => 'Langue';

  @override
  String get dr16AppLock => 'Code de verrouillage';

  @override
  String get dr16SectionLegal => 'Légal et à propos';

  @override
  String get dr16PrivacyData => 'Confidentialité et données';

  @override
  String get dr16HelpAbout => 'Aide et à propos';

  @override
  String get dr16Logout => 'Se déconnecter';

  @override
  String get dr17Title => 'Modifier le profil';

  @override
  String get dr17FullName => 'Nom complet';

  @override
  String get dr17Phone => 'Numéro de téléphone';

  @override
  String get dr17Wilaya => 'Wilaya / Ville';

  @override
  String get dr17LicenceNumber => 'Numéro de permis';

  @override
  String get dr17SaveButton => 'Enregistrer les modifications';

  @override
  String get dr17SuccessNotice => 'Profil mis à jour avec succès.';

  @override
  String get dr18Title => 'Confidentialité et données';

  @override
  String get dr18ExportTitle => 'Exporter mes données';

  @override
  String get dr18ExportSubtitle =>
      'Téléchargez une copie de vos données personnelles et dossiers.';

  @override
  String get dr18ExportButton => 'Demander l\'export';

  @override
  String get dr18ExportRequested =>
      'Demande d\'exportation enregistrée. Vous serez notifié.';

  @override
  String get dr18ClearCacheTitle => 'Cache local';

  @override
  String get dr18ClearCacheSubtitle =>
      'Effacer les images temporaires hors-ligne et brouillons.';

  @override
  String get dr18ClearCacheButton => 'Vider le cache';

  @override
  String get dr18CacheCleared => 'Cache local vidé.';

  @override
  String get dr18DeleteAccount => 'Supprimer le compte';

  @override
  String get dr19Title => 'Aide et à propos';

  @override
  String get dr19FaqTitle => 'Foire Aux Questions';

  @override
  String get dr19Faq1Q => 'Comment déclarer un accident ?';

  @override
  String get dr19Faq1A =>
      'Appuyez sur \'Nouveau dossier\'. Remplissez les 11 étapes et prenez les photos requises avec la caméra intégrée.';

  @override
  String get dr19Faq2Q => 'Puis-je utiliser des photos de ma galerie ?';

  @override
  String get dr19Faq2A =>
      'Non. Pour garantir l\'authenticité et prévenir la fraude, AcciTrack accepte uniquement les photos prises en direct avec la caméra de l\'application.';

  @override
  String get dr19Faq3Q => 'Que se passe-t-il hors-ligne ?';

  @override
  String get dr19Faq3A =>
      'Votre déclaration et vos photos sont sauvegardées sur l\'appareil et envoyées automatiquement dès la reconnexion.';

  @override
  String get dr19ContactSupport => 'Contacter le support';

  @override
  String get dr19SupportEmail => 'support@accitrack.dz';

  @override
  String get dr19AppVersion => 'Version 0.1.0 (Proto)';

  @override
  String get ac12Title => 'Mon abonnement';

  @override
  String get ac12PlanName => 'AcciTrack Conducteur Pro';

  @override
  String get ac12StatusNone => 'Aucun abonnement actif';

  @override
  String get ac12StatusActive => 'Actif';

  @override
  String get ac12StatusExpired => 'Expiré';

  @override
  String get ac12StatusGrace => 'Période de grâce';

  @override
  String get ac12StatusSuspended => 'Suspendu';

  @override
  String get ac12NoRenewal => 'Aucune date de renouvellement';

  @override
  String get ac12SoftWarning => 'Abonnement inactif. Mode de grâce actif.';

  @override
  String ac12RenewalDate(String date) {
    return 'Renouvellement le : $date';
  }

  @override
  String get ac12ManagedNotice =>
      'Votre abonnement est géré par votre entreprise ou assureur. Aucun paiement n\'est effectué dans l\'application.';

  @override
  String get ac12FeaturesTitle => 'Avantages inclus';

  @override
  String get ac12Feature1 => 'Déclarations d\'accidents illimitées';

  @override
  String get ac12Feature2 => 'Horodatage cryptographique des photos';

  @override
  String get ac12Feature3 => 'Messagerie directe avec l\'expert';

  @override
  String get ac12Feature4 => 'Coordination dépannage et remorquage';

  @override
  String get pp07Title => 'Abonnement requis';

  @override
  String get pp07Body =>
      'Un abonnement actif ou une adhésion entreprise est requise pour déclarer un sinistre. Contactez votre gestionnaire ou assureur.';

  @override
  String get pp07ContactManager => 'Voir l\'abonnement';

  @override
  String get pp07Close => 'Fermer';

  @override
  String get pp09Title => 'Se déconnecter ?';

  @override
  String get pp09Body =>
      'Voulez-vous vraiment vous déconnecter d\'AcciTrack ? Vos brouillons enregistrés resteront sur cet appareil.';

  @override
  String get pp09Confirm => 'Se déconnecter';

  @override
  String get pp09Cancel => 'Annuler';

  @override
  String get pp13Title => 'Session expirée';

  @override
  String get pp13Body =>
      'Votre session a expiré pour des raisons de sécurité. Veuillez vous reconnecter.';

  @override
  String get pp13Login => 'Se reconnecter';

  @override
  String get pp15Title => 'Supprimer le compte ?';

  @override
  String get pp15Body =>
      'Cette action est irréversible. Vos données locales, véhicules et profil seront effacés. Les dossiers ouverts ne peuvent être supprimés.';

  @override
  String get pp15Confirm => 'Supprimer mon compte';

  @override
  String get pp15Cancel => 'Annuler';

  @override
  String get ac04Title => 'Connexion par téléphone';

  @override
  String get ac04Subtitle =>
      'Entrez votre numéro de mobile algérien pour recevoir un code de vérification';

  @override
  String get ac04PhoneLabel => 'Numéro de téléphone';

  @override
  String get ac04PhoneHint => '0550 12 34 56';

  @override
  String get ac04SendCode => 'Envoyer le code';

  @override
  String get ac04UseCompanyId =>
      'Se connecter avec un identifiant d\'entreprise';

  @override
  String get ac04InvalidPhone =>
      'Veuillez entrer un numéro de mobile algérien valide (05, 06 ou 07)';

  @override
  String ac04CooldownMessage(int seconds) {
    return 'Veuillez patienter ${seconds}s avant de demander un nouveau code';
  }

  @override
  String get ac04RateLimited =>
      'Trop de demandes de vérification. Veuillez réessayer plus tard.';

  @override
  String get ac05Title => 'Vérifier le code';

  @override
  String ac05Subtitle(String phone) {
    return 'Entrez le code à 6 chiffres envoyé au $phone';
  }

  @override
  String get ac05CodeLabel => 'Code de vérification';

  @override
  String get ac05Verify => 'Confirmer';

  @override
  String get ac05ResendCode => 'Renvoyer le code';

  @override
  String ac05ResendIn(int seconds) {
    return 'Renvoyer dans ${seconds}s';
  }

  @override
  String ac05InvalidCode(int remaining) {
    return 'Code incorrect. $remaining tentatives restantes.';
  }

  @override
  String get ac05TooManyAttempts =>
      'Trop de tentatives incorrectes. Retour à la saisie du numéro...';

  @override
  String get ac05ChangePhone => 'Changer de numéro';

  @override
  String get ac06Title => 'Identifiant d\'entreprise';

  @override
  String get ac06Subtitle =>
      'Entrez votre identifiant professionnel et code d\'accès';

  @override
  String get ac06IdLabel => 'Identifiant d\'entreprise';

  @override
  String get ac06IdHint => 'ex. ADJ-001 ou CUS-102';

  @override
  String get ac06CodeLabel => 'Code d\'accès';

  @override
  String get ac06CodeHint => '••••••••';

  @override
  String get ac06SignIn => 'Se connecter';

  @override
  String get ac06ForgotCode => 'Code d\'accès oublié ?';

  @override
  String get ac06ForgotCodeBody =>
      'Les codes d\'accès sont gérés par votre gestionnaire de flotte ou compagnie d\'assurance. Veuillez contacter votre administrateur pour réinitialiser votre code.';

  @override
  String get ac06UsePhone => 'Se connecter par téléphone';

  @override
  String get ac06InvalidId =>
      'L\'identifiant ne doit pas contenir @ ni être vide';

  @override
  String get ac07Title => 'Consentement & Confidentialité';

  @override
  String get ac07Subtitle =>
      'Veuillez examiner et accepter nos conditions de traitement des données';

  @override
  String get ac07TermsTitle => 'Politique de confidentialité & Loi 18-07';

  @override
  String get ac07TermsBody =>
      'AcciTrack ne collecte que les données strictement nécessaires au traitement de vos déclarations d\'accidents. Les photos sont horodatées et géolocalisées. Les abonnements sont en lecture seule.';

  @override
  String get ac07Checkbox =>
      'J\'accepte le traitement de mes données de sinistre et photos conformément à la loi 18-07.';

  @override
  String get ac07Accept => 'Accepter & Continuer';

  @override
  String get ac07Decline => 'Refuser & Quitter';

  @override
  String get ac08Title => 'Compléter le profil';

  @override
  String get ac08Subtitle =>
      'Entrez vos informations personnelles pour finaliser votre compte';

  @override
  String get ac08NameLabel => 'Nom complet';

  @override
  String get ac08NameHint => 'ex. Karim Benali';

  @override
  String get ac08LangLabel => 'Langue préférée';

  @override
  String get ac08Continue => 'Accéder à l\'application';

  @override
  String get ac08InvalidName =>
      'Veuillez entrer un nom complet valide (au moins 2 caractères)';

  @override
  String get ac09Title => 'Configurer le code PIN';

  @override
  String get ac09Subtitle =>
      'Choisissez un code à 4 chiffres pour sécuriser vos données';

  @override
  String get ac09ConfirmSubtitle => 'Confirmez votre code PIN à 4 chiffres';

  @override
  String get ac09TrivialPinError =>
      'Choisissez un code PIN moins prévisible (évitez 1234, 0000, etc.)';

  @override
  String get ac09MismatchError =>
      'Les codes PIN ne correspondent pas. Veuillez réessayer.';

  @override
  String get ac09EnableBiometrics => 'Activer le déverrouillage biométrique';

  @override
  String get ac09Save => 'Enregistrer le code';

  @override
  String get ac09Skip => 'Ignorer pour l\'instant';

  @override
  String get ac10Title => 'Entrez votre code PIN';

  @override
  String get ac10Subtitle => 'Déverrouillez AcciTrack pour continuer';

  @override
  String get ac10WrongPin => 'Code PIN incorrect';

  @override
  String ac10RemainingAttempts(int count) {
    return '$count tentatives restantes';
  }

  @override
  String ac10LockedOut(int seconds) {
    return 'Trop de tentatives échouées. Réessayez dans ${seconds}s';
  }

  @override
  String get ac10ForgotPin => 'Code PIN oublié ?';

  @override
  String get ac10ForgotPinDialogTitle =>
      'Réinitialiser le code en vous déconnectant ?';

  @override
  String get ac10ForgotPinDialogBody =>
      'Pour votre sécurité, réinitialiser votre code nécessite de vous reconnecter. Vos déclarations et photos hors ligne seront conservées.';

  @override
  String get ac10ForgotPinSignOut => 'Se déconnecter et réinitialiser';

  @override
  String get ac10UseBiometrics => 'Utiliser empreinte / visage';

  @override
  String get dr13OpenSettings => 'Ouvrir les paramètres';

  @override
  String get dr13PermissionPermanentlyDenied =>
      'L\'accès à l\'appareil photo est désactivé dans les paramètres système. Activez-le pour prendre des photos.';

  @override
  String get dr13GpsUnavailable => 'GPS indisponible';

  @override
  String get dr13OfflineBanner =>
      'Mode hors ligne : les photos sont enregistrées localement dans Mon Stockage';

  @override
  String get dr13SceneGuideText =>
      'Capturez la scène de l\'accident et le contexte routier';

  @override
  String get dr13OtherGuideText =>
      'Cadrez clairement la zone endommagée dans le repère';

  @override
  String get dr11AllVehicles => 'Tous les véhicules';

  @override
  String get dr11OfflineBanner =>
      'Mode hors ligne : affichage des photos stockées sur cet appareil';

  @override
  String get pp11UsedWarning =>
      'Cette photo est jointe à un brouillon ou sinistre. La supprimer retirera aussi la pièce jointe.';

  @override
  String get dr13Done => 'Terminé';

  @override
  String get dr13SceneLimitReached => 'Maximum 20 photos par session de scène';

  @override
  String get dr13SceneSavedTitle => 'Photos de scène enregistrées';

  @override
  String dr13SceneSavedSubtitle(int count) {
    return '$count photos enregistrées dans Mon Stockage sur cet appareil.';
  }

  @override
  String get dr13StartClaimNow => 'Déclarer maintenant';

  @override
  String get dr13Later => 'Plus tard';

  @override
  String get pp01Title => 'Nouveau sinistre';

  @override
  String pp01StepProgress(int step, int total) {
    return 'Étape $step sur $total · Enregistré sur cet appareil';
  }

  @override
  String get pp01Back => 'Retour';

  @override
  String get pp01Next => 'Suivant';

  @override
  String get pp01SendClaim => 'Envoyer le dossier';

  @override
  String pp01DeadlineDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants pour déclarer',
      one: '1 jour restant pour déclarer',
      zero: 'Dernier jour pour déclarer',
    );
    return '$_temp0';
  }

  @override
  String pp01DeadlineExpired(int days) {
    return 'Délai de déclaration dépassé ($days j)';
  }

  @override
  String get pp01HitAndRunNote =>
      'Délit de fuite activé : les informations et papiers de l\'autre véhicule sont masqués.';

  @override
  String get pp01Camera => 'Caméra';

  @override
  String get pp01MyStorage => 'Mon Stockage';

  @override
  String get pp01Step10Reassurance =>
      'Vos remarques sont transmises à votre gestionnaire exactement telles que vous les écrivez. Nous n\'ajoutons et ne modifions rien.';

  @override
  String get pp01Step10Optional =>
      'Facultatif. Vous pouvez laisser ce champ vide.';

  @override
  String get pp01Step11Subtitle =>
      'Vérifiez tout. Vous pouvez encore modifier chaque étape.';

  @override
  String get pp01Step11SummaryTitle => 'Résumé des réponses';

  @override
  String get pp01Step11Edit => 'Modifier';

  @override
  String get pp01Step11SignatureTitle => 'Signature du conducteur';

  @override
  String get pp01Step11SignatureSubtitle =>
      'Signez ci-dessous avec votre doigt. Cette signature sera apposée sur votre déclaration d\'accident.';

  @override
  String get pp01Step11SignHint => 'Signez ici';

  @override
  String get pp01Step11Clear => 'Effacer';

  @override
  String get pp01Step11SignatureLimit =>
      'Limite de taille de la signature (20 Ko) atteinte.';

  @override
  String get pp01Step9Subtitle =>
      'Prenez-les ici ou choisissez-les dans Mon Stockage.';

  @override
  String pp01Step9MissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments obligatoires manquants.',
      one: '1 élément obligatoire manquant.',
    );
    return '$_temp0';
  }

  @override
  String pp01SlotAddedProgress(int count, int min) {
    return '$count ajouté(s) · minimum $min';
  }

  @override
  String pp01SlotDone(int count, int max) {
    return 'Terminé · $count / $max';
  }

  @override
  String pp01SlotOptional(int count, int max) {
    return '$count / $max · facultatif';
  }

  @override
  String pp01SlotRequiredChip(int count, int min) {
    return 'Requis ($count/$min)';
  }

  @override
  String get pp02Body =>
      'Vos réponses sont enregistrées sur cet appareil. Vous pourrez continuer plus tard, avant l\'expiration du délai.';

  @override
  String get dr05DraftsHeader => 'Brouillons enregistrés';

  @override
  String get dr05SubmittedHeader => 'Dossiers envoyés';

  @override
  String dr05DraftStep(int step) {
    return 'Étape $step sur 11';
  }

  @override
  String get dr05DraftResume => 'Reprendre le brouillon';

  @override
  String get notifPermTitle => 'Autoriser les rappels de délai';

  @override
  String get notifPermBody =>
      'AcciTrack utilise des notifications locales pour vous rappeler avant l\'expiration du délai légal de déclaration.';

  @override
  String get notifPermAllow => 'Activer les rappels';

  @override
  String get notifPermNotNow => 'Plus tard';

  @override
  String get pp05SendingTitle => 'Envoi du dossier en cours...';

  @override
  String pp05UploadProgress(int uploaded, int total) {
    return '$uploaded sur $total photos envoyées';
  }

  @override
  String get pp05SendingForm => 'Enregistrement auprès de votre assureur...';

  @override
  String get pp05QueuedOfflineSubtitle =>
      'Vous êtes hors ligne. Votre dossier et vos photos sont sauvegardés et seront envoyés automatiquement dès le retour de la connexion.';

  @override
  String get pp05EntitlementBlockedTitle => 'Abonnement actif requis';

  @override
  String get pp05EntitlementBlockedBody =>
      'Votre brouillon et vos photos sont conservés dans la file d\'envoi. Une fois votre forfait actif, appuyez sur Réessayer.';

  @override
  String get pp05SendFailedTitle => 'Échec de l\'envoi du dossier';

  @override
  String get pp05RetryButton => 'Réessayer';

  @override
  String get pp05CloseButton => 'Fermer';

  @override
  String get dr05QueuedHeader => 'En file d\'attente';

  @override
  String get dr05EntitlementBadge => 'Abonnement requis';

  @override
  String get dr05LoadError => 'Impossible de charger les dossiers';

  @override
  String get dr05LoadMoreError => 'Impossible de charger plus de dossiers';

  @override
  String get dr05StatusSubmitted => 'Envoyé';

  @override
  String get dr05StatusAwaitingReview => 'Nouveau';

  @override
  String get dr05StatusUnderReview => 'En cours d\'examen';

  @override
  String get dr05StatusRequiresInfo => 'Infos demandées';

  @override
  String get dr05StatusApproved => 'Approuvé';

  @override
  String get dr05StatusRejected => 'Refusé';

  @override
  String get dr05StatusClosed => 'Clôturé';

  @override
  String get dr05StatusWithdrawn => 'Retiré';

  @override
  String get dr05StatusDraft => 'Brouillon';

  @override
  String get dr05DeclaredLateBadge => 'Déclaré en retard';

  @override
  String get dr06DetailsTitle => 'Détails du dossier';

  @override
  String get dr06NotFound => 'Dossier introuvable';

  @override
  String get dr06LoadError => 'Impossible de charger les détails';

  @override
  String get dr06TimelineTitle => 'Suivi du dossier';

  @override
  String get dr06TimelineOfficeVisit => 'Visite en agence';

  @override
  String dr06PhotosCount(int count) {
    return '$count photos';
  }

  @override
  String dr06AddedLaterCount(int count) {
    return '$count ajoutée(s) après';
  }

  @override
  String get dr06ChatComingSoon => 'Bientôt disponible';

  @override
  String get dr06ChatComingSoonSubtitle =>
      'La messagerie directe avec le gestionnaire sera disponible prochainement.';

  @override
  String get dr06AnswersTitle => 'Réponses du constat';

  @override
  String get dr06AnswersSubtitle => 'Voir ce que vous avez envoyé';

  @override
  String get dr06AnswersEmpty => 'Aucune réponse trouvée.';

  @override
  String dr06DeadlineRemaining(int days) {
    return '$days jours restants';
  }

  @override
  String get dr06DeclaredLate => 'Déclaré après le délai de 7 jours';

  @override
  String get dr06EventSubmitted => 'Dossier envoyé';

  @override
  String get dr06EventAwaitingReview => 'Reçu par l\'assureur';

  @override
  String get dr06EventUnderReview => 'En cours d\'examen';

  @override
  String get dr06EventRequiresInfo => 'Informations demandées';

  @override
  String get dr06EventApproved => 'Approuvé';

  @override
  String get dr06EventRejected => 'Refusé';

  @override
  String get dr06EventClosed => 'Clôturé';

  @override
  String get dr06EventWithdrawn => 'Retiré';

  @override
  String get dr06EventEvidenceAdded => 'Document ajouté';

  @override
  String get dr06EventIntegrityMismatch => 'Vérification photo signalée';

  @override
  String get dr06AddedLaterBadge => 'Ajouté après';

  @override
  String get dr06SendingPhotoLabel => 'Envoi...';

  @override
  String get dr06AttachRollbackBanner =>
      'Impossible d\'ajouter la ou les photos. Retirées du dossier.';

  @override
  String get dr07InfoBanner =>
      'Les photos ajoutées maintenant sont marquées comme ajoutées après envoi.';

  @override
  String get dr07TakePhotoTitle => 'Prendre une photo';

  @override
  String get dr07TakePhotoSubtitle =>
      'Avec l\'appareil photo de l\'application';

  @override
  String get dr07StorageGridTitle => 'Ou choisir dans Mon stockage';

  @override
  String dr07UnusedCount(int count) {
    return '$count non utilisée(s)';
  }

  @override
  String get dr07CategoryQuestion => 'De quoi s\'agit-il ?';

  @override
  String get dr07CatOtherPapers => 'Papiers de l\'autre conducteur';

  @override
  String get dr07CatDamage => 'Dégâts';

  @override
  String get dr07CatOther => 'Autre';

  @override
  String get pp14ReasonMistake => 'J\'ai fait une erreur';

  @override
  String get pp14ReasonSettled => 'Réglé à l\'amiable avec l\'autre conducteur';

  @override
  String get pp14ReasonNoLonger => 'Je ne souhaite plus déclarer';

  @override
  String get pp14ReasonOther => 'Autre';

  @override
  String get pp14ErrorFailed =>
      'Impossible de retirer le dossier. Vérifiez votre connexion et réessayez.';

  @override
  String get pp14WithdrawnSnackbar => 'Dossier retiré.';

  @override
  String get ad01Title => 'File des dossiers';

  @override
  String get ad01SearchHint => 'Numéro de dossier ou matricule';

  @override
  String ad01TabNew(int count) {
    return 'Nouveaux · $count';
  }

  @override
  String ad01TabMine(int count) {
    return 'Les miens · $count';
  }

  @override
  String ad01TabAll(int count) {
    return 'Tous · $count';
  }

  @override
  String get ad01FilterStatus => 'Statut';

  @override
  String get ad01FilterDate => 'Date';

  @override
  String get ad01FilterBranch => 'Agence';

  @override
  String get ad01FilterAll => 'Tous';

  @override
  String get ad01ClearFilters => 'Effacer';

  @override
  String get ad01StatusNew => 'Nouveau';

  @override
  String get ad01StatusAnswerReceived => 'Réponse reçue';

  @override
  String get ad01StatusInReview => 'En cours';

  @override
  String get ad01StatusInfoRequested => 'Infos demandées';

  @override
  String get ad01StatusApproved => 'Approuvé';

  @override
  String get ad01StatusRejected => 'Rejeté';

  @override
  String get ad01StatusClosed => 'Clôturé';

  @override
  String get ad01StatusWithdrawn => 'Retiré';

  @override
  String get ad01BadgeAddedLater => 'Ajouté après';

  @override
  String get ad01BadgeInjury => 'Blessure';

  @override
  String ad01BadgeUnread(int count) {
    return '$count non lu(s)';
  }

  @override
  String get ad01TakeCaseCta => 'Prendre ce dossier';

  @override
  String get ad01EmptyTitle => 'Aucun dossier dans cette file';

  @override
  String get ad01EmptySubtitle =>
      'Les dossiers de votre assureur apparaîtront ici.';

  @override
  String ad01SentAgo(String ago) {
    return 'Envoyé $ago';
  }

  @override
  String ad01UpdatedAgo(String ago) {
    return 'Mis à jour $ago';
  }

  @override
  String get ad02PlateCheckTitle => 'Vérification plaque';

  @override
  String get ad02PlateCheckSubtitle => 'Comparer à l\'œil';

  @override
  String get ad02RegisteredInApp => 'Enregistrée dans l\'app';

  @override
  String get ad02PlatePhotoLabel => 'Photo de plaque';

  @override
  String get ad02PlateMatches => 'Conforme';

  @override
  String get ad02PlateMismatch => 'Non conforme';

  @override
  String get ad02PlateMatchedBadge => 'Plaque conforme';

  @override
  String get ad02PlateMismatchedBadge => 'Plaque non conforme';

  @override
  String ad02PolicyTitle(String number) {
    return 'Police $number';
  }

  @override
  String get ad02PolicyToVerify => 'À vérifier';

  @override
  String get ad02PolicyVerified => 'Vérifiée';

  @override
  String get ad02PolicyRejected => 'Rejetée';

  @override
  String get ad02ConfirmPolicy => 'Confirmer la police';

  @override
  String ad02PhotosTitle(int count) {
    return 'Photos · $count';
  }

  @override
  String get ad02ViewAll => 'Tout voir';

  @override
  String get ad02TakenAtClaimTime => 'Prise lors du dossier';

  @override
  String get ad02IntegrityMismatch => 'Empreinte invalide';

  @override
  String get ad02DeclaredFacts => 'Faits déclarés';

  @override
  String get ad02InfoResponsesTitle => 'Réponses du conducteur';

  @override
  String get ad02TimelineTitle => 'Chronologie';

  @override
  String get ad02ActionRequestInfo => 'Demander infos';

  @override
  String get ad02ActionReject => 'Rejeter';

  @override
  String get ad02ActionApprove => 'Approuver';

  @override
  String get ad02ActionClose => 'Clôturer';

  @override
  String get ad02ReadOnlyBanner => 'Lecture seule';

  @override
  String get ad02CallDriver => 'Appeler le conducteur';

  @override
  String ad03PhotoCounter(String type, int index, int total) {
    return '$type · $index sur $total';
  }

  @override
  String get ad03TakenLabel => 'Prise';

  @override
  String get ad03UploadedLabel => 'Reçue serveur';

  @override
  String get ad03GpsLabel => 'GPS';

  @override
  String get ad03DeclaredPlaceLabel => 'Lieu déclaré';

  @override
  String ad03DistanceFromPhoto(String distance) {
    return '$distance de la photo';
  }

  @override
  String get ad03RegisteredPlateLabel => 'Plaque enregistrée';

  @override
  String get ad03ButtonPlateMatches => 'Plaque conforme';

  @override
  String get ad03ButtonDoesNotMatch => 'Non conforme';

  @override
  String get ad03GpsUnavailable => 'Indisponible';

  @override
  String get pp19Title => 'Prendre ce dossier ?';

  @override
  String pp19Body(String claimNumber, String driverName) {
    return '$claimNumber · $driverName vous sera attribué et le conducteur verra votre nom.';
  }

  @override
  String get pp19Confirm => 'Prendre ce dossier';

  @override
  String get pp19Cancel => 'Annuler';

  @override
  String get pp20Title => 'Demander des informations';

  @override
  String pp20ItemLabel(int index) {
    return 'Élément $index';
  }

  @override
  String get pp20TypeAnswer => 'Réponse';

  @override
  String get pp20TypePhoto => 'Photo';

  @override
  String get pp20ItemHint => 'Décrivez ce que le conducteur doit fournir';

  @override
  String get pp20AddItem => 'Ajouter un élément';

  @override
  String get pp20MessageLabel => 'Message au conducteur (optionnel)';

  @override
  String get pp20UseTemplate => 'Utiliser un modèle';

  @override
  String get pp20Send => 'Envoyer la demande';

  @override
  String get pp21Title => 'Rejeter le dossier';

  @override
  String get pp21ReasonHeader => 'MOTIF';

  @override
  String get pp21ReasonPolicyInvalid => 'Police non valide à la date';

  @override
  String get pp21ReasonPlateMismatch =>
      'La plaque ne correspond pas aux photos';

  @override
  String get pp21ReasonDocsIncomplete => 'Documents toujours incomplets';

  @override
  String get pp21ReasonNotCovered => 'Non couvert par le contrat';

  @override
  String get pp21ReasonLate => 'Déclaré après le délai';

  @override
  String get pp21ReasonOther => 'Autre';

  @override
  String get pp21NoteLabel => 'Note au dossier (obligatoire)';

  @override
  String get pp21NoteHint => 'At least 10 characters explaining the decision';

  @override
  String get pp21NoteValidation => 'Veuillez saisir au moins 10 caractères.';

  @override
  String get pp21Notice =>
      'Le conducteur est informé de la décision et du motif.';

  @override
  String get pp21Confirm => 'Rejeter le dossier';

  @override
  String get pp22Title => 'Approuver et fixer un rendez-vous';

  @override
  String get pp22BranchLabel => 'Agence';

  @override
  String get pp22DateLabel => 'Date';

  @override
  String get pp22DocumentsLabel => 'Documents à apporter';

  @override
  String get pp22DocConstat => 'Constat papier signé';

  @override
  String get pp22DocLicence => 'Permis de conduire';

  @override
  String get pp22DocRegistration => 'Carte grise';

  @override
  String get pp22DocInsurance => 'Attestation d\'assurance';

  @override
  String get pp22InstructionsLabel => 'Instructions (optionnel)';

  @override
  String get pp22AmountLabel => 'Montant pour le dossier (optionnel, DZD)';

  @override
  String get pp22RecordedOnly =>
      'Note uniquement. Aucun paiement dans l\'application.';

  @override
  String get pp22Confirm => 'Approuver et notifier';
}
