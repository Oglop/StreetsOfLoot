extends Node2D


func _ready() -> void:
	Events.connect("PLAYER_LEVEL_UP", _on_playerLevelUp)
	Events.connect("PLAYER_ADD_XP", _on_playerAddXP)

func _on_playerAddXP(xp:int) -> void:
	Data.xp += xp

func _on_playerLevelUp() -> void:

	if Data.levelData.levels.size() < Data.level + 1:
		Data.level += 1
		
		if Data.level % Data.levelData[Enums.kidTypeToText(Data.type)].physical == 0:
			Data.physicalGrowth += 1
			
		if Data.level % Data.levelData[Enums.kidTypeToText(Data.type)].psychic == 0:
			Data.psychicGrowth += 1
			
		if Data.level % Data.levelData[Enums.kidTypeToText(Data.type)].skills == 0:
			Data.skillGrowth += 1
	

	
