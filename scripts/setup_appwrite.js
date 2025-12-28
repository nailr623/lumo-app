/**
 * LUMO - Appwrite Database Setup Script
 * =====================================
 * Bu script Appwrite'da gerekli tüm collection'ları oluşturur.
 * 
 * Kullanım:
 * 1. Node.js yükleyin
 * 2. npm install node-appwrite
 * 3. Aşağıdaki değişkenleri doldurun
 * 4. node setup_appwrite.js
 */

const sdk = require('node-appwrite');

// ⚠️ BU DEĞERLERİ DOLDURUN
const APPWRITE_ENDPOINT = 'https://cloud.appwrite.io/v1';
const APPWRITE_PROJECT_ID = 'YOUR_PROJECT_ID';  // Appwrite Console'dan alın
const APPWRITE_API_KEY = 'YOUR_API_KEY';        // Project Settings > API Keys

const client = new sdk.Client();
client
    .setEndpoint(APPWRITE_ENDPOINT)
    .setProject(APPWRITE_PROJECT_ID)
    .setKey(APPWRITE_API_KEY);

const databases = new sdk.Databases(client);
const storage = new sdk.Storage(client);

const DATABASE_ID = 'lumo_db';

// Collection Definitions
const collections = [
    {
        id: 'users',
        name: 'Users',
        attributes: [
            { key: 'user_id', type: 'string', size: 36, required: true },
            { key: 'email', type: 'email', required: true },
            { key: 'username', type: 'string', size: 50, required: true },
            { key: 'full_name', type: 'string', size: 100, required: false },
            { key: 'bio', type: 'string', size: 500, required: false },
            { key: 'avatar_url', type: 'url', required: false },
            { key: 'is_online', type: 'boolean', required: false, default: false },
            { key: 'last_seen', type: 'datetime', required: false },
            { key: 'created_at', type: 'datetime', required: true },
        ],
        indexes: [
            { key: 'user_id_idx', type: 'unique', attributes: ['user_id'] },
            { key: 'username_idx', type: 'unique', attributes: ['username'] },
            { key: 'email_idx', type: 'unique', attributes: ['email'] },
        ]
    },
    {
        id: 'conversations',
        name: 'Conversations',
        attributes: [
            { key: 'conversation_id', type: 'string', size: 36, required: true },
            { key: 'participants', type: 'string', size: 1000, required: true, array: true },
            { key: 'type', type: 'string', size: 20, required: true }, // direct, group
            { key: 'last_message', type: 'string', size: 500, required: false },
            { key: 'last_message_time', type: 'datetime', required: false },
            { key: 'updated_at', type: 'datetime', required: true },
        ],
        indexes: [
            { key: 'conv_id_idx', type: 'unique', attributes: ['conversation_id'] },
        ]
    },
    {
        id: 'messages',
        name: 'Messages',
        attributes: [
            { key: 'message_id', type: 'string', size: 36, required: true },
            { key: 'conversation_id', type: 'string', size: 36, required: true },
            { key: 'sender_id', type: 'string', size: 36, required: true },
            { key: 'content', type: 'string', size: 5000, required: true },
            { key: 'type', type: 'string', size: 20, required: true }, // text, image, video, audio
            { key: 'media_url', type: 'url', required: false },
            { key: 'timestamp', type: 'datetime', required: true },
            { key: 'read_by', type: 'string', size: 1000, required: false, array: true },
            { key: 'edited', type: 'boolean', required: false, default: false },
        ],
        indexes: [
            { key: 'msg_id_idx', type: 'unique', attributes: ['message_id'] },
            { key: 'conv_idx', type: 'key', attributes: ['conversation_id'] },
        ]
    },
    {
        id: 'posts',
        name: 'Posts',
        attributes: [
            { key: 'post_id', type: 'string', size: 36, required: true },
            { key: 'user_id', type: 'string', size: 36, required: true },
            { key: 'caption', type: 'string', size: 2000, required: false },
            { key: 'media_url', type: 'url', required: false },
            { key: 'media_type', type: 'string', size: 20, required: true }, // image, video
            { key: 'likes_count', type: 'integer', required: false, default: 0 },
            { key: 'comments_count', type: 'integer', required: false, default: 0 },
            { key: 'is_ai_generated', type: 'boolean', required: false, default: false },
            { key: 'created_at', type: 'datetime', required: true },
        ],
        indexes: [
            { key: 'post_id_idx', type: 'unique', attributes: ['post_id'] },
            { key: 'user_posts_idx', type: 'key', attributes: ['user_id'] },
        ]
    },
    {
        id: 'friends',
        name: 'Friends',
        attributes: [
            { key: 'friendship_id', type: 'string', size: 36, required: true },
            { key: 'user_id', type: 'string', size: 36, required: true },
            { key: 'friend_id', type: 'string', size: 36, required: true },
            { key: 'status', type: 'string', size: 20, required: true }, // pending, accepted, blocked
            { key: 'created_at', type: 'datetime', required: true },
        ],
        indexes: [
            { key: 'friendship_idx', type: 'unique', attributes: ['friendship_id'] },
            { key: 'user_friends_idx', type: 'key', attributes: ['user_id'] },
        ]
    },
    {
        id: 'notifications',
        name: 'Notifications',
        attributes: [
            { key: 'notification_id', type: 'string', size: 36, required: true },
            { key: 'user_id', type: 'string', size: 36, required: true },
            { key: 'type', type: 'string', size: 30, required: true },
            { key: 'title', type: 'string', size: 200, required: true },
            { key: 'body', type: 'string', size: 500, required: true },
            { key: 'data', type: 'string', size: 2000, required: false },
            { key: 'is_read', type: 'boolean', required: false, default: false },
            { key: 'created_at', type: 'datetime', required: true },
        ],
        indexes: [
            { key: 'notif_id_idx', type: 'unique', attributes: ['notification_id'] },
            { key: 'user_notif_idx', type: 'key', attributes: ['user_id'] },
        ]
    },
    {
        id: 'video_calls',
        name: 'Video Calls',
        attributes: [
            { key: 'call_id', type: 'string', size: 36, required: true },
            { key: 'caller_id', type: 'string', size: 36, required: true },
            { key: 'receiver_id', type: 'string', size: 36, required: true },
            { key: 'status', type: 'string', size: 20, required: true }, // ringing, active, ended, missed
            { key: 'started_at', type: 'datetime', required: false },
            { key: 'ended_at', type: 'datetime', required: false },
            { key: 'duration', type: 'integer', required: false },
        ],
        indexes: [
            { key: 'call_id_idx', type: 'unique', attributes: ['call_id'] },
        ]
    },
];

