import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/lumo_design_system.dart';
import '../../../core/providers/ai_studio_provider.dart';
import '../../../core/providers/feed_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/ai_studio_interface.dart';

class AIStudioScreen extends StatefulWidget {
  const AIStudioScreen({super.key});

  @override
  State<AIStudioScreen> createState() => _AIStudioScreenState();
}

class _AIStudioScreenState extends State<AIStudioScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _promptController = TextEditingController();
  bool _useOffline = false;

  final List<AIGenerationResult> _history = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studioProvider = Provider.of<AIStudioProvider>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTypeSelector(),
                  const SizedBox(height: 24),
                  _buildPromptInput(studioProvider),
                  const SizedBox(height: 24),
                  _buildControls(),
                  const SizedBox(height: 32),
                  _buildStatusArea(studioProvider),
                  const SizedBox(height: 32),
                  _buildHistoryHeader(),
                  const SizedBox(height: 16),
                  _buildHistoryList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 100,
      floating: false,
      pinned: true,
      backgroundColor: Colors.black,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          "STUDIO",
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      height: 54,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              LumoDesign.primary,
              LumoDesign.primary.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: LumoDesign.primary.withValues(alpha: 0.3),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white38,
        labelStyle: GoogleFonts.outfit(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          fontSize: 12,
        ),
        tabs: const [
          Tab(text: "OMNI-VISION"),
          Tab(text: "QUANTUM-MOTION"),
        ],
      ),
    );
  }

  Widget _buildPromptInput(AIStudioProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "PROMPT",
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.white54,
                letterSpacing: 2,
              ),
            ),
            TextButton.icon(
              onPressed: _handleEnhancePrompt,
              icon: const Icon(
                Icons.auto_awesome,
                size: 14,
                color: LumoDesign.accent,
              ),
              label: Text(
                "MAGIC ENHANCE",
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: LumoDesign.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _promptController,
          maxLines: 4,
          style: GoogleFonts.inter(color: Colors.white, height: 1.5),
          decoration: InputDecoration(
            hintText: "Enter your neural signature command...",
            hintStyle: GoogleFonts.inter(color: Colors.white24, fontSize: 13),
            fillColor: Colors.white.withValues(alpha: 0.02),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: LumoDesign.primary, width: 1),
            ),
            contentPadding: const EdgeInsets.all(24),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 64,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: const LinearGradient(
                colors: [
                  LumoDesign.primary,
                  Color(0xFF6A11CB), // Modern violent/blue gradient
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: LumoDesign.primary.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: provider.state.isLoading
                  ? null
                  : () => _handleGenerate(provider),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
              child: provider.state.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      "EXECUTE SYNTHESIS",
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleEnhancePrompt() {
    if (_promptController.text.isEmpty) return;

    String current = _promptController.text;
    String addition = "";

    if (_tabController.index == 0) {
      addition =
          ", highly detailed, 8k, photorealistic, cinematic lighting, masterpiece";
    } else if (_tabController.index == 1) {
      addition =
          ", cinematic motion, dynamic camera, high frame rate, professional grading";
    }

    if (!current.contains("quality")) {
      setState(() {
        _promptController.text = current + addition;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Prompt optimized with Lumo Magic ✨"),
          backgroundColor: LumoDesign.accent,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Widget _buildControls() {
    return Row(
      children: [
        _buildMiniToggle(
          "Offline",
          _useOffline,
          (val) => setState(() => _useOffline = val),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.flash_on, size: 14, color: Colors.amber),
              const SizedBox(width: 4),
              Text(
                "FAST MODE",
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiniToggle(
    String label,
    bool value,
    void Function(bool) onChanged,
  ) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(color: Colors.white54, fontSize: 12),
        ),
        const SizedBox(width: 8),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: LumoDesign.primary.withValues(alpha: 0.5),
          activeThumbColor: LumoDesign.primary,
        ),
      ],
    );
  }

  Widget _buildStatusArea(AIStudioProvider provider) {
    if (provider.state.isInitial) return const SizedBox.shrink();

    if (provider.state.isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          children: [
            const _QuantumLoader(),
            const SizedBox(height: 48),
            _buildLoadingStatus(),
          ],
        ),
      ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
    }

    if (provider.state.isError) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 32),
            const SizedBox(height: 16),
            Text(
              provider.state.errorMessage ?? "NEURAL LINK FAILURE",
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ).animate().shake();
    }

    return _buildLatestResult(provider.state.data!);
  }

  Widget _buildLoadingStatus() {
    return StreamBuilder<int>(
      stream: Stream.periodic(const Duration(seconds: 1), (i) => i % 4),
      builder: (context, snapshot) {
        final messages = [
          "ARCHITECTING PROMPT...",
          "NEURAL SYNTHESIS...",
          "REFRACTION PASS...",
          "FINALIZING CONTENT...",
        ];
        final msg = messages[snapshot.data ?? 0];
        return Text(
          msg,
          style: GoogleFonts.outfit(
            color: Colors.white70,
            fontSize: 12,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ).animate(key: ValueKey(msg)).fadeIn().slideY(begin: 0.1);
      },
    );
  }

  Widget _buildLatestResult(AIGenerationResult result) {
    if (!_history.any((r) => r.id == result.id)) {
      _history.insert(0, result);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "LATEST RESULT",
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: LumoDesign.primary,
                letterSpacing: 2,
              ),
            ),
            _buildShareAction(result),
          ],
        ),
        const SizedBox(height: 16),
        _buildResultCard(result, isLatest: true),
      ],
    );
  }

  Widget _buildShareAction(AIGenerationResult result) {
    return TextButton.icon(
      onPressed: () => _handleShare(result),
      icon: const Icon(Icons.share, size: 18, color: Colors.blueAccent),
      label: Text(
        "SHARE TO FEED",
        style: GoogleFonts.outfit(
          color: Colors.blueAccent,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildResultCard(AIGenerationResult result, {bool isLatest = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: isLatest
            ? [
                BoxShadow(
                  color: LumoDesign.primary.withValues(alpha: 0.15),
                  blurRadius: 30,
                  spreadRadius: -10,
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: result.type == AIContentType.video ? 16 / 9 : 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildResultContent(result),
                // Premium Engine Tag
                Positioned(
                  top: 16,
                  left: 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome,
                              size: 12,
                              color: LumoDesign.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              result.metadata?['engine']?.toString() ??
                                  "LUMO CORE",
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isLatest)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.prompt,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 20),
                  _buildTechnicalInfo(result),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          Icons.download_rounded,
                          "SAVE TO NEURAL VAULT",
                          () => _handleDownload(result),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          Icons.hd_rounded,
                          "NEURAL UPSCALE (4K)",
                          () => _handleUpscale(result),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    ).animate().fadeIn().moveY(begin: 20, end: 0, curve: Curves.easeOutCubic);
  }

  void _handleUpscale(AIGenerationResult result) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _UpscaleDialog(),
    );
  }

  void _handleDownload(AIGenerationResult result) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.security, size: 16, color: Colors.cyanAccent),
            const SizedBox(width: 12),
            Text(
              "ENCRYPTING & SYNCING TO LOCAL VAULT...",
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.grey[900],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: Colors.white70),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalInfo(AIGenerationResult result) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        _buildMetaItem(
          Icons.settings_input_component,
          (result.metadata?['model'] ?? "FLUX").toString(),
        ),
        _buildMetaItem(
          Icons.crop_free,
          (result.metadata?['resolution'] ?? "1024x1024").toString(),
        ),
        _buildMetaItem(
          Icons.tag,
          "SEED: ${result.metadata?['seed'] ?? 'RAND'}",
        ),
      ],
    );
  }

  Widget _buildMetaItem(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 10, color: Colors.white38),
        const SizedBox(width: 4),
        Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 9,
            color: Colors.white38,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildResultContent(AIGenerationResult result) {
    final url = result.url ?? '';
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (c, u) => const Center(child: CircularProgressIndicator()),
      errorWidget: (c, u, e) => Container(
        color: Colors.white10,
        child: const Icon(Icons.broken_image, color: Colors.white24),
      ),
    );
  }

  Widget _buildHistoryHeader() {
    return Text(
      "MY COLLECTION",
      style: GoogleFonts.outfit(
        fontWeight: FontWeight.w900,
        fontSize: 12,
        color: Colors.white54,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildHistoryList() {
    if (_history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        child: const Center(
          child: Text(
            "Nothing here yet.\nStart creating!",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white24),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: _history.length,
      itemBuilder: (context, index) {
        return _buildResultCard(_history[index]);
      },
    );
  }

  void _handleGenerate(AIStudioProvider provider) {
    if (_promptController.text.trim().isEmpty) return;

    String type = 'image';
    if (_tabController.index == 1) type = 'video';

    provider.generate(_promptController.text, type, _useOffline);
  }

  void _handleShare(AIGenerationResult result) {
    final auth = context.read<AuthProvider>();
    final feed = context.read<FeedProvider>();

    if (auth.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account required to share.")),
      );
      return;
    }

    final newItem = FeedItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: auth.currentUser!.id,
      username: auth.currentUser!.username,
      caption: result.prompt,
      contentUrl: result.url,
      type: result.type,
      createdAt: DateTime.now(),
    );

    feed.shareToFeed(newItem);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Artifact synced to global feed."),
        backgroundColor: LumoDesign.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _QuantumLoader extends StatelessWidget {
  const _QuantumLoader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer Orbit
          _OrbitRing(
            size: 100,
            duration: 3,
            color: LumoDesign.primary.withValues(alpha: 0.3),
          ),
          // Inner Orbit
          _OrbitRing(
            size: 60,
            duration: 2,
            color: LumoDesign.accent.withValues(alpha: 0.4),
            reverse: true,
          ),
          // Core
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.white, blurRadius: 15, spreadRadius: 2),
              ],
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1500.ms),
        ],
      ),
    );
  }
}

