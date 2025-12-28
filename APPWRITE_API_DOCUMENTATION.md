# 📚 LUMO App - Appwrite Entegrasyon Dokümantasyonu

## 🎯 Genel Bakış

Bu belge, LUMO uygulamasının Appwrite backend entegrasyonunu açıklar. Appwrite, gerçek zamanlı mesajlaşma, kullanıcı kimlik doğrulaması ve veritabanı yönetimi sağlar.

## 🏗️ Mimari

### Temel Bileşenler

1. **AppwriteService** - Ana Appwrite SDK yönetimi
2. **AuthService** - Kimlik doğrulama işlemleri
3. **DatabaseService** - Veritabanı CRUD işlemleri
4. **RealtimeService** - Canlı güncellemeler
5. **AuthProvider** - Kimlik doğrulama state management
6. **ChatProvider** - Sohbet state management

### Database Yapısı

#### Collections

##### 1. Users (`users`)
Kullanıcı profil bilgilerini saklar.

**Alanlar:**
- `email` (string) - Kullanıcı e-posta adresi
- `username` (string) - Kullanıcı adı
- `full_name` (string) - Tam ad
- `avatar_url` (string) - Profil fotoğrafı URL'si
- `bio` (string) - Kişisel açıklama
- `status` (string) - Çevrimiçi durumu (`online`, `offline`, `away`)
- `created_at` (datetime) - Hesap oluşturma tarihi
- `last_seen` (datetime) - Son görülme zamanı

**Indexes:**
- `email_index` - Email aramaları için
- `username_index` - Kullanıcı adı aramaları için

##### 2. Conversations (`conversations`)
Sohbet odalarını temsil eder.

**Alanlar:**
- `participants` (array) - Katılımcı kullanıcı ID'leri
- `type` (string) - Sohbet tipi (`direct`, `group`)
- `name` (string) - Grup adı (grup sohbetleri için)
- `last_message` (string) - Son mesaj içeriği
- `last_message_time` (datetime) - Son mesaj zamanı
- `created_at` (datetime) - Oluşturulma tarihi

**Indexes:**
- `participants_index` - Katılımcı sorgulamaları için
- `last_message_index` (DESC) - Son mesaj sıralaması için

##### 3. Messages (`messages`)
Tüm mesajları saklar.

**Alanlar:**
- `conversation_id` (string) - Sohbet odası ID'si
- `sender_id` (string) - Gönderen kullanıcı ID'si
- `content` (string) - Mesaj içeriği
- `type` (string) - Mesaj tipi (`text`, `image`, `video`, `file`, `audio`)
- `metadata` (json) - Ek veriler (dosya bilgileri, vb.)
- `is_read` (boolean) - Okundu mu?
- `timestamp` (datetime) - Gönderilme zamanı

**Indexes:**
- `conversation_index` - Sohbete göre filtreleme
- `timestamp_index` (DESC) - Zaman sıralaması
- `sender_index` - Gönderene göre filtreleme

##### 4. Video_Calls (`video_calls`)
Video aramalarını takip eder.

**Alanlar:**
- `caller_id` (string) - Arayan kullanıcı ID'si
- `receiver_id` (string) - Aranan kullanıcı ID'si
- `channel_id` (string) - WebRTC kanal ID'si
- `status` (string) - Arama durumu (`ringing`, `active`, `ended`, `rejected`, `missed`)
- `started_at` (datetime) - Başlama zamanı
- `ended_at` (datetime, nullable) - Bitiş zamanı

**Indexes:**
- `caller_index` - Arayan sorgulamaları
- `receiver_index` - Aranan sorgulamaları
- `status_index` - Durum filtreleme

## 💻 Kullanım Örnekleri

### 1. Kullanıcı Kaydı

