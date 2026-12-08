extends Node2D

var can_fade : float = false
var alpha : float = 1.0

func _process(delta: float) -> void:
	if can_fade:
		alpha = lerp(alpha, 0.0, delta * 2.5)
		modulate.a = alpha
		
	if alpha < 0.005:
		queue_free()


func _on_remove_timer_timeout() -> void:
	can_fade = true
