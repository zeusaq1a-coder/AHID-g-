extends Node3D
## Vertical slice: the ruins of Aetheron. Explore, parkour, fight the wretches, then Niobe.

const WAVE_KILLS := 8

var player: Player3D
var rig: CameraRig
var hud: Hud3D
var _boss: Boss3D
var _boss_spawned := false
var _ended := false
var _end_t := 0.0
var _spawn_t := 2.0
var _hitstop := false
var _intro_on := false
var _intro_tw: Tween
var _cine_cam: Camera3D
var _win_started := false
var _ca := Vector3.ZERO
var _cb := Vector3.ZERO
var _cc := Vector3.ZERO


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_build_environment()
	_build_world()

	player = Player3D.new()
	player.position = Vector3(0, 0.5, 0)
	add_child(player)
	rig = CameraRig.new()
	rig.target = player
	player.rig = rig
	add_child(rig)
	rig.global_position = player.global_position + Vector3(0, 1.5, 0)

	hud = Hud3D.new()
	add_child(hud)
	player.hp_changed.connect(hud.set_hp)
	player.ash_changed.connect(hud.set_ash)
	player.died.connect(_on_player_died)
	player.hurt.connect(func(): rig.shake = maxf(rig.shake, 1.2))
	player.hit_landed.connect(_on_hit_landed)

	hud.set_kills(0)
	hud.set_objective("THE RUINS OF AETHERON - burn %d wretches to draw out Niobe" % WAVE_KILLS)
	_start_intro()


func _start_intro() -> void:
	_intro_on = true
	player.locked = true
	hud.set_letterbox(true)
	hud.show_banner("ASHES OF THE CROWN", 6.0)
	_cine_cam = Camera3D.new()
	_cine_cam.fov = 60.0
	add_child(_cine_cam)
	_ca = Vector3(45, 48, -175)
	_cb = Vector3(-14, 16, -42)
	_cc = player.global_position + Vector3(0, 2.8, 5.3)
	_cine_cam.global_position = _ca
	_cine_cam.look_at(Vector3(0, 10, -80))
	_cine_cam.make_current()
	_intro_tw = create_tween()
	_intro_tw.tween_method(_cine_leg1, 0.0, 1.0, 5.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_intro_tw.tween_method(_cine_leg2, 0.0, 1.0, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_intro_tw.tween_callback(_finish_intro)


func _cine_leg1(t: float) -> void:
	_cine_cam.global_position = _ca.lerp(_cb, t)
	_cine_cam.look_at(Vector3(0, 8, -80).lerp(player.global_position + Vector3(0, 1.5, 0), t))


func _cine_leg2(t: float) -> void:
	_cine_cam.global_position = _cb.lerp(_cc, t)
	_cine_cam.look_at(player.global_position + Vector3(0, 1.5, 0))


func _finish_intro() -> void:
	if not _intro_on:
		return
	_intro_on = false
	if _intro_tw:
		_intro_tw.kill()
	rig.cam.make_current()
	_cine_cam.queue_free()
	hud.set_letterbox(false)
	hud.show_banner("THE RUINS OF AETHERON", 3.0)
	player.locked = false
	for i in 3:
		_spawn_wretch()


func _input(event: InputEvent) -> void:
	if _intro_on and ((event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed)):
		_finish_intro()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).physical_keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not _ended:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _ended and _end_t > 1.5:
		if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
			Engine.time_scale = 1.0
			get_tree().reload_current_scene()


func _physics_process(delta: float) -> void:
	# lock-on marker
	var shown := false
	if player.lock_target != null and is_instance_valid(player.lock_target):
		var wp := player.lock_target.global_position + Vector3.UP * 1.2
		if not rig.cam.is_position_behind(wp):
			hud.show_lock(rig.cam.unproject_position(wp), true)
			shown = true
	if not shown:
		hud.show_lock(Vector2.ZERO, false)
	if _ended:
		_end_t += delta
		return
	if _boss_spawned or _intro_on:
		return
	_spawn_t -= delta
	if _spawn_t <= 0.0 and get_tree().get_nodes_in_group("enemies").size() < 5:
		_spawn_wretch()
		_spawn_t = 3.0


func _spawn_wretch() -> void:
	var e := Enemy3D.new()
	var ang := randf() * TAU
	var p := player.global_position + Vector3(sin(ang), 0.0, cos(ang)) * randf_range(18.0, 28.0)
	p.x = clampf(p.x, -170.0, 170.0)
	p.z = clampf(p.z, -170.0, 170.0)
	p.y = 0.2
	e.player = player
	e.died.connect(_on_enemy_died)
	add_child(e)
	e.global_position = p


func _on_enemy_died(e: Node3D) -> void:
	if e is Boss3D:
		_win()
		return
	player.on_kill()
	hud.set_kills(player.kills)
	if player.kills >= WAVE_KILLS and not _boss_spawned:
		_spawn_boss()


func _spawn_boss() -> void:
	_boss_spawned = true
	_boss = Boss3D.new()
	_boss.player = player
	_boss.died.connect(_on_enemy_died)
	add_child(_boss)
	_boss.global_position = player.global_position + Vector3(0, 0.2, -30)
	hud.set_objective("NIOBE, THE WEEPING TITAN - she guards the children")
	hud.show_banner("NIOBE\nTHE WEEPING TITAN", 3.5)
	hud.set_letterbox(true)
	get_tree().create_timer(3.0).timeout.connect(_boss_intro_end)


func _boss_intro_end() -> void:
	hud.set_letterbox(false)


func _win() -> void:
	if _win_started:
		return
	_win_started = true
	Engine.time_scale = 0.2
	hud.set_letterbox(true)
	await get_tree().create_timer(1.6, true, false, true).timeout
	Engine.time_scale = 1.0
	_end("She was protecting the innocent.\nYou killed her anyway.\n\nHer last tears turn to blood.\n\n[ Slice complete - click to restart ]")


func _on_player_died() -> void:
	_end("THE ABYSS TAKES YOU AGAIN\n\n[ click to try again ]")


func _end(text: String) -> void:
	_ended = true
	hud.show_message(text)
	for group in ["enemies", "projectiles"]:
		for n in get_tree().get_nodes_in_group(group):
			n.set_physics_process(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_hit_landed(pos: Vector3, heavy: bool) -> void:
	rig.shake = maxf(rig.shake, 1.0 if heavy else 0.4)
	_burst(pos, 26 if heavy else 14)
	_do_hitstop(0.07 if heavy else 0.04)


func _do_hitstop(secs: float) -> void:
	if _hitstop or player.oblivion:
		return
	_hitstop = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(secs, true, false, true).timeout
	Engine.time_scale = 1.0
	_hitstop = false


func _burst(pos: Vector3, n: int) -> void:
	var p := CPUParticles3D.new()
	p.emitting = true
	p.one_shot = true
	p.amount = n
	p.lifetime = 0.6
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.gravity = Vector3(0, -6, 0)
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 9.0
	var sm := SphereMesh.new()
	sm.radius = 0.06
	sm.height = 0.12
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.5, 0.1)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.45, 0.1)
	mat.emission_energy_multiplier = 5.0
	sm.material = mat
	p.mesh = sm
	add_child(p)
	p.global_position = pos
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)


