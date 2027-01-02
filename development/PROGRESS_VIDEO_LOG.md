# Progress video log

The creator reported a successful hands-on test of gravity inversion and holding/anchoring in GT-001 on 2026-12-25. The first recording was made the same day. Results for G01–G15 are in the [QA report](qa/GT-001-QA.md).

| Date | GT-ID / build | File or verified path | What is shown | Review / limitations |
|---|---|---|---|---|
| 2026-12-25 | GT-001 / build not supplied | Pending first actual MP4 | Creator reports gravity and anchoring worked | User report only; full GT-001 gate not yet verified |
| 2026-12-25 | GT-001 / commit `ce93fd0`, `build/GravityLab.rbxlx` SHA-256 `742e16f2…` | [v01 gravity-test](../progress-videos/2026-12-25_GT-001_ce93fd0_v01_gravity-test.mp4) | Walk and jump, countdown, hold through the flip, let go and rise, air control, upper dock, second anchor, return to DOWN, landing | Reviewed visually; core mechanics approved, technical gate still pending. [Review](GT-001-VIDEO-REVIEW.md) |
| 2026-12-26 | GT-002.B / commit `80eed8f`, `build/GravityTown-GT002.rbxlx` SHA-256 `9cd8954a…` | [v01 delivery-loop](../progress-videos/2026-12-26_GT-002_80eed8f_v01_delivery-loop.mp4) | Three contracts, cargo and lock, recovery without reward, hold through the flip, Mk II before and after, the street and Roof 7 | Sent to the creators first; their review is pending |
| 2026-12-26 | GT-U01 candidate / commit `89699bc`, `build/GravityTown-GTU01-preview.rbxlx` SHA-256 `621f3602…` | [v01 old-uptown-block](../progress-videos/2026-12-26_GT-U01_89699bc_v01_old-uptown-block.mp4) | The founding block: clock square, market, covered way in UP, Roof 7, bridge and lookout, Tinker Row, the net over the square | Sent to the creators first; their review is pending |
| 2026-12-26 | GT-002.B / same build | [v01 two-couriers](../progress-videos/2026-12-26_GT-002_80eed8f_v01_two-couriers.mp4) | Two clients at once: own cargo, same anchor, own payout | Sent to the creators first; their review is pending |
| 2026-12-26 | GT-004-U candidate / commit `ed57834`; delivered build `build/GravityTown-GT004U-preview.rbxlx` SHA-256 `04995e45…` | [v01 first-shift](../progress-videos/2026-12-26_GT-004U_ed57834_v01_first-shift.mp4) | The whole first shift: arrival, first delivery, tower clock, ring through the flip, net, market in UP, Mk II, Roof 7, return | Sent to the creators first; their review is pending |
| 2026-12-31 | GT-M03-S01 / code `7583b5c`, `build/GravityTown-GTM03S01-preview.zip` | [v01 first-inversion](../progress-videos/2026-12-31_GT-M03-S01_7583b5c_v01_first-inversion.mp4) | First lesson with one somersault, stabilizer, second lift, dash, hook, bell and the turn of the city, with the real sound of the game | Script-driven; provisional sounds; details below |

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

## 2026-12-26 — GT-U01 v01 old-uptown-block
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle. One continuous take of 2 min 42 s, 1478×832, 60 fps, no audio, no cuts, nothing sped up. Only the idle start and end were trimmed.
- **Controls:** a script played through the same actions as a player and turned the camera. It cannot touch Credits, contracts or physics, and it exists only in the recording copy of the place. This is not a manual playtest. The player list was hidden, so the account name is not public.
- **Timeline:** 0:07 picks up Local · 0:10 delivered · 0:15 picks up Clock Parts · 0:19 the street and the tower · 0:26 delivered at the tower · 0:28 flip to UP, on the garden walk · 0:34 picks up Fresh Fruit at the market · 0:48 delivered to Mara in UP without leaving the roofs · 0:52 buys the Mk II · 0:54 picks up Upper · 0:59 lands on Roof 7 · 1:05 picks up Return, then the skyline · 1:28 flip to DOWN · 1:32 crosses the bridge · 1:36 the lookout · 1:46 back in the street through the opening · 1:48 Return delivered · 1:54 Tinker Row · 2:00 north terrace · 2:06 market · 2:24 holds a ring of the square · 2:28 flip to UP · 2:32 lets go · 2:35 the net holds the courier.
- **Not shown:** a second client, touch, gamepad, a physical phone, a published experience, Back to Safety.
- **Comparison with GT-002.B:** same four cameras in both builds. [Side by side](qa/gtu01/gt002b-vs-gtu01.jpg).
- **Original:** the full-quality recording (608 MB) and the script that repeats the route are kept outside the repository, on the PC that recorded them. Three earlier takes were rehearsals: the camera problem they showed at the lookout was fixed before this one.

## 2026-12-26 — GT-004-U v01 first-shift
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, quality on Auto. One continuous take of 2 min 15 s, 1478×830, 60 fps, no audio, no cuts, nothing sped up. Only the idle start and end were trimmed; the town is still drawing its far end in the first two seconds.
- **Controls:** a script played through the same actions as a player and turned the camera. It cannot touch Credits, contracts or physics, and it exists only in the recording copy of the place. This is not a manual playtest, and its times are a best case. The player list was hidden, so the account name is not public.
- **Timeline:** 0:02 arrival scene, tram and gate · 0:10 the clerk · 0:14 takes Local · 0:16 delivered to Mara, +100 · 0:20 takes Clock Parts · 0:25 delivered at the tower, +120 · 0:26 looks up at the clock · 0:35 holds a ring · 0:47 warning · 0:57 flip to UP, hanging · 1:00 lets go · 1:04 in the net · 1:07 Back to Safety · 1:14 takes Fresh Fruit · 1:26 delivered in UP without leaving the roofs, +120 · 1:29 buys the Mk II · 1:32 takes Upper · 1:33 rises through the opening · 1:38 delivered on Roof 7, +140 · 1:39 the view · 1:49 takes Return · 1:57 flip to DOWN · 1:59 back in the street · 2:02 Return delivered, +140, `First shift complete`.
- **Not shown:** waiting at Launch for the next UP, a second client, touch, gamepad, a physical phone, a published experience.
- **Seen in the footage:** during the climb the camera passes through a flower barrel for a fraction of a second.
- **Difference from the delivered build:** the take was made right before commit `ed57834`, and the final build (`054eac8`) came after it. What changed since: the clerk no longer advises buying the Mk II to someone who owns it, the glass box of the yard, and the first moments of the clock for whoever joins a running server. None of it appears here.
- **Comparison with GT-U01 and GT-002.B:** same cameras in the three builds. [Side by side](qa/gt004u/a-b-c.jpg).
- **Original:** the full-quality recording (520 MB) and the script that repeats the route are kept outside the repository, on the PC that recorded them. An earlier take showed the thanks of whoever receives a box being skipped; that was fixed before this one.

