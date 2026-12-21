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
- Keep stacking small steps (one commit each) on the same branch and open PR; don't wait for a merge
  between steps. I merge when there's a few steps to test together. Give test steps for each one.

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
- main_menu.tscn: start scene. Background (placeholder ColorRect), Title label at top,
  Buttons HBox (row along the bottom, each button 120 px wide) with %NewGameButton, %ContinueButton, %SettingsButton, %QuitButton.
  New Game / Continue set SaveSlotsMenu.mode, then open save_slots_menu. Settings opens settings_menu.
  Continue is disabled when SaveManager.has_any_save() is false.
- settings_menu.tscn: volume sliders %MasterSlider, %MusicSlider, %SfxSlider (0 to 1),
  %VsyncCheck (on/off), %WindowModeOption (0 Windowed, 1 Fullscreen = exclusive,
  2 Windowed Fullscreen = borderless), %BackButton returns to main menu.
  %TestBlip plays on the SFX bus when Main/SFX change. %FpsLabel is temporary (for testing VSync).
- Autoload GameSettings (scripts/game_settings.gd): holds master/music/sfx volume, vsync,
  window_mode (enum WindowMode, same order as the dropdown). Loads + applies on startup;
  set_*() functions apply and save immediately to user://settings.cfg (ConfigFile).
  Controls: REBINDABLE actions; get_bindings(action, pad) / set_bindings(action, pad, codes)
  (keys = physical key codes, pad = button numbers; the stick is never touched); save_controls();
  reset_controls() (InputMap back to Project Settings, [controls] removed from the file).
  The [controls] section is only written once the player has rebound something (custom_controls),
  and is applied to the InputMap on startup.
  settings_menu only reads from / calls GameSettings, never AudioServer/DisplayServer directly.
- Autoload SaveManager (scripts/save_manager.gd): 3 slots as JSON at user://save_slot_N.json
  (keys: version, player_name, day, time_of_day, items, fridge, seen_guide_welcome, gave_guide_meal, seen_controls_hint, appearance {skin, hair, shirt, pants}). load_slot(n) returns {} if empty, save_slot(n, data),
  slot_exists(n), has_any_save(), delete_slot(n), copy_slot(from, to), current_slot. format_date(day) -> Persona style "Mon 4/12";
  day 1 = START_DATE (Thu Apr 1).
- save_slots_menu.tscn (class SaveSlotsMenu): static var mode (Mode.NEW_GAME / Mode.CONTINUE),
  %Title, three save_slot.tscn cards %Slot1-3 in a row along the bottom, %BackButton.
  New Game + empty slot -> character_creator (sets CharacterCreator.target_slot);
  New Game + filled slot -> ConfirmPopup "Overwrite" first. The old save is only replaced when
  Start is pressed in the creator (Back keeps it).
  Continue disables empty slots and sets current_slot.
  Copy: var copy_source (0 = not copying). Copy button -> title "Copy Slot N to...", Back becomes
  Cancel, every slot but the source is pickable, Copy/Delete are off. Empty target copies at once;
  filled target asks with ConfirmPopup ("Overwrite"). Cancel/Esc leaves copy mode.
- character_creator.tscn (class CharacterCreator): static var target_slot. %NameEdit (max 12 chars),
  rows with %SkinLeft/%SkinValue/%SkinRight (same for Hair, Shirt, Pants), big %Preview (64x128, 4x)
  in a PanelContainer, bottom row %BackButton %RandomButton %StartButton. Start is disabled until
  there's a name; saves {player_name, day: 1, appearance} to the slot, then plays the intro cutscene,
  which ends in ian_house.tscn. Continue on a filled slot also opens ian_house.tscn (only room so far).
- cutscene_player.tscn (class CutscenePlayer): plays a list of shots. Start one with
  CutscenePlayer.play(get_tree(), SHOTS, "res://scenes/next.tscn"). %Picture (640x360 image),
  %TextBox at the bottom (96 px tall) with %Portrait (64x64, hidden for narration), %Text (types out
  at LETTERS_PER_SECOND) and blinking %NextArrow,
  %Fade (black overlay for fades), %ConfirmPopup for "Skip the intro?".
  Enter/Space/click: finish line, then next line/shot. Esc: skip (asks first).
