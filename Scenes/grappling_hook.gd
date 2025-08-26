extends Node3D

@onready var ray_cast = $RayCast3D

@export var rope : Node3D
@export var player : CharacterBody3D
@export var rest_length = 2.0
@export var stiffness = 10.0
@export var damping = 1.0
var launched = false
var target : Vector3

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("shoot_grapple"):
		#print("Grappling")
		launch()
	if Input.is_action_just_released("shoot_grapple"):
		retract()
	if launched:
		handle_grapple(delta)
		
	
func launch():
	if ray_cast.is_colliding():
		target = ray_cast.get_collision_point()
		launched = true
		

func handle_grapple(delta):
	if not player:
		print("No player assigned.")
		return
	var target_direction = player.get_global_position().direction_to(target)
	var target_distance = player.get_global_position().distance_to(target)
	var displacement = target_distance - rest_length
	var force = Vector3.ZERO
	if displacement > 0:
		var spring_force_magnitude = stiffness * displacement
		var spring_force = target_direction * spring_force_magnitude
		var velocity_dot = player.velocity.dot(target_direction)
		var damping_force = -damping * velocity_dot * target_direction
		
		force = spring_force + damping_force
	player.velocity += force * delta
	update_rope()

func update_rope():
	if not launched:
		rope.set_visible(false)
		return
	
	rope.set_visible(true)
	
	var distance = player.get_global_position().distance_to(target)
	rope.look_at(target)
	rope.set_scale(Vector3(1,1,distance))
	
func retract():
	launched = false
	update_rope()
	
