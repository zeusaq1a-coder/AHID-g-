class_name Hud3D
extends CanvasLayer

const BAR_W := 380.0

var _hp_fill: ColorRect
var _ash_fill: ColorRect
var _kills: Label
var _obj: Label
var _msg: Label
var _lock: Label
var _hint: Label
var _banner_t := 0.0
var _bar_h := 0.0
var _top: ColorRect
var _bot: ColorRect


func _ready() -> void:
	var vig := ColorRect.new()
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = "shader_type canvas_item;\nvoid fragment() { float d = distance(UV, vec2(0.5)); COLOR = vec4(0.0, 0.0, 0.0, smoothstep(0.35, 0.9, d) * 0.7); }"
	var mat := ShaderMaterial.new()
	mat.shader = sh
	vig.material = mat
	add_child(vig)

	_rect(Vector2(30, 28), Vector2(BAR_W, 20), Color(0.15, 0.05, 0.05))
	_hp_fill = _rect(Vector2(30, 28), Vector2(BAR_W, 20), Color(0.8, 0.12, 0.12))
	_rect(Vector2(30, 54), Vector2(BAR_W, 10), Color(0.1, 0.07, 0.03))
	_ash_fill = _rect(Vector2(30, 54), Vector2(0, 10), Color(1.0, 0.55, 0.1))
	_kills = _label(Vector2(30, 72), 18)
	_obj = _label(Vector2(30, 100), 16)
	_obj.modulate = Color(1, 1, 1, 0.8)
	_hint = _label(Vector2(30, 0), 16)
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_hint.offset_left = 30.0
	_hint.offset_top = -60.0
	_hint.text = "WASD move | Mouse look | LMB light combo | RMB heavy | Space jump/double | hold Space on wall = wall-run | Shift dodge | Q lock-on | E Oblivion"
	_hint.modulate = Color(1, 1, 1, 0.55)
	_lock = Label.new()
	_lock.text = "[ + ]"
	_lock.add_theme_font_size_override("font_size", 28)
	_lock.modulate = Color(1.0, 0.5, 0.15)
	_lock.visible = false
	_lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lock)
	_msg = Label.new()
	_msg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.add_theme_font_size_override("font_size", 38)
	_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_msg)
	_top = ColorRect.new()
	_top.color = Color.BLACK
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_bot = ColorRect.new()
	_bot.color = Color.BLACK
	_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	add_child(_top)
	add_child(_bot)
	_apply_bars(0.0)


func _process(delta: float) -> void:
	if _banner_t > 0.0:
		_banner_t -= delta
		if _banner_t <= 0.0:
			_msg.text = ""


func set_letterbox(on: bool) -> void:
	var tw := create_tween()
	tw.tween_method(_apply_bars, _bar_h, 110.0 if on else 0.0, 0.6)


func _apply_bars(h: float) -> void:
	_bar_h = h
	_top.offset_top = 0.0
	_top.offset_bottom = h
	_bot.offset_top = -h
	_bot.offset_bottom = 0.0


func set_hp(v: float, m: float) -> void:
	_hp_fill.size.x = BAR_W * clampf(v / m, 0.0, 1.0)


func set_ash(v: float, m: float) -> void:
	_ash_fill.size.x = BAR_W * clampf(v / m, 0.0, 1.0)
	_ash_fill.color = Color(3.0, 1.4, 0.3) if v >= m else Color(1.0, 0.55, 0.1)


func set_kills(n: int) -> void:
	_kills.text = "Wretches burned: %d" % n


func set_objective(t: String) -> void:
	_obj.text = t


func show_banner(t: String, secs: float = 3.0) -> void:
	_msg.text = t
	_banner_t = secs


func show_message(t: String) -> void:
	_msg.text = t
	_banner_t = -1.0


func show_lock(screen_pos: Vector2, on: bool) -> void:
	_lock.visible = on
	if on:
		_lock.position = screen_pos - Vector2(26, 20)


func _rect(pos: Vector2, sz: Vector2, col: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = sz
	r.color = col
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


func _label(pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l
