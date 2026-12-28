extends Node
## godot --headless --path . res://tests/run.tscn
## Exit code 0 when every check passes.

var _failed := 0
var _count := 0


func _ready() -> void:
	var names := SFX.list()
	_check(names.size() > 0, "the scan finds sounds")
	var sorted := names.duplicate()
	sorted.sort()
	_check(names == sorted, "list() is sorted")
	_check(SFX.has_sound(names[0]), "has_sound() knows a listed name")
	_check(not SFX.has_sound("does_not_exist"), "has_sound() rejects an unknown name")

	var broken := PackedStringArray()
	for sound in names:
		var player := SFX.play(sound)
		if player == null or player.stream == null or player.stream.get_length() <= 0.0:
			broken.append(sound)
	_check(broken.is_empty(), "every sound loads %s" % [broken])

	SFX.stop_all()
	var used := {}
	for i in SFX.pool_size + 5:
		used[SFX.play(names[i % names.size()])] = true
	_check(used.size() == SFX.pool_size, "the pool never grows beyond pool_size")

	var quiet := SFX.play(names[0], -12.0)
	_check(is_equal_approx(quiet.volume_db, -12.0), "volume_db is applied")
	_check(is_equal_approx(quiet.pitch_scale, 1.0), "no pitch change by default")
	var in_range := true
	for i in 100:
		in_range = in_range and absf(SFX.play(names[0], 0.0, 0.1).pitch_scale - 1.0) <= 0.1001
	_check(in_range, "pitch variation stays in range")

	var prefix := names[0].get_slice("_", 0) + "_"
	var last := ""
	var repeats := 0
	var wrong := 0
	for i in 60:
		var played := SFX.play_random(prefix).stream.resource_path.get_file().get_basename()
		repeats += int(played == last)
		wrong += int(not played.begins_with(prefix))
		last = played
	_check(wrong == 0, "play_random() respects the prefix")
	_check(repeats == 0, "play_random() never plays the same sound twice in a row")

	SFX.stop_all()
	# Let the audio server release the stopped sounds before the program ends.
	await get_tree().create_timer(0.5).timeout
	print("%d checks, %d failed" % [_count, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(passed: bool, what: String) -> void:
	_count += 1
	if not passed:
		_failed += 1
	print("%s  %s" % ["ok  " if passed else "FAIL", what])
