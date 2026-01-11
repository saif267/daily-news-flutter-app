import 'package:flutter/material.dart';
import 'package:dailynews/models/news_model.dart';
import '../services/news_service.dart';

class NewsProvider extends ChangeNotifier {
  final NewsService _newsService = NewsService();

  List<NewsModel> newsList = [];
  bool isLoading = false;
  String? error;

  int _page = 1;
  final int _pageSize = 10;

  String _selectedCountry = 'us';
  String get selectedCountry => _selectedCountry;

  Future<void> changeCountry(String country) async {
    if (_selectedCountry == country) return;

    _selectedCountry = country;
    _page = 1;
    newsList.clear();
    error = null;

    notifyListeners();
    await fetchNews(reset: true);
  }

  Future<void> fetchNews({bool reset = false}) async {
    if (isLoading) return;

    try {
      isLoading = true;
      error = null;
      notifyListeners();

      final news = await _newsService.fetchNews(
        country: _selectedCountry,
        page: _page,
        pageSize: _pageSize,
      );

      if (reset) {
        newsList = news;
      } else if (news.isNotEmpty) {
        newsList.addAll(news);
      }

      if (news.isNotEmpty) {
        _page++;
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