- Cutscene scripts are data files: IntroCutscene (scripts/intro_cutscene.gd) has const SHOTS =
  [{image, lines}]. A line is a String (narration, no portrait) or {"speaker": id, "text": ...}
  (shows assets/portraits/<id>.png). {name} in a line = the player's name. Pictures in
  assets/cutscenes/intro/ (placeholders drawn by tools/draw_intro_placeholders.py; keep key art
  out of the bottom ~112 px, which the text box covers).
- Portraits: 64x64 PNGs in assets/portraits/, file name = speaker id (lawyer, manager so far;
  placeholders drawn by tools/draw_portraits.py).
- Story so far: you work a boring corporate job (Synergex Solutions); a letter from lawyers
  Grim & Grimmer says Uncle Ian died and left you his house at 13 Gutter Lane in the town of
  Suffering (pop. 2,113). Ian's note: "Don't let the suits have it." You quit and drive there.
- save_slot.tscn (class SaveSlot): one card. @export slot; %SlotButton (with %Portrait, a
  CharacterPreview at 32x64, %SlotLabel, %NameLabel, %DateLabel), %CopyButton, %DeleteButton.
  The slot screen turns Copy/Delete on/off with set_actions_enabled() (only on filled slots).
  Signals: selected, copy_pressed, delete_pressed. show_save(data) fills it.
- confirm_popup.tscn (class ConfirmPopup): reusable "are you sure?" overlay. Add it as the last
  child of a screen (hidden), then call %ConfirmPopup.ask(message, on_yes_callable, yes_text, no_text).
  Starts focused on No; Esc = No; emits `closed` either way. Panel look = PanelContainer in theme.
- Characters are stacked 16x32 layers in assets/characters/: body/skin.png (white, tinted with
  the skin colour), body/face.png (outline + eyes), pants/, shirts/, hair/. Draw order:
  skin, face, pants, shirt, hair. Placeholder art is drawn by tools/draw_character_parts.py.
- CharacterParts (scripts/character_parts.gd, static): SKIN_TONES, HAIR, SHIRTS, PANTS option
  lists, DEFAULT, texture(folder, id), complete(), random_appearance(), display_name(id).
  To add an option: add the PNG and its id to the list.
- character_preview.tscn (class CharacterPreview): Control with TextureRects %Skin %Face %Pants
  %Shirt %Hair. set_appearance(dict). Size it in multiples of 16x32.
