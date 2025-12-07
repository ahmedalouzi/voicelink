# Callalo Translation Service

Real-time text translation service using OpenAI API.

## Installation

```bash
# Create virtual environment (recommended)
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Create .env file
# Edit .env and add your OPENAI_API_KEY
OPENAI_API_KEY=your-openai-api-key-here
```

## Running

```bash
# Development
python main.py

# Or with uvicorn directly
uvicorn main:app --reload --host 0.0.0.0 --port 8001
```

## API Endpoints

### HTTP

- `GET /` - Service info
- `GET /health` - Health check
- `POST /translate` - One-time translation

### WebSocket

- `WS /ws/translate/{user_id}` - Real-time translation

## WebSocket Protocol

### Client → Server

**Translate Request:**
```json
{
  "type": "translate",
  "text": "Hello, how are you?",
  "source_language": "en",
  "target_language": "es",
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

**Translation Result:**
```json
{
  "type": "translation",
  "original_text": "Hello, how are you?",
  "translated_text": "Hola, ¿cómo estás?",
  "source_language": "en",
  "target_language": "es",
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
- Russian (ru)
- Japanese (ja)
- Korean (ko)
- Chinese (zh)
- Arabic (ar)
- Turkish (tr)
- Hindi (hi)

## Usage Example

```python
import asyncio
import websockets
import json

async def test_translation():
    uri = "ws://localhost:8001/ws/translate/user-123"
    async with websockets.connect(uri) as websocket:
        # Send translation request
        await websocket.send(json.dumps({
            "type": "translate",
            "text": "Hello, how are you?",
            "source_language": "en",
            "target_language": "es",
            "room_id": "room-123"
        }))
        
        # Receive translation
        response = await websocket.recv()
        data = json.loads(response)
        print(f"Translation: {data['translated_text']}")

asyncio.run(test_translation())
```

## Notes

- Uses GPT-4o-mini for fast and cost-effective translations
- Low temperature (0.3) for consistent results
- WebSocket connection is per-user
- Automatic reconnection recommended on client side









