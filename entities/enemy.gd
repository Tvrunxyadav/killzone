extends CharacterBody2D

signal died

const HIT_SOUND = preload("res://assets/hit.wav")
const BLOOD_PARTICLE = preload("res://prefabs/blood_particle.tscn")

@onready var hit: AudioStreamPlayer = $hit
@onready var sprite: AnimatedSprite2D = $sprite
@export var move_speed : float = 35.0
@export var health : int = 3
@export var score : int = 10

var direction : Vector2 = Vector2.ZERO
var player = null
var knockback_velocity : Vector2 = Vector2.ZERO
var knockback_decay : float = 800.0
var knockback_force : float = 250.0
var is_hurt := false

func _ready() -> void:
	player = Global.player
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("walk")

func _physics_process(delta: float) -> void:
	if knockback_velocity.length() > 1:
		velocity = knockback_velocity
		move_and_slide()
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_decay * delta)
	else:
		if player:
			direction = global_position.direction_to(player.global_position)
			velocity = direction * move_speed
			sprite.flip_h = direction.x < 0
			if not is_hurt:      
				sprite.play("walk")      
		else:  
			velocity = Vector2.ZERO   
			if not is_hurt:            
				sprite.play("idle")
		
		move_and_slide()

func apply_knockback(force: Vector2):
	knockback_velocity = force

func take_damage(amount: int, source_position: Vector2):
	health -= amount
	Global.play_sound(HIT_SOUND, -10)
	var knockback_dir = (position - source_position). normalized()
	apply_knockback(knockback_dir * knockback_force)
	if health <= 0:
		var blood_instance = BLOOD_PARTICLE.instantiate()
		add_sibling(blood_instance)
		blood_instance.global_position = global_position
		blood_instance.rotation = direction.angle() + PI
		
		CameraEffect.start_shake(1.5,15)
		Global.score += score
		died.emit()
		queue_free()
		return
		
	is_hurt = true
	sprite.play("hit")

func _on_animation_finished() -> void:
	if sprite.animation == "hit":
		sprite.play("hurt")
	elif sprite.animation == "hurt":
		is_hurt = false
		sprite.play("walk")
