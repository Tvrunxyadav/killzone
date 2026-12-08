extends Node2D


const BULLET = preload("res://bullet/bullet.tscn")

@onready var nuzzle: Marker2D = $Marker2D
@onready var sfx_shot: AudioStreamPlayer = $sfx_shot
@export var rapid_fire_delay := 0.08
var can_shoot := true

func _process(delta: float) -> void:
	look_at(get_global_mouse_position())
	
	rotation_degrees = wrap(rotation_degrees, 0, 360)
	if rotation_degrees > 90 and rotation_degrees < 270:
		scale.y = -1 
	else:
		scale.y = 1
		
	var rapid: bool = Global.player.powerups["rapid_fire"]
	
	if rapid:
		if Input.is_action_pressed("fire") and can_shoot:
			shoot()
			can_shoot = false
			await get_tree().create_timer(rapid_fire_delay).timeout
			can_shoot = true
	else:
		if Input.is_action_just_pressed("fire"):
			shoot()

func shoot() -> void:
	var bullet_instance = BULLET.instantiate()
	get_tree().root.add_child(bullet_instance)
	bullet_instance.global_position = nuzzle.global_position
	bullet_instance.rotation = rotation
	sfx_shot.play()
