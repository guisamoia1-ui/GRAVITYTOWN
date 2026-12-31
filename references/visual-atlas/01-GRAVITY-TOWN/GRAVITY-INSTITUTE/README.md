# Gravity Institute — visual production pack

**Design handoff | 30/12/2026 | PROPOSED; not a runtime implementation or automatic dispatch.**
Derived from D-RESET-01, D-PLAY-10 and the creator's request for a reconstruction faithful to the original visual board. Use after the GT-RESET-01 candidate and creator review. The pack must not interrupt work already running. Document the deviations and preserve the preceding candidate. The objective is a single, coherent, monumental, walkable institute, not three unrelated concept interiors or a generic obby.

## 1. Reference hierarchy and how to read it

Open the actual files at full resolution before building. All are original project concepts. The identity and priority of the original reference remain locked.

| ID | Reference | Purpose |
|---|---|---|
| GI-00 | [GT-DPLAY10-GRAVITY-INSTITUTE.jpg](boards/GT-DPLAY10-GRAVITY-INSTITUTE.jpg) | Source of truth for the hero silhouette, materials, look, atmospheric composition and open void. |
| GI-01 | [GT-RESET02-GI-MASTER.jpg](boards/GT-RESET02-GI-MASTER.jpg) | Cutaway, top-plan and section: understand adjacency, height relationships, void and architecture. |
| GI-02 | [GT-RESET02-GI-VIEWS.jpg](boards/GT-RESET02-GI-VIEWS.jpg) | Four perspectives: compare shape and scale from entrance, landing, wall track, observation gallery. |
| GI-03 | [GT-RESET02-GI-KIT.jpg](boards/GT-RESET02-GI-KIT.jpg) | Original modular asset language: arch, wall track, terrace, inverted deck, trial ring, core, rail/light/planter, launch pad. |
| GI-04 | [GT-RESET02-GI-CONNECTION.jpg](boards/GT-RESET02-GI-CONNECTION.jpg) | Complementary reverse/section views and proposed city approach; reconcile with GI-01 and the actual current island plaza. |

GI-01–04 are **visual production proposals, not surveyed geometry, validated meshes or pixel-exact screenshots**. Image-generated orthographic panels can contain discrepancies. GI-02 preserves key landmarks but several views are close to the original camera axis; GI-04 supplements the unseen side and does not supersede the topology. Its exterior is a proposed design, not an approved existing city layout. GI-01 labels A–F are used as printed; G and H extend the map for the core and perimeter structure (not shown as letter labels on GI-01). GI-03 kit letter IDs are independent (asset codes). The structure/adjacency below is the explicit proposed reconciliation; do not create different spaces just to match inconsistent panel details. If a secondary view contradicts GI-00, preserve the original reference's recognizability and document the correction. Adjust measurements to verified avatar movement and building integrity; never silently shrink the architecture into a corridor.

## 2. The non-negotiable identity

- A white/ivory, stone/ceramic, sunlit monumental academy in the sky. The entrance opens immediately to views across an enormous central volume and faraway islands. In Roblox, the player should see the sphere, ring course, terraces, tall arches and sky in a single hero shot. Maintain the scale of the reference relative to avatars.
- Architecture is **open, continuous and vertically layered**. White soaring arches, tall clear window mullions/arcades, thin brass trims, teal orbital heraldry, understated amber architectural lights, planted ledges, genuine material seams and contact shadows. No opaque enclosing box, cage, background wall hiding the sky, slabs suspended without structural language, featureless white parts, steel warehouse, oversaturated emissives or fake scenery disconnected from the player.
- Orbital core is the central landmark: translucent teal sphere, several intersecting pale structural hoops and brass termination, suspended high, not a small gameplay button. Surrounding orbital visual accents do not become invisible gameplay collisions.
- Several *large*, open, three-dimensional training rings cross the central void. Ring aperture must clearly fit an avatar with generous clearance in flight; physical frame has depth and materials, visible cyan inner band, actual passage. Do not use tiny hoops or rings painted on the floor as a replacement. Retain the dramatic near/far composition.
- Main launch balcony and landing terrace are broad inhabited destinations with orbital floor medallions, edge posts, thin railings and real access. Wall track and inverted deck have readable accessible surfaces with directional cues. The route is not a sequence of detached cubes.
- A single exterior-to-interior route connects the city plaza to the institute entry. Recognizable from outside, with the same monumental roof and openings: no teleport-only access or facade that hides a separate unrelated chamber.

## 3. Spatial contract — one master model

