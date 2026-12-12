class_name CameraRig
extends Node3D
## Third-person camera with lock-on, shake and gamepad look.

var target: Node3D
var lock_target: Node3D = null
var yaw := 0.0
var pitch := -0.25
var shake := 0.0
var cam: Camera3D

const SENS := 0.0028

var _spring: SpringArm3D


func _ready() -> void:
	_spring = SpringArm3D.new()
	_spring.spring_length = 5.5
	_spring.margin = 0.3
	_spring.collision_mask = 1
	add_child(_spring)
	cam = Camera3D.new()
	cam.fov = 72.0
	_spring.add_child(cam)
	cam.make_current()


func yaw_basis() -> Basis:
	return Basis(Vector3.UP, yaw)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mm := event as InputEventMouseMotion
		if lock_target == null:
			yaw -= mm.relative.x * SENS
		pitch = clampf(pitch - mm.relative.y * SENS, -1.2, 0.45)


func _process(delta: float) -> void:
	if target == null:
		return
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if stick.length() > 0.2:
		if lock_target == null:
			yaw -= stick.x * 2.6 * delta
		pitch = clampf(pitch - stick.y * 2.0 * delta, -1.2, 0.45)
	if lock_target != null and is_instance_valid(lock_target):
		var d := lock_target.global_position - target.global_position
		d.y = 0.0
		if d.length() > 0.1:
			yaw = lerp_angle(yaw, atan2(-d.x, -d.z), 1.0 - exp(-8.0 * delta))
		pitch = lerpf(pitch, -0.22, 1.0 - exp(-4.0 * delta))
	global_position = global_position.lerp(target.global_position + Vector3(0, 1.5, 0), 1.0 - exp(-14.0 * delta))
	rotation.y = yaw
	_spring.rotation.x = pitch
	shake = move_toward(shake, 0.0, 2.5 * delta)
	cam.h_offset = randf_range(-1.0, 1.0) * shake * 0.2
	cam.v_offset = randf_range(-1.0, 1.0) * shake * 0.2
