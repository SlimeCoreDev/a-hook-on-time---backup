extends CharacterBody3D

@onready var nav_agent = $NavigationAgent3D
@onready var neck = $Neck
@onready var current_weapon = $Neck/Enemy_Katana
@onready var stagger_timer = $"Stagger Timer"
@export var player_path : NodePath #can just assign the player node instead
@export var stagger_time = 1.0

var player = null
var attack_range = 3.0
var attacking = false
var is_staggered = false
var speed = 5.0
var acceleration = 3.0
var deceleration = 2.5
var environment = "ground"
var dead = false

signal killed

func _ready() -> void:
	if player_path:
		player = get_node(player_path) 
	stagger_timer.set_wait_time(stagger_time)

func _physics_process(delta: float) -> void:
	gravity_handle(delta)
	movement_handle(delta)
	#if not is_staggered:
		#velocity = Vector3.ZERO
	
	move_and_slide()

func _process(_delta: float) -> void:
	pass
		

func gravity_handle(delta):
	if not is_on_floor() and environment != "air":
		#print(environment)
		environment = "air"
		speed = 1.0
		acceleration = 1.0
		deceleration = 0.5
	elif is_on_floor() and environment != "ground":
		#print(environment)
		environment = "ground"
		speed = 5.0
		acceleration = 3.0
		deceleration = 2.5
	if environment == "air":
		velocity += get_gravity() * delta
	

func movement_handle(delta):
	if not player:
		return
	var next_nav_point
	var dir = Vector3.ZERO
	if not dead:
		nav_agent.set_target_position(player.global_transform.origin)
		next_nav_point = nav_agent.get_next_path_position()
		dir = (next_nav_point - global_transform.origin).normalized()
	#velocity = dir * speed
	if next_nav_point:
		velocity.x = lerpf(velocity.x, dir.x * speed, acceleration * delta)
		velocity.z = lerpf(velocity.z, dir.z * speed, acceleration * delta)
	else:
		velocity.x = lerpf(velocity.x, dir.x * speed, deceleration * delta)
		velocity.z = lerpf(velocity.z, dir.z * speed, deceleration * delta)
		
	if dead:
		return
	if not attacking:
		look_at_player()
	if check_player_dis():
		#print("Attacking")
		attack()

func look_at_player():
	var player_pos = player.global_position
	look_at(Vector3(player_pos.x, global_position.y, player_pos.z), Vector3.UP)

func check_player_dis():
	if not player:
		return
	return global_position.distance_to(player.global_position) < attack_range

func attack():
	if current_weapon and not attacking:
		current_weapon.play_animation("Attack")
		attacking = true

	#neck.look_at(Vector3(global_position.x, player_pos.y, global_position.z), Vector3.UP)
#for player knockback when hit
#var dir = golbal_position.direction_to(player.global_position)
#in player script, add this to a function: velocity += dir * knockback
func _on_enemy_katana_finish_attacking() -> void:
	attacking = false

func get_hit(stagger):
	is_staggered = true
	velocity += stagger
	stagger_timer.start()
	$AudioStreamPlayer3D.play()
	die()

func _on_stagger_timer_timeout() -> void:
	is_staggered = false

func _on_agression_zone_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if not player:
			player = body

func die():
	if not dead:
		rotate_z(deg_to_rad(90))
		set_collision_layer_value(1,false)
		set_collision_mask_value(1,false)
		set_collision_mask_value(2,true)
		current_weapon.deactivate_katana_hitbox()
	dead = true
	despawn()
	#print(collision_layer)
	
func despawn():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector3(0.1,0.1,0.1), 1.5)
	await tween.finished
	tween.stop()
	killed.emit(get_parent())
	call_deferred("queue_free")
