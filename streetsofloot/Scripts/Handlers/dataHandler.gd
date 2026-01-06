extends Node

var f:functions
var t:gameTexts

const START_ROOM_NAME:String = "start"
const DEBUG_ROOM_NAME:String = "debug"
var DEBUG_MODE:bool = false

const path:String = "user://looters_%s.save"
const data_x:String = "x"
const data_y:String = "y"

func _ready() -> void:
	f = functions.new()
	t = gameTexts.new()
	Events.connect("DATA_LOAD_SLOT", _on_loadSlot)
	Events.connect("DATA_SAVE_SLOT", _on_saveSlot)
	Events.connect("GAME_NEW_GAME", _on_newGame)
	Events.connect("EQUIPMENT_EQUIP", _on_equipmentEquip)
	
	
func _on_equipmentEquip(item:Dictionary, slot:Enums.EQUIPMENT_SLOTS) -> void:
	if item.has("equip"):
		if canBeEquipedOn(item.equip, slot):
			Data.equipment.set(slot, item) 
		else:
			Events.SYSTEM_MESSAGE.emit(t.getText("SYSTEM_CANT_EQUIP"))
			
func _on_equipmentUnequip(slot:Enums.EQUIPMENT_SLOTS) -> void:
	if Data.equipment.find_key(slot) != null:
		Data.equipment.erase(slot)
		
func canBeEquipedOn(equipableOn:Array, wantedSlot:Enums.EQUIPMENT_SLOTS) -> bool:
	for item in equipableOn:
		if Enums.textToEquipmentSlot(item) == wantedSlot:
			return true
	return false
	
func _getSaveData(position:Vector2) -> Dictionary:
	Data.saveSpotRoomId = Data.currentRoomId
	var data:Dictionary = {
		data_x: position.x,
		data_y: position.y,
		
	}
	return data
	
	
func _setSaveData(data:Dictionary) -> void:
	Data.saveSpotY = data[data_y]
	Data.saveSpotX = data[data_x]
	

func _getSlotPath(slot:int) -> String:
	return path % str(slot)

func _on_loadSlot(slot:int = 1) -> void:
	if !FileAccess.file_exists(_getSlotPath(slot)) || DEBUG_MODE:
		_on_newGame(1)
		return
	
	var fileAccess:FileAccess = FileAccess.open(_getSlotPath(slot), FileAccess.READ)
	while fileAccess.get_position() < fileAccess.get_length():
		var text:String = fileAccess.get_line()
		var json = JSON.new()
		var e:Error = json.parse(text)
		if e == OK:
			_setSaveData(json.get_data())
	
func _on_saveSlot(slot:int, position:Vector2) -> void:
	var fileAccess:FileAccess = FileAccess.open(_getSlotPath(slot), FileAccess.WRITE)
	var data:String = JSON.stringify(_getSaveData(position))
	fileAccess.store_line(data)
	
func _on_newGame(slot:int) -> void:
	const startLevel:String = "1"
	if DEBUG_MODE:
		Data.saveSpotRoomId = DEBUG_ROOM_NAME
		Data.saveSpotX = Data.roomData[DEBUG_ROOM_NAME].x
		Data.saveSpotY = Data.roomData[DEBUG_ROOM_NAME].y
		Data.armor = Enums.armors.LEATHER
		Data.armorTier1Collected = true
		Data.shield = Enums.shields.ROUND
		Data.shieldTier1Collected = true
		Data.weapon = Enums.weapons.SHORT
		Data.weaponTier1Collected = true
	else:
		Data.saveSpotRoomId = START_ROOM_NAME
		Data.saveSpotX = Data.roomData[START_ROOM_NAME].x
		Data.saveSpotY = Data.roomData[START_ROOM_NAME].y
		Data.armor = Enums.armors.NONE
		Data.armorTier1Collected = false
		Data.shield = Enums.shields.NONE
		Data.shieldTier1Collected = false
		Data.weapon = Enums.weapons.NONE
		Data.weaponTier1Collected = false
		
func clearCharacterData() -> void:
	pass

	
