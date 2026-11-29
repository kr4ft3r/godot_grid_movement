class_name GridBody

extends RefCounted

var id:String
var position:Vector2i
var facing:Vector2i
var node:Node
## Bitmask of layers where this body is occupying space
var collision_layer:int
## Bitmask of layers with bodies that this body cannot share cell with
var collision_mask:int
var movement_animation_modifier:float = 1.0
var movement_dir:Vector2i
var animating_move:bool
var tween:Tween
## Position is in grid coordinates. Facing must be of length 1. Node is root visual representation of the body, may be null if none is needed.
func _init(_id:String, _position:Vector2i, _facing:Vector2i, _node:Node) -> void:
	if _facing.length() != 1:
		push_warning("Facing parameter must be of length 1, setting to RIGHT")
		_facing = Vector2i.RIGHT
	id = _id
	position = _position
	facing = _facing
	node = _node
