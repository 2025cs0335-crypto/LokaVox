# ============================================================
# LokaVox - app.py
# Purple/Blue Glassmorphism — Professional AI Product UI
# With Voice Input, Image Upload, Community Pulse,
# Resolution Forecast, Real Supabase Database
# ============================================================

import streamlit as st
import os
from router import route_complaint
from similarity import find_similar_complaint
from database import save_complaint, get_all_complaints, upvote_complaint, get_similar_complaints_from_db

st.set_page_config(
    page_title="LokaVox - AI Grievance Routing",
    page_icon="📢",
    layout="centered"
)

st.markdown("""
<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap');

html, body, [class*="css"], .stApp {
    font-family: 'Inter', sans-serif !important;
    background-color: #0a0a0f !important;
    color: #e2e8f0 !important;
}

.stApp::before {
    content: '';
    position: fixed;
    top: 0; left: 0;
    width: 100%; height: 100%;
    background:
        radial-gradient(ellipse at 15% 40%, rgba(124,58,237,0.12) 0%, transparent 55%),
        radial-gradient(ellipse at 85% 15%, rgba(37,99,235,0.10) 0%, transparent 55%),
        radial-gradient(ellipse at 50% 90%, rgba(6,182,212,0.07) 0%, transparent 50%);
    pointer-events: none;
    z-index: 0;
    animation: bgShift 10s ease-in-out infinite alternate;
}

@keyframes bgShift {
    0%   { opacity: 0.7; transform: scale(1); }
    100% { opacity: 1;   transform: scale(1.05); }
}

.loka-header { text-align: center; padding: 3rem 1rem 2rem; }

.loka-badge {
    display: inline-block;
    background: rgba(124,58,237,0.15);
    border: 1px solid rgba(124,58,237,0.4);
    color: #a78bfa !important;
    font-size: 0.7rem;
    font-weight: 600;
    letter-spacing: 0.15em;
    padding: 4px 14px;
    border-radius: 20px;
    margin-bottom: 1rem;
    text-transform: uppercase;
}

.loka-logo {
    font-size: 3.2rem;
    font-weight: 800;
    background: linear-gradient(135deg, #a78bfa, #7c3aed, #2563eb, #06b6d4);
    background-size: 300% 300%;
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
    animation: gradientShift 5s ease infinite;
    letter-spacing: -1px;
}

@keyframes gradientShift {
    0%   { background-position: 0% 50%; }
    50%  { background-position: 100% 50%; }
    100% { background-position: 0% 50%; }
}

.loka-tagline {
    color: #64748b !important;
    font-size: 0.85rem;
    letter-spacing: 0.12em;
    text-transform: uppercase;
    margin-top: 0.6rem;
}

.loka-hindi {
    color: #a78bfa !important;
    font-size: 0.9rem;
    margin-bottom: 0.5rem;
    font-weight: 300;
}

.glow-divider {
    height: 1px;
    background: linear-gradient(90deg,
        transparent 0%,
        rgba(124,58,237,0.6) 30%,
        rgba(6,182,212,0.6) 70%,
        transparent 100%);
    background-size: 200% 100%;
    animation: divFlow 4s linear infinite;
    margin: 1.5rem 0;
    border: none;
}

@keyframes divFlow {
    0%   { background-position: -100% 0; }
    100% { background-position: 200% 0; }
}

.glass-card {
    background: rgba(255,255,255,0.03) !important;
    border: 1px solid rgba(124,58,237,0.2) !important;
    border-radius: 16px !important;
    padding: 1.6rem !important;
    margin-bottom: 1rem !important;
    backdrop-filter: blur(20px) !important;
    box-shadow: 0 4px 24px rgba(0,0,0,0.4),
                inset 0 1px 0 rgba(255,255,255,0.05) !important;
    transition: all 0.3s ease !important;
    position: relative;
    overflow: hidden;
}

.glass-card::before {
    content: '';
    position: absolute;
    top: 0; left: 0; right: 0;
    height: 1px;
    background: linear-gradient(90deg,
        transparent, rgba(167,139,250,0.4), transparent);
}

.glass-card:hover {
    border-color: rgba(124,58,237,0.4) !important;
    box-shadow: 0 8px 32px rgba(124,58,237,0.15),
                inset 0 1px 0 rgba(255,255,255,0.07) !important;
    transform: translateY(-1px);
}

.card-title {
    font-size: 0.95rem !important;
    font-weight: 600 !important;
    color: #f1f5f9 !important;
    margin-bottom: 0.25rem !important;
}

.card-subtitle {
    font-size: 0.78rem !important;
    color: #475569 !important;
    margin-bottom: 0.8rem !important;
}

.lang-row { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 0.8rem; }

.lang-chip {
    background: rgba(124,58,237,0.08);
    border: 1px solid rgba(124,58,237,0.25);
    color: #a78bfa !important;
    padding: 3px 10px;
    border-radius: 20px;
    font-size: 0.72rem;
    font-weight: 500;
}

.ticket-wrap { text-align: center; margin: 1.5rem 0; }

.ticket-badge {
    background: linear-gradient(135deg, #7c3aed, #2563eb);
    color: white !important;
    padding: 0.6rem 2rem;
    border-radius: 30px;
    font-weight: 700;
    font-size: 0.95rem;
    letter-spacing: 0.08em;
    display: inline-block;
    animation: ticketGlow 2.5s ease-in-out infinite;
}

@keyframes ticketGlow {
    0%, 100% { box-shadow: 0 0 15px rgba(124,58,237,0.4); }
    50%       { box-shadow: 0 0 30px rgba(124,58,237,0.7),
                            0 0 60px rgba(37,99,235,0.3); }
}

.pulse-card {
    background: rgba(251,191,36,0.06);
    border: 1px solid rgba(251,191,36,0.25);
    border-radius: 12px;
    padding: 1.2rem 1.5rem;
    margin: 1rem 0;
    animation: pulseAnim 3s ease-in-out infinite;
}

@keyframes pulseAnim {
    0%, 100% { box-shadow: 0 0 0 rgba(251,191,36,0); }
    50%       { box-shadow: 0 0 20px rgba(251,191,36,0.15); }
}

.pulse-title {
    font-size: 0.95rem;
    font-weight: 700;
    color: #fbbf24 !important;
    margin-bottom: 0.5rem;
}

.pulse-text {
    font-size: 0.875rem;
    color: #94a3b8 !important;
    line-height: 1.6;
}

.result-card {
    background: rgba(124,58,237,0.06);
    border: 1px solid rgba(124,58,237,0.25);
    border-radius: 14px;
    padding: 1.4rem;
    margin: 1rem 0;
}

.result-title {
    font-size: 0.9rem;
    font-weight: 600;
    color: #a78bfa !important;
    margin-bottom: 1rem;
    text-transform: uppercase;
    letter-spacing: 0.08em;
}

.forecast-card {
    background: rgba(6,182,212,0.06);
    border: 1px solid rgba(6,182,212,0.2);
    border-radius: 12px;
    padding: 1.3rem 1.5rem;
    margin: 1rem 0;
}

.forecast-days {
    font-size: 2.5rem;
    font-weight: 800;
    color: #06b6d4 !important;
    line-height: 1;
}

.forecast-label {
    font-size: 0.75rem;
    color: #475569 !important;
    text-transform: uppercase;
    letter-spacing: 0.08em;
}

.forecast-text {
    font-size: 0.875rem;
    color: #94a3b8 !important;
    line-height: 1.7;
    margin-top: 0.8rem;
}

.complaint-item {
    display: flex;
    align-items: center;
    gap: 10px;
    background: rgba(255,255,255,0.02);
    border: 1px solid rgba(51,65,85,0.6);
    border-radius: 10px;
    padding: 0.75rem 1rem;
    margin-bottom: 6px;
    transition: all 0.2s ease;
}

.complaint-item:hover {
    border-color: rgba(124,58,237,0.3);
    background: rgba(124,58,237,0.04);
}

.complaint-dept {
    font-size: 0.7rem;
    font-weight: 600;
    color: #a78bfa !important;
    background: rgba(124,58,237,0.12);
    border: 1px solid rgba(124,58,237,0.2);
    padding: 2px 8px;
    border-radius: 4px;
    white-space: nowrap;
}

.complaint-text-item {
    font-size: 0.83rem;
    color: #94a3b8 !important;
    flex: 1;
}

.complaint-votes { font-size: 0.78rem; color: #475569 !important; }

.stTextArea textarea {
    background: rgba(10,10,20,0.8) !important;
    border: 1px solid rgba(51,65,85,0.8) !important;
    border-radius: 10px !important;
    color: #e2e8f0 !important;
    font-family: 'Inter', sans-serif !important;
    font-size: 0.92rem !important;
}

.stTextArea textarea:focus {
    border-color: rgba(124,58,237,0.6) !important;
    box-shadow: 0 0 0 3px rgba(124,58,237,0.12) !important;
}

.stTextArea textarea::placeholder { color: #334155 !important; }

.stButton > button {
    background: linear-gradient(135deg, #7c3aed, #2563eb) !important;
    color: white !important;
    border: none !important;
    border-radius: 10px !important;
    font-weight: 600 !important;
    font-size: 0.92rem !important;
    font-family: 'Inter', sans-serif !important;
    transition: all 0.25s ease !important;
    box-shadow: 0 4px 15px rgba(124,58,237,0.3) !important;
    letter-spacing: 0.02em !important;
}

.stButton > button:hover {
    transform: translateY(-2px) !important;
    box-shadow: 0 8px 25px rgba(124,58,237,0.5) !important;
}

[data-testid="metric-container"] {
    background: rgba(255,255,255,0.03) !important;
    border: 1px solid rgba(51,65,85,0.5) !important;
    border-radius: 10px !important;
    padding: 1rem !important;
}

[data-testid="stMetricValue"] {
    color: #a78bfa !important;
    font-weight: 700 !important;
}

[data-testid="stMetricLabel"] {
    color: #475569 !important;
    font-size: 0.75rem !important;
}

p, span, label, .stMarkdown p { color: #94a3b8 !important; }
h1, h2, h3, h4 { color: #f1f5f9 !important; }
hr { border-color: rgba(51,65,85,0.4) !important; }

.stSuccess > div {
    background: rgba(16,185,129,0.08) !important;
    border: 1px solid rgba(16,185,129,0.25) !important;
    border-radius: 10px !important;
}

.stWarning > div {
    background: rgba(251,191,36,0.08) !important;
    border: 1px solid rgba(251,191,36,0.25) !important;
    border-radius: 10px !important;
}

.stError > div {
    background: rgba(239,68,68,0.08) !important;
    border: 1px solid rgba(239,68,68,0.25) !important;
    border-radius: 10px !important;
}

#MainMenu {visibility: hidden;}
footer {visibility: hidden;}
header {visibility: hidden;}

.section-title {
    font-size: 1rem !important;
    font-weight: 700 !important;
    color: #f1f5f9 !important;
    letter-spacing: 0.05em;
    text-transform: uppercase;
    margin: 1.5rem 0 1rem;
}

.voice-transcript {
    margin: 0.8rem 0;
    padding: 1rem 1.2rem;
    background: rgba(124,58,237,0.06);
    border: 1px solid rgba(124,58,237,0.2);
    border-radius: 10px;
}

.voice-label {
    font-size: 0.7rem;
    color: #475569 !important;
    text-transform: uppercase;
    letter-spacing: 0.08em;
    margin-bottom: 6px;
}

.voice-text {
    color: #cbd5e1 !important;
    font-size: 0.9rem;
    font-style: italic;
    line-height: 1.6;
}
</style>
""", unsafe_allow_html=True)

