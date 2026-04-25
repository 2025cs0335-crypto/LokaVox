# ============================================================
# LokaVox - router.py
# This is the BRAIN of the entire app.
# Every complaint that comes in passes through this file.
# It talks to the AI and returns structured data.
# ============================================================

import os
from dotenv import load_dotenv
from groq import Groq

# Load the API key from .env file
load_dotenv()
client = Groq(api_key=os.getenv("GROQ_API_KEY"))

# This is the one function that does all the work.
# "complaint_text" is whatever the citizen typed or said.
def route_complaint(complaint_text):

    # --- Step 1: Ask the AI to analyse the complaint ---
    prompt = f"""
You are LokaVox, an AI assistant for Indian municipal corporations.
A citizen submitted this complaint. It may be in Tamil, Hindi, English, or a mix.

Complaint: "{complaint_text}"

Respond ONLY in this exact format, no extra text:

DEPARTMENT: [one of: Roads, Water, Sanitation, Electricity, Other]
URGENCY: [one of: High, Medium, Low]
CATEGORY: [short label like Pothole, Water Leak, Garbage, Streetlight, etc.]
SUMMARY: [one sentence in plain English]
LANGUAGE: [language or mix detected]
"""

    response = client.chat.completions.create(
        model="llama-3.3-70b-versatile",
        messages=[{"role": "user", "content": prompt}]
    )

    # Get the raw text response from the AI
    raw = response.choices[0].message.content

    # --- Step 2: Pull each piece of info out of the AI's response ---
    # The AI responds like:
    # DEPARTMENT: Roads
    # URGENCY: High
    # etc.
    # We split each line and grab the part after the colon.

    result = {}     # This is like an empty box we'll fill with info

    for line in raw.strip().split("\n"):        # Go through each line
        if ":" in line:                          # If the line has a colon
            key, value = line.split(":", 1)      # Split at the colon
            result[key.strip()] = value.strip()  # Save key and value

    # --- Step 3: Calculate Priority Score ---
    # This turns urgency into a number so we can rank complaints
    # High urgency = 3, Medium = 2, Low = 1
    # We multiply by 3 to get a score out of 9

    urgency = result.get("URGENCY", "Low")      # Get urgency, default to Low

    if urgency == "High":
        urgency_score = 3
    elif urgency == "Medium":
        urgency_score = 2
    else:
        urgency_score = 1

    priority_score = urgency_score * 3          # Score is 3, 6, or 9

    # Add priority score to our result box
    result["PRIORITY_SCORE"] = priority_score
    result["ORIGINAL_TEXT"] = complaint_text    # Also save the original complaint

    # --- Step 4: Return everything ---
    return result


# ============================================================
# TEST SECTION
# This part only runs when you run router.py directly.
# It won't run when other files import router.py.
# ============================================================

if __name__ == "__main__":

    print("Testing LokaVox Router...")
    print("=" * 50)

    # Test 1
    test1 = "Anna, our street la pothole romba perusa iruku, very urgent!"
    print(f"Complaint: {test1}")
    print("")
    output1 = route_complaint(test1)
    for key, value in output1.items():
        print(f"  {key}: {value}")

    print("")
    print("=" * 50)

    # Test 2
    test2 = "Bhai mere gali mein kuda nahi uthaya 3 din se, bahut smell aa raha hai"
    print(f"Complaint: {test2}")
    print("")
    output2 = route_complaint(test2)
    for key, value in output2.items():
        print(f"  {key}: {value}")

    print("")
    print("=" * 50)

    # Test 3 - English
    test3 = "The street light near my house has been broken for a week, it is very dangerous at night"
    print(f"Complaint: {test3}")
    print("")
    output3 = route_complaint(test3)
    for key, value in output3.items():
        print(f"  {key}: {value}")

    print("")
    print("✓ Router test complete!")