/**
 * WebRTC Signaling Server with Random Matching (Azar/Ome TV style)
 * Features:
 * - Random user matching
 * - WebRTC signaling
 * - Queue management
 * - Gender filtering (optional)
 * 
 * Deploy this to: Railway, Render, Heroku, or any Node.js hosting
 */

const WebSocket = require('ws');
const http = require('http');

const PORT = process.env.PORT || 8080;

// Create HTTP server
const server = http.createServer((req, res) => {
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
const wss = new WebSocket.Server({ server });

// Store connected clients
const clients = new Map(); // userId -> { ws, gender, country }

// Waiting queue for random matching
const waitingQueue = []; // Array of userIds waiting for match

// Active calls tracking
const activeCalls = new Map(); // userId -> partnerId

// Helper: Find random match
function findRandomMatch(userId, userGender) {
  // Filter out the requesting user
  const availableUsers = waitingQueue.filter(id => id !== userId);
  
  if (availableUsers.length === 0) {
    return null;
  }

  // Random selection (can add gender filtering here)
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

wss.on('connection', (ws) => {
  console.log('📱 New client connected');
  
  let userId = null;

  ws.on('message', (message) => {
    try {
      const data = JSON.parse(message);
      console.log(`📨 Received: ${data.type} from ${data.from || userId || 'unknown'}`);

      switch (data.type) {
        case 'register':
          // Register user with metadata
          userId = data.userId;
          clients.set(userId, {
            ws: ws,
            gender: data.gender || 'any',
            country: data.country || 'unknown',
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
