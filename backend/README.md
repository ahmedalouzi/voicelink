# Callalo Signaling Server

WebRTC signaling server using Socket.IO for Callalo video chat application.

## Installation

```bash
npm install
```

## Running

### Development (with auto-reload):
```bash
npm run dev
```

### Production:
```bash
npm start
```

## Environment Variables

- `PORT` - Server port (default: 3000)

## API Endpoints

### HTTP
- `GET /health` - Health check endpoint

### WebSocket Events (Socket.IO)

#### Client → Server

1. **join-room**
   ```javascript
   {
     roomId: string,
     userId: string
   }
   ```

2. **offer**
   ```javascript
   {
     offer: RTCSessionDescription,
     roomId: string,
     targetSocketId?: string  // Optional: send to specific user
   }
   ```

3. **answer**
   ```javascript
   {
     answer: RTCSessionDescription,
     roomId: string,
     targetSocketId?: string
   }
   ```

4. **ice-candidate**
   ```javascript
   {
     candidate: RTCIceCandidate,
     roomId: string,
     targetSocketId?: string
   }
   ```

5. **leave-room**
   ```javascript
   // No data required
   ```

#### Server → Client

1. **joined-room**
   ```javascript
   {
     roomId: string,
     userId: string
   }
   ```

2. **user-joined**
   ```javascript
   {
     userId: string,
     socketId: string
   }
   ```

3. **user-left**
   ```javascript
   {
     userId: string,
     socketId: string
   }
   ```

4. **offer**
   ```javascript
   {
     offer: RTCSessionDescription,
     fromSocketId: string,
     fromUserId: string,
     roomId: string
   }
   ```

5. **answer**
   ```javascript
   {
     answer: RTCSessionDescription,
     fromSocketId: string,
     fromUserId: string,
     roomId: string
   }
   ```

6. **ice-candidate**
   ```javascript
   {
     candidate: RTCIceCandidate,
     fromSocketId: string,
     fromUserId: string,
     roomId: string
   }
   ```

7. **error**
   ```javascript
   {
     message: string
   }
   ```

## Usage Example

1. Start the server:
   ```bash
   npm start
   ```

2. Server will run on `http://localhost:3000`

3. Connect from Flutter app using Socket.IO client

## Testing

You can test the server using Socket.IO client tools or the Flutter app.

## Notes

- The server supports multiple rooms
- Each room can have multiple users
- WebRTC signaling is handled peer-to-peer through the server
- The server doesn't handle media streams, only signaling










