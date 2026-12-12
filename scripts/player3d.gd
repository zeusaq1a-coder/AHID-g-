class_name Player3D
extends CharacterBody3D
## Kaelos, The Crownless.
## Moves: run, double jump, wall-run (hold Space on a wall), wall-jump, dodge roll,
## 3-hit light combo, heavy strike, lock-on, Oblivion mode.

signal died
signal hurt
signal hp_changed(value: float, max_value: float)
signal ash_changed(value: float, max_value: float)
signal hit_landed(pos: Vector3, heavy: bool)

const MODEL_PATH := "res://models/kaelos.glb"
const HEIGHT := 1.85
const SPEED := 6.5
const JUMP_V := 8.5
const GRAV := 22.0
const DODGE_SPEED := 13.0
const DODGE_TIME := 0.38
const ASH_MAX := 100.0
const OBLIVION_TIME := 6.0

var rig: CameraRig
var locked := false
var max_hp := 120.0
var hp := 120.0
var ash := 0.0
var kills := 0
var oblivion := false
var lock_target: Node3D = null
var facing := Vector3.BACK

var _vis: Node3D
var _aura: OmniLight3D
var _jumps_left := 2
var _dodge_t := 0.0
var _dodge_dir := Vector3.BACK
var _atk_lock := 0.0
var _combo := 0
var _combo_t := 0.0
var _wall_t := 0.0
var _invuln := 0.0
var _oblivion_t := 0.0
var _buf_light := 0.0
var _buf_heavy := 0.0
var _buf_jump := 0.0
var _buf_dodge := 0.0
var _horns := false


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = HEIGHT
	cs.shape = cap
	cs.position.y = HEIGHT * 0.5
	add_child(cs)
	_vis = Visual.build(MODEL_PATH, HEIGHT, Color(0.05, 0.05, 0.07), Color(3.0, 1.3, 0.3))
	add_child(_vis)
	_aura = OmniLight3D.new()
	_aura.light_color = Color(1.0, 0.45, 0.1)
	_aura.light_energy = 0.8
	_aura.omni_range = 7.0
	_aura.position.y = 1.2
	add_child(_aura)
	add_to_group("player")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match (event as InputEventKey).physical_keycode:
			KEY_SPACE: _buf_jump = 0.15
			KEY_SHIFT: _buf_dodge = 0.15
			KEY_Q: _toggle_lock()
			KEY_E: try_oblivion()
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		match (event as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT: _buf_light = 0.25
			MOUSE_BUTTON_RIGHT: _buf_heavy = 0.25
	elif event is InputEventJoypadButton and event.pressed:
		match (event as InputEventJoypadButton).button_index:
			JOY_BUTTON_A: _buf_jump = 0.15
			JOY_BUTTON_B: _buf_dodge = 0.15
			JOY_BUTTON_X: _buf_light = 0.25
			JOY_BUTTON_Y: _buf_heavy = 0.25
			JOY_BUTTON_RIGHT_SHOULDER: _toggle_lock()
			JOY_BUTTON_LEFT_SHOULDER: try_oblivion()


func _move_input() -> Vector2:
	var v := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	var j := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if j.length() > 0.2:
		v = j
	return v.limit_length(1.0)


func _physics_process(delta: float) -> void:
	if hp <= 0.0 or rig == null or locked:
		return
	_invuln = maxf(0.0, _invuln - delta)
	_atk_lock = maxf(0.0, _atk_lock - delta)
	_combo_t = maxf(0.0, _combo_t - delta)
	_buf_light = maxf(0.0, _buf_light - delta)
	_buf_heavy = maxf(0.0, _buf_heavy - delta)
	_buf_jump = maxf(0.0, _buf_jump - delta)
	_buf_dodge = maxf(0.0, _buf_dodge - delta)
	if oblivion:
		_oblivion_t -= delta
		if _oblivion_t <= 0.0:
			oblivion = false
	if lock_target != null and not is_instance_valid(lock_target):
		_unlock()

	var in_vec := _move_input()
	var wish := rig.yaw_basis() * Vector3(in_vec.x, 0.0, in_vec.y)
	var on_floor := is_on_floor()
	if on_floor:
		_jumps_left = 2
		_wall_t = 0.0

	# --- actions ---
	if _buf_dodge > 0.0 and _dodge_t <= 0.0:
		_buf_dodge = 0.0
		_dodge_dir = wish.normalized() if wish.length() > 0.1 else facing
		_dodge_t = DODGE_TIME
		_invuln = DODGE_TIME + 0.1
		_atk_lock = 0.0
		facing = _dodge_dir
	if _dodge_t <= 0.0 and _atk_lock <= 0.1:
		if _buf_heavy > 0.0:
			_buf_heavy = 0.0
			_strike(40.0, 3.4, 160.0, 4.0, true, wish)
			_atk_lock = 0.7
		elif _buf_light > 0.0:
			_buf_light = 0.0
			if _combo_t <= 0.0:
				_combo = 0
			_combo = _combo % 3 + 1
			_combo_t = 0.9
			var dmg := 24.0 if _combo == 3 else 12.0
			_strike(dmg, 2.8, 110.0, 5.0 if _combo < 3 else 8.0, false, wish)
			_atk_lock = 0.32 if _combo < 3 else 0.5

	# --- wall-run / jump ---
	var wallrunning := false
	if not on_floor and is_on_wall() and Input.is_physical_key_pressed(KEY_SPACE) and wish.length() > 0.1 \
			and _wall_t < 1.6 and _dodge_t <= 0.0:
		var n := get_wall_normal()
		var along := wish - n * wish.dot(n)
		along.y = 0.0
		if along.length() > 0.25 and wish.dot(n) < 0.3:
			wallrunning = true
			_wall_t += delta
			along = along.normalized()
			velocity.x = along.x * SPEED * 1.25 - n.x * 2.0
			velocity.z = along.z * SPEED * 1.25 - n.z * 2.0
			velocity.y = lerpf(velocity.y, 1.0, 1.0 - exp(-10.0 * delta))
			facing = along
	if _buf_jump > 0.0 and _dodge_t <= 0.0:
		if not on_floor and is_on_wall():
			_buf_jump = 0.0
			var wn := get_wall_normal()
			velocity = wn * 8.0 + Vector3.UP * 9.5
			facing = wn
			_jumps_left = 1
			_wall_t = 0.0
		elif _jumps_left > 0 and _atk_lock <= 0.15:
			_buf_jump = 0.0
			velocity.y = JUMP_V
			_jumps_left -= 1

	# --- horizontal movement ---
	if _dodge_t > 0.0:
		_dodge_t -= delta
		velocity.x = _dodge_dir.x * DODGE_SPEED
		velocity.z = _dodge_dir.z * DODGE_SPEED
	elif wallrunning:
		pass
	elif _atk_lock > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 40.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 40.0 * delta)
	else:
		var air := 1.0 if on_floor else 0.6
		velocity.x = move_toward(velocity.x, wish.x * SPEED, 60.0 * air * delta)
		velocity.z = move_toward(velocity.z, wish.z * SPEED, 60.0 * air * delta)
		if wish.length() > 0.1 and lock_target == null:
			facing = wish.normalized()
	if lock_target != null and _dodge_t <= 0.0 and not wallrunning:
		var d := lock_target.global_position - global_position
		d.y = 0.0
		if d.length() > 0.1:
			facing = d.normalized()
	if not wallrunning:
		velocity.y -= GRAV * delta
	move_and_slide()

	if global_position.y < -30.0:
		global_position = Vector3(0, 2, 0)
		velocity = Vector3.ZERO
		take_damage(15.0, global_position)

	# --- visuals ---
	_vis.rotation.y = lerp_angle(_vis.rotation.y, atan2(facing.x, facing.z), 1.0 - exp(-18.0 * delta))
	var flat := Vector2(velocity.x, velocity.z).length()
	if _atk_lock > 0.0:
		Visual.play(_vis, "attack")
	elif _dodge_t > 0.0:
		Visual.play(_vis, "roll")
	elif wallrunning:
		Visual.play(_vis, "run")
	elif not is_on_floor():
		Visual.play(_vis, "jump")
	elif flat > 0.5:
		Visual.play(_vis, "run")
	else:
		Visual.play(_vis, "idle")
	_aura.light_energy = (3.0 if oblivion else 0.8) + float(kills) * 0.1


