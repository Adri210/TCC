import 'package:flutter/material.dart';
import 'package:palletsort/app.dart';
import 'package:palletsort/core/di/service_locator.dart';

void main() {
  setupServiceLocator();
  runApp(const PalletSortApp());
}
