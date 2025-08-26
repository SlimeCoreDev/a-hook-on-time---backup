extends CharacterBody3D


var speed = 15.0
var jump_velocity = 4.5
var max_health = 100.0
var current_health = 100.0

var acceleration = 5.0
var deceleration = 4.0
var neck_degree_limit = 90
var current_environment = "ground"
var attack_cooldown = 0.5
var is_attacking = false
var dead = false


const camera_sensitivity = 0.005
@onready var neck := $Neck
@onready var camera := $Neck/Camera3D
@onready var current_weapon = $Neck/Camera3D/Katana
@onready var attack_cooldown_timer = $"Attack Cooldown Timer"
@export var grapple_hook : Node3D
@export var world_node : Node3D
@export var ui_node : CanvasLayer

func _ready() -> void:
	if ui_node:
		ui_node.set_up_health_bar(max_health,current_health)
	attack_cooldown_timer.set_wait_time(attack_cooldown)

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
	if Input.is_action_just_pressed("primary_attack") and not is_attacking:
		current_weapon.play_animation("Attack")
		is_attacking = true
		attack_cooldown_timer.start()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	get_input(delta)

	# Handle jump.
		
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

func get_ui_node():
	return ui_node

func get_input(delta):
	# Handle jump.
	if not is_on_floor():
		change_environment("air")
		velocity += get_gravity() * delta
	else:
		change_environment("ground")
	if Input.is_action_just_pressed("player_jump"):
		if is_on_floor():
			velocity.y += jump_velocity
			$"Jump Sound".play()
		elif grapple_hook:
			if grapple_hook.launched:
				velocity.y += jump_velocity
				grapple_hook.retract()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = (neck.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if dead:
		direction = Vector3.ZERO
	if direction:
		velocity.x = lerpf(velocity.x, direction.x * speed, acceleration * delta)
		velocity.z = lerpf(velocity.z, direction.z * speed, acceleration * delta)
	else:
		velocity.x = lerpf(velocity.x, direction.x * speed, deceleration * delta)
		velocity.z = lerpf(velocity.z, direction.z * speed, deceleration * delta)
	play_walking_sound(direction)

func get_hit(stagger):
	#print("got hit")
	velocity += stagger
	current_health -= 15
	if ui_node:
		ui_node.update_health_bar(current_health)
		ui_node.flash_hurt_screen()
	if current_health <= 0:
		die()

func heal():
	current_health += 40
	if current_health > max_health:
		current_health = max_health
	if ui_node:
		ui_node.update_health_bar(current_health)
		ui_node.flash_heal_screen()
	$"Heal Sound".play()

func die():
	if not dead:
		camera.rotate_z(deg_to_rad(45))
	dead = true
	await get_tree().create_timer(2).timeout
	get_tree().reload_current_scene()

func play_walking_sound(dir):
	if not $AudioStreamPlayer3D.is_playing():
		$AudioStreamPlayer3D.play()
	if not is_on_floor() or not dir:
		$AudioStreamPlayer3D.stop()
		

func _on_attack_cooldown_timer_timeout() -> void:
	is_attacking = false