# ---------------------------------------------------------------- world

func _build_environment() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.22, 0.18, 0.5) if Style.ANIME else Color(0.06, 0.06, 0.14)
	sm.sky_horizon_color = Color(1.0, 0.55, 0.42) if Style.ANIME else Color(0.55, 0.3, 0.24)
	sm.ground_horizon_color = Color(0.7, 0.35, 0.3)
	sm.ground_bottom_color = Color(0.15, 0.08, 0.15)
	sky.sky_material = sm
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9 if Style.ANIME else 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.fog_enabled = true
	env.fog_light_color = Color(0.85, 0.5, 0.5)
	env.fog_density = 0.004
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.3 if Style.ANIME else 0.95
	env.adjustment_contrast = 1.06 if Style.ANIME else 1.12
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	var ca := CameraAttributesPractical.new()
	ca.dof_blur_far_enabled = true
	ca.dof_blur_far_distance = 70.0
	ca.dof_blur_far_transition = 50.0
	ca.dof_blur_amount = 0.05
	we.camera_attributes = ca
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -40, 0)
	sun.light_color = Color(1.0, 0.78, 0.6)
	sun.light_energy = 1.5 if Style.ANIME else 1.2
	sun.shadow_enabled = true
	add_child(sun)


func _block(pos: Vector3, size: Vector3, col: Color, rot_y: float = 0.0) -> void:
	var b := StaticBody3D.new()
	b.position = pos
	b.rotation.y = rot_y
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.95
	if Style.ANIME:
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		mat.specular_mode = BaseMaterial3D.SPECULAR_TOON
	bm.material = mat
	mi.mesh = bm
	b.add_child(mi)
	add_child(b)