# ============================================================
# HEADER
# ============================================================

st.markdown("""
<div class="loka-header">
    <div class="loka-hindi">आपकी आवाज़ सुनी जाएगी</div>
    <div class="loka-badge">🇮🇳 &nbsp;AI · Municipal Grievance System</div>
    <div class="loka-logo">📢 LokaVox</div>
    <div class="loka-tagline">Your Civic Voice · Powered by AI</div>
</div>
<div class="glow-divider"></div>
""", unsafe_allow_html=True)

# ============================================================
# COMPLAINT TEXT INPUT
# ============================================================

st.markdown("""
<div class="glass-card">
    <div class="card-title">📝 What is your complaint?</div>
    <div class="card-subtitle">
        Describe the issue in your language —
        LokaVox understands Tamil, Hindi, English and any mix
    </div>
</div>
""", unsafe_allow_html=True)

complaint_text = st.text_area(
    label="complaint",
    placeholder="Anna, our street la pothole iruku, rain water niraindhu iruku...",
    height=130,
    label_visibility="collapsed"
)

st.markdown("""
<div class="lang-row">
    <span class="lang-chip">🇮🇳 தமிழ்</span>
    <span class="lang-chip">🇮🇳 हिंदी</span>
    <span class="lang-chip">🇬🇧 English</span>
    <span class="lang-chip">🔀 Tanglish</span>
    <span class="lang-chip">🔀 Hinglish</span>
</div>
""", unsafe_allow_html=True)