// Storage Buckets
const buckets = [
    { id: 'profiles', name: 'Profile Images', maxFileSize: 5 * 1024 * 1024 }, // 5MB
    { id: 'chat_media', name: 'Chat Media', maxFileSize: 50 * 1024 * 1024 }, // 50MB
    { id: 'post_media', name: 'Post Media', maxFileSize: 100 * 1024 * 1024 }, // 100MB
    { id: 'ai_assets', name: 'AI Generated Assets', maxFileSize: 50 * 1024 * 1024 }, // 50MB
];

async function createDatabase() {
    try {
        console.log('📦 Creating database...');
        await databases.create(DATABASE_ID, 'Lumo Database');
        console.log('✅ Database created: ' + DATABASE_ID);
    } catch (error) {
        if (error.code === 409) {
            console.log('ℹ️ Database already exists');
        } else {
            throw error;
        }
    }
}

async function createCollection(collection) {
    try {
        console.log(`📁 Creating collection: ${collection.name}...`);
        
        await databases.createCollection(
            DATABASE_ID,
            collection.id,
            collection.name,
            [
                sdk.Permission.read(sdk.Role.any()),
                sdk.Permission.create(sdk.Role.users()),
                sdk.Permission.update(sdk.Role.users()),
                sdk.Permission.delete(sdk.Role.users()),
            ]
        );
        
        // Create attributes
        for (const attr of collection.attributes) {
            try {
                switch (attr.type) {
                    case 'string':
                        await databases.createStringAttribute(
                            DATABASE_ID, collection.id, attr.key,
                            attr.size, attr.required, attr.default || null, attr.array || false
                        );
                        break;
                    case 'email':
                        await databases.createEmailAttribute(
                            DATABASE_ID, collection.id, attr.key, attr.required
                        );
                        break;
                    case 'url':
                        await databases.createUrlAttribute(
                            DATABASE_ID, collection.id, attr.key, attr.required
                        );
                        break;
                    case 'boolean':
                        await databases.createBooleanAttribute(
                            DATABASE_ID, collection.id, attr.key, attr.required, attr.default
                        );
                        break;
                    case 'integer':
                        await databases.createIntegerAttribute(
                            DATABASE_ID, collection.id, attr.key, attr.required,
                            null, null, attr.default
                        );
                        break;
                    case 'datetime':
                        await databases.createDatetimeAttribute(
                            DATABASE_ID, collection.id, attr.key, attr.required
                        );
                        break;
                }
                console.log(`  ✓ Attribute: ${attr.key}`);
            } catch (e) {
                if (e.code !== 409) console.log(`  ⚠️ Attribute ${attr.key}: ${e.message}`);
            }
        }

        // Wait for attributes to be ready
        await new Promise(resolve => setTimeout(resolve, 2000));

        // Create indexes
        if (collection.indexes) {
            for (const idx of collection.indexes) {
                try {
                    await databases.createIndex(
                        DATABASE_ID, collection.id, idx.key, idx.type, idx.attributes
                    );
                    console.log(`  ✓ Index: ${idx.key}`);
                } catch (e) {
                    if (e.code !== 409) console.log(`  ⚠️ Index ${idx.key}: ${e.message}`);
                }
            }
        }

        console.log(`✅ Collection created: ${collection.name}`);
    } catch (error) {
        if (error.code === 409) {
            console.log(`ℹ️ Collection already exists: ${collection.name}`);
        } else {
            console.error(`❌ Error creating ${collection.name}:`, error.message);
        }
    }
}

