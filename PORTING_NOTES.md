# Mask Platform Dungeon -> Godot 4 port

Open `godot_port/` in Godot 4.2+ (first open imports the assets). Run: levels render, camera
follows a free-flying placeholder character. **N** = next level, **R** = back to training,
WASD = move. This code has NOT been run yet (no Godot in the authoring sandbox) - expect small fixes.

## Architecture decision
The original is a FlashPunk game with hand-rolled pixel AABB collision (`collideRect`, `collidePoint`,
hundreds of probing queries in Tile/Character). Rather than rewriting that on Godot physics bodies
(which would change the feel), this port keeps the FlashPunk model:
`FPEntity` (hitbox+origin, layer, Spritemap animation), `FPWorld` (typed registry + queries,
60 Hz fixed update). Exact quirks preserved: World.collideRect is *inclusive*, Entity.collide is
*strict*, collidePoint half-open, newest entity first, higher layer = drawn first (z_index = -layer),
animation `rate` = frames/second at 60 ticks (FP.timeInFrames).

## Mapping
| AS3 | Godot |
|---|---|
| Main (camera, debug keys) | scripts/main.gd |
| GraphicsLoader/SoundLoader/Input.define | scripts/game.gd (autoload `Game`) |
| ClassList + tile/trap/element classes | scripts/game_data.gd (tables) + tile.gd / trap.gd / bg_object.gd |
| Map.fromXml | level_loader.gd + level.gd |
| MapBackground | background.gd |
| every `spritemap.add(...)` (145 character anims + tiles/traps) | data/animations.json (auto-generated from the source) |

## Done
- Level loading for all 7 levels (tiles, traps, backgrounds, torches/totems, start/end) with original
  offsets, hitboxes, placement heights and draw order.
- **Character (scripts/character.gd, ~980 lines, whole of Character.as):** neutral / planted / fallen /
  attached states, running, jumping, crouch, rolling, side-stepping, grabbing + ledge climb, pole / beam /
  side-beam climbing, pain / consciousness model, damage, recovery, 145 animations with the callback
  state machine, per-animation hitboxes, attach points, footstep sounds.
- Overlays (head, torso, arms, legs, tail + the gendered parts) with the original per-animation draw order.
- GameObject base (tile collision reactions) and Tile (climbable/clingable/descendable rules).
- Level flow: start (ground + "start standing"), end-of-level trigger (UP at the exit), black fade, next level.
- HUD and screen effects: pain haze, blackout vignette, black fade, the body-part damage display
  (pulse / sway / bruised-swollen-popped frames, blood spurt and drip particles), optional blur (key 1).
  The hazes are shaders that evaluate the original gradients exactly; the HUD is a second FPWorld on a
  CanvasLayer so it keeps FlashPunk's layer order.
- Camera smoothing + shake, input bindings, audio (random variants, distance + pan, consciousness fade).

Generated from the AS3 source (not hand-typed): data/animations.json, data/overlay_layers.json,
scripts/character_tables.gd (animation locks, hitbox per animation, attach points).

Controls: see "Keys" below.

## Dynamic tiles and traps (done)
- Tiles: DropTile (click -> drops -> rises when empty), HidingTile (cycles; `initialdelay` attribute),
  MobileTile / MetalElevatorTile (shuttles two cells up and back, carries the character), ThickDoor
  (`delay` attribute = ticks open; hitbox shrinks as it opens). Built by `TileFactory`, which also applies
  the XML attributes like Map.fromXml.
- Traps (`TrapFactory`): BeamTrap / SideBeamTrap / PoleTrap (`ExtendingTrap`, data-driven), PressurePlate
  (links to a Door or another trap, same last-one-wins id linking as the original), SteelJumpPad,
  HammerTrap (+ its overlay), ProjectileLauncher, Projectile.
- Traps push the character by setting `mx` / `my`, which Trap.update clears each tick. This depends on
  FlashPunk's update order (character before traps, a trap's animation callback right after its update),
  which FPWorld reproduces.
- Corrections found while reading these: BeamTrap placement is 14 (not 0), SteelJumpPad is 54, DropTile
  art sits 48px higher than first transcribed, HammerTrap starts with an empty hitbox.
- Confirmed from source (no longer "to verify"): fixed layer 1000 for PressurePlate / LaunchPad / HammerTrap.

