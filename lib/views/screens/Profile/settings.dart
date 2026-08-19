import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../../../viewmodels/theme_viewmodel.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/profile_viewmodel.dart';
import '../../../models/user_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh user data when entering settings
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileViewModel>().loadUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeViewModel = context.watch<ThemeViewModel>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Settings', style: theme.appBarTheme.titleTextStyle),
      ),
      body: Consumer<ProfileViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = viewModel.currentUser;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileSummary(user, theme),
                _buildSectionHeader('Appearance', theme),
                _buildThemeSelector(themeViewModel, theme),
                _buildSectionHeader('Account', theme),
                _buildSettingsItem(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  theme: theme,
                  onTap: () {
                    Navigator.pushNamed(context, '/edit_profile');
                  },
                ),
                // ...
                _buildSettingsItem(
                  icon: Icons.notifications_none,
                  title: 'Notification Settings',
                  theme: theme,
                  onTap: () {},
                ),
                _buildSettingsItem(
                  icon: Icons.location_on_outlined,
                  title: 'Location Preferences',
                  theme: theme,
                  onTap: () {},
                ),
                _buildSectionHeader('Preferences', theme),
                _buildSettingsSwitch(
                  icon: Icons.restaurant_menu,
                  title: 'Dietary Restrictions',
                  value: true,
                  theme: theme,
                ),
                _buildSettingsItem(
                  icon: Icons.attach_money,
                  title: 'Price Range',
                  theme: theme,
                  onTap: () {},
                ),
                _buildSettingsItem(
                  icon: Icons.explore_outlined,
                  title: 'Distance Radius',
                  theme: theme,
                  onTap: () {},
                ),
                _buildSectionHeader('About', theme),
                _buildSettingsItem(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  theme: theme,
                  onTap: () {},
                ),
                _buildSettingsItem(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  theme: theme,
                  onTap: () {},
                ),
                _buildSettingsItem(
                  icon: Icons.star_outline,
                  title: 'Rate TasteTrail',
                  theme: theme,
                  onTap: () {},
                ),
                const SizedBox(height: 24),
                _buildDangerZone(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileSummary(UserModel? user, ThemeData theme) {
    final username = user?.username ?? 'User';
    final profileImageUrl = user?.profileImageUrl ?? '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundImage: profileImageUrl.isNotEmpty
                ? NetworkImage(profileImageUrl)
                : null,
            backgroundColor: const Color(0xFFFF6B35),
            child: profileImageUrl.isEmpty
                ? Text(
                    username.isNotEmpty ? username[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '@$username',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text('View profile', style: theme.textTheme.bodyMedium),
            ],
          ),
          const Spacer(),
          Icon(Icons.chevron_right, color: theme.iconTheme.color),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 24, bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required ThemeData theme,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: theme.iconTheme.color),
      title: Text(title, style: theme.textTheme.bodyLarge),
      trailing: Icon(Icons.chevron_right, color: theme.iconTheme.color),
      onTap: onTap,
    );
  }

  Widget _buildSettingsSwitch({
    required IconData icon,
    required String title,
    required bool value,
    required ThemeData theme,
  }) {
    return ListTile(
      leading: Icon(icon, color: theme.iconTheme.color),
      title: Text(title, style: theme.textTheme.bodyLarge),
      trailing: Switch(
        value: value,
        onChanged: (val) {},
        activeColor: theme.colorScheme.primary,
        activeTrackColor: theme.colorScheme.primary.withOpacity(0.5),
      ),
    );
  }

  Widget _buildDangerZone(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text('Log Out', style: TextStyle(color: Colors.red)),
            onPressed: () async {
              // Sign out from Firebase
              final authViewModel = Provider.of<AuthViewModel>(
                context,
                listen: false,
              );
              await authViewModel.signOut();

              // Navigate to login screen and clear navigation stack
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {},
            child: const Text(
              'Delete Account',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSelector(ThemeViewModel viewModel, ThemeData theme) {
    return Column(
      children: [
        RadioListTile<ThemeMode>(
          title: Text('System Default', style: theme.textTheme.bodyLarge),
          value: ThemeMode.system,
          groupValue: viewModel.themeMode,
          onChanged: (value) => viewModel.setThemeMode(value!),
          activeColor: theme.colorScheme.primary,
        ),
        RadioListTile<ThemeMode>(
          title: Text('Light Mode', style: theme.textTheme.bodyLarge),
          value: ThemeMode.light,
          groupValue: viewModel.themeMode,
          onChanged: (value) => viewModel.setThemeMode(value!),
          activeColor: theme.colorScheme.primary,
        ),
        RadioListTile<ThemeMode>(
          title: Text('Dark Mode', style: theme.textTheme.bodyLarge),
          value: ThemeMode.dark,
          groupValue: viewModel.themeMode,
          onChanged: (value) => viewModel.setThemeMode(value!),
          activeColor: theme.colorScheme.primary,
        ),
      ],
    );
  }
}
