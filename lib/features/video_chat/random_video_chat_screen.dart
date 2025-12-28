import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/services/random_match_service.dart';
import '../../core/theme/lumo_design_system.dart';

/// Random Video Chat Screen - Azar/Ome TV Style
/// Features:
/// - Random user matching
/// - Next button to skip
/// - Real-time video chat
/// - Anonymous connections
class RandomVideoChatScreen extends StatefulWidget {
  const RandomVideoChatScreen({super.key});

  @override
  State<RandomVideoChatScreen> createState() => _RandomVideoChatScreenState();
}

class _RandomVideoChatScreenState extends State<RandomVideoChatScreen> {
  final _matchService = RandomMatchService();
  final _localRenderer = RTCVideoRenderer();
  final _remoteRenderer = RTCVideoRenderer();

  bool _renderersInitialized = false;
  MatchState _matchState = MatchState.idle;
  Map<String, dynamic>? _partnerInfo;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  Future<void> _initializeService() async {
    try {
      // Initialize renderers
      await _localRenderer.initialize();
      await _remoteRenderer.initialize();

      if (mounted) {
        setState(() => _renderersInitialized = true);
      }

      // Initialize match service
      final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
      await _matchService.initialize(userId, gender: 'any', country: 'TR');

      // Listen to streams
      _matchService.localStream.listen((stream) {
        if (mounted) {
          _localRenderer.srcObject = stream as MediaStream?;
          setState(() {});
        }
      });

      _matchService.remoteStream.listen((stream) {
        if (mounted) {
          _remoteRenderer.srcObject = stream as MediaStream?;
          setState(() {});
        }
      });

      // Listen to match state
      _matchService.matchState.listen((state) {
        if (mounted) {
          setState(() => _matchState = state);
        }
      });

      // Listen to partner info
      _matchService.partnerInfo.listen((info) {
        if (mounted) {
          setState(() => _partnerInfo = info);
        }
      });

      // Auto-start searching
      await _matchService.findMatch();
    } catch (e) {
      debugPrint('❌ Failed to initialize: $e');
      if (mounted) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to initialize: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    _matchService.endMatch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Remote Video (Full Screen)
          if (_renderersInitialized)
            Positioned.fill(
              child: _buildMainContent(),
            ),

          // Local Video (Thumbnail)
          if (_renderersInitialized && _localRenderer.srcObject != null)
            Positioned(
              right: 16,
              top: 50,
              width: 100,
              height: 150,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white24, width: 2),
                  ),
                  child: RTCVideoView(
                    _localRenderer,
                    mirror: true,
                    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                  ),
                ),
              ),
            ),

          // Partner Info (when connected)
          if (_matchState == MatchState.connected && _partnerInfo != null)
            Positioned(
              bottom: 140,
              left: 20,
              child: _buildPartnerInfo(),
            ),

          // Action Buttons
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: _buildActionButtons(),
          ),

          // Back Button
          Positioned(
            top: 50,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.black45,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () async {
                  await _matchService.endMatch();
                  if (!mounted) return;
                  Navigator.of(context).pop();
                },
              ),
            ),
          ),

          // Connection Status Badge
          Positioned(
            top: 50,
            right: 130,
            child: _buildStatusBadge(),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_matchState) {
      case MatchState.idle:
        return _buildIdleUI();
      case MatchState.searching:
        return _buildSearchingUI();
      case MatchState.matched:
      case MatchState.connected:
        return _remoteRenderer.srcObject != null
            ? RTCVideoView(
                _remoteRenderer,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              )
            : _buildConnectingUI();
      case MatchState.ended:
        return _buildEndedUI();
    }
  }

  Widget _buildIdleUI() {
    return Container(
      color: const Color(0xFF1A1A1A),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.videocam_rounded,
              size: 80,
              color: LumoDesign.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'RANDOM VIDEO CHAT',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Meet new people around the world',
              style: GoogleFonts.inter(
                color: Colors.white60,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => _matchService.findMatch(),
              style: ElevatedButton.styleFrom(
                backgroundColor: LumoDesign.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                'START CHATTING',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchingUI() {
    return Container(
      color: const Color(0xFF1A1A1A),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: LumoDesign.primary.withValues(alpha: 0.3),
                      width: 4,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.public,
                      size: 60,
                      color: LumoDesign.primary,
                    ),
                  ),
                )
                .animate(onPlay: (c) => c.repeat())
                .scale(
                  duration: 2.seconds,
                  begin: const Offset(0.9, 0.9),
                  end: const Offset(1.1, 1.1),
                  curve: Curves.easeInOut,
                )
                .then()
                .scale(
                  begin: const Offset(1.1, 1.1),
                  end: const Offset(0.9, 0.9),
                ),
            const SizedBox(height: 32),
            Text(
                  'FINDING MATCH...',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 20,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w900,
                  ),
                )
                .animate(onPlay: (c) => c.repeat())
                .shimmer(duration: 2.seconds, color: LumoDesign.primary),
            const SizedBox(height: 12),
            Text(
              'Connecting to random user worldwide',
              style: GoogleFonts.inter(color: Colors.white38, fontSize: 14),
            ),
            const SizedBox(height: 40),
            TextButton(
              onPressed: () => _matchService.cancelSearch(),
              child: Text(
                'CANCEL',
                style: GoogleFonts.outfit(
                  color: Colors.white60,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectingUI() {
    return Container(
      color: const Color(0xFF1A1A1A),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: LumoDesign.primary),
            const SizedBox(height: 24),
            Text(
              'CONNECTING...',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEndedUI() {
    return Container(
      color: const Color(0xFF1A1A1A),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.call_end_rounded,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 24),
            Text(
              'CALL ENDED',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Find another match?',
              style: GoogleFonts.inter(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => _matchService.findMatch(),
              style: ElevatedButton.styleFrom(
                backgroundColor: LumoDesign.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                'FIND NEW MATCH',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              _partnerInfo?['name']?.toString() ?? 'Anonymous',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                shadows: [
                  const Shadow(color: Colors.black, blurRadius: 10),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.public, color: Colors.white70, size: 20),
          ],
        ),
        Text(
          _partnerInfo?['country']?.toString() ?? 'Unknown',
          style: GoogleFonts.inter(
            color: Colors.white70,
            fontSize: 14,
            shadows: [
              const Shadow(color: Colors.black, blurRadius: 4),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    if (_matchState == MatchState.idle || _matchState == MatchState.ended) {
      return const SizedBox.shrink();
    }

    if (_matchState == MatchState.searching) {
      return Center(
        child: TextButton.icon(
          onPressed: () => _matchService.cancelSearch(),
          icon: const Icon(Icons.close, color: Colors.white),
          label: Text(
            'CANCEL SEARCH',
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Microphone Toggle
        _buildControlButton(
          icon: Icons.mic_rounded,
          label: 'MIC',
          onTap: () => _matchService.toggleMicrophone(),
        ),

        // NEXT Button (Main Action)
        GestureDetector(
          onTap: () => _matchService.nextMatch(),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 40,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [LumoDesign.primary, Color(0xFFFF0080)],
              ),
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: LumoDesign.primary.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'NEXT',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ],
            ),
          ),
        ),

        // Camera Toggle
        _buildControlButton(
          icon: Icons.videocam_rounded,
          label: 'CAM',
          onTap: () => _matchService.toggleCamera(),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.outfit(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    Color badgeColor;
    String statusText;

    switch (_matchState) {
      case MatchState.idle:
        badgeColor = Colors.grey;
        statusText = 'IDLE';
        break;
      case MatchState.searching:
        badgeColor = Colors.orange;
        statusText = 'SEARCHING';
        break;
      case MatchState.matched:
        badgeColor = Colors.blue;
        statusText = 'MATCHED';
        break;
      case MatchState.connected:
        badgeColor = Colors.green;
        statusText = 'LIVE';
        break;
      case MatchState.ended:
        badgeColor = Colors.red;
        statusText = 'ENDED';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            statusText,
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