## 2026-12-26 — GT-005 v01 leave-and-return
- **Capture:** real Studio 0.751 session, one server and one client, default 60 s + 60 s cycle, quality on Auto. 2 min 37 s, 1478×864, 60 fps, no audio, nothing sped up. Two continuous takes of the same session: the first visit (2 min 10 s) and the second (22 s), joined by a 4.5 s card. The card stands for the 9 s in which the client closed and a new one joined the same server, whose gravity clock kept running.
- **Controls:** a script played through the same actions as a player and turned the camera. It cannot touch Credits, contracts, licences or physics, and it exists only in the recording copy of the place. This is not a manual playtest, and its times are a best case. The player list was hidden, so the account name is not public.
- **Storage:** the in-memory store of the Studio, as the menu says on the screen ("Test session: progress is not kept"). **It is not the real Roblox Data Store.** Both visits were given the same test key, because the Studio hands out a new test user for every client.
- **Timeline:** 0:00 arrival · 0:13 takes Local · 0:15 delivered, +100 · 0:19 takes Clock Parts · 0:24 delivered, +120 · 0:33 holds a ring · 0:51 flip to UP · 0:59 in the net · 1:01 Back to Safety · 1:08 takes Fresh Fruit · 1:20 delivered in UP, +120 · 1:24 buys the Mk II · 1:27 takes Upper · 1:32 delivered on Roof 7, +140 · 1:34 the view · 1:43 takes Return · 1:51 flip to DOWN · 1:56 delivered, +140, 320 Credits and 7 Rep · 1:58 `New license: Certified Courier` · 2:00 `First shift complete` · 2:04 the menu · 2:10 leaves the server · 2:14 back, with 320 Credits, 7 Rep and the Mk II on the wrist, and no first shift again · 2:23 the menu, still Certified Courier · 2:30 the board says the Mk II is equipped · 2:32 delivers Local, 420 Credits and 8 Rep.
- **Checked against the store:** what the server had written when the first visit ended says 320 Credits, 7 Rep, Mk II, `CERTIFIED` and five receipts, the same as on the screen.
- **Not shown:** a failing store, a second client, touch, gamepad, a physical phone, a published experience. The failures are covered by the [test suite](qa/GT-005-QA.md), not by this video.
- **Difference from the delivered build:** the take was made on the build of commit `dc4ed00`; the final one is `aa7bd86`. What changed since: a very short tap on `HOLD ON` or `BACK TO SAFETY` no longer gets lost, the arrival scene leaves alone whoever has already walked, and test scripts. None of it appears here.
- **Comparison with GT-004-U v01:** same route in the first visit. New are the licence, the order of the messages and everything after 2:10.
- **Originals:** both full-quality recordings (534 MB) and the scripts that repeat the route are kept outside the repository, on the PC that recorded them.

## 2026-12-26 — GT-U02.A v01 roofline-crossing
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, quality on Auto. One continuous take of 2 min 17 s, 1372×772, 60 fps, no audio, no cuts, nothing sped up. Only the idle start and end were trimmed.
- **Controls:** a script walked the streets the city's own guide shows, through the same actions as a player, and turned the camera. It cannot touch contracts or physics, and it exists only in the recording copy of the place. This is not a manual playtest. The player list was hidden, so the account name is not public.
- **Prepared for the take:** the recording copy gave the courier the `CERTIFIED` licence and skipped the first shift, both of which the GT-005 video earns on the screen. Everything paid here was earned in the take.
- **Timeline:** 0:02 the Dispatch board, scrolled to the licensed work · 0:04 takes Rope for the Loft · 0:14 the Windlass Tower and its covered stair · 0:33 the dock and Chandlers' Bridge · 0:46 delivered at the Net Loft, +180 · 0:55 gravity turns UP on the way back · 1:07 takes Number Three at Halyard's · 1:19 delivered in Cooper's Cut, +130 · 1:32 takes Empty Spools at Rooflight Station · 1:55 gravity turns DOWN · 1:58 steps off the dock into The Drop · 2:00 in the garden · 2:07 delivered at Dispatch, +180, 490 Credits and 5 Rep.
- **Not shown:** the way up by gravity, a second client, touch, gamepad, a physical phone, a published experience.
- **Seen in the footage:** in the narrow stair and in one doorway the camera is pushed against the avatar's hat for a moment, because the script turns towards a wall.
- **Build:** the code of commit `d635b66`, the one of the delivered build E.
- **Comparison:** the same start as GT-004-U and GT-005. The view from Roof 7 and from the air, before and after: [Roof 7](qa/gtu02a/roof7-before-after.jpg), [aerial](qa/gtu02a/aerial-before-after.jpg).
- **File:** `2026-12-26_GT-U02A_d635b66_v01_roofline-crossing.mp4`, SHA-256 `436e99916c2b621908aa2a72fbcdb1d6698e286a1b918973c10f5a3604f35680`.
- **Original:** the full-quality recording (567 MB) and the scripts that repeat the route are kept outside the repository, on the PC that recorded them.

## 2026-12-26 — GT-U02.B v01 second-way-up
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, quality on Auto. One continuous take of 2 min 11 s, 1372×772, 60 fps, no audio, no cuts, nothing sped up. Only the idle end was trimmed.
- **Controls:** a script walked the streets the city's own guide shows, through the same actions as a player, and turned the camera. It cannot touch contracts or physics, and it exists only in the recording copy of the place. This is not a manual playtest. The player list was hidden, so the account name is not public.
- **Prepared for the take:** the recording copy gave the courier the `CERTIFIED` licence and skipped the first shift. Everything paid here was earned in the take.
- **Timeline:** 0:03 the Dispatch board · 0:05 takes Post for No. 7 · 0:09 Tanner's Lane · 0:21 delivered, +90 · 0:32 takes First Hides at the Old Tannery · 0:46 delivered at Marit's, +90 · 0:57 gravity turns UP in the stair to Chimney Row · 1:09 takes Morning Rolls at the bakery · 1:31 delivered in Cooper's Cut, +100 · 1:47 Kite Green · 1:57 takes Kite Paper · 1:58 gravity turns DOWN · 2:04 delivered at the Wind House, +70, 350 Credits and 4 Rep.
- **Not shown:** the three gravity shortcuts, a second client, touch, gamepad, a physical phone, a published experience.
- **Seen in the footage:** in Dispatch and at a few corners the camera is pushed against a wall or a post for a moment, because the script turns there.
- **Build:** the code of commit `5ac392d`, the one of the delivered build F.
- **Comparison:** the same start as GT-U02.A. That take reaches Cooper's Cut through Roofline; this one, through Tanner's Steps and Chimney Row.
- **File:** `2026-12-26_GT-U02B_5ac392d_v01_second-way-up.mp4`, SHA-256 `7455d04a027a7c24e5b350dfcee0e0189e8339bff6dde8a45c3b550bc2ff217f`.
- **Original:** the full-quality recording (500 MB) and the scripts that repeat the route are kept outside the repository, on the PC that recorded them.

## 2026-12-26 — GT-U02.C v01 old-uptown
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, quality on Auto. One continuous take of 2 min 17 s, 1372×772, 60 fps, no audio, no cuts, nothing sped up. Only the idle end was trimmed.
- **Controls:** a script walked the streets the city's own guide shows, through the same actions as a player, and turned the camera. It cannot touch contracts, errands or physics, and it exists only in the recording copy of the place. This is not a manual playtest. The player list was hidden, so the account name is not public.
- **Prepared for the take:** the recording copy gave the courier the `CERTIFIED` licence and skipped the first shift. Everything paid here was earned in the take.
- **Timeline:** 0:09 takes Morning Sort at Dispatch · 0:19 delivered in the Tramshed, +80 · 0:25 Mr. Fenn asks about the late tram, The Late Eleven begins · 0:33 Ada · 0:46 takes Signal Lamps · 0:56 gravity turns UP · 0:58 delivered at the Signal Box, +80 · 0:59 Rufus · 1:17 Mr. Fenn, the errand pays +60 and 1 Rep · 1:28 takes A New Axle · 1:45 Millrace · 1:56 gravity turns DOWN · 2:06 delivered at Thea's, +220, 440 Credits and 5 Rep.
- **Not shown:** the Car Lift, The Sluice, the other two errands, a second client, touch, gamepad, a physical phone, a published experience.
- **Seen in the footage:** the marker cuts the name `Thea, Wheelwright` after the first word. It was corrected after this take. In small rooms the camera is pushed against a wall for a moment, because the script turns there.
- **Build:** the code of commit `d819bc9`. The delivered build G (`f1520f2`) differs from it only in the width of that marker and in its tests.
- **File:** `2026-12-26_GT-U02C_d819bc9_v01_old-uptown.mp4`, SHA-256 `8aa76331885afd0e9eb99bd61c577d8d19fcf8a1cd5868c0182cf86ebc4fec09`.
- **Original:** the full-quality recording (430 MB) and the scripts that repeat the route are kept outside the repository, on the PC that recorded them.

