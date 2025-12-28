# LUMO: Prototype → Real Product Implementation Plan

**Goal:** Transform LUMO into a fully functional social app with real backend, user chat, and video calling.

## Phase 1: Appwrite Database Schema (MANDATORY)

### Database: `lumo_db`

#### Collection: `users`
- `user_id` (string, required, unique)
- `username` (string, required, unique)
- `email` (string, required, unique)
- `avatar_url` (string, optional)
- `created_at` (datetime, required)
- `last_seen` (datetime, required)
- `status` (string: online|offline|away)

**Indexes:**
- `user_id` (unique)
- `username` (unique)
- `email` (unique)

**Permissions:**
- Read: Any authenticated user
- Write: Document owner only (`user_id = $userId`)

#### Collection: `conversations`
- `conversation_id` (string, required, unique)
- `participants` (array<string>, required) - array of user_ids
- `last_message` (string, optional)
- `last_message_time` (datetime, optional)
- `updated_at` (datetime, required)
- `type` (string: direct|group)

**Indexes:**
- `conversation_id` (unique)
- `participants` (array)

**Permissions:**
- Read: `participants` contains `$userId`
- Write: `participants` contains `$userId`

#### Collection: `messages`
- `message_id` (string, required, unique)
- `conversation_id` (string, required)
- `sender_id` (string, required)
- `content` (string, required)
- `type` (string: text|image|video|file)
- `media_url` (string, optional)
- `timestamp` (datetime, required)
- `read_by` (array<string>, optional) - array of user_ids who read
- `edited` (boolean, default: false)

**Indexes:**
- `conversation_id` (non-unique)
- `timestamp` (desc)

**Permissions:**
- Read: User is in conversation participants
- Create: Authenticated users (validated via function)
- Update: `sender_id = $userId` (for edit/delete)

#### Collection: `video_calls`
- `call_id` (string, required, unique)
- `caller_id` (string, required)
- `receiver_id` (string, required)
- `status` (string: pending|ringing|active|ended|rejected|missed)
- `created_at` (datetime, required)
- `answered_at` (datetime, optional)
- `ended_at` (datetime, optional)
- `duration` (integer, optional) - seconds
- `offer` (string, optional) - WebRTC offer SDP
- `answer` (string, optional) - WebRTC answer SDP
- `ice_candidates_caller` (array<string>, optional)
- `ice_candidates_receiver` (array<string>, optional)

**Permissions:**
- Read: `caller_id = $userId` OR `receiver_id = $userId`
- Write: `caller_id = $userId` OR `receiver_id = $userId`

#### Storage Bucket: `chat_media`
- Max file size: 50MB
- Allowed extensions: jpg, png, gif, mp4, webm, pdf, doc
- Permissions:
  - Read: Any authenticated user
  - Create: Any authenticated user
  - Delete: File owner only

## Phase 2: Realtime Subscriptions

### Channels to Subscribe:
```dart
// Messages
'databases.lumo_db.collections.messages.documents'
// Video calls
'databases.lumo_db.collections.video_calls.documents'
// User status
'databases.lumo_db.collections.users.documents'
```

## Phase 3: Architecture Changes

### NEW Services (Create These)
1. **`lib/services/chat/real_chat_service.dart`**
   - `createConversation(List<String> participantIds)`
   - `sendMessage(String conversationId, String content, MessageType type)`
   - `listenToConversation(String conversationId)`
   - `markAsRead(String messageId)`
   - `uploadMedia(File file)`

2. **`lib/services/video/webrtc_service.dart`**
   - `initiateCa ll(String receiverId)`
   - `answerCall(String callId)`
   - `rejectCall(String callId)`
   - `endCall(String callId)`
   - `handleSignaling()`

3. **`lib/services/sync/offline_sync_service.dart`**
   - Queue messages locally (Hive)
   - Sync when online
   - Conflict resolution

### MODIFY Existing
1. **`ChatProvider`** → Only manages UI state, delegates to `RealChatService`
2. **`AIStudioProvider`** → Completely separate from user chat
3. **`VideoChatProvider`** → Use `WebRTCService` instead of mock

### DELETE/ARCHIVE
- All mock chat logic
- Fake user generators
- AI-based message simulation in chat UI

## Phase 4: Implementation Checklist

### Step 1: Appwrite Setup
- [ ] Create database `lumo_db`
- [ ] Create all 4 collections with exact schema
- [ ] Set up permissions
- [ ] Create storage bucket
- [ ] Enable Realtime

### Step 2: Chat Service
- [ ] Implement `RealChatService`
- [ ] Add Hive models for offline storage
- [ ] Implement conversation creation
- [ ] Implement send message
- [ ] Implement realtime listener
- [ ] Add typing indicators

### Step 3: WebRTC Integration
- [ ] Add ICE server configuration
- [ ] Implement signaling via Appwrite
- [ ] Create call UI (incoming/outgoing)
- [ ] Handle permissions (camera/mic)
- [ ] Implement call lifecycle

### Step 4: File Sharing
- [ ] Image picker integration
- [ ] Upload to Appwrite Storage
- [ ] Generate thumbnails
- [ ] Display in chat UI

### Step 5: Offline Support
- [ ] Queue outgoing messages
- [ ] Retry logic
- [ ] Conflict resolution
- [ ] Network status detection

### Step 6: Cleanup
- [ ] Remove all mock data
- [ ] Remove AI chat from user conversations
- [ ] Fix navigation
- [ ] Update UI to show real data

## Exit Criteria (MUST PASS ALL)

### Test Case 1: User Registration & Auth
- [ ] User A can register
- [ ] User B can register
- [ ] Both appear in Appwrite `users` collection

### Test Case 2: Real-time Messaging
- [ ] User A sends message to User B
- [ ] Message appears in Appwrite `messages` collection
- [ ] User B receives message in real-time
- [ ] Read status updates

### Test Case 3: Video Calling
- [ ] User A initiates call to User B
- [ ] User B receives incoming call notification
- [ ] User B can accept/reject
- [ ] On accept: video + audio streams work
- [ ] Call status updates in Appwrite
- [ ] Call can be ended from either side

### Test Case 4: Offline Handling
- [ ] Disconnect internet on User A
- [ ] User A sends message
- [ ] Message queued locally
- [ ] Reconnect internet
- [ ] Message syncs to Appwrite

### Test Case 5: File Sharing
- [ ] User A uploads image
- [ ] Image appears in Storage bucket
- [ ] User B receives message with image
- [ ] Image displays correctly

## Non-Negotiable Rules
❌ NO mock data in production flows
❌ NO AI masquerading as users
❌ NO fake video calling UI
✅ REAL Appwrite backend
✅ REAL WebRTC P2P
✅ REAL offline-first architecture
