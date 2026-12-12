import 'dart:convert';

import 'package:flutter/services.dart';

final class ClaimTransitionRule {
  const ClaimTransitionRule({
    required this.fromStates,
    required this.toState,
    required this.actor,
    required this.guard,
  });

  factory ClaimTransitionRule.fromJson(Map<String, dynamic> json) {
    final rawFrom = json['from'];
    final fromStates = rawFrom is List
        ? rawFrom.map((e) => e.toString()).toList()
        : [rawFrom.toString()];
    return ClaimTransitionRule(
      fromStates: List.unmodifiable(fromStates),
      toState: json['to']?.toString() ?? '',
      actor: json['actor']?.toString() ?? '',
      guard: json['guard']?.toString() ?? 'none',
    );
  }

  final List<String> fromStates;
  final String toState;
  final String actor;
  final String guard;
}

final class ClaimStateMachine {
  const ClaimStateMachine({
    required this.initial,
    required this.states,
    required this.transitions,
  });

  factory ClaimStateMachine.fromJson(Map<String, dynamic> json) {
    final states = (json['states'] as List? ?? const [])
        .map((e) => e.toString())
        .toList();
    final transitions = (json['transitions'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ClaimTransitionRule.fromJson)
        .toList();
    return ClaimStateMachine(
      initial: json['initial']?.toString() ?? 'submitted',
      states: List.unmodifiable(states),
      transitions: List.unmodifiable(transitions),
    );
  }

  static Future<ClaimStateMachine> loadFromAsset([
    String assetPath = 'assets/data/claim_state_machine.json',
  ]) async {
    final raw = await rootBundle.loadString(assetPath);
    return ClaimStateMachine.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  final String initial;
  final List<String> states;
  final List<ClaimTransitionRule> transitions;

  ClaimTransitionRule? findTransition({
    required String from,
    required String to,
    required String actor,
  }) {
    for (final rule in transitions) {
      if (rule.fromStates.contains(from) &&
          rule.toState == to &&
          rule.actor == actor) {
        return rule;
      }
    }
    return null;
  }

  bool canTransition({
    required String from,
    required String to,
    required String actor,
    Set<String> satisfiedGuards = const {},
  }) {
    final rule = findTransition(from: from, to: to, actor: actor);
    if (rule == null) return false;
    if (rule.guard == 'none') return true;
    return satisfiedGuards.contains(rule.guard);
  }
}