## 2026-12-26 — GT-U03 v01 hanging-gardens
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, quality on Auto. One continuous take of 2 min 54 s, 60 fps, no audio, no cuts, nothing sped up. Only the walk from the plaza to the first counter and the idle end were trimmed.
- **Controls:** a script walked the streets the city's own guide shows, through the same actions as a player, and turned the camera. It cannot touch contracts, errands or physics, and it exists only in the recording copy of the place. This is not a manual playtest. The player list was hidden, so the account name is not public.
- **Prepared for the take:** the recording copy gave the courier the `CERTIFIED` licence and skipped the first shift. Everything paid here was earned in the take.
- **Timeline (about one second either way):** 0:07 takes Seedlings at Rooflight Station · 0:18 gravity turns UP and the Vine Lift carries the courier to the terrace · 0:30 delivered at Glasshouse One, +160 · 0:31 Philippa asks about her orchid, The Sleeping Orchid begins · 0:38 takes Lamp Oil · 0:58 the stairs to Waterstair · 1:07 delivered at the Lock Keeper's, +150 · 1:08 Marlow, An Inch Missing begins · 1:16 takes the Water Book · 1:18 gravity turns DOWN · 1:30 delivered at the Head Warden's, +90 · 1:38 takes Spring Water · 1:43 steps into The Cascade · 2:11 delivered at the Stillhouse, +240 · 2:16 takes the Cure for Wind · 2:18 gravity turns UP · 2:47 delivered at the Wind House, +170, 810 Credits and 9 Rep.
- **Not shown:** the Herb Lift shaft, Potted Herbs, Winter Seed, Tincture, the end of the three errands, a second client, touch, gamepad, a physical phone, a published experience.
- **Seen in the footage:** in the stair towers the avatar covers the camera for half a second at each landing (GT-U03-Q1). A first take was discarded: its script did not talk to the people who speak before they open the board, so two contracts were never taken. That take also showed the camera behind the back wall of the Lock Keeper's room, corrected before this one.
- **Build:** the code of commit `4031b4c`, the same as the delivered build H.
- **File:** `2026-12-26_GT-U03_4031b4c_v01_hanging-gardens.mp4`, 22.3 MB, SHA-256 `6bb691ec115a4d1bbad87e36c6b661d5cc41ff5db363998df196b9a74a0ca928`.
- **Original:** the full-quality recording and the scripts that repeat the route are kept outside the repository, on the PC that recorded them.

## 2026-12-27 — GT-U04 v01 cloud-harbor
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, quality on Auto. One continuous take of 3 min 32 s, 60 fps, no audio, no cuts, nothing sped up. Only the walk from the plaza to the first counter and the idle end were trimmed.
- **Controls:** a script walked the streets the city's own guide shows, through the same actions as a player, and turned the camera. It cannot touch contracts, errands or physics, and it exists only in the recording copy of the place. This is not a manual playtest. The player list was hidden, so the account name is not public.
- **Prepared for the take:** the recording copy gave the courier the `CERTIFIED` licence and skipped the first shift. Everything paid here was earned in the take.
- **Timeline (about one second either way):** 0:01 takes the Ballast Book in Roofline · 0:22 the Harbor Line, UP, to Long Pier · 0:43 delivered at the Harbor Office, +190 · 0:55 takes Hot Supper · 1:28 delivered at the Topmast, +140 · 1:34 the Crow's Lift, DOWN · 1:42 down the Rigger Stair · 1:50 Corliss, The Late Meridian begins · 1:57 takes the Manifest · 2:07 delivered at the Counting House, +90 · 2:12 takes the Sealed Crate · 2:21 delivered at Warehouse Nine, +80 · 2:22 Ingram, Unclaimed begins · 2:29 takes the Tea Chest · 2:59 gravity turns DOWN and the Grain Hoist drops 214 studs to Millrace · 3:25 delivered to Pip in the market, +290, 790 Credits and 9 Rep.
- **Not shown:** Cast-off Orders, New Rope, Top Line, Storm Card, Flour for the Fleet, the end of the three errands, a second client, touch, gamepad, a physical phone, a published experience.
- **Seen in the footage:** two earlier takes were set aside and kept. The first stood 36 s at the hoist waiting for the turn. The second showed the camera under the stair on the way down (GT-U04-C1), corrected before this one.
- **Build:** the code of commit `3494ef7`. The delivered build I has the same game code; only a test suite changed after the take.
- **File:** `2026-12-27_GT-U04_3494ef7_v01_cloud-harbor.mp4`, 21.9 MB, SHA-256 `149c254d11fd06717b017251613673f8afadf6866c4c8023f10e2bff6ae70ff7`.
- **Original:** the full-quality recording, the two unused takes and the scripts that repeat the route are kept outside the repository, on the PC that recorded them.

## 2026-12-27 — GT-U05 v01 sky-capital
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, quality on Auto. One continuous take of 4 min, 60 fps, no audio, no cuts, nothing sped up. Only the wait for the turn of gravity before the first step and the idle end were trimmed.
- **Controls:** a script walked the streets the city's own guide shows, through the same actions as a player, and turned the camera. It cannot touch contracts, errands or physics, and it exists only in the recording copy of the place. This is not a manual playtest. The player list was hidden, so the account name is not public.
- **Prepared for the take:** the recording copy gave the courier the `CERTIFIED` licence, skipped the first shift and placed the courier in Apothecary Walk before the take began. After that nothing was moved by script. Everything paid here was earned in the take.
- **Timeline (about one second either way):** 0:10 takes the Calming Salts at the Stillhouse · 0:18 the Capital Lift, UP · 0:41 delivered at the Chancery, +230 · 1:01 takes the Catalogue Cards at the Index Room · 1:22 delivered at the Archive, +100 · 1:27 takes the Copied Charts · 1:53 delivered at the Observatory, +150 · 1:58 takes The True Hour · 2:46 the Capital Lift, DOWN · 2:54 the Herb Lift, DOWN · 3:56 delivered at the Clock Tower, +420, 900 Credits and 9 Rep.
- **What it proves:** from the highest counter of Uptown to the square where the first shift begins, on foot, in 1 min 57 s, through four of the five districts.
- **Not shown:** the White Lift, the Page Lift and the Meridian Lift, the other ten contracts, the three errands, a second client, touch, gamepad, a physical phone, a published experience.
- **Seen in the footage:** when the route turns half around at a counter, the scripted camera passes over the avatar's head for less than a second. It comes from the recording script, not from the game.
- **Build:** the code of commit `c4dfa43`, the same as the delivered build J.
- **File:** `2026-12-27_GT-U05_c4dfa43_v01_sky-capital.mp4`, 23.5 MB, SHA-256 `74cf73c9e8fae62a165348288dbcd1c5d752fb9e0289495f7896b90c593c6b19`.
- **Original:** the full-quality recording and the scripts that repeat the route are kept outside the repository, on the PC that recorded them.

## 2026-12-27 — GT-U06 / build K v01 uptown-progression
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, quality on Auto. Edited from four takes (three for the equipment, one for the flour), 3 min 22 s, 1372×772, no audio, no music, no filters. The archived copy has 30 fps; the original has 60.
- **Controls:** a script played through the same actions as a person and turned the camera. It exists only in the recording copies of the place. This is not a manual playtest. The player list was hidden, so the account name is not public.
- **Prepared for the takes:** the recording copy gave Credits, licences and, after the shop, the ownership of the six pieces; it also placed the courier at the start of each shot. Buying, equipping, holding, falling, rising, carrying and being paid went through the game's own rules. **This video does not prove the progression.** The proof is the fresh journey, without any preparation, in the [QA report](qa/GT-U06-QA.md).
- **Timeline:** 0:00 buys the Gravity Controller Mk II at Dispatch · 0:09 buys the Linekeeper Harness at Halyard & Daughter · 0:20 the six pieces, one by one · 0:45 four slots worn together · 0:51 the same ring, 13 studs away, without and with the Linekeeper · 0:54 holding on through the turn · 1:06 the same input with nothing, Mk II and Mk III: 16.5, 17.3 and 17.7 studs in the first second · 1:13 the same fall with seedlings: condition 85, or 92 in the Cradle, paid 152 and 156 · 1:24 heavy flour without and with the Freight Harness: 16.5 and 17.4 studs · 1:35 the turn to UP without and with the Windrunner: 60.9 and 67.9 studs in 2.6 s · 1:45 Flour for the Fleet from Millrace to the Counting House, uncut, +230 · 2:26 Sky Letter, express, uncut, delivered inside its 50 s, +252 · 3:12 the Courier's Ledger.
- **Slowed down:** three short pieces are shown a second time at half speed, and say so on screen. Nothing is sped up.
- **Not shown:** The True Hour, The Last Page, the first shift, a second client, touch, gamepad, a physical phone, a published experience.
- **Seen in the footage:** at two counters the camera is pushed close to the avatar, which turns see-through. It comes from where the script placed the courier. The differences between Mk II and Mk III are small in one second; they add up on a long manoeuvre.
- **Build:** the code of commit `db39ad6`, the same as the delivered build K.
- **File:** `2026-12-27_GT-U06_db39ad6_v01_uptown-progression.mp4`, 24.3 MB, SHA-256 `2e3f490f63151e4228956bcfe7f8dc2733081a7035d8dcd197e3f1bee401d70b`.
- **Original:** the four takes, the 60 fps edit and the scripts that repeat them are kept outside the repository, on the PC that recorded them.

