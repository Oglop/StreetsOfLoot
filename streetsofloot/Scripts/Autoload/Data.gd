extends Node

var passTurnBlockTimer:float = 0.2

var levelData:Dictionary:
	get:
		if levelData == null || levelData.size() == 0:
			var file:FileAccess = FileAccess.open(Statics.LEVEL_DATA, FileAccess.READ)
			levelData = JSON.parse_string(file.get_as_text())
		return levelData
		

var enemyData:Dictionary:
	get:
		if enemyData == null || enemyData.size() == 0:
			var file:FileAccess = FileAccess.open(Statics.ENEMY_DATA, FileAccess.READ)
			enemyData = JSON.parse_string(file.get_as_text())
		return enemyData

var itemData:Dictionary:
	get:
		if itemData == null || itemData.size() == 0:
			var file:FileAccess = FileAccess.open(Statics.ITEM_DATA, FileAccess.READ)
			itemData = JSON.parse_string(file.get_as_text())
		return itemData
		
var textData:Dictionary:
	get:
		if textData == null || textData.size() == 0:
			var file:FileAccess = FileAccess.open(Statics.TEXT_DATA, FileAccess.READ)
			textData = JSON.parse_string(file.get_as_text())
		return textData
		
var statsData:Dictionary:
	get:
		if statsData == null || statsData.size() == 0:
			var file:FileAccess = FileAccess.open(Statics.STATS_DATA, FileAccess.READ)
			statsData = JSON.parse_string(file.get_as_text())
		return statsData

var level:int:
	get:
		if level == 0 || level == null:
			level = 1
		return level
	set(value):
		level = value
		
var xp:int:
	get:
		if xp == null:
			xp = 1
		return xp
	set(value):
		if value == null:
			value = 0
		xp = value
		if xp >= Data.levelData.levels[Data.level]:
			Events.PLAYER_LEVEL_UP.emit()
		
var type:Enums.KID_TYPES:
	get:
		if type == null:
			type = Enums.KID_TYPES.NONE
		return type
	set(value):
		type = value
		
		
var healthMax:int:
	get:
		if healthMax == null:
			healthMax = 0
		return healthMax
	set(value):
		if value == null:
			value = 0
		healthMax = value
		
		
var health:int:
	get:
		if health == null:
			health = 0
		return health
	set(value):
		if value == null:
			value = 0
		if value > healthMax:
			value = healthMax
		if value < 0:
			value = 0
		health = value
	
	
var staminaMax:int:
	get:
		if staminaMax == null:
			staminaMax = 0
		return staminaMax
	set(value):
		if value == null:
			value = 0
		staminaMax = value
		
		
var stamina:int:
	get:
		if stamina == null:
			stamina = 0
		return stamina
	set(value):
		if value == null:
			value = 0
		if value > staminaMax:
			value = staminaMax
		if value < 0:
			value = 0
		stamina = value
		
		
var physicalGrowth:int:
	get:
		if physicalGrowth == null:
			physicalGrowth = 0
		return physicalGrowth
	set(value):
		if value == null:
			value = 0
		physicalGrowth = value
		
		
var psychicGrowth:int:
	get:
		if psychicGrowth == null:
			psychicGrowth = 0
		return psychicGrowth
	set(value):
		if value == null:
			value = 0
		psychicGrowth = value
		
		
var skillGrowth:int:
	get:
		if skillGrowth == null:
			skillGrowth = 0
		return skillGrowth
	set(value):
		if value == null:
			value = 0
		skillGrowth = value
		
var skillGrowthPoints:int:
	get:
		if skillGrowthPoints == null:
			skillGrowthPoints = 0
		return skillGrowthPoints
	set(value):
		if value == null:
			value = 0
		skillGrowthPoints = value

var statGrowthPoints:int:
	get:
		if statGrowthPoints == null:
			statGrowthPoints = 0
		return statGrowthPoints
	set(value):
		if value == null:
			value = 0
		statGrowthPoints = value

var perception:int:
	get:
		if perception == null:
			perception = 0
		return perception
	set(value):
		if value == null:
			value = 0
		perception = value
		
var strength:int:
	get:
		if strength == null:
			strength = 0
		return strength
	set(value):
		if value == null:
			value = 0
		strength = value
		
var initiative:int:
	get:
		if initiative == null:
			initiative = 0
		return initiative
	set(value):
		if value == null:
			value = 0
		initiative = value
		
var agility:int:
	get:
		if agility == null:
			agility = 0
		return agility
	set(value):
		if value == null:
			value = 0
		agility = value
		
var smartness:int:
	get:
		if smartness == null:
			smartness = 0
		return smartness
	set(value):
		if value == null:
			value = 0
		smartness = value
		
var toughness:int:
	get:
		if toughness == null:
			toughness = 0
		return toughness
	set(value):
		if value == null:
			value = 0
		toughness = value
		
var charm:int:
	get:
		if charm == null:
			charm = 0
		return charm
	set(value):
		if value == null:
			value = 0
		charm = value
		
		
var carryLoad:int:
	get:
		if carryLoad == null:
			carryLoad = strength + toughness * 2
		return carryLoad
	set(value):
		if value == null:
			value = 0
		carryLoad = value
		

var sight:int:
	get:
		if sight == null || sight == 0:
			sight = 5
		if blinded:
			return 3
		return sight
	set(value):
		sight = value
		
var blinded:bool:
	get:
		return blinded
	set(value):
		blinded = value
		

var bleeding:bool:
	get:
		return bleeding
	set(value):
		bleeding = value
		
		
var stunned:bool:
	get:
		return stunned
	set(value):
		stunned = value
		
var items:Array:
	get:
		if items == null:
			items = []
		return items
	set(value):
		items = value
		
var equipment:Dictionary:
	get:
		if equipment == null:
			equipment = {}
		return equipment
	set(value):
		if value == null:
			value = {}
		equipment = value
		
		

##
# representing a map of grids
# key string
# value arr[][]
#
var grids:Dictionary:
	get:
		if grids == null:
			grids = {}
		return grids
	set(value):
		grids = value
		
		
func getAttack(type:Enums.WEAPON_TYPE) -> int:
	var attack:int = 0
	if equipment.has(Enums.equipmentSlotToText(Enums.EQUIPMENT_SLOTS.WEAPON_HAND)):
		attack += equipment[Enums.equipmentSlotToText(Enums.EQUIPMENT_SLOTS.WEAPON_HAND)].attack
	if type == Enums.WEAPON_TYPE.MELEE:
		attack += strength
	if type == Enums.WEAPON_TYPE.SPECIAL:
		attack += smartness
	if type == Enums.WEAPON_TYPE.RANGED:
		attack += agility
	return attack

func getDefence() -> int:
	var defence:int = 0
	defence += toughness
	# if body.has("defence"):
	# 	defence += body.defence
	# if offHand.has("defence"):
	# 	defence += offHand.defence
	# if head.has("defence"):
	# 	defence += head.defence
	return defence
	
func isOverloaded() -> bool:
	var carriedWeight = 0
	for item in items:
		if item.has(Statics.DK_WEIGHT):
			carriedWeight += item[Statics.DK_WEIGHT]
			
	if carriedWeight > carryLoad:
		return true
	
	return false
	
