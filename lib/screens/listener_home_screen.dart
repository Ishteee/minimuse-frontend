import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:minimuse_frontend/models/track.dart';
import 'package:minimuse_frontend/screens/account_screen.dart';
import 'package:minimuse_frontend/screens/creator_detail_screen.dart';
import 'package:minimuse_frontend/screens/playlist_detail_screen.dart';
import '../screens/listener_feed_screen.dart';
import '../screens/my_subscriptions_screen.dart';
import '../screens/playlist_screen.dart';
import '../screens/search_screen.dart';
import '../widgets/mini_player.dart';

class ListenerHomeScreen extends StatefulWidget {
  const ListenerHomeScreen({super.key});

  @override
  State<ListenerHomeScreen> createState() => _ListenerHomeScreenState();
}

class _ListenerHomeScreenState extends State<ListenerHomeScreen> {
  int _selectedIndex = 0;
  Widget? _overlayScreen;
  late final List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _widgetOptions = <Widget>[
      ListenerFeedScreen(
        onSearchSelected: () => _onItemTapped(1),
        onAccountSelected: () => _showOverlay(AccountScreen(onBack: _hideOverlay)),
        onPlaylistSelected: (playlist) => _showOverlay(PlaylistDetailScreen(playlist: playlist, onBack: _hideOverlay)),
        onCreatorSelected: (creator) {
          final tracks = (creator['tracks'] as List<dynamic>? ?? [])
              .map((track) => Track.fromJson({...track, 'creator_name': creator['name']}))
              .toList();
          _showOverlay(CreatorDetailScreen(
            creatorId: creator['creator_id'],
            creatorName: creator['name'],
            tracks: tracks,
            onBack: _hideOverlay,
          ));
        },
      ),
      SearchScreen(
        onCreatorSelected: (creator) {
          final tracks = (creator['tracks'] as List<dynamic>? ?? [])
              .map((track) => Track.fromJson({...track, 'creator_name': creator['name']}))
              .toList();
          _showOverlay(CreatorDetailScreen(
            creatorId: creator['creator_id'],
            creatorName: creator['name'],
            tracks: tracks,
            onBack: _hideOverlay,
          ));
        },
      ),
      MySubscriptionsScreen(
        onCreatorSelected: (creator) {
          final tracks = (creator['tracks'] as List<dynamic>? ?? [])
              .map((track) => Track.fromJson({...track, 'creator_name': creator['name']}))
              .toList();
          _showOverlay(CreatorDetailScreen(
            creatorId: creator['creator_id'],
            creatorName: creator['name'],
            tracks: tracks,
            onBack: _hideOverlay,
          ));
        },
      ),
      PlaylistScreen(
        onPlaylistSelected: (playlist) {
          _showOverlay(PlaylistDetailScreen(playlist: playlist, onBack: _hideOverlay));
        },
      ),
    ];
  }

  void _onItemTapped(int index) {
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedIndex = index;
      _overlayScreen = null;
    });
  }

  void _showOverlay(Widget screen) => setState(() => _overlayScreen = screen);
  void _hideOverlay() => setState(() => _overlayScreen = null);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;

    return PopScope(
      canPop: _overlayScreen == null,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _hideOverlay();
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  IndexedStack(
                    index: _selectedIndex,
                    children: _widgetOptions,
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      return SlideTransition(
                        position: Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero).animate(animation),
                        child: child,
                      );
                    },
                    child: _overlayScreen ?? const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            const MiniPlayer(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 24 * fontScale),
              activeIcon: Icon(Icons.home, size: 24 * fontScale),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_outlined, size: 24 * fontScale),
              activeIcon: Icon(Icons.search, size: 24 * fontScale),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_alt_outlined, size: 24 * fontScale),
              activeIcon: Icon(Icons.people_alt, size: 24 * fontScale),
              label: 'Following',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.playlist_play_outlined, size: 24 * fontScale),
              activeIcon: Icon(Icons.playlist_play, size: 24 * fontScale),
              label: 'Playlists',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedFontSize: 12 * fontScale,
          unselectedFontSize: 10 * fontScale,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white70,
          backgroundColor: const Color(0xFF121212),
          onTap: _onItemTapped,
          iconSize: 24 * fontScale,
          selectedLabelStyle: GoogleFonts.montserrat(
            fontSize: 12 * fontScale,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.montserrat(
            fontSize: 10 * fontScale,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}