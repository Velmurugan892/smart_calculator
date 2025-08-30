import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calculation.dart';
import '../services/parser.dart';

class CalculatorProvider extends ChangeNotifier {
  String _resultText = '0';
  List<String> _history = [];
  int _usageCount = 0;
  String? _currentPlan;
  DateTime? _subscriptionExpiry;

  String get resultText => _resultText;
  List<String> get history => _history;
  int get usageCount => _usageCount;
  bool get isSubscribed {
    if (_subscriptionExpiry == null) return false;
    return DateTime.now().isBefore(_subscriptionExpiry!);
  }


  CalculatorProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _usageCount = prefs.getInt('usageCount') ?? 0;
    _currentPlan = prefs.getString('currentPlan');
    String? expiryString = prefs.getString('expiry');
    if (expiryString != null) _subscriptionExpiry = DateTime.parse(expiryString);
    _history = prefs.getStringList('history') ?? [];
    notifyListeners();
  }

  Future<void> _saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('usageCount', _usageCount);
    await prefs.setString('currentPlan', _currentPlan ?? '');
    await prefs.setString('expiry', _subscriptionExpiry?.toIso8601String() ?? '');
    await prefs.setStringList('history', _history);
  }

  void subscribe(SubscriptionPlan plan) {
    _currentPlan = plan.id;
    _subscriptionExpiry = DateTime.now().add(Duration(minutes: plan.durationInMinutes));
    _usageCount = 0;
    _saveData();
    notifyListeners();
  }

  void clearAllResultOnly() {
    _resultText = '0';
    notifyListeners();
  }

  void clearAll() {
    _resultText = '0';
    _history.clear();
    _saveData();
    notifyListeners();
  }

  Future<void> calculateFromInput(String input) async {
    if (!isSubscribed && _usageCount >= 20) return;
    if (!isSubscribed) _usageCount++;

    try {
      String normalized = Parser.normalize(input);
      double result = Parser.evaluate(normalized);
      _resultText = result.toString();
      _history.add('$input = $_resultText');
    } catch (e) {
      _resultText = 'Error';
    }

    _saveData();
    notifyListeners();
  }
}
