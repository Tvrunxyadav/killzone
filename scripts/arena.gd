extends Node2D

@onready var player: Player = $player
@onready var wave_label: Label = %wave_label
@onready var score_label: Label = %score_label



@export var enemy_scene : PackedScene
@export var spawn_margin := 200

var active_enemies: Array = []

var enemy_scenes: Dictionary = {
	"easy": preload("res://entities/enemyEasy.tscn"),
	"medium": preload("res://entities/enemyMedium.tscn"),
	"hard": preload("res://entities/enemyHard.tscn")
}

var current_wave := 1
var enemies_per_wave := 3
var time_between_enemies := 0.3
var time_between_waves := 1.0
var is_spawning := false

const RAPID_FIRE_POWERUP = preload("res://prefabs/power_up_rapid_fire.tscn")

func _ready() -> void:
	spawn_wave()
	wave_label.text = "WAVE: %d" % current_wave
	score_label.text = "SCORE: " + str("%02d" % Global.score)
	Global.score_update.connect(update_score_label)
	
func spawn_enemy():
	var enemy_scene = get_enemy_scene_for_wave(current_wave)
	
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	enemy.global_position = calculate_spawn_position()
	enemy.player = player
	
	active_enemies.append(enemy)
	enemy.died.connect(on_enemy_exit.bind(enemy))

func get_enemy_scene_for_wave(wave: int) -> PackedScene:
	if wave < 3:
		return enemy_scenes["easy"]
	elif wave < 6:
		return enemy_scenes["medium"]
	else:
		return enemy_scenes["hard"]

func on_enemy_exit(enemy):
	if enemy in active_enemies:
		active_enemies.erase(enemy)
		
	if active_enemies.is_empty():
		next_wave()

func _on_powerup_spawn_timer_timeout() -> void:
	if randf() > 0.2:
		return

	var powerup = RAPID_FIRE_POWERUP.instantiate()
	powerup.position = Vector2(
		randf_range(30, 290),
		randf_range(40, 140)
	)
	add_child(powerup)

func spawn_wave():
	if is_spawning:
		return
	print("Starting wave %d" % current_wave)
	wave_label.text = "WAVE: %d" % current_wave
	
	for i in enemies_per_wave:
		spawn_enemy()
		await get_tree().create_timer(time_between_enemies).timeout

func next_wave():
	if not is_inside_tree():
		return
	await get_tree().create_timer(time_between_waves).timeout
	if not is_inside_tree():
		return
	current_wave += 1
	enemies_per_wave += 1
	is_spawning = false
	spawn_wave()
	
func calculate_spawn_position() -> Vector2:
	var screen_size = get_viewport().get_visible_rect().size
	var player_pos = player.global_position
	
	var spawn_distance := screen_size.length() / 2 + spawn_margin
	
	var angle := randf_range(0, TAU)
	var spawn_pos = player_pos + Vector2.RIGHT.rotated(angle) * spawn_distance
	
	return spawn_pos


func _on_spawn_timer_timeout() -> void:
	spawn_enemy()


func update_score_label(score):
	score_label.text = "SCORE: " + str("%02d" % Global.score)