func _strike(dmg: float, reach: float, arc_deg: float, lunge: float, heavy: bool, wish: Vector3) -> void:
	var aim := facing
	if lock_target != null and is_instance_valid(lock_target):
		aim = (lock_target.global_position - global_position)
		aim.y = 0.0
		aim = aim.normalized()
	elif wish.length() > 0.1:
		aim = wish.normalized()
	facing = aim
	velocity.x = aim.x * lunge * 1.8
	velocity.z = aim.z * lunge * 1.8
	if oblivion:
		dmg *= 3.0
	_slash_fx(aim, heavy)
	for n in get_tree().get_nodes_in_group("enemies"):
		var en := n as Enemy3D
		if en == null:
			continue
		var to := en.global_position - global_position
		to.y = 0.0
		if to.length() <= reach + en.hit_radius and rad_to_deg(absf(aim.angle_to(to))) <= arc_deg * 0.5:
			en.take_damage(dmg, to.normalized() * (12.0 if heavy else 6.0))
			gain_ash(8.0 if heavy else 4.0)
			hit_landed.emit(en.global_position + Vector3.UP * 1.0, heavy)


func _slash_fx(aim: Vector3, heavy: bool) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(2.8 if heavy else 2.0, 0.05, 0.3)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.5, 0.1)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.45, 0.1)
	mat.emission_energy_multiplier = 4.0
	b.material = mat
	m.mesh = b
	get_parent().add_child(m)
	m.global_position = global_position + Vector3.UP * 1.1 + aim * 1.4
	m.rotation.y = atan2(aim.x, aim.z)
	m.rotation.z = randf_range(-0.7, 0.7)
	var tw := create_tween()
	tw.tween_property(m, "scale", Vector3(1.5, 1.0, 1.5), 0.12)
	tw.tween_callback(m.queue_free)


