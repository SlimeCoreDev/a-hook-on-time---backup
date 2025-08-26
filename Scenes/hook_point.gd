extends CharacterBody3D

var speed = 150
var target = null
#var range = 100
var distance_traveled = 0
var is_hooked = false
signal hooked

func _physics_process(delta: float) -> void:
	if not target:
		return
	if is_hooked:
		return
	var distance = position.distance_to(target)
	if distance > 2:
		speed = 150
	elif distance > 1:
		speed = 50
	elif distance < 1:
		speed = 10
	if distance < 0.1 and not is_hooked:
		hooked.emit()
		is_hooked = true
	var direction = (target - position).normalized() * speed
	position += transform.basis * direction * delta
	distance_traveled += speed * delta
	
func set_target(new_target):
	target = new_target
	is_hooked = false
