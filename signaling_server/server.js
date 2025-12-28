/**
 * WebRTC Signaling Server with Random Matching (Azar/Ome TV style)
 * Features:
 * - Random user matching
 * - WebRTC signaling
 * - Queue management
 * - Gender filtering (optional)
 * - Rate limiting & security
 * 
 * Deploy this to: Railway, Render, Heroku, or any Node.js hosting
 */

const WebSocket = require('ws');
const http = require('http');

const PORT = process.env.PORT || 8080;

// ============ SECURITY: Rate Limiting ============
const rateLimits = new Map(); // ip -> { count, resetTime }
const MAX_CONNECTIONS_PER_IP = 5;
const MAX_MESSAGES_PER_MINUTE = 60;
const RATE_LIMIT_WINDOW = 60000; // 1 minute

function checkRateLimit(ip, type = 'message') {
  const now = Date.now();
  const key = `${ip}:${type}`;
  const limit = rateLimits.get(key);
  
  if (!limit || now > limit.resetTime) {
    rateLimits.set(key, { count: 1, resetTime: now + RATE_LIMIT_WINDOW });
    return true;
  }
  
  const maxLimit = type === 'connection' ? MAX_CONNECTIONS_PER_IP : MAX_MESSAGES_PER_MINUTE;
  if (limit.count >= maxLimit) {
    return false;
  }
  
  limit.count++;
  return true;
}

// ============ SECURITY: Input Validation ============
const VALID_MESSAGE_TYPES = ['register', 'find-match', 'cancel-search', 'next-match', 'offer', 'answer', 'ice-candidate', 'end-call'];
const MAX_MESSAGE_SIZE = 65536; // 64KB max for SDP
const USER_ID_PATTERN = /^[a-zA-Z0-9_-]{1,64}$/;

function validateMessage(data) {
  if (!data || typeof data !== 'object') return false;
  if (!data.type || !VALID_MESSAGE_TYPES.includes(data.type)) return false;
  if (data.userId && !USER_ID_PATTERN.test(data.userId)) return false;
  if (data.to && !USER_ID_PATTERN.test(data.to)) return false;
  return true;
}

function sanitizeString(str, maxLength = 100) {
  if (typeof str !== 'string') return '';
  return str.slice(0, maxLength).replace(/[<>\"'&]/g, '');
}

// Create HTTP server
const server = http.createServer((req, res) => {
  // Security headers
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('X-XSS-Protection', '1; mode=block');
  
  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ 
      status: 'ok', 
      clients: clients.size,
      waiting: waitingQueue.length,
      active_calls: activeCalls.size / 2
    }));
  } else {
    res.writeHead(200, { 'Content-Type': 'text/plain' });
    res.end('LUMO Random Video Chat Server - Azar/Ome TV Style');
  }
});

// Create WebSocket server
const wss = new WebSocket.Server({ 
  server,
  maxPayload: MAX_MESSAGE_SIZE, // Limit message size
});

// Store connected clients
const clients = new Map(); // userId -> { ws, gender, country, ip }

// Waiting queue for random matching
const waitingQueue = []; // Array of userIds waiting for match

// Active calls tracking
const activeCalls = new Map(); // userId -> partnerId

// Clean up rate limits periodically
setInterval(() => {
  const now = Date.now();
  for (const [key, limit] of rateLimits.entries()) {
    if (now > limit.resetTime) {
      rateLimits.delete(key);
    }
  }
}, 60000);

// Helper: Find random match with optional gender filtering
function findRandomMatch(userId, userGender = 'any') {
  // Filter out the requesting user
  let availableUsers = waitingQueue.filter(id => id !== userId);
  
  // Optional: Gender-based filtering
  if (userGender && userGender !== 'any') {
    const genderFiltered = availableUsers.filter(id => {
      const client = clients.get(id);
      return client && (client.gender === 'any' || client.gender !== userGender);
    });
    if (genderFiltered.length > 0) {
      availableUsers = genderFiltered;
    }
  }
  
  if (availableUsers.length === 0) {
    return null;
  }

  // Random selection
  const randomIndex = Math.floor(Math.random() * availableUsers.length);
  return availableUsers[randomIndex];
}

// Helper: Remove from waiting queue
function removeFromQueue(userId) {
  const index = waitingQueue.indexOf(userId);
  if (index > -1) {
    waitingQueue.splice(index, 1);
  }
}

// Helper: Send to user
function sendToUser(userId, data) {
  const client = clients.get(userId);
  if (client && client.ws.readyState === WebSocket.OPEN) {
    client.ws.send(JSON.stringify(data));
    return true;
  }
  return false;
}

