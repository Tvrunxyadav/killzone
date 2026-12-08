extends CharacterBody2D
class_name Player
@onready var animation = $AnimationPlayer
@onready var sprite: Sprite2D = $sprite
@onready var gun: Node2D = $Gun

var margin : int = 20
@onready var viewport_size := get_viewport_rect().size

var move_speed := 150.0
var move_direction := Vector2.ZERO

var gun_pos_right := Vector2(5, 0)
var gun_pos_left := Vector2(-3, 0)

func _ready() -> void:
	Global.player = self

func _process(delta: float) -> void:
	global_position.x = clamp(global_position.x, 10, viewport_size.x - 10)
	global_position.y = clamp(global_position.y, margin, viewport_size.y - margin)

func _physics_process(delta: float) -> void:
	move_direction = Input.get_vector("move_left","move_right","move_up","move_down")
	velocity = move_direction * move_speed
	move_and_slide()
	
	var facing_left := get_global_mouse_position().x < global_position.x
	sprite.flip_h = facing_left
	
	gun.position = gun_pos_left if facing_left else gun_pos_right
	
	if move_direction != Vector2.ZERO:
		animation.play("walk")
	else:
		animation.play("idle")