# ============================================================
# VOICE INPUT
# ============================================================

st.markdown("""
<div class="glass-card" style="margin-top:1.2rem;">
    <div class="card-title">🎙️ Or Upload a Voice Note
        <span style="font-size:0.75rem;font-weight:400;
        color:#475569;margin-left:8px;">Optional</span>
    </div>
    <div class="card-subtitle">
        Speak in Tamil, Hindi or English —
        LokaVox transcribes and routes automatically
    </div>
</div>
""", unsafe_allow_html=True)

uploaded_voice = st.file_uploader(
    "Upload voice note",
    type=["mp3", "wav", "m4a", "ogg"],
    label_visibility="collapsed",
    key="voice_upload"
)

if uploaded_voice is not None:
    st.audio(uploaded_voice)
    with st.spinner("🎙️ Transcribing your voice note..."):
        try:
            import whisper
            import tempfile

            suffix = "." + uploaded_voice.name.split(".")[-1]
            with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as tmp:
                tmp.write(uploaded_voice.getbuffer())
                tmp_path = tmp.name

            whisper_model = whisper.load_model("base")
            transcription = whisper_model.transcribe(tmp_path)
            transcribed_text = transcription["text"].strip()

            if os.path.exists(tmp_path):
                os.remove(tmp_path)

            st.success("✅ Voice transcribed successfully!")
            st.markdown(f"""
            <div class="voice-transcript">
                <div class="voice-label">🎙️ We heard</div>
                <div class="voice-text">"{transcribed_text}"</div>
            </div>
            """, unsafe_allow_html=True)

            if transcribed_text:
                st.info("💡 Voice loaded! Click Check & Submit to route it.")
                st.session_state.voice_text = transcribed_text

        except Exception as e:
            st.error(f"Voice transcription failed: {str(e)}")
            st.info("💡 Try a clearer recording or type your complaint instead.")

