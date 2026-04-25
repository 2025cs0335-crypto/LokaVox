# ============================================================
# LokaVox - dashboard.py
# This is the OFFICIALS side of the app.
# Municipality workers use this to:
# 1. See all complaints sorted by priority
# 2. See which departments are overwhelmed (heatmap)
# 3. Re-route complaints if AI got it wrong
# 4. Track officer performance
# Run with: streamlit run dashboard.py
# ============================================================

import streamlit as st
from database import get_all_complaints, update_complaint

st.set_page_config(
    page_title="LokaVox - Officials Dashboard",
    page_icon="🏛️",
    layout="wide"        # Wide layout gives more space for tables
)

# ============================================================
# FETCH LIVE DATA FROM SUPABASE
# ============================================================

# Load complaints from database (with auto-refresh button)
if st.button("🔄 Refresh Data"):
    st.cache_data.clear()

@st.cache_data(ttl=10)  # Cache for 10 seconds to avoid hitting DB on every click
def load_complaints():
    return get_all_complaints()

complaints = load_complaints()

# ============================================================
# HEADER
# ============================================================

st.title("🏛️ LokaVox — Officials Dashboard")
st.markdown("Municipality control panel — track, route, and resolve complaints")
st.divider()

# ============================================================
# SECTION 1: TOP STATS (the big numbers at the top)
# ============================================================

# Map database fields to match what the rest of the code expects
# Database uses 'priority_score' but dashboard code uses 'priority'
# Preserve the original 'id' (database row ID) and also create a display 'ticket_id'
for c in complaints:
    c['priority'] = c.get('priority_score', 3)  # Default to 3 if missing
    c['display_id'] = c.get('ticket_id', f"LKV-{c.get('id', '????')}")  # For display
    # Keep 'id' as is - it's the database row ID needed for updates

total = len(complaints)
resolved = len([c for c in complaints if c["status"] == "Resolved"])
high_priority = len([c for c in complaints if c["urgency"] == "High"])
total_upvotes = sum(c["upvotes"] for c in complaints)

# Show 4 metric cards in a row
col1, col2, col3, col4 = st.columns(4)

with col1:
    st.metric("📋 Total Complaints", total)
with col2:
    st.metric("✅ Resolved", resolved)
with col3:
    st.metric("🚨 High Priority", high_priority)
with col4:
    st.metric("👍 Total Upvotes", total_upvotes)

st.divider()

# ============================================================
# SECTION 2: HEATMAP — Which departments are overwhelmed?
# This is the feature that detects SYSTEMIC failures
# ============================================================

st.markdown("### 🔥 Department Heatmap")
st.markdown("*Departments with 3+ active complaints are flagged as systemic issues*")

# Count complaints per department (excluding resolved ones)
dept_counts = {}
for c in complaints:
    if c["status"] != "Resolved":
        dept = c["department"]
        dept_counts[dept] = dept_counts.get(dept, 0) + 1

# Show each department with a warning if overwhelmed
cols = st.columns(len(dept_counts))
for i, (dept, count) in enumerate(sorted(dept_counts.items(), key=lambda x: x[1], reverse=True)):
    with cols[i]:
        if count >= 3:
            # Systemic failure — show in red
            st.error(f"🚨 **{dept}**\n\n{count} active complaints\n\n⚠️ Systemic Issue")
        elif count == 2:
            # Getting busy — show in yellow
            st.warning(f"⚡ **{dept}**\n\n{count} active complaints")
        else:
            # Normal — show in green
            st.success(f"✅ **{dept}**\n\n{count} active complaint")

st.divider()

# ============================================================
# SECTION 3: COMPLAINTS TABLE with filters and re-routing
# ============================================================

st.markdown("### 📋 All Complaints")

# Filter controls in a row
col1, col2, col3 = st.columns(3)

with col1:
    filter_dept = st.selectbox(
        "Filter by Department",
        ["All", "Roads", "Sanitation", "Electricity", "Water", "Other"]
    )

with col2:
    filter_status = st.selectbox(
        "Filter by Status",
        ["All", "Submitted", "Acknowledged", "Assigned", "In Progress", "Resolved"]
    )

