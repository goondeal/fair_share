class WeightedSplitResult {
  final Map<String, int> sharesByMemberId;

  const WeightedSplitResult(this.sharesByMemberId);
}

class WeightedSplit {
  const WeightedSplit();

  WeightedSplitResult split({
    required int totalMinor,
    required Map<String, int> weightsByMemberId,
  }) {
    if (totalMinor < 0) {
      throw ArgumentError('totalMinor must be >= 0');
    }
    if (weightsByMemberId.isEmpty) {
      throw ArgumentError('weightsByMemberId cannot be empty');
    }

    final sanitized = <String, int>{};
    for (final entry in weightsByMemberId.entries) {
      if (entry.value <= 0) {
        throw ArgumentError('weight must be > 0 for ${entry.key}');
      }
      sanitized[entry.key] = entry.value;
    }

    final totalWeight = sanitized.values.reduce((a, b) => a + b);
    final baseShares = <String, int>{};
    final remainders = <_Remainder>[];

    for (final entry in sanitized.entries) {
      final numerator = totalMinor * entry.value;
      final base = numerator ~/ totalWeight;
      final remainder = numerator % totalWeight;
      baseShares[entry.key] = base;
      remainders.add(_Remainder(
        memberId: entry.key,
        remainder: remainder,
      ));
    }

    var remaining = totalMinor - baseShares.values.reduce((a, b) => a + b);

    remainders.sort((a, b) {
      final remainderOrder = b.remainder.compareTo(a.remainder);
      if (remainderOrder != 0) {
        return remainderOrder;
      }
      return a.memberId.compareTo(b.memberId);
    });

    for (final entry in remainders) {
      if (remaining == 0) {
        break;
      }
      baseShares[entry.memberId] = baseShares[entry.memberId]! + 1;
      remaining -= 1;
    }

    return WeightedSplitResult(baseShares);
  }
}

class _Remainder {
  final String memberId;
  final int remainder;

  const _Remainder({
    required this.memberId,
    required this.remainder,
  });
}
