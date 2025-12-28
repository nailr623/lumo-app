#!/usr/bin/env node
/**
 * LUMO - Appwrite Database Auto Setup Script
 * Bu script tüm collection'ları ve bucket'ları otomatik oluşturur
 * 
 * Kullanım:
 * 1. npm install node-appwrite
 * 2. .env dosyasını düzenle
 * 3. node setup_appwrite_database.js
 */

const sdk = require('node-appwrite');
require('dotenv').config();

// Appwrite Client
const client = new sdk.Client();
const databases = new sdk.Databases(client);
const storage = new sdk.Storage(client);

// Configuration
const config = {
  endpoint: process.env.APPWRITE_ENDPOINT || 'https://cloud.appwrite.io/v1',
  projectId: process.env.APPWRITE_PROJECT_ID || 'lumo',
  apiKey: process.env.APPWRITE_API_KEY || '',
  databaseId: 'lumo_db'
};

// Initialize client
client
  .setEndpoint(config.endpoint)
  .setProject(config.projectId)
  .setKey(config.apiKey);

console.log('🚀 LUMO Appwrite Database Setup');
console.log('================================\n');

// Collection Definitions
const collections = [
  {
    id: 'users',
    name: 'Users',
    permissions: ['read("any")', 'create("users")', 'update("users")', 'delete("users")'],
    attributes: [
      { key: 'user_id', type: 'string', size: 36, required: true },
      { key: 'username', type: 'string', size: 50, required: true },
      { key: 'email', type: 'string', size: 100, required: true },
      { key: 'full_name', type: 'string', size: 100, required: false },
      { key: 'bio', type: 'string', size: 500, required: false },
      { key: 'avatar_url', type: 'string', size: 500, required: false },
      { key: 'presence', type: 'string', size: 20, required: false, default: 'offline' },
      { key: 'is_online', type: 'boolean', required: false, default: false },
      { key: 'ai_credits', type: 'integer', required: false, default: 100 },
      { key: 'created_at', type: 'datetime', required: true },
      { key: 'updated_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'username_idx', type: 'unique', attributes: ['username'] },
      { key: 'email_idx', type: 'unique', attributes: ['email'] },
      { key: 'presence_idx', type: 'key', attributes: ['presence'] }
    ]
  },
  {
    id: 'friends',
    name: 'Friends',
    permissions: ['read("users")', 'create("users")', 'update("users")', 'delete("users")'],
    attributes: [
      { key: 'user_id', type: 'string', size: 36, required: true },
      { key: 'friend_id', type: 'string', size: 36, required: true },
      { key: 'created_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'user_id_idx', type: 'key', attributes: ['user_id'] },
      { key: 'friend_id_idx', type: 'key', attributes: ['friend_id'] }
    ]
  },
  {
    id: 'friend_requests',
    name: 'Friend Requests',
    permissions: ['read("users")', 'create("users")', 'update("users")', 'delete("users")'],
    attributes: [
      { key: 'request_id', type: 'string', size: 36, required: true },
      { key: 'from_user_id', type: 'string', size: 36, required: true },
      { key: 'to_user_id', type: 'string', size: 36, required: true },
      { key: 'from_username', type: 'string', size: 50, required: true },
      { key: 'to_username', type: 'string', size: 50, required: true },
      { key: 'status', type: 'string', size: 20, required: true, default: 'pending' },
      { key: 'created_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'from_user_idx', type: 'key', attributes: ['from_user_id'] },
      { key: 'to_user_idx', type: 'key', attributes: ['to_user_id'] },
      { key: 'status_idx', type: 'key', attributes: ['status'] }
    ]
  },
  {
    id: 'conversations',
    name: 'Conversations',
    permissions: ['read("users")', 'create("users")', 'update("users")', 'delete("users")'],
    attributes: [
      { key: 'conversation_id', type: 'string', size: 36, required: true },
      { key: 'participant_1', type: 'string', size: 36, required: true },
      { key: 'participant_2', type: 'string', size: 36, required: true },
      { key: 'type', type: 'string', size: 20, required: true, default: 'direct' },
      { key: 'last_message', type: 'string', size: 1000, required: false },
      { key: 'last_message_at', type: 'datetime', required: false },
      { key: 'updated_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'participant_1_idx', type: 'key', attributes: ['participant_1'] },
      { key: 'participant_2_idx', type: 'key', attributes: ['participant_2'] },
      { key: 'updated_at_idx', type: 'key', attributes: ['updated_at'] }
    ]
  },
  {
    id: 'messages',
    name: 'Messages',
    permissions: ['read("users")', 'create("users")', 'update("users")', 'delete("users")'],
    attributes: [
      { key: 'message_id', type: 'string', size: 36, required: true },
      { key: 'conversation_id', type: 'string', size: 36, required: true },
      { key: 'sender_id', type: 'string', size: 36, required: true },
      { key: 'content', type: 'string', size: 5000, required: false },
      { key: 'media_url', type: 'string', size: 500, required: false },
      { key: 'media_type', type: 'string', size: 20, required: false },
      { key: 'is_read', type: 'boolean', required: false, default: false },
      { key: 'created_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'conversation_idx', type: 'key', attributes: ['conversation_id'] },
      { key: 'sender_idx', type: 'key', attributes: ['sender_id'] },
      { key: 'created_at_idx', type: 'key', attributes: ['created_at'] }
    ]
  },
  {
    id: 'posts',
    name: 'Posts',
    permissions: ['read("any")', 'create("users")', 'update("users")', 'delete("users")'],
    attributes: [
      { key: 'post_id', type: 'string', size: 36, required: true },
      { key: 'user_id', type: 'string', size: 36, required: true },
      { key: 'username', type: 'string', size: 50, required: true },
      { key: 'user_avatar_url', type: 'string', size: 500, required: false },
      { key: 'content', type: 'string', size: 5000, required: false },
      { key: 'media_url', type: 'string', size: 500, required: false },
      { key: 'type', type: 'string', size: 20, required: true },
      { key: 'likes', type: 'integer', required: false, default: 0 },
      { key: 'comments', type: 'integer', required: false, default: 0 },
      { key: 'created_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'user_id_idx', type: 'key', attributes: ['user_id'] },
      { key: 'created_at_idx', type: 'key', attributes: ['created_at'] },
      { key: 'likes_idx', type: 'key', attributes: ['likes'] }
    ]
  },
  {
    id: 'comments',
    name: 'Comments',
    permissions: ['read("any")', 'create("users")', 'update("users")', 'delete("users")'],
    attributes: [
      { key: 'comment_id', type: 'string', size: 36, required: true },
      { key: 'post_id', type: 'string', size: 36, required: true },
      { key: 'user_id', type: 'string', size: 36, required: true },
      { key: 'username', type: 'string', size: 50, required: true },
      { key: 'content', type: 'string', size: 1000, required: true },
      { key: 'likes', type: 'integer', required: false, default: 0 },
      { key: 'created_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'post_id_idx', type: 'key', attributes: ['post_id'] },
      { key: 'user_id_idx', type: 'key', attributes: ['user_id'] }
    ]
  },
  {
    id: 'likes',
    name: 'Likes',
    permissions: ['read("any")', 'create("users")', 'delete("users")'],
    attributes: [
      { key: 'user_id', type: 'string', size: 36, required: true },
      { key: 'post_id', type: 'string', size: 36, required: true },
      { key: 'created_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'user_id_idx', type: 'key', attributes: ['user_id'] },
      { key: 'post_id_idx', type: 'key', attributes: ['post_id'] }
    ]
  },
  {
    id: 'notifications',
    name: 'Notifications',
    permissions: ['read("users")', 'create("users")', 'update("users")', 'delete("users")'],
    attributes: [
      { key: 'notification_id', type: 'string', size: 36, required: true },
      { key: 'user_id', type: 'string', size: 36, required: true },
      { key: 'type', type: 'string', size: 30, required: true },
      { key: 'title', type: 'string', size: 100, required: true },
      { key: 'body', type: 'string', size: 500, required: true },
      { key: 'is_read', type: 'boolean', required: false, default: false },
      { key: 'created_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'user_id_idx', type: 'key', attributes: ['user_id'] },
      { key: 'is_read_idx', type: 'key', attributes: ['is_read'] },
      { key: 'created_at_idx', type: 'key', attributes: ['created_at'] }
    ]
  },
  {
    id: 'video_calls',
    name: 'Video Calls',
    permissions: ['read("users")', 'create("users")', 'update("users")', 'delete("users")'],
    attributes: [
      { key: 'call_id', type: 'string', size: 36, required: true },
      { key: 'caller_id', type: 'string', size: 36, required: true },
      { key: 'receiver_id', type: 'string', size: 36, required: true },
      { key: 'status', type: 'string', size: 20, required: true },
      { key: 'duration', type: 'integer', required: false, default: 0 },
      { key: 'created_at', type: 'datetime', required: true }
    ],
    indexes: [
      { key: 'caller_idx', type: 'key', attributes: ['caller_id'] },
      { key: 'receiver_idx', type: 'key', attributes: ['receiver_id'] },
      { key: 'status_idx', type: 'key', attributes: ['status'] }
    ]
  }
];

// Storage Buckets
const buckets = [
  { id: 'profiles', name: 'Profile Images', maxSize: 5 * 1024 * 1024, extensions: ['jpg', 'jpeg', 'png', 'gif', 'webp'] },
  { id: 'chat_media', name: 'Chat Media', maxSize: 50 * 1024 * 1024, extensions: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'mov', 'pdf'] },
  { id: 'post_media', name: 'Post Media', maxSize: 100 * 1024 * 1024, extensions: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'mov'] },
  { id: 'ai_assets', name: 'AI Generated Assets', maxSize: 100 * 1024 * 1024, extensions: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'mov'] }
];

// Helper: Wait function
const wait = (ms) => new Promise(resolve => setTimeout(resolve, ms));

// Create Database
async function createDatabase() {
  console.log('📦 Creating database...');
  try {
    await databases.create(config.databaseId, 'LUMO Database');
    console.log('✅ Database created: lumo_db\n');
  } catch (error) {
    if (error.code === 409) {
      console.log('ℹ️  Database already exists\n');
    } else {
      throw error;
    }
  }
}

// Create Collection
async function createCollection(collection) {
  console.log(`📁 Creating collection: ${collection.name}...`);
  try {
    await databases.createCollection(
      config.databaseId,
      collection.id,
      collection.name,
      collection.permissions
    );
    console.log(`✅ Collection created: ${collection.id}`);
  } catch (error) {
    if (error.code === 409) {
      console.log(`ℹ️  Collection already exists: ${collection.id}`);
    } else {
      throw error;
    }
  }
}

// Create Attribute
async function createAttribute(collectionId, attr) {
  try {
    switch (attr.type) {
      case 'string':
        await databases.createStringAttribute(
          config.databaseId,
          collectionId,
          attr.key,
          attr.size,
          attr.required,
          attr.default || null
        );
        break;
      case 'integer':
        await databases.createIntegerAttribute(
          config.databaseId,
          collectionId,
          attr.key,
          attr.required,
          null, null,
          attr.default || null
        );
        break;
      case 'boolean':
        await databases.createBooleanAttribute(
          config.databaseId,
          collectionId,
          attr.key,
          attr.required,
          attr.default || null
        );
        break;
      case 'datetime':
        await databases.createDatetimeAttribute(
          config.databaseId,
          collectionId,
          attr.key,
          attr.required
        );
        break;
    }
    console.log(`   ✓ Attribute: ${attr.key}`);
  } catch (error) {
    if (error.code === 409) {
      console.log(`   ℹ️ Attribute exists: ${attr.key}`);
    } else {
      console.log(`   ❌ Error: ${attr.key} - ${error.message}`);
    }
  }
}

// Create Index
async function createIndex(collectionId, index) {
  try {
    await databases.createIndex(
      config.databaseId,
      collectionId,
      index.key,
      index.type,
      index.attributes
    );
    console.log(`   ✓ Index: ${index.key}`);
  } catch (error) {
    if (error.code === 409) {
      console.log(`   ℹ️ Index exists: ${index.key}`);
    } else {
      console.log(`   ❌ Error: ${index.key} - ${error.message}`);
    }
  }
}

// Create Bucket
async function createBucket(bucket) {
  console.log(`🗂️  Creating bucket: ${bucket.name}...`);
  try {
    await storage.createBucket(
      bucket.id,
      bucket.name,
      ['read("any")', 'create("users")', 'update("users")', 'delete("users")'],
      false, // fileSecurity
      true,  // enabled
      bucket.maxSize,
      bucket.extensions
    );
    console.log(`✅ Bucket created: ${bucket.id}`);
  } catch (error) {
    if (error.code === 409) {
      console.log(`ℹ️  Bucket already exists: ${bucket.id}`);
    } else {
      throw error;
    }
  }
}

// Main Setup Function
async function setup() {
  try {
    // Check API Key
    if (!config.apiKey) {
      console.error('❌ APPWRITE_API_KEY is required!');
      console.log('\n📝 .env dosyasına ekleyin:');
      console.log('APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1');
      console.log('APPWRITE_PROJECT_ID=lumo');
      console.log('APPWRITE_API_KEY=your_api_key_here');
      process.exit(1);
    }

    console.log(`📡 Endpoint: ${config.endpoint}`);
    console.log(`📦 Project: ${config.projectId}\n`);

    // Create Database
    await createDatabase();

    // Create Collections
    for (const collection of collections) {
      await createCollection(collection);
      
      // Create Attributes
      console.log('   Creating attributes...');
      for (const attr of collection.attributes) {
        await createAttribute(collection.id, attr);
        await wait(500); // Rate limiting
      }
      
      // Wait for attributes to be ready
      console.log('   Waiting for attributes...');
      await wait(3000);
      
      // Create Indexes
      console.log('   Creating indexes...');
      for (const index of collection.indexes) {
        await createIndex(collection.id, index);
        await wait(500);
      }
      
      console.log('');
    }

    // Create Storage Buckets
    console.log('\n📦 Creating storage buckets...\n');
    for (const bucket of buckets) {
      await createBucket(bucket);
    }

    console.log('\n================================');
    console.log('🎉 SETUP COMPLETE!');
    console.log('================================\n');
    console.log('✅ Database: lumo_db');
    console.log(`✅ Collections: ${collections.length}`);
    console.log(`✅ Storage Buckets: ${buckets.length}`);
    console.log('\n📝 Sonraki adımlar:');
    console.log('1. Flutter .env dosyasını güncelle');
    console.log('2. flutter run ile test et');
    console.log('3. Production\'a deploy et!');

  } catch (error) {
    console.error('\n❌ Setup failed:', error.message);
    process.exit(1);
  }
}

// Run
setup();
