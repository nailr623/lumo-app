# Appwrite Setup Guide

## 1. Project Creation
1. Go to [Appwrite Cloud](https://cloud.appwrite.io) or your self-hosted instance.
2. Create a new project named "LUMO Chat".
3. Copy the **Project ID** and **Endpoint**.
4. Update `lib/config/appwrite_config.dart` or `.env` with these values.

## 2. Platform Setup
### Android
1. Add Android platform in Appwrite Console.
2. Package Name: `com.example.app` (or your actual package name).
3. **Important:** No `google-services.json` needed for pure Appwrite, but if you use Firebase/Google Auth, configure it.

### iOS
1. Add iOS platform.
2. Bundle ID: `com.example.app`.

### Web
1. Add Web platform.
2. Hostname: `localhost` or your domain.

## 3. Database & Collections
Create the following structure in your Appwrite Database (`databaseId`):

### A. Users Collection (`users`)
- `userId` (string, 36 chars) - Primary Key logic
- `username` (string, 64)
- `email` (email) (optional if privacy focused)
- `avatarUrl` (url)
- `isOnline` (boolean)
- `lastSeen` (datetime)
- ` publicKey` (string, 1024) - For E2E encryption

### B. Conversations Collection (`conversations`)
- `conversationId` (string, 255)
- `participants` (string array) - Users IDs
- `lastMessage` (string, 1000)
- `lastMessageTime` (datetime)
- `type` (enum/string: 'direct', 'group')

### C. Messages Collection (`messages`)
- `conversationId` (string, 255) - Index this!
- `senderId` (string, 36)
- `content` (string, 5000)
- `timestamp` (datetime)
- `status` (enum: 'sent', 'delivered', 'read')
- `type` (enum: 'text', 'image', 'audio')

## 4. Storage Buckets
Create a bucket named `default`:
- Permissions: 
  - Read: Any (*) or Users
  - Write: Users
- File limits: 10MB (images), 50MB (video)

## 5. Security Rules (RLS)
- **Users**: Users can read all, update own.
- **Messages**: Users can read if in `participants`, create if in `participants`.

## 6. Realtime
- The app uses `realtime` endpoint to listen to `messages` and `conversations`. Ensure your network allows WebSocket connections (wss://).
