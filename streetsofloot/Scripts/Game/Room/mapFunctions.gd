class_name MapFunctions

class square:
	var _upperLeft:Vector2i
	var _lowerRight:Vector2i
	func _init(upperLeft:Vector2i, lowerRight:Vector2i) -> void:
		_upperLeft = upperLeft
		_lowerRight = lowerRight
	func getCenter() -> Vector2i:
		return Vector2i(_upperLeft.x + (_lowerRight.x - _upperLeft.x) * 0.5, _upperLeft.y + (_lowerRight.y - _upperLeft.y) * 0.5)
		
class circle:
	var _center:Vector2i
	var _coordinates:Array
	func _init(center:Vector2i, radius:int) -> void:
		_center = center
		_coordinates = []
		_calculateCircle(radius)
		
	func _calculateCircle(radius:int) -> void:
		for x in range(_center.x - radius, _center.x + radius):
			for y in range(_center.y - radius, _center.y + radius):
				if abs((x - _center.x) ** 2 + (y - _center.y) ** - radius ** 2) < 1.5:
					_coordinates.append(Vector2i(x,y))


var f:functions = functions.new()
var rng:RandomNumberGenerator = RandomNumberGenerator.new()

func getDefaultTile() -> Dictionary:
	return {
		"explored": false,
		"tileSet": Enums.TILE_SETS.PLASTER,
		"isWall": false
	}


func opositeDirection(direction:Enums.DIRECTIONS) -> Enums.DIRECTIONS:
	if direction == Enums.DIRECTIONS.RIGHT:
		return Enums.DIRECTIONS.LEFT
	elif direction == Enums.DIRECTIONS.UP:
		return Enums.DIRECTIONS.DOWN
	elif direction == Enums.DIRECTIONS.LEFT:
		return Enums.DIRECTIONS.RIGHT
	else:
		return Enums.DIRECTIONS.UP


func intToDir(i:int) -> Enums.DIRECTIONS:
	if i == 0:
		return Enums.DIRECTIONS.RIGHT
	elif i == 1:
		return Enums.DIRECTIONS.UP
	elif i == 2:
		return Enums.DIRECTIONS.LEFT
	else:
		return Enums.DIRECTIONS.DOWN


func _randomDir() -> Enums.DIRECTIONS:
	var i:int = randi_range(0, 3)
	return intToDir(i)
		
		
func _randomOtherDir(previonsDirection:Enums.DIRECTIONS) -> Enums.DIRECTIONS:
	var i:int = 0
	if previonsDirection == Enums.DIRECTIONS.RIGHT || previonsDirection == Enums.DIRECTIONS.LEFT:
		i = 1 if f.chance(50) else 3
	else:
		i = 0 if f.chance(50) else 2
		
	while intToDir(i) == previonsDirection:
		if previonsDirection == Enums.DIRECTIONS.RIGHT || previonsDirection == Enums.DIRECTIONS.LEFT:
			i = 1 if f.chance(50) else 3
		else:
			i = 0 if f.chance(50) else 2
	return intToDir(i)
		
		
func getRow() -> Array:
	var row:Array = []
	#row.resize(Statics.GRID_WIDTH)
	#row.fill(f.copyDictionary(getDefaultTile()))
	for x in range(Statics.GRID_WIDTH):
		row.append(getDefaultTile())
	return row

		
func _generateBaseMap() -> Array:
	var grid:Array = []
	for y in range(Statics.GRID_HEIGHT):
		grid.append(getRow())
	#grid.resize(Statics.GRID_HEIGHT)
	#grid.fill(getRow())
	return grid


func _spawnCityMap(map:Array) -> Array:
	
	var squares:Array = divideMap(map)
	var chance:int = 100
	for sq in squares:
		if f.chance(chance):
			if _drawHouse(map, sq):
				chance -= 10
	return map