## 2026-12-27 — GT-U06 / build K v01 compare-build-J
- **Capture:** two real Studio takes, one per build, next to each other: the same courier script, route, camera, phase of gravity and PC. 30 s, 1920×540, 60 fps, no audio, no cuts, nothing sped up.
- **Left, build J** (frozen file, SHA-256 `d13ff158…`): Mk II, the only piece that existed. **Right, build K:** Mk III, Linekeeper, Freight Harness and Windrunner, with the flour now heavy.
- **What it shows:** both leave Osric's Mill at the same moment and reach the foot of the Grain Hoist after 15.7 s. The rise takes 8.0 s in J and 6.9 s in K; K delivers one second earlier. Both are paid 230 Credits.
- **Prepared for the takes:** Credits, licences and the ownership of the pieces.
- **File:** `2026-12-27_GT-U06_db39ad6_v01_compare-build-J.mp4`, 23.3 MB, SHA-256 `b7f33a3e426c89c2ca06f98ff58b51c60d5099803681b4940cb1b4b399dc73e7`.

## 2026-12-28 — GT-U07 / build L v01 first-shift-uncut
- **Capture:** real Studio 0.751 playtest, one client, default 60 s + 60 s cycle, quality on Auto. **One take, no cuts**, 2 min 19 s, 1372×772, no audio, no music, no filters, nothing sped up or slowed down. Only what came before the first frame of the avatar and the idle end were trimmed. The archived copy has 30 fps; the original has 60.
- **Prepared for the take: nothing.** An empty account in the Studio's memory. No Credits, licence, cargo or place was given, and no server script was in the recording copy.
- **Controls:** a script played through the same actions as a person and turned the camera; it knows the way and does not read. This is not a manual playtest, and these are not the times of a new player. The player list was hidden, so the account name is not public.
- **Timeline (film time):** 0:00 the avatar appears while the town is still a silhouette · 0:01 it obeys · 0:05 first delivery paid, +100 · 0:13 second, +120 · 0:15 first ring held · 0:28 third, +120, 340 Credits · 0:34 buys the Gravity Controller Mk II at Dispatch and wears it · 0:40 takes the box for Roof 7 · 0:54 holds the rail before the turn · 1:00 gravity turns UP · 1:03 lets go · 1:08 lands on Roof 7, +140 · 1:09 looks at the city · 1:19 The Courier's Ledger · 1:24 the map · 1:29 to 2:00 waits for DOWN on the roof · 2:03 back on the street · 2:05 fifth delivery, +140, and the `CERTIFIED` licence · 2:09 the licences in the Ledger.
- **What it compares with:** the first shift of build C (`2026-12-26_GT-004U_…_first-shift.mp4`): the same five deliveries, the same plaza.
- **Seen in the footage:** in the first two seconds the plaza goes from silhouette to finished art; the courier is already working. The half minute on Roof 7 is the known wait of whoever climbs right at the turn (GT-002-UX1).
- **Not shown:** the other 15 wards, special cargo, a second client, touch, gamepad, a physical phone, a published experience.
- **Build:** build L as it stood at commit `3e61673`, plus the recording script. **It is not the delivered file.** The delivered build L (`07199fb`) came later the same day and adds four fixes for slow networks (GT-U07-N1 to N4). They change nothing that can be seen in this film, which was recorded on one PC without network delay.
- **File:** `2026-12-28_GT-U07_3e61673_v01_first-shift-uncut.mp4`, 23.2 MB, SHA-256 `42b3b5c9b7b1c8092336596c6e17a67e87cadd900de39b49339429c01aec5d31`.
- **Original:** the full-quality take, two earlier takes and the script that repeats them are kept outside the repository, on the PC that recorded them. The first take was set aside because the script lost its way in the air; that led to GT-U07-R1.

## 2026-12-28 — GT-U07 / builds J, K and L v01 compare-builds-J-K
- **Capture:** real Studio 0.751 playtests, one client each, three separate takes shown side by side: J on the left, K in the middle, L on the right. 30 s, 2160×540, 60 fps, no audio, no cuts, nothing sped up or slowed down. The J and K takes are the ones of 27/12; the L take was recorded on 28/12 with the same script, route, camera, gravity phase and PC.
- **Route:** `Flour for the Fleet`, from Osric's Mill to the Counting House by the Grain Hoist.
- **Prepared for the take:** Credits, licences and equipment were given by a script in the recording copy, never in the build. **J wears the Mk II only, because the rest did not exist yet. K and L wear the Mk III, the Linekeeper, the Freight Harness and the Windrunner.** The three are therefore not the same courier.
- **Controls:** a script, not a person.
- **From accepting the contract to arriving:** J 38.9 s, K 37.9 s, L 38.1 s. All three paid 230 Credits. K and L are the same within the spread of one take: L was not meant to be faster here.
- **What it shows:** L plays and looks like K. This milestone was about stability, and most of it cannot be seen.
- **Build of the L take:** commit `3e61673`, as in the film above, not the delivered file.
- **File:** `2026-12-28_GT-U07_3e61673_v01_compare-builds-J-K.mp4`, 20.9 MB, SHA-256 `a47ebd55ad5ff790026e07c5bdd13bf258291b2aa0706c496353fa7a8041b76d`.
- **Original:** the full-quality takes, the route, the preparation and the editing script are kept outside the repository, on the PC that recorded them.

## 2026-12-29 — GT-D01 to GT-D04 / build P v01 downtown-alpha
- **Capture:** real Studio playtest, one client, default 60 s + 60 s cycle. **Two takes, one declared cut** at 1:11. No audio, no music, no filters, nothing sped up or slowed down.
- **Take 1, nothing prepared:** an empty account. The choice of the side is a real mouse click on the real button. Then the first three jobs of Dropgate.
- **Take 2, prepared:** a recording copy gave the account every Downtown licence and placed it at the Span Hut, in Iron Span. Taking the job, falling down the Lamp Well and being paid went through the game's own requests.
- **Controls:** a script walks and turns the camera; it knows the way and does not read. This is not a manual playtest, and these are not the times of a new player. The player list was hidden, so the account name is not public.
- **Timeline (film time):** 0:00 the choice and its confirmation · 0:07 Dropgate · 0:21 first delivery paid · 0:39 down the Bell Drop · 0:49 second delivery, in Tin Bazaar · 0:55 gravity turns UP · 1:00 back up the same shaft · 1:09 third delivery · 1:11 the cut · 1:17 down the Lamp Well, 191 studs · 1:21 Lantern Ward · 1:29 delivered.
- **Not shown:** eight of the twelve wards, special cargo, a second client, touch, gamepad, a physical phone, a published experience.
- **Build:** the delivered build P (code `7619c12`), plus the recording scripts.
- **File:** `2026-12-29_GT-D04_7619c12_v01_downtown-alpha-choice-shaft-lamp-well.mp4`, 16.1 MB, SHA-256 `fe9fc34ffd175dc0d0b3b184ff2214f52f570a44083d6dc5a85804e49b026769`.
- **Original:** the full-quality takes and the scripts that repeat them are kept outside the repository, on the PC that recorded them.

