extends Node3D
#Note: Remember to change collision mask so that the player and the raycast don't interact
@onready var hook_point_load = preload("res://Scenes/hook_point.tscn")
@onready var ray_cast_container = $"Ray Cast Container"
@onready var grappling_gun = $"Grappling Gun"
@onready var cooldown_timer = $"Cooldown Timer"
@export var rope : Node3D
@export var player : CharacterBody3D
@export var rest_length = 2.0
@export var stiffness = 10.0
@export var damping = 2.0
var hook_point
var rope_initial_length = 2.0
var launched = false
var contacted = false
var target : Vector3
var cooldown = 2.0
var on_cooldown = false

func _ready() -> void:
	call_deferred("create_new_hook_point")
	cooldown_timer.set_wait_time(cooldown)


func create_new_hook_point():
	var new_hook_point = hook_point_load.instantiate()
	if player:
		player.get_world_node().add_child(new_hook_point)
	else:
		get_parent().add_child(new_hook_point)
		print("Failed to find world node. Adding child to parent.")
	hook_point = new_hook_point
	hook_point.global_position = global_position
	hook_point.hooked.connect(hook_contacted)
	hook_point.set_visible(false)
	
func hook_contacted():
	contacted = true

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("shoot_grapple") and not on_cooldown:
		#print("Grappling")
		launch()
	if Input.is_action_just_released("shoot_grapple") and launched:
		retract()
	if launched:
		handle_grapple(delta)

func _process(delta: float) -> void:
	if on_cooldown:
		update_cooldown()

	
func launch():
	if not player:
		print("No player assigned.")
		return
	var target_list = check_ray_cast()
	var target_distance_list = []
	if not target_list:
		return
	for i in target_list:
		var target_distance = player.get_global_position().distance_to(i)
		target_distance_list.append(target_distance)
		#print(target_distance)
	target_distance_list.sort()
	var median_target = int(target_distance_list.size()/2)
	var median_target_index = target_distance_list.find(median_target)
	target = target_list[median_target_index]
	#var closet_target_index = target_distance_list.find(target_distance_list.min())
	#target = target_list[closet_target_index]
	if hook_point and grappling_gun:
		hook_point.global_position = grappling_gun.global_position
		hook_point.set_target(target)
		hook_point.set_visible(true)
	#print(target)
	launched = true
	$AudioStreamPlayer3D.play()
	

func check_ray_cast():
	var ret_target_list = []
	for i in ray_cast_container.get_children():
		if i is not RayCast3D:
			continue
		if i.is_colliding():
			ret_target_list.append(i.get_collision_point())
	return ret_target_list

func handle_grapple(delta):
	if not player:
		print("No player assigned.")
		return
	if hook_point and grappling_gun:
		#$DebugMesh.global_position = target
		pass
	if contacted:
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
		grappling_gun.set_rotation(Vector3.ZERO)
		if hook_point:
			hook_point.set_visible(false)
		return
	if not rope:
		return
		
	rope.set_visible(true)
	
	var distance = rope.get_global_position().distance_to(hook_point.position)
	if distance > 1:
		rope.look_at(hook_point.position)
	rope.set_scale(Vector3(1,1,distance - (0.4 * distance)))
	if grappling_gun and distance > 1:
		grappling_gun.look_at(hook_point.position)
	
func retract():
	launched = false
	contacted = false
	update_rope()
	start_cooldown()
	
func start_cooldown():
	on_cooldown = true
	cooldown_timer.start()

func _on_cooldown_timer_timeout() -> void:
	on_cooldown = false

func update_cooldown():
	var completion_percentage = (cooldown - cooldown_timer.time_left) / cooldown * 100
	#print(completion_percentage)
	if player:
		player.get_ui_node().update_grappling_hook_cooldown(completion_percentage)