wss.on('connection', (ws, req) => {
  // Get client IP for rate limiting
  const ip = req.headers['x-forwarded-for']?.split(',')[0]?.trim() || 
             req.socket.remoteAddress || 
             'unknown';
  
  // Check connection rate limit
  if (!checkRateLimit(ip, 'connection')) {
    console.log(`🚫 Rate limit exceeded for IP: ${ip}`);
    ws.close(1008, 'Rate limit exceeded');
    return;
  }
  
  console.log(`📱 New client connected from ${ip}`);
  
  let userId = null;

  ws.on('message', (message) => {
    try {
      // Check message rate limit
      if (!checkRateLimit(ip, 'message')) {
        ws.send(JSON.stringify({
          type: 'error',
          message: 'Rate limit exceeded. Please slow down.',
        }));
        return;
      }
      
      // Check message size
      if (message.length > MAX_MESSAGE_SIZE) {
        ws.send(JSON.stringify({
          type: 'error',
          message: 'Message too large',
        }));
        return;
      }
      
      const data = JSON.parse(message);
      
      // Validate message structure
      if (!validateMessage(data)) {
        console.log(`⚠️ Invalid message from ${ip}`);
        ws.send(JSON.stringify({
          type: 'error',
          message: 'Invalid message format',
        }));
        return;
      }
      
      console.log(`📨 Received: ${data.type} from ${data.from || userId || 'unknown'}`);

      switch (data.type) {
        case 'register':
          // Register user with metadata
          userId = sanitizeString(data.userId, 64);
          if (!userId || !USER_ID_PATTERN.test(userId)) {
            ws.send(JSON.stringify({
              type: 'error',
              message: 'Invalid user ID',
            }));
            return;
          }
          
          clients.set(userId, {
            ws: ws,
            gender: sanitizeString(data.gender || 'any', 10),
            country: sanitizeString(data.country || 'unknown', 50),
            ip: ip,
          });
          console.log(`✅ User registered: ${userId} (${data.gender || 'any'})`);
          
          // Send confirmation
          ws.send(JSON.stringify({
            type: 'registered',
            userId: userId,
          }));
          break;

        case 'find-match':
          // Add to waiting queue
          if (!waitingQueue.includes(userId)) {
            waitingQueue.push(userId);
            console.log(`🔍 User ${userId} looking for match... (Queue: ${waitingQueue.length})`);
          }

          // Try to find a match
          const userInfo = clients.get(userId);
          const matchId = findRandomMatch(userId, userInfo?.gender);

          if (matchId) {
            // Match found!
            removeFromQueue(userId);
            removeFromQueue(matchId);

            // Track active call
            activeCalls.set(userId, matchId);
            activeCalls.set(matchId, userId);

            console.log(`🎉 Match found: ${userId} <-> ${matchId}`);

            // Notify both users
            sendToUser(userId, {
              type: 'match-found',
              partnerId: matchId,
              initiator: true, // This user should create offer
            });

            sendToUser(matchId, {
              type: 'match-found',
              partnerId: userId,
              initiator: false, // This user waits for offer
            });
          } else {
            // No match yet, stay in queue
            ws.send(JSON.stringify({
              type: 'searching',
              queuePosition: waitingQueue.indexOf(userId) + 1,
            }));
          }
          break;

        case 'cancel-search':
          // Remove from queue
          removeFromQueue(userId);
          console.log(`❌ User ${userId} cancelled search`);
          
          ws.send(JSON.stringify({
            type: 'search-cancelled',
          }));
          break;

        case 'next-match':
          // End current call and find new match
          const currentPartner = activeCalls.get(userId);
          if (currentPartner) {
            // Notify partner
            sendToUser(currentPartner, {
              type: 'partner-next',
              message: 'Partner moved to next match',
            });

            // Clean up active call
            activeCalls.delete(userId);
            activeCalls.delete(currentPartner);
          }

          // Add back to queue
          if (!waitingQueue.includes(userId)) {
            waitingQueue.push(userId);
          }

          // Try to find new match immediately
          const newMatchId = findRandomMatch(userId, clients.get(userId)?.gender);
          
          if (newMatchId) {
            removeFromQueue(userId);
            removeFromQueue(newMatchId);

            activeCalls.set(userId, newMatchId);
            activeCalls.set(newMatchId, userId);

            console.log(`🔄 New match: ${userId} <-> ${newMatchId}`);

            sendToUser(userId, {
              type: 'match-found',
              partnerId: newMatchId,
              initiator: true,
            });

            sendToUser(newMatchId, {
              type: 'match-found',
              partnerId: userId,
              initiator: false,
            });
          } else {
            ws.send(JSON.stringify({
              type: 'searching',
              queuePosition: waitingQueue.indexOf(userId) + 1,
            }));
          }
          break;

        case 'offer':
        case 'answer':
        case 'ice-candidate':
          // Forward WebRTC signaling to partner
          const targetUserId = data.to;
          const success = sendToUser(targetUserId, data);

          if (!success) {
            console.log(`⚠️ Target user not found: ${targetUserId}`);
            ws.send(JSON.stringify({
              type: 'error',
              message: 'Partner disconnected',
            }));
          }
          break;

        case 'end-call':
          // End call with current partner
          const partnerId = activeCalls.get(userId);
          if (partnerId) {
            sendToUser(partnerId, {
              type: 'call-ended',
              reason: 'Partner ended call',
            });

            activeCalls.delete(userId);
            activeCalls.delete(partnerId);
          }

          removeFromQueue(userId);
          console.log(`📴 Call ended by: ${userId}`);
          break;

        default:
          console.log(`⚠️ Unknown message type: ${data.type}`);
      }
    } catch (error) {
      console.error('❌ Error processing message:', error);
    }
  });

  ws.on('close', () => {
    if (userId) {
      // Clean up on disconnect
      const partnerId = activeCalls.get(userId);
      if (partnerId) {
        sendToUser(partnerId, {
          type: 'partner-disconnected',
          message: 'Partner disconnected',
        });
        activeCalls.delete(partnerId);
      }

      activeCalls.delete(userId);
      removeFromQueue(userId);
      clients.delete(userId);
      
      console.log(`👋 User disconnected: ${userId}`);
    } else {
      console.log('👋 Client disconnected');
    }
  });

  ws.on('error', (error) => {
    console.error('❌ WebSocket error:', error);
  });
});

server.listen(PORT, () => {
  console.log(`🚀 Signaling server running on port ${PORT}`);
  console.log(`📡 WebSocket endpoint: ws://localhost:${PORT}`);
  console.log(`🏥 Health check: http://localhost:${PORT}/health`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('📴 SIGTERM received, closing server...');
  server.close(() => {
    console.log('✅ Server closed');
    process.exit(0);
  });
});
