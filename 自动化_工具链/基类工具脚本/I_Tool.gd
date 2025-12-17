@tool
class_name I_Tool extends Node2D

var parent : I_Tool_Node

func _ready() -> void:
	if !Engine.is_editor_hint():
		queue_free()

## 初始化
func tool_init(tool_node : I_Tool_Node):
	parent = tool_node
