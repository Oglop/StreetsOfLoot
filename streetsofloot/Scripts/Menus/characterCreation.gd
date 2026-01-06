extends Node2D

@onready var sixteenSelector:Node2D = $"16x16Selector"
@onready var camera:Camera2D = $Camera2D
@onready var typeDescriptionLabel:Label = $Container/HBoxContainer/TypeSelect/Label2
@onready var nerdyTypeIcon:AnimatedSprite2D = $Container/HBoxContainer/TypeSelect/NerdyCharacterTypeIcon/AnimatedSprite2D
@onready var popularTypeIcon:AnimatedSprite2D = $Container/HBoxContainer/TypeSelect/PopularCharacterTypeIcon/AnimatedSprite2D
@onready var jockTypeIcon:AnimatedSprite2D = $Container/HBoxContainer/TypeSelect/JockCharacterTypeIcon/AnimatedSprite2D
@onready var roughTypeIcon:AnimatedSprite2D = $Container/HBoxContainer/TypeSelect/roughCharacterTypeIcon/AnimatedSprite2D
@onready var lonerTypeIcon:AnimatedSprite2D = $Container/HBoxContainer/TypeSelect/lonerCharacterTypeIcon/AnimatedSprite2D
@onready var cryBabyTypeIcon:AnimatedSprite2D = $Container/HBoxContainer/TypeSelect/cryBabyCharacterTypeIcon/AnimatedSprite2D

@onready var pointsValue:Label = $Container/HBoxContainer/StatsSelect/pointsText/pointsValue
@onready var strValue:Label = $Container/HBoxContainer/StatsSelect/strText/strValue
@onready var agiValue:Label = $Container/HBoxContainer/StatsSelect/agiText/agiValue
@onready var perValue:Label = $Container/HBoxContainer/StatsSelect/perText/perValue
@onready var smaValue:Label = $Container/HBoxContainer/StatsSelect/smaText/smaValue
@onready var touValue:Label = $Container/HBoxContainer/StatsSelect/touText/touValue
@onready var chaValue:Label = $Container/HBoxContainer/StatsSelect/chaText/chaValue

@onready var clickBlockTimer:Timer = $ClickBlockTimer

var clickBlocked:bool = false

enum CREATION_STATES {
	INITIAL,
	GENERATE_RANDOM,
	SELECT_TYPE,
	SELECT_STATS,
	SELECT_SKILLS,
}
var creationState: CREATION_STATES = CREATION_STATES.INITIAL

var selectedType:Node2D
var typeSelectedKey:String = "NONE"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	creationState = CREATION_STATES.INITIAL
	# selectedType = nerdyTypeIcon
	nerdyTypeIcon.animation = Statics.ANIMATION_NERDY
	popularTypeIcon.animation = Statics.ANIMATION_POPULAR
	jockTypeIcon.animation = Statics.ANIMATION_JOCK
	roughTypeIcon.animation = Statics.ANIMATION_ROUGH
	lonerTypeIcon.animation = Statics.ANIMATION_LONER
	cryBabyTypeIcon.animation = Statics.ANIMATION_CRY_BABY

func _process(delta: float) -> void:
	updateInterface()

	
func updateInterface() -> void:
	if creationState == CREATION_STATES.INITIAL:
		creationState = CREATION_STATES.SELECT_TYPE
		
	if creationState == CREATION_STATES.SELECT_TYPE:
		updateSelectTypeInterface()
	elif creationState == CREATION_STATES.SELECT_STATS:
		updateSelectStatsInterface() 
		
	updateCameraPosition()
	
func updateSelectStatsInterface() -> void:
	strValue.text = str(Data.strength)
	agiValue.text = str(Data.agility)
	perValue.text = str(Data.perception)
	touValue.text = str(Data.toughness)
	chaValue.text = str(Data.charm)
	smaValue.text = str(Data.smartness)
	pointsValue.text = str(Data.statGrowthPoints)
	
func updateSelectTypeInterface() -> void:
	if selectedType == nerdyTypeIcon:
		sixteenSelector.global_position = Vector2(nerdyTypeIcon.global_position.x - 8, nerdyTypeIcon.global_position.y - 8)
		typeDescriptionLabel.text = Data.textData.get("CHARACTER_CREATION_NERDY_DESCRIPTION")
		
	if selectedType == popularTypeIcon:
		sixteenSelector.global_position = Vector2(popularTypeIcon.global_position.x - 8, popularTypeIcon.global_position.y - 8)
		typeDescriptionLabel.text = Data.textData.get("CHARACTER_CREATION_POPULAR_DESCRIPTION")
		
	if selectedType == roughTypeIcon:
		sixteenSelector.global_position = Vector2(roughTypeIcon.global_position.x - 8, roughTypeIcon.global_position.y - 8)
		typeDescriptionLabel.text = Data.textData.get("CHARACTER_CREATION_ROUGH_DESCRIPTION")
		
	if selectedType == jockTypeIcon:
		sixteenSelector.global_position = Vector2(jockTypeIcon.global_position.x - 8, jockTypeIcon.global_position.y - 8)
		typeDescriptionLabel.text = Data.textData.get("CHARACTER_CREATION_JOCK_DESCRIPTION")
		
	if selectedType == lonerTypeIcon:
		sixteenSelector.global_position = Vector2(lonerTypeIcon.global_position.x - 8, lonerTypeIcon.global_position.y - 8)
		typeDescriptionLabel.text = Data.textData.get("CHARACTER_CREATION_LONER_DESCRIPTION")
		
	if selectedType == cryBabyTypeIcon:
		sixteenSelector.global_position = Vector2(cryBabyTypeIcon.global_position.x - 8, cryBabyTypeIcon.global_position.y - 8)
		typeDescriptionLabel.text = Data.textData.get("CHARACTER_CREATION_CRY_BABY_DESCRIPTION")
	
	
