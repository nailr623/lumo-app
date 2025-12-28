/// LUMO V3 - Central Constants
/// All hardcoded values, strings, and magic numbers centralized here
library;


/// App Information
class LumoAppInfo {
  static const String appName = 'Lumo';
  static const String appVersion = '3.0.0';
  static const String appBuildNumber = '1';
  static const String appDescription = 'Freedom-First Social Media Platform';
  static const String appTagline = 'Connect. Create. Communicate.';
}

/// API Endpoints
class LumoAPI {
  static const String baseUrl = 'https://api.lumo.app';
  static const String translationEndpoint = '/api/v1/translate';
  static const String aiStudioEndpoint = '/api/v1/ai-studio';
  static const String matchEndpoint = '/api/v1/match';
  static const String chatEndpoint = '/api/v1/chat';
}

/// Storage Keys
class LumoStorageKeys {
  // Language & Locale
  static const String languageCode = 'language_code';
  static const String locale = 'locale';

  // User Preferences
  static const String themeMode = 'theme_mode';
  static const String onboardingCompleted = 'onboarding_completed';

  // Translation
  static const String translationEnabled = 'translation_enabled';
  static const String translationTargetLang = 'translation_target_lang';
  static const String translationFontSize = 'translation_font_size';
  static const String translationOverlayOpacity = 'translation_overlay_opacity';
  static const String translationOverlayPosition =
      'translation_overlay_position';

  // Match
  static const String matchMode = 'match_mode';
  static const String swipeSensitivity = 'swipe_sensitivity';

  // Smart Controls
  static const String smartGlobalTranslate = 'smart_global_translate';
  static const String smartLiveSubtitles = 'smart_live_subtitles';
  static const String smartTextCorrection = 'smart_text_correction';
  static const String smartStealthMode = 'smart_stealth_mode';

  // AI Studio
  static const String aiStudioImagesHistory = 'ai_studio_images_history';
  static const String aiStudioVideosHistory = 'ai_studio_videos_history';
  static const String aiStudioMusicHistory = 'ai_studio_music_history';
}

/// UI Constants
class LumoUI {
  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;

  // Border Radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusCircle = 999.0;

  // Icon Sizes
  static const double iconXS = 16.0;
  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;

  // Font Sizes
  static const double fontXS = 10.0;
  static const double fontS = 12.0;
  static const double fontM = 14.0;
  static const double fontL = 16.0;
  static const double fontXL = 20.0;
  static const double fontXXL = 24.0;

  // Elevation
  static const double elevationNone = 0.0;
  static const double elevationS = 2.0;
  static const double elevationM = 4.0;
  static const double elevationL = 8.0;

  // Animation Duration
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
}

/// Feature Flags
class LumoFeatures {
  static const bool enableAIStudio = true;
  static const bool enableMatch = true;
  static const bool enableRooms = true;
  static const bool enableTranslation = true;
  static const bool enableOfflineMode = true;
  static const bool enablePushNotifications = true;
  static const bool enableDeepLinks = true;
  static const bool enableAnalytics = false; // Privacy-first
}

/// Limits & Constraints
class LumoLimits {
  // Message
  static const int maxMessageLength = 5000;
  static const int maxMessageAttachments = 10;

  // AI Studio
  static const int maxPromptLength = 500;
  static const int maxHistoryItems = 50;
  static const int aiGenerationTimeoutSeconds = 30;

  // Match
  static const int matchSearchTimeoutSeconds = 30;
  static const double swipeSensitivityMin = 0.1;
  static const double swipeSensitivityMax = 1.0;

  // Translation
  static const double translationFontSizeMin = 12.0;
  static const double translationFontSizeMax = 24.0;
  static const double translationOpacityMin = 0.3;
  static const double translationOpacityMax = 1.0;
}

/// Error Messages
class LumoErrors {
  static const String networkError = 'Network connection error';
  static const String serverError = 'Server error occurred';
  static const String unknownError = 'An unknown error occurred';
  static const String timeoutError = 'Request timed out';
  static const String authError = 'Authentication error';
  static const String permissionError = 'Permission denied';
}

/// Success Messages
class LumoSuccess {
  static const String messageSent = 'Message sent successfully';
  static const String imageGenerated = 'Image generated successfully';
  static const String videoCreated = 'Video created successfully';
  static const String musicGenerated = 'Music generated successfully';
  static const String settingsSaved = 'Settings saved';
  static const String languageChanged = 'Language changed';
}

/// Routes
class LumoRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String main = '/main';
  static const String aiStudio = '/ai-studio';
  static const String match = '/match';
  static const String rooms = '/rooms';
  static const String chat = '/chat';
  static const String profile = '/profile';
  static const String settings = '/settings';
}

/// Asset Paths
class LumoAssets {
  static const String iconPath = 'assets/icon/lumo_icon.jpg';
  static const String logoPath = 'assets/logo/lumo_logo.png';
  static const String placeholderImage = 'assets/images/placeholder.png';
}

/// Regular Expressions
class LumoRegex {
  static final RegExp email = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  static final RegExp url = RegExp(r'https?://[^\s]+');
  static final RegExp mention = RegExp(r'@[\w]+');
  static final RegExp hashtag = RegExp(r'#[\w]+');
}

/// Premium Features
class LumoPremium {
  static const String premiumBadge = '⭐';
  static const String verifiedBadge = '✓';
  static const List<String> premiumFeatures = [
    'Unlimited AI generations',
    'Priority matching',
    'Advanced filters',
    'No ads',
    'Premium badge',
    'Exclusive rooms',
  ];
}

