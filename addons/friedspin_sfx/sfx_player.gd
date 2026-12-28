## Plays sounds by file name (Godot 4.x)
## Registered as autoload "SFX" by the plugin. Usage:
##   SFX.play("ui_clicks_pops_soft_click_v01")
##   SFX.play("combat_punch_heavy_v01", -3.0, 0.05)   # volume_db, pitch jitter
##   SFX.play_random("footsteps_wood")                  # any name starting with prefix
##   SFX.set_root("res://audio/friedspin/")             # optional custom folder
class_name FriedSpinSFX
extends Node

## Folder that is scanned recursively for .ogg / .wav files.
@export var sfx_root: String = "res://sfx/"
## Number of pooled AudioStreamPlayer nodes (max simultaneous sounds).
@export var pool_size: int = 16
## Audio bus for all players (create an "SFX" bus in the Audio panel if you like).
@export var bus: StringName = &"Master"
## Default random pitch range (+/-). 0.0 = off.
@export var default_pitch_jitter: float = 0.0
## Prefer OGG over WAV when both exist under the same name.
@export var prefer_ogg: bool = true

var _streams: Dictionary = {}  # name -> AudioStream
var _paths: Dictionary = {}  # name -> resource path
var _pool: Array[AudioStreamPlayer] = []
var _next: int = 0
var _rng := RandomNumberGenerator.new()
var _last_random: Dictionary = {}  # prefix -> last name played by play_random()


func _ready() -> void:
	_rng.randomize()
	_build_pool()
	rescan()


func _build_pool() -> void:
	for p in _pool:
		p.queue_free()
	_pool.clear()
	for i in range(max(pool_size, 1)):
		var p := AudioStreamPlayer.new()
		p.bus = bus
		add_child(p)
		_pool.append(p)
	_next = 0


## Change the scan folder (res://, user:// or absolute path) and rescan.
func set_root(path: String) -> void:
	sfx_root = path if path.ends_with("/") else path + "/"
	rescan()


## Re-scan sfx_root. Returns the number of sounds found.
func rescan() -> int:
	_streams.clear()
	_paths.clear()
	_scan_dir(sfx_root)
	return _paths.size()


func _scan_dir(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_warning("FriedSpin SFX: folder not found: %s" % dir_path)
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if dir.current_is_dir():
			if not entry.begins_with("."):
				_scan_dir(dir_path.path_join(entry))
		else:
			# Exported builds list "x.ogg.import" / "x.ogg.remap" instead of "x.ogg".
			var file := entry.trim_suffix(".import").trim_suffix(".remap")
			var ext := file.get_extension().to_lower()
			if ext == "ogg" or ext == "wav":
				var key := file.get_basename()
				var full := dir_path.path_join(file)
				if not _paths.has(key) or (prefer_ogg and ext == "ogg"):
					_paths[key] = full
		entry = dir.get_next()
	dir.list_dir_end()


func _get_stream(sound_name: String) -> AudioStream:
	if _streams.has(sound_name):
		return _streams[sound_name]
	if not _paths.has(sound_name):
		return null
	var path: String = _paths[sound_name]
	var stream: AudioStream = null
	if path.begins_with("res://"):
		stream = load(path) as AudioStream
	elif path.get_extension().to_lower() == "ogg":
		# Runtime loading from user:// or disk (Godot 4.2+).
		stream = AudioStreamOggVorbis.load_from_file(path)
	else:
		push_warning("FriedSpin SFX: runtime WAV loading needs res:// import, use OGG: %s" % path)
	if stream != null:
		_streams[sound_name] = stream
	return stream


## Play a sound by file name without extension. Returns the player used (or null).
func play(
	sound_name: String, volume_db: float = 0.0, pitch_jitter: float = -1.0
) -> AudioStreamPlayer:
	var stream := _get_stream(sound_name)
	if stream == null:
		push_warning("FriedSpin SFX: unknown sound '%s'" % sound_name)
		return null
	var jitter := default_pitch_jitter if pitch_jitter < 0.0 else pitch_jitter
	var p := _take_player()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = 1.0 + (_rng.randf_range(-jitter, jitter) if jitter > 0.0 else 0.0)
	p.play()
	return p


## Play a random sound whose name starts with prefix, e.g. "footsteps_grass".
## Never picks the same sound twice in a row when there is a choice.
func play_random(
	prefix: String, volume_db: float = 0.0, pitch_jitter: float = -1.0
) -> AudioStreamPlayer:
	var matches := list(prefix)
	if matches.is_empty():
		push_warning("FriedSpin SFX: no sound starts with '%s'" % prefix)
		return null
	var index := _rng.randi_range(0, matches.size() - 1)
	if matches.size() > 1 and matches[index] == _last_random.get(prefix, ""):
		index = (index + _rng.randi_range(1, matches.size() - 1)) % matches.size()
	_last_random[prefix] = matches[index]
	return play(matches[index], volume_db, pitch_jitter)


## All sound names (optionally filtered by prefix), sorted.
func list(prefix: String = "") -> PackedStringArray:
	var out := PackedStringArray()
	for k in _paths.keys():
		if prefix == "" or String(k).begins_with(prefix):
			out.append(k)
	out.sort()
	return out


func has_sound(sound_name: String) -> bool:
	return _paths.has(sound_name)


func stop_all() -> void:
	for p in _pool:
		p.stop()


func _take_player() -> AudioStreamPlayer:
	# Prefer a free player; otherwise steal round-robin.
	for i in range(_pool.size()):
		var idx := (_next + i) % _pool.size()
		if not _pool[idx].playing:
			_next = (idx + 1) % _pool.size()
			return _pool[idx]
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	return p
