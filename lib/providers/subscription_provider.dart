import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SubscriptionProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _subscriptions = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get subscriptions => _subscriptions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSubscriptions(int listenerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _subscriptions = await _apiService.getSubscriptions(listenerId);
    } catch (e) {
      _error = 'Failed to load subscriptions: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  

  bool isSubscribed(int creatorId) {
    return _subscriptions.any((sub) => sub['creator_id'] == creatorId);
  }

  Future<void> toggleSubscription(int listenerId, int creatorId) async {
    final currentlySubscribed = isSubscribed(creatorId);
    
    try {
      if (currentlySubscribed) {
        _subscriptions.removeWhere((sub) => sub['creator_id'] == creatorId);
      } else {

      }
      notifyListeners();

      await _apiService.subscribe(listenerId, creatorId, !currentlySubscribed);

      await fetchSubscriptions(listenerId);

    } catch (e) {
      // If the API call fails, reverting the change and showing an error
      _error = 'Action failed: $e';
      await fetchSubscriptions(listenerId); // Re-fetching to get correct state
    }
  }
}