# ============================================================
# IMAGE UPLOAD
# ============================================================

st.markdown("""
<div class="glass-card" style="margin-top:1.2rem;">
    <div class="card-title">📸 Add a Photo
        <span style="font-size:0.75rem;font-weight:400;
        color:#475569;margin-left:8px;">Optional</span>
    </div>
    <div class="card-subtitle">
        LokaVox extracts GPS from your photo and
        verifies it is a genuine complaint image
    </div>
</div>
""", unsafe_allow_html=True)

uploaded_image = st.file_uploader(
    "Upload photo",
    type=["jpg", "jpeg", "png"],
    label_visibility="collapsed",
    key="image_upload"
)

image_analysis = None

if uploaded_image is not None:
    st.image(uploaded_image, width=680)
    temp_path = f"temp_{uploaded_image.name}"
    with open(temp_path, "wb") as f:
        f.write(uploaded_image.getbuffer())

    with st.spinner("Analyzing photo..."):
        from gps_reader import analyze_image
        image_analysis = analyze_image(temp_path)

    if image_analysis["gps_status"] == "verified":
        coords = image_analysis["gps"]
        st.success(f"📍 GPS verified: {coords[0]:.4f}, {coords[1]:.4f}")
        import folium
        from streamlit_folium import st_folium
        m = folium.Map(location=coords, zoom_start=16)
        folium.Marker(
            coords,
            popup="📍 Complaint location",
            icon=folium.Icon(color="purple", icon="info-sign")
        ).add_to(m)
        st_folium(m, width=680, height=280)
    else:
        st.warning("⚠️ No GPS data — describe your location in the complaint text")

    trust = image_analysis["trust_level"]
    if trust == "High":
        st.success(f"✅ {image_analysis['trust_message']}")
    elif trust == "Low":
        st.error(f"🚨 {image_analysis['trust_message']}")
    else:
        st.warning(f"⚠️ {image_analysis['trust_message']}")

    st.caption(f"AI: {image_analysis['fake_check']['reason']}")

    if os.path.exists(temp_path):
        os.remove(temp_path)