func _toggle_lock() -> void:
	if lock_target != null:
		_unlock()
		return
	var best: Node3D = null
	var best_d := 28.0
	for n in get_tree().get_nodes_in_group("enemies"):
		var e := n as Node3D
		var d := e.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = e
	if best:
		lock_target = best
		rig.lock_target = best


func _unlock() -> void:
	lock_target = null
	rig.lock_target = null


func gain_ash(amount: float) -> void:
	if oblivion:
		return
	ash = minf(ASH_MAX, ash + amount)
	ash_changed.emit(ash, ASH_MAX)


func try_oblivion() -> void:
	if ash >= ASH_MAX and not oblivion:
		oblivion = true
		_oblivion_t = OBLIVION_TIME
		ash = 0.0
		ash_changed.emit(ash, ASH_MAX)


func take_damage(amount: float, from_pos: Vector3) -> void:
	if _invuln > 0.0 or hp <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	_invuln = 0.5
	var push := global_position - from_pos
	push.y = 0.0
	velocity += push.normalized() * 6.0
	hp_changed.emit(hp, max_hp)
	hurt.emit()
	gain_ash(amount * 0.5)
	if hp <= 0.0:
		_vis.rotation.x = -PI / 2.0
		died.emit()


func on_kill() -> void:
	kills += 1
	if kills >= 3 and not _horns:
		_horns = true
		_add_horns()


func _add_horns() -> void:
	for sx in [-1.0, 1.0]:
		var h := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.06
		cm.height = 0.4
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.2, 0.05, 0.3)
		mat.emission_enabled = true
		mat.emission = Color(0.6, 0.1, 1.0)
		mat.emission_energy_multiplier = 2.0
		cm.material = mat
		h.mesh = cm
		h.position = Vector3(sx * 0.18, HEIGHT + 0.1, 0.0)
		h.rotation.z = -sx * 0.4
		_vis.add_child(h)
