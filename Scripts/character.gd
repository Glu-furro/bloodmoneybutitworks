extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
@onready var blood_bulb: Node2D = $BloodBulb
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var basecheck: Area2D = $baseform/Area2D2
@onready var basechecklower: Area2D = $baseform/Area2D
@onready var basecheckmid: Area2D = $baseform/Area2D3
@onready var bloodcollision: CollisionShape2D = $CollisionShape2D2
@onready var sprite_2d: Sprite2D = $baseform/Sprite2D
var was_on_floor := false
var was_on_ceiling := false
var was_on_wall := false
var gravity := 10
var xvelocitymod = 1.0
var yvelocitymod = 1.0
var Xvelocity = 0.0
var Yvelocity = 0.0
var checkedtop := 0
var checkedmid := 0
var checkedbottom := 0
var exitblood := 0
var form := 1
const bloodscene = preload("res://Scenes/blood.tscn")
var sinkable := false
var collisions := 0

func baseform():
	$baseform.set_process(true)
	$bloodform.set_process(false)
	$baseform.visible = true
	$bloodform.visible = false
	$CollisionShape2D2.disabled = true
	$CollisionShape2D.disabled = false
	set_collision_mask_value(1, true)
	set_collision_mask_value(4, false)
	form = 1
	gravity = 980
	global_position.y -= 10
	
	
func bloodform():
	if checkedbottom >= 1 and checkedmid >= 1 and checkedtop >= 1 and form == 1:
		$baseform.set_process(false)
		$bloodform.set_process(true)
		$baseform.visible = false
		$bloodform.visible = true
		$CollisionShape2D.disabled = true
		$CollisionShape2D2.disabled = false
		set_collision_mask_value(1, false)
		set_collision_mask_value(4, true)
		global_position.y += 14
		form = 2

func _ready() -> void:
	baseform()

func sprayblood(amount, bloodlevel, speed, dir):
	for i in amount:
		if blood_bulb.bloodvalue > 0:
			var newblood: Blood = bloodscene.instantiate()
			newblood.bloodamt = bloodlevel/amount
			blood_bulb.bloodvalue -= bloodlevel/amount
			newblood.global_position = global_position
			print(newblood.rotation_degrees)
			get_parent().add_child(newblood)
			await get_tree().physics_frame
			newblood.apply_central_impulse(dir * speed)
			print("yeah")




func _physics_process(delta: float) -> void:
	if not is_on_floor():
		Yvelocity += gravity * delta
		was_on_floor = false
	if is_on_floor():
		if not was_on_floor:
			Yvelocity = 0
			was_on_floor = true
	else:
		was_on_floor = false
	if is_on_ceiling():
		if not was_on_ceiling:
			Yvelocity = 0
			was_on_ceiling = true
	else:
		was_on_ceiling = false
	if is_on_wall():
		if not was_on_wall:
			Xvelocity = 0
			was_on_wall = true
	else:
		was_on_wall = false
	var direction := Input.get_axis("Left", "Right")
	var swimdirection := Input.get_axis("Float", "Sink")
	# Handle jump.
	if Input.is_action_pressed("ui_accept"):
		if form == 2:
			if exitblood > 0:
				baseform()
		elif form == 1 and is_on_floor():
			Yvelocity += JUMP_VELOCITY
		
	if Input.is_action_just_pressed("Ability1"):
		sprayblood(10,30,400, (get_global_mouse_position() - global_position).normalized()) 
		
	if Input.is_action_just_pressed("Sink"):
		bloodform()

	if direction:
		Xvelocity = direction * SPEED
	else:
		Xvelocity = 0
	if form == 2:
		if swimdirection:
			Yvelocity = swimdirection * 0.75 * SPEED
		else:
			Yvelocity = 0
	velocity = Vector2(Xvelocity * xvelocitymod, Yvelocity * yvelocitymod)
	move_and_slide()

func addBlood(amount):
	blood_bulb.bloodvalue += amount
	if blood_bulb.bloodvalue > 100:
		sprayblood(10,blood_bulb.bloodvalue - 100, 400, Vector2(randf_range(-1,1), randf_range(-1,1)))

func _on_bottom_entered(body: Node2D) -> void:
	if body is Blood:
		checkedbottom += 1
		print(checkedbottom)

func _on_middle_entered(body: Node2D) -> void:
	if body is Blood:
		checkedmid += 1
		print(checkedmid)

func _on_top_entered(body: Node2D) -> void:
	if body is Blood:
		checkedtop += 1
		print(checkedtop)

func _on_bottom_exited(body: Node2D) -> void:
	if body is Blood:
		checkedbottom -= 1
		print(checkedbottom)

func _on_middle_exited(body: Node2D) -> void:
	if body is Blood:
		checkedmid -= 1
		print(checkedmid)

func _on_top_exited(body: Node2D) -> void:
	if body is Blood:
		checkedtop -= 1
		print(checkedtop)



func _on_bottom_check_body_exited(body: Node2D) -> void:
	if body is Blood and form == 2:
		for i in $bloodform/BloodCheck/BottomCheck.get_overlapping_bodies():
			if i is Blood:
				return
		global_position.y -= 5
		print("yes")

func _on_top_check_body_exited(body: Node2D) -> void:
	if body is Blood and form == 2:
		for i in $bloodform/BloodCheck/TopCheck.get_overlapping_bodies():
			if i is Blood:
				return
		global_position.y += 5
		print("yes")

func _on_right_check_body_exited(body: Node2D) -> void:
	if body is Blood and form == 2:
		for i in $bloodform/BloodCheck/RightCheck.get_overlapping_bodies():
			if i is Blood:
				return
		global_position.x -= 5
		print("yes")

func _on_left_check_body_exited(body: Node2D) -> void:
	if body is Blood and form == 2:
		for i in $bloodform/BloodCheck/LeftCheck.get_overlapping_bodies():
			if i is Blood:
				return
		global_position.x += 5
		print("yes")

func CheckAboveEnter(body: Node2D) -> void:
	if body is TileMap:
		exitblood += 1
		print(exitblood, " is exitblood ")

func CheckAboveExit(body: Node2D) -> void:
	if body is TileMap:
		exitblood -= 1
		print(exitblood, " is exitblood ")
