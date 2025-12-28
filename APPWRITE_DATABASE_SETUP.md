# Appwrite Backend Setup Guide

## Step 1: Access Appwrite Console
1. Go to https://cloud.appwrite.io (or your self-hosted instance)
2. Login or create an account
3. Create a new project named "LUMO"
4. Note the Project ID: `694a848e000ed6671554` (or your actual project ID)

## Step 2: Create Database
1. Navigate to **Databases** in the left sidebar
2. Click **Create Database**
3. Database ID: `lumo_db`
4. Database Name: `LUMO Database`

## Step 3: Create Collections

### Collection 1: `users`
**Collection ID:** `users`

**Attributes:**
| Name | Type | Size | Required | Array | Default |
|------|------|------|----------|-------|---------|
| user_id | String | 255 | ✅ Yes | No | - |
| username | String | 255 | ✅ Yes | No | - |
| email | Email | 320 | ✅ Yes | No | - |
| avatar_url | URL | 2000 | No | No | - |
| created_at | DateTime | - | ✅ Yes | No | - |
| last_seen | DateTime | - | ✅ Yes | No | - |
| status | String (Enum) | 50 | No | No | `offline` |

**Indexes:**
- `user_id_unique` (key: `user_id`, type: unique)
- `username_unique` (key: `username`, type: unique)
- `email_unique` (key: `email`, type: unique)

**Permissions:**
- Read: `role:member`
- Create: `role:member`
- Update: `user:user_id`
- Delete: `user:user_id`

### Collection 2: `conversations`
**Collection ID:** `conversations`

**Attributes:**
| Name | Type | Size | Required | Array | Default |
|------|------|------|----------|-------|---------|
| conversation_id | String | 255 | ✅ Yes | No | - |
| participants | String | 255 | ✅ Yes | ✅ Yes | - |
| type | String (Enum) | 50 | ✅ Yes | No | `direct` |
| last_message | String | 5000 | No | No | - |
| last_message_time | DateTime | - | No | No | - |
| updated_at | DateTime | - | ✅ Yes | No | - |

**Indexes:**
- `conversation_id_unique` (key: `conversation_id`, type: unique)
- `participants_index` (key: `participants`, type: fulltext)
- `updated_at_desc` (key: `updated_at`, type: DESC)

**Permissions:**
- Read: Custom (use Appwrite Function to validate participant)
- Create: `role:member`
- Update: Custom (participants only)
- Delete: Custom (participants only)

### Collection 3: `messages`
**Collection ID:** `messages`

**Attributes:**
| Name | Type | Size | Required | Array | Default |
|------|------|------|----------|-------|---------|
| message_id | String | 255 | ✅ Yes | No | - |
| conversation_id | String | 255 | ✅ Yes | No | - |
| sender_id | String | 255 | ✅ Yes | No | - |
| content | String | 10000 | ✅ Yes | No | - |
| type | String (Enum) | 50 | ✅ Yes | No | `text` |
| media_url | URL | 2000 | No | No | - |
| timestamp | DateTime | - | ✅ Yes | No | - |
| read_by | String | 255 | No | ✅ Yes | - |
| edited | Boolean | - | No | No | `false` |

**Indexes:**
- `message_id_unique` (key: `message_id`, type: unique)
- `conversation_id_index` (key: `conversation_id`, type: key)
- `timestamp_desc` (key: `timestamp`, type: DESC)
- `sender_id_index` (key: `sender_id`, type: key)

**Permissions:**
- Read: Custom (conversation participants)
- Create: `role:member`
- Update: `user:sender_id` (for editing own messages)
- Delete: `user:sender_id`

### Collection 4: `video_calls`
**Collection ID:** `video_calls`

