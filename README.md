# Foundkite | Bellglass Adventure

Clone this repository directly inside your asset folder. Open the repository root in Codex. Keep the original MP4 files one directory above project.godot, outside Git. No videos are required to run the combat tests.

## Preview without Codex or Godot

Open Formation.html in Edge or Chrome. Select a lineup and pet team. Pin a baseline and change one variable. The 25 results are precomputed by trials.gd, using the same simulation as the game. The preview plays linked local videos only. If the browser blocks access or the names differ, use Select idle videos. Select files that include both the hero name and Idle. On a phone only files on the device are accessible.

## Live battles on Windows

Run Play.cmd. It checks for Godot, tries winget if missing, and offers FFmpeg when it finds Idle clips. Alternatively, with FFmpeg on PATH, import project.godot into Godot 4 and press F5. Restart after installing tools if Windows has not refreshed PATH.

The five expected filenames are

- Galahad_Battle_Base_Idle.mp4
- Crassa_Battle_Base_Idle.mp4
- Tina_Battle_Base_Idle.mp4
- Caira_Battle_Base_Idle.mp4
- Eva_Battle_Base_Idle.mp4

Godot reads up to six seconds at 15 fps into user://idle. First load may take a moment. The source video background is retained. Missing clips display initials. A local browser selection does not change the files Godot reads.

Choose a position then a bottom card. Choose an equipped hero to swap. Tap the same hero in their own slot or Clear slot to remove. Front is on the right. Use the same controls for pets. Quick test completes an automatic battle. Battle plays in real time. Turn off Auto ult and tap a charged hero card for manual activation. Click Formation after a run to change the team and keep the previous time and survivor count for comparison. No persistent saves.

## Trial rules

These are provisional rules for experiments. Preferred front grants 30 DEF. Matching center and rear grant 15% ATK. Normal hits target the foremost living slot. The second enemy alternates rear and front. Every third boss attack hits everyone. All equipped pets give passive bonuses. Only the front pet appears and casts, first after five combat seconds and every eight afterward. Ember deals damage, Dew heals, Moss shields and Star charges ultimates. An empty front means no active cast.

All heroes cycle three attacks and have independent active cooldowns and ultimate gauges. Tina consumes eight marks per burst. The other roles and numerical values are test settings. Active and attack states use Idle footage plus effects. No dedicated attack animation, item or other game mode is included.
