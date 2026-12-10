// Validates a `config/<env>.json` file before a build (#105).
//
// Usage: dart run tool/check_config.dart config/prod.json
// Exits with code 1 and lists the problems when the file is invalid.
import 'dart:convert';
import 'dart:io';

import 'package:locked_in_mobile/core/config/app_config.dart';

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run tool/check_config.dart <config.json>');
    exit(64);
  }
  final file = File(args.single);
  if (!file.existsSync()) {
    stderr.writeln(
      '${file.path} not found. Copy the matching *.example.json and fill it.',
    );
    exit(66);
  }

  final Object? json;
  try {
    json = jsonDecode(file.readAsStringSync());
  } on FormatException catch (e) {
    stderr.writeln('${file.path} is not valid JSON: ${e.message}');
    exit(65);
  }
  if (json is! Map<String, Object?>) {
    stderr.writeln('${file.path} must contain a JSON object.');
    exit(65);
  }

  final unknown = json.keys.where((k) => !AppConfigKeys.all.contains(k));
  for (final key in unknown) {
    stderr.writeln('warning: unknown key "$key" in ${file.path}');
  }

  final errors = AppConfig.fromMap(json).validate();
  if (errors.isNotEmpty) {
    stderr.writeln('${file.path} is invalid:');
    for (final error in errors) {
      stderr.writeln('  - $error');
    }
    exit(1);
  }
  stdout.writeln('${file.path} is valid.');
}
