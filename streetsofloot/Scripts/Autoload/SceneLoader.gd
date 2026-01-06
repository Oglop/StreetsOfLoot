extends Node

const enemy = preload("res://Scenes/Enemies/Enemy.tscn")

func getScene(type:Enums.SPAWN_TYPE) -> Node2D:
	match type:
		Enums.SPAWN_TYPE.ENEMY: return enemy.instantiate()
		_: return enemy.instantiate()
