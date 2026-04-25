# ============================================================
# LokaVox - database.py
# This file handles everything related to the database.
# All saving and loading of complaints goes through here.
# ============================================================

import os
from supabase import create_client
from dotenv import load_dotenv

load_dotenv()

# Connect to Supabase
url = os.getenv("SUPABASE_URL")
key = os.getenv("SUPABASE_KEY")
supabase = create_client(url, key)


def save_complaint(complaint_data):
    """
    Saves a new complaint to the database.
    complaint_data is a dictionary with all complaint details.
    """
    try:
        result = supabase.table("complaints").insert(complaint_data).execute()
        return result.data[0] if result.data else None
    except Exception as e:
        print(f"Error saving complaint: {e}")
        return None


def get_all_complaints():
    """
    Gets all complaints from the database.
    Returns them sorted by priority score (highest first).
    """
    try:
        result = supabase.table("complaints")\
            .select("*")\
            .order("priority_score", desc=True)\
            .execute()
        return result.data
    except Exception as e:
        print(f"Error getting complaints: {e}")
        return []


def get_complaints_by_department(department):
    """
    Gets all complaints for a specific department.
    """
    try:
        result = supabase.table("complaints")\
            .select("*")\
            .eq("department", department)\
            .execute()
        return result.data
    except Exception as e:
        print(f"Error getting complaints by department: {e}")
        return []


def upvote_complaint(complaint_id):
    """
    Adds one upvote to an existing complaint.
    """
    try:
        # First get current upvote count
        current = supabase.table("complaints")\
            .select("upvotes")\
            .eq("id", complaint_id)\
            .execute()

        if current.data:
            current_upvotes = current.data[0]["upvotes"]
            # Then increment it by 1
            supabase.table("complaints")\
                .update({"upvotes": current_upvotes + 1})\
                .eq("id", complaint_id)\
                .execute()
            return True
    except Exception as e:
        print(f"Error upvoting: {e}")
        return False


def update_complaint(complaint_id, updates):
    """
    Updates a complaint's department or status.
    Used by officials in the dashboard.
    """
    try:
        supabase.table("complaints")\
            .update(updates)\
            .eq("id", complaint_id)\
            .execute()
        return True
    except Exception as e:
        print(f"Error updating complaint: {e}")
        return False


def get_similar_complaints_from_db(department=None):
    """
    Gets open complaints for similarity checking.
    Only returns unresolved complaints.
    """
    try:
        query = supabase.table("complaints")\
            .select("id, text, upvotes, department")\
            .neq("status", "Resolved")

        if department:
            query = query.eq("department", department)

        result = query.execute()
        return result.data
    except Exception as e:
        print(f"Error getting complaints for similarity: {e}")
        return []


def test_connection():
    """
    Quick test to make sure database is connected.
    """
    try:
        result = supabase.table("complaints").select("id").limit(1).execute()
        print("✓ Supabase connected successfully!")
        return True
    except Exception as e:
        print(f"✗ Supabase connection failed: {e}")
        return False


# ============================================================
# TEST
# ============================================================

if __name__ == "__main__":
    print("Testing database connection...")
    test_connection()

    print("")
    print("Loading complaints from database...")
    complaints = get_all_complaints()
    print(f"Found {len(complaints)} complaints in database")

    if complaints:
        print("")
        print("First complaint:")
        c = complaints[0]
        print(f"  ID: {c['ticket_id']}")
        print(f"  Text: {c['text']}")
        print(f"  Department: {c['department']}")
        print(f"  Priority: {c['priority_score']}")