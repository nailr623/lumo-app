# 🗄️ LUMO - Appwrite Database Schema

**Complete database structure for production deployment**

---

## 📋 DATABASE

**Database ID:** `lumo_db`

---

## 📚 COLLECTIONS

### 1. users
**Collection ID:** `users`

**Attributes:**
```json
{
  "user_id": "string (required, unique, 36)",
  "username": "string (required, unique, 50)",
  "email": "string (required, unique, 100)",
  "full_name": "string (optional, 100)",
  "bio": "string (optional, 500)",
  "avatar_url": "string (optional, 500)",
  "website": "string (optional, 200)",
  "presence": "string (default: 'offline', enum: ['online', 'offline', 'away'])",
  "is_online": "boolean (default: false)",
  "last_seen": "datetime (optional)",
  "membership_type": "string (default: 'free', enum: ['free', 'premium', 'pro'])",
  "ai_credits": "integer (default: 100)",
  "created_at": "datetime (required)",
  "updated_at": "datetime (required)"
}
```

**Indexes:**
- `username` (unique, asc)
- `email` (unique, asc)
- `presence` (asc)
- `is_online` (asc)

**Permissions:**
- Read: Any
- Create: Users
- Update: Users (own documents)
- Delete: Users (own documents)

---

### 2. friends
**Collection ID:** `friends`