with col3:
    filter_urgency = st.selectbox(
        "Filter by Urgency",
        ["All", "High", "Medium", "Low"]
    )

# Apply filters
filtered = complaints
if filter_dept != "All":
    filtered = [c for c in filtered if c["department"] == filter_dept]
if filter_status != "All":
    filtered = [c for c in filtered if c["status"] == filter_status]
if filter_urgency != "All":
    filtered = [c for c in filtered if c["urgency"] == filter_urgency]

# Sort by priority score (highest first)
filtered = sorted(filtered, key=lambda x: x["priority"], reverse=True)

st.markdown(f"*Showing {len(filtered)} complaints*")

# Show each complaint as an expandable card
for c in filtered:

    # Color code the urgency
    if c["urgency"] == "High":
        urgency_icon = "🔴"
    elif c["urgency"] == "Medium":
        urgency_icon = "🟡"
    else:
        urgency_icon = "🟢"

    # Status icon
    status_icons = {
        "Submitted": "📬",
        "Acknowledged": "👀",
        "Assigned": "👷",
        "In Progress": "🔧",
        "Resolved": "✅"
    }
    status_icon = status_icons.get(c["status"], "📋")

    # Each complaint is an expandable section
    with st.expander(
        f"{urgency_icon} {c['display_id']} | {c['department']} | {c['text'][:50]}... | {status_icon} {c['status']} | 👍 {c['upvotes']}"
    ):
        # Show full details
        col1, col2 = st.columns(2)

        with col1:
            st.markdown(f"**Full complaint:** {c['text']}")
            st.markdown(f"**Ward:** {c['ward']}")
            st.markdown(f"**Assigned Officer:** {c['officer']}")

        with col2:
            st.markdown(f"**Priority Score:** {c['priority']}/9")
            st.markdown(f"**Upvotes:** {c['upvotes']}")

            # Re-routing dropdown (feedback mechanism)
            new_dept = st.selectbox(
                "Re-route to different department?",
                ["Roads", "Sanitation", "Electricity", "Water", "Other"],
                index=["Roads", "Sanitation", "Electricity", "Water", "Other"].index(c["department"]),
                key=f"dept_{c['display_id']}"
            )

            # Status update dropdown
            new_status = st.selectbox(
                "Update status",
                ["Submitted", "Acknowledged", "Assigned", "In Progress", "Resolved"],
                index=["Submitted", "Acknowledged", "Assigned", "In Progress", "Resolved"].index(c["status"]),
                key=f"status_{c['display_id']}"
            )

            if st.button("💾 Save Changes", key=f"save_{c['display_id']}"):
                # Update in database using the real database ID
                db_id = c.get('id')  # This is actually the Supabase row ID
                if db_id and (new_dept != c["department"] or new_status != c["status"]):
                    success = update_complaint(db_id, {
                        "department": new_dept,
                        "status": new_status
                    })
                    if success:
                        st.success("✅ Updated successfully!")
                        st.cache_data.clear()  # Clear cache to show fresh data
                        st.rerun()
                    else:
                        st.error("❌ Update failed - check database connection")
                else:
                    st.info("No changes detected")

st.divider()

# ============================================================
# SECTION 4: OFFICER PERFORMANCE TABLE
# ============================================================

st.markdown("### 👷 Officer Performance")

officers = {}
for c in complaints:
    name = c["officer"]
    if name not in officers:
        officers[name] = {"assigned": 0, "resolved": 0}
    officers[name]["assigned"] += 1
    if c["status"] == "Resolved":
        officers[name]["resolved"] += 1

# Show officer stats
for officer, stats in officers.items():
    rate = round((stats["resolved"] / stats["assigned"]) * 100) if stats["assigned"] > 0 else 0
    col1, col2, col3, col4 = st.columns(4)
    with col1:
        st.markdown(f"**{officer}**")
    with col2:
        st.markdown(f"📋 {stats['assigned']} assigned")
    with col3:
        st.markdown(f"✅ {stats['resolved']} resolved")
    with col4:
        if rate >= 90:
            st.success(f"{rate}% ⭐")
        elif rate >= 70:
            st.warning(f"{rate}%")
        else:
            st.error(f"{rate}%")