# Common Notion community patterns

Load this file when mapping a user goal to a proven setup. Prefer the **minimal**
column first; upgrade only if the user already feels the pain the fuller variant
solves.

For each pattern: typical databases, key properties, useful views, and
anti-patterns.

---

## 1. Tasks / GTD-lite

**When:** personal or team to-dos, inbox processing, next actions.

| | Minimal | Fuller |
| --- | --- | --- |
| DBs | `Tasks` | `Tasks` + `Projects` (+ optional `Areas`) |
| Core props | Status (Inbox / Next / Waiting / Done), Due, Priority, Tags | + Project relation, Energy/Context, Scheduled |
| Views | Inbox, Today/This week (filter Due), By status board, Done archive | + By project, Waiting on |

**Anti-patterns:** dozen status values; tagging everything; calendar views before
capture works.

---

## 2. Projects + Areas (PARA-ish)

**When:** outcomes with a deadline vs. ongoing life/work domains.

| | Minimal | Fuller |
| --- | --- | --- |
| DBs | `Projects`, `Areas` | + `Tasks`, `Resources` / notes DB |
| Core props | Project: Status, Area relation, Target date; Area: Type | + Progress rollup from tasks, Archive |
| Views | Active projects, By area | Stalled (no recent activity), Someday |

**Anti-patterns:** treating every note as a project; Areas that are really tags.

---

## 3. Personal CRM

**When:** freelancing, networking, sales-lite relationship tracking.

| | Minimal | Fuller |
| --- | --- | --- |
| DBs | `People` | `People` + `Companies` + `Interactions` (or meeting notes) |
| Core props | Status (Lead / Active / Past), Last contact, Next follow-up, Channel | + Company relation, Deal/value, Introduced by |
| Views | Follow-ups due, Warm leads, By company | Interaction timeline via relation |

**Anti-patterns:** full Salesforce clones; mandatory fields that block capture.

---

## 4. Content calendar

**When:** creators, social, blog, newsletter planning.

| | Minimal | Fuller |
| --- | --- | --- |
| DBs | `Content` | `Content` + `Channels` / `Campaigns` |
| Core props | Status (Idea → Draft → Scheduled → Published), Publish date, Platform, Pillar/topic | + Asset links, CTA, Performance notes |
| Views | Calendar by Publish date, Kanban by status, Ideas backlog | By platform, This month |

**Anti-patterns:** separate DB per platform too early; metrics before publishing cadence exists.

---

## 5. Habit / daily journal

**When:** streaks, daily logs, reflection — not heavy project management.

| | Minimal | Fuller |
| --- | --- | --- |
| DBs | `Daily log` (one row/page per day) | + `Habits` DB with relation or checkbox template |
| Core props | Date, Mood, Notes; optional habit checkboxes on template | Habit: Active, Target cadence; Log ↔ Habits |
| Views | Calendar, Recent days | Habit adherence (manual or simple formula) |

**Anti-patterns:** complex streak formulas on day one; tracking 20 habits.

---

## 6. Meeting notes ↔ people / projects

**When:** recurring meetings, decisions, action extraction.

| | Minimal | Fuller |
| --- | --- | --- |
| DBs | `Meetings` related to `Projects` and/or `People` | + auto task creation via template checklist → Tasks DB |
| Core props | Date, Attendees (People relation), Project, Decisions, Action items | Linked tasks relation, Recording/link |
| Views | Upcoming, By project, By person | Unprocessed (no actions linked)

**Anti-patterns:** duplicating attendee names as text when a People DB exists.

---

## 7. Second brain / wiki

**When:** durable notes, SOPs, knowledge base — not ephemeral tasks.

| | Minimal | Fuller |
| --- | --- | --- |
| DBs | `Notes` (or wiki pages + one Notes DB) | Notes + Topics/Tags DB, or PARA Resources |
| Core props | Type (Concept / SOP / Reference), Status (Evergreen / Draft), Topics | Source, Last reviewed, Related notes (self-relation) |
| Views | By topic, Recently edited, SOPs only | Review queue (Last reviewed empty/old)

**Anti-patterns:** forcing every fleeting thought into the wiki; no Inbox for capture.

---

## 8. Team wiki + requests

**When:** internal docs plus intake (bugs, requests, onboarding questions).

| | Minimal | Fuller |
| --- | --- | --- |
| DBs | `Docs` + `Requests` | + `Owners`/`Teams`, SLA-ish Status on requests |
| Core props | Docs: Owner, Category, Verified; Requests: Status, Requester, Priority, Linked doc | Form-friendly properties; triage view |
| Views | Docs by category; Requests triage board | Unowned docs, Stale docs |

**Anti-patterns:** one mega-DB for docs and tickets; no owner on living docs.

---

## Adaptation checklist

When applying any pattern:

1. Name databases in the user’s language/domain (CRM → “Clientes”, etc.).
2. Keep status options ≤ 5 until pain appears.
3. Add relations only for questions the user actually asks (“by project?”, “by person?”).
4. Prefer one board + one list/calendar over many near-duplicate views.
5. Document the **weekly review** habit that makes the system work.
