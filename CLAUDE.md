# Squat

New project, starting fresh. The previous attempts are kept on the
`old-attempt` and `attempt-2` branches for reference only; don't build on them.

## About the project
- SQUAT: a top-down 2D pixel-art game about running a punk squat and building
  community and relationships. Focus on DIY ethics and humour.
- Influences: Stardew Valley (daily life, relationships), EarthBound (tone, humour),
  Persona (social links, calendar), plus management elements.
- Godot 4.7, GL Compatibility renderer, developed on Windows.

## How to work with me
- I'm a beginner. Go ONE small step at a time and tell me exactly how to test it.
- Don't change many things at once. If something breaks, find the cause before changing more.
- Always say which file or node a change goes in.
- Tell me before renaming or moving files. Ask before big restructures.
- Keep Git commits small; suggest a commit after each working step.

## Conventions
- Tile size: 16x16 px. Everything snaps to this grid.
- Characters: 16x32 px (1 tile wide, 2 tiles tall).
- Game resolution: 640x360 (40 x 22.5 tiles). Window opens at 1280x720 for testing.
- Stretch mode "viewport", scale mode "integer", so pixels always scale evenly
  (720p x2, 1080p x3, 1440p x4, 4K x6).
- Texture filter is Nearest project-wide, and 2D transforms/vertices snap to pixels,
  so art stays crisp. Don't turn on filtering on individual sprites.

## Structure
- Scenes go in `scenes/`, scripts in `scripts/` (same name, e.g. main_menu.tscn + main_menu.gd).
- UI nodes the script needs use "Access as Unique Name" (%) and are referenced as %Name.
- main_menu.tscn: start scene. Background (placeholder ColorRect), Title label,
  Buttons VBox with %NewGameButton, %ContinueButton, %SettingsButton, %QuitButton.
  Only Quit works so far; the others print a message.

## Current state / next steps
- Done: project created with pixel-art display settings; main menu with 4 buttons.
- Next: decide what each menu button opens (settings screen, new game flow).
- Later: replace placeholder background with art of the squat house; pixel font.

## Notes
- Main branch is `main`. GitHub: ChrisColacicco/Squat.
