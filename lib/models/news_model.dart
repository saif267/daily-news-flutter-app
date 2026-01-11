class NewsModel {
  final String title;
  final String description;
  final String imageUrl;
  final String content;
  final String source;
  final DateTime publishedAt;

  NewsModel({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.content,
    required this.source,
    required this.publishedAt,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      title: json['title'] ?? 'No Title',
      description: json['description'] ?? 'No description available.',
      imageUrl: json['urlToImage'] ??
          'https://via.placeholder.com/400x200?text=No+Image',
      content: json['content'] ??
          json['description'] ??
          'No content available.',
      source: json['source']?['name'] ?? 'Unknown Source',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ??
          DateTime.now(),
    );
  }
}
