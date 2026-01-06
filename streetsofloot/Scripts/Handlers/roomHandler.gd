extends Node2D

@onready var tiles:TileMapLayer = $CityTiles

# {
# explored:bool
# tileSet:String
# isWall:bool
# atlasX:int
# atlasY:int
# pattern
# baseAtlasX
# baseAtlasY
# }

var mapFunctions:MapFunctions
var grid:Array = []
var tileSet:Enums.TILE_SETS = Enums.TILE_SETS.NONE

const tileOffsetX:int = 9
const tileOffsetY:int = 2
const tileSetPlasterOffsetX:int = 0
const tileSetPlasterOffsetY:int = 0
const tileSetStoneOffsetX:int = 7
const tileSetStoneOffsetY:int = 0
const tileSetBrickOffsetX:int = 14
const tileSetBrickOffsetY:int = 0
const tileSetDarkOffsetX:int = 21
const tileSetDarkOffsetY:int = 0
	
	
func globalPositionToGridCoordinate(position:int) -> int:
	if position == 0:
		return 0
	return position / 16
	
	
func _on_gridUpdateVisible(playerPosition:Vector2) -> void:
	var x:int = globalPositionToGridCoordinate(playerPosition.x)
	var y:int = globalPositionToGridCoordinate(playerPosition.y)
	resetVisible()
	updateFov(Vector2(x,y), Data.sight, grid)
	drawMap()
	
	
func _ready() -> void:
	mapFunctions = MapFunctions.new()
	Events.connect("GRID_UPDATE_VISIBLE", _on_gridUpdateVisible)
	grid = mapFunctions.spawnMap(Enums.MAP_TYPES.CITY)
	#for y in range(0, 10):
	#	var row:Array = []
	#	for x in range(0, 10):
	#		var tile = getDefaultTile()
	#		if (x == 1 || x == 8) && y != 0 && y != 9:
	#			tile.isWall = true
	#		if (y == 1 || y == 8) && x != 0 && x != 9:
	#			tile.isWall = true
	#		if x == 4 && y == 8:
	#			tile.isWall = false
	#		row.append(tile)
	#	grid.append(row)
	drawMap()
	
	
func resetVisible() -> void:
	for y in range(Statics.GRID_HEIGHT):
		for x in range(Statics.GRID_WIDTH):
			grid[y][x].visible = false
		
		
func drawMap() -> void:
	for y in range(Statics.GRID_HEIGHT):
		for x in range(Statics.GRID_WIDTH):
			tiles.set_cell(Vector2i(x,y), 0, getTilesetCoordinates(x, y))
			
			
func getOffsetX(tileSet:Enums.TILE_SETS, visible:bool) -> int:
	if !visible:
		return tileSetDarkOffsetX
	match tileSet:
		Enums.TILE_SETS.PLASTER: return tileSetPlasterOffsetX
		Enums.TILE_SETS.BRICK: return tileSetBrickOffsetX
		Enums.TILE_SETS.STONE: return tileSetStoneOffsetX
		Enums.TILE_SETS.DARK: return tileSetDarkOffsetX
	return 0
	

func getOffsetY(tileSet:Enums.TILE_SETS, visible:bool) -> int:
	if !visible:
		return tileSetDarkOffsetY
	match tileSet:
		Enums.TILE_SETS.PLASTER: return tileSetPlasterOffsetY
		Enums.TILE_SETS.BRICK: return tileSetBrickOffsetY
		Enums.TILE_SETS.STONE: return tileSetStoneOffsetY
		Enums.TILE_SETS.DARK: return tileSetDarkOffsetY
	return 0
	
	
func isInBounds(value:int, max:int) -> bool:
	if value < 0 || value >= max:
		return false
	return true
	
	
func getMatchingPattern(x:int, y:int) -> String:
	var pattern:String = ""
	var isWall:bool = false
	
	if grid[y][x].has("isInside"):
		pattern += "in"
	pattern += "|"

	if checkisSideWalk(x, y):
		pattern += "swx"
	pattern += "|"
	
	if checkisSideWalk(x + 1, y):
		pattern += "swr"
	pattern += "|"
	
	if checkisSideWalk(x, y - 1):
		pattern += "swu"
	pattern += "|"
	
	if checkisSideWalk(x - 1, y):
		pattern += "swl"
	pattern += "|"
	
	if checkisSideWalk(x, y + 1):
		pattern += "swd"
	pattern += "|"
	
	if checkIsWall(x, y):
		pattern += "x"
		isWall = true
	pattern += "|"
	if checkIsWall(x + 1, y):
		pattern += "r"
	pattern += "|"
	if checkIsWall(x + 1, y - 1):
		pattern += "ru"
	pattern += "|"
	if checkIsWall(x, y - 1):
		pattern += "u"
	pattern += "|"
	if checkIsWall(x - 1, y - 1):
		pattern += "lu"
	pattern += "|"
	if checkIsWall(x - 1, y):
		pattern += "l"
	pattern += "|"
	if checkIsWall(x - 1, y + 1):
		pattern += "ld"
	pattern += "|"
	if checkIsWall(x, y + 1):
		pattern += "d"
	pattern += "|"
	if checkIsWall(x + 1, y + 1):
		pattern += "rd"
	return pattern
	

