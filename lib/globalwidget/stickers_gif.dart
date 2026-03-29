// pubspec.yaml dependencies to add:
// dependencies:
//   http: ^1.1.0
//   cached_network_image: ^3.3.0

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';

// Models
class GifModel {
  final String id;
  final String url;
  final String previewUrl;
  final String title;

  GifModel({
    required this.id,
    required this.url,
    required this.previewUrl,
    required this.title,
  });

  factory GifModel.fromTenor(Map<String, dynamic> json) {
    final media = json['media_formats'];
    return GifModel(
      id: json['id'],
      url: media['gif']['url'],
      previewUrl: media['tinygif']['url'],
      title: json['content_description'] ?? '',
    );
  }
}

class StickerModel {
  final String id;
  final String url;
  final String title;
  final String category;

  StickerModel({
    required this.id,
    required this.url,
    required this.title,
    required this.category,
  });
}

// Services
class GifService {
  static const String googleApiKey = 'AIzaSyClllIh9hkvXyPR_VV6wRwifyKFlA_ClJM'; // Your Google API key
  static const String baseUrl = 'https://tenor.googleapis.com/v2';

  static Future<List<GifModel>> searchGifs(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search?q=$query&key=$googleApiKey&limit=20&media_filter=gif'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;
        return results.map((gif) => GifModel.fromTenor(gif)).toList();
      } else {
        print('Error: ${response.statusCode} - ${response.body}');
        return _getFallbackGifs(query);
      }
    } catch (e) {
      print('Error searching GIFs: $e');
      return _getFallbackGifs(query);
    }
  }

  static Future<List<GifModel>> getTrendingGifs() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/trending?key=$googleApiKey&limit=20&media_filter=gif'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;
        return results.map((gif) => GifModel.fromTenor(gif)).toList();
      } else {
        print('Error: ${response.statusCode} - ${response.body}');
        return _getFallbackGifs('trending');
      }
    } catch (e) {
      print('Error getting trending GIFs: $e');
      return _getFallbackGifs('trending');
    }
  }

  // Fallback data when API fails
  static List<GifModel> _getFallbackGifs(String query) {
    return [
      GifModel(
        id: '1',
        url: 'https://media.tenor.com/So8F0UmKLJUAAAAM/happy-smile.gif',
        previewUrl: 'https://media.tenor.com/So8F0UmKLJUAAAAd/happy-smile.gif',
        title: 'Happy Smile',
      ),
      GifModel(
        id: '2',
        url: 'https://media.tenor.com/gUiu1zyxfzYAAAAj/bear-kiss-heart.gif',
        previewUrl: 'https://media.tenor.com/gUiu1zyxfzYAAAAd/bear-kiss-heart.gif',
        title: 'Love Heart',
      ),
      GifModel(
        id: '3',
        url: 'https://media.tenor.com/wpFyRf9b4nYAAAAj/excited-yes.gif',
        previewUrl: 'https://media.tenor.com/wpFyRf9b4nYAAAAd/excited-yes.gif',
        title: 'Excited Yes',
      ),
      GifModel(
        id: '4',
        url: 'https://media.tenor.com/2uyENRmiUt0AAAAJ/update-loading.gif',
        previewUrl: 'https://media.tenor.com/2uyENRmiUt0AAAAd/update-loading.gif',
        title: 'Loading',
      ),
      GifModel(
        id: '5',
        url: 'https://media.tenor.com/ByvVllB_MncAAAAj/celebration-party.gif',
        previewUrl: 'https://media.tenor.com/ByvVllB_MncAAAAd/celebration-party.gif',
        title: 'Party Time',
      ),
    ].where((gif) =>
    query.toLowerCase() == 'trending' ||
        gif.title.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
}

class StickerService {
  static List<StickerModel> getDemoStickers() {
    return [
      StickerModel(
        id: '1',
        url: 'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/svg/1f60d.svg',
        title: 'Heart Eyes',
        category: 'love',
      ),
      StickerModel(
        id: '2',
        url: 'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/svg/1f973.svg',
        title: 'Party',
        category: 'celebration',
      ),
      StickerModel(
        id: '3',
        url: 'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/svg/1f618.svg',
        title: 'Kiss',
        category: 'love',
      ),
      StickerModel(
        id: '4',
        url: 'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/svg/1f622.svg',
        title: 'Crying',
        category: 'sad',
      ),
      StickerModel(
        id: '5',
        url: 'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/svg/1f525.svg',
        title: 'Fire',
        category: 'trending',
      ),
      StickerModel(
        id: '6',
        url: 'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/svg/2764.svg',
        title: 'Red Heart',
        category: 'love',
      ),
    ];
  }

  static List<StickerModel> searchStickers(String query) {
    final stickers = getDemoStickers();
    if (query.isEmpty) return stickers;

    return stickers.where((sticker) =>
    sticker.title.toLowerCase().contains(query.toLowerCase()) ||
        sticker.category.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  static List<StickerModel> getStickersByCategory(String category) {
    return getDemoStickers().where((sticker) =>
    sticker.category == category
    ).toList();
  }

  static List<String> getCategories() {
    return ['trending', 'love', 'celebration', 'sad', 'funny'];
  }
}

// Main Picker Dialog
class GifStickerPickerDialog extends StatefulWidget {
  const GifStickerPickerDialog({Key? key}) : super(key: key);

  @override
  _GifStickerPickerDialogState createState() => _GifStickerPickerDialogState();
}

class _GifStickerPickerDialogState extends State<GifStickerPickerDialog>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.7,
        width: MediaQuery.of(context).size.width * 0.9,
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'GIFs & Stickers',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            // Search Bar
            Container(
              padding: EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search GIFs and stickers...',
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.blue, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                ),
                onChanged: (value) {
                  setState(() {}); // Trigger rebuild for search
                },
              ),
            ),

            // Tab Bar
            Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorColor: Colors.blue,
                labelColor: Colors.blue,
                unselectedLabelColor: Colors.grey[600],
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.gif_box, size: 20),
                        SizedBox(width: 8),
                        Text('GIFs'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.emoji_emotions_outlined, size: 20),
                        SizedBox(width: 8),
                        Text('Stickers'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  GifTab(searchQuery: _searchController.text),
                  StickerTab(searchQuery: _searchController.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// GIF Tab
class GifTab extends StatefulWidget {
  final String searchQuery;

  const GifTab({Key? key, required this.searchQuery}) : super(key: key);

  @override
  _GifTabState createState() => _GifTabState();
}

class _GifTabState extends State<GifTab> {
  List<GifModel> gifs = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadGifs();
  }

  @override
  void didUpdateWidget(GifTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery) {
      _loadGifs();
    }
  }

  void _loadGifs() async {
    setState(() {
      isLoading = true;
    });

    try {
      List<GifModel> loadedGifs;
      if (widget.searchQuery.isEmpty) {
        loadedGifs = await GifService.getTrendingGifs();
      } else {
        loadedGifs = await GifService.searchGifs(widget.searchQuery);
      }

      setState(() {
        gifs = loadedGifs;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (gifs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.gif_box_outlined, size: 64, color: Colors.grey[400]),
            SizedBox(height: 16),
            Text(
              widget.searchQuery.isEmpty
                  ? 'No trending GIFs available'
                  : 'No GIFs found for "${widget.searchQuery}"',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (widget.searchQuery.isEmpty)
          Container(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.trending_up, color: Colors.orange, size: 20),
                SizedBox(width: 8),
                Text(
                  'Trending GIFs',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: gifs.length,
            itemBuilder: (context, index) {
              final gif = gifs[index];
              return GestureDetector(
                onTap: () => Navigator.pop(context, {'type': 'gif', 'data': gif}),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: gif.previewUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.grey[200],
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[200],
                            child: Icon(
                              Icons.gif_box,
                              size: 48,
                              color: Colors.grey[400],
                            ),
                          ),
                        ),
                        if (gif.title.isNotEmpty)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.7),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: Text(
                                gif.title,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// Sticker Tab
class StickerTab extends StatefulWidget {
  final String searchQuery;

  const StickerTab({Key? key, required this.searchQuery}) : super(key: key);

  @override
  _StickerTabState createState() => _StickerTabState();
}

class _StickerTabState extends State<StickerTab> {
  List<StickerModel> stickers = [];
  String selectedCategory = 'trending';

  @override
  void initState() {
    super.initState();
    _loadStickers();
  }

  @override
  void didUpdateWidget(StickerTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery) {
      _loadStickers();
    }
  }

  void _loadStickers() {
    setState(() {
      if (widget.searchQuery.isEmpty) {
        stickers = StickerService.getStickersByCategory(selectedCategory);
      } else {
        stickers = StickerService.searchStickers(widget.searchQuery);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Category tabs (only show when not searching)
        if (widget.searchQuery.isEmpty)
          Container(
            height: 50,
            padding: EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: StickerService.getCategories().length,
              itemBuilder: (context, index) {
                final category = StickerService.getCategories()[index];
                final isSelected = category == selectedCategory;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategory = category;
                      _loadStickers();
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: 12),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue : Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category.toUpperCase(),
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey[700],
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

        // Stickers Grid
        Expanded(
          child: stickers.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_emotions_outlined,
                    size: 64, color: Colors.grey[400]),
                SizedBox(height: 16),
                Text(
                  widget.searchQuery.isEmpty
                      ? 'No stickers in this category'
                      : 'No stickers found for "${widget.searchQuery}"',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          )
              : GridView.builder(
            padding: EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: stickers.length,
            itemBuilder: (context, index) {
              final sticker = stickers[index];
              return GestureDetector(
                onTap: () => Navigator.pop(context, {
                  'type': 'sticker',
                  'data': sticker
                }),
                child: Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Center(
                    // For demo, showing emoji-style stickers
                    child: Text(
                      _getEmojiForSticker(sticker.category),
                      style: TextStyle(fontSize: 32),
                    ),
                    // In real app, use:
                    // child: CachedNetworkImage(
                    //   imageUrl: sticker.url,
                    //   fit: BoxFit.contain,
                    //   placeholder: (context, url) =>
                    //     CircularProgressIndicator(),
                    //   errorWidget: (context, url, error) =>
                    //     Icon(Icons.error),
                    // ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _getEmojiForSticker(String category) {
    switch (category) {
      case 'love': return '❤️';
      case 'celebration': return '🎉';
      case 'sad': return '😢';
      case 'funny': return '😂';
      case 'trending': return '🔥';
      default: return '😊';
    }
  }
}

// Button to open the picker
Widget gifStickerPickerButton({
  required BuildContext context,
  required Function(String type, dynamic data) onSelected,
}) {
  return GestureDetector(
    onTap: () async {
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => GifStickerPickerDialog(),
      );

      if (result != null) {
        onSelected(result['type'], result['data']);
      }
    },
    child: Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.gif_box,
        color: Colors.grey[600],
        size: 24,
      ),
    ),
  );
}