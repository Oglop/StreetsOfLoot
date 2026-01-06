extends Node2D

@onready var sprite:AnimatedSprite2D = $AnimatedSprite2D
@onready var rightCheck:Area2D = $RightCheck
@onready var rightUpCheck:Area2D = $RightUpperCheck
@onready var upCheck:Area2D = $UpperCheck
@onready var leftUpCheck:Area2D = $LeftUpperCheck
@onready var leftCheck:Area2D = $LeftCheck
@onready var leftDownCheck:Area2D = $LeftDownCheck
@onready var downCheck:Area2D = $DownCheck
@onready var rightDownCheck:Area2D = $DownRightCheck
@onready var turnInputBlock:Timer = $TurnInputBlock



var inputState:INPUT_STATES = INPUT_STATES.NONE
var state:PLAYER_STATES = PLAYER_STATES.INITIAL

var currentPosition:Vector2i = Vector2i(0,0)
var currentX:int = 0
var currentY:int = 0
var isInputBlocked:bool = false

enum INPUT_STATES {
	NONE,
	MOVE,
	LOOK
}

enum PLAYER_STATES {
	INITIAL,
	AWAIT_INPUT
}

func _ready() -> void:
	state = PLAYER_STATES.AWAIT_INPUT
	
func _physics_process(delta: float) -> void:
	processInput()
	
	
func blockInput() -> void:
	isInputBlocked = true
	turnInputBlock.start(Data.passTurnBlockTimer)
	
	
func processInput() -> void:
	var passTurn:bool = false
	if !isInputBlocked:
		blockInput()
		if state == PLAYER_STATES.AWAIT_INPUT:
			if Input.is_action_pressed("BTN_RIGHT"):
				tryMove(Enums.DIRECTIONS.RIGHT)
			elif Input.is_action_pressed("BTN_RIGHT_UP"):
				tryMove(Enums.DIRECTIONS.RIGHT_UP)
			elif Input.is_action_pressed("BTN_UP"):
				tryMove(Enums.DIRECTIONS.UP)
			elif Input.is_action_pressed("BTN_LEFT_UP"):
				tryMove(Enums.DIRECTIONS.LEFT_UP)
			elif Input.is_action_pressed("BTN_LEFT"):
				tryMove(Enums.DIRECTIONS.LEFT)
			elif Input.is_action_pressed("BTN_LEFT_DOWN"):
				tryMove(Enums.DIRECTIONS.LEFT_DOWN)
			elif Input.is_action_pressed("BTN_DOWN"):
				tryMove(Enums.DIRECTIONS.DOWN)
			elif Input.is_action_pressed("BTN_RIGHT_DOWN"):
				tryMove(Enums.DIRECTIONS.RIGHT_DOWN)
			elif  Input.is_action_pressed("BTN_PASS"):
				passTurn()
				
			if Input.is_action_just_pressed("BTN_ESC"):
				if inputState == INPUT_STATES.LOOK || inputState == INPUT_STATES.MOVE:
					inputState = INPUT_STATES.NONE
				
			if Input.is_action_just_pressed("BTN_LOOK"):
				if inputState == INPUT_STATES.NONE || inputState == INPUT_STATES.MOVE:
					inputState = INPUT_STATES.LOOK
				elif inputState == INPUT_STATES.LOOK:
					inputState = INPUT_STATES.NONE

func passTurn() -> void:
	pass# blockInput()

	
			
func directionToCheckArea(direction:Enums.DIRECTIONS) -> Area2D:
	match direction:
		Enums.DIRECTIONS.RIGHT: return $RightCheck
		Enums.DIRECTIONS.RIGHT_UP: return $RightUpperCheck
		Enums.DIRECTIONS.UP: return $UpperCheck
		Enums.DIRECTIONS.LEFT_UP: return $LeftUpperCheck
		Enums.DIRECTIONS.LEFT: return $LeftCheck
		Enums.DIRECTIONS.LEFT_DOWN: return $LeftDownCheck
		Enums.DIRECTIONS.DOWN: return $DownCheck
		Enums.DIRECTIONS.RIGHT_DOWN: return $DownRightCheck
		_: return null
			

			
func tryMove(direction:Enums.DIRECTIONS) -> void:
	if !checkDirection(directionToCheckArea(direction)):
		moveTo(direction)
		passTurn()
		

func moveTo(direction:Enums.DIRECTIONS) -> void:
	match direction:
		Enums.DIRECTIONS.RIGHT:
			currentX += Statics.TILE_SIZE
		Enums.DIRECTIONS.RIGHT_UP:
			currentX += Statics.TILE_SIZE
			currentY -= Statics.TILE_SIZE
		Enums.DIRECTIONS.UP:
			currentY -= Statics.TILE_SIZE
		Enums.DIRECTIONS.LEFT_UP:
			currentX -= Statics.TILE_SIZE
			currentY -= Statics.TILE_SIZE
		Enums.DIRECTIONS.LEFT:
			currentX -= Statics.TILE_SIZE
		Enums.DIRECTIONS.LEFT_DOWN:
			currentX -= Statics.TILE_SIZE
			currentY += Statics.TILE_SIZE
		Enums.DIRECTIONS.DOWN:
			currentY += Statics.TILE_SIZE
		Enums.DIRECTIONS.RIGHT_DOWN:
			currentX += Statics.TILE_SIZE
			currentY += Statics.TILE_SIZE
	global_position = Vector2i(currentX, currentY)
	Events.GRID_UPDATE_VISIBLE.emit(self.global_position)
	
	
func checkDirection(area:Area2D) -> bool:
	for body in area.get_overlapping_bodies():
		return true
		
	for body in area.get_overlapping_areas():
		var aaaa = body.get
		if body.is_in_group("enemy"):
			var collidingBody = body.get_overlapping_areas()
			meleeCombat(body)
			return true
		return true
	return false


func meleeCombat(enemy:Node2D) -> void:
	print_debug("hit enemy")

func _on_turn_input_block_timeout() -> void:
	isInputBlocked = false
