extends CharacterBody3D


var speed = 15.0
var jump_velocity = 9

var acceleration = 5.0
var deceleration = 4.0
var neck_degree_limit = 90
var current_environment = "ground"

const camera_sensitivity = 0.005
@onready var neck := $Neck
@onready var camera := $Neck/Camera3D
#@onready var current_weapon = $Neck/Camera3D/Katana
@export var grapple_hook : Node3D
@export var world_node : Node3D

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	elif event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			neck.rotate_y(-event.relative.x * camera_sensitivity)
			camera.rotate_x(-event.relative.y * camera_sensitivity)
			camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-neck_degree_limit), deg_to_rad(neck_degree_limit))

func _process(_delta: float) -> void:
	pass
	#if Input.is_action_pressed("primary_attack"):
	#	current_weapon.play_animation("Attack")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		change_environment("air")
		velocity += get_gravity() * delta
	else:
		change_environment("ground")

	# Handle jump.
	if Input.is_action_just_pressed("player_jump"):
		if is_on_floor():
			velocity.y += jump_velocity
		elif grapple_hook:
			if grapple_hook.launched:
				velocity.y += jump_velocity
				grapple_hook.retract()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = (neck.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = lerpf(velocity.x, direction.x * speed, acceleration * delta)
		velocity.z = lerpf(velocity.z, direction.z * speed, acceleration * delta)
	else:
		velocity.x = lerpf(velocity.x, direction.x * speed, deceleration * delta)
		velocity.z = lerpf(velocity.z, direction.z * speed, deceleration * delta)
		
	move_and_slide()

func change_environment(new_environment):
	if new_environment == current_environment:
		return
	#print("Changing environment: " + new_environment)
	if new_environment == "ground":
		speed = 15
		acceleration = 5.0
		deceleration = 4.5
	elif new_environment == "air":
		speed = 5
		acceleration = 1.0
		deceleration = 0.25
	else:
		print("Unidentified environment: " + new_environment)
	current_environment = new_environment

func get_world_node():
	return world_node
