import 'package:flutter/material.dart';

import 'app.dart';
import 'data/datasources/local_json_data_source.dart';
import 'data/repositories/medical_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = JsonMedicalRepository(LocalJsonDataSource());
  runApp(MedicalApp(repository: repository));
}
