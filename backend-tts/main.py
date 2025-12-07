"""
TTS (Text-to-Speech) Service for Callalo
Handles real-time text-to-speech conversion using OpenAI TTS
"""

import os
import asyncio
import json
import base64
from typing import Optional
from fastapi import FastAPI, WebSocket, WebSocketDisconnect, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from dotenv import load_dotenv
import openai

# Load environment variables
load_dotenv()

app = FastAPI(title="Callalo TTS Service")

# CORS configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify your Flutter app's origin
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# OpenAI client
openai_client = openai.OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

# TTS Provider - Only OpenAI (ElevenLabs removed due to cost)
TTS_PROVIDER = "openai"

# Active WebSocket connections
active_connections: dict[str, WebSocket] = {}


class TTSRequest(BaseModel):
    text: str
    language: str  # e.g., "en", "es"
    voice_id: Optional[str] = None  # For ElevenLabs
    user_id: str
    room_id: str


@app.get("/")
async def root():
    return {
        "service": "Callalo TTS Service",
        "status": "running",
        "version": "1.0.0",
        "provider": TTS_PROVIDER
    }


@app.get("/health")
async def health():
    return {
        "status": "healthy",
        "active_connections": len(active_connections),
        "provider": "openai"
    }


@app.websocket("/ws/tts/{user_id}")
async def websocket_tts(websocket: WebSocket, user_id: str):
    """
    WebSocket endpoint for real-time text-to-speech
    """
    await websocket.accept()
    active_connections[user_id] = websocket
    
    print(f"TTS WebSocket connected: {user_id}")
    
    try:
        # Send welcome message
        await websocket.send_json({
            "type": "connected",
            "message": "TTS service connected",
            "user_id": user_id,
            "provider": "openai"
        })
        
        while True:
            # Receive TTS request
            data = await websocket.receive()
            
            if "text" in data:
                message = json.loads(data["text"])
                
                if message.get("type") == "tts":
                    # Convert text to speech
                    text = message.get("text")
                    language = message.get("language", "en")
                    voice_id = message.get("voice_id")
                    room_id = message.get("room_id")
                    
                    if text:
                        # Generate TTS asynchronously
                        asyncio.create_task(tts_and_send(
                            text,
                            language,
                            voice_id,
                            room_id,
                            user_id,
                            websocket
                        ))
                
                elif message.get("type") == "ping":
                    # Health check
                    await websocket.send_json({
                        "type": "pong",
                        "user_id": user_id
                    })
    
    except WebSocketDisconnect:
        print(f"TTS WebSocket disconnected: {user_id}")
    except Exception as e:
        print(f"Error in TTS WebSocket for {user_id}: {e}")
        await websocket.send_json({
            "type": "error",
            "message": str(e)
        })
    finally:
        if user_id in active_connections:
            del active_connections[user_id]
        print(f"TTS WebSocket closed: {user_id}")


async def tts_and_send(
    text: str,
    language: str,
    voice_id: Optional[str],
    room_id: Optional[str],
    user_id: str,
    websocket: WebSocket
):
    """
    Generate TTS audio and send via WebSocket
    """
    try:
        audio_bytes = await text_to_speech(text, language, voice_id)
        
        if audio_bytes:
            # Encode audio to base64
            audio_base64 = base64.b64encode(audio_bytes).decode('utf-8')
            
            await websocket.send_json({
                "type": "tts_audio",
                "text": text,
                "audio_data": audio_base64,
                "language": language,
                "room_id": room_id,
                "user_id": user_id,
                "timestamp": asyncio.get_event_loop().time()
            })
    except Exception as e:
        print(f"Error in tts_and_send: {e}")
        await websocket.send_json({
            "type": "error",
            "message": f"TTS failed: {e}"
        })


async def text_to_speech(
    text: str,
    language: str,
    voice_id: Optional[str] = None
) -> Optional[bytes]:
    """
    Convert text to speech using OpenAI TTS
    """
    return await tts_with_openai(text, language)


async def tts_with_openai(text: str, language: str) -> Optional[bytes]:
    """
    Generate TTS using OpenAI TTS (cost-effective)
    """
    try:
        # Voice mapping for OpenAI TTS
        voice_map = {
            "en": "alloy",  # English
            "es": "nova",   # Spanish (multilingual)
            "fr": "echo",   # French (multilingual)
            "de": "fable",  # German (multilingual)
            "it": "onyx",   # Italian (multilingual)
            "pt": "shimmer", # Portuguese (multilingual)
        }
        
        voice = voice_map.get(language, "alloy")
        
        # Generate audio - ULTRA LOW LATENCY: Use fastest model and higher speed
        response = openai_client.audio.speech.create(
            model="tts-1",  # Fastest model (not tts-1-hd for lower latency)
            voice=voice,
            input=text,
            speed=1.2  # Faster playback for lower latency (1.0-1.2 range, optimized for 1.5s target)
        )
        
        # Read audio bytes
        audio_bytes = b""
        for chunk in response.iter_bytes():
            audio_bytes += chunk
        
        return audio_bytes
    
    except Exception as e:
        print(f"OpenAI TTS error: {e}")
        return None


@app.post("/tts")
async def tts_endpoint(request: TTSRequest):
    """
    HTTP endpoint for one-time TTS
    """
    try:
        audio_bytes = await text_to_speech(
            request.text,
            request.language,
            request.voice_id
        )
        
        if not audio_bytes:
            raise HTTPException(status_code=400, detail="TTS failed")
        
        # Encode to base64
        audio_base64 = base64.b64encode(audio_bytes).decode('utf-8')
        
        return {
            "text": request.text,
            "audio_data": audio_base64,
            "language": request.language,
            "user_id": request.user_id,
            "room_id": request.room_id
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", "8002"))
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=port,
        reload=False  # Disable reload in production
    )

