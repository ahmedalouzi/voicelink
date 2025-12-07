"""
Translation Service for Callalo
Handles real-time text translation using OpenAI API
"""

import os
import asyncio
import json
from typing import Optional
from fastapi import FastAPI, WebSocket, WebSocketDisconnect, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from dotenv import load_dotenv
import openai

# Load environment variables
load_dotenv()

app = FastAPI(title="Callalo Translation Service")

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

# Active WebSocket connections
active_connections: dict[str, WebSocket] = {}


class TranslationRequest(BaseModel):
    text: str
    source_language: str  # e.g., "en"
    target_language: str  # e.g., "es"
    user_id: str
    room_id: str


@app.get("/")
async def root():
    return {
        "service": "Callalo Translation Service",
        "status": "running",
        "version": "1.0.0"
    }


@app.get("/health")
async def health():
    return {
        "status": "healthy",
        "active_connections": len(active_connections)
    }


@app.websocket("/ws/translate/{user_id}")
async def websocket_translate(websocket: WebSocket, user_id: str):
    """
    WebSocket endpoint for real-time translation
    """
    await websocket.accept()
    active_connections[user_id] = websocket
    
    print(f"Translation WebSocket connected: {user_id}")
    
    try:
        # Send welcome message
        await websocket.send_json({
            "type": "connected",
            "message": "Translation service connected",
            "user_id": user_id
        })
        
        while True:
            # Receive translation request
            data = await websocket.receive()
            
            if "text" in data:
                message = json.loads(data["text"])
                
                if message.get("type") == "translate":
                    # Translate text
                    text = message.get("text")
                    source_language = message.get("source_language", "en")
                    target_language = message.get("target_language", "es")
                    room_id = message.get("room_id")
                    
                    if text:
                        # Translate asynchronously
                        asyncio.create_task(translate_and_send(
                            text,
                            source_language,
                            target_language,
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
        print(f"Translation WebSocket disconnected: {user_id}")
    except Exception as e:
        print(f"Error in Translation WebSocket for {user_id}: {e}")
        await websocket.send_json({
            "type": "error",
            "message": str(e)
        })
    finally:
        if user_id in active_connections:
            del active_connections[user_id]
        print(f"Translation WebSocket closed: {user_id}")


async def translate_and_send(
    text: str,
    source_language: str,
    target_language: str,
    room_id: Optional[str],
    user_id: str,
    websocket: WebSocket
):
    """
    Translate text and send result via WebSocket
    """
    try:
        translation = await translate_text(text, source_language, target_language)
        
        if translation:
            await websocket.send_json({
                "type": "translation",
                "original_text": text,
                "translated_text": translation,
                "source_language": source_language,
                "target_language": target_language,
                "room_id": room_id,
                "user_id": user_id,
                "timestamp": asyncio.get_event_loop().time()
            })
    except Exception as e:
        print(f"Error in translate_and_send: {e}")
        await websocket.send_json({
            "type": "error",
            "message": f"Translation failed: {e}"
        })


async def translate_text(
    text: str,
    source_language: str,
    target_language: str
) -> Optional[str]:
    """
    Translate text using OpenAI API
    """
    try:
        # Language code mapping
        language_names = {
            "en": "English",
            "es": "Spanish",
            "fr": "French",
            "de": "German",
            "it": "Italian",
            "pt": "Portuguese",
            "ru": "Russian",
            "ja": "Japanese",
            "ko": "Korean",
            "zh": "Chinese",
            "ar": "Arabic",
            "tr": "Turkish",
            "hi": "Hindi",
        }
        
        source_name = language_names.get(source_language, source_language)
        target_name = language_names.get(target_language, target_language)
        
        # Use OpenAI Chat API for translation - ULTRA OPTIMIZED for speed
        response = openai_client.chat.completions.create(
            model="gpt-4o-mini",  # Fast and cost-effective
            messages=[
                {
                    "role": "system",
                    "content": f"Translate from {source_name} to {target_name}. Return only translation."
                },
                {
                    "role": "user",
                    "content": text
                }
            ],
            temperature=0.1,  # Lower temperature for faster, more consistent translations
            max_tokens=300  # Reduced for faster response
        )
        
        translation = response.choices[0].message.content.strip()
        return translation if translation else None
    
    except Exception as e:
        print(f"Error translating text: {e}")
        return None


@app.post("/translate")
async def translate_endpoint(request: TranslationRequest):
    """
    HTTP endpoint for one-time translation
    """
    try:
        translation = await translate_text(
            request.text,
            request.source_language,
            request.target_language
        )
        
        if not translation:
            raise HTTPException(status_code=400, detail="Translation failed")
        
        return {
            "original_text": request.text,
            "translated_text": translation,
            "source_language": request.source_language,
            "target_language": request.target_language,
            "user_id": request.user_id,
            "room_id": request.room_id
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", "8001"))
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=port,
        reload=False  # Disable reload in production
    )

