"""
STT (Speech-to-Text) Service for Callalo
Handles real-time audio transcription using OpenAI Whisper API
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
try:
    from deepgram import DeepgramClient, PrerecordedOptions, FileSource
    DEEPGRAM_AVAILABLE = True
except ImportError:
    DEEPGRAM_AVAILABLE = False
    print("Deepgram not available. Install with: pip install deepgram-sdk")

# Load environment variables
load_dotenv()

app = FastAPI(title="Callalo STT Service")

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

# Deepgram client (faster alternative - ~800ms latency)
deepgram_api_key = os.getenv("DEEPGRAM_API_KEY")
deepgram_client = None
if deepgram_api_key and DEEPGRAM_AVAILABLE:
    try:
        deepgram_client = DeepgramClient(deepgram_api_key)
        print("Deepgram client initialized (faster STT - ~800ms latency)")
    except Exception as e:
        print(f"Deepgram initialization failed: {e}")
elif not DEEPGRAM_AVAILABLE:
    print("Deepgram SDK not installed. Using OpenAI Whisper (slower - ~2-3s latency)")

# STT Provider selection
STT_PROVIDER = os.getenv("STT_PROVIDER", "openai")  # "openai" or "deepgram"

# Active WebSocket connections
active_connections: dict[str, WebSocket] = {}


class TranscriptionRequest(BaseModel):
    audio_data: str  # Base64 encoded audio
    user_id: str
    room_id: str
    language: Optional[str] = None  # Optional language hint


@app.get("/")
async def root():
    return {
        "service": "Callalo STT Service",
        "status": "running",
        "version": "1.0.0"
    }


@app.get("/health")
async def health():
    return {
        "status": "healthy",
        "active_connections": len(active_connections)
    }


@app.websocket("/ws/stt/{user_id}")
async def websocket_stt(websocket: WebSocket, user_id: str):
    """
    WebSocket endpoint for real-time audio transcription
    """
    await websocket.accept()
    active_connections[user_id] = websocket
    
    print(f"STT WebSocket connected: {user_id}")
    
    try:
        # Send welcome message
        await websocket.send_json({
            "type": "connected",
            "message": "STT service connected",
            "user_id": user_id
        })
        
        # Audio buffer for accumulating audio chunks
        # ULTRA OPTIMIZED: 0.3 seconds buffer (aggressive latency reduction)
        # 0.3s for minimum latency - may miss very short words but significantly faster
        audio_buffer = []
        buffer_size = 0
        max_buffer_size = int(16000 * 0.3 * 2)  # ~0.3 second of audio at 16kHz, 16-bit, mono
        chunk_count = 0  # Track chunk count for early processing
        
        while True:
            # Receive audio data
            data = await websocket.receive()
            
            if "text" in data:
                # JSON message
                message = json.loads(data["text"])
                
                if message.get("type") == "audio_chunk":
                    # Base64 encoded audio chunk
                    audio_base64 = message.get("audio_data")
                    room_id = message.get("room_id")
                    language = message.get("language")
                    
                    if audio_base64:
                        # Decode audio
                        audio_bytes = base64.b64decode(audio_base64)
                        audio_buffer.append(audio_bytes)
                        buffer_size += len(audio_bytes)
                        chunk_count += 1
                        
                        # ULTRA OPTIMIZED: Process every 0.3s OR every 3 chunks (whichever comes first)
                        # Aggressive early processing for minimum latency (1.5s target)
                        should_process = buffer_size >= max_buffer_size or chunk_count >= 3
                        
                        if should_process:
                            # Combine audio chunks
                            combined_audio = b"".join(audio_buffer)
                            
                            # Transcribe asynchronously (non-blocking for lower latency)
                            asyncio.create_task(transcribe_and_send(
                                combined_audio,
                                language,
                                room_id,
                                user_id,
                                websocket
                            ))
                            
                            # Clear buffer immediately (don't wait for transcription)
                            audio_buffer = []
                            buffer_size = 0
                            chunk_count = 0
                
                elif message.get("type") == "ping":
                    # Health check
                    await websocket.send_json({
                        "type": "pong",
                        "user_id": user_id
                    })
                
                elif message.get("type") == "flush":
                    # Force transcription of current buffer
                    if audio_buffer:
                        combined_audio = b"".join(audio_buffer)
                        
                        # Transcribe asynchronously
                        asyncio.create_task(transcribe_and_send(
                            combined_audio,
                            message.get("language"),
                            message.get("room_id"),
                            user_id,
                            websocket
                        ))
                        
                        audio_buffer = []
                        buffer_size = 0
            
            elif "bytes" in data:
                # Binary audio data (raw PCM)
                audio_bytes = data["bytes"]
                audio_buffer.append(audio_bytes)
                buffer_size += len(audio_bytes)
                
                # Process when buffer is large enough (optimized for low latency)
                should_process = buffer_size >= max_buffer_size or len(audio_buffer) >= 5
                
                if should_process:
                    combined_audio = b"".join(audio_buffer)
                    
                    # Transcribe asynchronously
                    asyncio.create_task(transcribe_and_send(
                        combined_audio,
                        None,
                        None,
                        user_id,
                        websocket
                    ))
                    
                    audio_buffer = []
                    buffer_size = 0
    
    except WebSocketDisconnect:
        print(f"STT WebSocket disconnected: {user_id}")
    except Exception as e:
        print(f"Error in STT WebSocket for {user_id}: {e}")
        await websocket.send_json({
            "type": "error",
            "message": str(e)
        })
    finally:
        if user_id in active_connections:
            del active_connections[user_id]
        print(f"STT WebSocket closed: {user_id}")


async def transcribe_and_send(
    audio_bytes: bytes,
    language: Optional[str],
    room_id: Optional[str],
    user_id: str,
    websocket: WebSocket
):
    """
    Transcribe audio and send result via WebSocket (async for low latency)
    """
    try:
        transcription = await transcribe_audio(audio_bytes, language)
        
        if transcription:
            await websocket.send_json({
                "type": "transcription",
                "text": transcription,
                "room_id": room_id,
                "user_id": user_id,
                "timestamp": asyncio.get_event_loop().time()
            })
    except Exception as e:
        print(f"Error in transcribe_and_send: {e}")


async def transcribe_audio(audio_bytes: bytes, language: Optional[str] = None) -> Optional[str]:
    """
    Transcribe audio using Deepgram (fast - ~800ms) or OpenAI Whisper (slower - ~2-3s)
    """
    # Use Deepgram if available (much faster - ~800ms latency)
    if STT_PROVIDER == "deepgram" and deepgram_client:
        return await transcribe_with_deepgram(audio_bytes, language)
    
    # Fallback to OpenAI Whisper
    return await transcribe_with_openai(audio_bytes, language)


async def transcribe_with_deepgram(audio_bytes: bytes, language: Optional[str] = None) -> Optional[str]:
    """
    Transcribe using Deepgram API (faster - ~800ms latency)
    """
    try:
        import tempfile
        import wave
        
        # Create temporary WAV file
        with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as temp_file:
            temp_path = temp_file.name
            
            # Write audio as WAV
            with wave.open(temp_path, "wb") as wav_file:
                wav_file.setnchannels(1)  # Mono
                wav_file.setsampwidth(2)  # 16-bit
                wav_file.setframerate(16000)  # 16kHz
                wav_file.writeframes(audio_bytes)
            
            # Read file for Deepgram
            with open(temp_path, "rb") as audio_file:
                payload: FileSource = {
                    "buffer": audio_file.read(),
                }
            
            # Deepgram options for ULTRA LOW LATENCY (1.3s target)
            options = PrerecordedOptions(
                model="nova-2",  # Fastest model
                language=language or "en",
                smart_format=True,
                punctuate=True,
                diarize=False,
                # Optimize for speed - minimal processing
            )
            
            # Transcribe
            response = deepgram_client.listen.rest.v("1").transcribe_file(payload, options)
            
            # Extract transcript
            transcript = response.results.channels[0].alternatives[0].transcript
            
            # Clean up
            os.unlink(temp_path)
            
            return transcript.strip() if transcript else None
    
    except Exception as e:
        print(f"Deepgram transcription error: {e}")
        return None


async def transcribe_with_openai(audio_bytes: bytes, language: Optional[str] = None) -> Optional[str]:
    """
    Transcribe using OpenAI Whisper API (slower - ~2-3s latency)
    """
    try:
        import tempfile
        import wave
        
        # Create temporary WAV file
        with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as temp_file:
            temp_path = temp_file.name
            
            # Write audio as WAV (assuming 16kHz, 16-bit, mono PCM)
            with wave.open(temp_path, "wb") as wav_file:
                wav_file.setnchannels(1)  # Mono
                wav_file.setsampwidth(2)  # 16-bit
                wav_file.setframerate(16000)  # 16kHz
                wav_file.writeframes(audio_bytes)
            
            # Transcribe using OpenAI Whisper
            with open(temp_path, "rb") as audio_file:
                transcript = openai_client.audio.transcriptions.create(
                    model="whisper-1",
                    file=audio_file,
                    language=language,  # Optional language hint
                    response_format="text"
                )
            
            # Clean up
            os.unlink(temp_path)
            
            return transcript.strip() if transcript else None
    
    except Exception as e:
        print(f"OpenAI transcription error: {e}")
        return None


@app.post("/transcribe")
async def transcribe_endpoint(request: TranscriptionRequest):
    """
    HTTP endpoint for one-time transcription
    """
    try:
        audio_bytes = base64.b64decode(request.audio_data)
        transcription = await transcribe_audio(audio_bytes, request.language)
        
        if not transcription:
            raise HTTPException(status_code=400, detail="Transcription failed")
        
        return {
            "transcription": transcription,
            "user_id": request.user_id,
            "room_id": request.room_id
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", "8000"))
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=port,
        reload=False  # Disable reload in production
    )

