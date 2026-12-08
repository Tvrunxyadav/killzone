extends Node2D

var shake_strength: float = 0.0
var shake_decay : float = 5.0
@onready var camera: Camera2D = $camera


func _process(delta: float) -> void:
	if shake_strength > 0:
		camera.offset = Vector2(randf_range(-1,1), randf_range(-1,1)) * shake_strength
		shake_strength = max(shake_strength - shake_decay * delta, 0)
	else:
		camera.offset = Vector2.ZERO
		

func start_shake(strength: float = 1.5, decay: float = 15.0):
	shake_strength = strength
	shake_decay = decay
	