## Menus and settings (done)
Flow as in the original: main menu (Practice level / Options) -> gender select -> game; ESC returns to the
menu. Options: sound and music sliders (hold A/D or the arrows, 1% per tick), testicle / vulva HUD display
toggles, key-bindings screen (click a binding, press a key; "Defaults" resets). Menu navigation keys are
fixed (W/S/arrows/Enter/Space, mouse click) exactly as in the original. Settings are saved to
`user://settings.cfg` (the original used a Flash SharedObject, so old saves are not read).
Menu text uses Godot's default font; drop FlashPunk's `04B_03__.TTF` into `assets/fonts/` to get the original look.
Background colour is now FlashPunk's default #202020.

## Pain particles (port-only toggle)
`PartUI.emmitPain` / `UIPainParticle` exist in the original but are never called. They are wired up and
enabled by default; key **5** toggles them. Sparks spawn with probability pain/4000 per tick per icon.

## Keys
WASD move (rebindable), Space jump, H hold, Q recover. 1 blur, 2 pain haze, 3/4 mute sfx/music, 5 pain particles,
6 or F3 debug HUD (port-only), P new game (same character), M/K clear/set pain, N/L restore/drain consciousness, ESC menu, ] next level (port-only).
Difference from the original dev keys: M/N/K/L/2 are ignored while in the menu (the original throws errors there).

## Debug HUD (port-only)
Key **6** or **F3** toggles a text overlay with live player stats: state, animation + frame, pain (and target),
consciousness, left/right/mid damage, position / tile / velocity / direction, fallen timer, attached/planted
objects, hitbox, shake, and the active flags (grounded, balancing, crouching, grabbing, locks, no_hit...).

## Unused / dead content in the original (audit of the AS3 source)
Not ported or present-but-never-triggered:
- `PartUI.emmitPain` / `UIPainParticle`: now enabled behind key 5.
- Character: `_timeLeft = 3600` (a planned time limit, never read), `_sorePain` (declared, never used),
  `knockOutTime` getter, `updateBalancingAnimation`, `updateVariables` (empty stub).
- Animations that nothing plays: `planted fall off 1-4` (an older version of the side-beam fall; the game plays
  `sidebeam fall off`), `pole sliding` (the game plays `pole sliding down`).
- Sounds never played: `roll3`, `roll4` (only `roll1` / `roll2` are used).
- Alternate "clay / antique" theme that no shipped level uses: `clayFireWall` background, clay / thick-clay /
  half-thick-clay tiles, `sideLog`, antique start/end markers, `antiqueStaticPole`, `brightWoodenStaticBeam`.
  They are in the port's tables, so a level that uses them should load, but they have never been exercised.
- Defined in `training.xml` but never placed in any map: `steelJumpPad` and `metalElevator`. Across all 7 levels the
  other moving content (drop/hiding tiles, beam/pole/side-beam traps, hammer, launcher) only appears in the
  training level; levels 1-6 use static poles/beams/side beams, pressure plates and doors.
- Stubs / helpers: `Trap.checkHit` (empty), `Map.generateTest` (hard-coded test map), `Map.getNearbyTiles`,
  `getTilesBelow`, `removeMobile`, `TileHolder.canEnter/canAttach`, `Tile.enterable` (never read),
  `GameObject.directionTowards`, `collisionBox`, `Projectile.hitOnce`.

## Not done
Nothing planned. Remaining work is verification (below) and polish.

## Things to verify against the original
- FlashPunk iteration order assumptions (newest-first update and type lists) - matters for tie-breaks and
  for the trap -> character push timing.
- Anything numeric: this port has not been run side by side with the SWF yet.
- Menu layout / text metrics depend on the font (see above).
- Keyboard layouts: bindings and menu keys use physical keycodes (Flash used keyCodes).
- Blur is a 7x7 box approximation of Flash's BlurFilter.
- Sound: pan uses one AudioEffectPanner bus per voice; check it sounds right on your setup.

## Fix log
- Start/end markers, totems, memorials and wind chimes sat 8px too low (torches 16px): BackgroundObject._elevation
  was missed. Now applied via `elev` in GameData.ELEMENTS.
- Projectile double-removal crash (see `remove_self()` in fp_entity.gd).
- Crash in `Character.attach_to(null)`: the "pole switch" / "pole climbing down 5" animation callbacks call
  `attach_to(attached_to)` after the pole-end checks may have cleared it. AS3 tolerates `attachTo(null)`; it is now
  null-safe, as are the "sidebeam fall off 4" and "climbing down 5" callbacks and the "pole climbing 6" attach-point shift.
  General rule for this port: where Flash silently swallowed a null TypeError, GDScript hard-crashes, so those spots get guards.
