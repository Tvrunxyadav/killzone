extends HBoxContainer

@export var full_heart: Texture2D
@export var empty_heart: Texture2D

func _ready() -> void:
	await get_tree().process_frame
	var player = Global.player
	player.health_changed.connect(update_hearts)
	update_hearts(player.health)

func update_hearts(health: int) -> void:
	var hearts = get_children()
	for i in hearts.size():
		hearts[i].texture = full_heart if i < health else empty_heart
