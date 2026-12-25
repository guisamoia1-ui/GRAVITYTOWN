# Progress video log

The creator reported a successful hands-on test of gravity inversion and holding/anchoring in GT-001 on 2026-12-25. The first recording was made the same day. Results for G01–G15 are in the [QA report](qa/GT-001-QA.md).

| Date | GT-ID / build | File or verified path | What is shown | Review / limitations |
|---|---|---|---|---|
| 2026-12-25 | GT-001 / build not supplied | Pending first actual MP4 | Creator reports gravity and anchoring worked | User report only; full GT-001 gate not yet verified |
| 2026-12-25 | GT-001 / commit `ce93fd0`, `build/GravityLab.rbxlx` SHA-256 `742e16f2…` | [v01 gravity-test](../progress-videos/2026-12-25_GT-001_ce93fd0_v01_gravity-test.mp4) | Walk and jump, countdown, hold through the flip, let go and rise, air control, upper dock, second anchor, return to DOWN, landing | Reviewed visually; core mechanics approved, technical gate still pending. [Review](GT-001-VIDEO-REVIEW.md) |

## 2026-12-25 — GT-001 v01 gravity-test
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, nothing changed in the game. One continuous take of 1 min 27 s, 1354×762 (16:9), 60 fps, no audio. Only the idle start and end were trimmed.
- **Controls:** a script played through the same actions as a player (move, jump, `E`) and turned the camera, set at a distance of 17 studs. The Roblox player list was hidden, so the account name is not public.
- **Timeline:** 0:02 walking and jumping · 0:11 warning · 0:14 holds on · 0:21 flip to UP · 0:29 lets go and steers · 0:35 upper dock · 0:43 second anchor · 0:52 lets go, air control · 1:21 back to DOWN, falls through the opening · 1:23 lands and walks.
- **Not shown:** recovery (`R`), a second client, touch, gamepad, a physical phone.
- **Seen in the footage:** for one frame (1/60 s) at a flip, the HUD colour changes before its text. Cosmetic.
- **Future comparison:** same route, from the shelter to the launch pad, upper dock and back, with the same camera distance.
- **Original:** the full-quality recording (162 MB) is kept outside the repository, on the PC that recorded it.

## Review added 2026-12-25 — ChatGPT / design review
- Source: creator-shared MP4, playback metadata and timeline match repository v01 description; not byte-for-byte verified. The archived MP4 exists on the PR #2 branch. No additional duplicate upload.
- Main result: UP inversion while anchored, release, upper dock safe landing, second anchor, natural return in DOWN through opening at 1:21–1:23. Approved visually.
- Potential risks: ceiling/net in camera and waiting near upper limit; no blocker observed in this clip. No evidence of R, physical phone or second client from this video. Inputs were script-driven in the real Studio session per capture log, so usability still needs manual playtest.
- [Full timestamp review](GT-001-VIDEO-REVIEW.md) and [updated GT-002 prompt](../prompts/GT-002-DELIVERY.md).

Append entries instead of removing historical footage. Compare future build against this baseline using the same scene/action where possible.