func _getBaseRoomType(mapType:Enums.MAP_TYPES) -> Enums.TILE_SETS:
	if mapType == Enums.TILE_SETS.BRICK:
		return Enums.roomType.city
	if mapType == Enums.mapType.park:
		return Enums.roomType.rock
	if mapType == Enums.mapType.sewer:
		return Enums.roomType.brick
	return Enums.roomType.brick


func spawnMap(mapType:Enums.MAP_TYPES) -> Array:
	var map:Array = _generateBaseMap()
	if mapType == Enums.MAP_TYPES.CITY:
		drawCityBuildings(map)
		#_spawnCityMap(map)
	return map
	
	
func drawCityBuildings(map:Array) -> bool:
	var squares:Array = []
	squares.append(square.new(Vector2i(0,0), Vector2i(Statics.GRID_WIDTH, Statics.GRID_HEIGHT)))
	for i in range(3):
		if i == 0:
			splitRoom(squares, Enums.DIRECTIONS.UP)
		elif i == 1 || i == 2:
			splitRoom(squares, Enums.DIRECTIONS.RIGHT)
	
	var chance:int = 100
	
	squares.shuffle()
	for sq:square in squares:
		if !f.chance(chance):
			continue
			
		var width:int = sq._lowerRight.x - sq._upperLeft.x
		var height:int = sq._lowerRight.y - sq._upperLeft.y
		var center:Vector2 = Vector2(sq._upperLeft.x + (width * 0.5), sq._upperLeft.y + (height * 0.5)) 
		var parrent:square = drawCityBuildingRoom(map, sq, true)
		drawInnerWalls(map, sq, parrent)
		#drawCityBuildingRoom(map, sq, false, parrent)
		
		chance -= 10
	return true
	
func drawWallInCityBuilding(wallDirection:Enums.DIRECTIONS, map:Array, center:Vector2i, parrent:square) -> void:
	var i:int
	var j:int
	if wallDirection == Enums.DIRECTIONS.LEFT:
		i = parrent._upperLeft.x
		j = center.x
	elif wallDirection == Enums.DIRECTIONS.RIGHT:
		i = center.x
		j = parrent._lowerRight.x
	elif wallDirection == Enums.DIRECTIONS.UP:
		i = parrent._upperLeft.y
		j = center.y
	elif wallDirection == Enums.DIRECTIONS.DOWN:
		i = center.y
		j = parrent._lowerRight.y
	var len:int = j - i
	var doorPosition:int = f.randomIntInRange(1, len - 1)
	var rangeFrom = 1 if wallDirection == Enums.DIRECTIONS.LEFT || wallDirection == Enums.DIRECTIONS.UP else 0
	var rangeTo = len + 1 if wallDirection == Enums.DIRECTIONS.LEFT || wallDirection == Enums.DIRECTIONS.UP else len
	
	for n in range(rangeFrom, rangeTo):
		if n == doorPosition:
			continue

		if wallDirection == Enums.DIRECTIONS.LEFT || wallDirection == Enums.DIRECTIONS.RIGHT:
			map[center.y][i + n].isWall = true
		else:
			map[i + n][center.x].isWall = true
	
	
func ensureCorners(point:Vector2i) -> Vector2i:
	if point.x < 2:
		point.x = 2
	if point.y < 2:
		point.y = 2
	if point.x > Statics.GRID_WIDTH - 3:
		point.x = Statics.GRID_WIDTH - 3
	if point.y > Statics.GRID_HEIGHT - 3:
		point.y = Statics.GRID_HEIGHT - 3
	return point
	
