# "අහන්න" chatbot Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add an offline chat tab "අහන්න" where a user asks about one part of their own chart and gets a short plain-Sinhala answer.

**Architecture:** Pure-Dart intent matcher (`lib/chat/intents.dart`) + answer composer that reads the already-built `List<PalapalaSection>` (`lib/chat/answers.dart`), so chat and පලාපල tab never disagree. UI widget `AskTab` (`lib/ui/ask_tab.dart`) plugged in as a 5th tab; `ResultScreen` builds sections once and shares them.

**Tech Stack:** Flutter / Dart, flutter_test. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-12-07-ahanna-chatbot-design.md`

## Global Constraints
- Offline only: no network, no new packages.
- All user-visible text in plain Sinhala; must pass the existing jargon list in `test/palapala_test.dart`.
- No chat history persisted.

## Review Focus
- Empty / whitespace-only send → nothing happens (no bubble).
- Singlish inflections ("rassawak", "kasadda") → still matched (prefix match on Latin tokens).
- Short Latin words inside other words ("dan" in "danna") → must NOT match (exact-token keywords).
- Text naming two topics ("rassawa labena kalaya") → life-area intent wins over "now".
- Transits unavailable (ephemeris failed) or birth time unknown (no lagna) → "now"/"me" answers still non-empty.

---

### Task 1: Intent matcher

**Files:** Create `lib/chat/intents.dart`; Test `test/chat_test.dart`

**Interfaces — Produces:**
- `enum ChatIntent { career, marriage, finance, education, health, now, me, greeting, help }` with `final String question` (Sinhala chip label, empty for greeting/help) and `LifeArea? get area`.
- `ChatIntent? detectIntent(String text)`

Matching: lowercase, split into tokens on whitespace/punctuation. Keyword kinds: Sinhala keywords → substring of whole text; Latin keyword → any token `startsWith` it; Latin keyword ending in `$` → exact token. Score = hit count; highest wins; tie → earlier enum value; zero → null.

- [ ] Step 1: tests `intent matching`: 'මට රැකියාවක් කවදාද'→career, 'rassawak labenne kawadda'→career, 'kasada kawadda'→marriage, 'salli'→finance, 'vibhaga pass wenawada'→education, 'ledak hadenawada'→health, 'me awurudda kohomada'→now, 'mama kohomada'→me, 'hello'→greeting, 'help'→help, 'mata danna ona'→null, '   '→null, 'rassawa labena kalaya'→career.
- [ ] Step 2: run `flutter test test/chat_test.dart` → FAIL (missing file).
- [ ] Step 3: implement.
- [ ] Step 4: run → PASS.

### Task 2: Answer composer

**Files:** Create `lib/chat/answers.dart`, `lib/chat/answers_si.dart`; Test `test/chat_test.dart`

**Interfaces:**
- Consumes: `ChatIntent`, `PalapalaSection`, `PalapalaItem`, `PalapalaGroup`, labels `labelSummary`, `labelNowTransit`, `labelFuture`, `labelAdvice`, `labelNature`.
- Produces: `class ChatAnswer { final String text; final PalapalaGroup? more; }`, `ChatAnswer answerFor(ChatIntent? intent, List<PalapalaSection> sections)`, `const String chatWelcome` (with `{name}`).

Composition:
- area intent: section with `group == PalapalaGroup.of(area)` and `stars != null` → summary item text; + now-transit item text if present; + first period item (between labelFuture and labelAdvice, tone != null) preferring `good` tone → "ඉදිරියේ හොඳම කාලය: {heading}"; none → labelFuture item text. `more` = that group.
- now: dasha section ('ඔබේ කේන්දරයට අනුව' item + antara item if present) + gochara Shani item if present; `more = general`.
- me: lagna nature (if lagna section) + nakath nature; `more = general`.
- greeting / help / null: fixed texts (null = "තේරුණේ නැහැ, පහළ ප්‍රශ්නයක් තෝරන්න"), `more = null`.

- [ ] Step 1: tests `every intent answers for many charts`: for several `_chart` lagnas/shifts/genders, with and without transits, every `ChatIntent` and `null` → non-empty text, no `{`, no jargon word; area intents have `more == PalapalaGroup.of(area)`. (Move `_chart` and jargon list to `test/helpers.dart` and import from both tests.)
- [ ] Step 2: run → FAIL. Step 3: implement. Step 4: run → PASS.

### Task 3: AskTab UI + wiring

**Files:** Create `lib/ui/ask_tab.dart`; Modify `lib/ui/result_screen.dart`; Test `test/ask_tab_test.dart`

**Interfaces:**
- Produces: `AskTab({required List<PalapalaSection> sections, required String name, required void Function(PalapalaGroup) onMore})`.
- `ResultScreen` becomes stateful: builds sections once in `initState`, passes to `_PalapalaTab` and `AskTab`; `ValueNotifier<PalapalaGroup>` drives the පලාපල group; `onMore` sets it and `DefaultTabController.of(context).animateTo(3)`. Tab length 5, tab label 'අහන්න'.

UI: bot bubbles left (surfaceContainerHighest), user right (primaryContainer); welcome bubble first; horizontal chip row of `ChatIntent` questions above a TextField + send button; bot answers with `more` show a "වැඩිපුර බලන්න" TextButton; list auto-scrolls to bottom.

- [ ] Step 1: widget tests: tap career chip → bubble with career summary text appears; type 'kasada kawadda' + send → marriage answer; type 'xyz' → fallback text; send '  ' → no new bubble; tap "වැඩිපුර බලන්න" → `onMore` called with career group.
- [ ] Step 2: run → FAIL. Step 3: implement + wire. Step 4: `flutter test` all PASS, `flutter analyze` no new issues.
