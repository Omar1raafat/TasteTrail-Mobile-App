import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/post_model.dart';

import '../../../viewmodels/profile_viewmodel.dart';

import 'favorites.dart';
import '../Posting/post_details.dart';

class UserProfileScreen extends StatelessWidget {
  final String userId;

  const UserProfileScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel(),
      child: _UserProfileContent(userId: userId),
    );
  }
}

class _UserProfileContent extends StatefulWidget {
  final String userId;

  const _UserProfileContent({required this.userId});

  @override
  State<_UserProfileContent> createState() => _UserProfileContentState();
}

class _UserProfileContentState extends State<_UserProfileContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<ProfileViewModel>();
      viewModel.loadUserProfile(widget.userId);
      viewModel.loadUserFavorites(widget.userId);
      viewModel.checkIsFollowing(widget.userId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<ProfileViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF6B35)),
            );
          }

          if (viewModel.currentUser == null) {
            return Center(
              child: Text(
                'User not found',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            );
          }

          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: _buildProfileHeader(viewModel, theme),
                ),
                SliverPersistentHeader(
                  delegate: _SliverAppBarDelegate(
                    TabBar(
                      controller: _tabController,
                      labelColor: theme.primaryColor,
                      unselectedLabelColor: theme.disabledColor,
                      indicatorColor: theme.primaryColor,
                      tabs: const [
                        Tab(text: 'Posts'),
                        Tab(text: 'Favorites'),
                      ],
                    ),
                    theme,
                  ),
                  pinned: true,
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildPostsGrid(viewModel.userPosts, theme),
                FavoritesTab(userId: viewModel.currentUser!.id),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(ProfileViewModel viewModel, ThemeData theme) {
    final user = viewModel.currentUser!;
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: theme.brightness == Brightness.dark
                ? Colors.grey[800]
                : Colors.grey[200],
            backgroundImage: user.profileImageUrl.isNotEmpty
                ? NetworkImage(user.profileImageUrl)
                : null,
            child: user.profileImageUrl.isEmpty
                ? Text(
                    user.username[0].toUpperCase(),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black87,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            user.username,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (user.bio.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              user.bio,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.hintColor,
              ),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatColumn('Posts', user.reviewsCount.toString(), theme),
              _buildStatColumn(
                'Followers',
                user.followersCount.toString(),
                theme,
              ),
              _buildStatColumn(
                'Following',
                user.followingCount.toString(),
                theme,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildFollowButton(viewModel, theme),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String count, ThemeData theme) {
    return Column(
      children: [
        Text(
          count,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
        ),
      ],
    );
  }

  Widget _buildFollowButton(ProfileViewModel viewModel, ThemeData theme) {
    // Hide button if viewing own profile
    if (viewModel.currentUser?.id == widget.userId) {
      // Logic to hide if current user
    }

    return FutureBuilder<String?>(
      future: Future.value(null),
      initialData: null,
      builder: (context, snapshot) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => viewModel.toggleFollow(widget.userId),
            style: ElevatedButton.styleFrom(
              backgroundColor: viewModel.isFollowing
                  ? theme.disabledColor
                  : theme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(viewModel.isFollowing ? 'Unfollow' : 'Follow'),
          ),
        );
      },
    );
  }

  Widget _buildPostsGrid(List<Post> posts, ThemeData theme) {
    if (posts.isEmpty) {
      return Center(
        child: Text(
          'No posts yet',
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.hintColor),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PostDetailsScreen(post: post),
              ),
            );
          },
          child: Container(
            color: theme.brightness == Brightness.dark
                ? Colors.grey[800]
                : Colors.grey[200],
            child: post.imageUrl != null
                ? Image.network(post.imageUrl!, fit: BoxFit.cover)
                : Center(
                    child: Icon(Icons.restaurant, color: theme.iconTheme.color),
                  ),
          ),
        );
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  final ThemeData theme;

  _SliverAppBarDelegate(this._tabBar, this.theme);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;
  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: theme.scaffoldBackgroundColor, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}
