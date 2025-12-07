# Callalo STT (Speech-to-Text) Service

Real-time audio transcription service using **Deepgram** (~800ms latency) or **OpenAI Whisper** (~2-3s latency).

## Installation

```bash
# Create virtual environment (recommended)
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Create .env file
# Edit .env and add your API keys:

# For Deepgram (recommended - ~800ms latency):
DEEPGRAM_API_KEY=your-deepgram-api-key
STT_PROVIDER=deepgram

# OR for OpenAI Whisper (slower - ~2-3s latency):
OPENAI_API_KEY=your-openai-api-key
STT_PROVIDER=openai
```

## Running

```bash
# Development
python main.py

# Or with uvicorn directly
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

## API Endpoints

### HTTP

- `GET /` - Service info
- `GET /health` - Health check
- `POST /transcribe` - One-time transcription

### WebSocket

- `WS /ws/stt/{user_id}` - Real-time audio transcription

## WebSocket Protocol

### Client → Server

**Audio Chunk:**
```json
{
  "type": "audio_chunk",
  "audio_data": "base64_encoded_audio",
  "room_id": "room-123",
  "language": "en"  // Optional
}
```

**Flush Buffer:**
```json
{
  "type": "flush",
  "room_id": "room-123",
  "language": "en"  // Optional
}
```

**Ping:**
```json
{
  "type": "ping"
}
```

### Server → Client

**Transcription:**
```json
{
  "type": "transcription",
  "text": "Transcribed text here",
  "room_id": "room-123",
  "user_id": "user-456",
  "timestamp": 1234567890.123
}
```

**Error:**
```json
{
  "type": "error",
  "message": "Error message"
}
```

**Connected:**
```json
{
  "type": "connected",
  "message": "STT service connected",
  "user_id": "user-456"
}
```

## Audio Format

- **Format:** WAV (PCM)
- **Sample Rate:** 16kHz
- **Channels:** Mono
- **Bit Depth:** 16-bit

## Usage Example

```python
import asyncio
import websockets
import json
import base64

async def test_stt():
    uri = "ws://localhost:8000/ws/stt/user-123"
    async with websockets.connect(uri) as websocket:
        # Send audio chunk
        await websocket.send(json.dumps({
            "type": "audio_chunk",
            "audio_data": base64.b64encode(audio_bytes).decode(),
            "room_id": "room-123",
            "language": "en"
        }))
        
        # Receive transcription
        response = await websocket.recv()
        data = json.loads(response)
        print(f"Transcription: {data['text']}")

asyncio.run(test_stt())
```

## Notes

- Audio is buffered and transcribed in ~2 second chunks
- Language hint is optional but improves accuracy
- WebSocket connection is per-user
- Automatic reconnection recommended on client side

