@tool
class_name I_Tool_Component extends Node2D

@export var unique_name : String = ""

var parent : I_Tool_Node

## 数据组件绑定
func _bind_comp(tool_node : I_Tool_Node):
	parent = tool_node

## 数据信息解析
func _parse_extra_data_map() -> Dictionary:
	var null_dict : Dictionary
	return null_dict

## 初始化组件
func _init_comp():
	pass

## 数据包导入
func _import_data(data : I_Tool_Basic_Data):
	position = data.position
	rotation = data.rotation
	scale = data.scale
	
## 数据包注册
func _export_data() -> I_Tool_Basic_Data:
	var data = I_Tool_Basic_Data.new()
	data.unique_name = unique_name
	data.position = position
	data.rotation = rotation
	data.scale = scale
	data.extra_data_map = _parse_extra_data_map()
	return data
	
## 保存当前数据
func _save_cur_data():
	pass
