import 'package:bakery_mobile/src/features/admin/content/blog/data/datasources/blog_admin_api_service.dart';
import 'package:bakery_mobile/src/features/admin/content/blog/data/dtos/blog_admin_dto.dart';

class BlogAdminRepository {
  const BlogAdminRepository(this._service);

  final BlogAdminApiService _service;

  Future<BlogPostPage> getPosts({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    // ApiClient already unwraps `{success, data}` — the payload here is
    // `{posts, pagination}`.
    final data = await _service.getPosts(
      page: page,
      limit: limit,
      search: search,
    );
    return BlogPostListDto.fromJson(data);
  }

  Future<void> createPost(Map<String, dynamic> body) =>
      _service.createPost(body);

  Future<void> updatePostStatus(String id, String status) =>
      _service.updatePostStatus(id, status);

  Future<void> deletePost(String id) => _service.deletePost(id);
}