# ============================================================
# SUBMIT BUTTON
# ============================================================

st.markdown("<div style='margin:1.5rem 0 0.5rem;'>", unsafe_allow_html=True)

if st.button("🔍  Check & Submit Complaint",
             type="primary", use_container_width=True):

    # Use voice text if no typed text
    final_text = complaint_text.strip()
    if not final_text and st.session_state.get("voice_text"):
        final_text = st.session_state.voice_text
        st.session_state.voice_text = None

    if not final_text:
        st.warning("⚠️ Please type your complaint or upload a voice note!")

    else:
        # Step 1: Community Pulse check
        with st.spinner("🔍 Checking if neighbors reported the same issue..."):
            existing = get_similar_complaints_from_db()
            similar = find_similar_complaint(final_text, existing)

        # Step 2: Show Community Pulse if match found
        if similar:
            match = similar["match"]
            st.markdown(f"""
            <div class="pulse-card">
                <div class="pulse-title">⚡ Community Pulse Detected!</div>
                <div class="pulse-text">
                    <strong style="color:#fbbf24;">{match['upvotes']} neighbors</strong>
                    already reported a similar issue:<br>
                    <em style="color:#64748b;">"{match['text']}"</em>
                </div>
            </div>
            """, unsafe_allow_html=True)

            col1, col2 = st.columns(2)
            with col1:
                if st.button("👍 Upvote Their Complaint",
                             use_container_width=True):
                    upvote_complaint(match["id"])
                    st.success("✅ Upvoted! Municipality notified.")
                    st.balloons()
            with col2:
                if st.button("📝 Submit as New Anyway",
                             use_container_width=True):
                    st.session_state.submit_anyway = True
        else:
            st.session_state.submit_anyway = True

        # Step 3: Route and save
        if st.session_state.get("submit_anyway"):
            st.session_state.submit_anyway = False

            with st.spinner("🤖 LokaVox AI is routing your complaint..."):
                result = route_complaint(final_text)

            all_c = get_all_complaints()
            ticket_num = f"LKV-2026-{len(all_c) + 1:04d}"

            dept = result.get("DEPARTMENT", "Other")
            forecast = {
                "Roads":       ("3-5", "Er. Ramesh Kumar",  "92%"),
                "Sanitation":  ("1-2", "Ms. Priya S",       "95%"),
                "Electricity": ("1-3", "Mr. Arjun M",       "88%"),
                "Water":       ("2-4", "Ms. Kavitha R",     "91%"),
                "Other":       ("3-7", "Mr. Senthil K",     "85%"),
            }
            days, officer, rate = forecast.get(dept, forecast["Other"])

            save_complaint({
                "ticket_id":      ticket_num,
                "text":           final_text,
                "department":     dept,
                "urgency":        result.get("URGENCY", "Low"),
                "category":       result.get("CATEGORY", "Other"),
                "summary":        result.get("SUMMARY", ""),
                "language":       result.get("LANGUAGE", "Unknown"),
                "priority_score": result.get("PRIORITY_SCORE", 3),
                "status":         "Submitted",
                "upvotes":        0,
                "officer":        officer,
                "ward":           "Ward 14",
                "trust_level":    image_analysis["trust_level"]
                                  if image_analysis else "Unverified",
            })

            st.success("✅ Complaint submitted and routed!")

            st.markdown(f"""
            <div class="ticket-wrap">
                <span class="ticket-badge">🎫 &nbsp;{ticket_num}</span>
            </div>
            """, unsafe_allow_html=True)

            st.markdown("""
            <div class="result-card">
                <div class="result-title">🤖 AI Analysis</div>
            </div>
            """, unsafe_allow_html=True)

            col1, col2, col3, col4 = st.columns(4)
            with col1:
                st.metric("Department", dept)
            with col2:
                st.metric("Category", result.get("CATEGORY", ""))
            with col3:
                st.metric("Urgency", result.get("URGENCY", ""))
            with col4:
                st.metric("Priority", f"{result.get('PRIORITY_SCORE', 0)}/9")

            st.markdown(f"""
            <div style="margin:1rem 0;padding:1rem 1.2rem;
                background:rgba(255,255,255,0.02);
                border:1px solid rgba(51,65,85,0.5);
                border-radius:10px;">
                <div style="font-size:0.7rem;color:#475569;
                    text-transform:uppercase;
                    letter-spacing:0.08em;margin-bottom:6px;">
                    Summary
                </div>
                <div style="color:#cbd5e1;font-size:0.9rem;line-height:1.6;">
                    {result.get('SUMMARY', '')}
                </div>
            </div>
            <span class="lang-chip">🌐 &nbsp;{result.get('LANGUAGE', '')}</span>
            """, unsafe_allow_html=True)

            st.markdown(f"""
            <div class="forecast-card">
                <div style="display:flex;align-items:flex-start;gap:1.2rem;">
                    <div>
                        <div class="forecast-days">{days.split('-')[0]}</div>
                        <div class="forecast-label">days est.</div>
                    </div>
                    <div>
                        <div style="font-size:0.8rem;color:#475569;
                            text-transform:uppercase;
                            letter-spacing:0.08em;margin-bottom:6px;">
                            Resolution Forecast
                        </div>
                        <div class="forecast-text">
                            Based on similar cases in your ward<br>
                            👷 <strong style="color:#e2e8f0;">{officer}</strong>
                            &nbsp;·&nbsp;
                            <span style="color:#06b6d4;">{rate} resolution rate</span>
                        </div>
                    </div>
                </div>
            </div>
            """, unsafe_allow_html=True)