\`\`\`dart
import 'package:provider/provider.dart';
import 'package:app/services/auth_provider.dart';

final authProvider = Provider.of<AuthProvider>(context, listen: false);

final success = await authProvider.register(
  email: 'user@example.com',
  password: 'securePassword123',
  username: 'johndoe',
  fullName: 'John Doe',
);

if (success) {
  // Kayıt başarılı - kullanıcı otomatik olarak giriş yapıldı
  print('Hoş geldiniz, ${authProvider.currentUser?.name}');
} else {
  // Hata oluştu
  print('Hata: ${authProvider.error}');
}
\`\`\`

### 2. Giriş Yapma

\`\`\`dart
final authProvider = Provider.of<AuthProvider>(context, listen: false);

final success = await authProvider.login(
  email: 'user@example.com',
  password: 'securePassword123',
);

if (success) {
  // Giriş başarılı
  Navigator.pushReplacementNamed(context, '/home');
}
\`\`\`

### 3. Yeni Sohbet Başlatma

\`\`\`dart
final chatProvider = Provider.of<ChatProvider>(context, listen: false);
final authProvider = Provider.of<AuthProvider>(context, listen: false);

final currentUserId = authProvider.currentUser?.$id;
final otherUserId = 'other-user-id';

final conversation = await chatProvider.createConversation(
  participants: [currentUserId!, otherUserId],
  type: 'direct',
);

if (conversation != null) {
  await chatProvider.setActiveConversation(conversation.$id);
  // Sohbet ekranına yönlendir
}
\`\`\`

### 4. Mesaj Gönderme

\`\`\`dart
final chatProvider = Provider.of<ChatProvider>(context, listen: false);
final authProvider = Provider.of<AuthProvider>(context, listen: false);

final success = await chatProvider.sendMessage(
  conversationId: currentConversationId,
  senderId: authProvider.currentUser!.$id,
  content: 'Merhaba! Nasılsın?',
  type: 'text',
);

if (success) {
  // Mesaj gönderildi - realtime güncellemeler otomatik olarak gelecek
}
\`\`\`

### 5. Kullanıcı Arama

\`\`\`dart
final chatProvider = Provider.of<ChatProvider>(context, listen: false);

final users = await chatProvider.searchUsers('john');

for (var user in users) {
  print('${user.data['username']} - ${user.data['full_name']}');
}
\`\`\`

### 6. Realtime Mesajları Dinleme

\`\`\`dart
// ChatProvider otomatik olarak realtime güncellemeleri yönetir
// UI'da sadece mesajları dinleyin:

Consumer<ChatProvider>(
  builder: (context, chatProvider, child) {
    return ListView.builder(
      itemCount: chatProvider.messages.length,
      itemBuilder: (context, index) {
        final message = chatProvider.messages[index];
        return MessageBubble(
          content: message.data['content'],
          isMine: message.data['sender_id'] == currentUserId,
          timestamp: DateTime.parse(message.data['timestamp']),
        );
      },
    );
  },
)
\`\`\`

### 7. Video Arama Başlatma

\`\`\`dart
import 'package:app/services/database_service.dart';

final databaseService = DatabaseService();
final authProvider = Provider.of<AuthProvider>(context, listen: false);

final call = await databaseService.createVideoCall(
  callerId: authProvider.currentUser!.$id,
  receiverId: 'receiver-user-id',
  channelId: 'webrtc-channel-12345',
);

// WebRTC bağlantısını başlat
\`\`\`

### 8. Profil Güncelleme

\`\`\`dart
final authProvider = Provider.of<AuthProvider>(context, listen: false);

final success = await authProvider.updateProfile(
  username: 'new_username',
  bio: 'Yeni biyografi metni',
);

if (success) {
  print('Profil güncellendi!');
}
\`\`\`

## 🔒 Güvenlik

### Authentication

- Tüm istekler kimlik doğrulaması gerektirir
- JWT token'lar otomatik olarak yönetilir
- Session süresi: 15 gün (Appwrite varsayılan)

### Permissions

Her collection için varsayılan izinler:

- **Users**: Okuma (herkese açık), Yazma (sadece sahip)
- **Conversations**: Okuma/Yazma (sadece katılımcılar)
- **Messages**: Okuma/Yazma (sadece conversation katılımcıları)
- **Video_Calls**: Okuma/Yazma (sadece caller ve receiver)

## ⚡ Performance

### Indexler

Tüm sık kullanılan sorgular için indexler oluşturulmuştur:
- Email ve username aramaları çok hızlı
- Mesaj listeleme optimize edilmiş (DESC timestamp index)
- Conversation listeleme optimize edilmiş

### Query Limitleri

- Varsayılan: 50 öğe
- Mesajlar: 100 öğe
- Pagination için `cursorAfter` kullanın

### Caching

- Cache süresi: 5 dakika
- Local cache için Hive kullanılıyor

## 🐛 Hata Yönetimi

Tüm servisler detaylı loglama sağlar:

\`\`\`dart
import 'package:logger/logger.dart';

// Loglar otomatik olarak yazılır:
// ℹ️ Info: Normal işlem bilgileri
// ⚠️ Warning: Potansiyel sorunlar
// ❌ Error: Hatalar ve exception'lar
\`\`\`

## 🔄 Realtime Updates

### Subscription Tipleri

1. **Conversation Messages**: Yeni mesajlar geldiğinde
2. **Conversation List**: Sohbet listesi değiştiğinde  
3. **User Status**: Kullanıcı durumu değiştiğinde
4. **Video Calls**: Video arama events

### Cleanup

Provider dispose edildiğinde otomatik olarak subscription'lar temizlenir.

## 📝 Test Etme

### Android Emulator

\`\`\`bash
cd app
flutter run -d android
\`\`\`

### Chrome (Web)

\`\`\`bash
cd app
flutter run -d chrome
\`\`\`

### Test Senaryoları

1. ✅ Kullanıcı kaydı
2. ✅ Giriş/çıkış
3. ✅ Profil güncelleme
4. ✅ Kullanıcı arama
5. ✅ Yeni sohbet başlatma
6. ✅ Mesaj gönderme
7. ✅ Realtime mesaj alma
8. ✅ Video arama başlatma

## 🚀 Production Hazırlığı

### Checklist

- [ ] `.env` dosyasını güvenli yerde sakla
- [ ] Appwrite production endpoint'ini ayarla
- [ ] SSL sertifikasını doğrula (`setSelfSigned(false)`)
- [ ] Rate limiting ayarlarını kontrol et
- [ ] Backup stratejisi oluştur
- [ ] Monitoring araçlarını kur

## 📞 Destek

Sorularınız için:
- GitHub Issues
- Discord sunucusu
- Email: support@lumo.app

---

**Son Güncelleme**: 23 Aralık 2025  
**Versiyon**: 2.0.0-alpha.1
