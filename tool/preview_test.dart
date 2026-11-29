import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/store.dart';

// Not part of check.ps1. Writes two problems for every lesson and level to build/preview.txt, so a person can read
// how they come out:  flutter test tool/preview_test.dart
// Only some lessons:  $env:GAMY_TOPICS="limits,derivatives"; flutter test tool/preview_test.dart  (lesson keys, comma-separated)
void main() {
  test('write build/preview.txt', () {
    store.lang = Platform.environment['GAMY_LANG'] ?? 'en';
    final pick = (Platform.environment['GAMY_TOPICS'] ?? '').split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toSet();
    final all = pick.isEmpty ? allTopics : [for (final t in allTopics) if (pick.contains(t)) t];
    final out = StringBuffer();
    for (final t in all) {
      out.writeln('==================== ${topicName(t)} ($t) ====================');
      for (final level in [1, 2, 3]) {
        for (final m in algebraItems([t], level, 2)) {
          out
            ..writeln('--- ${['', 'Easy', 'Medium', 'Hard'][level]}')
            ..writeln('Q: ${m['q']}')
            ..writeln('A: ${m['answer']}${m['check'] == null ? '' : '   [${m['check']}]'}')
            ..writeln('Hint: ${m['hint']}')
            ..writeln('Steps:\n${m['why']}');
        }
      }
      out.writeln();
    }
    Directory('build').createSync(recursive: true);
    File('build/preview.txt').writeAsStringSync(out.toString());
  });
}
