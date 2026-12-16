# Codex continuation

Start with README.md. This is the Adventure-only Godot 4 formation experiment. Retain local Idle clips for Tina, Caira, Galahad, Eva and Crassa. No generated character art. Do not upload, edit or move originals. Use the parent directory for local videos. The older roadmap is background only. Defer equipment, progression and all other modes.

- battle.gd runs deterministic fixed 60 Hz combat. Slots are front pair, middle pair, rear pair. Six slots, maximum five heroes. Pet index zero is main. All balance and role values are exploratory.
- main.gd draws formation, pet slots, live battle and report. idles.gd reads exact filenames. Check actual file dimensions, framing, codecs and background before changing display settings. Match the baseline to the heroes' feet.
- Test with godot --headless --import followed by godot --headless -s test.gd. Check for errors and PASS. Test Play.cmd and rendered controls on Windows before claiming verification.
- Run godot --headless -s trials.gd to refresh trials.json. Run python refresh.py to embed that data in Formation.html. This offline viewer reports presets. The game handles custom arrangements.
- Next priorities are hit timing, independent targeting and log inspection. Avoid new art. If asked later, map additional supplied action clips without altering originals. Keep Caira's spelling.

## Git workflow
Use develop for integration and feature/asset-import, feature/formation, feature/combat, feature/animation or feature/pets for scoped work. Preserve local changes. Check privacy and the staged file list before any authorized push. Keep all source media external. Never change repository visibility. Keep main stable. Run tests before committing milestones and update DEVELOPMENT_LOG.md.