func setTypeSelected() -> void:
	if selectedType == nerdyTypeIcon:
		typeSelectedKey = Statics.TYPE_NERDY
	elif selectedType == popularTypeIcon:
		typeSelectedKey = Statics.TYPE_POPULAR
	elif selectedType == roughTypeIcon:
		typeSelectedKey = Statics.TYPE_ROUGH
	elif selectedType == jockTypeIcon:
		typeSelectedKey = Statics.TYPE_JOCK
	elif selectedType == lonerTypeIcon:
		typeSelectedKey = Statics.TYPE_LONER
	elif selectedType == cryBabyTypeIcon:
		typeSelectedKey = Statics.TYPE_CRY_BABY
	
	var stats:Dictionary = Data.statsData.get(typeSelectedKey)
	Data.type = Enums.KID_TYPES[typeSelectedKey]
	Data.xp = 0
	Data.level = 1
	Data.statGrowthPoints = 4
	Data.physicalGrowth = stats[Statics.STAT_PHYSICAL_GROWTH]
	Data.psychicGrowth = stats[Statics.STAT_PSYCHIC_GROWTH]
	Data.skillGrowth = stats[Statics.STAT_SKILL_GROWTH]
	Data.agility = stats[Statics.STAT_AGILITY]
	Data.charm = stats[Statics.STAT_CHARM]
	Data.perception = stats[Statics.STAT_PERCEPTION]
	Data.smartness = stats[Statics.STAT_SMARTNESS]
	Data.strength = stats[Statics.STAT_STRENGTH]
	Data.toughness = stats[Statics.STAT_TOUGHNESS]
	
func setClickBlocked() -> void:
	clickBlocked = true
	clickBlockTimer.start(0.2)
	
func updateCameraPosition() -> void:
	if creationState == CREATION_STATES.SELECT_TYPE:
		camera.global_position = Vector2(160,85)
	elif creationState == CREATION_STATES.SELECT_STATS:
		camera.global_position = Vector2(480,85)


func _on_popular_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		selectedType = popularTypeIcon


func _on_nerdy_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		selectedType = nerdyTypeIcon


func _on_jock_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		selectedType = jockTypeIcon


func _on_rough_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		selectedType = roughTypeIcon


func _on_loner_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		selectedType = lonerTypeIcon


func _on_cry_baby_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		selectedType = cryBabyTypeIcon


func _on_type_to_stats_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if selectedType != null:
			setTypeSelected()
			creationState = CREATION_STATES.SELECT_STATS


func _on_str_plus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.statGrowthPoints > 0:
			Data.strength += 1
			Data.statGrowthPoints -= 1
			setClickBlocked()


func _on_str_minus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.strength > 1:
			Data.strength -= 1
			Data.statGrowthPoints += 1
			setClickBlocked()


func _on_agi_plus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.statGrowthPoints > 0:
			Data.agility += 1
			Data.statGrowthPoints -= 1
			setClickBlocked()


func _on_agi_minus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.agility > 1:
			Data.agility -= 1
			Data.statGrowthPoints += 1
			setClickBlocked()


func _on_per_plus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.statGrowthPoints > 0:
			Data.perception += 1
			Data.statGrowthPoints -= 1
			setClickBlocked()


func _on_per_minus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.perception > 1:
			Data.perception -= 1
			Data.statGrowthPoints += 1
			setClickBlocked()


func _on_sma_plus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.statGrowthPoints > 0:
			Data.smartness += 1
			Data.statGrowthPoints -= 1
			setClickBlocked()


func _on_sma_minus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.smartness > 1:
			Data.smartness -= 1
			Data.statGrowthPoints += 1
			setClickBlocked()


func _on_tou_plus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.statGrowthPoints > 0:
			Data.toughness += 1
			Data.statGrowthPoints -= 1
			setClickBlocked()


func _on_tou_minus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.toughness > 1:
			Data.toughness -= 1
			Data.statGrowthPoints += 1
			setClickBlocked()


func _on_cha_plus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton && Data.statGrowthPoints > 0:
		if !clickBlocked && Data.statGrowthPoints > 0:
			Data.charm += 1
			Data.statGrowthPoints -= 1
			setClickBlocked()


func _on_cha_minus_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if !clickBlocked && Data.charm > 1:
			Data.charm -= 1
			Data.statGrowthPoints += 1
			setClickBlocked()


func _on_click_block_timer_timeout() -> void:
	clickBlocked = false
