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
  Settings opens settings_menu; Quit quits; New Game and Continue just print for now.
- settings_menu.tscn: volume sliders %MasterSlider, %MusicSlider, %SfxSlider (0 to 1),
  %VsyncCheck (on/off), %WindowModeOption (0 Windowed, 1 Fullscreen = exclusive,
  2 Windowed Fullscreen = borderless), %BackButton returns to main menu.
  %TestBlip plays on the SFX bus when Main/SFX change. %FpsLabel is temporary (for testing VSync).
- Autoload GameSettings (scripts/game_settings.gd): holds master/music/sfx volume, vsync,
  window_mode (enum WindowMode, same order as the dropdown). Loads + applies on startup;
  set_*() functions apply and save immediately to user://settings.cfg (ConfigFile).
  settings_menu only reads from / calls GameSettings, never AudioServer/DisplayServer directly.
- Audio buses (default_bus_layout.tres): Master, Music, SFX. Music and SFX send to Master.
- Art and sound files go in `assets/` (e.g. assets/audio/).

## Current state / next steps
- Done: project created with pixel-art display settings; main menu with 4 buttons;
  settings screen with volume sliders, VSync and window mode, saved to a file.
- Next: (choose: New Game flow, or a pixel font / menu look.)
- Later: replace placeholder background with art of the squat house; pixel font.

## Notes
- Fullscreen can't be tested in the game window embedded in the editor;
  turn off embedding (Game tab) or run the game in its own window.
- Settings file on Windows: %APPDATA%\Godot\app_userdata\SQUAT\settings.cfg
  (delete it to reset settings to defaults).
- Close Godot before `git pull`. If Godot is open it can rewrite project.godot,
  and then the pull is blocked ("local changes would be overwritten").
- Main branch is `main`. GitHub: ChrisColacicco/Squat.
