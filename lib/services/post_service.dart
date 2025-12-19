import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post_model.dart';

class PostService {
  static const String _postsKey = 'posts';

  // Lấy tất cả bài viết
  Future<List<Post>> getAllPosts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final postsJson = prefs.getString(_postsKey);
      
      if (postsJson == null) return [];

      final List<dynamic> postsList = json.decode(postsJson);
      final posts = postsList.map((p) => Post.fromJson(p)).toList();
      
      // Sắp xếp theo thời gian tạo mới nhất
      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return posts;
    } catch (e) {
      return [];
    }
  }

  // Tạo bài viết mới
  Future<bool> createPost({
    required String title,
    required String content,
    required String authorEmail,
    required String authorName,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final postsJson = prefs.getString(_postsKey);
      
      List<Post> posts = [];
      if (postsJson != null) {
        final List<dynamic> postsList = json.decode(postsJson);
        posts = postsList.map((p) => Post.fromJson(p)).toList();
      }

      final now = DateTime.now();
      final post = Post(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        content: content,
        authorEmail: authorEmail,
        authorName: authorName,
        createdAt: now,
        updatedAt: now,
      );

      posts.add(post);
      await prefs.setString(_postsKey, json.encode(
        posts.map((p) => p.toJson()).toList(),
      ));
      
      return true;
    } catch (e) {
      return false;
    }
  }

  // Cập nhật bài viết
  Future<bool> updatePost(Post updatedPost) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final postsJson = prefs.getString(_postsKey);
      
      if (postsJson == null) return false;

      final List<dynamic> postsList = json.decode(postsJson);
      List<Post> posts = postsList.map((p) => Post.fromJson(p)).toList();

      final index = posts.indexWhere((p) => p.id == updatedPost.id);
      if (index == -1) return false;

      posts[index] = updatedPost.copyWith(updatedAt: DateTime.now());
      
      await prefs.setString(_postsKey, json.encode(
        posts.map((p) => p.toJson()).toList(),
      ));
      
      return true;
    } catch (e) {
      return false;
    }
  }

  // Xóa bài viết
  Future<bool> deletePost(String postId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final postsJson = prefs.getString(_postsKey);
      
      if (postsJson == null) return false;

      final List<dynamic> postsList = json.decode(postsJson);
      List<Post> posts = postsList.map((p) => Post.fromJson(p)).toList();

      posts.removeWhere((p) => p.id == postId);
      
      await prefs.setString(_postsKey, json.encode(
        posts.map((p) => p.toJson()).toList(),
      ));
      
      return true;
    } catch (e) {
      return false;
    }
  }

  // Lấy bài viết theo ID
  Future<Post?> getPostById(String postId) async {
    try {
      final posts = await getAllPosts();
      return posts.firstWhere((p) => p.id == postId);
    } catch (e) {
      return null;
    }
  }
}

