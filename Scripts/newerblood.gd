extends Node2D

class_name NewerBlood

@onready var collision_shape_2d: CollisionShape2D = $RapierRigidBody2D/CollisionShape2D
@onready var sprite_2d: Sprite2D = $RapierRigidBody2D/Sprite2D


@export var bloodamt := 0
@onready var rigid_body: RapierRigidBody2D = $RapierRigidBody2D
var sizemod := 1
var midair := true

func _process(delta: float):
	collision_shape_2d.set_deferred("scale", Vector2(bloodamt , bloodamt * 0.5) * sizemod)
	sprite_2d.set_deferred("scale", Vector2(bloodamt,bloodamt) * sizemod) 
	collision_shape_2d.global_rotation_degrees = 0
	
func grounded():
	sizemod = 1.4
	rigid_body.contact_monitor = false
	midair = false
	rigid_body.freeze = true
	z_index = 0
	rigid_body.sleeping = true
func ungrounded():
	sizemod = 1
	rigid_body.freeze = false
	z_index = 1
	midair = true

func _on_rapier_rigid_body_2d_body_entered(body: Node) -> void:
	var truebody = body.get_parent()
	if truebody is NewerBlood:
		if not truebody.midair:
			truebody.bloodamt += bloodamt
			queue_free()
	elif body is TileMap:
		grounded.call_deferred()
	else:
		print(body.get_class())