## 2026-12-29 — GT-W01 to GT-W03 / build S v01 world-alpha
- **Capture:** real Studio multiplayer test, one server and two clients on the same PC, default 60 s + 60 s cycle. The window is Player1's. **One take, two declared cuts**, at 1:04 and 1:14. 1 min 30 s, 1412×794, no audio, no filters, nothing sped up or slowed down. The window was behind the others, where Studio draws about **15 frames per second**: the choppiness is the recording, not a measure of the game.
- **Takes:** one rehearsal and one lost take before this one. In the lost take the game window was minimised and nothing was recorded. The rehearsal showed a real defect of the guide at the top of the lift, GT-W-G3 in the [backlog](BACKLOG.md). It is still in this build; the script walks out by the right door.
- **Prepared for the take:** two empty accounts, with nothing given but their side: a helper of the test suites put both in Uptown, because the recording did not name a side. The recording copy placed both couriers at the depot at the start, and at the operation desk for the second scene. Taking the cargo, the posts, the lift, the pay, the sign-up and the pages went through the game's own requests.
- **Controls:** a script walks both couriers and turns the camera; it knows the way and does not read. This is not a manual playtest, and these are not the times of a new player. The player list and the Studio header are out of the picture, so the account name is not public.
- **Timeline (film time):** 0:00 two couriers and the great cargo · 0:07 first steadying post · 0:18 into the freight lift · 0:22 up 210 studs · 0:36 Bridge Market · 0:55 gravity turns UP, third post done · 0:59 delivered, +150 Credits and +2 Rep · 1:04 cut · 1:04 Gravity Operation, the Reclaimer sees the courier · 1:10 first page in · 1:14 cut · 1:16 second page in · 1:22 the Reclaimer takes one back · 1:25 gravity turns UP · 1:27 third page in.
- **Not shown:** the operation as a contest between the two sides, because both couriers were in Uptown, and its end; the rescue, the Salvage Yard, the shield and the tether in use, The Same Manifest, touch, gamepad, a physical phone, a published experience.
- **Seen in the footage:** the car's bars cover the couriers during most of the ride. The second courier's script walked to the Downtown stand, which is not theirs, so all three pages are Player1's.
- **Build:** the delivered build S (code `a19480f`), plus the recording scripts.
- **File:** `2026-12-29_GT-W03_a19480f_v01_great-cargo-lift-operation.mp4`, 23.1 MB, SHA-256 `d34328a9e97c9f9fc763b1a8b6f412bb283115d7c0212ba1c632eb4e5fe89a1e`.
- **Original:** the full-quality take and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2026-12-29 — GT-B01 / build T1 v01 terminal-first-shift
- **Capture:** real Studio test, one server and one client on the same PC, default 60 s + 60 s cycle. **One uncut take**: only the ends are trimmed. 1 min 1 s, 1412×794, no audio, no filters, nothing sped up or slowed down. About 52 different frames per second in the recording.
- **Takes:** four before this one. In two, the script missed the turn of gravity or waited too long. The third showed a real defect, GT-B01-F5: on the launch pad the guide sent the courier back indoors. It is fixed in this build. In the fourth, the script pushed towards Roof 7 too early and stopped under its deck; a player can do the same, see GT-B01-V3 in the [backlog](BACKLOG.md).
- **Controls:** a script walks the courier and turns the camera; it knows the way and does not read. The account starts empty and nothing is given. This is not a manual playtest, and these are not the times of a new player. The player list and the Studio header are out of the picture, so the account name is not public.
- **Timeline (film time):** 0:00 choice of side · 0:03 the cover, while the terminal is drawn · 0:08 arrival in the Grand Dispatch Terminal · 0:15 the player has control · 0:18 first parcel in hand · 0:20 delivered at Mara's, +100 Credits · 0:23 parcel for Roof 7 · 0:27 first brass rail · 0:34 second and third · 0:35 large map · 0:44 launch pad · 0:52 gravity turns UP · 0:57 delivered on Roof 7, +140 Credits.
- **Seen in the footage:** at 0:28 the script stands for three seconds against the sorting machine, its own mistake. From 0:44 to 0:52 it waits for the turn, as the game asks.
- **Not shown:** Downtown, the stair and the gallery, the heavy cargo, the Assist Mode, touch, gamepad, a physical phone, a published experience.
- **Build:** the delivered build T1 (code `9af3850`), plus the recording scripts.
- **File:** `2026-12-29_GT-B01_9af3850_v01_terminal-first-shift-roof7.mp4`, 23.5 MB, SHA-256 `f9894c6c93129234446b80aae5eb242648607f1ff8721094e8b17cec63e53d33`.
- **Original:** the full-quality take and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2026-12-29 — GT-B01 / build T1.5 v01 run-hook-lookout
- **Capture:** real Studio test, one server and one client on the same PC, default 60 s + 60 s cycle. **One uncut take**: only the ends are trimmed. 48 s, 1412×794, no audio, no filters, nothing sped up or slowed down. About 52 different frames per second in the recording, with other programs using the graphics card.
- **Takes:** two before this one, and a rehearsal. The first ran whole, but showed too little running and too much waiting. In the second, the script walked into a wall of the hall, its own mistake.
- **Controls:** a script walks the courier and turns the camera, sometimes in front of or beside the runner, to show the run; it knows the way and does not read. The first parcel, 100 Credits, was delivered before the film. This is not a manual playtest, and these are not the times of a new player. The player list and the Studio header are out of the picture, so the account name is not public.
- **Timeline (film time):** 0:00 contract for Roof 7 · 0:02 the run, through the hall · 0:05 first brass rail · 0:07 the same rail, seen from the front · 0:11 across the square: front, side, a jump and a turn · 0:15 first hook, street to roof · 0:17 Lamplighters' Walk · 0:18 North Dial and its look over the town · 0:25 garden · 0:27 second hook, to Upper Street · 0:30 delivered, +140 Credits · 0:33 leap down to the street · 0:41 gravity turns UP, the hook catches the courier and holds.
- **Seen in the footage:** from 0:35 to 0:41 the courier stands still and waits for the turn. The courier's hint still names the Launch rail while they climb by hook; both ways lead to Roof 7.
- **Not shown:** the walk without the hook (stairs and iron escape), the heavy and the fragile cargo, the switches, Downtown, touch, gamepad, a physical phone, a published experience.
- **Build:** the delivered build T1.5 (code `ca2218d`), plus the recording scripts.
- **File:** `2026-12-29_GT-B01-T15_ca2218d_v01_run-hook-lookout-roof7.mp4`, 23.1 MB, SHA-256 `1567dc4b8cd9db6debcdd72a26bdc71395d83e9f5f78ebda49159a85a3bd862b`.
- **Original:** the full-quality take and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2026-12-30 — GT-B02 / build T2.A-X v01 square-turn-grand-ascent-glass-rooftop
- **Capture:** real Studio test, one server and one client on the same PC, default 60 s + 60 s cycle. **One take, one declared cut** at 1:13, which leaves out twelve seconds of walking and waiting for the turn after the delivery. 1 min 22 s, 1280×720, no audio, no filters, nothing sped up or slowed down. Other programs were using the graphics card.
- **Takes:** three before this one, and a rehearsal. In the first, a citizen stopped right at the camera and filled a third of the picture: a real defect, GT-B02-F17, fixed before the next take. In the second and third the script reached the square too late to show the citizens in the turn.
- **Controls:** a script walks the courier, uses the hook and turns the camera, and in the turn it looks for whoever holds a ring; it knows the way and does not read. The account starts empty; the recording copy set its side to Uptown and opened every licence, so the trial does not appear. This is not a manual playtest, and these are not the times of a new player. The player list and the Studio header are out of the picture, so the account name is not public.
- **Timeline (film time):** 0:00 contract STATION_GLASS at Dispatch · 0:04 through the terminal, glass on the back · 0:10 Station Square, citizens strolling · 0:15 the warning, a citizen looks up · 0:18 everybody to cover · 0:24 gravity turns UP, a citizen hangs from a ring · 0:29 along the arcade · 0:43 the covered side of the Grand Ascent · 0:53 Crown Square · 1:03 the Ridge Ramp · 1:10 delivered at Rooflight Station with the glass at 100 %, +260 Credits · 1:13 the cut · 1:14 hook to the glass roof, and the view.
- **Seen in the footage:** the camera is the one of the game: in the arcades it passes behind pillars, and a railing covers a corner of the picture during the turn. Only one hanging citizen is well in view, half behind a lamp post.
- **Not shown:** the trial and the choice of side, The Last Counterweight, the Gravity Convergence, the bold route with the glass, the Hanging Gardens, Cloud Harbor and Sky Capital, Downtown, a second player, touch, gamepad, a physical phone, a published experience.
- **Build:** the delivered build T2.A-X (code `9111a63`), plus the recording scripts.
- **File:** `2026-12-30_GT-B02-T2AX_9111a63_v01_square-turn-grand-ascent-glass-rooftop.mp4`, 23.8 MB, SHA-256 `0f51d66d870b5321ff1c1ad252081ea654b0331ee55cd1b8e5d279fa3c15d6cf`.
- **Original:** the full-quality take and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2026-12-30 — GT-B02 / build T2.A-X.1 v01 station-square-belt-turn-roofs-delivery
- **Capture:** real Studio test, one server and one client on the same PC, default 60 s + 60 s cycle. **One take, one declared cut** at 0:33, which leaves out 51 seconds of hanging still until the gravity turns back. 1 min 13 s, 1280×720, no filters, nothing sped up or slowed down.
- **Sound:** the first film with sound. It is the sound of the game itself, taken from its own window; no music or effect was added. The Studio volume was at 10 %, so the whole track was raised by 26 dB. The picture and the sound were aligned by the two turns of the gravity. These are the provisional sounds: the recorded ones are still pending.
- **Takes:** three before this one. The first showed a bare ceiling over the arcades and the second a camera inside a pillar: two real defects, GT-B02X-F12 and F13, fixed before the next take. The third had no sound, because another window was in front.
- **Controls:** a script walks the courier, uses the belt and the hook and turns the camera; it knows the way and does not read. The recording copy set its side to Uptown and opened every licence. This is not a manual playtest, and these are not the times of a new player. The player list and the Studio header are out of the picture, so the account name is not public.
- **Timeline (film time):** 0:01 contract STATION_GLASS at Dispatch · 0:05 through the terminal and the covered walk · 0:09 Station Square: the café, people talking · 0:15 at the ring · 0:20 the belt is latched; a citizen runs to the same ring · 0:27 gravity turns UP, the courier holds and the citizen hangs head down · 0:33 the cut · 0:36 gravity turns DOWN, the belt is let go · 0:38 three hooks, street to roofs · 0:43 over the glass of the Grand Ascent · 0:49 landing, the glass is chipped · 0:53 arcade of Crown Square, with its new ceiling · 0:58 the Ridge Ramp · 1:06 delivered at Rooflight Station, glass at 85, +248 Credits, +2 Rep.
- **Seen in the footage:** the mouse pointer stays in the picture. On the roofs a brick wall fills half of the frame for an instant, and in the arcades the camera passes behind pillars.
- **Not shown:** Kite Green, the Hanging Gardens, Cloud Harbor and Sky Capital (see the pictures in the QA report), the sound panel, a second player, Downtown, touch, gamepad, a physical phone, a published experience.
- **Build:** the delivered build T2.A-X.1 (code `07f6f10`), plus the recording script.
- **File:** `2026-12-30_GT-B02-T2AX1_07f6f10_v01_station-square-belt-turn-roofs-delivery.mp4`, 22.5 MB, SHA-256 `9f8f52b457711d973f9535ece988de42f6d9a1b9dc14463fbfcac5fbb810c458`.
- **Original:** the full-quality take, its sound and the script that repeats it are kept outside the repository, on the PC that recorded them.

