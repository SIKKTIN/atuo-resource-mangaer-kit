@tool 
class_name I_Tool_Saver extends I_Tool

@export_category("操作")
@export var 保存当前数据 : bool = false
@export var 取消 : bool = false
var reserve_confirm_again : bool = false

@export var 保存根文件夹路径 : String = "res://Enemies/01_Map/草原/灌木/测试/"


@export_category("子文件夹名称配置")
@export var 子文件名称自动注册 : bool = true
@export var 自定义子文件夹名称 : String = ""

var 子文件夹名称 : String = ""

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		check_handle()

## 文件名处理
func file_name_handle():
	if 子文件名称自动注册:
		子文件夹名称 = parent.parse_data_name()
	else:
		子文件夹名称 = 自定义子文件夹名称

## 操作处理
func check_handle():
	if 保存当前数据:
		
		if reserve_confirm_again:
			_save()
			reserve_confirm_again = false
			
			print("")
			parent._change()
		else:
			reserve_confirm_again = true		
				
			file_name_handle()
				
			var data_map_path : String = 保存根文件夹路径 + 子文件夹名称 + "/" + parent.parse_data_name() + ".tres"
			
			print("🔄 再次确定是否将当前: ", get_parent().name, " 的数据保存到文件夹中")
			print("⚠️ 保存路径为: ", 保存根文件夹路径)
			print("⚠️ 文件夹名为: ", 子文件夹名称)
			print("⚠️ 保存数据表名为: ", parent.parse_data_name())
			print("⚠️ 数据表路径为: ", data_map_path)
			var last_data_path = parent.check_data_path(parent.parse_data_name())
			if last_data_path != "":
				if last_data_path != data_map_path:
					print("❗ 该数据表名称已经存在, 对应数据路径为： ", last_data_path)
					print("❗ 再次点击将遗弃之前的数据表, 并覆盖此路径")
				else:
					print("⚠️ 该数据表名称已经存在， 将对数据表内容进行更替")
			
			print("")
			
			print("⚠️ 保存数据包有:")
			
			var save_path : String = 保存根文件夹路径 + 子文件夹名称 + "/"
			
			for comp in parent.register_comp_map:
				print("数据包： ", comp + "_Data", "  保存路径为: ", save_path)
			print("再次点击保存则进行操作， 点击取消撤销操作")
		
		保存当前数据 = false
		pass
	
	if 取消:
		reserve_confirm_again = false
		print("✅ 操作已取消")
		取消 = false


## 保存数据
func _save():
	var sub_folder_path = _get_valid_path(保存根文件夹路径 + 子文件夹名称 + "/")
	var save_folder_path : String = 保存根文件夹路径 + 子文件夹名称 + "/"
	
	if sub_folder_path == "":
		print("❌ 文件路径为空")
		return

	if not _create_folder(sub_folder_path):
		print("创建文件夹失败：", sub_folder_path)
		return
	else:
		print("✅ 文件夹创建成功")
		
		print("🔄 正在进行数据表存储, 路径为: ", save_folder_path)
		var data_map = _save_data_list(save_folder_path)
		if !data_map:
			print("❌ 数据表存储失败, 终止存储")
			return
		else:
			print("✅ 数据表保存成功")
		
		print("🔄 正在进行数据包存储, 路径为: ", save_folder_path)
		
		var save_data_list : Array[I_Tool_Basic_Data] = []
		
		for comp_data in parent.register_comp_map.values():
			var data : I_Tool_Basic_Data =  _save_data_package(save_folder_path, comp_data)
			if data:
				save_data_list.append(data)
		
		print("✅ 数据包保存完成, 共保存: ", save_data_list.size(), "个文件")
			
		print("🔄 正在将数据包绑定到数据表里")
		
		var bind_count : int = 0
		for pack_data in save_data_list:
			var key_name = pack_data.unique_name
			data_map.data_map[key_name] = pack_data
			print("数据： ", pack_data.unique_name, " 绑定完成")
			bind_count += 1
		print("✅ 数据表绑定完成, 新绑定: ", bind_count, "个数据包.", "目前共有数据包: ", data_map.data_map.size(), "个")
		
		if ResourceSaver.save(data_map, save_folder_path + data_map.id_name + ".tres") != OK:
			print("❌ 数据表更新失败：")
		
		_refresh_file_system()
	
