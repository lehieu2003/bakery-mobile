import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bakery_mobile/src/core/config/app_config.dart';
import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/shared/widgets/skeleton_blog_detail_widget.dart';
import 'package:bakery_mobile/src/features/blog/domain/models/blog.dart';
import 'package:bakery_mobile/src/shared/utils/error_message.dart';
import 'package:bakery_mobile/src/features/blog/presentation/widgets/blog_post_content.dart';

/// Related posts displayed under an article.
const int _relatedPostsShown = 3;

/// Posts fetched for the "related" strip (the current post is filtered out
/// afterwards, so up to 3 remain).
const int _relatedPostsLimit = 4;

class BlogDetailScreen extends ConsumerStatefulWidget {
  const BlogDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<BlogDetailScreen> createState() => _BlogDetailScreenState();
}

class _BlogDetailScreenState extends ConsumerState<BlogDetailScreen> {
  BlogPost? _post;
  List<BlogPost> _relatedPosts = const [];
  bool _isLoading = true;
  bool _isLoadingRelated = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(blogRepositoryProvider);
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final post = await repo.getPostBySlug(widget.slug);
      if (!mounted) return;
      setState(() => _post = post);
      _loadRelatedPosts(post);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = userErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadRelatedPosts(BlogPost post) async {
    if (!mounted) return;
    setState(() => _isLoadingRelated = true);

    try {
      final result = await ref
          .read(blogRepositoryProvider)
          .getPosts(
            limit: _relatedPostsLimit,
            categorySlug: post.category?.slug,
          );
      if (!mounted) return;
      var posts = result.posts.where((item) => item.slug != post.slug).toList();

      if (posts.isEmpty) {
        final fallback = await ref
            .read(blogRepositoryProvider)
            .getPosts(limit: _relatedPostsLimit);
        posts = fallback.posts
            .where((item) => item.slug != post.slug)
            .take(_relatedPostsShown)
            .toList();
      }

      setState(() => _relatedPosts = posts.take(_relatedPostsShown).toList());
    } catch (_) {
      if (!mounted) return;
      setState(() => _relatedPosts = const []);
    } finally {
      if (mounted) setState(() => _isLoadingRelated = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;

    return Scaffold(
      backgroundColor: AppTheme.canvasCream,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTheme.canvasCream,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Quay lại',
            ),
            actions: [
              if (post != null)
                IconButton(
                  onPressed: () => _sharePost(post),
                  icon: const Icon(Icons.ios_share_rounded),
                  tooltip: 'Chia sẻ',
                ),
            ],
          ),
          if (_isLoading)
            const SliverToBoxAdapter(child: SkeletonBlogDetailWidget())
          else if (_error != null || post == null)
            SliverFillRemaining(
              child: Center(child: Text(_error ?? 'Không tìm thấy bài viết')),
            )
          else
            SliverToBoxAdapter(
              child: BlogPostContent(
                post: post,
                relatedPosts: _relatedPosts,
                isLoadingRelated: _isLoadingRelated,
                onShare: () => _sharePost(post),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _sharePost(BlogPost post) async {
    final url = _postUrl(post);
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Đã sao chép liên kết bài viết'),
        action: SnackBarAction(
          label: 'Mở',
          onPressed: () {
            final uri = Uri.tryParse(url);
            if (uri != null) {
              launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
        ),
      ),
    );
  }

  String _postUrl(BlogPost post) {
    final base = const AppConfig().baseUrl;
    final uri = Uri.tryParse(base);
    if (uri == null) return '/blog/${post.slug}';
    return uri.replace(path: '/blog/${post.slug}', query: null).toString();
  }
}
