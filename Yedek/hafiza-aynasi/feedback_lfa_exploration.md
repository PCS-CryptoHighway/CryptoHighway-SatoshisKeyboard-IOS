---
name: LFA Deep Read Required
description: LFA Core must be read deeply — never summarize from file names alone. LFA = Laser Focus Again, not Learn Fun Arena.
type: feedback
originSessionId: 61dbbf15-3e63-464e-b525-bc4304aec19e
---
LFA feature must always be analyzed by reading actual file contents, never by skimming file/folder names.

**Why:** Previous Explore agent hallucinated "Learn, Fun, Arena" and claimed PostgreSQL leaderboard when the system uses a custom Lexicographic Redis ZADD engine with BigInt. User and collaborator (Antigravity) called this out as pure fabrication.

**How to apply:**
- LFA = "Laser Focus Again" — a biological zero-latency focus engine, NOT a game arena
- Leaderboard is 100% Redis-based with lexicographic string sorting (50-digit padded scores), NOT PostgreSQL
- lfa3/ and badge/ directories are legacy/bypassed code, NOT part of the active LFA Core
- All state lives in Redis Hash, all communication is pure WebSocket — legacy HTTP endpoints are deprecated stubs
- Always read lfa.service.ts, lfa.redis.ts, lfa.leaderboard.ts, lfa.config.ts content before making any claims about LFA
