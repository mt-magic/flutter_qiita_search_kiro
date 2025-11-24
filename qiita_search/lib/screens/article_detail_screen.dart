import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/article.dart';

/// Article detail screen that displays the full article content in a WebView
/// 
/// Requirements: 3.1, 3.2, 3.3, 3.4
class ArticleDetailScreen extends StatefulWidget {
  final Article article;

  const ArticleDetailScreen({
    super.key,
    required this.article,
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _isLoading = false;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.article.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Back button is automatically provided by Flutter
        title: Text(
          widget.article.title,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: const Color(0xFF55C500), // Qiita Green
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          // WebView displaying the article URL - Requirement 3.1
          WebViewWidget(controller: _controller),
          
          // Progress indicator while loading - Requirement 3.4
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF55C500),
              ),
            ),
        ],
      ),
    );
  }
}
