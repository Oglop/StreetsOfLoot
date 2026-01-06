extends TileMapLayer

const room:String = "res://Scenes/Game/Room/Room.tscn"

func _ready() -> void:
	get_tree().change_scene_to_file(room)
