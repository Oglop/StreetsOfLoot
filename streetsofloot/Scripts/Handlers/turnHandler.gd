extends Node2D

var state:TURN_STATES = TURN_STATES.INITIAL

enum TURN_STATES {
	INITIAL,
	AWAIT_PLAYER_INPUT,
	PROCESSING_PLAYER_INPUT,
	PROCESSING_ENEMIES
}


func _ready() -> void:
	Events.connect("TURN_INIT", _on_turnInit)
	Events.connect("TURN_PLAYER_DONE", _on_turnPlayerDone)
	Events.connect("TURN_ENEMIES_DONE", _on_turnProcessEnemiesDone)
	

func _on_turnInit() -> void:
	state = TURN_STATES.AWAIT_PLAYER_INPUT


func _on_turnPlayerDone() -> void:
	state = TURN_STATES.PROCESSING_ENEMIES
	
	
func _on_turnProcessEnemiesDone() -> void:
	state = TURN_STATES.AWAIT_PLAYER_INPUT
