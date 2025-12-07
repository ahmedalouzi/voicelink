const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');

const app = express();
app.use(cors());

const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: "*", // In production, specify your Flutter app's origin
    methods: ["GET", "POST"]
  }
});

// Store active rooms and users
const rooms = new Map(); // roomId -> Set of socketIds
const users = new Map(); // socketId -> { roomId, userId }

// Random matching queue (Azar/Omegle style)
const matchingQueue = []; // Array of { socketId, userId, preferences }
const activeMatches = new Map(); // socketId -> matchedSocketId

// Helper functions
function getRoomUsers(roomId) {
  const room = rooms.get(roomId);
  return room ? Array.from(room) : [];
}

function addUserToRoom(socketId, roomId, userId) {
  if (!rooms.has(roomId)) {
    rooms.set(roomId, new Set());
  }
  rooms.get(roomId).add(socketId);
  users.set(socketId, { roomId, userId });
}

function removeUserFromRoom(socketId) {
  const user = users.get(socketId);
  if (user) {
    const room = rooms.get(user.roomId);
    if (room) {
      room.delete(socketId);
      if (room.size === 0) {
        rooms.delete(user.roomId);
      }
    }
    users.delete(socketId);
  }
}

function getOtherUsersInRoom(socketId, roomId) {
  const room = rooms.get(roomId);
  if (!room) return [];
  return Array.from(room).filter(id => id !== socketId);
}

// Socket.IO connection handling
io.on('connection', (socket) => {
  console.log(`User connected: ${socket.id}`);

  // Join room
  socket.on('join-room', (data) => {
    const { roomId, userId } = data;
    
    if (!roomId || !userId) {
      socket.emit('error', { message: 'roomId and userId are required' });
      return;
    }

    console.log(`User ${userId} (${socket.id}) joining room: ${roomId}`);
    
    // Leave previous room if any
    removeUserFromRoom(socket.id);
    
    // Join new room
    addUserToRoom(socket.id, roomId, userId);
    socket.join(roomId);

    // Notify user of successful join
    socket.emit('joined-room', { roomId, userId });

    // Get other users in the room
    const otherUsers = getOtherUsersInRoom(socket.id, roomId);
    
    if (otherUsers.length > 0) {
      // Notify existing users about new user
      socket.to(roomId).emit('user-joined', {
        userId,
        socketId: socket.id
      });

      // Notify new user about existing users
      otherUsers.forEach(otherSocketId => {
        const otherUser = users.get(otherSocketId);
        if (otherUser) {
          socket.emit('user-joined', {
            userId: otherUser.userId,
            socketId: otherSocketId
          });
        }
      });
    }

    console.log(`Room ${roomId} now has ${rooms.get(roomId).size} users`);
  });

  // Handle WebRTC offer
  socket.on('offer', (data) => {
    const { offer, roomId, targetSocketId } = data;
    const user = users.get(socket.id);

    if (!user || user.roomId !== roomId) {
      socket.emit('error', { message: 'Not in the specified room' });
      return;
    }

    console.log(`Offer from ${socket.id} to ${targetSocketId || 'all'} in room ${roomId}`);

    if (targetSocketId) {
      // Send to specific user
      socket.to(targetSocketId).emit('offer', {
        offer,
        fromSocketId: socket.id,
        fromUserId: user.userId,
        roomId
      });
    } else {
      // Broadcast to all other users in room
      socket.to(roomId).emit('offer', {
        offer,
        fromSocketId: socket.id,
        fromUserId: user.userId,
        roomId
      });
    }
  });

  // Handle WebRTC answer
  socket.on('answer', (data) => {
    const { answer, roomId, targetSocketId } = data;
    const user = users.get(socket.id);

    if (!user || user.roomId !== roomId) {
      socket.emit('error', { message: 'Not in the specified room' });
      return;
    }

    console.log(`Answer from ${socket.id} to ${targetSocketId || 'all'} in room ${roomId}`);

    if (targetSocketId) {
      // Send to specific user
      socket.to(targetSocketId).emit('answer', {
        answer,
        fromSocketId: socket.id,
        fromUserId: user.userId,
        roomId
      });
    } else {
      // Broadcast to all other users in room
      socket.to(roomId).emit('answer', {
        answer,
        fromSocketId: socket.id,
        fromUserId: user.userId,
        roomId
      });
    }
  });

  // Handle ICE candidate
  socket.on('ice-candidate', (data) => {
    const { candidate, roomId, targetSocketId } = data;
    const user = users.get(socket.id);

    if (!user || user.roomId !== roomId) {
      return; // Silently fail for ICE candidates
    }

    if (targetSocketId) {
      // Send to specific user
      socket.to(targetSocketId).emit('ice-candidate', {
        candidate,
        fromSocketId: socket.id,
        fromUserId: user.userId,
        roomId
      });
    } else {
      // Broadcast to all other users in room
      socket.to(roomId).emit('ice-candidate', {
        candidate,
        fromSocketId: socket.id,
        fromUserId: user.userId,
        roomId
      });
    }
  });

  // Random matching (Azar/Omegle style)
  socket.on('start-matching', (data) => {
    const { userId, preferences } = data;
    console.log(`User ${userId} started matching`);
    findMatch(socket.id, userId, preferences);
  });

  socket.on('stop-matching', () => {
    console.log(`User ${socket.id} stopped matching`);
    removeFromMatching(socket.id);
    socket.emit('matching-stopped');
  });

  socket.on('next-match', (data) => {
    const { userId, preferences } = data;
    console.log(`User ${userId} requested next match`);
    
    // Remove from current match
    removeFromMatching(socket.id);
    
    // Find new match
    findMatch(socket.id, userId, preferences);
  });

  // Handle disconnect
  socket.on('disconnect', () => {
    console.log(`User disconnected: ${socket.id}`);
    
    // Remove from matching
    removeFromMatching(socket.id);
    
    const user = users.get(socket.id);
    if (user) {
      const roomId = user.roomId;
      const userId = user.userId;
      
      // Notify other users
      socket.to(roomId).emit('user-left', {
        userId,
        socketId: socket.id
      });

      // Remove from room
      removeUserFromRoom(socket.id);
      
      console.log(`User ${userId} left room ${roomId}`);
    }
  });

  // Handle leave room
  socket.on('leave-room', () => {
    const user = users.get(socket.id);
    
    if (user) {
      const roomId = user.roomId;
      const userId = user.userId;
      
      socket.leave(roomId);
      
      // Notify other users
      socket.to(roomId).emit('user-left', {
        userId,
        socketId: socket.id
      });

      // Remove from room
      removeUserFromRoom(socket.id);
      
      socket.emit('left-room', { roomId });
      console.log(`User ${userId} left room ${roomId}`);
    }
  });

  // Health check
  socket.on('ping', () => {
    socket.emit('pong');
  });
});

// HTTP endpoint for health check
app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    rooms: rooms.size,
    users: users.size,
    timestamp: new Date().toISOString()
  });
});

// Start server
const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`🚀 Signaling Server running on port ${PORT}`);
  console.log(`📡 WebSocket endpoint: ws://localhost:${PORT}`);
  console.log(`🏥 Health check: http://localhost:${PORT}/health`);
});










