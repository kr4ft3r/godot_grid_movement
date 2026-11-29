class_name MovementGrid

extends Node
const COLLISION_LAYERS = 8

signal movement_animation_started(body:GridBody, from:Vector2i, to:Vector2i, anim_length:float)
signal movement_animation_done(body:GridBody, from:Vector2i, to:Vector2i)
## Direction the body is looking at changed
signal body_facing_changed(body:GridBody, from:Vector2i, to:Vector2i)
## Attempt to move was stopped by fixed unwalkable grid tile
signal body_hit_obstacle(body:GridBody, obstacle_position:Vector2i)
## Attempt to move was stopped by collision with bodies
signal body_hit_bodies(body:GridBody, bodies:Array[GridBody], obstacle_position:Vector2i)

@export var cell_size:int = 32
# Default time it takes for bodies to travel one cell. Can scaled by body's `movement_animation_modifier`.
@export var movement_animation_duration:float
## Custom data layer name for determining if tile is walkable
@export var walkable_name:String = "walkable"
## Whether to set body's direction to zero after each move request's is processed. Disabling is recommended if you wish continuous motion or smooth movement when using event-driven action handling.
@export var auto_stop_after_move:bool
## Disable if you will do your own movement animation handling
@export var handle_movement_animation:bool = true
## List of overlapping tilemap layers that make this grid's world
@export var tilemaps:Array[TileMapLayer]

var _bodies:Array[GridBody]
var _layers:Array[Dictionary] = []

func _init() -> void:
	for i in range(COLLISION_LAYERS):
		_layers.append({})

func add_body(body:GridBody) -> void:
	_bodies.append(body)
	_update_layers(body, Vector2i.ZERO, false)
	
func _update_layers(body:GridBody, previous_pos:Vector2i, clear_previous:bool = true) -> void:
	if clear_previous:
		for i in range(COLLISION_LAYERS):
			var current_bitval = 1 << i
			if (body.collision_layer & current_bitval) != 0:
				if !_layers[current_bitval].has(previous_pos):
					return # though this shouldn't happen
				_layers[current_bitval][previous_pos].erase(body)
	for i in range(COLLISION_LAYERS):
		var current_bitval = 1 << i
		if (body.collision_layer & current_bitval) != 0:
			if !_layers[current_bitval].has(body.position):
					_layers[current_bitval][body.position] = [] # addr was empty, create array
			print("Appending "+body.id+" to layer "+str(current_bitval)+" at "+str(body.position));
			_layers[current_bitval][body.position].append(body)
	
func remove_body(body:GridBody) -> void:
	_bodies.erase(body)
	
## Request a body to move in given direction, handled in update function
func set_dir(body:GridBody, dir:Vector2i) -> void:
	body.movement_dir = dir
	
## Get coordinates of a cell adjecent to the given body that the body is facing
func get_facing_position(body:GridBody) -> Vector2i:
	return body.position + body.facing
	
## Get tilemap data at position of a tilemap selected by its index in the tilemaps array
func get_tile_data(position:Vector2i, tilemap_index:int = 0) -> TileData:
	return tilemaps[tilemap_index].get_cell_tile_data(position)

## Handle movements of bodies, call this in your game's loop. You may use delta param to scale animation time.
func update(delta:float) -> void:
	for body in _bodies:
		var anim_length = movement_animation_duration * body.movement_animation_modifier
		var anim_time_surplus:float = 0
		# Handle anim and stop update if anim in progress
		if body.animating_move:
			if handle_movement_animation && body.tween && body.tween.is_valid():
				var anim_remaining = anim_length - (body.tween.get_total_elapsed_time() + delta)
				body.tween.custom_step(delta)
				var anim_done = anim_remaining <= 0
				if anim_done:
					if anim_remaining < 0:
						anim_time_surplus = abs(anim_remaining)
				else:
					continue #TODO anim state should probably not be stopping updates
			else:
				continue #TODO anim state should probably not be stopping updates
				
		# Nothing to process if no movement
		if body.movement_dir.length() == 0: continue
		
		# Process movement request
		if body.facing != body.movement_dir:
			var prev_facing := body.facing
			body.facing = body.movement_dir
			body_facing_changed.emit(body, prev_facing, body.facing)
			print("facing set")
		if test_move(body, body.movement_dir):
			# Walkable test passed
			var body_collisions := test_move_body_collision(body, body.movement_dir)
			if body_collisions.size() > 0:
				print("bodies collided")
				body_hit_bodies.emit(body, body.position + body.movement_dir, body_collisions)
			else:
				# Collisions with bodies test passed
				body.animating_move = true
				var start_pos = body.position
				var target_pos := body.position + body.movement_dir
				if body.node:
					movement_animation_started.emit(body, start_pos, target_pos, anim_length)
					body.tween = create_tween()
					body.tween.pause()
					body.tween.tween_property(body.node, "global_position", Vector2(target_pos * cell_size) + Vector2.ONE * cell_size * .5, anim_length)
					body.tween.finished.connect(
						func() -> void:
							#print("tween finished")
							body.animating_move = false
							movement_animation_done.emit(body, start_pos, target_pos)
					)
					if anim_time_surplus > 0.0:
						body.tween.custom_step(anim_time_surplus)
					
				body.position = target_pos
				_update_layers(body, start_pos)
		else:
			print("not walkable")
			body_hit_obstacle.emit(body, body.position + body.movement_dir)
		if auto_stop_after_move:
			body.movement_dir = Vector2i.ZERO
		
func test_move(body:GridBody, dir:Vector2i) -> bool:
	for map in tilemaps:
		print("checking cell for "+str(body.position + dir))
		var tile_data := map.get_cell_tile_data(body.position + dir)
		print(str(tile_data))
		if tile_data == null or not tile_data.get_custom_data(walkable_name):
			return false

	return true

## Returns array of bodies occupying all the given body's collision mask
func test_move_body_collision(body:GridBody, dir:Vector2i) -> Array[GridBody]:
	var collisions:Array[GridBody] = []
	var target:= body.position + dir
	for i in range(COLLISION_LAYERS):
		var current_bitval:int = 1 << i
		
		if (body.collision_mask & current_bitval) != 0:
			print("checking mask layer "+str(current_bitval))
			if _layers[current_bitval].has(target):
				if _layers[current_bitval][target].size() > 0:
					print("Collisions found in layer "+str(current_bitval)+": "+str(_layers[current_bitval][target]))
					collisions.append_array(_layers[current_bitval][target])
					
	return collisions
				
