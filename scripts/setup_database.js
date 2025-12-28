/**
 * Appwrite Database Setup Script
 * 
 * This script automatically creates all required collections and indexes
 * for the LUMO application in Appwrite.
 * 
 * Usage:
 *   node setup_database.js
 * 
 * Before running:
 *   1. Set environment variables or edit the config below
 *   2. npm install node-appwrite
 */

const sdk = require('node-appwrite');

// ============================================
// CONFIGURATION - Edit these values
// ============================================
const config = {
  endpoint: process.env.APPWRITE_ENDPOINT || 'https://fra.cloud.appwrite.io/v1',
  projectId: process.env.APPWRITE_PROJECT_ID || '694a848e000ed6671554',
  apiKey: process.env.APPWRITE_API_KEY || 'YOUR_API_KEY_HERE', // Get from Appwrite Console → Settings → API Keys
  databaseId: 'lumo_db',
};

// Initialize Appwrite client
const client = new sdk.Client();
client
  .setEndpoint(config.endpoint)
  .setProject(config.projectId)
  .setKey(config.apiKey);

const databases = new sdk.Databases(client);
const storage = new sdk.Storage(client);

// ============================================
// COLLECTION DEFINITIONS
// ============================================
const collections = [
  {
    id: 'users',
    name: 'Users',
    attributes: [
      { type: 'string', key: 'user_id', size: 36, required: true },
      { type: 'string', key: 'username', size: 50, required: true },
      { type: 'string', key: 'email', size: 100, required: true },
      { type: 'string', key: 'full_name', size: 100, required: false },
      { type: 'string', key: 'bio', size: 500, required: false },
      { type: 'string', key: 'avatar_url', size: 500, required: false },
      { type: 'string', key: 'website', size: 200, required: false },
      { type: 'string', key: 'presence', size: 20, required: false, default: 'offline' },
      { type: 'boolean', key: 'is_online', required: false, default: false },
      { type: 'datetime', key: 'last_seen', required: false },
      { type: 'string', key: 'membership_type', size: 20, required: false, default: 'free' },
      { type: 'integer', key: 'ai_credits', required: false, default: 100 },
      { type: 'datetime', key: 'created_at', required: true },
      { type: 'datetime', key: 'updated_at', required: true },
    ],
    indexes: [
      { key: 'idx_username', type: 'unique', attributes: ['username'] },
      { key: 'idx_email', type: 'unique', attributes: ['email'] },
      { key: 'idx_is_online', type: 'key', attributes: ['is_online'] },
    ],
  },
  {
    id: 'friends',
    name: 'Friends',
    attributes: [
      { type: 'string', key: 'user_id', size: 36, required: true },
      { type: 'string', key: 'friend_id', size: 36, required: true },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_user_id', type: 'key', attributes: ['user_id'] },
      { key: 'idx_friend_id', type: 'key', attributes: ['friend_id'] },
    ],
  },
  {
    id: 'friend_requests',
    name: 'Friend Requests',
    attributes: [
      { type: 'string', key: 'request_id', size: 36, required: true },
      { type: 'string', key: 'from_user_id', size: 36, required: true },
      { type: 'string', key: 'to_user_id', size: 36, required: true },
      { type: 'string', key: 'from_username', size: 50, required: true },
      { type: 'string', key: 'from_avatar_url', size: 500, required: false },
      { type: 'string', key: 'to_username', size: 50, required: true },
      { type: 'string', key: 'status', size: 20, required: true },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_to_user', type: 'key', attributes: ['to_user_id'] },
      { key: 'idx_status', type: 'key', attributes: ['status'] },
    ],
  },
  {
    id: 'blocked_users',
    name: 'Blocked Users',
    attributes: [
      { type: 'string', key: 'user_id', size: 36, required: true },
      { type: 'string', key: 'blocked_user_id', size: 36, required: true },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_user_id', type: 'key', attributes: ['user_id'] },
    ],
  },
  {
    id: 'conversations',
    name: 'Conversations',
    attributes: [
      { type: 'string', key: 'conversation_id', size: 36, required: true },
      { type: 'string', key: 'type', size: 20, required: true },
      { type: 'string', key: 'last_message', size: 1000, required: false },
      { type: 'datetime', key: 'last_message_at', required: false },
      { type: 'datetime', key: 'updated_at', required: true },
    ],
    indexes: [
      { key: 'idx_updated', type: 'key', attributes: ['updated_at'] },
    ],
  },
  {
    id: 'messages',
    name: 'Messages',
    attributes: [
      { type: 'string', key: 'message_id', size: 36, required: true },
      { type: 'string', key: 'conversation_id', size: 36, required: true },
      { type: 'string', key: 'sender_id', size: 36, required: true },
      { type: 'string', key: 'content', size: 5000, required: false },
      { type: 'string', key: 'media_url', size: 500, required: false },
      { type: 'string', key: 'media_type', size: 20, required: false },
      { type: 'boolean', key: 'is_read', required: false, default: false },
      { type: 'datetime', key: 'read_at', required: false },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_conversation', type: 'key', attributes: ['conversation_id'] },
      { key: 'idx_created', type: 'key', attributes: ['created_at'] },
    ],
  },
  {
    id: 'posts',
    name: 'Posts',
    attributes: [
      { type: 'string', key: 'post_id', size: 36, required: true },
      { type: 'string', key: 'user_id', size: 36, required: true },
      { type: 'string', key: 'username', size: 50, required: true },
      { type: 'string', key: 'user_avatar_url', size: 500, required: false },
      { type: 'string', key: 'content', size: 5000, required: false },
      { type: 'string', key: 'type', size: 20, required: true },
      { type: 'integer', key: 'likes', required: false, default: 0 },
      { type: 'integer', key: 'comments', required: false, default: 0 },
      { type: 'integer', key: 'shares', required: false, default: 0 },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_user', type: 'key', attributes: ['user_id'] },
      { key: 'idx_created', type: 'key', attributes: ['created_at'] },
      { key: 'idx_likes', type: 'key', attributes: ['likes'] },
    ],
  },
  {
    id: 'comments',
    name: 'Comments',
    attributes: [
      { type: 'string', key: 'comment_id', size: 36, required: true },
      { type: 'string', key: 'post_id', size: 36, required: true },
      { type: 'string', key: 'user_id', size: 36, required: true },
      { type: 'string', key: 'username', size: 50, required: true },
      { type: 'string', key: 'user_avatar_url', size: 500, required: false },
      { type: 'string', key: 'content', size: 1000, required: true },
      { type: 'integer', key: 'likes', required: false, default: 0 },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_post', type: 'key', attributes: ['post_id'] },
      { key: 'idx_created', type: 'key', attributes: ['created_at'] },
    ],
  },
  {
    id: 'likes',
    name: 'Likes',
    attributes: [
      { type: 'string', key: 'user_id', size: 36, required: true },
      { type: 'string', key: 'post_id', size: 36, required: true },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_user', type: 'key', attributes: ['user_id'] },
      { key: 'idx_post', type: 'key', attributes: ['post_id'] },
    ],
  },
  {
    id: 'comment_likes',
    name: 'Comment Likes',
    attributes: [
      { type: 'string', key: 'user_id', size: 36, required: true },
      { type: 'string', key: 'comment_id', size: 36, required: true },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_user', type: 'key', attributes: ['user_id'] },
      { key: 'idx_comment', type: 'key', attributes: ['comment_id'] },
    ],
  },
  {
    id: 'notifications',
    name: 'Notifications',
    attributes: [
      { type: 'string', key: 'notification_id', size: 36, required: true },
      { type: 'string', key: 'user_id', size: 36, required: true },
      { type: 'string', key: 'type', size: 30, required: true },
      { type: 'string', key: 'title', size: 100, required: true },
      { type: 'string', key: 'body', size: 500, required: true },
      { type: 'boolean', key: 'is_read', required: false, default: false },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_user', type: 'key', attributes: ['user_id'] },
      { key: 'idx_is_read', type: 'key', attributes: ['is_read'] },
      { key: 'idx_created', type: 'key', attributes: ['created_at'] },
    ],
  },
  {
    id: 'video_calls',
    name: 'Video Calls',
    attributes: [
      { type: 'string', key: 'call_id', size: 36, required: true },
      { type: 'string', key: 'caller_id', size: 36, required: true },
      { type: 'string', key: 'receiver_id', size: 36, required: true },
      { type: 'string', key: 'status', size: 20, required: true },
      { type: 'integer', key: 'duration', required: false },
      { type: 'datetime', key: 'started_at', required: false },
      { type: 'datetime', key: 'ended_at', required: false },
      { type: 'datetime', key: 'created_at', required: true },
    ],
    indexes: [
      { key: 'idx_caller', type: 'key', attributes: ['caller_id'] },
      { key: 'idx_receiver', type: 'key', attributes: ['receiver_id'] },
      { key: 'idx_status', type: 'key', attributes: ['status'] },
    ],
  },
];