func getTilesetCoordinates(x:int, y:int) -> Vector2i:
	var offsetX:int = tileOffsetX
	var offsetY:int = tileOffsetY
	var tile:Dictionary = grid[y][x]
	
	# check if explored
	if  tile.has("explored") && tile.explored == false:
		return Vector2i(0,1) # return empty square
	elif !tile.has("explored"):
		tile.explored = false
		return Vector2i(0,1)
	
	# set offset
	if tile.has("tileSet"):
		offsetX += getOffsetX(tile.tileSet, tile.visible)
		offsetY += getOffsetY(tile.tileSet, tile.visible)
	
	if !tile.has("pattern"):
		tile.set("pattern", getMatchingPattern(x, y))
	var baseAtlasCoordinates:Vector2i = mathingPatternToAtlasCoordinates(tile.pattern)
	if !tile.has("baseAtlasX"):
		tile.baseAtlasX = baseAtlasCoordinates.x
	if !tile.has("baseAtlasY"):
		tile.baseAtlasY = baseAtlasCoordinates.y
	if !tile.isWall:
		offsetX = 0
		offsetY = 0
	return Vector2i(baseAtlasCoordinates.x + offsetX, baseAtlasCoordinates.y + offsetY)
		
		
func checkIsWall(x:int, y:int) -> bool:
	if !isInBounds(x, Statics.GRID_WIDTH) || !isInBounds(y, Statics.GRID_HEIGHT):
		return true
	var tile:Dictionary = grid[y][x] 
	if tile.has("isWall"):
		return tile.isWall
	return false
	
func checkisSideWalk(x:int, y:int) -> bool:
	if !isInBounds(x, Statics.GRID_WIDTH) || !isInBounds(y, Statics.GRID_HEIGHT):
		return true
	var tile:Dictionary = grid[y][x] 
	if tile.has("isInside"):
		return false
	if tile.has("isSidewalk"):
		return tile.isSidewalk
	return false


	
func updateFov(player_pos: Vector2, radius: int, grid: Array) -> void:
	var width = grid[0].size()
	var height = grid.size()

	# Clear previous visibility
	for y in range(height):
		for x in range(width):
			grid[y][x].visible = false

	for dy in range(-radius, radius + 1):
		for dx in range(-radius, radius + 1):
			var x = player_pos.x + dx
			var y = player_pos.y + dy

			if x < 0 or x >= width or y < 0 or y >= height:
				continue
			if Vector2(dx, dy).length() > radius:
				continue

			var line = getLine(player_pos.x, player_pos.y, x, y)
			for point in line:
				var px = int(point.x)
				var py = int(point.y)
				if px < 0 or px >= width or py < 0 or py >= height:
					break

				grid[py][px].visible = true
				grid[py][px].explored = true

				if grid[py][px].isWall:
					break  # Block vision behind the wall
	
	
func getLine(x0: int, y0: int, x1: int, y1: int) -> PackedVector2Array:
	var line = PackedVector2Array()
	var dx = abs(x1 - x0)
	var dy = -abs(y1 - y0)
	var sx = 1 if x0 < x1 else -1
	var sy = 1 if y0 < y1 else -1
	#var sx = x0 < x1 ? 1 : -1
	#var sy = y0 < y1 ? 1 : -1
	var err = dx + dy

	var x = x0
	var y = y0

	while true:
		line.append(Vector2(x, y))
		if x == x1 and y == y1:
			break
		var e2 = 2 * err
		if e2 >= dy:
			err += dy
			x += sx
		if e2 <= dx:
			err += dx
			y += sy
	return line
	
	
