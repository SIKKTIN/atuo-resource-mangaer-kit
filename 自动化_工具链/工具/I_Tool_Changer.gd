@tool
class_name I_Tool_Changer extends I_Tool

@export var data : I_Tool_Data_List

var bind_data_list : Array[I_Tool_Basic_Data]

@export_category("自动注册属性")
@export var register_comp_map : Dictionary[String, I_Tool_Component]
@export var bind_data_map : Dictionary[String, I_Tool_Basic_Data]

var cur_index : int = 0

@export_category("操作")
@export var 修改 : bool
@export var 查询 : bool
@export var 取消 : bool
@export var 清空 : bool

var reserve_confirm_again : bool = false

func tool_init(tool_node : I_Tool_Node):
	super(tool_node)
	if !tool_node.data_change.is_connected(on_data_change):
		tool_node.data_change.connect(on_data_change)

func on_data_change(new_data : I_Tool_Data_List):
	data = new_data
	print("✅ ", name ," 绑定新数据: ", data.id_name)
	
	if !auto_register_comp_map():
		print("❌ 注册失败, 终止操作")
		return
	auto_register_bind_data_map()
	
	if bind_data_map.size() != register_comp_map.size():
		print("❌ 数据不适配或者未保存， 需要重新保存")

func _process(_delta: float) -> void:
	check_handle()
	pass

func check_handle():
	if 修改:
		if reserve_confirm_again:
			_change()
			reserve_confirm_again = false
			print("")
			parent._change()
		else:
			reserve_confirm_again = true
			print("🔄 再次确定是否对数据: ", data.id_name, " 进行保存操作")
			print("⚠️ 该操作将使用当前绑定数据覆盖data文件")
			print("再次点击保存则进行操作， 点击取消撤销操作")
			
		修改 = false
		
		
	
	if 查询:
		_check()
		查询 = false

	if 取消:
		reserve_confirm_again = false
		取消 = false
		print("✅ 操作已取消")

	if 清空:
		data = null
		register_comp_map.clear()
		bind_data_map.clear()
		
		清空 = false
		print("✅ 清空完成")

func _check():
	if !auto_register_comp_map():
		print("❌ 注册失败, 终止操作")
		return
	auto_register_bind_data_map()
	
	if bind_data_map.size() != register_comp_map.size():
		print("❌ 数据不适配或者未保存， 需要重新保存")
	
	data_debug()
	
func _change():
	## 注册组件表
	if !auto_register_comp_map():
		print("❌ 注册失败, 终止操作")
		return
		
	## 注册数据包
	auto_register_bind_data_map()
	
	if register_comp_map.size() != bind_data_map.size():
		print("⚠️ 数据包不完整， 部分数据组件没有数据包")
	
	var handle_count : int = 0
	for key_name in register_comp_map.keys():
		var comp_data : I_Tool_Component = register_comp_map[key_name]
		if bind_data_map.has(key_name):
			var bind_data : I_Tool_Basic_Data = bind_data_map[key_name]
			_parse_comp_data(bind_data, comp_data)
			handle_count += 1
		else:
			print("⚠️ ", key_name, " 组件没有数据包, 固定属性")
	print("✅ 数据包修改完成， 共修改: ", handle_count, "个数据包")
	
	var clear_count = valid_check()
	print("✅ 清理数据表", clear_count, "个非法数据")
	
	print("✅ 修改完成")
	
