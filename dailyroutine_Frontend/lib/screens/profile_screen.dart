import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  Map<String, dynamic>? profile;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final data = await ApiService.getProfile();
    setState(() {
      profile   = data;
      isLoading = false;
    });
  }

  Future<void> logout() async {
    await ApiService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Profile",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.danger),
            onPressed: logout,
            tooltip: "Logout",
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : profile == null
          ? const Center(child: Text("Failed to load profile"))
          : RefreshIndicator(
        onRefresh: loadProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [

              // ── Avatar + Name ──────────────────────
              CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  _initials(profile!['name'] ?? ''),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                profile!['name'] ?? 'User',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                profile!['email'] ?? '',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 28),

              // ── Streak Row ─────────────────────────
              Row(
                children: [
                  _streakCard(
                    "🔥",
                    "${profile!['currentStreak'] ?? 0}",
                    "Current Streak",
                    Colors.orange.shade100,
                  ),
                  const SizedBox(width: 12),
                  _streakCard(
                    "🏆",
                    "${profile!['longestStreak'] ?? 0}",
                    "Best Streak",
                    Colors.amber.shade100,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Task Stats ─────────────────────────
              _sectionTitle("Task Overview"),
              const SizedBox(height: 12),

              Row(
                children: [
                  _statCard(
                    Icons.list_alt,
                    "${profile!['totalTasks'] ?? 0}",
                    "Total",
                    Colors.blue.shade50,
                    Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  _statCard(
                    Icons.check_circle,
                    "${profile!['completedTasks'] ?? 0}",
                    "Done",
                    Colors.green.shade50,
                    Colors.green,
                  ),
                  const SizedBox(width: 12),
                  _statCard(
                    Icons.pending_actions,
                    "${profile!['pendingTasks'] ?? 0}",
                    "Pending",
                    Colors.red.shade50,
                    Colors.red,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── Completion Progress ────────────────
              _sectionTitle("Completion Rate"),
              const SizedBox(height: 12),

              _completionProgress(),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Align(
    alignment: Alignment.centerLeft,
    child: Text(title,
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.bold)),
  );

  Widget _streakCard(
      String emoji, String value, String label, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold)),
            Text(label,
                style: TextStyle(
                    color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _statCard(IconData icon, String value, String label,
      Color bg, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 26),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label,
                style: TextStyle(
                    color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _completionProgress() {
    final total     = (profile!['totalTasks'] ?? 0) as int;
    final completed = (profile!['completedTasks'] ?? 0) as int;
    final percent   = total == 0 ? 0.0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("$completed of $total tasks completed"),
              Text(
                "${(percent * 100).toInt()}%",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 12,
              backgroundColor: Colors.grey.shade200,
              valueColor:
              const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }
}
