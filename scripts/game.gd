extends Node
## Autoload "Game": texture cache, animation tables, input bindings, audio, shared state.
## Replaces Main.graphicsLoader / Main.soundLoader / Input.define / Main statics.

var anims: Dictionary = {}           # class name -> {anim name -> {frames, rate, loop}}
var overlay_layers: Dictionary = {}  # overlay class -> {anims: {anim: offset}, default: offset}
var player = null                    # Main.mainCharacter (Character)
var main = null                      # the Main node (GameplayWorld duties)
var vertical_screen_shake := 0.0     # Main.verticalScreenShake
const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_BINDINGS := {
	"UP": KEY_W, "DOWN": KEY_S, "LEFT": KEY_A, "RIGHT": KEY_D,
	"JUMP": KEY_SPACE, "HOLD": KEY_H, "RECOVER": KEY_Q,
}

## Persisted settings (Main.saveObject / SharedObject in the original). Written to user://settings.cfg,
## debounced while a slider is being dragged and flushed on quit / leaving the menu.
var sound_volume := 1.0:
	set(v):
		sound_volume = clampf(v, 0.0, 1.0)
		_mark_dirty()
var music_volume := 1.0:
	set(v):
		music_volume = clampf(v, 0.0, 1.0)
		_mark_dirty()
var testicle_display := "nut":        # "nut" | "testicle"
	set(v):
		testicle_display = v
		_mark_dirty()
var vulva_display := "taco":          # "taco" | "parted labia"
	set(v):
		vulva_display = v
		_mark_dirty()
var bindings: Dictionary = DEFAULT_BINDINGS.duplicate()   # action -> physical keycode

## Port-only toggle (key 5): UIPainParticle sparks from the body-part icons (never used by the original).
var pain_particles_on := false

var _dirty := false
var _dirty_ticks := 0

const SOUND_GROUPS := {
	"step": ["step1", "step2", "step3", "step4", "step5"],
	"roll": ["roll1", "roll2", "roll3", "roll4"],
}
const SFX_VOICES := 12

var _tex: Dictionary = {}
var _snd: Dictionary = {}
var _voices: Array[AudioStreamPlayer] = []
var _panners: Array[AudioEffectPanner] = []
var _music: AudioStreamPlayer
var _music_name := ""

func _ready() -> void:
	_load_settings()
	anims = JSON.parse_string(FileAccess.get_file_as_string("res://data/animations.json"))
	overlay_layers = JSON.parse_string(FileAccess.get_file_as_string("res://data/overlay_layers.json"))
	apply_bindings()
	for i in SFX_VOICES:
		AudioServer.add_bus()
		var idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, "sfx%d" % i)
		var pan := AudioEffectPanner.new()
		AudioServer.add_bus_effect(idx, pan)
		_panners.append(pan)
		var p := AudioStreamPlayer.new()
		p.bus = "sfx%d" % i
		add_child(p)
		_voices.append(p)
	_music = AudioStreamPlayer.new()
	add_child(_music)

func tex(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load("res://assets/images/%s.png" % name)
	return _tex[name]

# --- settings -----------------------------------------------------------------------------
func _mark_dirty() -> void:
	_dirty = true
	_dirty_ticks = 0

func _physics_process(_delta: float) -> void:
	if _dirty:
		_dirty_ticks += 1
		if _dirty_ticks >= 60:
			save_settings()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _dirty:
		save_settings()

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	sound_volume = cfg.get_value("audio", "volume", sound_volume)
	music_volume = cfg.get_value("audio", "music_volume", music_volume)
	testicle_display = cfg.get_value("display", "testicle", testicle_display)
	vulva_display = cfg.get_value("display", "vulva", vulva_display)
	for action in DEFAULT_BINDINGS:
		bindings[action] = int(cfg.get_value("controls", action.to_lower(), bindings[action]))
	_dirty = false

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", sound_volume)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("display", "testicle", testicle_display)
	cfg.set_value("display", "vulva", vulva_display)
	for action in bindings:
		cfg.set_value("controls", action.to_lower(), bindings[action])
	cfg.save(SETTINGS_PATH)
	_dirty = false

## Input.define(action, key): rebind and persist.
func define_binding(action: String, keycode: int) -> void:
	bindings[action] = keycode
	apply_bindings()
	_mark_dirty()

func reset_bindings() -> void:
	bindings = DEFAULT_BINDINGS.duplicate()
	apply_bindings()
	_mark_dirty()

func apply_bindings() -> void:
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var ev := InputEventKey.new()
		ev.physical_keycode = bindings[action]
		InputMap.action_add_event(action, ev)

## Key.name(code)
func key_name(keycode: int) -> String:
	return OS.get_keycode_string(keycode).to_upper()

func _stream(name: String) -> AudioStream:
	if not _snd.has(name):
		_snd[name] = load("res://assets/sounds/%s.mp3" % name)
	return _snd[name]

func _consciousness_factor() -> float:
	if player == null:
		return 1.0
	return clampf(player.consciousness / 100.0, 0.0, 1.0)

## SoundLoader.playSound(name, volume, pan): picks a random variant for grouped sounds
## and scales by the player's consciousness (the world goes quiet as they black out).
func play_sound(name: String, volume: float = 1.0, pan: float = 0.0) -> void:
	var v := volume * sound_volume * _consciousness_factor()
	if v <= 0.0:
		return
	var group: Array = SOUND_GROUPS.get(name, [name])
	var pick: String = group[randi() % group.size()]
	for i in _voices.size():
		if not _voices[i].playing:
			_panners[i].pan = clampf(pan, -1.0, 1.0)
			_voices[i].stream = _stream(pick)
			_voices[i].volume_db = linear_to_db(v)
			_voices[i].play()
			return

func stop_music() -> void:
	_music.stop()

func play_music(name: String) -> void:
	if _music_name != name:
		var s := _stream(name)
		if s is AudioStreamMP3:
			s.loop = true
		_music.stream = s
		_music_name = name
	if not _music.playing:
		_music.play()

## SoundLoader.update(): music fades with consciousness.
func update_audio() -> void:
	var v := minf(_consciousness_factor() * 100.0 / 800.0, 0.125) * music_volume
	_music.volume_db = linear_to_db(maxf(v, 0.0001))
