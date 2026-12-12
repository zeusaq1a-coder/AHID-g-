class_name Boss3D
extends Enemy3D
## Realm 1 guardian: NIOBE, THE WEEPING TITAN.
## Rings of tears + a telegraphed ground slam (dodge it!). Enrages under 50% HP.

var _ring_t := 2.5
var _slam_t := 0.0
var _slam_cd := 3.0
var _phase2 := false


func _init() -> void:
	model_path = "res://models/niobe.glb"
	height = 5.5
	hit_radius = 1.6
	hp = 600.0
	max_hp = 600.0
	speed = 2.4
	dmg = 25.0


func _physics_process(delta: float) -> void:
	if player == null or player.hp <= 0.0:
		return
	var s := _slow()
	var to := player.global_position - global_position
	to.y = 0.0
	var d := to.length()
	var dirv := to.normalized() if d > 0.01 else Vector3.BACK
	var v := Vector3.ZERO
	if not _phase2 and hp < max_hp * 0.5:
		_phase2 = true
		speed = 3.4
	if _slam_t > 0.0:
		_slam_t -= delta * s
		_vis.scale = Vector3.ONE * (1.0 + 0.05 * sin(_slam_t * 30.0))
		if _slam_t <= 0.0:
			_vis.scale = Vector3.ONE
			if player.global_position.distance_to(global_position) < 7.5:
				player.take_damage(dmg, global_position)
			_shockwave()
	else:
		if d > 6.0:
			v = dirv * speed * s
		_slam_cd -= delta * s
		if d < 7.0 and _slam_cd <= 0.0:
			_slam_t = 1.0
			_slam_cd = 3.5 if _phase2 else 5.0
		_ring_t -= delta * s
		if _ring_t <= 0.0:
			_fire_ring(18 if _phase2 else 12)
			_ring_t = 2.2 if _phase2 else 3.2
	velocity.x = v.x + _kb.x * 0.3
	velocity.z = v.z + _kb.z * 0.3
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= 22.0 * delta
	_kb = _kb.move_toward(Vector3.ZERO, 25.0 * delta)
	move_and_slide()
	_vis.rotation.y = lerp_angle(_vis.rotation.y, atan2(dirv.x, dirv.z), 1.0 - exp(-4.0 * delta))
	Visual.play(_vis, "walk" if v.length() > 0.1 else "idle")


func _fire_ring(n: int) -> void:
	var base := randf() * TAU
	for i in n:
		var p := Projectile3D.new()
		p.player = player
		var dir := Vector3(sin(base + TAU * float(i) / float(n)), 0.0, cos(base + TAU * float(i) / float(n)))
		p.velocity = dir * 9.0
		get_parent().add_child(p)
		p.global_position = global_position + Vector3.UP * 1.3 + dir * 2.0


func _shockwave() -> void:
	var m := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.2
	t.outer_radius = 0.5
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.8, 1.0)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.emission_enabled = true
	mat.emission = Color(0.4, 0.8, 1.0)
	mat.emission_energy_multiplier = 4.0
	t.material = mat
	m.mesh = t
	get_parent().add_child(m)
	m.global_position = global_position + Vector3.UP * 0.2
	var tw := m.create_tween()
	tw.tween_property(m, "scale", Vector3(16.0, 1.0, 16.0), 0.35)
	tw.tween_callback(m.queue_free)
