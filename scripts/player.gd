extends CharacterBody2D
class_name Player

signal health_changed(new_health: int)

@export var max_health: int = 3
var health: int
var invincible := false

@onready var animation = $AnimationPlayer
@onready var sprite: Sprite2D = $sprite
@onready var gun: Node2D = $Gun
@onready var hurtbox: Area2D = $Hurtbox
@onready var hit: AudioStreamPlayer = $hit

var margin : int = 20
@onready var viewport_size := get_viewport_rect().size

var knockback_velocity : Vector2 = Vector2.ZERO
var knockback_decay : float = 800.0
var knockback_force : float = 250.0

var move_speed := 150.0
var move_direction := Vector2.ZERO

var gun_pos_right := Vector2(5, 0)
var gun_pos_left := Vector2(-3, 0)
var rapid_fire_token := 0

var powerups = {
	"rapid_fire" : false
}

func _ready() -> void:
	Global.player = self
	health = max_health
	health_changed.emit(health)

func _process(delta: float) -> void:
	global_position.x = clamp(global_position.x, 10, viewport_size.x - 10)
	global_position.y = clamp(global_position.y, margin, viewport_size.y - margin)

func _physics_process(delta: float) -> void:
	if knockback_velocity.length() > 1:
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_decay * delta)
	else:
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

	if not invincible:
		for body in hurtbox.get_overlapping_bodies():
			if body.is_in_group("enemies"):
				take_damage(1, body.global_position)
				break

func apply_powerup(type: String):
	match type:
		"rapid_fire":
			powerups["rapid_fire"] = true
			rapid_fire_token += 1
			var my_token := rapid_fire_token
			await get_tree().create_timer(5.0).timeout
			if my_token == rapid_fire_token:
				powerups["rapid_fire"] = false

func take_damage(amount: int, source_position: Vector2) -> void:
	if invincible:
		return

	health -= amount
	hit.play()
	health_changed.emit(health)

	if health <= 0:
		game_over()
		return

	invincible = true
	var tween := create_tween().set_loops(5)
	tween.tween_property(self, "modulate:a", 0.3, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	await get_tree().create_timer(1.0).timeout
	tween.kill()
	modulate.a = 1.0
	invincible = false
	
	var knockback_dir = (position - source_position). normalized()
	apply_knockback(knockback_dir * knockback_force)

func apply_knockback(force: Vector2):
	knockback_velocity = force

func game_over() -> void:
	Global.score = 0
	get_tree().change_scene_to_file("res://scene/game_over.tscn")
