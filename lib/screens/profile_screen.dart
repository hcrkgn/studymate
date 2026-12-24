import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/group_service.dart';
import '../utils/validators.dart';

class ProfileScreen extends StatelessWidget {
  final AuthService authService;
  final GroupService groupService;

  const ProfileScreen({
    super.key,
    required this.authService,
    required this.groupService,
  });

  Future<void> _editProfile(BuildContext context) async {
    final user = authService.currentUser;
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user.name);
    final deptCtrl = TextEditingController(text: user.department);

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: Validators.name,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: deptCtrl,
                decoration: const InputDecoration(labelText: 'Department'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (shouldSave == true && context.mounted) {
      try {
        await authService.updateProfile(
          name: nameCtrl.text,
          department: deptCtrl.text,
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated.')),
          );
        }
      } on ApiException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: AppTheme.errorColor),
          );
        }
      }
    }

    nameCtrl.dispose();
    deptCtrl.dispose();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of StudyMate?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.errorColor),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      groupService.clear();
      await authService.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListenableBuilder(
        listenable: Listenable.merge([authService, groupService]),
        builder: (context, _) {
          final user = authService.currentUser;
          if (user == null) {
            return const SizedBox.shrink();
          }

          final joinedCount = groupService.joinedGroups.length;
          final createdCount = groupService.createdGroups.length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: AppTheme.primaryColor,
                              child: Text(
                                user.initials,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              user.name,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.email,
                              style: const TextStyle(color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              children: [
                                Chip(
                                  label: Text(user.department),
                                  avatar: const Icon(Icons.school_outlined, size: 16),
                                ),
                                Chip(
                                  label: Text(user.role.toUpperCase()),
                                  avatar: const Icon(Icons.shield_outlined, size: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    label: 'Joined Groups',
                                    value: joinedCount.toString(),
                                    icon: Icons.groups_outlined,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatCard(
                                    label: 'Created by Me',
                                    value: createdCount.toString(),
                                    icon: Icons.star_outline_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.edit_outlined,
                              color: AppTheme.primaryColor,
                            ),
                            title: const Text('Edit Profile'),
                            subtitle: const Text('Update your name and department'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _editProfile(context),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.logout_rounded,
                              color: AppTheme.errorColor,
                            ),
                            title: const Text(
                              'Sign Out',
                              style: TextStyle(color: AppTheme.errorColor),
                            ),
                            onTap: () => _confirmLogout(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryColor),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