## 保存数据包
func _save_data_package(folder_path: String, comp_data : I_Tool_Component) -> I_Tool_Basic_Data:
	var unique_name : String = comp_data.unique_name
	var file_name : String = unique_name + "_Data" 
	
	var file_path : String = folder_path + file_name + ".tres"
	if ResourceLoader.exists(file_path):
		print("⭕ 文件已存在, 跳过生成: ", file_path)
		return null
	
	var reserve_data = comp_data._export_data()
	if ResourceSaver.save(reserve_data, file_path) != OK:
		print("❌ 生成数据失败：", file_path)
		return null
	else:
		print("✅ 数据包: ",unique_name, "保存完成.")
		return ResourceLoader.load(file_path)

## 保存数据表
func _save_data_list(folder_path: String) -> I_Tool_Data_List:
	var data_name : String = parent.parse_data_name()
	var file_path: String = folder_path + data_name + ".tres" 
	
	var data_list : I_Tool_Data_List
	if ResourceLoader.exists(file_path):
		data_list = ResourceLoader.load(file_path)
		if !data_list is I_Tool_Data_List:
			print("❌ 数据已存在且文件格式错误, 无法保存")
			return null
		else:
			if data_list.id_name != data_name:
				print("⚠️ 已经存在的数据表名称和实际存储名称不同", "使用当前名称:", data_name, " 覆盖旧名称: ", data_list.id_name)			
				data_list.id_name = data_name
			parent.register_data_path(data_name, file_path)
			return data_list
	else:
		data_list = parent._export_data_list()
		if ResourceSaver.save(data_list, file_path) != OK:
			print("❌ 生成数据失败：", file_path)
			return null
		else:
			print("✅ 数据表: ",data_name, " 保存完成.")
			parent.register_data_path(data_name, file_path)
			print("✅ ", parent, "注册数据路径表完成 key: ", data_name, " value: ", file_path)
			return data_list

## 获得合法路径
func _get_valid_path(path: String) -> String:
	# 检查路径前缀
	if not path.begins_with("res://") and not path.begins_with("user://"):
		print("路径必须以res://或user://开头：", path)
		return ""
	# 简化路径（自动处理多余的/，比如res://Data//箱子01/ → res://Data/箱子01/）
	return path.simplify_path()

## 文件夹创建
func _create_folder(folder_path: String) -> bool:
	# 步骤1：处理路径合法性（提前过滤无效路径）
	if not folder_path.begins_with("res://") and not folder_path.begins_with("user://"):
		print("创建文件夹失败：路径必须以 res:// 或 user:// 开头 → ", folder_path)
		return false

	# 步骤2：简化路径（处理多余的 /，比如 res://a//b/ → res://a/b/）
	var clean_folder_path = folder_path.simplify_path()
	# 步骤3：转换为系统绝对路径（DirAccess 需要系统路径）
	var abs_path = ProjectSettings.globalize_path(clean_folder_path)

	# 步骤4：判断文件夹是否已存在（Godot 4.x 正确写法）
	var dir: DirAccess = DirAccess.open(abs_path)
	if dir != null:
		# 文件夹已存在，直接返回成功
		print("⭕ 文件夹已经存在")
		return true

	# 步骤5：递归创建多级文件夹（Godot 4.x 中该方法返回 bool）
	var create_success = DirAccess.make_dir_recursive_absolute(abs_path)
	if create_success != OK:
		print("创建文件夹失败：", clean_folder_path, "（系统路径：", abs_path, "）")
		return false
	else:
		print_debug("创建文件夹成功：", clean_folder_path)
		return true

## 刷新文件系统
func _refresh_file_system():
	var editor_settings = EditorInterface.get_resource_filesystem()
	editor_settings.scan()
	print("✅ 文件夹刷新完成")
