@tool
class_name I_Tool_Node extends Node2D

signal data_change(data : I_Tool_Data_List)

@export var data_path_map : Dictionary[String, String] = {}
@export var register_comp_map : Dictionary[String, I_Tool_Component]

func _ready() -> void:		
	if Engine.is_editor_hint():
		工具初始化 = true
		check_tool_init()
	
	_init_data()

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		check_is_change()
		check_tool_init()
		check_is_comp_init()

## 初始化数据组件
func init_tool_data(node : Node):
	var children = node.get_children()
	for child in children:
		if child is I_Tool_Component:
			child._bind_comp(self)
			var key = child.unique_name
			register_comp_map[key] = child
		init_tool_data(child)

## 数据包使用
func init_comp():
	for tool_data in register_comp_map.values():
		tool_data._init_comp()

## 数据导入
func load_data() -> bool:
	var data : I_Tool_Data_List = load_mode()
	
	if data:
		print("正在加载数据包, 总共: ", data.data_map.size(), "个数据包")
		for register_name in data.data_map.keys():
			if register_comp_map.has(register_name):
				var comp_data = data.data_map[register_name]
				register_comp_map[register_name]._import_data(comp_data)
		return true
	return false

## 数据加载
func load_mode() -> I_Tool_Data_List:
	var data : I_Tool_Data_List
	if Engine.is_editor_hint():
		data = load(parse_data_path())
	else:
		data = load(parse_data_path())
		
	if data:
		print("✅ 数据表加载成功: ", data.id_name)
		data_change.emit(data)
	else:
		print("❌ 没有找到数据")

	return data

## 数据表打包
func _export_data_list() -> I_Tool_Data_List:
	var id_name : String = parse_data_name()
	if id_name == "":
		print("❌ 名字为空, 无法导出")
		return null
	
	var data = I_Tool_Data_List.new()
	data.id_name = id_name
	return data

## 路径解析
func parse_data_path() -> String:
	var data_name = parse_data_name()
	var data_path = check_data_path(data_name)
	if data_path == "":
		print("❌ 没有", data_name, "样式, 找不到路径")	
	
	return data_path

## 选择解析
func parse_data_name() -> String:
	return ""

## 检索路径
func check_data_path(id_name : String) -> String:
	if data_path_map.has(id_name):
		return data_path_map[id_name]
	else:
		return ""

## 路径注册
func register_data_path(id_name : String, data_path : String):
	if !data_path_map.has(id_name):
		data_path_map[id_name] = ""
	
	data_path_map[id_name] = data_path

@export_category("测试区")
@export var is_change : bool = false

@export var 工具初始化 : bool = false
@export var 组件绑定 : bool = false

func check_is_comp_init():
	if !组件绑定:
		return
	init_tool_data(self)
	
	print("🔄 初始化组件开始: ")
	for comp : I_Tool_Component in register_comp_map.values():
		print("组件: ", comp.unique_name)
	print("✅ 组件初始化完成")
	
	组件绑定 = false

func check_is_change():
	if !is_change:
		return 
	
	init_tool_data(self)
	_init_data()
	
	is_change = false

## 工具初始化(手动)
func check_tool_init():
	if !工具初始化:
		return 
	
	print("🔄 工具正在初始化")
	
	var children = get_children()
	for child in children:
		if child is I_Tool:
			child.tool_init(self)
			print("工具: ", child.name, " 初始化完成")

	print("✅ 工具初始化完成")
	
	工具初始化 = false
	
## 初始化(自动)	
func _init_data():
	vaild_check()
	
	
	print("🔄 开始加载")
	if !load_data():
		print("❌ 加载失败， 终止")
		
		use_current_data()
	else:
		print("✅ 加载完成")
	
	print("🔄 开始初始化")
	## 动态赋值
	init_comp()
	print("✅ 初始化完成")
	print("")

func _change():
	is_change = true
	check_is_change()

func use_current_data():
	print("🔄 数据路径为空， 改用当前数据")
	for comp_data : I_Tool_Component in register_comp_map.values():
		comp_data._save_cur_data()
	print("✅ 当前数据加载完成")

func vaild_check():
	var comp_map : Dictionary[I_Tool_Component, bool]
	for comp_data in register_comp_map.values():
		if comp_map.has(comp_data):
			print("❌ 组件表数据非法， 进行重置")
			组件绑定 = true
			register_comp_map = {}
			check_is_comp_init()
			return 
		else:
			comp_map[comp_data] = true