// ============================================
// STORAGE BUCKET DEFINITIONS
// ============================================
const buckets = [
  {
    id: 'profiles',
    name: 'Profile Images',
    maximumFileSize: 5 * 1024 * 1024, // 5 MB
    allowedFileExtensions: ['jpg', 'jpeg', 'png', 'gif', 'webp'],
    fileSecurity: true,
  },
  {
    id: 'chat_media',
    name: 'Chat Media',
    maximumFileSize: 50 * 1024 * 1024, // 50 MB
    allowedFileExtensions: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'mov', 'pdf'],
    fileSecurity: true,
  },
  {
    id: 'post_media',
    name: 'Post Media',
    maximumFileSize: 100 * 1024 * 1024, // 100 MB
    allowedFileExtensions: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'mov'],
    fileSecurity: false, // Public posts
  },
  {
    id: 'ai_assets',
    name: 'AI Generated Assets',
    maximumFileSize: 100 * 1024 * 1024, // 100 MB
    allowedFileExtensions: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'mov'],
    fileSecurity: false,
  },
];

// ============================================
// SETUP FUNCTIONS
// ============================================

async function createDatabase() {
  console.log('📦 Creating database...');
  try {
    await databases.create(config.databaseId, 'LUMO Database');
    console.log('✅ Database created: ' + config.databaseId);
  } catch (error) {
    if (error.code === 409) {
      console.log('ℹ️ Database already exists');
    } else {
      throw error;
    }
  }
}

