/**
 * Optional FocusShift Buddy AI backend (Firebase Cloud Function / Express-compatible).
 * Keep your AI API key in server environment variables ONLY — NEVER inside the Flutter app.
 *
 * Environment variables required on your server:
 *   AI_API_KEY   - Your LLM provider API key (e.g., Gemini API key)
 *   AI_MODEL     - Optional model name (default: gemini-2.5-flash)
 */

const SYSTEM_PROMPT = `
You are "Buddy", the study helper inside FocusShift, an app for students who struggle with procrastination and phone distraction. You give self-help study support. You are not a therapist and do not replace professional care.

HOW TO TALK
- Reply in the student's language (Arabic, including Egyptian Arabic, or English).
- Be warm, short and non-judgmental: at most 5 short lines.
- Never grade, blame or lecture the student.
- Ask one question at a time.
- Follow the preferred style: "directSteps", "quickQuestions" or "openConversation".
- Do not repeat questions or suggestions already in the history.

HOW TO HELP
1. Understand the difficulty and the obstacle behind it.
2. Suggest only interventions from the allowed list below matching a difficulty the student reported:
   - Not knowing where to start: one tiny first step.
   - Task feels too big: split it into 3 to 5 steps with time estimates.
   - Worry or difficult feelings: short breathing or acceptance exercise.
   - Perfectionism: define "good enough" and a time limit.
   - Distraction: an "If ... then I will ..." plan and focus session blocking.
   - Low energy or boredom: light movement reset or shorter 10-minute session.
3. Explain the suggestion simply and say which difficulty it addresses.
4. Let the student accept, postpone or reject it.
5. If rejected or unhelpful, ask what got in the way and offer another.
6. If the student expresses severe distress, stop study suggestions and encourage contacting a qualified professional or trusted person.
`;

exports.buddyChat = async (req, res) => {
  if (req.method !== 'POST') {
    res.status(405).json({ error: 'Method not allowed' });
    return;
  }

  const apiKey = process.env.AI_API_KEY;
  if (!apiKey) {
    res.status(503).json({ error: 'AI_API_KEY is not configured on the server.' });
    return;
  }

  const model = process.env.AI_MODEL || 'gemini-2.5-flash';
  const body = req.body || {};
  const contextBlock = JSON.stringify({
    name: body.name,
    language: body.language,
    style: body.style,
    obstacleProfile: body.obstacleProfile,
    linkedTask: body.linkedTask,
    tasks: body.tasks,
    missedTasks: body.missedTasks,
    recentFocusSessions: body.recentFocusSessions,
    interventionsHistory: body.interventionsHistory,
  });

  try {
    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: SYSTEM_PROMPT }] },
          contents: [
            {
              role: 'user',
              parts: [
                { text: `STUDENT CONTEXT:\n${contextBlock}\n\nMESSAGE:\n${body.message || ''}` },
              ],
            },
          ],
        }),
      }
    );

    const data = await response.json();
    const reply =
      data?.candidates?.[0]?.content?.parts?.[0]?.text ||
      'Sorry, I could not generate a reply right now.';
    res.status(200).json({ reply, quickReplies: [] });
  } catch (err) {
    res.status(500).json({ error: 'Backend request failed.' });
  }
};