## 2026-12-31 — GT-RESET-01 v01 first-ascension-island-institute-party
- **Capture:** real Studio tests on one PC, default 60 s + 60 s cycle. An edit of four takes: one alone through the First Ascension, two short ones alone for the rescue and the vectors, and one with two players. 1 min 28 s, 1280×720, 60 fps, no filters, nothing sped up or slowed down. The first four seconds show the build before, T2.A-X.1, and say so on the screen.
- **Sound:** that of the game, raised by 25 dB because the Studio volume was low. No music or effect was added. All of it is provisional.
- **Controls:** a script plays with the real actions of the game (run, jump, dash, hook, strike, carry, the party page). It knows the way and does not read. Between scenes it moves the avatar to the next place, and three views of the island are flights of the camera, without a player. This is not a manual playtest, and these are not the times of a new player.
- **Timeline (film time):** 0:00 before · 0:04 the first lift · 0:10 the dash · 0:13 a turn, held on a ring, then let go · 0:22 the island from above · 0:28 the White Palace · 0:32 the Institute · 0:36 the proof of the hook in the atrium · 0:45 the cliff walk in the air · 0:52 the creature · 0:56 the rescue · 1:03 the Trial of Vectors, 18.5 s, silver · 1:12 the party and its readiness · 1:16 the guardian with two players, and the reward.
- **Seen in the footage:** near a wall of the cube, and under the pergola when the guardian turns gravity, the camera comes too close for an instant. The mouse pointer stays in the picture.
- **Not shown:** the birds, which came one commit later; the Flight Trial; a party of three or four; touch, gamepad, a physical phone, a published experience.
- **Build:** the code `0074a2d`, plus the recording scripts. The delivered build is `2aa8af8`: the same, with the birds.
- **File:** `2026-12-31_GT-RESET-01_0074a2d_v01_first-ascension-island-institute-party.mp4`, 23.5 MB, SHA-256 `06f9e5eeda16001b79cfc98f461d663c1e5b0e2761a530335a0459b5956250fc`.
- **Original:** the four full-quality takes with their sound, the edit list and the scripts that repeat them are kept outside the repository, on the PC that recorded them.

## 2026-12-31 — GT-RESET-02 v01 arrival-institute-trials-fall-turn · v02 west-crescent-palace-heart
- **Capture:** real Studio tests on one PC, one server and two clients. **Two films, each one a single take with no cut inside:** v01 of 2 min 22 s and v02 of 54 s, 1280×720, 30 fps, no filters, nothing sped up or slowed down. Only the idle start, and in v02 the end, were left out. The second take starts at Archive Hill: the walk from the arrival to there is not filmed.
- **Sound:** none was recorded.
- **Controls:** a script plays with the real actions of the game (run, jump, dash, hook, launch pad, marks). It knows the way and does not read. The recording copy holds DOWN for 15 minutes and turns to UP near the end of each take, so the countdown on the screen is not the 60 s of the game. The first steps of the Ascension were already done, so the lessons do not interrupt. This is not a manual playtest, and these are not the times of a new player.
- **Timeline of v01:** 0:02 arrival · 0:07 Grand Ascent · 0:17 the high square and the Heart · 0:29 East Avenue and Bonded Stores · 0:46 the Institute from outside, the entry, looking up · 1:00 Flight Trial, 7.4 s, gold · 1:17 Trial of Vectors, 31.8 s, gold, on the walls and on the inverted deck · 1:54 a fall through the void and the recovery on the landing deck · 2:03 the way out · 2:16 gravity turns UP in the open.
- **Timeline of v02:** 0:01 Archive Hill · 0:05 Glasshouse, Kite Green side, the meadow, the lake · 0:38 Roofline · 0:43 White Palace · 0:50 gravity turns UP: the bay, the Heart and the Institute from above.
- **Seen in the footage:** close to walls and flower beds the camera comes near and the avatar fades; in v02 a flower bed covers the lower part of the picture for an instant. A second avatar, also a script, trains in the Institute.
- **Not shown:** Long Pier, Rigger's Rest, Tramshed, Millrace and Tanner's Steps (see the pictures in the QA report), the guardian, the creature, the rescue, low graphics, touch, gamepad, a physical phone, a published experience.
- **A take was thrown away:** in the one before, looking up in the Institute sent the camera through the floor. The defect was fixed and everything was filmed again.
- **Build:** the delivered build GT-RESET-02 (code `e170759`), plus the recording scripts.
- **Files:** `2026-12-31_GT-RESET-02_e170759_v01_arrival-institute-trials-fall-turn.mp4`, 23.2 MB, SHA-256 `5ae3972c525bd7d94a132f2bd954ee68bca4d9bfc197c1eb443c2e85a6ad489f`; `2026-12-31_GT-RESET-02_e170759_v02_west-crescent-palace-heart.mp4`, 12.9 MB, SHA-256 `c7c7c7cc64d6cee358061f15e17c6886e9d54ac23aa1b25060462be5c5cfe36a`.
- **Original:** the two full-quality takes and the scripts that repeat them are kept outside the repository, on the PC that recorded them.

