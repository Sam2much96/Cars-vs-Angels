extends Node

# Follows the Player Objects  + An Offset

@export var player_path: NodePath
@export var offset: Vector3 = Vector3()

@onready var player = null

func _ready():
	if player_path != null:
		player = get_node(player_path)

func _process(delta):
	if player:
		self.position = player.position + offset
