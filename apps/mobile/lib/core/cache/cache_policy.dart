abstract final class CachePolicy {

  static const Duration referenceData = Duration(hours: 24);

  static const Duration plans = Duration(hours: 6);

  static const Duration userProfile = Duration(minutes: 30);
  static const Duration vehicles = Duration(minutes: 30);

  static const Duration claimSummary = Duration(minutes: 5);

  static const Duration formSchema = Duration(days: 7);

  static const Duration evidenceImages = Duration(days: 7);

  static const Duration shortTtl = Duration(minutes: 1);
}
