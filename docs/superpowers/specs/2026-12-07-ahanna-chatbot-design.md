# "අහන්න" — offline horoscope chatbot

## Intent
Users want to ask one specific question about their own chart ("when will I get a job?",
"how is this year?") instead of reading the whole palapala tab. It must be free for users:
fully offline, no AI service, no network, no running cost.

## Goals
- A 5th tab **අහන්න** in the result screen, per profile, chat-style.
- Suggested question buttons (always shown) + a free text box (Sinhala or Singlish).
- Short, plain-Sinhala answers built from the existing palapala engine for *this* chart,
  with a "වැඩිපුර බලන්න" button that opens the matching group in the පලාපල tab.
- When the typed text isn't understood, say so and show the question buttons. Never a dead end.

## Non-goals / anti-goals
- No LLM, no backend, no internet, no paid feature.
- No answers to arbitrary date questions ("2027 march …") — only what the engine already knows.
- No chat history saved between visits.
- Anti-goal: answers that contradict the පලාපල tab, or reintroduce astrology jargon
  (the existing jargon test must cover chatbot answers too).

## Approaches considered
- A. Question buttons only — always correct, but doesn't feel like a chat.
- B. Free typing only — feels like chat, but Singlish spelling varies; misses would frustrate.
- **C. Both (chosen by user)** — buttons + typing, with a fallback to buttons on a miss.

## Design
**Topics (intents)** — each has a Sinhala button label and a keyword list (Sinhala + common
Singlish spellings):
| Intent | Example words | Answer built from |
|---|---|---|
| රැකියාව | රැකියා, job, rassa, rassawa, work | career section: stars/tone, one-line summary, next good period |
| විවාහය | විවාහ, කසාද, kasada, wedding, marriage | marriage section: tone, next marriage window |
| සල්ලි | සල්ලි, මුදල්, salli, money, finance | finance section |
| අධ්‍යාපනය | ඉගෙනුම, විභාග, exam, study | education section |
| සෞඛ්‍යය | ලෙඩ, සනීප, health, ledak | health section |
| දැන් කාලය / මේ අවුරුද්ද | දැන්, අවුරුද්ද, this year, kalaya | current dasha + Shani/Guru now |
| මම කොහොමද | ගතිගුණ, චරිතය, personality | lagna + nakath sections |

Plus small talk: greeting → welcome + buttons; "help"/unknown → fallback + buttons.

**Pieces**
- `lib/chat/intents.dart` — pure Dart: normalise text (lowercase, trim, strip punctuation),
  score each intent by keyword hits, return best intent or none.
- `lib/chat/answers.dart` + `answers_si.dart` — pure Dart: given `Horoscope`, intent, `now`,
  transits → a short answer (2–4 sentences + optional "next good time" line + target
  `PalapalaGroup`). Reuses `buildPalapala` / `ChartAnalysis`, no new astrology logic.
- `lib/ui/result_screen.dart` — new `_AskTab`: message list (bot bubbles left, user right),
  chip row of questions, text field + send. Opening greeting uses the profile name.
  "වැඩිපුර බලන්න" switches to the පලාපල tab with that group selected.

**Tests** — intent matching (Sinhala, Singlish, mixed, unknown), every intent produces a
non-empty jargon-free answer for several charts, and a widget test for tap-a-button flow.

## Left to the builder
Exact keyword lists, wording of answers, bubble styling (follow existing theme).
