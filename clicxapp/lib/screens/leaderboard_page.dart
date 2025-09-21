import 'package:flutter/material.dart';
import '../theme/theme_provider.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';
  List<Map<String, dynamic>> _searchResults = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _isSearching = _searchQuery.isNotEmpty;
      if (_isSearching) {
        _performSearch(_searchQuery);
      } else {
        _searchResults.clear();
      }
    });
  }

  void _performSearch(String query) {
    // Simulate search results for accounts and posts with hashtags
    _searchResults.clear();

    // Mock data for demonstration
    final mockUsers = [
      {
        'type': 'user',
        'username': 'photographer_pro',
        'followers': '12.5K',
        'posts': 156,
        'hashtags': ['#photography', '#nature', '#landscape'],
      },
      {
        'type': 'user',
        'username': 'travel_lover',
        'followers': '8.2K',
        'posts': 89,
        'hashtags': ['#travel', '#adventure', '#wanderlust'],
      },
      {
        'type': 'user',
        'username': 'food_blogger',
        'followers': '15.1K',
        'posts': 234,
        'hashtags': ['#food', '#cooking', '#recipe'],
      },
      {
        'type': 'user',
        'username': 'fitness_guru',
        'followers': '20.3K',
        'posts': 178,
        'hashtags': ['#fitness', '#workout', '#health'],
      },
      {
        'type': 'user',
        'username': 'art_creator',
        'followers': '6.7K',
        'posts': 92,
        'hashtags': ['#art', '#digital', '#creative'],
      },
    ];

    final mockPosts = [
      {
        'type': 'post',
        'username': 'photographer_pro',
        'caption': 'Amazing sunset at the beach',
        'likes': 1250,
        'hashtags': ['#sunset', '#beach', '#photography'],
      },
      {
        'type': 'post',
        'username': 'travel_lover',
        'caption': 'Exploring hidden gems in the mountains',
        'likes': 890,
        'hashtags': ['#mountains', '#travel', '#adventure'],
      },
      {
        'type': 'post',
        'username': 'food_blogger',
        'caption': 'Homemade pasta recipe',
        'likes': 2100,
        'hashtags': ['#pasta', '#homemade', '#food'],
      },
      {
        'type': 'post',
        'username': 'fitness_guru',
        'caption': 'Morning workout routine',
        'likes': 1560,
        'hashtags': ['#morning', '#workout', '#fitness'],
      },
      {
        'type': 'post',
        'username': 'art_creator',
        'caption': 'Digital art masterpiece',
        'likes': 780,
        'hashtags': ['#digital', '#art', '#creative'],
      },
    ];

    final allItems = [...mockUsers, ...mockPosts];

    // Filter based on search query
    for (var item in allItems) {
      bool matches = false;

      // Check username
      if (item['username'].toString().toLowerCase().contains(
        query.toLowerCase(),
      )) {
        matches = true;
      }

      // Check hashtags
      if (item['hashtags'] != null) {
        final hashtags = item['hashtags'] as List<String>;
        for (String hashtag in hashtags) {
          if (hashtag.toLowerCase().contains(query.toLowerCase())) {
            matches = true;
            break;
          }
        }
      }

      // Check caption for posts
      if (item['type'] == 'post' && item['caption'] != null) {
        if (item['caption'].toString().toLowerCase().contains(
          query.toLowerCase(),
        )) {
          matches = true;
        }
      }

      if (matches) {
        _searchResults.add(item);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Leaderboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: _isSearching
            ? null
            : TabBar(
                controller: _tabController,
                indicatorColor: Theme.of(context).colorScheme.primary,
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: Theme.of(
                  context,
                ).textTheme.bodyMedium?.color,
                tabs: const [
                  Tab(text: 'Today'),
                  Tab(text: 'This Week'),
                  Tab(text: 'All Time'),
                ],
              ),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search users, posts, or hashtags...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _isSearching
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  hintStyle: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ),
            ),
          ),

          // Content Area
          Expanded(
            child: _isSearching
                ? _buildSearchResults()
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildLeaderboardList('today'),
                      _buildLeaderboardList('week'),
                      _buildLeaderboardList('alltime'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty && _searchQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No results found for "$_searchQuery"',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try searching for users, posts, or hashtags',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Search for users and posts',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Use hashtags like #photography, #travel, etc.',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final item = _searchResults[index];
        if (item['type'] == 'user') {
          return _buildUserSearchResult(item);
        } else {
          return _buildPostSearchResult(item);
        }
      },
    );
  }

  Widget _buildUserSearchResult(Map<String, dynamic> user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: ThemeProvider.blueGradient,
          ),
          padding: const EdgeInsets.all(2),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            child: CircleAvatar(
              backgroundColor: Colors.grey[300],
              child: Text(
                user['username'].toString().substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              '@${user['username']}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'USER',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${user['followers']} followers • ${user['posts']} posts',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: (user['hashtags'] as List<String>).take(3).map((
                hashtag,
              ) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    hashtag,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Viewing @${user['username']} profile')),
          );
        },
      ),
    );
  }

  Widget _buildPostSearchResult(Map<String, dynamic> post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Post header
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: ThemeProvider.blueGradient,
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).scaffoldBackgroundColor,
                    ),
                    child: CircleAvatar(
                      backgroundColor: Colors.grey[300],
                      child: Text(
                        post['username']
                            .toString()
                            .substring(0, 1)
                            .toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '@${post['username']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'POST',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '2 hours ago',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite, color: Colors.red, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${post['likes']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Post content
            Text(
              post['caption'].toString(),
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 12),

            // Hashtags
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: (post['hashtags'] as List<String>).map((hashtag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    hashtag,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardList(String period) {
    return RefreshIndicator(
      onRefresh: () async {
        // TODO: Implement refresh functionality
        await Future.delayed(const Duration(seconds: 1));
      },
      child: CustomScrollView(
        slivers: [
          // Top 3 podium
          SliverToBoxAdapter(
            child: Container(
              height: 250,
              padding: const EdgeInsets.all(20),
              child: _buildPodium(period),
            ),
          ),
          // Rest of the leaderboard
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildLeaderboardItem(index + 4, period),
              childCount: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium(String period) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // 2nd place
        _buildPodiumItem(2, period, 120, Colors.grey[400]!),
        const SizedBox(width: 10),
        // 1st place
        _buildPodiumItem(1, period, 150, Colors.amber),
        const SizedBox(width: 10),
        // 3rd place
        _buildPodiumItem(3, period, 100, Colors.brown[400]!),
      ],
    );
  }

  Widget _buildPodiumItem(
    int position,
    String period,
    double height,
    Color color,
  ) {
    final likes = _getLikesForPosition(position, period);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Crown for 1st place
        if (position == 1)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: const Icon(
              Icons.emoji_events,
              color: Colors.amber,
              size: 30,
            ),
          ),
        // Profile picture
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: position == 1 ? ThemeProvider.blueGradient : null,
            border: position != 1 ? Border.all(color: color, width: 3) : null,
          ),
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            child: CircleAvatar(
              backgroundColor: Colors.grey[300],
              child: Text(
                'U$position',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Username
        Text(
          'user$position',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
        // Likes count
        Text(
          '$likes ❤️',
          style: TextStyle(
            fontSize: 10,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        const SizedBox(height: 8),
        // Podium base - Make this flexible
        Flexible(
          child: Container(
            width: 80,
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color, color.withOpacity(0.7)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Center(
              child: Text(
                '$position',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardItem(int position, String period) {
    final likes = _getLikesForPosition(position, period);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              child: Text(
                '$position',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: position <= 10
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).textTheme.bodyMedium?.color,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: position <= 10 ? ThemeProvider.blueGradient : null,
                border: position > 10
                    ? Border.all(color: Colors.grey, width: 1)
                    : null,
              ),
              padding: const EdgeInsets.all(2),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
                child: CircleAvatar(
                  backgroundColor: Colors.grey[300],
                  radius: 18,
                  child: Text(
                    'U$position',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        title: Text(
          'user$position',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${_getPostsCount(position)} posts',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.favorite, color: Colors.red, size: 16),
                const SizedBox(width: 4),
                Text(
                  '$likes',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            Text(
              _getTrendText(position),
              style: TextStyle(
                fontSize: 12,
                color: _getTrendColor(position),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        onTap: () {
          // TODO: Navigate to user profile
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Viewing user$position profile')),
          );
        },
      ),
    );
  }

  int _getLikesForPosition(int position, String period) {
    switch (period) {
      case 'today':
        return (25 - position) * 10;
      case 'week':
        return (25 - position) * 50;
      case 'alltime':
        return (25 - position) * 200;
      default:
        return 0;
    }
  }

  int _getPostsCount(int position) {
    return (25 - position) + 5;
  }

  String _getTrendText(int position) {
    if (position <= 5) return '↗️ +${position * 2}';
    if (position <= 15) return '→ 0';
    return '↘️ -${(position - 15)}';
  }

  Color _getTrendColor(int position) {
    if (position <= 5) return Colors.green;
    if (position <= 15) return Colors.orange;
    return Colors.red;
  }
}
