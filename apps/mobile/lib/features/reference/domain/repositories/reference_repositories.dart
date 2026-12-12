import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/reference/domain/entities/branch.dart';
import 'package:mobile/features/reference/domain/entities/insurer.dart';
import 'package:mobile/features/reference/domain/entities/plan.dart';

abstract interface class InsurersRepository {
  Future<Result<List<Insurer>>> getInsurers();
  Future<Result<Insurer?>> getInsurerById(String id);
}

abstract interface class BranchesRepository {
  Future<Result<List<Branch>>> getBranchesByInsurer(String insurerId);
  Future<Result<List<Branch>>> getAllBranches();
}

abstract interface class PlansRepository {
  Future<Result<List<Plan>>> getPlans();
  Future<Result<Plan?>> getPlanById(String id);
}
