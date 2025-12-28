import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/lumo_design_system.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/ai/hybrid_ai_manager.dart';
import '../../../../core/providers/translation_provider.dart';

class ChatRoomScreen extends StatefulWidget {
  final String userName;
  const ChatRoomScreen({super.key, required this.userName});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _controller = TextEditingController();

  // Simulated Message Data with Language Info
  final List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    // Simulation: Foreign user sending messages
    _messages.add({
      'isMe': false,
      'original': 'Hola amigo! ¿Estás listo para el proyecto?',
      'translated': 'Merhaba dostum! Proje için hazır mısın?',
      'lang': 'ES',
      'showOriginal': false,
    });
    _messages.add({
      'isMe': true,
      'original': 'Yes, everything is secured.',
      'translated': 'Evet, her şey güvende.',
      'lang': 'EN',
      'showOriginal': false,
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final translationProvider = Provider.of<TranslationProvider>(
      context,
      listen: false,
    );

    // Add User Message (Simulated)
    setState(() {
      _messages.insert(0, {
        'isMe': true,
        'original': text,
        'translated': text,
        'lang': 'User',
        'showOriginal': false,
      });
    });
    _controller.clear();

    // Generate Dynamic Reply
    try {
      // 1. Get AI Reply
      final reply = await HybridAIManager().chat(text);

      // 2. Translate if needed
      String translatedReply = reply;
      if (translationProvider.isEnabled) {
        translatedReply = translationProvider.translate(reply, 'en');
      }

      if (mounted) {
        setState(() {
          _messages.insert(0, {
            'isMe': false,
            'original': reply,
            'translated': translatedReply,
            'lang': 'AI',
            'showOriginal': false,
          });
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.insert(0, {
            'isMe': false,
            'original':
                "I'm having trouble connecting to the Neural Net right now.",
            'translated': "...",
            'lang': 'System',
            'showOriginal': false,
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final translationProvider = Provider.of<TranslationProvider>(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.cardColor,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: LumoColors.surfaceHighlight,
              child: Text(
                widget.userName[0],
                style: const TextStyle(color: LumoDesign.primary),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.userName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.public,
                      size: 10,
                      color: LumoColors.accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      translationProvider.isEnabled
                          ? (loc?.translate('auto_translate_active') ??
                                "Auto-Translate Active")
                          : (loc?.translate('no_translation') ??
                                "No Translation"),
                      style: const TextStyle(
                        fontSize: 10,
                        color: LumoColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.translate,
              color: translationProvider.isEnabled
                  ? LumoDesign.primary
                  : Colors.grey,
            ),
            onPressed: () {
              translationProvider.toggleTranslation();
            },
            tooltip:
                loc?.translate('toggle_translation') ?? 'Toggle Translation',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['isMe'] as bool;
                final showTranslated = translationProvider.isEnabled && !isMe;

                return _buildMessageBubble(context, msg, isMe, showTranslated);
              },
            ),
          ),
          _buildInputArea(context),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
    BuildContext context,
    Map<String, dynamic> msg,
    bool isMe,
    bool showTranslated,
  ) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final translationProvider = Provider.of<TranslationProvider>(
      context,
      listen: false,
    );

    // If translation is ON, show translated text unless "showOriginal" override is true.
    // If translation is OFF, show original.
    final displayText = (translationProvider.isEnabled && !isMe)
        ? ((msg['showOriginal'] as bool) ? msg['original'] : msg['translated'])
        : msg['original'];

    final isShowingTranslated =
        (translationProvider.isEnabled && !isMe) &&
        !(msg['showOriginal'] as bool);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () {
          if (!isMe && translationProvider.isEnabled) {
            setState(() {
              msg['showOriginal'] = !(msg['showOriginal'] as bool);
            });
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            color: isMe ? LumoDesign.primary : theme.cardColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: isMe
                  ? const Radius.circular(20)
                  : const Radius.circular(4),
              bottomRight: isMe
                  ? const Radius.circular(4)
                  : const Radius.circular(20),
            ),
            border: !isMe && isShowingTranslated
                ? Border.all(color: LumoColors.accent.withValues(alpha: 0.3))
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayText.toString(),
                style: TextStyle(
                  color: isMe ? Colors.white : theme.textTheme.bodyLarge?.color,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              if (isShowingTranslated)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.g_translate,
                        size: 10,
                        color: LumoColors.accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${loc?.translate('translated_from') ?? "Translated from"} ${msg['lang']}",
                        style: const TextStyle(
                          color: LumoColors.accent,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: theme.cardColor,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.add, color: LumoColors.textSecondary),
              onPressed: () {
                _showAttachmentMenu(context);
              },
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _controller,
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  decoration: InputDecoration(
                    hintText:
                        loc?.translate('type_message') ?? 'Type message...',
                    hintStyle: const TextStyle(color: LumoColors.textSecondary),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: LumoDesign.primary,
              radius: 20,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_upward,
                  size: 20,
                  color: Colors.white,
                ),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAttachmentMenu(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.image, color: LumoDesign.primary),
            title: Text(
              loc?.translate('image') ?? "Image",
              style: TextStyle(color: theme.textTheme.bodyLarge?.color),
            ),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt, color: LumoDesign.primary),
            title: Text(
              loc?.translate('capture_memory') ?? "Camera",
              style: TextStyle(color: theme.textTheme.bodyLarge?.color),
            ),
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
