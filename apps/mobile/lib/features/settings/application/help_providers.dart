import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/features/settings/domain/entities/faq_item.dart';
import 'package:package_info_plus/package_info_plus.dart';

const List<FaqItem> localDefaultFaqItems = [
  FaqItem(
    id: 'faq_1',
    question: 'How do I report an accident?',
    answer: "Tap 'New claim' on the home or claims screen. Complete the "
        '11 steps and take required photos directly in the app camera.',
  ),
  FaqItem(
    id: 'faq_2',
    question: 'Can I use photos from my gallery?',
    answer: 'No. To ensure authenticity and fraud prevention, AcciTrack '
        'only accepts photos captured live through the in-app camera or '
        'stored in My Storage.',
  ),
  FaqItem(
    id: 'faq_3',
    question: 'What happens when I am offline?',
    answer: 'Your claim and photos are securely saved on your device. '
        'As soon as you regain internet connection, they are sent '
        'automatically.',
  ),
  FaqItem(
    id: 'faq_4',
    question: 'How do I add or update my vehicle?',
    answer: "Go to Settings > My vehicles. Tap the '+' button to add your "
        'vehicle or select an existing one to edit plate, insurer, and '
        'policy details.',
  ),
  FaqItem(
    id: 'faq_5',
    question: 'How is my insurance policy verified?',
    answer: "When you submit a claim, your insurer's adjuster verifies "
        'your policy details against company records. The verification '
        'status will update automatically.',
  ),
];

final faqProvider = FutureProvider<List<FaqItem>>((ref) async {
  final remoteConfig = ref.watch(remoteConfigProvider);
  try {
    final jsonRaw = remoteConfig.getString('faq_items');
    if (jsonRaw.trim().isNotEmpty) {
      final decoded = jsonDecode(jsonRaw) as List<dynamic>;
      final items = decoded
          .map((e) => FaqItem.fromJson(e as Map<String, dynamic>))
          .toList();
      if (items.isNotEmpty) return items;
    }
  } catch (_) {

  }
  return localDefaultFaqItems;
});

final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return 'Version ${info.version} (${info.buildNumber})';
  } catch (_) {
    return 'Version 0.3.0';
  }
});

final supportPhoneProvider = Provider<String>((ref) {
  final remoteConfig = ref.watch(remoteConfigProvider);
  final phone = remoteConfig.getString('support_phone');
  return phone.isNotEmpty ? phone : '+213 21 00 00 00';
});
