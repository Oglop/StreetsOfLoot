extends Node2D

@onready var area:Area2D = $Area2D
@onready var sprite:AnimatedSprite2D =  $AnimatedSprite2D
var _name:String
var _health:int
var _healthMax:int
var _stamina:int
var _staminaMax:int
var _xp:int
var _attack:int
var _defence:int
var _initiative:int
var _faction:String
var _level:int

func _ready() -> void:
	setProperties(Enums.ENEMY_TYPE.HIPPIE, Vector2i(0, 5))
	
func _physics_process(delta: float) -> void:
	pass
	
func setProperties(type:Enums.ENEMY_TYPE, positionOnGrid:Vector2i) -> void:
	var e:Dictionary = Data.enemyData[Enums.enemyTypeToText(type)]
	_name = e["name"]
	_healthMax = e["health"]
	_staminaMax = e["stamina"]
	_health = _health
	_stamina = _staminaMax
	_xp = e["xp"]
	_attack = e["attack"]
	_defence = e["defence"]
	_initiative = e["initiative"]
	_faction = e["faction"]
	_level = e["level"]
	self.global_position = Vector2(positionOnGrid.x * Statics.TILE_SIZE, positionOnGrid.y * Statics.TILE_SIZE)
	setAnimation(type)
	
func setAnimation(type:Enums.ENEMY_TYPE) -> void:
	match type:
		Enums.ENEMY_TYPE.HIPPIE: sprite.play("hippie")
		Enums.ENEMY_TYPE.HOMELESS: sprite.play("homeless")
		Enums.ENEMY_TYPE.BULLY: sprite.play("bully")
		Enums.ENEMY_TYPE.KAREN: sprite.play("karen")
		Enums.ENEMY_TYPE.OFFICER: sprite.play("officer")
		Enums.ENEMY_TYPE.COACH: sprite.play("coach")
		Enums.ENEMY_TYPE.DOG: sprite.play("dog")
		Enums.ENEMY_TYPE.CAT: sprite.play("cat")
		Enums.ENEMY_TYPE.RACOON: sprite.play("racoon")
		Enums.ENEMY_TYPE.GREY: sprite.play("grey")
		Enums.ENEMY_TYPE.ROUGE_MOWER: sprite.play("rouge_mower")
	
	
	
	

	
	
