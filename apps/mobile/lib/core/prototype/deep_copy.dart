Object? deepCopy(Object? v) => switch (v) {
      final Map<String, Object?> m => <String, Object?>{
          for (final e in m.entries) e.key: deepCopy(e.value),
        },
      final Map<Object?, Object?> m => <Object?, Object?>{
          for (final e in m.entries) e.key: deepCopy(e.value),
        },
      final List<Object?> l => <Object?>[for (final e in l) deepCopy(e)],
      final Set<Object?> s => <Object?>{for (final e in s) deepCopy(e)},
      _ => v,
    };
