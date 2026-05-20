import '../models/models.dart';
import '../services/api_service.dart';
import 'package:flutter/foundation.dart';

class SurahProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Surah> _surahList = [];
  List<Surah> get surahList => _surahList;

  DetailedSurah? _selectedSurah;
  DetailedSurah? get selectedSurah => _selectedSurah;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<void> fetchSurahList() async {
    _isLoading = true;
    notifyListeners();

    final response = await _apiService.getsurahList();

    if (response.code == 200 && response.data != null) {
      _surahList = response.data!.surahList;
      _errorMessage = '';
    } else {
      _errorMessage = response.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchSurahDetail(int surahNumber) async {
    _isLoading = true;
    notifyListeners();

    final response = await _apiService.getsurahDetail(surahNumber);

    if (response.code == 200 && response.data != null) {
      _selectedSurah = response.data;
      _errorMessage = '';
    } else {
      _errorMessage = response.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearSelectedSurah() {
    _selectedSurah = null;
    notifyListeners();
  }
}