**Attributes:**
```json
{
  "user_id": "string (required, 36)",
  "friend_id": "string (required, 36)",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `user_id` (asc)
- `friend_id` (asc)
- `user_id_friend_id` (unique, compound: user_id + friend_id)

**Permissions:**
- Read: Users
- Create: Users
- Update: Users (own documents)
- Delete: Users (own documents)

---

### 3. friend_requests
**Collection ID:** `friend_requests`

**Attributes:**
```json
{
  "request_id": "string (required, unique, 36)",
  "from_user_id": "string (required, 36)",
  "to_user_id": "string (required, 36)",
  "from_username": "string (required, 50)",
  "from_avatar_url": "string (optional, 500)",
  "to_username": "string (required, 50)",
  "status": "string (required, enum: ['pending', 'accepted', 'rejected', 'blocked'])",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `from_user_id` (asc)
- `to_user_id` (asc)
- `status` (asc)
- `created_at` (desc)

**Permissions:**
- Read: Users
- Create: Users
- Update: Users
- Delete: Users

---

### 4. blocked_users
**Collection ID:** `blocked_users`

**Attributes:**
```json
{
  "user_id": "string (required, 36)",
  "blocked_user_id": "string (required, 36)",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `user_id` (asc)
- `blocked_user_id` (asc)

**Permissions:**
- Read: Users (own documents)
- Create: Users
- Update: Users (own documents)
- Delete: Users (own documents)

---

### 5. conversations
**Collection ID:** `conversations`

**Attributes:**
```json
{
  "conversation_id": "string (required, unique, 36)",
  "participants": "string[] (required, array of user IDs)",
  "type": "string (required, enum: ['direct', 'group'])",
  "last_message": "string (optional, 1000)",
  "last_message_at": "datetime (optional)",
  "updated_at": "datetime (required)"
}
```

**Indexes:**
- `participants` (asc, array)
- `updated_at` (desc)

**Permissions:**
- Read: Users
- Create: Users
- Update: Users
- Delete: Users

---

### 6. messages
**Collection ID:** `messages`

**Attributes:**
```json
{
  "message_id": "string (required, unique, 36)",
  "conversation_id": "string (required, 36)",
  "sender_id": "string (required, 36)",
  "content": "string (optional, 5000)",
  "media_url": "string (optional, 500)",
  "media_type": "string (optional, enum: ['image', 'video', 'audio', 'file'])",
  "is_read": "boolean (default: false)",
  "read_at": "datetime (optional)",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `conversation_id` (asc)
- `sender_id` (asc)
- `created_at` (desc)
- `is_read` (asc)

**Permissions:**
- Read: Users
- Create: Users
- Update: Users
- Delete: Users (own documents)

---

### 7. posts
**Collection ID:** `posts`

**Attributes:**
```json
{
  "post_id": "string (required, unique, 36)",
  "user_id": "string (required, 36)",
  "username": "string (required, 50)",
  "user_avatar_url": "string (optional, 500)",
  "content": "string (optional, 5000)",
  "media_urls": "string[] (optional, array of URLs)",
  "type": "string (required, enum: ['image', 'video', 'text', 'aiGenerated'])",
  "likes": "integer (default: 0)",
  "comments": "integer (default: 0)",
  "shares": "integer (default: 0)",
  "ai_metadata": "json (optional, AI generation details)",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `user_id` (asc)
- `created_at` (desc)
- `likes` (desc)
- `type` (asc)

**Permissions:**
- Read: Any
- Create: Users
- Update: Users (own documents)
- Delete: Users (own documents)

---

### 8. comments
**Collection ID:** `comments`

**Attributes:**
```json
{
  "comment_id": "string (required, unique, 36)",
  "post_id": "string (required, 36)",
  "user_id": "string (required, 36)",
  "username": "string (required, 50)",
  "user_avatar_url": "string (optional, 500)",
  "content": "string (required, 1000)",
  "likes": "integer (default: 0)",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `post_id` (asc)
- `user_id` (asc)
- `created_at` (desc)

**Permissions:**
- Read: Any
- Create: Users
- Update: Users (own documents)
- Delete: Users (own documents)

---

### 9. likes
**Collection ID:** `likes`

**Attributes:**
```json
{
  "user_id": "string (required, 36)",
  "post_id": "string (required, 36)",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `user_id` (asc)
- `post_id` (asc)
- `user_post` (unique, compound: user_id + post_id)

**Permissions:**
- Read: Any
- Create: Users
- Update: Users (own documents)
- Delete: Users (own documents)

---

### 10. comment_likes
**Collection ID:** `comment_likes`

**Attributes:**
```json
{
  "user_id": "string (required, 36)",
  "comment_id": "string (required, 36)",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `user_id` (asc)
- `comment_id` (asc)
- `user_comment` (unique, compound: user_id + comment_id)

**Permissions:**
- Read: Any
- Create: Users
- Update: Users (own documents)
- Delete: Users (own documents)

---

### 11. notifications
**Collection ID:** `notifications`

**Attributes:**
```json
{
  "notification_id": "string (required, unique, 36)",
  "user_id": "string (required, 36)",
  "type": "string (required, enum: ['friendRequest', 'friendAccepted', 'like', 'comment', 'mention', 'message', 'videoCall', 'system'])",
  "title": "string (required, 100)",
  "body": "string (required, 500)",
  "data": "json (optional, additional data)",
  "is_read": "boolean (default: false)",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `user_id` (asc)
- `is_read` (asc)
- `created_at` (desc)
- `type` (asc)

**Permissions:**
- Read: Users (own documents)
- Create: Users
- Update: Users (own documents)
- Delete: Users (own documents)

---

### 12. video_calls
**Collection ID:** `video_calls`

**Attributes:**
```json
{
  "call_id": "string (required, unique, 36)",
  "caller_id": "string (required, 36)",
  "receiver_id": "string (required, 36)",
  "status": "string (required, enum: ['calling', 'ringing', 'connected', 'ended', 'missed'])",
  "duration": "integer (optional, seconds)",
  "started_at": "datetime (optional)",
  "ended_at": "datetime (optional)",
  "created_at": "datetime (required)"
}
```

**Indexes:**
- `caller_id` (asc)
- `receiver_id` (asc)
- `status` (asc)
- `created_at` (desc)

**Permissions:**
- Read: Users
- Create: Users
- Update: Users
- Delete: Users

---

## 🗂️ STORAGE BUCKETS

### 1. profiles
**Bucket ID:** `profiles`
**Max File Size:** 5 MB
**Allowed Extensions:** jpg, jpeg, png, gif, webp
**Permissions:**
- Read: Any
- Create: Users
- Update: Users
- Delete: Users

---

### 2. chat_media
**Bucket ID:** `chat_media`
**Max File Size:** 50 MB
**Allowed Extensions:** jpg, jpeg, png, gif, webp, mp4, mov, avi, pdf, doc, docx
**Permissions:**
- Read: Users
- Create: Users
- Update: Users
- Delete: Users

---

### 3. post_media
**Bucket ID:** `post_media`
**Max File Size:** 100 MB
**Allowed Extensions:** jpg, jpeg, png, gif, webp, mp4, mov, avi
**Permissions:**
- Read: Any
- Create: Users
- Update: Users
- Delete: Users

---

### 4. ai_assets
**Bucket ID:** `ai_assets`
**Max File Size:** 100 MB
**Allowed Extensions:** jpg, jpeg, png, gif, webp, mp4, mov
**Permissions:**
- Read: Any
- Create: Users
- Update: Users
- Delete: Users

---

## 🚀 QUICK SETUP SCRIPT

### Using Appwrite CLI

```bash
# Install Appwrite CLI
npm install -g appwrite-cli

# Login
appwrite login

# Create database
appwrite databases create \
  --databaseId lumo_db \
  --name "LUMO Database"

# Create collections (example for users)
appwrite databases createCollection \
  --databaseId lumo_db \
  --collectionId users \
  --name "Users" \
  --permissions "read(\"any\")" "create(\"users\")" "update(\"users\")" "delete(\"users\")"

# Create attributes (example for users)
appwrite databases createStringAttribute \
  --databaseId lumo_db \
  --collectionId users \
  --key user_id \
  --size 36 \
  --required true

# ... repeat for all attributes and collections
```

---

## 📝 MANUAL SETUP (Appwrite Console)

### Step 1: Create Database
1. Go to https://cloud.appwrite.io
2. Select your project
3. Databases → Create Database
4. Database ID: `lumo_db`
5. Name: "LUMO Database"

### Step 2: Create Collections
For each collection above:
1. Click "Create Collection"
2. Enter Collection ID (e.g., `users`)
3. Enter Name (e.g., "Users")
4. Click "Create"

### Step 3: Add Attributes
For each collection:
1. Open collection
2. Attributes tab → Create Attribute
3. Add all attributes from schema above
4. Set required/optional/default values

### Step 4: Create Indexes
For each collection:
1. Indexes tab → Create Index
2. Add indexes from schema above
3. Set unique/compound as needed

### Step 5: Set Permissions
For each collection:
1. Settings tab → Permissions
2. Add permissions from schema above
3. Save

### Step 6: Create Storage Buckets
1. Storage → Create Bucket
2. Enter Bucket ID (e.g., `profiles`)
3. Set max file size
4. Set allowed extensions
5. Set permissions
6. Repeat for all buckets

---

## ✅ VERIFICATION

After setup, verify:

```bash
# Test database connection
curl https://cloud.appwrite.io/v1/databases/lumo_db \
  -H "X-Appwrite-Project: YOUR_PROJECT_ID"

# Test collection
curl https://cloud.appwrite.io/v1/databases/lumo_db/collections/users \
  -H "X-Appwrite-Project: YOUR_PROJECT_ID"
```

---

## 🔐 SECURITY NOTES

1. **Never expose API keys** in client code
2. **Use Appwrite Auth** for user authentication
3. **Set proper permissions** on all collections
4. **Enable rate limiting** in Appwrite settings
5. **Use HTTPS** for all API calls
6. **Validate input** on client and server
7. **Sanitize user content** before storing

---

## 📊 ESTIMATED COSTS

### Appwrite Cloud (Free Tier)
- 75,000 requests/month
- 2 GB bandwidth/month
- 2 GB storage
- Unlimited users

### Appwrite Cloud (Pro)
- $15/month base
- Additional bandwidth: $0.10/GB
- Additional storage: $0.10/GB
- Unlimited requests

---

## 🆘 TROUBLESHOOTING

### "Collection not found"
- Check Collection ID matches exactly
- Verify database ID is correct
- Ensure collection was created

### "Permission denied"
- Check collection permissions
- Verify user is authenticated
- Check document ownership

### "Attribute not found"
- Verify attribute was created
- Check attribute key spelling
- Ensure attribute type matches

---

**🎊 Database schema ready for production!**

**Setup Time:** 30-60 minutes (manual)  
**Collections:** 12  
**Storage Buckets:** 4  
**Status:** ✅ Production Ready

---

**Last Updated:** December 27, 2025  
**Version:** 1.0.0  
**Author:** LUMO Development Team
