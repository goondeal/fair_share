import 'dart:math';

String newLocalId() {
  final timestamp = DateTime.now().toUtc().microsecondsSinceEpoch;
  final random = Random().nextInt(1 << 32);
  return '${timestamp}_$random';
}

DateTime nowUtc() => DateTime.now().toUtc();
