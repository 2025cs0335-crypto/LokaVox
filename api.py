import os
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
# Import your existing logic
from router import route_complaint 
from database import save_complaint
from gps_reader import analyze_image

app = FastAPI()

# This defines what data the Flutter app needs to send
class ComplaintRequest(BaseModel):
    text: str
    image_url: str = None
    lat: float = None
    lon: float = None

@app.get("/")
def home():
    return {"status": "LokaVox API is live!"}

@app.post("/submit-complaint")
async def handle_complaint(request: ComplaintRequest):
    try:
        # 1. Run your core logic - this returns a dictionary of AI results
        ai_results = route_complaint(request.text) 
        
        # 2. Check if image is fake (if provided)
        trust_level = "High"
        if request.image_url:
            analysis = analyze_image(request.image_url)
            trust_level = analysis.get("trust_level", "Low")
        
        # 3. Prepare the dictionary for database.py
        # We use ai_results.get() to safely pull data out of the AI's response
        complaint_data = {
            "text":           request.text,
            "department":     ai_results.get("DEPARTMENT", "General"),
            "urgency":        ai_results.get("URGENCY", "Medium"),
            "category":       ai_results.get("CATEGORY", "General"),
            "summary":        ai_results.get("SUMMARY", ""),
            "language":       ai_results.get("LANGUAGE", "English"),
            "priority_score": ai_results.get("PRIORITY_SCORE", 5),
            "status":         "Open",
            "upvotes":        0,
            "gps_lat":        request.lat,
            "gps_lon":        request.lon,
            "trust_level":    trust_level,
            "ticket_id":      f"LKV-2026-{os.urandom(2).hex().upper()}" 
        }

        # 4. Save to Supabase using your actual function from database.py
        result = save_complaint(complaint_data)

        if result:
            return {"status": "success", "ai_analysis": ai_results, "data": result}
        else:
            return {"status": "error", "message": "Failed to save to database"}

    except Exception as e:
        return {"status": "error", "detail": str(e)}
    
@app.get("/nearby-issues")
async def get_nearby(dept: str = None):
    # This calls the function you already have in database.py
    return get_similar_complaints_from_db(dept)