Define a local coordinate frame with the hero camera looking NORTH from the SOUTH entry. X+ east; Z- north; Y+ up. All structures share this frame. H is the actual measured standing height of the current playable avatar, including gameplay-relevant collider clearance. The coordinates below are **starting design ratios in H**, not approved Roblox studs, and should be tuned after measuring dash/hook range and camera safety. Do not scale everything down to make the trial easier: change legit route mechanics, add coherent intermediates, or adjust spacing without losing silhouette.

| Region / module | Proposed position / scale (in H) | Connection and requirement |
|---|---|---|
| Overall clear chamber envelope | approx 48 wide x 38 deep x 30–34 high | Elliptical/oval perimeter; uninterrupted central void; north/east framed sky views; roof ribs and glass/open arcade consistent with GI-00. |
| A — South arrival & launch | center (0, 0, +15), circular/crescent playable depth 8–10 | City plaza -> wide entry -> safe arrival/departure balcony. Hero camera here. Floor orbital insignia; return checkpoint. |
| B — West training wall | X around -19, Z +9 to -9; broad face, Y about +2 to +12 | Curved continuous wall-run surface integrated into arches, cyan chevrons and anchor positions. Safe approaches/endpoints; lateral mode only if validated. |
| C — North observation gallery | center Z around -15, Y around +9, continuous crescent | Supports from pillars; overlooks core and ring route. Connect by accessible perimeter ascending stair/ramp in current safe orientation; no mandatory advanced technique to spectate. |
| E — East landing | center (+17, +5, +2), diameter 11–13 | Ring route endpoint or stage checkpoint. Floor crest, clean landing surface, rail at non-traversal edge. Join C/A via perimeter connector. |
| D — East inverted deck | center (+15, +21, +2), diameter 10–13 | Same major terrace language as E, underside designed for upside-down landing, cue arrows and visible safe anchor. Distinctive overhead mass visible from A. |
| G — Orbital core | center near (0, +22, -2); sphere diameter ~8; hoop span ~12 | High suspended central landmark; roof support and rotation explicitly decorative. Free corridor around/below; do not intersect ring apertures or collision path. |
| F — Ring course | 4–5 open rings from southwest low launch to northeast, rising over void | Initial proposed centers (-10,+3,+8), (-6,+5,+4), (-1,+7,0), (+5,+9,-4), (+11,+10,-6). Align planes to actual trajectory; radius and spacing based on collider, dash/hook telemetry. Preserve large rings; their near/far apparent size is primarily perspective. Last ring must have a confirmed path to E or real connected landing. |
| H — Architecture kit | around perimeter, at floor, gallery and deck edges | Reusable structural ribs, arches and columns; continuous visible load path, purposeful rail modules, warm lights and greenery in designated positions. |

**Adjacency** (not a separate map): City plaza ↔ A ↔ perimeter gallery access ↔ C ↔ E; A → F → E by verified vertical trial; B ↔ A/C by accessible endpoints; E ↔ D only on enabled/proven orientation route, with safety recovery; G remains visual landmark, not an unvalidated mandatory platform. The north gallery and sky openings remain visible at both levels. Ring frames and wall face must be collidable only where logically solid; do not put an invisible wall through the openings.

**Gameplay gating:** Build and expose structural surfaces consistently; if local lateral/inverted mechanics are not proven, make advanced course entry explicitly unavailable rather than faking it, while preserving intended visual geometry and keeping basic vertical trial fully playable. Training must not override the public world clock/other avatars. Recovery route/respawn A or E, no currency penalty, no fall into unrecoverable void; maintain accessible movement and PC/touch support.

## 4. Modular production brief — assets first, then assembly

Use original modeling, not flat screenshot textures or cloned existing game assets. Model one high-quality module family before duplicating; use meshes/instances that share material, consistent dimensions and pivots. Detail geometry near avatar; use simplified distant silhouettes, collision proxies, low-overhead emissives, LOD/streaming where appropriate. All exported components must have documented source/ownership.

