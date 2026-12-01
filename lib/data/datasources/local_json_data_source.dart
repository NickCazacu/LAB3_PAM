import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Reads the JSON file bundled in `assets/` asynchronously.
class LocalJsonDataSource {
  LocalJsonDataSource({
    AssetBundle? bundle,
    this.assetPath = 'assets/data/medical_data.json',
    this.simulatedLatency = const Duration(milliseconds: 900),
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String assetPath;

  /// Artificial delay so the Loading state is visible, like a real network call.
  final Duration simulatedLatency;

  Future<Map<String, dynamic>> load() async {
    await Future<void>.delayed(simulatedLatency);
    final raw = await _bundle.loadString(assetPath);
    // Decoding runs in a background isolate so the UI thread is not blocked.
    final decoded = await compute(_decode, raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Root of the JSON file must be an object');
    }
    return decoded;
  }
}

Object? _decode(String raw) => jsonDecode(raw);
