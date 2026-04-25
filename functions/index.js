const functions = require('firebase-functions');
const admin = require('firebase-admin');
const axios = require('axios');

admin.initializeApp();
const db = admin.firestore();

const GEMINI_API_KEY = functions.config().gemini?.key || process.env.GEMINI_API_KEY;
const GEMINI_URL = `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${GEMINI_API_KEY}`;

// ──────────────────────────────────────────────────────────────
// 1. On new complaint created → notify department
// ──────────────────────────────────────────────────────────────
exports.onComplaintCreated = functions.firestore
  .document('complaints/{complaintId}')
  .onCreate(async (snap, context) => {
    const complaint = snap.data();
    const { department, priority, summary, location, upvoteCount, isMasterComplaint } = complaint;

    if (!isMasterComplaint) return null; // Skip duplicates

    // Log to department_notifications collection
    await db.collection('department_notifications').add({
      department,
      complaintId: context.params.complaintId,
      priority,
      summary,
      location,
      reporterCount: upvoteCount,
      sentAt: admin.firestore.FieldValue.serverTimestamp(),
      status: 'pending',
      structuredReport: {
        what: summary,
        where: location,
        reporters: upvoteCount,
        priority: priority,
        department: department,
      }
    });

    console.log(`[NEW COMPLAINT] ${department}: ${summary} | Priority: ${priority}`);
    return null;
  });

// ──────────────────────────────────────────────────────────────
// 2. On upvote count change → re-route if priority escalated
// ──────────────────────────────────────────────────────────────
exports.onUpvoteEscalation = functions.firestore
  .document('complaints/{complaintId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    // Only act if priority changed
    if (before.priority === after.priority) return null;

    const { department, priority, summary, location, upvoteCount } = after;

    // Update the department notification with new priority
    const notifSnap = await db.collection('department_notifications')
      .where('complaintId', '==', context.params.complaintId)
      .limit(1)
      .get();

    if (!notifSnap.empty) {
      await notifSnap.docs[0].ref.update({
        priority,
        reporterCount: upvoteCount,
        escalatedAt: admin.firestore.FieldValue.serverTimestamp(),
        'structuredReport.reporters': upvoteCount,
        'structuredReport.priority': priority,
      });
    }

    console.log(`[ESCALATED] ${context.params.complaintId} → ${priority} (${upvoteCount} reports)`);
    return null;
  });

// ──────────────────────────────────────────────────────────────
// 3. Callable: Get department summary report
// ──────────────────────────────────────────────────────────────
exports.getDepartmentReport = functions.https.onCall(async (data, context) => {
  const { department } = data;

  const snap = await db.collection('complaints')
    .where('department', '==', department)
    .where('isMasterComplaint', '==', true)
    .orderBy('upvoteCount', 'desc')
    .limit(50)
    .get();

  const complaints = snap.docs.map(doc => {
    const d = doc.data();
    return {
      id: doc.id,
      what: d.summary,
      where: d.location,
      reporters: d.upvoteCount,
      priority: d.priority,
      status: d.status,
      issueType: d.issueType,
      createdAt: d.createdAt?.toDate()?.toISOString(),
    };
  });

  // Generate AI summary report
  const reportText = complaints.slice(0, 10).map(
    (c, i) => `${i+1}. [${c.priority.toUpperCase()}] ${c.what} at ${c.where} — ${c.reporters} reports`
  ).join('\n');

  let aiSummary = '';
  try {
    const res = await axios.post(GEMINI_URL, {
      contents: [{
        parts: [{
          text: `You are a government officer assistant. Summarize these civic complaints for the ${department} department in 3-4 bullet points highlighting the most urgent issues:\n${reportText}`
        }]
      }]
    });
    aiSummary = res.data.candidates[0].content.parts[0].text;
  } catch (e) {
    aiSummary = 'Summary unavailable';
  }

  return {
    department,
    totalComplaints: complaints.length,
    complaints,
    aiSummary,
    generatedAt: new Date().toISOString(),
  };
});

// ──────────────────────────────────────────────────────────────
// 4. Scheduled: Weekly department report (every Monday 8am IST)
// ──────────────────────────────────────────────────────────────
exports.weeklyDepartmentReport = functions.pubsub
  .schedule('0 2 * * 1') // 8am IST = 2:30am UTC, use 2 for simplicity
  .timeZone('Asia/Kolkata')
  .onRun(async () => {
    const departments = [
      'Roads & Infrastructure',
      'Water Supply',
      'Electricity Board',
      'Sanitation',
      'Public Works',
    ];

    for (const dept of departments) {
      const snap = await db.collection('complaints')
        .where('department', '==', dept)
        .where('status', '==', 'pending')
        .where('isMasterComplaint', '==', true)
        .orderBy('upvoteCount', 'desc')
        .limit(10)
        .get();

      const pendingCount = snap.size;
      const topComplaints = snap.docs.slice(0, 3).map(d => ({
        summary: d.data().summary,
        location: d.data().location,
        reporters: d.data().upvoteCount,
        priority: d.data().priority,
      }));

      await db.collection('weekly_reports').add({
        department: dept,
        weekOf: new Date().toISOString().split('T')[0],
        pendingCount,
        topComplaints,
        generatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      console.log(`[WEEKLY] ${dept}: ${pendingCount} pending`);
    }
    return null;
  });