func _save():
	if !auto_register_comp_map():
		print("❌ 注册失败, 终止操作")
		return
		
	## 注册已有的绑定数据
	auto_register_bind_data_map()
	
	## 过滤掉无效的路径
	for key_name in bind_data_map.keys():
		if !register_comp_map.has(key_name):
			bind_data_map.erase(key_name)
			#data.auto_register_data_path_map.erase(key_name)
	
	## 匹配模块，查询缺失数量
	var less_comp_map : Dictionary[String, I_Tool_Component] = {}
	var less_count : int = 0
	
	for key_name in register_comp_map.keys():
		var comp_data : I_Tool_Component = register_comp_map[key_name]
		if bind_data_map.has(key_name):
			var bind_data : I_Tool_Basic_Data = bind_data_map[key_name]
			_parse_comp_data(bind_data, comp_data)
		else:
			less_count += 1
			less_comp_map[key_name] = register_comp_map[key_name]
	
	## 添加新绑定模块
	if less_count > 0:
		if less_count != bind_data_list.size():
			print("🔄 存储单元不够， 需要添加", less_count ,"空白存储单元")
			print("❌ 存储数据单元不够， 无法保存")
			return 
		else:
			print("✅ 存储单元添加完成, 绑定存储单元共计: ", less_count, "个")
	
	
	var blank_data_list : Array[I_Tool_Basic_Data] = []
	
	var bind_old_data_count : int = 0
	
	for bind_data in bind_data_list:
		var key = bind_data.unique_name
		if key != "" and less_comp_map.has(key):
			data.data_map[key] = bind_data
			less_comp_map.erase(key)
			bind_old_data_count += 1
			
			print("数据已有初始值: ", key)
		else:
			blank_data_list.append(bind_data)
	
	if bind_old_data_count != 0:
		print("✅ 以上共有", bind_old_data_count, "个数据已经有写入值， 直接绑定该值")
	
	var index = 0
	
	if less_comp_map.size() == blank_data_list.size():
		print("✅ 空白数据单元匹配完成， 将进行赋值， 共有: ", blank_data_list.size(), "个数据")
	else:
		print("❌ 空白数据单元匹配失败， 终止")
		return 
	
	for comp_data : I_Tool_Component in less_comp_map.values():
		var bind_data : I_Tool_Basic_Data = blank_data_list[index]
		_parse_comp_data(bind_data, comp_data)
		
		var key = bind_data.unique_name
		data.data_map[key] = bind_data 
	
		index += 1
	

	print("✅ 新绑定数据添加完成", "总共:", less_comp_map.size(), "个， 分别为: ", less_comp_map.values())
		
	var clear_count = valid_check()
	print("✅ 清理", clear_count, "个非法数据")
		
	bind_data_list = []
	auto_register_bind_data_map()
		
	print("✅ 保存完成")
	pass

## 合法性检测
func valid_check() -> int:
	var count : int = 0
	for key in data.data_map.keys():
		var basic_data : I_Tool_Basic_Data = data.data_map[key]
		if basic_data.unique_name != key:
			data.data_map.erase(key)
			count += 1
	return count

## 数据包修改
func _parse_comp_data(bind_data : I_Tool_Basic_Data, comp_data : I_Tool_Component):
	bind_data.unique_name = comp_data.unique_name
	bind_data.position = comp_data.position
	bind_data.rotation = comp_data.rotation
	bind_data.scale = comp_data.scale
	
	var extra_dict = comp_data._parse_extra_data_map()
	bind_data.extra_data_map = extra_dict
	pass

## 数据组件注册
func auto_register_comp_map() -> bool:
	register_comp_map = {}
	
	var go = get_parent()
	if go is I_Tool_Node:
		register_comp_map = go.register_comp_map
		print("✅ 数据组件自动注册完成， 共注册: ", register_comp_map.size(), "个组件数据")
		return true
	else:
		print("❌ 自动注册失败， 父类类型错误")
		return false

## 数据包注册
func auto_register_bind_data_map():
	bind_data_map = {}
	
	#var success_count : int = 0
	
	for bind_data : I_Tool_Basic_Data in data.data_map.values():
		var key = bind_data.unique_name
		bind_data_map[key] = bind_data
		
	print("✅ 数据包自动注册完成， 共注册: ", data.data_map.size(), "个数据包")
		
## 信息打印
func data_debug():
	for bind_data : I_Tool_Basic_Data in bind_data_map.values():
		print("名字: ", bind_data.unique_name)
		print("位置: ", bind_data.position)
		print("旋转: ", bind_data.rotation)
		print("缩放: ", bind_data.scale)
		print("额外信息: ", bind_data.extra_data_map)
		print("")
	
	print("✅ 信息查询完成")
