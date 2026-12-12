import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mobile/features/subscription/domain/entities/subscription_info.dart';
import 'package:mobile/features/subscription/domain/repositories/subscription_repository.dart';

class FirebaseSubscriptionRepository implements SubscriptionRepository {
  FirebaseSubscriptionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _subDoc(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('subscription')
        .doc('current');
  }

  Map<String, dynamic> _normalizeData(Map<String, dynamic> data) {
    final copy = Map<String, dynamic>.from(data);
    if (copy['validFrom'] is Timestamp) {
      copy['validFrom'] = (copy['validFrom'] as Timestamp).toDate();
    }
    if (copy['validUntil'] is Timestamp) {
      copy['validUntil'] = (copy['validUntil'] as Timestamp).toDate();
    }
    if (copy['graceUntil'] is Timestamp) {
      copy['graceUntil'] = (copy['graceUntil'] as Timestamp).toDate();
    }
    return copy;
  }

  @override
  Stream<SubscriptionInfo> watchSubscription(String uid) {
    if (uid.isEmpty) {
      return Stream.value(SubscriptionInfo.none());
    }
    return _subDoc(uid).snapshots().map((snap) {
      final data = snap.data();
      if (!snap.exists || data == null) {
        return SubscriptionInfo.none();
      }
      return SubscriptionInfo.fromMap(snap.id, _normalizeData(data));
    });
  }

  @override
  Future<SubscriptionInfo> getSubscription(String uid) async {
    if (uid.isEmpty) return SubscriptionInfo.none();
    final snap = await _subDoc(uid).get();
    final data = snap.data();
    if (!snap.exists || data == null) {
      return SubscriptionInfo.none();
    }
    return SubscriptionInfo.fromMap(snap.id, _normalizeData(data));
  }
}