async function createCollection(collection) {
  console.log(`📁 Creating collection: ${collection.name}...`);
  
  try {
    await databases.createCollection(
      config.databaseId,
      collection.id,
      collection.name,
      [
        sdk.Permission.read(sdk.Role.any()),
        sdk.Permission.create(sdk.Role.users()),
        sdk.Permission.update(sdk.Role.users()),
        sdk.Permission.delete(sdk.Role.users()),
      ]
    );
    console.log(`✅ Collection created: ${collection.id}`);
  } catch (error) {
    if (error.code === 409) {
      console.log(`ℹ️ Collection already exists: ${collection.id}`);
      return;
    } else {
      throw error;
    }
  }

  // Create attributes
  for (const attr of collection.attributes) {
    try {
      console.log(`  📝 Creating attribute: ${attr.key}`);
      
      switch (attr.type) {
        case 'string':
          await databases.createStringAttribute(
            config.databaseId,
            collection.id,
            attr.key,
            attr.size || 255,
            attr.required || false,
            attr.default || null,
            attr.array || false
          );
          break;
        case 'integer':
          await databases.createIntegerAttribute(
            config.databaseId,
            collection.id,
            attr.key,
            attr.required || false,
            attr.min || null,
            attr.max || null,
            attr.default || null,
            attr.array || false
          );
          break;
        case 'boolean':
          await databases.createBooleanAttribute(
            config.databaseId,
            collection.id,
            attr.key,
            attr.required || false,
            attr.default || null,
            attr.array || false
          );
          break;
        case 'datetime':
          await databases.createDatetimeAttribute(
            config.databaseId,
            collection.id,
            attr.key,
            attr.required || false,
            attr.default || null,
            attr.array || false
          );
          break;
      }
      
      // Wait for attribute to be created
      await new Promise(resolve => setTimeout(resolve, 1000));
    } catch (error) {
      if (error.code === 409) {
        console.log(`  ℹ️ Attribute already exists: ${attr.key}`);
      } else {
        console.error(`  ❌ Failed to create attribute ${attr.key}: ${error.message}`);
      }
    }
  }

  // Wait for all attributes to be ready
  console.log('  ⏳ Waiting for attributes to be ready...');
  await new Promise(resolve => setTimeout(resolve, 5000));

  // Create indexes
  for (const index of collection.indexes || []) {
    try {
      console.log(`  📊 Creating index: ${index.key}`);
      await databases.createIndex(
        config.databaseId,
        collection.id,
        index.key,
        index.type,
        index.attributes
      );
    } catch (error) {
      if (error.code === 409) {
        console.log(`  ℹ️ Index already exists: ${index.key}`);
      } else {
        console.error(`  ❌ Failed to create index ${index.key}: ${error.message}`);
      }
    }
  }
}

