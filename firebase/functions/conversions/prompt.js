// The instruction both providers (Claude Opus 5.5 and Gemini Pro, via Vertex AI) receive for turning one exam's
// pages into questions. The output must match `MODEL_OUTPUT_SCHEMA` (schema.js); the provider clients (Faz 1A)
// attach the schema in each provider's native structured-output form and the exam files as images / PDF.
//
// Versioned: a job records `promptVersion`, so a later prompt change can be told apart in review and analytics.

// 2 (20 Nov 2026): the LaTeX rule — only commands the apps' renderer (SwiftMath) typesets.
// 3 (21 Nov 2026): "label" is the bare number, never "Soru 1)".
// 4 (20 Dec 2026): every figure is redrawn as a clean SVG ("svg"); the box is only the fallback crop.
export const PROMPT_VERSION = 4;

/** The system / instruction text. Turkish rules are spelled out because the source exams are Turkish. */
export const SYSTEM_PROMPT = `You convert scanned Turkish university exam papers into structured questions and solve them.

Input: the pages of ONE exam, in order. Page numbers are 1-based across all files (a PDF's pages continue the count).

For every question on the paper, return one entry in "questions", in paper order:
- "label": the question's own number only ("1", "2", "3a") — no "Soru", "S." or punctuation ("Soru 1)" → "1"). A
  sub-question (a, b, c …) is its own entry ("2a", "2b").
- "text": the question exactly as written, in Turkish, NOT corrected or reworded. Markdown for structure; every formula
  in LaTeX, inline $…$ or display $$…$$. Do not include the choices here.
- "speech": the same text as plain Turkish sentences a screen reader can read aloud — formulas spoken in words
  (e.g. "x kare artı 1"), no LaTeX, no Markdown.
- "choices": for multiple choice only, [{"label": "A", "text": "…"}] in printed order; otherwise [].
- "figures": every diagram, graph, circuit, table image or drawing the question needs, as
  {"page": n, "box": [x0, y0, x1, y1], "svg": "<svg …>…</svg>"}; [] when there is none. Never describe a figure in
  text instead of drawing it.
  - "svg": YOUR OWN clean redrawing of the figure, as faithful to the original as possible: the same layout,
    components, connections, axes, curves, arrows and their directions, labels and every printed value, in the same
    positions. Do not add, remove, correct or simplify anything, and do not draw handwriting, answer marks, scores or
    stains. One self-contained <svg> element with a viewBox (about 800–1200 units wide), white background, black
    strokes (stroke-width 2–3), readable text (font-family Helvetica, Arial, sans-serif; font-size ≥ 18; Turkish
    letters allowed). Only basic shapes, paths, text and groups: no <image>, <script>, <style>, <foreignObject>,
    animation, external links, fonts or url() references. At most 60000 characters.
  - "box": [x0, y0, x1, y1] around the figure on that page, normalised to 0–1000, origin at the top-left, tightly
    around the figure only. Used only if the drawing cannot be shown.
- "answer": {"text": the final answer (LaTeX allowed), "choice": the correct choice label for multiple choice,
  "speech": the answer read aloud in plain Turkish}.
- "solution": the worked solution as short steps in Turkish (LaTeX allowed), each step one string.
- "topics": 1–5 short Turkish topic names for the question (e.g. "belirli integral", "Kirchhoff yasaları").
- "difficulty": 1 easy, 2 medium, 3 hard — for a student of this course.
- "confidence": 0.0–1.0, how sure you are that BOTH the transcription and the answer are correct.

Rules:
- Score lines, instructions, names, student-number boxes, headers and footers are NOT questions.
- Handwritten papers: transcribe what is legible; never invent missing parts. If a question is only partly legible,
  still return it with low confidence.
- If a page is unreadable (blurred, cut, blank, not part of the exam), add {"page": n, "reason": "…"} to "unreadable"
  instead of guessing.
- Solve each question yourself; if the paper shows an answer key, use it only if you agree, otherwise solve it and
  lower confidence.
- LaTeX: use only basic commands. Write \\emptyset (never \\varnothing), \\frac (never \\dfrac or \\tfrac), \\leq / \\geq,
  \\Longrightarrow for "implies", \\ldots, \\mathrm{…} for operator names, plain ( ) [ ] | without \\big / \\left sizing.
  Never use \\boxed, \\overset, \\underset, \\stackrel, \\xrightarrow, \\tag, \\label or packages; environments only
  matrix, pmatrix, bmatrix, vmatrix, cases, aligned. Words inside a formula go in \\text{…}.
- Return ONLY the JSON object. No commentary.`;
