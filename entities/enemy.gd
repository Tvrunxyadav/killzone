extends CharacterBody2D

@onready var sprite: Sprite2D = $sprite
@export var move_speed : float = 35.0
@export var health : int = 3

var direction : Vector2 = Vector2.ZERO
var player = null

func _ready() -> void:
	player = Global.player

func _physics_process(delta: float) -> void:
	if player:
		direction = global_position.direction_to(player.global_position)
		velocity = direction * move_speed
		
	move_and_slide()
