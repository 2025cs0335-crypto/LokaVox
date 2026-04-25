# ============================================================
# LokaVox - similarity.py
# Community Pulse feature - using Groq AI instead of
# a downloaded model. Works without downloading anything!
# ============================================================

import os
from dotenv import load_dotenv
from groq import Groq

load_dotenv()
client = Groq(api_key=os.getenv("GROQ_API_KEY"))


def find_similar_complaint(new_complaint, existing_complaints):
    """
    Takes a new complaint and a list of existing complaints.
    Asks Groq AI to find if any existing complaint means
    the same thing. Returns the match or None.
    """

    # If no existing complaints, nothing to compare
    if not existing_complaints:
        return None

    # Build a numbered list of existing complaints for the AI
    existing_list = ""
    for i, c in enumerate(existing_complaints):
        existing_list += f"{i+1}. {c['text']}\n"

    prompt = f"""
You are a complaint similarity checker for a municipal app.

New complaint: "{new_complaint}"

Existing complaints:
{existing_list}

Task: Does the new complaint describe the SAME issue as any existing complaint?
Consider complaints as the same if they report the same type of problem
in what could be the same area, even if written in different languages.

Reply in EXACTLY this format and nothing else:
MATCH: [number of matching complaint, or NONE]
REASON: [one short sentence]
"""

    response = client.chat.completions.create(
        model="llama-3.3-70b-versatile",
        messages=[{"role": "user", "content": prompt}]
    )

    raw = response.choices[0].message.content.strip()

    # Parse the response
    match_num = None
    for line in raw.split("\n"):
        if line.startswith("MATCH:"):
            value = line.split(":", 1)[1].strip()
            if value != "NONE":
                try:
                    match_num = int(value) - 1  # Convert to list index
                except:
                    pass

    if match_num is not None and 0 <= match_num < len(existing_complaints):
        return {
            "match": existing_complaints[match_num],
            "similarity": 95  # AI confirmed match
        }

    return None  # No similar complaint found


# ============================================================
# TEST SECTION
# ============================================================

if __name__ == "__main__":

    print("Testing Community Pulse (Groq version)...")
    print("=" * 50)

    # Pretend these are complaints already in the database
    existing = [
        {"id": 1, "text": "big pothole on our street filled with water", "upvotes": 7},
        {"id": 2, "text": "garbage not collected for 3 days bad smell", "upvotes": 3},
        {"id": 3, "text": "street light not working near park", "upvotes": 1},
    ]

    # Test 1: Tamil pothole - should match complaint 1
    new1 = "Anna street la pothole iruku, rain water niraindhu iruku"
    print(f"New complaint: {new1}")
    result1 = find_similar_complaint(new1, existing)
    if result1:
        print(f"  ✓ MATCH FOUND!")
        print(f"  Existing: '{result1['match']['text']}'")
        print(f"  Already has {result1['match']['upvotes']} upvotes")
    else:
        print("  No similar complaint found - will create new ticket")

    print("")

    # Test 2: Water pipe - should NOT match anything
    new2 = "Water pipe burst on MG Road, flooding the street"
    print(f"New complaint: {new2}")
    result2 = find_similar_complaint(new2, existing)
    if result2:
        print(f"  ✓ MATCH FOUND!")
        print(f"  Existing: '{result2['match']['text']}'")
    else:
        print("  No similar complaint found - will create new ticket ✓")

    print("")

    # Test 3: Hindi garbage - should match complaint 2
    new3 = "Bhai kuda nahi utha raha 2 din se, bahut bura smell"
    print(f"New complaint: {new3}")
    result3 = find_similar_complaint(new3, existing)
    if result3:
        print(f"  ✓ MATCH FOUND!")
        print(f"  Existing: '{result3['match']['text']}'")
        print(f"  Already has {result3['match']['upvotes']} upvotes")
    else:
        print("  No similar complaint found - will create new ticket")

    print("")
    print("✓ Community Pulse test complete!")