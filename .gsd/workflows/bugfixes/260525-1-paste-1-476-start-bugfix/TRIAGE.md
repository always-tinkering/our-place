# Triage — Our Place MVP Spec Alignment Bugs

**Date:** 2026-05-25  
**Branch:** gsd/bugfix/paste-1-476-start-bugfix

---

## Bugs Found

### Bug 1 — EntryType missing `color` and `displayLabel` (COMPILATION FAILURE)

**Root cause:** `add_entry_bottom_sheet.dart` calls `type.color` and `type.displayLabel` on every `EntryType` value, but `EntryType` in `timeline_entry.dart` only defines a `label` getter (serialization label). The display properties were never added.

**Affected files:**
- `lib/features/timeline/domain/timeline_entry.dart` — missing getters
- `lib/features/timeline/presentation/add_entry_bottom_sheet.dart:113,116,121,124` — callsites

**Fix:** Add `color` (→ `Color`) and `displayLabel` (→ `String`) getters to `EntryType` using the color values from the MVP spec:
```
built       → amber   #C8864E   "Built"
survived    → rose    #9A4A4A   "Survived"  
figuredOut  → teal    #4A8A78   "Figured Out"
showedUp    → blue    #4A6A8A   "Showed Up"
received    → violet  #7A5A9A   "Received"
```

---

### Bug 2 — Repository queries reference non-existent `is_deleted` column (RUNTIME CRASH)

**Root cause:** All query methods in `TimelineRepositoryImpl` filter by `is_deleted = 0`, but the `_createSchema` in `database.dart` never creates this column. This will throw an SQLite error on every read operation.

**Affected files:**
- `lib/features/timeline/data/timeline_repository_impl.dart:55,65,73,82,91` — all query methods

**Fix:** Remove `is_deleted = 0` filter from all queries. Soft-delete is not in the MVP spec — the only delete method does a hard `DELETE`. No schema change needed.

---

### Bug 3 — `isCrisisVisible` defaults to `false` (SPEC MISMATCH)

**Root cause:** `_AddEntrySheetState` initializes `_isCrisisVisible = false`. The MVP spec states the field "defaults true" for all entries.

**Affected file:** `lib/features/timeline/presentation/add_entry_bottom_sheet.dart:33`

**Fix:** Change initializer to `_isCrisisVisible = true`.

---

## Blast Radius

All three bugs are isolated to the timeline feature. No other features are affected. Bug 1 blocks compilation; Bug 2 blocks all data reads; Bug 3 is a UX/spec issue that produces silently wrong behavior.

## Fix Approach

Surgical edits to three files, in order: domain model first, then repository, then UI.
