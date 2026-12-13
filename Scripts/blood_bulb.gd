extends Node2D
@onready var progress: TextureProgressBar = $TextureProgressBar
@onready var animated_sprite_2d: AnimatedSprite2D = $TextureProgressBar/Sprite2D/AnimatedSprite2D
@onready var sprite_2d: Sprite2D = $TextureProgressBar/Sprite2D
var gradnumber = 100.0
var bloodvalue = 100.0

func _ready() -> void:
	animated_sprite_2d.position.y = progress.position.y - 10 - 256 * ((bloodvalue/100)-0.5)
func moveblood():
	if bloodvalue != 0 :
		progress.value = move_toward(progress.value, bloodvalue, progress.value/bloodvalue)
	if abs(progress.value - bloodvalue) < 0.05:
		progress.value = bloodvalue
	animated_sprite_2d.position.y = progress.position.y - 10 - 256 * ((progress.value/100)-0.5)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	moveblood()
	if bloodvalue < 0:
		bloodvalue = 0