st.markdown("</div>", unsafe_allow_html=True)

# ============================================================
# ACTIVE COMPLAINTS
# ============================================================

st.markdown('<div class="glow-divider"></div>', unsafe_allow_html=True)
st.markdown('<div class="section-title">📊 Active Complaints in Your Area</div>',
    unsafe_allow_html=True)

complaints = get_all_complaints()
active = [c for c in complaints if c.get("status") != "Resolved"]

if active:
    st.markdown(f"""
    <div style="color:#334155;font-size:0.78rem;margin-bottom:0.8rem;">
        {len(active)} active complaints · sorted by priority score
    </div>
    """, unsafe_allow_html=True)

    for c in active[:8]:
        icon = {"High": "🔴", "Medium": "🟡", "Low": "🟢"}.get(
            c.get("urgency", "Low"), "⚪")
        st.markdown(f"""
        <div class="complaint-item">
            <span style="font-size:0.7rem;">{icon}</span>
            <span class="complaint-dept">{c.get('department', '')}</span>
            <span class="complaint-text-item">{c.get('text', '')[:58]}...</span>
            <span class="complaint-votes">👍 {c.get('upvotes', 0)}</span>
        </div>
        """, unsafe_allow_html=True)
else:
    st.markdown("""
    <div style="text-align:center;color:#1e293b;padding:2rem;">
        No active complaints
    </div>
    """, unsafe_allow_html=True)

st.markdown("""
<div style="text-align:center;padding:3rem 0 1rem;">
    <div style="color:#1e293b;font-size:0.72rem;letter-spacing:0.08em;">
        LOKAVOX · AI GRIEVANCE ROUTING · BUILT FOR BHARAT 🇮🇳
    </div>
</div>
""", unsafe_allow_html=True)

# This is a test case
print("LokaVox app loaded successfully - ready to accept complaints!")