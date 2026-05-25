# Our Place — Claude Code Context

## What This Is
Our Place is a community-sovereign self-care Flutter app built for the North End
Detroit community. Runs on the Equitable Internet Initiative's neighborhood
network. No corporate backend. No cloud dependency by default. Everything syncs
peer-to-peer across a Raspberry Pi sync node at Red Door on Oakland Avenue.

## Who Builds This
Andrew Germann — Maker-in-Chief, Tinker Labs L3C, Detroit North End.
Veteran. Maker. CCS product design student. Builder of physical and digital things.

## The Three Core Features
1. **Timeline** — scrollable evidence archive of who you are, what you've done,
   what you've survived. Past-tense, declarative entries. Not a diary.
2. **Gratitude** — specific, directional gratitude with three axes: toward others,
   toward circumstances, toward yourself. Held messages for circle members.
3. **Circles** — small intentional groups (3–8 people). Challenges, directed
   gratitude delivery, no follower counts, no broadcasting.

## Special View
**Crisis View** — one-tap mode showing only evidence-of-self entries. No prompts.
No empty pages. Just receipts. Designed for hard moments.

## Tech Stack
- Flutter/Dart — cross-platform iOS and Android
- sqlite_crdt ^3.x — local-first CRDT storage (upgraded from spec ^1.x for crdt ^5 compat)
- crdt_sync — WebSocket peer-to-peer delta sync
- multicast_dns — LAN peer discovery
- flutter_rust_bridge — Rust crypto (Ed25519, AES-GCM)
- Riverpod — state management
- go_router — navigation

## Sync Architecture
```
Device (SQLite CRDT) <-> WebSocket <-> Pi Node at Red Door (EII LAN)
                                 |
                     Other devices on EII North End network
```
Local-only mode: syncs only within the EII LAN. No internet required.
Personal mode: device-only, no sync at all. MVP default.

## Privacy Model
- Personal mode: data never leaves the device
- Community mode: data syncs only within the EII neighborhood LAN
- No corporate servers. No analytics. No tracking. GPL-3.0 license.

## Design Language
Dark field-notebook aesthetic. Monospace + serif type pair (DM Mono + Newsreader).
Warm amber/rose accent palette. Muted, grounded, not gamified. No pets, no streaks
that punish. This is a tool, not a behavior machine.

## Coding Conventions
- Feature-first folder structure: lib/features/{feature}/data/domain/presentation
- Riverpod for all state — no setState, no BLoC
- Repository pattern for all data access
- CRDT documents map 1:1 with domain entities
- All user data is encrypted at rest using Rust crypto layer
- Prefer named constructors and freezed models

## Things That Are Out of Scope for MVP
- Meshtastic / LoRa integration (Phase 2)
- Any cloud backup or external sync (Phase 2)
- Public sharing or profiles (never — by design)
- Push notifications (LAN presence signals only)

## The Community Context
Built in partnership with:
- Detroit Community Technology Project (DCTP)
- North End Woodward Community Coalition (NEWCC)
- Equitable Internet Initiative (EII) — 500+ node live network in the North End
- Red Door on Oakland Avenue — Tinker Labs home base, Pi node location
- Ulysses Newkirk — artist, writer, Knight Cities co-applicant
- Creation Station (Blair Anderson)

## Key Files
- CLAUDE.md — this file
- pubspec.yaml — Flutter dependencies
- lib/main.dart — app entry point
- lib/core/sync/ — CRDT + WebSocket sync layer
- lib/core/crypto/ — Rust bridge + encryption
- rust/src/lib.rs — Rust crypto implementation
- node/ — Pi sync node (lightweight Go or Node.js WebSocket server)
- docs/ — architecture decisions and specs
