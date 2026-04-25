import os
from dotenv import load_dotenv
from groq import Groq

# Load API key
load_dotenv()
api_key = os.getenv("GROQ_API_KEY")

if not api_key:
    print("ERROR: API key not found. Check your .env file.")
    exit()
else:
    print("✓ API key loaded successfully")

# Connect to Groq
client = Groq(api_key=api_key)
print("✓ Groq client created")
print("")
print("=" * 50)

# TEST 1: Basic hello
print("TEST 1: Basic response")
print("=" * 50)

response = client.chat.completions.create(
    model="llama-3.3-70b-versatile",   # Free, powerful model on Groq
    messages=[
        {"role": "user", "content": "Say hello and introduce yourself in one sentence."}
    ]
)
print(response.choices[0].message.content)
print("")

# TEST 2: Tanglish complaint
print("=" * 50)
print("TEST 2: Tanglish complaint (Tamil + English mix)")
print("=" * 50)

tanglish_complaint = "Anna, our street la pothole romba perusa iruku, rain water full ah niraindhu iruku. 3 days achu, nobody came. Very urgent!"

prompt = f"""
You are LokaVox, an AI assistant for Indian municipal corporations.
A citizen has submitted the following complaint. It may be in Tamil, Hindi, English, or a mix.

Complaint: "{tanglish_complaint}"

Extract the following and respond ONLY in this exact format, nothing else:

DEPARTMENT: [one of: Roads, Water, Sanitation, Electricity, Other]
URGENCY: [one of: High, Medium, Low]
CATEGORY: [short label like Pothole, Water Leak, Garbage, Streetlight, etc.]
SUMMARY: [one sentence in plain English describing the complaint]
LANGUAGE: [what language or mix was detected]
"""

response2 = client.chat.completions.create(
    model="llama-3.3-70b-versatile",
    messages=[
        {"role": "user", "content": prompt}
    ]
)

print(f"Citizen said: {tanglish_complaint}")
print("")
print("LokaVox understood:")
print(response2.choices[0].message.content)

# TEST 3: Hinglish complaint
print("")
print("=" * 50)
print("TEST 3: Hinglish complaint (Hindi + English mix)")
print("=" * 50)

hinglish_complaint = "Bhai mere gali mein kuda nahi uthaya 3 din se, bahut smell aa raha hai, please jaldi karo"

prompt2 = f"""
You are LokaVox, an AI assistant for Indian municipal corporations.
A citizen has submitted the following complaint. It may be in Tamil, Hindi, English, or a mix.

Complaint: "{hinglish_complaint}"

Extract the following and respond ONLY in this exact format, nothing else:

DEPARTMENT: [one of: Roads, Water, Sanitation, Electricity, Other]
URGENCY: [one of: High, Medium, Low]
CATEGORY: [short label like Pothole, Water Leak, Garbage, Streetlight, etc.]
SUMMARY: [one sentence in plain English describing the complaint]
LANGUAGE: [what language or mix was detected]
"""

response3 = client.chat.completions.create(
    model="llama-3.3-70b-versatile",
    messages=[
        {"role": "user", "content": prompt2}
    ]
)

print(f"Citizen said: {hinglish_complaint}")
print("")
print("LokaVox understood:")
print(response3.choices[0].message.content)

print("")
print("=" * 50)
print("✓ All Day 1 tests complete! LokaVox's brain is working.")
print("=" * 50)