async function createBucket(bucket) {
    try {
        console.log(`🪣 Creating bucket: ${bucket.name}...`);
        
        await storage.createBucket(
            bucket.id,
            bucket.name,
            [
                sdk.Permission.read(sdk.Role.any()),
                sdk.Permission.create(sdk.Role.users()),
                sdk.Permission.update(sdk.Role.users()),
                sdk.Permission.delete(sdk.Role.users()),
            ],
            false, // fileSecurity
            true,  // enabled
            bucket.maxFileSize
        );
        
        console.log(`✅ Bucket created: ${bucket.name}`);
    } catch (error) {
        if (error.code === 409) {
            console.log(`ℹ️ Bucket already exists: ${bucket.name}`);
        } else {
            console.error(`❌ Error creating bucket ${bucket.name}:`, error.message);
        }
    }
}

async function main() {
    console.log('🚀 LUMO Appwrite Setup Starting...\n');
    
    // Create database
    await createDatabase();
    
    // Create collections
    console.log('\n📚 Creating collections...\n');
    for (const collection of collections) {
        await createCollection(collection);
        await new Promise(resolve => setTimeout(resolve, 1000)); // Rate limiting
    }
    
    // Create storage buckets
    console.log('\n🗄️ Creating storage buckets...\n');
    for (const bucket of buckets) {
        await createBucket(bucket);
    }
    
    console.log('\n✅ LUMO Appwrite setup complete!');
    console.log('\n📋 Next steps:');
    console.log('1. Copy your Project ID to .env file');
    console.log('2. Enable Authentication methods in Appwrite Console');
    console.log('3. Deploy signaling server to Railway');
}

main().catch(console.error);
