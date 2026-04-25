# ============================================================
# LokaVox - gps_reader.py
# This is the Digital Witness feature.
# It does 2 things:
#   1. Extracts GPS coordinates from a photo's hidden metadata
#   2. Uses AI to detect if the photo looks fake/stock
# ============================================================

import os
from PIL import Image
from PIL.ExifTags import TAGS, GPSTAGS
from dotenv import load_dotenv
from groq import Groq
import base64

load_dotenv()
client = Groq(api_key=os.getenv("GROQ_API_KEY"))


def extract_gps(image_file):
    """
    Reads the hidden GPS data from a photo.
    Real photos taken on phones have this.
    Downloaded/stock photos usually don't.
    Returns (latitude, longitude) or None.
    """

    try:
        img = Image.open(image_file)
        exif_data = img._getexif()

        if not exif_data:
            return None

        # Look through all hidden data for GPS info
        gps_info = {}
        for tag, value in exif_data.items():
            tag_name = TAGS.get(tag, tag)
            if tag_name == "GPSInfo":
                for gps_tag in value:
                    gps_tag_name = GPSTAGS.get(gps_tag, gps_tag)
                    gps_info[gps_tag_name] = value[gps_tag]

        if not gps_info:
            return None

        # Convert GPS data from degrees/minutes/seconds to decimal
        def to_decimal(values):
            d, m, s = values
            return float(d) + float(m) / 60 + float(s) / 3600

        lat = to_decimal(gps_info["GPSLatitude"])
        lon = to_decimal(gps_info["GPSLongitude"])

        # Handle North/South and East/West
        if gps_info.get("GPSLatitudeRef") == "S":
            lat = -lat
        if gps_info.get("GPSLongitudeRef") == "W":
            lon = -lon

        return (lat, lon)

    except Exception:
        return None


def check_if_fake(image_file):
    """
    Uses Groq AI to look at the image and decide if it
    looks like a real citizen photo or a stock/fake image.
    Returns a dictionary with verdict and reason.
    """

    try:
        # Convert image to base64 so we can send it to AI
        # Base64 is just a way to convert an image file into text
        with open(image_file, "rb") as f:
            image_data = base64.b64encode(f.read()).decode("utf-8")

        # Detect image format
        img = Image.open(image_file)
        fmt = img.format.lower()
        if fmt == "jpg":
            fmt = "jpeg"
        mime_type = f"image/{fmt}"

        # Ask Groq to analyze the image
        response = client.chat.completions.create(
            model="meta-llama/llama-4-scout-17b-16e-instruct",   # Vision model that can see images
            messages=[
                {
                    "role": "user",
                    "content": [
                        {
                            "type": "image_url",
                            "image_url": {
                                "url": f"data:{mime_type};base64,{image_data}"
                            }
                        },
                        {
                            "type": "text",
                            "text": """Look at this image carefully.
Does it look like:
A) A real candid photo taken by a citizen on their phone to report a municipal issue
B) A stock photo, professional photo, or image downloaded from the internet
C) A screenshot from a website or app

Reply in EXACTLY this format:
VERDICT: [A, B, or C]
REASON: [one short sentence]
CONFIDENCE: [High, Medium, or Low]"""
                        }
                    ]
                }
            ],
            max_tokens=100
        )

        raw = response.choices[0].message.content.strip()

        # Parse the response
        result = {"verdict": "A", "reason": "Could not analyze", "confidence": "Low"}
        for line in raw.split("\n"):
            if line.startswith("VERDICT:"):
                result["verdict"] = line.split(":", 1)[1].strip()
            elif line.startswith("REASON:"):
                result["reason"] = line.split(":", 1)[1].strip()
            elif line.startswith("CONFIDENCE:"):
                result["confidence"] = line.split(":", 1)[1].strip()

        return result

    except Exception as e:
        return {"verdict": "A", "reason": f"Could not analyze: {str(e)}", "confidence": "Low"}


def analyze_image(image_file):
    """
    Main function that combines GPS extraction and fake detection.
    Returns a complete analysis of the uploaded image.
    """

    result = {}

    # Step 1: Try to get GPS coordinates
    coords = extract_gps(image_file)
    result["gps"] = coords

    if coords:
        result["gps_status"] = "verified"
        result["gps_message"] = f"📍 Location verified: {coords[0]:.4f}, {coords[1]:.4f}"
    else:
        result["gps_status"] = "unverified"
        result["gps_message"] = "⚠️ No GPS data found in photo"

    # Step 2: Check if fake
    fake_check = check_if_fake(image_file)
    result["fake_check"] = fake_check

    verdict = fake_check["verdict"]
    if verdict == "A":
        result["trust_level"] = "High"
        result["trust_message"] = "✅ Looks like a genuine citizen photo"
    elif verdict == "B":
        result["trust_level"] = "Low"
        result["trust_message"] = "🚨 Potential fake — looks like a stock photo"
    else:
        result["trust_level"] = "Medium"
        result["trust_message"] = "⚠️ Looks like a screenshot — please upload original photo"

    return result