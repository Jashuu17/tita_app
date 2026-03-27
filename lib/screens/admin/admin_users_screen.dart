// lib/screens/admin/admin_users_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/app_theme.dart';
import '../../constants/app_constants.dart';
import '../../services/user_service.dart';
import '../../widgets/app_widgets.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<UserModel> _users   = [];
  bool            _loading = true;
  String          _filter  = 'All';
  String          _myEmail = '';
  String?         _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });

    final prefs = await SharedPreferences.getInstance();
    _myEmail = prefs.getString(AppConstants.userEmailKey) ?? '';

    final result = await UserService.getUsers();
    if (!mounted) return;

    if (result.success) {
      setState(() { _users = result.data ?? []; _loading = false; });
    } else {
      setState(() { _error = result.error; _loading = false; });
    }
  }

  Future<void> _deleteUser(UserModel user) async {
    if (user.email == _myEmail) {
      showAppSnackbar(context, "You can't delete your own account", isError: true);
      return;
    }
    final confirm = await showConfirmDialog(
      context,
      title: 'Delete User',
      message: 'Remove ${user.email} permanently?',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirm != true) return;

    final result = await UserService.deleteUser(user.id);
    if (!mounted) return;
    if (result.success) {
      showAppSnackbar(context, 'User deleted', isSuccess: true);
      setState(() => _users.removeWhere((u) => u.id == user.id));
    } else {
      showAppSnackbar(context, result.error ?? 'Failed to delete', isError: true);
    }
  }

  List<UserModel> get _filtered {
    if (_filter == 'All') return _users;
    return _users.where((u) => u.role == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _load,
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                    color: AppTheme.lightGray,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.refresh, color: AppTheme.black, size: 18),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const LoadingState()
          : _error != null
              ? EmptyState(
                  icon: Icons.error_outline,
                  title: 'Could Not Load Users',
                  subtitle: _error!,
                  action: PrimaryButton(
                      label: 'Retry', onPressed: _load, width: 120),
                )
              : Column(children: [
                  // Filter chips
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: Row(children: [
                      _FilterChip(
                        label: 'All',
                        count: _users.length,
                        selected: _filter == 'All',
                        onTap: () => setState(() => _filter = 'All'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Admin',
                        count: _users.where((u) => u.isAdmin).length,
                        selected: _filter == 'Admin',
                        onTap: () => setState(() => _filter = 'Admin'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'User',
                        count: _users.where((u) => !u.isAdmin).length,
                        selected: _filter == 'User',
                        onTap: () => setState(() => _filter = 'User'),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _filtered.isEmpty
                        ? EmptyState(
                            icon: Icons.people_outline,
                            title: _users.isEmpty
                                ? 'No Users Yet'
                                : 'No ${_filter}s Found',
                            subtitle: _users.isEmpty
                                ? 'Users appear here once they register'
                                : 'No users with role "$_filter"',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                            itemCount: _filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final user = _filtered[i];
                              return _UserCard(
                                user:     user,
                                isMe:     user.email == _myEmail,
                                onDelete: () => _deleteUser(user),
                              ).animate(delay: (i * 50).ms)
                                  .fadeIn(duration: 300.ms);
                            },
                          ),
                  ),
                ]),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label, required this.count,
    required this.selected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.black : AppTheme.lightGray,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('$count',
              style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700,
                color: selected ? AppTheme.white : AppTheme.black,
              )),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500,
                color: selected ? Colors.white70 : AppTheme.darkGray,
              )),
        ]),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  final bool isMe;
  final VoidCallback onDelete;
  const _UserCard({
    required this.user, required this.isMe, required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        AppAvatar(name: user.displayName, size: 42),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Flexible(
                child: Text(user.displayName,
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis),
              ),
              if (isMe) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: AppTheme.lightGray,
                      borderRadius: BorderRadius.circular(4)),
                  child: const Text('You',
                      style: TextStyle(fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkGray)),
                ),
              ],
            ]),
            const SizedBox(height: 2),
            Text(user.email,
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis),
          ],
        )),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: user.isAdmin ? AppTheme.black : AppTheme.lightGray,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(user.role,
              style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600,
                color: user.isAdmin ? AppTheme.white : AppTheme.darkGray,
              )),
        ),
        if (!isMe) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.delete_outline,
                size: 18, color: AppTheme.mediumGray),
          ),
        ],
      ]),
    );
  }
}
