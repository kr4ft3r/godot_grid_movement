class_name MovementGrid

extends Node

signal movement_animation_started(body:GridBody, from:Vector2i, to:Vector2i, anim_length:float)
signal movement_animation_done(body:GridBody, from:Vector2i, to:Vector2i)
## Direction the body is looking at changed
signal body_facing_changed(body:GridBody, from:Vector2i, to:Vector2i)

@export var cell_size:int = 32
@export var movement_animation_duration:float
## Custom data layer name for determining if tile is walkable
@export var walkable_name:String = "walkable"
## Whether to set body's direction to zero after each move request's is processed. Disabling is recommended if you wish continuous motion or smooth movement when using event-driven action handling.
@export var auto_stop_after_move:bool
## List of overlapping tilemap layers that make this grid's world
@export var tilemaps:Array[TileMapLayer]

var _bodies:Array[GridBody]

func add_body(body:GridBody) -> void:
	_bodies.append(body)
	
func set_dir(body:GridBody, dir:Vector2i) -> void:
	body.movement_dir = dir

func update() -> void:
	for body in _bodies:
		if body.animating_move: continue #TODO this should not decide
		if body.movement_dir.length() == 0: continue
		if body.facing != body.movement_dir:
			var prev_facing := body.facing
			body.facing = body.movement_dir
			body_facing_changed.emit(body, prev_facing, body.facing)
			print("facing set")
		if test_move(body, body.movement_dir):
			body.animating_move = true
			var target_pos := body.position + body.movement_dir
			if body.node:
				var anim_length = movement_animation_duration * body.movement_animation_modifier
				movement_animation_started.emit(body, body.position, target_pos, anim_length)
				var tween := create_tween()
				tween.tween_property(body.node, "global_position", Vector2(target_pos * cell_size) + Vector2.ONE * cell_size * .5, anim_length)
				tween.finished.connect(
					func() -> void:
						print("tween finished")
						body.animating_move = false
						movement_animation_done.emit(body, body.position, target_pos)
				)
				
			body.position = target_pos
		else:
			print("test move failed")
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