| Kit code | Piece | Key construction and checks |
|---|---|---|
| GI-A | Arch/column/rib/window | Pointed or elliptical soaring arch, broad structural legs/base, stone joints, connecting rib, optional separately modeled glass and mullions. Repeat around shell with real supports; preserve sky opening. |
| GI-B | Wall track | Broad curved segmented stone wall, smooth collision proxy; sparse cyan arrow plates with shape cue; walkable in appropriate field, visual continuity at joints; no snag. |
| GI-C | Terrace modules | Circular/crescent thick platform wedges, radial ribs and columns underneath, bevel edges, tile seams, gold orbit medallion, collision surface; connects to perimeter. |
| GI-D | Inverted deck | Matching terrace with finished underside; labeled cyan chevrons, real attach point, safe body/camera clearance; separate collision and trigger. |
| GI-E | Trial ring | Thick ivory/brass ring housing, segmented seam detail, soft cyan internal band; hollow aperture, trigger volume independent of visual part, finish face/back; player fits freely. |
| GI-F | Orbital core | Glass-like blue-green sphere, pale orbit hoops, fine brass cap and suspension; animated decor only if performant, no fake physics. Use light/shading not dense transparent layers. |
| GI-G | Edge module | Slim brass rail, ivory stone posts with warm inlaid lamps, curved corner/straight repeats; sparse hanging plants placed in planters and not occluding routes. |
| GI-H | Launch and connector | Stone tile sector with brass orbital seal, landing/anchor icon, wide stair/ramp, coherent joins to deck, city plaza and gallery. |

No imported third-party IP; no unauthorized asset IDs, purchases, settings or releases. Use project's existing legitimate assets and original meshes from scratch. Flat decals can handle signs or inlays, not represent 3D structure. Keep actual asset rendering and collision verified.

## 5. Camera coverage and evidence

A finished handoff is not a beautiful single screenshot. Include comparable **actual Studio/in-game** captures at a measured player scale (same camera positions and similar daylight; no fake render or postprocessing to hide a mismatch):

1. GI-00 hero: S launch, over a player's shoulder, core overhead and lower near ring through the void toward east, sky, west wall track and right deck.
2. GI-02 landing: E terrace looking back toward S launch and W wall; actual connected gallery.
3. GI-02 wall: W face looking across to E landing/overhead deck; avatar-scale and clear signage.
4. GI-02 gallery: N elevated observation location looking down across rings to A, sky and arch skeleton.
5. GI-01 top and longitudinal cut/overview: orthographic Studio view establishing all elements share one map. Do not make visible 'cutaway' a runtime missing wall.
6. GI-03 kit review: asset explorer/staging screenshot (individual models) and assembled joints; compare at camera distance.
7. GI-04 reverse view and exterior/city-to-entry view and continuous gameplay recording from city plaza through A → F → E with recovery case; no jump cut hides missing walkable connectivity.
8. Advanced route if implemented: actual lateral/upside-down training, field boundaries, safety and independent player's normal experience; otherwise clearly mark NOT RUN / closed feature.

Use one comparison grid with ref ID, actual view, PASS/PARTIAL/FAIL, deviation, reason and correction. A beautiful shot cannot compensate for inaccessible map, placeholder kit or incompatible geometry.

## 6. Acceptance gates

- **Visual gate (creator review):** original silhouette, scale, open central volume, four viewpoints, material/architecture fidelity, recognizable orb/ring course/wall/decks, real distinctive city-facing entry. Use at least GI-00 and the master package; cannot claim 'identical' on images alone.
- **Structural gate:** model assembly connected, no mismatched floor heights/joins, supports/rail behavior, legitimate player-scale paths, no nonfunctional separated platforms replacing required spaces.
- **Gameplay gate:** preserve GT-RESET-01 functionality and data; movement stage properly verified: vertical trial, dash/hook, checkpoints, fail/respawn, player-only field as implemented, no forced advanced law, no fake reward/skill grant, no softlock. PC and touch; multiplayer isolation of a local training field when involved.
- **Technical gate:** game's current server authority and single gravity resolver retained, collisions/raycast reliable, animate/LOD measured rather than guessed, real profile on target environment including mobile when available (record NOT RUN otherwise), no unexpected errors/P0/P1. Use D-FAST-02 proportional QA; one candidate and one video rather than exhaustive intermediate releases.
- **Human gate:** once integrated candidate and evidence available, creator judges visual fidelity. If mismatch, list and correct before expanding to other sites. Do not claim VERIFIED/DONE solely on documentation or generated concepts.

## 7. Scale to the rest of Gravity Town only after this pilot

Build a map-wide atlas with a continuous island plan (district boundaries, large routes, elevations, connected access, sightlines, landmark silhouettes). Every major place gets a production pack in this order: canon hero → master plan/section and predecessor/successor → four views of SAME geometry → modular models and material kit → exterior and connection details → actual game comparison. Place packets under references and add their IDs/catalog entries; follow original Gravity First identity, not a reskin. Prototype gameplay separately; graybox is an internal phase, never accepted as the final look. No future island or Downtown implementation without creator's direction.

**Open questions for creator review:** chamber exact dimensions / elevation ratios, route count, curve of walls and roof, final skyline relationships. Values above are proposed for model consistency, not newly approved canon or balance. Do not change the currently running GT-RESET-01 branch.
