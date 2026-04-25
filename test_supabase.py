#!/usr/bin/env python3
"""
Quick test to verify Supabase connection and check what data exists
"""

import sys
sys.path.append('/mnt/project')

from database import get_all_complaints, test_connection

print("=" * 60)
print("LOKAVOX - SUPABASE CONNECTION TEST")
print("=" * 60)
print()

# Test 1: Connection
print("Test 1: Testing Supabase connection...")
if test_connection():
    print("✅ Connected successfully!")
else:
    print("❌ Connection failed - check .env file")
    sys.exit(1)

print()
print("=" * 60)
print()

# Test 2: Fetch all complaints
print("Test 2: Fetching all complaints from database...")
complaints = get_all_complaints()

if not complaints:
    print("⚠️  No complaints found in database")
    print()
    print("This is normal if you just created the table.")
    print("The SQL script should have inserted 2 test complaints.")
    print("Did you run the entire SQL script in Supabase SQL Editor?")
else:
    print(f"✅ Found {len(complaints)} complaints in database")
    print()
    print("First complaint details:")
    c = complaints[0]
    print(f"  Ticket ID: {c.get('ticket_id', 'N/A')}")
    print(f"  Text: {c.get('text', 'N/A')}")
    print(f"  Department: {c.get('department', 'N/A')}")
    print(f"  Urgency: {c.get('urgency', 'N/A')}")
    print(f"  Priority Score: {c.get('priority_score', 'N/A')}")
    print(f"  Status: {c.get('status', 'N/A')}")
    print(f"  Upvotes: {c.get('upvotes', 'N/A')}")
    print()
    print("Active (non-resolved) complaints:")
    active = [c for c in complaints if c.get('status') != 'Resolved']
    print(f"  {len(active)} active complaints")
    for ac in active[:3]:
        print(f"    - {ac.get('ticket_id')}: {ac.get('text', '')[:50]}...")

print()
print("=" * 60)
print("✅ Test complete!")
print("=" * 60)