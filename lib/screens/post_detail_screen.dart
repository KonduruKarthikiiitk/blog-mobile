import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/posts_provider.dart';
import '../providers/auth_provider.dart';

class PostDetailScreen extends StatefulWidget {
  final String slug;

  const PostDetailScreen({Key? key, required this.slug}) : super(key: key);

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  Map<String, dynamic>? _post;
  bool _isLoading = true;
  String? _error;
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPost();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadPost() async {
    final postsProvider = context.read<PostsProvider>();
    final post = await postsProvider.getPost(widget.slug);
    
    if (mounted) {
      setState(() {
        _post = post;
        _isLoading = false;
        if (post == null) {
          _error = 'Post not found';
        }
      });
    }
  }

  Future<void> _likePost() async {
    if (_post == null) return;
    
    final postsProvider = context.read<PostsProvider>();
    final success = await postsProvider.likePost(_post!['_id']);
    
    if (success && mounted) {
      setState(() {
        // Update local post data
        final isLiked = _post!['likes']?.contains(_post!['author']?['_id']) ?? false;
        if (isLiked) {
          _post!['likes']?.remove(_post!['author']?['_id']);
        } else {
          _post!['likes']?.add(_post!['author']?['_id']);
        }
      });
    }
  }

  Future<void> _addComment() async {
    if (_post == null || _commentController.text.trim().isEmpty) return;
    
    final postsProvider = context.read<PostsProvider>();
    final success = await postsProvider.addComment(_post!['_id'], _commentController.text.trim());
    
    if (success && mounted) {
      _commentController.clear();
      // Reload post to get updated comments
      _loadPost();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null || _post == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Post Not Found'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                _error ?? 'Post not found',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_post!['title'] ?? 'Post'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              if (authProvider.isAuthenticated && 
                  authProvider.user?['_id'] == _post!['author']?['_id']) {
                return IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => context.go('/edit/${_post!['_id']}'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Featured Image
            if (_post!['featuredImage'] != null && _post!['featuredImage'].isNotEmpty)
              Container(
                width: double.infinity,
                height: 250,
                child: Image.network(
                  _post!['featuredImage'],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(Icons.image, size: 64, color: Colors.grey),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    _post!['title'] ?? 'Untitled',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Author and Meta Info
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.blue[100],
                        child: Text(
                          '${_post!['author']?['firstName']?[0] ?? ''}${_post!['author']?['lastName']?[0] ?? ''}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_post!['author']?['firstName'] ?? ''} ${_post!['author']?['lastName'] ?? ''}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              DateFormat('MMM d, yyyy').format(DateTime.parse(_post!['createdAt'] ?? DateTime.now().toIso8601String())),
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _likePost,
                        icon: Icon(
                          (_post!['likes']?.contains(_post!['author']?['_id']) ?? false) 
                              ? Icons.favorite 
                              : Icons.favorite_border,
                          color: Colors.red,
                        ),
                      ),
                      Text('${_post!['likes']?.length ?? 0}'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tags
                  if (_post!['tags'] != null && (_post!['tags'] as List).isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: (_post!['tags'] as List).map<Widget>((tag) {
                        return Chip(
                          label: Text(tag.toString()),
                          backgroundColor: Colors.blue[50],
                          side: BorderSide(color: Colors.blue[200]!),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 24),

                  // Content
                  Text(
                    _stripHtmlTags(_post!['content'] ?? ''),
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Comments Section
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    'Comments',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Add Comment
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      if (authProvider.isAuthenticated) {
                        return Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _commentController,
                                decoration: const InputDecoration(
                                  hintText: 'Add a comment...',
                                  border: OutlineInputBorder(),
                                ),
                                maxLines: 3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _addComment,
                              child: const Text('Post'),
                            ),
                          ],
                        );
                      } else {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline),
                              const SizedBox(width: 8),
                              const Text('Please login to comment'),
                              const Spacer(),
                              TextButton(
                                onPressed: () => context.go('/login'),
                                child: const Text('Login'),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Comments List
                  if (_post!['comments'] != null && (_post!['comments'] as List).isNotEmpty)
                    ...(_post!['comments'] as List).map<Widget>((comment) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: Colors.grey[300],
                                    child: Text(
                                      '${comment['author']?['firstName']?[0] ?? ''}${comment['author']?['lastName']?[0] ?? ''}',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${comment['author']?['firstName'] ?? ''} ${comment['author']?['lastName'] ?? ''}',
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  const Spacer(),
                                  Text(
                                    DateFormat('MMM d, yyyy').format(DateTime.parse(comment['createdAt'] ?? DateTime.now().toIso8601String())),
                                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(comment['content'] ?? ''),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _stripHtmlTags(String htmlString) {
    if (htmlString.isEmpty) return '';
    
    // Remove HTML tags
    String cleanText = htmlString.replaceAll(RegExp(r'<[^>]*>'), '');
    
    // Decode HTML entities
    cleanText = cleanText
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ');
    
    // Remove extra whitespace
    cleanText = cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();
    
    return cleanText;
  }
}
