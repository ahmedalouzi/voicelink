# Callalo TTS (Text-to-Speech) Service

Real-time text-to-speech service using **ElevenLabs** (better quality) or **OpenAI TTS** (cost-effective).

## Installation

```bash
# Create virtual environment (recommended)
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Create .env file
# Edit .env and add your API keys:

# For ElevenLabs (recommended - better quality):
ELEVENLABS_API_KEY=your-elevenlabs-api-key
TTS_PROVIDER=elevenlabs

# OR for OpenAI TTS (cost-effective):
OPENAI_API_KEY=your-openai-api-key
TTS_PROVIDER=openai
```

## Running

```bash
# Development
python main.py

# Or with uvicorn directly
uvicorn main:app --reload --host 0.0.0.0 --port 8002
```

## API Endpoints

### HTTP

- `GET /` - Service info
- `GET /health` - Health check
- `POST /tts` - One-time TTS

### WebSocket

- `WS /ws/tts/{user_id}` - Real-time TTS

## WebSocket Protocol

### Client → Server

**TTS Request:**
```json
{
  "type": "tts",
  "text": "Hola, ¿cómo estás?",
  "language": "es",
  "voice_id": "optional-voice-id",
  "room_id": "room-123"
}
```

**Ping:**
```json
{
  "type": "ping"
}
```

### Server → Client

**TTS Audio:**
```json
{
  "type": "tts_audio",
  "text": "Hola, ¿cómo estás?",
  "audio_data": "base64_encoded_audio",
  "language": "es",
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

## Supported Languages

- English (en)
- Spanish (es)
- French (fr)
- German (de)
- Italian (it)
- Portuguese (pt)

## Provider Comparison

| Provider | Quality | Cost | Latency |
|----------|---------|------|---------|
| **ElevenLabs** | ⭐⭐⭐⭐⭐ | Higher | ~500ms |
| OpenAI TTS | ⭐⭐⭐⭐ | Lower | ~300ms |

## Usage Example

```python
import asyncio
import websockets
import json
import base64

async def test_tts():
    uri = "ws://localhost:8002/ws/tts/user-123"
    async with websockets.connect(uri) as websocket:
        # Send TTS request
        await websocket.send(json.dumps({
            "type": "tts",
            "text": "Hello, how are you?",
            "language": "en",
            "room_id": "room-123"
        }))
        
        # Receive audio
        response = await websocket.recv()
        data = json.loads(response)
        audio_bytes = base64.b64decode(data['audio_data'])
        # Save or play audio
        with open('output.mp3', 'wb') as f:
            f.write(audio_bytes)

asyncio.run(test_tts())
```

## Notes

- ElevenLabs provides better quality but is more expensive
- OpenAI TTS is cost-effective and fast
- Audio is returned as base64-encoded MP3
- WebSocket connection is per-user
- Automatic reconnection recommended on client side









