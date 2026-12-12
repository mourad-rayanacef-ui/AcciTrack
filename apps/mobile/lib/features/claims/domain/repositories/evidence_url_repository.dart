import 'package:equatable/equatable.dart';
import 'package:mobile/core/result/result.dart';

final class EvidenceSignedUrlEntry extends Equatable {
  const EvidenceSignedUrlEntry({
    required this.url,
    required this.thumbUrl,
    required this.expiresAt,
  });

  final String url;
  final String thumbUrl;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [url, thumbUrl, expiresAt];
}

abstract interface class EvidenceUrlRepository {
  Future<Result<Map<String, EvidenceSignedUrlEntry>>> getEvidenceUrls({
    required String claimId,
    required List<String> evidenceIds,
  });
}