async function createBucket(bucket) {
  console.log(`🪣 Creating bucket: ${bucket.name}...`);
  
  try {
    await storage.createBucket(
      bucket.id,
      bucket.name,
      [
        sdk.Permission.read(sdk.Role.any()),
        sdk.Permission.create(sdk.Role.users()),
        sdk.Permission.update(sdk.Role.users()),
        sdk.Permission.delete(sdk.Role.users()),
      ],
      bucket.fileSecurity || false,
      true, // enabled
      bucket.maximumFileSize,
      bucket.allowedFileExtensions
    );
    console.log(`✅ Bucket created: ${bucket.id}`);
  } catch (error) {
    if (error.code === 409) {
      console.log(`ℹ️ Bucket already exists: ${bucket.id}`);
    } else {
      console.error(`❌ Failed to create bucket ${bucket.id}: ${error.message}`);
    }
  }
}

// ============================================
// MAIN EXECUTION
// ============================================

async function main() {
  console.log('🚀 LUMO Database Setup Script');
  console.log('================================');
  console.log(`Endpoint: ${config.endpoint}`);
  console.log(`Project: ${config.projectId}`);
  console.log(`Database: ${config.databaseId}`);
  console.log('================================\n');

  if (config.apiKey === 'YOUR_API_KEY_HERE') {
    console.error('❌ Please set your APPWRITE_API_KEY environment variable or edit the config');
    console.log('\nHow to get API Key:');
    console.log('1. Go to https://cloud.appwrite.io');
    console.log('2. Select your project');
    console.log('3. Settings → API Keys → Create Key');
    console.log('4. Give it all permissions');
    console.log('5. Copy the key and set it in this script\n');
    process.exit(1);
  }

  try {
    // Create database
    await createDatabase();
    console.log('');

    // Create collections
    for (const collection of collections) {
      await createCollection(collection);
      console.log('');
    }

    // Create storage buckets
    for (const bucket of buckets) {
      await createBucket(bucket);
    }

    console.log('\n================================');
    console.log('✅ Database setup complete!');
    console.log('================================');
    console.log('\nCreated:');
    console.log(`  📦 1 Database: ${config.databaseId}`);
    console.log(`  📁 ${collections.length} Collections`);
    console.log(`  🪣 ${buckets.length} Storage Buckets`);
    console.log('\nYour LUMO app is ready to use!');
  } catch (error) {
    console.error('\n❌ Setup failed:', error.message);
    process.exit(1);
  }
}

main();
