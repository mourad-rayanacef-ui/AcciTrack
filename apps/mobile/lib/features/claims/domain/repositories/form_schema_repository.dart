import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';

abstract interface class FormSchemaRepository {
  Future<Result<ClaimFormSchema>> getLatestSchema({
    String schemaId = 'claim_default',
  });

  Future<Result<ClaimFormSchema>> getSchemaVersion({
    required String schemaId,
    required int version,
  });
}
