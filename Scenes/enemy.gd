extends CharacterBody3D

var speed = 5.0
var deceleration = 3.5
var dead = false

func _physics_process(delta: float) -> void:
	gravity_handle(delta)
	move_and_slide()

func get_hit(stagger):
	velocity += stagger
	$AudioStreamPlayer3D.play()
	die()

func die():
	if not dead:
		rotate_z(deg_to_rad(90))
		set_collision_layer_value(1,false)
		set_collision_mask_value(1,false)
		set_collision_mask_value(2,true)
	dead = true
	despawn()

func despawn():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector3(0.1,0.1,0.1), 1.5)
	await tween.finished
	tween.stop()
	call_deferred("queue_free")

func gravity_handle(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	var dir = Vector3.ZERO
	velocity.x = lerpf(velocity.x, dir.x * speed, deceleration * delta)
	velocity.z = lerpf(velocity.z, dir.z * speed, deceleration * delta)
