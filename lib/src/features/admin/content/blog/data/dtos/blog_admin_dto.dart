import 'package:bakery_mobile/src/features/admin/content/blog/domain/models/blog_models.dart';

/// Parses the `{posts, pagination}` list envelope.
class BlogPostListDto {
  const BlogPostListDto._();

  static BlogPostPage fromJson(Map<String, dynamic> data) {
    final rows = data['posts'];
    final pagination = data['pagination'];
    return BlogPostPage(
      items: rows is List<dynamic>
          ? [
              for (final row in rows)
                if (row is Map<String, dynamic>)
                  BlogPost(
                    id: (row['id'] ?? '').toString(),
                    title: (row['title'] ?? '').toString(),
                    slug: (row['slug'] ?? '').toString(),
                    excerpt: row['excerpt']?.toString(),
                    status: (row['status'] ?? 'DRAFT').toString(),
                    coverUrl: row['coverUrl']?.toString(),
                    createdAt:
                        DateTime.tryParse('${row['createdAt'] ?? ''}') ??
                        DateTime.now(),
                  ),
            ]
          : const [],
      total: pagination is Map<String, dynamic> && pagination['total'] is num
          ? (pagination['total'] as num).toInt()
          : 0,
      totalPages:
          pagination is Map<String, dynamic> && pagination['totalPages'] is num
          ? (pagination['totalPages'] as num).toInt()
          : 1,
    );
  }
}

class BlogPostPage {
  const BlogPostPage({
    required this.items,
    required this.total,
    required this.totalPages,
  });

  final List<BlogPost> items;
  final int total;
  final int totalPages;
}
