class_name Projectile3D
extends Node3D
## A tear of Niobe.

var velocity := Vector3.ZERO
var player: Player3D
var damage := 12.0
var _life := 7.0


func _ready() -> void:
	add_to_group("projectiles")
	var m := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.28
	sm.height = 0.56
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.8, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.4, 0.8, 1.0)
	mat.emission_energy_multiplier = 4.0
	sm.material = mat
	m.mesh = sm
	add_child(m)


func _physics_process(delta: float) -> void:
	var s := 0.35 if (player and player.oblivion) else 1.0
	global_position += velocity * s * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	if player and global_position.distance_to(player.global_position + Vector3.UP) < 1.0:
		player.take_damage(damage, global_position)
		queue_free()
