extends Node2D


func _ready() -> void:
	pass # Replace with function body.

func _process(delta: float) -> void:
	pass





func _on_area_2d_body_entered(body: Node2D) -> void:
		body.addBlood(50)
		queue_free()
