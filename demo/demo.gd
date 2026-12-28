extends Control
## Sound board: one button per sound, grouped by the folder it lives in.

var _volume := 0.0
var _jitter := 0.0
var _status: Label


func _ready() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	column.add_child(_build_controls())

	_status = Label.new()
	_status.text = "%d sounds found. Click one to play it." % SFX.list().size()
	column.add_child(_status)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)

	var groups := VBoxContainer.new()
	groups.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(groups)
	for prefix in _prefixes():
		groups.add_child(_build_group(prefix))


func _prefixes() -> PackedStringArray:
	var found := PackedStringArray()
	for sound in SFX.list():
		var prefix := sound.get_slice("_", 0)
		if not found.has(prefix):
			found.append(prefix)
	return found


func _build_controls() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(_slider("Volume (dB)", -30.0, 6.0, 0.0, func(v: float) -> void: _volume = v))
	row.add_child(_slider("Pitch variation", 0.0, 0.3, 0.0, func(v: float) -> void: _jitter = v))
	var stop := Button.new()
	stop.text = "Stop all"
	stop.pressed.connect(SFX.stop_all)
	row.add_child(stop)
	return row


func _slider(text: String, low: float, high: float, start: float, changed: Callable) -> Control:
	var box := HBoxContainer.new()
	var label := Label.new()
	label.text = text
	box.add_child(label)
	var slider := HSlider.new()
	slider.custom_minimum_size = Vector2(180, 24)
	slider.min_value = low
	slider.max_value = high
	slider.step = 0.01
	slider.value = start
	slider.value_changed.connect(changed)
	box.add_child(slider)
	return box


func _build_group(prefix: String) -> Control:
	var row := HFlowContainer.new()
	var any := Button.new()
	any.text = "%s: random" % prefix
	any.custom_minimum_size.x = 170
	any.pressed.connect(func() -> void: _show(SFX.play_random(prefix + "_", _volume, _jitter)))
	row.add_child(any)
	for sound in SFX.list(prefix + "_"):
		var button := Button.new()
		button.text = sound.trim_prefix(prefix + "_")
		button.flat = true
		button.pressed.connect(func() -> void: _show(SFX.play(sound, _volume, _jitter)))
		row.add_child(button)
	return row


func _show(player: AudioStreamPlayer) -> void:
	if player != null:
		_status.text = 'SFX.play("%s")' % player.stream.resource_path.get_file().get_basename()
