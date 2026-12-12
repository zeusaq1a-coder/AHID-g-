class_name Enemy3D
extends CharacterBody3D
## Ash wretch: chases, telegraphs a swing (red pulse), then hits if you are still close. Dodge it!

signal died(enemy: Node3D)

var model_path := "res://models/wretch.glb"
var height := 1.8
var hp := 50.0
var max_hp := 50.0
var speed := 3.6
var hit_radius := 0.6
var dmg := 10.0
var attack_range := 2.2
var player: Player3D

var _vis: Node3D
var _kb := Vector3.ZERO
var _wind := 0.0
var _cd := 1.0
var _flash := 0.0


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 2
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = hit_radius
	cap.height = height
	cs.shape = cap
	cs.position.y = height * 0.5
	add_child(cs)
	_vis = Visual.build(model_path, height, Color(0.04, 0.03, 0.05), Color(3.0, 0.25, 0.25))
	add_child(_vis)


func _slow() -> float:
	return 0.35 if (player and player.oblivion) else 1.0


func _physics_process(delta: float) -> void:
	if player == null or player.hp <= 0.0:
		return
	var s := _slow()
	var to := player.global_position - global_position
	to.y = 0.0
	var d := to.length()
	var dirv := to.normalized() if d > 0.01 else Vector3.BACK
	var v := Vector3.ZERO
	if _wind > 0.0:
		_wind -= delta * s
		_vis.scale = Vector3.ONE * (1.0 + 0.12 * sin(_wind * 40.0))
		if _wind <= 0.0:
			_vis.scale = Vector3.ONE
			_do_attack()
	else:
		if d > attack_range - 0.3 and d < 45.0:
			v = dirv * speed * s
		_cd -= delta * s
		if d <= attack_range and _cd <= 0.0:
			_wind = 0.55
			_cd = 1.6
	velocity.x = v.x + _kb.x
	velocity.z = v.z + _kb.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= 22.0 * delta
	_kb = _kb.move_toward(Vector3.ZERO, 25.0 * delta)
	move_and_slide()
	_vis.rotation.y = lerp_angle(_vis.rotation.y, atan2(dirv.x, dirv.z), 1.0 - exp(-10.0 * delta))
	Visual.play(_vis, "run" if v.length() > 0.1 else "idle")


func _do_attack() -> void:
	var to := player.global_position - global_position
	to.y = 0.0
	if to.length() <= attack_range + 0.6:
		player.take_damage(dmg, global_position)


func take_damage(amount: float, knockback: Vector3) -> void:
	hp -= amount
	_kb = knockback
	_flash = 0.1
	if hp <= 0.0:
		died.emit(self)
		queue_free()
