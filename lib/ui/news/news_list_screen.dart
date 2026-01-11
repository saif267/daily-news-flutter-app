import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/news_provider.dart';
import '../../core/providers/auth_provider.dart';
import 'news_detail_screen.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().fetchNews(reset: true);
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final provider = context.read<NewsProvider>();

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200 &&
        !provider.isLoading) {
      provider.fetchNews(); //  Load next page
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final newsProvider = context.watch<NewsProvider>();
    final authProvider = context.read<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily News'),
        actions: [
          Consumer<NewsProvider>(
            builder: (_, provider, __) {
              return DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: provider.selectedCountry,
                  icon: const Icon(Icons.public, color: Colors.white),
                  dropdownColor: Colors.blue,
                  items: const [
                    DropdownMenuItem(value: 'us', child: Text('USA')),
                    DropdownMenuItem(value: 'gb', child: Text('UK')),
                    DropdownMenuItem(value: 'ca', child: Text('Canada')),
                    DropdownMenuItem(value: 'au', child: Text('Australia')),
                  ],
                  onChanged: (value) async {
                    if (value != null) {
                      await provider.changeCountry(value);
                    }
                  },
                ),
              );
            },
          ),

          PopupMenuButton<String>(
            onSelected: (value) async {
              final authProvider =
              context.read<AuthProvider>();

              if (value == 'logout') {
                await authProvider.logout();
              } else if (value == 'delete') {
                _confirmDeleteAccount(context, authProvider);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'logout',
                child: Text('Logout'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  'Delete Account',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Builder(
        builder: (_) {
          if (newsProvider.isLoading &&
              newsProvider.newsList.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (newsProvider.error != null) {
            return _ErrorState(
              message: newsProvider.error!,
              onRetry: newsProvider.fetchNews,
            );
          }

          if (newsProvider.newsList.isEmpty && !newsProvider.isLoading) {
            return const _EmptyState();
          }


          return RefreshIndicator(
            onRefresh: () async {
              context.read<NewsProvider>()
                ..newsList.clear()
                ..fetchNews();
            },
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: newsProvider.newsList.length +
                  (newsProvider.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= newsProvider.newsList.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final news = newsProvider.newsList[index];

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            NewsDetailScreen(news: news),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 3,
                    margin:
                    const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius:
                          const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: Image.network(
                            news.imageUrl,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => Container(
                              height: 200,
                              color:
                              Colors.grey.shade300,
                              child: const Icon(
                                Icons
                                    .image_not_supported,
                                size: 50,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding:
                          const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                news.title,
                                maxLines: 2,
                                overflow:
                                TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                news.source,
                                style: TextStyle(
                                  color: Colors
                                      .grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _confirmDeleteAccount(
      BuildContext context,
      AuthProvider authProvider,
      ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await authProvider.deleteAccount();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

/* ---------------- STATES ---------------- */

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No news available right now ',
        style: TextStyle(fontSize: 16),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
