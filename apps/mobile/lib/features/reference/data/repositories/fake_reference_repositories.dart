import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/reference/domain/entities/branch.dart';
import 'package:mobile/features/reference/domain/entities/insurer.dart';
import 'package:mobile/features/reference/domain/entities/plan.dart';
import 'package:mobile/features/reference/domain/repositories/reference_repositories.dart';

class FakeInsurersRepository implements InsurersRepository {
  FakeInsurersRepository([List<Insurer>? initialInsurers])
      : _insurers = initialInsurers ?? _defaultInsurers;

  static const _defaultInsurers = [
    Insurer(
      id: 'ins_atlas',
      name: 'Assurances Atlas',
      supportPhone: '+213 21 00 00 00',
    ),
    Insurer(
      id: 'ins_star',
      name: 'Star Assurances',
      supportPhone: '+213 21 99 99 99',
    ),
  ];

  final List<Insurer> _insurers;

  @override
  Future<Result<List<Insurer>>> getInsurers() async {
    return Ok(List.unmodifiable(_insurers));
  }

  @override
  Future<Result<Insurer?>> getInsurerById(String id) async {
    final insurer = _insurers.where((i) => i.id == id).firstOrNull;
    return Ok(insurer);
  }
}

class FakeBranchesRepository implements BranchesRepository {
  FakeBranchesRepository([List<Branch>? initialBranches])
      : _branches = initialBranches ?? _defaultBranches;

  static const _defaultBranches = [
    Branch(
      id: 'br_atlas_01',
      insurerId: 'ins_atlas',
      name: 'Atlas Bab Ezzouar',
      address: 'Cité 1200 logts, Bab Ezzouar, Alger',
      wilayaCode: 16,
      lat: 36.7210,
      lng: 3.1820,
      phone: '+213 23 80 00 01',
      hoursText: 'Sun-Thu 08:30-16:30',
    ),
    Branch(
      id: 'br_atlas_02',
      insurerId: 'ins_atlas',
      name: 'Atlas Oran Centre',
      address: "10 Rue Larbi Ben M'hidi, Oran",
      wilayaCode: 31,
      lat: 35.6987,
      lng: -0.6349,
      phone: '+213 41 20 00 02',
      hoursText: 'Sun-Thu 08:30-16:30',
    ),
  ];

  final List<Branch> _branches;

  @override
  Future<Result<List<Branch>>> getBranchesByInsurer(String insurerId) async {
    final matches = _branches.where((b) => b.insurerId == insurerId).toList();
    return Ok(matches);
  }

  @override
  Future<Result<List<Branch>>> getAllBranches() async {
    return Ok(List.unmodifiable(_branches));
  }
}

class FakePlansRepository implements PlansRepository {
  FakePlansRepository([List<Plan>? initialPlans])
      : _plans = initialPlans ?? _defaultPlans;

  static const _defaultPlans = [
    Plan(
      id: 'plan_plus',
      name: 'AcciTrack Plus',
      tier: 'plus',
      features: ['claims', 'tow', 'storage', 'chat'],
      limits: {
        'maxVehicles': 3,
        'storageDays': 30,
      },
      pricesDzd: {
        'year': 4500,
      },
    ),
  ];

  final List<Plan> _plans;

  @override
  Future<Result<List<Plan>>> getPlans() async {
    return Ok(List.unmodifiable(_plans));
  }

  @override
  Future<Result<Plan?>> getPlanById(String id) async {
    final plan = _plans.where((p) => p.id == id).firstOrNull;
    return Ok(plan);
  }
}