func drawCityBuildingRoom(map:Array, sq:square, isParrent:bool, parrent:square = null) -> square:
	var upperLeft:Vector2i
	var lowerRight:Vector2i
	var roomWidth:int = f.randomIntInRange(8,14)
	var roomHeight:int = f.randomIntInRange(8,14)
	
	var width:int = sq._lowerRight.x - sq._upperLeft.x
	var height:int = sq._lowerRight.y - sq._upperLeft.y
	var center:Vector2 = Vector2(sq._upperLeft.x + (width * 0.5), sq._upperLeft.y + (height * 0.5))
	
	if isParrent:
		roomWidth = f.randomIntInRange(12,24)
		roomHeight = f.randomIntInRange(12,24)

	var x = center.x - (roomWidth * 0.5)
	var y = center.y - (roomHeight * 0.5)
	upperLeft = ensureCorners(Vector2i(f.randomIntInRange(x - 2, x + 2), f.randomIntInRange(y - 2, y + 2)))
	
	if upperLeft.x + roomWidth > sq._lowerRight.x - 2: # Statics.GRID_WIDTH - 2:
		roomWidth -= 2
	if upperLeft.y + roomHeight > sq._lowerRight.y - 2: # Statics.GRID_HEIGHT - 2:
		roomHeight -= 2
	
	lowerRight = ensureCorners(Vector2i(upperLeft.x + roomWidth, upperLeft.y + roomHeight))
	
	for yy in range(roomHeight):
		for xx in range(roomWidth):
			var _x = upperLeft.x + xx
			var _y = upperLeft.y + yy
			if (xx == 1 || xx == roomWidth - 1) && yy != 0 && yy != roomHeight - 1:

				if isValidPosition(map, Vector2i(_x ,_y)):
					print_debug("_x: " + str(_x) + ", _y:" + str(_y))
					
					map[_y][_x].isWall = true
			elif (yy == 1 || yy == roomHeight - 1) && xx != 0 && xx != roomWidth - 1:

				if isValidPosition(map, Vector2i(_x ,_y)):
					print_debug("_x: " + str(_x) + ", _y:" + str(_y))
					
					map[_y][_x].isWall = true
			elif yy == 0 || yy == roomHeight - 1 || xx == 0 || xx == roomWidth - 1:

				if isValidPosition(map, Vector2i(_x ,_y)):
					map[_y][_x].isSidewalk = true
			else:
				if isValidPosition(map, Vector2i(_x ,_y)):
					print_debug("_x: " + str(xx) + ", _y:" + str(yy))
					map[_y][_x].isInside = true
				
	if isValidPosition(map, Vector2i(lowerRight.x - 1 ,lowerRight.y - 1)):
		map[lowerRight.y - 1][lowerRight.x - 1].isWall = true
				
	var doorDirection:Enums.DIRECTIONS = _randomDir()
	var doorPosition:int = 4
	if doorDirection == Enums.DIRECTIONS.RIGHT || doorDirection ==  Enums.DIRECTIONS.LEFT:
		doorPosition = upperLeft.y + 2 + f.randomIntInRange(0, roomHeight - 4)
		if doorDirection ==  Enums.DIRECTIONS.RIGHT:
			map[doorPosition][lowerRight.x - 1].isWall = false
			map[doorPosition][lowerRight.x - 1].isDoor = true
		else:
			map[doorPosition][upperLeft.x + 1].isWall = false
			map[doorPosition][upperLeft.x + 1].isDoor = true
			
	else:
		doorPosition = upperLeft.x + 2 + f.randomIntInRange(0, roomWidth - 4)
		if doorDirection ==  Enums.DIRECTIONS.DOWN:
			map[lowerRight.y - 1][doorPosition].isWall = false
			map[lowerRight.y - 1][doorPosition].isDoor = true
		else:
			map[upperLeft.y + 1][doorPosition].isWall = false
			map[upperLeft.y + 1][doorPosition].isDoor = true
	if isParrent:
		return square.new(upperLeft, lowerRight)
	return parrent
	
	
func drawInnerWalls(map:Array, sq:square, parrent:square) -> void:
	var firstWallDirection:Enums.DIRECTIONS = _randomDir()
	var otherWallDirection:Enums.DIRECTIONS = _randomOtherDir(firstWallDirection)
	var center:Vector2i = Vector2i(parrent.getCenter().x + f.randomIntInRange(- 3, 3), parrent.getCenter().y + f.randomIntInRange(- 3, 3))
	drawWallInCityBuilding(firstWallDirection, map, center, parrent)
	drawWallInCityBuilding(otherWallDirection, map, center, parrent)
	
	
