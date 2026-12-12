class_name Visual
extends RefCounted
## Builds a character visual. If a Meshy/GLB model exists at \`path\` it is loaded, auto-scaled to
## \`height\` and stood on the ground (feet at y=0, facing +Z). Otherwise a glowing placeholder capsule is used.


static func build(path: String, height: float, body: Color, glow: Color) -> Node3D:
	var root := Node3D.new()
	if ResourceLoader.exists(path):
		var scn := load(path) as PackedScene
		if scn:
			var model := scn.instantiate() as Node3D
			if model:
				root.add_child(model)
				var boxes: Array[AABB] = []
				for c in model.get_children():
					_collect(c, Transform3D.IDENTITY, boxes)
				if boxes.size() > 0:
					var box := boxes[0]
					for i in range(1, boxes.size()):
						box = box.merge(boxes[i])
					if box.size.y > 0.001:
						var s := height / box.size.y
						var ctr := box.get_center()
						model.transform = Transform3D(Basis.from_scale(Vector3.ONE * s),
							Vector3(-ctr.x * s, -box.position.y * s, -ctr.z * s))
						if Style.ANIME:
							_stylize(model, 0.025 / s)
				return root
	# ---- placeholder ----
	var r := height * 0.22
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = height
	var mat := StandardMaterial3D.new()
	mat.albedo_color = body
	mat.roughness = 0.6
	if Style.ANIME:
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		mat.specular_mode = BaseMaterial3D.SPECULAR_TOON
		mi.material_overlay = _outline(0.03)
	cm.material = mat
	mi.mesh = cm
	mi.position.y = height * 0.5
	root.add_child(mi)
	for sx in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = r * 0.16
		sm.height = r * 0.32
		var em := StandardMaterial3D.new()
		em.albedo_color = glow
		em.emission_enabled = true
		em.emission = glow
		em.emission_energy_multiplier = 3.0
		sm.material = em
		eye.mesh = sm
		eye.position = Vector3(sx * r * 0.42, height * 0.86, r * 0.88)
		root.add_child(eye)
	return root


## Anime look: ink outline (inverted hull) + toon shading on every mesh of an imported model.
static func _outline(thickness: float) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nrender_mode cull_front, unshaded;\nuniform float thickness = 0.02;\nvoid vertex() { VERTEX += NORMAL * thickness; }\nvoid fragment() { ALBEDO = vec3(0.04, 0.02, 0.06); }"
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("thickness", thickness)
	return m


static func _stylize(model: Node, thickness: float) -> void:
	var ol := _outline(thickness)
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.material_overlay = ol
		for i in mi.get_surface_override_material_count():
			var mat := mi.get_active_material(i)
			if mat is BaseMaterial3D:
				(mat as BaseMaterial3D).diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
				(mat as BaseMaterial3D).specular_mode = BaseMaterial3D.SPECULAR_TOON


static func _collect(n: Node, xf: Transform3D, out: Array[AABB]) -> void:
	var cur := xf
	if n is Node3D:
		cur = xf * (n as Node3D).transform
	if n is MeshInstance3D:
		out.append(cur * (n as MeshInstance3D).get_aabb())
	for c in n.get_children():
		_collect(c, cur, out)


## Plays the first animation whose name contains \`key\` (e.g. "idle", "run", "attack").
static func play(root: Node, key: String) -> void:
	var found := root.find_children("*", "AnimationPlayer", true, false)
	if found.is_empty():
		return
	var ap := found[0] as AnimationPlayer
	for a in ap.get_animation_list():
		if String(a).to_lower().contains(key):
			if ap.current_animation != String(a):
				ap.play(String(a), 0.15)
			return
