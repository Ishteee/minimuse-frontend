import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/user_provider.dart';
import '../providers/audio_provider.dart';
import '../services/api_service.dart';
import '../theme/constants.dart';
import 'creator_music_screen.dart';
import 'profile_selection_screen.dart';
import 'upload_track_screen.dart';

class CreatorDashboardScreen extends StatefulWidget {
  const CreatorDashboardScreen({super.key});

  @override
  _CreatorDashboardScreenState createState() => _CreatorDashboardScreenState();
}

class _CreatorDashboardScreenState extends State<CreatorDashboardScreen> {
  Future<Map<String, dynamic>>? _analyticsFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAnalytics();
    });
  }

  void _fetchAnalytics() {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user != null) {
      setState(() {
        _analyticsFuture = ApiService().getAnalytics(user.id);
      });
    }
  }

  Future<void> _logout() async {
    await Provider.of<UserProvider>(context, listen: false).logout();
    await Provider.of<AudioProvider>(context, listen: false).stopTrack();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ProfileSelectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = (screenWidth / 400).clamp(0.8, 1.5);
    final paddingScale = (screenWidth / 400).clamp(0.8, 1.5);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80 * paddingScale,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Creator Dashboard',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.bold,
                fontSize: 24 * fontScale,
              ),
            ),
            Text(
              user?.name ?? '',
              style: GoogleFonts.montserrat(
                color: kGrey,
                fontSize: 16 * fontScale,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: kGrey, size: 28 * fontScale),
            onPressed: _logout,
          ),
          SizedBox(width: 8 * paddingScale),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kGreen,
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const UploadTrackScreen()));
          if (result == true) _fetchAnalytics();
        },
        label: Text('NEW TRACK', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: kBlack)),
        icon: const Icon(Icons.upload, color: kBlack),
      ).animate().scale(delay: 500.ms),
      body: ListView(
        padding: EdgeInsets.all(16 * paddingScale),
        children: [
          Text(
            'Your Stats',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 20 * fontScale,
            ),
          ).animate().fadeIn(),
          SizedBox(height: 16 * paddingScale),
          _buildAnalyticsCards(fontScale, paddingScale),

          SizedBox(height: 32 * paddingScale),

          Text(
            'Management',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 20 * fontScale,
            ),
          ).animate().fadeIn(delay: 200.ms),
          SizedBox(height: 16 * paddingScale),
          _buildManagementCard(
            context: context,
            title: 'My Music',
            subtitle: 'View, edit, and delete your tracks',
            icon: Icons.queue_music,
            iconSize: 40 * fontScale,
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => const CreatorMusicScreen()));
              _fetchAnalytics();
            },
          ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.2),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCards(double fontScale, double paddingScale) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _analyticsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGreen));
        }
        final subscriberCount = snapshot.data?['subscriber_count'] ?? 0;
        final playCount = snapshot.data?['play_count'] ?? 0;

        final stats = [
          {'label': 'Subscribers', 'value': subscriberCount.toString(), 'icon': Icons.people, 'color': Colors.purple},
          {'label': 'Total Plays', 'value': playCount.toString(), 'icon': Icons.play_arrow, 'color': Colors.blue},
        ];

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16 * paddingScale,
            mainAxisSpacing: 16 * paddingScale,
            childAspectRatio: 1.2,
          ),
          itemCount: stats.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final stat = stats[index];
            return _buildStatCard(
              stat['label'] as String,
              stat['value'] as String,
              stat['icon'] as IconData,
              stat['color'] as Color,
              fontScale,
              paddingScale,
            );
          },
        ).animate().fadeIn(delay: 100.ms);
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, double fontScale, double paddingScale) {
    return Container(
      padding: EdgeInsets.all(20 * paddingScale),
      decoration: BoxDecoration(color: kDarkGrey, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 32 * fontScale),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  fontSize: 32 * fontScale,
                ),
              ),
              Text(label, style: GoogleFonts.montserrat(color: kGrey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManagementCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return Card(
      color: kDarkGrey,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: iconSize, color: kGreen),
        title: Text(title, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Text(subtitle, style: GoogleFonts.montserrat(color: kGrey)),
        trailing: const Icon(Icons.arrow_forward_ios, color: kGrey),
        onTap: onTap,
      ),
    );
  }
}