func _drawHouse(map:Array, sqr:square) -> bool:
	var upperLeft:Vector2i = Vector2i(sqr._upperLeft.x + 1, sqr._upperLeft.y + 1)
	var lowerRight:Vector2i = Vector2i(sqr._lowerRight.x - 1, sqr._lowerRight.y - 1)
	
	if lowerRight.x - upperLeft.x <= 3 || lowerRight.y - upperLeft.y <= 3:
		return false

	var height:int = rng.randi_range(3, lowerRight.x - upperLeft.x)
	var width:int = rng.randi_range(3, lowerRight.y - upperLeft.y)
	var doorDirection:Enums.DIRECTIONS = _randomDir()
	
	for y in range(height):
		for x in range(width):
			if (x == 1 || x == width - 1) && y != 0 && y != height - 1:
				var _x = upperLeft.x + x
				var _y = upperLeft.y + y
				if isValidPosition(map, Vector2i(_x ,_y)):
					print_debug("_x: " + str(_x) + ", _y:" + str(_y))
					
					map[_y][_x].isWall = true
			elif (y == 1 || y == height - 1) && x != 0 && x != width - 1:
				var _x = upperLeft.x + x
				var _y = upperLeft.y + y
				if isValidPosition(map, Vector2i(_x ,_y)):
					print_debug("_x: " + str(_x) + ", _y:" + str(_y))
					
					map[_y][_x].isWall = true
			else:
				print_debug("_x: " + str(x) + ", _y:" + str(y))
			#if x == 0 || x == width - 1 || y == 0 || y == height - 1:
			#	var _x = upperLeft.x + x
			#	var _y = upperLeft.y + y
			#	if isValidPosition(map, Vector2i(_x ,_y)):
			#		print_debug("_x: " + str(_x) + ", _y:" + str(_y))
			#		
			#		map[_y][_x].isWall = true
			#else:
			#	print_debug("x: " + str(x) + ", y:" + str(y) + " is not a wall")
	return true


func divideMap(map:Array) -> Array:
	var squares = []
	var sq = square.new(Vector2i(0,0), Vector2i(Statics.GRID_WIDTH, Statics.GRID_HEIGHT))
	squares.append(sq)
	var splits:int = rng.randi_range(4,7)
	for i in range(splits):
		if i == 0:
			splitRoom(squares, Enums.DIRECTIONS.UP)
		elif i == 1 || i == 2:
			splitRoom(squares, Enums.DIRECTIONS.RIGHT)
		else:
			squares.shuffle()
			splitRoom(squares, _randomDir())
	return squares


func splitRoom(squares:Array, direction:Enums.DIRECTIONS) -> Array:
	var sqr:square = squares.pop_front()
	var divider:float = rng.randf_range(0.3, 0.7)
	if direction == Enums.DIRECTIONS.RIGHT || direction == Enums.DIRECTIONS.LEFT:
		var length:int = sqr._lowerRight.x - sqr._upperLeft.x
		var half:int = length * divider
		squares.append(square.new(sqr._upperLeft, Vector2i(sqr._upperLeft.x + half, sqr._lowerRight.y)))
		squares.append(square.new(Vector2i(sqr._upperLeft.x + half + 1, sqr._upperLeft.y), sqr._lowerRight))
	else:
		var length:int = sqr._lowerRight.y - sqr._upperLeft.y
		var half:int = length * divider
		squares.append(square.new(sqr._upperLeft, Vector2i(sqr._lowerRight.x, sqr._upperLeft.y + half)))
		squares.append(square.new(Vector2i(sqr._upperLeft.x, sqr._upperLeft.y + half + 1), sqr._lowerRight))
	return squares


func isValidPosition(map:Array, point:Vector2i) -> bool:
	if point.x < 0:
		return false
	if point.y < 0:
		return false
	if point.y >= Statics.GRID_HEIGHT:
		return false
	if point.x >= Statics.GRID_WIDTH:
		return false
	return true
	
