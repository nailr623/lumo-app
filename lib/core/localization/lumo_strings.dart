class LumoStrings {
  static Map<String, Map<String, String>> translations = {
    'en': {
      'app_name': 'LUMO',
      'hub_title': 'HUB',
      'system_control': 'SYSTEM CONTROL',
      'ai_studio': 'AI STUDIO',
      'match': 'MATCH',
      'rooms': 'ROOMS',
      'chat': 'CHAT',
      'identity': 'IDENTITY',
      'generate': 'GENERATE',
      'settings': 'SETTINGS',
      'offline_mode': 'Offline Mode',
      'online_mode': 'Online Mode',
      'camera_permission': 'Camera access is required for video chat.',
      'mic_permission': 'Microphone access is required for voice features.',
      'clear_cache': 'Clear Cache',
      'reset_account': 'Reset Account',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
    },
    'tr': {
      'app_name': 'LUMO',
      'hub_title': 'HUB',
      'system_control': 'SİSTEM KONTROLÜ',
      'ai_studio': 'AI STUDIO',
      'match': 'EŞLEŞME',
      'rooms': 'ODALAR',
      'chat': 'SOHBET',
      'identity': 'KİMLİK',
      'generate': 'ÜRET',
      'settings': 'AYARLAR',
      'offline_mode': 'Çevrimdışı Mod',
      'online_mode': 'Çevrimiçi Mod',
      'camera_permission': 'Görüntülü sohbet için kamera izni gerekiyor.',
      'mic_permission': 'Sesli özellikler için mikrofon izni gerekiyor.',
      'clear_cache': 'Önbelleği Temizle',
      'reset_account': 'Hesabı Sıfırla',
      'dark_mode': 'Karanlık Mod',
      'language': 'Dil',
    },
  };

  static String get(String key, String langCode) {
    return translations[langCode]?[key] ?? translations['en']?[key] ?? key;
  }
}

