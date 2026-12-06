import 'dart:io';

const directoriesToCheck = ['lib', 'test', 'integration_test'];

final forbiddenPatterns = [
  RegExp(r'\bStatefulWidget\b'),
  RegExp(r'\bStatefulBuilder\b'),
  RegExp(r'\bextends\s+State\s*<'),
];

bool isGeneratedFile(File file) {
  final path = file.path;

  return path.endsWith('.g.dart') ||
      path.endsWith('.freezed.dart') ||
      path.endsWith('.mocks.dart') ||
      path.endsWith('.gr.dart') ||
      path.endsWith('.config.dart') ||
      (path.contains('app_localizations') && path.endsWith('.dart'));
}

void main() {
  final violations = <String>[];

  for (final directoryPath in directoriesToCheck) {
    final directory = Directory(directoryPath);

    if (!directory.existsSync()) continue;

    final dartFiles = directory
        .listSync(recursive: true, followLinks: false)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !isGeneratedFile(file));

    for (final file in dartFiles) {
      final lines = file.readAsLinesSync();

      for (var i = 0; i < lines.length; i++) {
        for (final pattern in forbiddenPatterns) {
          if (pattern.hasMatch(lines[i])) {
            violations.add('${file.path}:${i + 1}: ${lines[i].trim()}');
          }
        }
      }
    }
  }

  if (violations.isNotEmpty) {
    stderr.writeln('\nStateful usage is not allowed!\n');

    for (final violation in violations) {
      stderr.writeln(violation);
    }

    stderr.writeln('\nPlease use StatelessWidget instead.');
    exitCode = 1;
    return;
  }

  stdout.writeln('Success: No StatefulWidget or StatefulBuilder usage found.');
}
