import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CreatorProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _creators = [];
  bool _isLoading = true;
  String? _error;

  List<Map<String, dynamic>> get creators => _creators;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCreators(int? listenerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _creators = await _apiService.getCreators(listenerId);
    } catch (e) {
      _error = 'Failed to load creators: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateSubscriptionStatus(int creatorId, bool isSubscribed) {
    final index = _creators.indexWhere((c) => c['creator_id'] == creatorId);
    if (index != -1) {
      final creator = _creators[index];
      creator['is_subscribed'] = isSubscribed ? 1 : 0;
      int currentSubCount = creator['subscriber_count'] ?? 0;
      creator['subscriber_count'] = isSubscribed ? currentSubCount + 1 : currentSubCount - 1;
      
      notifyListeners();
    }
  }
}