**Attributes:**
| Name | Type | Size | Required | Array | Default |
|------|------|------|----------|-------|---------|
| call_id | String | 255 | ✅ Yes | No | - |
| caller_id | String | 255 | ✅ Yes | No | - |
| receiver_id | String | 255 | ✅ Yes | No | - |
| status | String (Enum) | 50 | ✅ Yes | No | `pending` |
| created_at | DateTime | - | ✅ Yes | No | - |
| answered_at | DateTime | - | No | No | - |
| ended_at | DateTime | - | No | No | - |
| duration | Integer | - | No | No | 0 |
| offer | String | 50000 | No | No | - |
| answer | String | 50000 | No | No | - |
| ice_candidates_caller | String | 10000 | No | ✅ Yes | - |
| ice_candidates_receiver | String | 10000 | No | ✅ Yes | - |

**Indexes:**
- `call_id_unique` (key: `call_id`, type: unique)
- `caller_id_index` (key: `caller_id`, type: key)
- `receiver_id_index` (key: `receiver_id`, type: key)
- `created_at_desc` (key: `created_at`, type: DESC)

**Permissions:**
- Read: `user:caller_id` OR `user:receiver_id`
- Create: `role:member`
- Update: `user:caller_id` OR `user:receiver_id`
- Delete: `user:caller_id` OR `user:receiver_id`

## Step 4: Create Storage Bucket
1. Navigate to **Storage** in the left sidebar
2. Click **Create Bucket**
3. Bucket ID: `chat_media`
4. Bucket Name: `Chat Media`
5. Maximum File Size: `52428800` (50MB)
6. Allowed File Extensions: `jpg, jpeg, png, gif, webp, mp4, webm, mov, pdf, doc, docx`
7. Compression: `gzip` (optional)
8. Encryption: Enabled
9. Antivirus: Enabled (if available)

**Permissions:**
- Read: `role:member`
- Create: `role:member`
- Update: `user:*` (file owner)
- Delete: `user:*` (file owner)

## Step 5: Enable Realtime
1. Navigate to **Settings** → **Realtime**
2. Enable Realtime
3. Add allowed channels:
   - `databases.lumo_db.collections.messages.documents`
   - `databases.lumo_db.collections.video_calls.documents`
   - `databases.lumo_db.collections.users.documents`

## Step 6: Configure CORS (for Web)
1. Navigate to **Settings** → **Platforms**
2. Add Web Platform
3. Name: `LUMO Web`
4. Hostname: `localhost` (and your production domain)

## Step 7: Update `.env` File
After creating the database, update your `.env` file:

```env
APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1
APPWRITE_PROJECT_ID=694a848e000ed6671554
APPWRITE_DATABASE_ID=lumo_db
APPWRITE_API_KEY=  # Only needed for server-side operations
```

## Step 8: Test Connection
Run this Flutter command to verify:

```bash
flutter test test/integration/appwrite_connection_test.dart
```

## Enum Values Reference
For attributes marked as `Enum`, use these exact values:

### `users.status`
- `online`
- `offline`  
- `away`

### `conversations.type`
- `direct`
- `group`

### `messages.type`
- `text`
- `image`
- `video`
- `file`

### `video_calls.status`
- `pending`
- `ringing`
- `active`
- `ended`
- `rejected`
- `missed`

## Security Best Practices
1. **Never expose admin API keys** in client-side code
2. Use **Appwrite Functions** for sensitive operations (e.g., validating permissions)
3. Enable **2FA** on your Appwrite account
4. Regularly review **Audit Logs** in Appwrite Console
5. Set up **Rate Limiting** to prevent abuse

## Troubleshooting
- **Permission Denied**: Check collection permissions match user roles
- **Document Not Found**: Verify database ID and collection ID are correct
- **Realtime Not Working**: Ensure channels are configured in Settings
- **Large File Upload Fails**: Check bucket max file size setting

## Next Steps
After completing this setup:
1. Run the app and create a test user
2. Verify user document appears in `users` collection
3. Test sending a message
4. Monitor Realtime events in Appwrite Console