## 2026-12-31 — GT-RESET-03 v01 living-island
- **Capture:** a real Studio test on one PC, one server and two clients. **One take of 3 min 19 s with no cut inside**, 1280×720, 30 fps, no filters, nothing sped up or slowed down. Only the idle start was left out.
- **Sound:** none was recorded.
- **Controls:** a script plays with the real actions of the game (run, jump, dash, launch pad, marks, back to safety). It knows the way and does not read. **Three things were set by the recording copy:** gravity DOWN is held for 15 minutes, so the countdown is not the 60 s of the game; the seven steps of the First Ascension were already done; and the Orbital Pulse was called when the avatar was on its way. Both trials were prepared by the same request the buttons of the panel send, but the buttons were not clicked with a mouse. This is not a manual playtest, and these are not the times of a new player.
- **Timeline:** 0:01 arrival, the Heart and the skyline · 0:07 Grand Ascent · 0:17 the stair under Orbit Square, a leap with a dash, the old star map, and back up · 0:38 East Avenue · 0:59 the empty chamber of the Institute · 1:03 Vesper's lectern and the panel · 1:12 the rings of the Flight Trial appear, 7.3 s, gold · 1:28 the chamber changes to the Trial of Vectors, 31.8 s, gold, on the ceiling and on two walls · 2:07 back to safety and the road to the Observatory, with the beam in the sky · 2:39 Orbital Pulse with a second avatar, three anchors, won · 3:15 the Heart.
- **Seen in the footage:** in the Pulse, a column of the deck covers part of the picture for some seconds, because the script does not turn the camera away from it; close to walls the avatar fades. The second avatar is also a script.
- **Not shown:** the Hook Trial, the run over the roofs, the guardian and the creature, the Exploration page, the west of the island, low graphics, touch, gamepad, a physical phone, a published experience.
- **Two takes were thrown away.** In the first, both avatars walked off the deck of the Pulse: left and right were swapped while gravity pulls up. In the second, an arrow of the Trial of Vectors stood in front of the camera. Both defects were fixed in the game and everything was filmed again.
- **Build:** the delivered build GT-RESET-03 (code `c004c42`), plus the recording scripts.
- **File:** `2026-12-31_GT-RESET-03_c004c42_v01_living-island.mp4`, 24.9 MB, SHA-256 `99eb4a7e24f4aaac3d7afe01738653b0ea62dbcf4b156422a61340441b90cd24`.
- **Original:** the full-quality take and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2026-12-31 — GT-M03-S01 v01 first-inversion
- **Capture:** a real Studio test on one PC, one server and one client. **One take of 54 s with no cut inside**, 1280×720, 30 fps, no colour filter, nothing sped up or slowed down. Only the idle start and the end were left out; the frame is the game view of the window.
- **Sound:** the real sound of the game, recorded from the game's own process in the same take, not added later. The whole track was raised by the same 17 dB and has a short fade at both ends. **The sounds are provisional**: they are made from what every Roblox client carries. The eight original candidates are not in this film.
- **Controls:** a script plays with the real actions of the game (run, jump, dash, hook). It knows the way and does not read. The city keeps its real cadence of 60 s. **One thing was set by the recording copy:** the hook, which a newcomer wins later in the Institute, was given right after the rings. This is not a manual playtest.
- **Timeline:** 0:02 to the light · 0:06 the personal pull turns up, one forward somersault, and down again · 0:14 the agent gives the stabilizer · 0:20 the second lift, upright, steering · 0:28 the three rings, each with a dash · 0:33 hook to the roof of the arcade · 0:38 first stroke of the bell · 0:45 second stroke · 0:48 gravity turns UP over the city, the avatar rises, dashes under the arcade and lands.
- **Seen in the footage:** the avatar rises for half a second only before it dashes for cover, so the turn of the city is short; inside the arcade a pillar covers part of the picture.
- **Not shown:** skipping, stopping and repeating the lesson, the switch in the menu, reduced motion, R6, two players, touch, gamepad, a physical phone, a published experience.
- **Two takes were thrown away.** In the first, which was only a rehearsal, the last dash came too late. In the second the city was still loading, and the outline behind a pillar was drawn on an avatar in plain sight; that defect was fixed in the game and everything was filmed again.
- **Build:** the scripts of code `7583b5c`, plus the recording scripts.
- **File:** `2026-12-31_GT-M03-S01_7583b5c_v01_first-inversion.mp4`, 20.5 MB, SHA-256 `fb872241688167ebacae8d03589651c53574536eb1c92401577ef4811b48c16c`.
- **Original:** the full-quality take, its sound and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2027-01-01 — GT-M03-S02 v01 skylines-pilot
- **Capture:** a real Studio test on one PC, one server and one client. **One take of 29 s with no cut inside**, 1280×720, 30 fps, no colour filter, nothing sped up or slowed down. Only the idle start and the end were left out; the frame is the game view of the window.
- **Sound:** the real sound of the game, recorded in the same take and lined up with the picture by the clock. The whole track was raised by the same 28 dB and has a short fade at both ends. **The sounds are provisional.**
- **Controls:** a script plays with the real actions of the game (run, ride, jump, dash, hook). It knows the way and does not read. Dash and hook were given by the recording copy. The city keeps its real cadence of 60 s. This is not a manual playtest.
- **Timeline:** 0:01 up the steps of High Square · 0:05 the trolley closes, over the chasm · 0:08 right at the fork, to the Bonded Stores · 0:09 jump, dash, and the hook takes a ring of the same line in the air · 0:11 arrival · 0:14 back onto the line · 0:17 at the fork to the Institute · 0:18 gravity turns UP while the rider hangs · 0:19 braking and going on · 0:23 arrival at the Institute · 0:26 a step out of the shelter and up.
- **Seen in the footage:** for half a second after the jump the cable passes close to the camera.
- **Not shown:** two riders, touch, gamepad, R6, reduced motion, a closed line, a physical phone, a published experience.
- **Four takes were thrown away.** They showed the hook refused right after letting go, a diagonal push that braked, and a long wait on the platform; the first two were fixed in the game.
- **Build:** the scripts of code `d4da631`, plus the recording scripts. The delivered build `ea1070e` differs only in where the fork signs lie on a phone.
- **File:** `2027-01-01_GT-M03-S02_d4da631_v01_skylines-pilot.mp4`, 20.8 MB, SHA-256 `fd337559d922b28f3c6b5e0272ff702411f41804a7543ea832434bf02dab67ee`.
- **Original:** the full-quality take, its sound and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2027-01-01 — GT-M03-S03 v01 guardian-together
- **Capture:** a real Studio test on one PC, one server and two clients; the picture is the first client. **One take of 54 s with no cut inside**, 1280×720, 30 fps, no colour filter, nothing sped up or slowed down.
- **Sound:** the real sound of the game, recorded in the same take. The whole track was raised by the same 28 dB and has a short fade at both ends. **The sounds are provisional.**
- **Controls:** two scripts play with the real actions of the game (run, dash, strike) and answer the real questions of the party. Dash and hook were given by the recording copy. This is not a manual playtest.
- **Staged:** the second player began the fight with 30 health, set by the recording copy, and was told to stand in the way of the leap, so that the help between friends could be seen. Everything after that is the game.
- **Timeline:** 0:01 the street to the terrace and its board · 0:05 the readiness card, two people · 0:10 the party is called, both said yes · 0:13 the lane on the floor, the aim locks, a dodge, the guardian hangs open · 0:19 the friend is hit · 0:22 the friend is down, the ring of help, and the one who helps is hit too · 0:29 first field pulse · 0:39 second field pulse · 0:49 beaten together in 38.0 s, +80 credits and one receipt each.
- **Not shown:** three or four players, touch, gamepad, R6, reduced motion, a lost fight, a physical phone, a published experience.
- **Five takes were thrown away:** in them the second player was not in the party, or nobody needed help.
- **Build:** the scripts and art of code `293ea5b`, plus the recording scripts.
- **File:** `2027-01-01_GT-M03-S03_293ea5b_v01_guardian-together.mp4`, 25.9 MB, SHA-256 `dffca706100df6407e02b94d7d90a197bdfc7a617e0f3790ed8134bbce147be7`.
- **Original:** the full-quality take, its sound and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2027-01-01 — GT-M03-S04 v01 living-world
- **Capture:** real Studio tests on one PC, one server and one client. **Four scenes of 64 s in all, no cut inside a scene**, 1280×720, 30 fps, no colour filter, nothing sped up or slowed down.
- **Sound:** the real sound of the game, recorded with each scene. The whole track was raised by the same 28 dB and has short fades. **The sounds are provisional.**
- **Controls:** a script plays with the real actions of the game. This is not a manual playtest. The recording copy gave dash and hook and set the avatar down where scenes two, three and four begin.
- **Timeline:** 0:00 the signpost of Orbit Square, the new way to the station, the SkyLine, the Institute and the way down to the street · 0:23 Riggers' Rest: hook to the deck of the mast, two hops, the stone on top · 0:36 the gallery under the square: gravity turns, the ceiling is the floor, the stone up there · 0:54 the islet west of Kite Green: leap and dash, the stone, and back.
- **Not one build:** the first scene is code `1f02c3f`; the other three were filmed on the build before it, which differs by the way from Orbit Square to its station.
- **Not shown:** the other three stones, the Orbital Pulse, touch, gamepad, a second player, a physical phone, a published experience.
- **Three takes were thrown away:** two had a mistake in the script; in one the town was not drawn yet.
- **File:** `2027-01-01_GT-M03-S04_1f02c3f_v01_living-world.mp4`, 22.2 MB, SHA-256 `72664923a49f1c05c4b5c25b3da23f2ba55b60f9285fe97db1a60e213a5b81ed`.
- **Original:** the full-quality takes, their sound and the scripts that repeat them are kept outside the repository, on the PC that recorded them.

