// lib/providers/analytics_provider.dart
import 'package:flutter/foundation.dart';
import '../services/analytics_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  final _service = AnalyticsService();
  Map<String, dynamic>? data;
  String? error;
  bool loading = false;

  Future<void> load(String token) async {
    try {
      loading = true; notifyListeners();
      data = await _service.dashboard(token);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false; notifyListeners();
    }
  }
}