func mathingPatternToAtlasCoordinates(pattern: String) -> Vector2i:
	var parts = pattern.split("|")
	var x:bool = parts.has("x")
	var r:bool = parts.has("r")
	var ru:bool = parts.has("ru")
	var u:bool = parts.has("u")
	var lu:bool = parts.has("lu")
	var l:bool = parts.has("l")
	var ld:bool = parts.has("ld")
	var d:bool = parts.has("d")
	var rd:bool = parts.has("rd")
	
	var swx:bool = parts.has("swx")
	var swr:bool = parts.has("swr")
	var swu:bool = parts.has("swu")
	var swl:bool = parts.has("swl")
	var swd:bool = parts.has("swd")

	if !x:
		if swx && swr && !swu && !swl && swd:
			return Vector2i(1, 0)
		if swx && !swr && !swu && swl && swd:
			return Vector2i(2, 0)
		if swx && swr && swu && !swl && !swd:
			return Vector2i(1, 1)
		if swx && !swr && swu && swl && !swd:
			return Vector2i(2, 1)
		if swx && !swr && swu && !swl && swd && r:
			return Vector2i(3, 0)
		if swx && !swr && swu && !swl && swd && l:
			return Vector2i(4, 0)
		if swx && swr && !swu && swl && !swd && d:
			return Vector2i(3, 1)
		if swx && swr && !swu && swl && !swd && u:
			return Vector2i(4, 1)
		
		
		
		return Vector2i(0, 1)
		
	if x && r && u && l && d && ru && lu && ld && rd:
		return Vector2i(6, 0)
		
	if x && !r && !u && !l && !d && !ru && !lu && !ld && !rd:
		return Vector2i(6, 1)
		
	if x && r && u && l && d && !ru && !lu && !ld && !rd:
		return Vector2i(6, 2)
		
	if x && r && u && l && d && ru && lu && ld && !rd:
		return Vector2i(4, 0)
	if x && r && u && l && d && ru && lu && !ld && rd:
		return Vector2i(5, 0)
	if x && r && u && l && d && !ru && lu && ld && rd:
		return Vector2i(4, 1)
	if x && r && u && l && d && ru && !lu && ld && rd:
		return Vector2i(5, 1)
		
		
	if x && r && u && l && d && !ru && lu && !ld && !rd:
		return Vector2i(2, 2)
	if x && r && u && l && d && ru && !lu && !ld && !rd:
		return Vector2i(3, 2)
	if x && r && u && l && d && !ru && !lu && ld && !rd:
		return Vector2i(2, 3)
	if x && r && u && l && d && !ru && !lu && ld && !rd:
		return Vector2i(3, 3)
		
	## normal corners
	if x && r && !u && !l && d && rd:
		return Vector2i(0, 0)
	if x && !r && !u && l && d && ld:
		return Vector2i(1, 0)
	if x && r && u && !l && !d && ru:
		return Vector2i(0, 1)
	if x && !r && u && l && !d && lu:
		return Vector2i(1, 1)
		
	## outer walls
	if x && r && u && !l && d && rd && ru:
		return Vector2i(2, 0)
	if x && !r && u && l && d && ld && lu:
		return Vector2i(3, 0)
	if x && r && !u && l && d && rd && ld:
		return Vector2i(2, 1)
	if x && r && u && l && !d && ru && lu:
		return Vector2i(3, 1)
		
	# t-crosses
	if x && r && u && !l && d && !rd && !rd:
		return Vector2i(2, 4)
	if x && !r && u && l && d && !ld && !ld:
		return Vector2i(3, 4)
	if x && r && u && l && !d && !ru && !lu:
		return Vector2i(2, 5)
	if x && r && !u && l && d && !rd && !ld:
		return Vector2i(3, 5)
		
	if x && r && !u && !l && d && !rd:
		return Vector2i(4, 3)
	if x && !r && !u && l && d && !ld:
		return Vector2i(5, 3)
	if x && r && u && !l && !d && !ru:
		return Vector2i(4, 4)
	if x && !r && u && l && !d && !lu:
		return Vector2i(5, 4)
		
	if x && !r && !u && !l && d:
		return Vector2i(0, 2)
	if x && !r && u && !l && !d:
		return Vector2i(0, 3)
	if x && !r && u && !l && d:
		return Vector2i(1, 2)
	if x && r && !u && l && !d:
		return Vector2i(1, 3)
	if x && r && !u && !l && !d:
		return Vector2i(4, 2)
	if x && !r && !u && l && !d:
		return Vector2i(5, 2)
		
	return Vector2i(0, 1)

func getInsideTile(patter:String) -> Vector2i:
	return Vector2i(0, 1) 

func getSidewalkTile(patter:String) -> Vector2i:
	return Vector2i(0, 1) 
