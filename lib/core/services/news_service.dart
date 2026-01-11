import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dailynews/models/news_model.dart';

class NewsService {
  static const String _apiKey = '4cb516689ab64309af5215d84360e8ee';
  static const String _baseUrl = 'https://newsapi.org/v2/top-headlines';

  Future<List<NewsModel>> fetchNews({
    required String country,
    required int page,
    required int pageSize,
  }) async {
    final urlWithCategory =
        '$_baseUrl?country=$country&category=general&page=$page&pageSize=$pageSize&apiKey=$_apiKey';

    final response = await http.get(Uri.parse(urlWithCategory));

    if (response.statusCode != 200) {
      throw Exception('Failed to load news');
    }

    final data = jsonDecode(response.body);
    List articles = data['articles'] ?? [];

    if (articles.isEmpty && page == 1) {
      final fallbackUrl =
          '$_baseUrl?country=$country&page=1&pageSize=$pageSize&apiKey=$_apiKey';

      final fallbackResponse = await http.get(Uri.parse(fallbackUrl));
      final fallbackData = jsonDecode(fallbackResponse.body);
      articles = fallbackData['articles'] ?? [];
    }

    return articles.map((json) => NewsModel.fromJson(json)).toList();
  }
}