func _pillar(pos: Vector3, h: float, col: Color) -> void:
	var b := StaticBody3D.new()
	b.position = pos + Vector3(0, h * 0.5, 0)
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 1.2
	sh.height = h
	cs.shape = sh
	b.add_child(cs)
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.2
	cm.bottom_radius = 1.2
	cm.height = h
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.9
	if Style.ANIME:
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		mat.specular_mode = BaseMaterial3D.SPECULAR_TOON
	cm.material = mat
	mi.mesh = cm
	b.add_child(mi)
	add_child(b)


func _brazier(pos: Vector3) -> void:
	_block(pos + Vector3(0, 0.6, 0), Vector3(0.8, 1.2, 0.8), Color(0.12, 0.1, 0.1))
	var l := OmniLight3D.new()
	l.position = pos + Vector3(0, 1.6, 0)
	l.light_color = Color(1.0, 0.5, 0.15)
	l.light_energy = 2.5
	l.omni_range = 14.0
	add_child(l)
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.3
	s.height = 0.6
	var mat := StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.5, 0.1)
	mat.emission_energy_multiplier = 5.0
	s.material = mat
	m.mesh = s
	m.position = pos + Vector3(0, 1.5, 0)
	add_child(m)


func _build_world() -> void:
	var stone := Color(0.62, 0.5, 0.52) if Style.ANIME else Color(0.3, 0.27, 0.28)
	var dark := Color(0.38, 0.3, 0.36) if Style.ANIME else Color(0.13, 0.11, 0.13)
	_block(Vector3(0, -0.5, 0), Vector3(400, 1, 400), dark)
	# boundary walls
	for p in [Vector3(0, 15, -200), Vector3(0, 15, 200)]:
		_block(p, Vector3(400, 30, 2), stone)
	for p in [Vector3(-200, 15, 0), Vector3(200, 15, 0)]:
		_block(p, Vector3(2, 30, 400), stone)
	# the Citadel of Aetheron (stepped)
	for i in 4:
		var w := 44.0 - 8.0 * i
		_block(Vector3(0, 0.75 + 1.5 * i, -80), Vector3(w, 1.5, w), stone.lightened(0.04 * i))
	for i in 3:  # entrance stairs
		_block(Vector3(0, (0.5 + 0.5 * i) * 0.5, -54.0 - 1.0 * i), Vector3(10, 0.5 + 0.5 * i, 2), stone)
	# Gate of Aetheron near spawn
	_block(Vector3(-6, 5, -14), Vector3(2.5, 10, 2.5), stone)
	_block(Vector3(6, 5, -14), Vector3(2.5, 10, 2.5), stone)
	_block(Vector3(0, 10.5, -14), Vector3(16, 2, 3), stone)
	# wall-run corridor
	_block(Vector3(-14, 5, -40), Vector3(1.5, 10, 36), stone)
	_block(Vector3(-26, 5, -40), Vector3(1.5, 10, 36), stone)
	# parkour course: rising platforms
	for i in 12:
		var a := float(i)
		_block(Vector3(24 + a * 5.2, 1.0 + a * 1.1, -20 + sin(a * 0.8) * 8.0), Vector3(4, 0.6, 4), stone.lightened(0.03))
	_block(Vector3(24 + 12 * 5.2 + 4, 13.0, -20), Vector3(12, 1, 12), stone)
	# pillars ring
	for i in 14:
		var ang := TAU * float(i) / 14.0
		_pillar(Vector3(cos(ang) * 32.0, 0, sin(ang) * 32.0), 9.0 if i % 3 else 5.0, stone)
	# rubble
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 40:
		var pos := Vector3(rng.randf_range(-150, 150), 0.0, rng.randf_range(-150, 150))
		if pos.length() < 8.0:
			continue
		var sz := Vector3(rng.randf_range(1.5, 6.0), rng.randf_range(1.0, 5.0), rng.randf_range(1.5, 6.0))
		_block(pos + Vector3(0, sz.y * 0.5, 0), sz, dark.lightened(0.05), rng.randf_range(0.0, PI))
	# braziers (light + glow)
	for p in [Vector3(-9, 0, -8), Vector3(9, 0, -8), Vector3(0, 0, 14), Vector3(-30, 0, 10), Vector3(30, 0, 10), Vector3(0, 0, -50)]:
		_brazier(p)
