# Current milestone supersedes the older roadmap below

Keep Adventure formation, three pets, combat testing and the five local Idle videos. No new character artwork. Defer items, additional modes, leveling, saves and other progression work. Read AGENTS.md first.

# Bellglass Causeway | AI build prompt

Build an original, playable 2D side-scrolling fantasy idle RPG prototype in Godot 4 with GDScript. Deliver a runnable project, a short README, editable balance data, and automated combat tests. Target landscape 16:9 desktop first with touch-friendly controls. All numbers below are starting points for playtesting. Adventure is the only mode. Exclude summoning, PvP, pets, shops, live services and account systems.

## First playable encounter

Start with a five-hero party on the left moving right along a bridge above the clouds. Use the supplied Bellglass Causeway painting if present. The party runs between waves, walks into range and stops to fight. For a single flat image use a small camera pan within overscan and moving dust. Avoid repeating the landmark. When separate art is available, scroll distant mountains slowly, cliffs faster and the deck at world speed.

Use clear cel-shaded silhouettes, fine outlines, two-tone shadows, and warm highlights against the cool valley. Keep adult anime proportions. Set standing height near 24% of screen height, using head to feet in idle, excluding props and VFX. Lock each unit to a consistent foot pivot and scale across clips. Stagger feet within the deck at 74–78% screen height. Draw nearer units last. Leave the bottom fifth for five portraits with HP and ultimate charge. Put wave count, boss HP, pause, 1x/2x and auto ultimate at the top. Never cover a boss warning with damage numbers.

Use original placeholder shapes, gradients, particles and shadows until supplied artwork is available. Two small enemies can share one floating crystal design. Give the ranged variant a ring. Build the boss from three orbiting rings and a large glowing core. Telegraph its party-wide pulse with rings contracting for two seconds. No new character animation sheets are needed for this test.

## Five roles and a reason to change formation

- Warden, front. Shields the most injured ally. Ultimate protects the whole party during a pulse.
- Breaker, front. Chips away armor. Every third completed normal combo briefly exposes the target.
- Weaver, middle. Applies one mark per eligible hit per target. At eight, consume eight and burst once. The burst cannot mark again.
- Ranger, middle. Prioritizes ranged enemies. Ultimate deals bonus damage to exposed targets.
- Cantor, rear. Heals the lowest HP percentage. Excess healing fills a barrier capped at 12% of the recipient's max HP.

Allow formation edits before a stage. Enemies normally target the closest living hero. The ranged variant occasionally targets the rear with a visible warning. Make full auto viable. Offer a per-hero option to reserve the ultimate for the boss. Reward preparation without demanding precise taps.

## Combat and animation contract

Keep CombatSimulator independent from presentation. Use a fixed simulation tick and seeded random stream. Each hero has independent range, cooldowns, attack interval, target rules and status effects. Each action has windup, one or more timed effect events and recovery. Advancing time must process every crossed event exactly once. Scale attack animation and hit timing together when speed changes. Recheck target validity at impact. Cancel uncommitted actions on death or stun.

Cycle Attack_1 → Attack_2 → Attack_3 → Attack_1 per hero. Advance only after the normal attack commits its first effect. Casting skills does not reset the cycle. Map Skill to Skill_1 as an alias. Cast Skill_1 automatically when ready with a valid target, initially every 8 seconds. Trigger optional Skill_2 from configured conditions. If absent, play a brief effect at the target while preserving the trigger. Passive bonuses require no clip. Support Idle, Walk, Run, Pain, Stun, Die and optional Pinch. Supply a manifest for each unit with source path, clip aliases, fps, loop flag, pivot, scale, impact offsets and effect anchors. Log missing assets and continue with placeholders.

Start ultimates at zero. Gain 10 charge per completed normal attack and 20 per active cast, capped at 100. When multiple heroes are ready, queue by readiness time then formation slot. Revalidate before consuming charge. Use one cinematic at a time. Freeze simulation and timers during the cut-in. Resume into the Ultimate battle clip and apply damage or healing once at its configured impact. Skipping the cinematic must follow the same code path. Offer Full, First per stage, and Off. Default to First per stage, and Off for repeat farming.

## First cinematic direction

Storyboard a 2.4-second sequence for the original Cantor. Start on the field as a gold ripple leaves her feet. Cut to a profile close-up as the bell glints in her eye. Pull wide as concentric translucent amber rings open above the clouds. Match the expanding circle back to the party barrier. Land the chime and healing numbers together on the field. First implement with key art, masks, light and sound. If a rendered video is supplied later, preload it before combat and fall back immediately if decoding fails.

## Adventure and progression

Build stage 1 first. Two groups of crystals lead to the bell guardian. Carry HP and charge between waves. Reset both for a fresh stage. Award gold and XP once per victory. On defeat show the first hero lost, damage taken and the option to upgrade, change formation, retry or farm a cleared stage. Then expand to five stages using data, introducing rear pressure in stage 2, armor in 3, mixed waves in 4 and a stronger guardian in 5.

Start heroes at level 1, cap at 20. Multiply base HP, ATK and DEF by 1 + 0.06 × (level − 1). Add flat gear bonuses afterward. Give each hero one offense and one defense slot. Use skill ranks 1–5 with milestone materials. Keep cooldowns separate from stat growth. Start enemy HP at base × 1.15^(stage − 1) and attack at base × 1.08^(stage − 1). Tune a fresh stage 1 clear to 45–75 seconds at 1x. Record clear time, damage, healing, deaths and time spent in cut-ins. Introduce roster level sync only when a sixth hero exists.

Save progress locally with a versioned schema. Allow repeat farming. For offline rewards, multiply the best cleared stage's configured per-minute reward by elapsed whole minutes clamped to 0–480. Pay no offline rewards before the first clear. Save the claim timestamp and currency together. Never advance uncleared stages offline.

## Acceptance tests

- At 1x and 2x, a fixed seed and identical simulation inputs yield identical HP, rewards and action order.
- Eight qualifying hits on one target cause one burst. Four on each of two enemies cause none. Missing Skill_2 preserves the result.
- Two simultaneous ultimates serialize. Full, skipped and missing cinematics produce the same combat result.
- A stunned hero cannot finish an interrupted windup. Dead units cannot cast or receive normal healing.
- Reloading after a reward does not duplicate it. Negative offline time pays zero and nine hours pays eight.
- Verify readability at 1280 × 720. Report what was actually tested and list remaining placeholders.
