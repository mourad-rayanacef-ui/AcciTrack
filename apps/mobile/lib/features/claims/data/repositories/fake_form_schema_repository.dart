import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mobile/core/error/error_mapper.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/repositories/form_schema_repository.dart';

final class FakeFormSchemaRepository implements FormSchemaRepository {
  FakeFormSchemaRepository({
    this.assetPath = 'assets/forms/claim_form.v1.json',
    Future<String> Function(String path)? loader,
  }) : _loader =
            loader ?? ((path) => rootBundle.loadString(path, cache: false));

  final String assetPath;
  final Future<String> Function(String path) _loader;
  ClaimFormSchema? _cached;

  @override
  Future<Result<ClaimFormSchema>> getLatestSchema({
    String schemaId = 'claim_default',
  }) async {
    if (_cached != null) return Ok(_cached!);
    try {
      final raw = await _loader(assetPath);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _cached = ClaimFormSchema.fromJson(decoded);
      return Ok(_cached!);
    } catch (e) {
      return Err(ErrorMapper.fromException(e));
    }
  }

  @override
  Future<Result<ClaimFormSchema>> getSchemaVersion({
    required String schemaId,
    required int version,
  }) {
    return getLatestSchema(schemaId: schemaId);
  }
}