## 2027-01-01 — GT-M03-S05 v01 institute-index
- **Capture:** one real Studio test on one PC, one server and one client. **Three scenes of 78 s in all, from one take, no cut inside a scene**, 1280×720, 30 fps, no colour filter, nothing sped up or slowed down.
- **Sound:** the real sound of the game, recorded with the take, raised by 28 dB, with short fades. **The sounds are provisional.**
- **Controls:** a script plays with the real actions of the game. This is not a manual playtest. The recording copy gave dash and hook after the lesson and set the player down where scenes two and three begin.
- **Timeline:** 0:00 the first lesson: gravity turns, the fall, the agent comes, kneels and fits the module, the second turn · 0:30 the lectern, the Index, its two pages, the chamber gets ready, the Flight Trial in gold, the Index again · 1:04 the page of the guardian, and the whole game from Portuguese to English and back.
- **Not quite the candidate:** filmed on the same code before one correction of words: the gauge of the training field now says PARA CIMA, and its number no longer touches them.
- **Not shown:** the discovery card, the other two trials, the fight, touch, gamepad, a second player, a physical phone, a published experience.
- **File:** `2027-01-01_GT-M03-S05_b911b3a_v01_institute-index.mp4`, 15.4 MB, SHA-256 `39379fff92ad1b63ea07384e8030eaa4dcb040f6ac5cf3cb08bf7d103c543c40`.
- **Original:** the full-quality take, its sound and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2027-01-01 — GT-M03-S06 v01 island-one-tour
- **Capture:** one real Studio test on one PC, one server and one client. **One take of 3:08 with no cut**, 1280×720, 30 fps, no colour filter, nothing sped up or slowed down.
- **Sound:** the real sound of the game, recorded with the take, raised by 28 dB, with short fades. **The sounds are provisional.**
- **Controls:** a script plays with the real actions of the game and never sets the player down somewhere else. This is not a manual playtest. At 0:27 the test door of the recording copy gives dash and hook, which a new player has to earn.
- **Timeline:** 0:00 the first lesson · 0:27 the boulevard · 0:44 the lower gallery · 0:59 the town turns up, a walk on the ceiling, the orbit stone that only stands there · 1:24 the fall upwards, the dash, the hook onto the SkyLine · 1:29 the fork to Bonded Stores · 1:41 the second line to the Institute · 1:59 the court, the great stair, the chamber, the upper walk, the winding stair · 2:22 the leap to the terrace · 2:34 the Training Guardian, alone, beaten in 30.2 s.
- **Not shown:** the trials, the Orbital Pulse, touch, gamepad, a second player, a physical phone, a published experience.
- **File:** `2027-01-01_GT-M03-S06_3115aca_v01_island-one-tour.mp4`, 39.1 MB, SHA-256 `d714105ee54a2f95ed1c8d7bcc39a8dd8ba7f273955843e6538e4a8180f436e4`.
- **Original:** the full-quality take, its sound and the scripts that repeat it are kept outside the repository, on the PC that recorded them.

## 2027-01-01 — GT-M03-S06.1 v01 living-capital-tour
- **Capture:** real Studio tests on one PC, one server and one client. 2:28, 1280×720, 30 fps, no colour filter, nothing sped up or slowed down. Made with a recording copy of commit `414b42f`.
- **Sound:** the real sound of the game, recorded with the takes, raised by 28 dB, with short fades. **The sounds are provisional.**
- **Controls:** a script plays with the real actions of the game. This is not a manual playtest. From 0:00 to 1:59 it is **one take, and the player is never set down somewhere else**; two waits were cut out, 6 s under the roof of the refuge and about 23 s until gravity turned back. The scenes after 1:59 begin where the script put the player. The test door of the recording copy gives dash and hook, which a new player has to earn.
- **Timeline:** 0:00 the arrival square, the boulevard, the Archive Hill tower on foot · 0:27 the climb west by SkyLine, over the gardens to Rooftops · 0:41 past the Orbital Heart to the north refuge · 0:56 the town turns up · 1:00 the Orbital Ray on the round ceiling, calmed alone in about 25 s · 1:31 down again, two more SkyLines to the Observatory and the Long Pier · 1:59 the lower gallery, down and then up · 2:11 the same square in High and in Fast Mode.
- **Not shown:** the floating cargo, the trials, the guardian, the Orbital Pulse, touch, gamepad, a second player, a physical phone, a published experience.
- **File:** `2027-01-01_GT-M03-S061_414b42f_v01_living-capital-tour.mp4`, 34.3 MB, SHA-256 `f7592c8816bed1a1e46698d04981c14e9a3ee3a8261144a27aae1e935bd30c4f`.
- **Short clip:** `2027-01-01_GT-M03-S061_414b42f_v01_wind-high-and-fast.mp4`, 1.9 MB, SHA-256 `9b9af9dfea975d0bbb35d2b49fbbb94aba1299db7b371fe6ece89290d8e5a12f`. Ten seconds of the same trees and grass in the wind, without sound: High on the left, Fast Mode on the right.
- **Original:** the full-quality takes, their sound and the scripts that repeat them are kept outside the repository, on the PC that recorded them.

Append entries instead of removing historical footage. Compare future build against this baseline using the same scene/action where possible.