- ian_house.tscn (scripts/ian_house.gd): first game room, 24x14 tiles. Background (CanvasLayer -1,
  ColorRect #1A1420), Floor (TileMapLayer, paint it in the editor's TileMap tab), Player, Camera2D
  fixed at the room centre (the room fits on one screen). GameMenu is the last child.
  The root has Y Sort on, so the player is drawn behind/in front of furniture by their feet position.
  Furniture: %Fridge, %Stove, %Couch (instances of fridge.tscn, stove.tscn, couch.tscn).
  %Guide (npc.tscn): the tutorial NPC. FirstDay (Node, scripts/first_day.gd): the day 1 tutorial.
- Furniture scenes (scenes/fridge.tscn etc.): StaticBody2D (script furniture.gd, class Furniture) with origin at the bottom centre (like the
  player's feet), a Sprite2D (centered off, offset = -width/2, -height) and a 12 px tall
  CollisionShape2D along the bottom, so you can walk up close but not through.
  @export lines (Array[String], set per scene in the Inspector); interact(player) shows them with
  Dialogue.say(lines), unless a room script is connected to its `used(player)` signal, then it
  emits that instead (the room decides what happens).
  Art in assets/furniture/ (fridge 16x32, stove 16x16, couch 32x16). Sources are Creech's Aseprite
  files in art_src/ (not used by the game): export a PNG from Aseprite into assets/furniture/.
- npc.tscn (class Npc, StaticBody2D): a person you talk to. Origin at the feet; Look with stacked
  Sprite2Ds like the Player. @export display_name (red name in the box), portrait (id in
  assets/portraits/), lines, appearance {skin, hair, shirt, pants}. say(lines) shows lines with their
  name + portrait. Same `used` signal takeover as Furniture. Giving: receive(item, player) asks
  ItemData.GIVE_ASK, then emits `given(item, player)` if a room script listens (it removes the item
  itself if taken), else says ItemData.NOT_WANTED. Showing: show_item(item, player) asks
  ItemData.SHOW_ASK, then emits `shown(item, player)` if listened to, else ItemData.NOT_INTERESTED.
- first_day.gd (on the FirstDay node in ian_house): what Fridge/Stove/Couch/Guide do, by day + time
  (from GameClock, so nothing extra is saved). Day 1 = tutorial: Morning: clean the fridge (Yes/No,
  +1 questionable_ingredients) -> Afternoon; Afternoon: cook at the stove (ingredients -> questionable_meal)
  -> Night; Night: show the Guide the meal from the key items pop-up, he takes it (flag gave_guide_meal), then sleep on
  the couch -> day 2 (before that the couch says COUCH_GIVE_MEAL_FIRST). Flags: _get_flag/_set_flag.
  Every day: fridge = FRIDGE_IS_CLEAN + "Put something in / Take something out / Nothing"
  (pickers of storable items you carry / what's in the fridge; no time cost); stove (morning/afternoon) =
  "Cook what?" picker of the cookable items you carry, then cookable items in the fridge (name +
  STOVE_IN_FRIDGE), + "Nothing"; never cooks by itself. The result goes in your pockets.
  STOVE_CONFIRM_ASK, then Yes turns the item into its cooks_into item and costs 1 part of the day.
  Nothing cookable = STOVE_NO_INGREDIENTS. Day 1 morning: "clean the fridge first"; too tired at night; couch = look
  in the morning/afternoon, "Clean the couch and go to sleep?" at night -> next day.
  The Guide's day-1 lines change with the time of day; from day 2 the Guide uses its Lines.
  Welcome: day 1 morning, 0.5 s after the room opens, GUIDE_WELCOME -> WELCOME_EXPLAIN (narration)
  -> GUIDE_WELCOME_2 play by themselves, once per save ("seen_guide_welcome" set when it ends).
  ALL this text is in scripts/first_day_text.gd (class FirstDayText). Lists = text boxes (one String
  per box, [] = nothing), _ASK = a Yes/No question (Dialogue.ask). Guide name/portrait/look: on the
  Guide node in the Inspector.
- Autoload Dialogue (scenes/dialogue_box.tscn + scripts/dialogue_box.gd, CanvasLayer 10): the in-game
  text box, same look as the cutscene box (%TextBox, %Portrait, %NameLabel in red, %Text, %NextArrow).
  Dialogue.say(lines): a line is a String or {"speaker": portrait id, "name": shown name, "text": ...};
  {name} = player's name. Interact/Enter finishes the line, then next. is_open(); signal finished
  (await Dialogue.finished). While it's open the Player stands still and ian_house ignores its keys.
  Choices: var answer := await Dialogue.ask(question, ["Yes", "No"]) -> index (0 = first).
  The question types out, then buttons pop up in %Choices (%ChoiceList) above the box, right side.
  Up/Down + interact/Enter to pick; Esc = last choice. Buttons use the theme.
- Tiles: assets/tiles/house_tiles.png (one row of 16x16 tiles: 0 floor, 1 floor_worn, 2 wall,
  3 wall_top, 4 doormat; drawn by tools/draw_house_tiles.py) in assets/tiles/house_tileset.tres.
  wall and wall_top have collision (physics layer 0). To add a tile: draw it, then add it in the TileSet.
- player.tscn (class Player, CharacterBody2D): origin at the feet. Look (Node2D at y -16) holds
  Sprite2Ds %Skin %Face %Pants %Shirt %Hair; small 10x6 CollisionShape2D at the feet.
  Reads its appearance from SaveManager.current_slot. SPEED 80 px/s; var facing (4 directions).
  %InteractBox (ShapeCast2D, 12x12 box) sits INTERACT_REACH (8 px) in front of the feet, the way
  you face. facing_thing() = the closest thing in the box that has interact() (walls skipped).
  Pressing "interact" calls interact(player) on it (furniture, NPCs).
- Autoload GameClock (scripts/game_clock.gd): day (1 = START_DATE) and time_of_day
  (enum TimeOfDay MORNING, AFTERNOON, NIGHT). Actions cost time: spend_time(cost) returns false
  if it's too late (nothing moves past Night); can_spend(cost); next_day() = sleep, back to Morning.
  Signal time_changed. load_from_save(data) is called when a save is started or continued
  (reads "day" and "time_of_day"). spend_time() and next_day() save day + time_of_day into
  SaveManager.current_slot right away (nothing saved if current_slot is 0). date_text() / time_name() for display.
- Autoload Inventory (scripts/inventory.gd): items = Array of id Strings (duplicates = several).
  add(id), remove(id) -> bool, has(id), count(id), item_name(id), item_description(id), is_key_item(id),
  is_cookable(id), cooks_into(id), is_storable(id). fridge = Array of ids in Ian's fridge (saved as
  "fridge"); store(id) / take_out(id) move one between pockets and fridge; remove_from_fridge(id);
  fridge_kinds().
  kinds(key_items) = the different ids carried (regular or key). Signal changed. load_from_save(data)
  next to GameClock's; every change saves "items" into SaveManager.current_slot.
- ItemData (scripts/item_data.gd): const ITEMS = {id: {name, description, key, cookable, cooks_into,
  storable}} for every item (cookable/storable left out = false).
  Data file for Creech to write in. key = true: key item (shown to people), false: regular (used/given).
  Questionable ingredients and Questionable meal are key items (Creech's call). A room script's
  `shown` handler can still take a key item away (the Guide takes the meal).
- game_menu.tscn (scripts/game_menu.gd, CanvasLayer 20, Process Mode Always): the in-game menu.
  Add it to every game room as the LAST child. "menu" action opens/closes it (Esc/ui_cancel also
  closes); pauses the tree while open; won't open while Dialogue is open. %Screen (Dim + centred
  Panel) with %Title, %MainButtons (%ItemsButton %SettingsButton %SaveButton %QuitButton, 120 px)
  and %QuitButtons ("Quit to...": %TitleScreenButton, %DesktopButton, %QuitBackButton). Quit always
  offers both title screen AND desktop (Creech's rule). Esc on Quit to... = Back.
  %ItemsButton opens %ItemsPage: %ItemList (a button per regular item, "Name x2"), %NoItemsLabel,
  %ItemDescription (description of the selected item), %ItemsBackButton; Esc = Back.
  Pressing an item while facing an Npc (Player.facing_thing(), player is in group "player")
  closes the menu and calls npc.receive(item, player); facing nobody shows ItemData.NOBODY_TO_GIVE.
  key_items action: the same page as a pop-up ("Key items", only key items, no main buttons).
  Pressing one while facing an Npc calls npc.show_item(item, player) (item is kept).
  Back / Esc / key_items again closes it.
  Settings/Save are disabled until built.
- clock_hud.tscn (CanvasLayer): date + time of day in a panel at the top right (%DateLabel,
  %TimeLabel), updates itself on GameClock.time_changed. Add it to every game room.
  ian_house has TEMPORARY test keys: T = spend 1 part of the day, N = sleep (next day).
- controls_menu.tscn (scripts/controls_menu.gd): Controls screen, opened by %ControlsButton on the
  Settings screen. %Grid (5 columns: Action | Key 1 | Key 2 | Button 1 | Button 2, header row in
  red) is filled from InputMap for each action in ACTIONS. Names from ControlNames.
  Slot buttons: press one, then any key (even Esc) / controller button to rebind it; the other kind
  cancels. A key/button another action already has is swapped (that action gets the old one;
  Creech's rule). Keys are physical_keycode. Only controller buttons are listed (not the stick).
  Saved right away (GameSettings.save_controls). %ResetButton ("Reset all", asks with
  %ConfirmPopup) -> GameSettings.reset_controls(). %BackButton / Esc return to Settings.
- controls_hint.tscn (scripts/controls_hint.gd, CanvasLayer): first-time controls box, top-left
  (%Panel, %HintLabel). Keyboard lines, or controller lines while a controller is plugged in
  (swaps live). Hidden while Dialogue is open. Fades out once you've moved AND pressed interact
  (outside a text box), then sets "seen_controls_hint" in the save so it never shows again.
  Text in scripts/controls_hint_text.gd (class ControlsHintText: LINES with {move} {interact}
  {key_items} {menu}, filled with the real first key/button of each action, so rebinding shows).
- ControlNames (scripts/control_names.gd, static): BUTTON_NAMES, key_name(code), button_name(code),
  first(action, pad) = name of its first key/button, move(pad) = "WASD" / "D-pad" / "I/J/K/L".
  In ian_house before GameMenu.
- Input actions (Project Settings > Input Map): move_left/right/up/down = A/D/W/S + arrow keys + d-pad + left stick
  (all prompts and the Controls screen show only the d-pad, Creech's rule);
  interact = E, Space, controller bottom button (A / Cross). Also moves the text box on.
  menu = Esc, Tab, Y / Triangle (button 3), Start (button 6).
  key_items = Q, X / Square (button 2): opens the key items pop-up.
- Look: one shared theme, assets/ui/theme.tres, set project-wide (Project Settings > GUI > Theme > Custom).
  Style buttons, sliders, toggles, dropdowns there, not per node. Font: Press Start 2P
  (assets/fonts, OFL license), imported with antialiasing/hinting/subpixel off.
  Use font sizes in multiples of 8 only (8 body, 16 headings, 32 title).
  Palette: background #2B2133, panel #1A1420, cream #E8E0D0 (text/borders),
  red #D64848 (focus/hover/selected), grey #6E6476 (disabled).
  Pixel icons (slider grabber, toggle, dropdown arrow, radio) in assets/ui/*.png.
- Audio buses (default_bus_layout.tres): Master, Music, SFX. Music and SFX send to Master.
- Art and sound files go in `assets/` (e.g. assets/audio/).

## Current state / next steps
- Done: project created with pixel-art display settings; main menu with 4 buttons;
  settings screen with volume sliders, VSync and window mode, saved to a file;
  shared pixel theme + Press Start 2P font; main menu buttons in a row along the bottom;
  save slot screen (New Game / Continue) with name, date, sprite;
  Delete a slot with confirmation;
  layered character parts + CharacterPreview on the slot cards;
  character creator (name, skin, hair, shirt, pants, Random);
  Copy a slot (pick target, confirm before overwriting); New Game overwrite warning;
  Continue greyed out when there are no saves; intro cutscene after the character creator;
  speaker portraits in the cutscene text box; first playable room (Ian's house) with a walking player;
  GameClock (morning/afternoon/night) with the date and time shown on screen, saved when it changes;
  fridge, stove and couch in Ian's house (solid); interact key; in-game text box
  (Dialogue autoload) that shows the furniture's lines; Guide NPC + first-day tutorial flow
  (fridge, stove, couch), text left blank for Creech to write.
- Next: (choose: walk animation / facing sprites, furniture to bump into, or a pause menu.)
- Next (menu, one step each): Items page (regular items); key items pop-up (X/Square, Q);
  show (key items) / give (regular items, gifts) to an NPC, replacing the day-1 auto-take of the meal;
  Settings from the menu; Save anywhere (room + position); Quit. Ideas: Crew page (social links),
  Journal/to-do, Calendar, money at the top; items get a 16x16 icon + one-line description.
- Next: fridge items change overnight (e.g. cold drinks);
  more cookable items / recipes for effects and gifts.
- Next for the first day: Guide portrait art; a fade to black when sleeping.
- Later: start the first day properly (saving where you are).
- Later: placeholder background art / logo.
- Later: replace placeholder background with art of the squat house.

## Roadmap (planned features, not built yet)
Creech's ideas, written down so they don't get lost. "Open question" = not decided yet;
ask Creech before building that part. Build each one in small steps like everything else.

### 1. Easier interacting with NPCs and objects (DONE: %InteractBox on the Player)
- Problem: talking to the Guide often fails when you face him from the top or the sides.
- Likely cause: %InteractRay is a 1-pixel-thin line from the player's feet, and the Npc's
  collision box is small (12x8 px). If the player is a few pixels off to the side, or their feet
  are a bit higher/lower than the NPC's feet, the line misses the box.
- Idea for the fix: swap the thin ray for a small box in front of the player (ShapeCast2D or
  Area2D, roughly 12x12 px) that picks the closest thing it touches. Same interact(player) /
  facing_thing() as now, so furniture and the game menu keep working.
- Test: walk up to the Guide and the fridge from all four sides, a few pixels off-centre too;
  interact should work every time, and not reach things that are clearly too far away.

### 2. Controls tutorial text (DONE: controls_hint.tscn in Ian's house)
- Short hints like "WASD / arrows to move", "E / Space to interact", "Esc / Tab for the menu",
  "Q for key items" (and the controller buttons).
- Open question: where it shows. Options: on screen when you first walk into Ian's house,
  said by the Guide in his welcome, a small hint box at the bottom that fades out, or a
  Controls page in the game menu. (Could be more than one.)
- Open question: show keyboard or controller buttons depending on what was used last?
- Text goes in a data file like first_day_text.gd so Creech can write it.

### 2b. Controls page + rebinding (Creech wants both)
- A Controls page listing every action (move up/down/left/right, interact, menu, key items)
  with its key and controller button, and a way to rebind each one.
- Plan (one step each): DONE Controls page that only shows the current bindings, opened from the
  Settings screen; DONE rebind a keyboard key (swap if taken) (press the button, then the new key); DONE rebind a
  controller button; DONE save the bindings (user://settings.cfg via GameSettings) and load them on
  startup; DONE "Reset all"; DONE the controls hint box reads the real bindings instead of fixed text.
- Left stick also moves you (Input Map), but prompts only ever show the d-pad.
- A key already used by another action: they swap (Creech's call).
- Open question: also reachable from the in-game menu (its Settings button)?

### 3. Stats
Five stats, each with 5 ranks. Rank names so far (Creech is still fine-tuning; TBD = not named yet):

| Stat | What it is | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| Toughness | How tough you are | Dweeb | Weakling | TBD | TBD | TBD |
| Street smarts | Knowledge | TBD | TBD | TBD | TBD | TBD |
| Guts | Courage | TBD | TBD | TBD | TBD | TBD |
| Style | Your coolness | Poser | TBD | TBD | TBD | TBD |
| Empathy | Kindness | TBD | TBD | TBD | TBD | Empath |

- Certain actions give +1 to +3 to a stat.
- Stats are how you advance certain relationships and get into areas and get items (see 4).
- Open question: limits (max points / how fast you can rank up).
- Open question: which actions raise which stat, and by how much.
- Suggestion (not decided): actions add hidden points, and the rank goes up when the points pass
  a threshold (for example 10, 25, 45, 70 for ranks 2 to 5). Pacing can then be tuned by changing
  only the thresholds, without touching any actions.
- Probably: a Stats page in the game menu, saved in the save file like items.

### 4. Relationships
- Persona-style social links with the people in Suffering / the squat.
- Stats gate progress: some relationship steps need a stat at a certain rank
  (e.g. a scene that needs Guts 3). Stats also unlock areas and items.
- Open questions: how a relationship levels up (talking, gifts, events, time spent?),
  how many levels, what you get from them, who the characters are, and whether it shows
  on the "Crew page" idea in the game menu.

### Suggested order
1. Interaction fix (small, self-contained, makes testing everything else less annoying).
2. Controls tutorial text, once its placement is decided.
3. Stats (data + saving + a menu page), then the actions that raise them.
4. Relationships, which build on stats.

## Notes
- Fullscreen can't be tested in the game window embedded in the editor;
  turn off embedding (Game tab) or run the game in its own window.
- Settings file on Windows: %APPDATA%\Godot\app_userdata\SQUAT\settings.cfg
  (delete it to reset settings to defaults).
- Save files: same folder as settings.cfg (save_slot_1.json etc.). Delete them to clear saves.
- After each commit, `git push` so Claude starts from the latest files (avoids merge conflicts).
- Close Godot before `git pull`. If Godot is open it can rewrite project.godot,
  and then the pull is blocked ("local changes would be overwritten").
- Main branch is `main`. GitHub: ChrisColacicco/Squat.
