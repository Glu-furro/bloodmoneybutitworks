class_name Blood

extends RigidBody2D
@onready var sprite_2d: Sprite2D = $Sprite2D
@export var bloodamt := 0
@onready var colliders = [$CollisionShape2D, $CollisionShape2D2, $CollisionShape2D3]
var sizemod := 0.3
var midair := true


func _ready() -> void:
	ungrounded()

func _process(delta: float):
	for collider in colliders:
		collider.set_deferred("scale", Vector2(bloodamt , bloodamt) * sizemod)
	sprite_2d.set_deferred("scale", Vector2(bloodamt,bloodamt) * sizemod) 

func grounded():
	midair = false
	sleeping = true
	freeze = true
	sizemod = 0.5
	contact_monitor = false
	z_index = 1
	for collider in colliders:
		collider.disabled = false
func ungrounded():
	sizemod = 0.3
	sleeping = false
	freeze = false
	z_index = 2
	midair = true
	contact_monitor = true


func _on_body_entered(body: Node):
	if body is Blood:
		if not body.midair:
			body.bloodamt += bloodamt
			queue_free()
	elif body is TileMap:
		grounded.call_deferred()
