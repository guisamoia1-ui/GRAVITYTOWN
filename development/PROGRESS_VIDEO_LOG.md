# Progress video log

The creator reported a successful hands-on test of gravity inversion and holding/anchoring in GT-001 on 2026-12-25. The first recording was made the same day. Results for G01–G15 are in the [QA report](qa/GT-001-QA.md).

| Date | GT-ID / build | File or verified path | What is shown | Review / limitations |
|---|---|---|---|---|
| 2026-12-25 | GT-001 / build not supplied | Pending first actual MP4 | Creator reports gravity and anchoring worked | User report only; full GT-001 gate not yet verified |
| 2026-12-25 | GT-001 / commit `ce93fd0`, `build/GravityLab.rbxlx` SHA-256 `742e16f2…` | [v01 gravity-test](../progress-videos/2026-12-25_GT-001_ce93fd0_v01_gravity-test.mp4) | Walk and jump, countdown, hold through the flip, let go and rise, air control, upper dock, second anchor, return to DOWN, landing | Reviewed visually; core mechanics approved, technical gate still pending. [Review](GT-001-VIDEO-REVIEW.md) |
| 2026-12-26 | GT-002.B / commit `80eed8f`, `build/GravityTown-GT002.rbxlx` SHA-256 `9cd8954a…` | [v01 delivery-loop](../progress-videos/2026-12-26_GT-002_80eed8f_v01_delivery-loop.mp4) | Three contracts, cargo and lock, recovery without reward, hold through the flip, Mk II before and after, the street and Roof 7 | Sent to the creators first; their review is pending |
| 2026-12-26 | GT-002.B / same build | [v01 two-couriers](../progress-videos/2026-12-26_GT-002_80eed8f_v01_two-couriers.mp4) | Two clients at once: own cargo, same anchor, own payout | Sent to the creators first; their review is pending |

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

## 2026-12-26 — GT-002.B v01 delivery-loop
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle. One continuous take of 2 min 57 s, 1478×832, 60 fps, no audio, no cuts, nothing sped up. Only the idle start and end were trimmed.
- **Controls:** a script played through the same actions as a player and turned the camera. It cannot touch Credits, contracts or physics, and it exists only in the recording copy of the place. This is not a manual playtest. The player list was hidden, so the account name is not public.
- **Timeline:** 0:07 picks up Local · 0:10 delivered, +100 · 0:15 picks up Upper · 0:16 Back to Safety: cargo lost, nothing paid · 0:22 picks up Upper again · 0:37 holds on at Launch · 0:41 flip to UP · 0:46 lets go · 0:52 delivered on Roof 7, +140 · 0:56 picks up Return · 1:08 upper anchor · 1:41 flip to DOWN, drops through the opening · 1:47 delivered, +140 · 1:51 buys the Mk II · 2:03 Local again · 2:11 the gate and the shops · 2:41 flip to UP · 2:45 lets go with the Mk II · 2:50 delivered on Roof 7 · 2:52 skyline.
- **Upgrade before and after:** 4.85 s from Launch to Roof 7 without the Mk II, 4.55 s with it. One run each; the steering itself is measured in the [QA report](qa/GT-002B-QA.md).
- **Not shown:** touch, gamepad, a physical phone, a published experience.
- **Comparison with GT-001 v01:** same route from the shelter to Launch, the upper dock and back, same avatar, camera at 17 studs. [Side by side](qa/gt002/gt001-vs-gt002.jpg).

## 2026-12-26 — GT-002.B v01 two-couriers
- **Capture:** one server and two clients on the same PC, both windows recorded at the same time and placed side by side. 43 s, 1920×498, 60 fps, no audio. Left is Player2, right is Player1.
- **Seen:** each takes its own Upper contract, both hold the same anchor through the flip, both land on Roof 7 and each is paid 140 Credits and 2 Rep. The server ended the session with exactly those balances.
- **Controls:** script-driven, as above.
- **Originals:** the full-quality recordings of both videos (553 MB and 179 MB) and the scripts that repeat the routes are kept outside the repository, on the PC that recorded them.

Append entries instead of removing historical footage. Compare future build against this baseline using the same scene/action where possible.