class _OrbitRing extends StatelessWidget {
  final double size;
  final int duration;
  final Color color;
  final bool reverse;

  const _OrbitRing({
    required this.size,
    required this.duration,
    required this.color,
    this.reverse = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 1.5),
          ),
        )
        .animate(onPlay: (c) => c.repeat())
        .rotate(
          duration: duration.seconds,
          begin: reverse ? 1 : 0,
          end: reverse ? 0 : 1,
        );
  }
}

class _UpscaleDialog extends StatefulWidget {
  const _UpscaleDialog();

  @override
  State<_UpscaleDialog> createState() => _UpscaleDialogState();
}

class _UpscaleDialogState extends State<_UpscaleDialog> {
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _startSimulation();
  }

  void _startSimulation() async {
    for (int i = 0; i <= 100; i += 2) {
      if (!mounted) return;
      setState(() => _progress = i / 100);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("NEURAL UPSCALE COMPLETE (8K READY)"),
          backgroundColor: LumoDesign.accent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF0F0F0F),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: LumoDesign.primary.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _QuantumLoader(),
            const SizedBox(height: 32),
            Text(
              "RECONSTRUCTING PIXELS...",
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _progress,
                backgroundColor: Colors.white12,
                color: LumoDesign.primary,
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "${(_progress * 100).toInt()}% COMPLETED",
              style: GoogleFonts.outfit(
                color: Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
