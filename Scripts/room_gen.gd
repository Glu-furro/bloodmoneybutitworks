extends Node2D

@onready var baseroom_1: Node2D = $Baseroom1
@onready var baseroom_2: Node2D = $Baseroom2
@onready var baseroom_3: Node2D = $Baseroom3
@onready var room: Node2D = $Tutorialroom
@onready var area_2d: Area2D = $Area2D
var bloodorb = preload("res://Scenes/bloodorb.tscn")
var rooms = {}
var _Entrances_Top = [
	"ExitDepthsLeft", 
	"EntranceRoofLeft",
	"ExitDepthsRight", 
	"EntranceRoofRight",
	"ExitRoofLeft",
	"EntranceDepthsLeft",
	"ExitRoofRight",
	"EntranceDepthsRight"
]
var _Entrances_Normal = [
	"ExitBottomLeft", 
	"EntranceBottomRight",
	"ExitBottomRight", 
	"EntranceBottomLeft",
	"ExitTopLeft", 
	"EntranceTopRight",
	"ExitTopRight", 
	"EntranceTopLeft",
	]


func _ready() -> void:
	for i in get_children():
		if i is not Camera2D and i is not Area2D:
			rooms[i.name] = i
			i.set_process(false)
			i.global_position = Vector2(9999,9999)
	await get_tree().process_frame
	room.set_process(true)
	room.global_position = Vector2(0,0)
	for i in 1000:
		await _Initialize_Room(_Find_Next_Rooms(_Get_Exit(room)))
		
	



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _Find_Next_Rooms(exit):
	var Roomtype
	var PossibleRooms = []
	if exit in _Entrances_Top:
		Roomtype = _Entrances_Top
	elif exit in _Entrances_Normal:
		Roomtype = _Entrances_Normal
	for i in rooms:
		var RoomCheck = (rooms[i].find_child("*Entrance*", false, false)).to_string().get_slice(":", 0)
		if RoomCheck != null and RoomCheck in Roomtype:
			PossibleRooms.append(rooms[i])
	return(PossibleRooms)

func _Get_Exit(room):
	var Entrance = (room.find_child("*Exit*", false, false)).to_string()
	Entrance = Entrance.get_slice(":", 0)
	return(Entrance)


func _Initialize_Room(roomslist):
	var dupedroom = roomslist[randi_range(0,roomslist.size() - 1)]
	var exit = room.find_child(_Get_Exit(room), true, false)
	area_2d.global_position = exit.global_position + dupedroom.global_position - (dupedroom.find_child("*Entrance*", true, false).global_position)
	await get_tree().process_frame
	if area_2d.get_overlapping_bodies().size() > 0:
		_Initialize_Room(roomslist)
		return
	var newroom = dupedroom.duplicate()
	add_child(newroom, true)
	var Start = newroom.find_child("*Entrance*", true, false)
	var PositionDif =  newroom.global_position - Start.global_position 
	newroom.visible = true
	newroom.global_position = area_2d.global_position
	newroom.set_process(true)
	if randi_range(0,100) < 90:
		var neworb = bloodorb.instantiate()
		neworb.global_position = area_2d.global_position
		add_child(neworb)
	room = newroom
	return
