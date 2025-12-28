import 'package:flutter/material.dart';
import '../state/lumo_state.dart';
import '../services/ai_studio_interface.dart';

class FeedItem {
  final String id;
  final String userId;
  final String username;
  final String? userAvatar;
  final String? contentUrl;
  final String? localPath;
  final String caption;
  final AIContentType type;
  final DateTime createdAt;
  int likes;
  int comments;
  bool isLiked;

  FeedItem({
    required this.id,
    required this.userId,
    required this.username,
    this.userAvatar,
    this.contentUrl,
    this.localPath,
    required this.caption,
    required this.type,
    required this.createdAt,
    this.likes = 0,
    this.comments = 0,
    this.isLiked = false,
  });
}

class FeedProvider extends ChangeNotifier {
  final List<FeedItem> _items = [];
  LumoState<List<FeedItem>> _state = LumoState.initial();

  LumoState<List<FeedItem>> get state => _state;
  List<FeedItem> get items => _items;

  FeedProvider() {
    _loadInitialFeed();
  }

  void _loadInitialFeed() {
    _state = LumoState.loading();
    // In a real app, this would fetch from Appwrite
    // For now, let's add some mock data
    _items.addAll([
      FeedItem(
        id: '1',
        userId: 'u1',
        username: 'ai_artist',
        caption: 'Created this beautiful sunset with Lumo Vision 🌅 #AIArt',
        contentUrl: 'https://picsum.photos/800/1200?random=1',
        type: AIContentType.image,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        likes: 124,
        comments: 23,
      ),
      FeedItem(
        id: '2',
        userId: 'u2',
        username: 'lumo_fan',
        caption: 'My First AI generated loop! 🌀 #LumoMotion',
        contentUrl: 'https://picsum.photos/800/1200?random=2',
        type: AIContentType.video,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        likes: 89,
        comments: 12,
      ),
    ]);
    _state = LumoState.success(_items);
    notifyListeners();
  }

  void shareToFeed(FeedItem item) {
    _items.insert(0, item);
    notifyListeners();
  }

  void toggleLike(String itemId) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      _items[index].isLiked = !_items[index].isLiked;
      _items[index].likes += _items[index].isLiked ? 1 : -1;
      notifyListeners();
    }
  }
}
