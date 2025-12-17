@tool
class_name AnimateSprite_Tool_Component extends I_Tool_Component

enum Animation_Mode
{
	播放完整动画,
	播放单帧动画,
}

@export_category("自动化变量")
@export var animate_sprite : AnimatedSprite2D
@export var default_animation_name : String

@export_category("动画表")
@export var extra_animation_list : Array[String] 
var extra_animation_map : Dictionary[String, bool]

var animation_finish_callback_list : Array[Callable]

## 保存当前数据
func _save_cur_data():
	for extra_anim_name in extra_animation_list:
		extra_animation_map[extra_anim_name] = true
	default_animation_name = parent.parse_data_name()

## 导入数据
func _import_data(data : I_Tool_Basic_Data):
	super(data)
	if data.extra_data_map.has("default_animation_name"):
		default_animation_name = data.extra_data_map["default_animation_name"]
	else:
		print("❌ ", unique_name, "： 加载的数据缺失属性: default_animation_name")
		default_animation_name = ""
		
	if data.extra_data_map.has("extra_animation_name_map"):
		extra_animation_map = data.extra_data_map["extra_animation_name_map"]
	else:
		print("❌ ", unique_name, "： 加载的数据缺失属性: extra_animation_name_map")
		extra_animation_map = {}

func _bind_comp(tool_node : I_Tool_Node):
	super(tool_node)
	if Engine.is_editor_hint():
		var children = get_children()
		for child in children:
			if child is AnimatedSprite2D:
				animate_sprite = child
	
func _init_comp():
	if !Engine.is_editor_hint():
		animate_sprite.animation_finished.connect(on_animation_finish)
	
	print("动画播放: ", default_animation_name)

	## 播放默认动画
	_play_animation("", Animation_Mode.播放单帧动画, 0)
	

## 解析数据
func _parse_extra_data_map() -> Dictionary:
	var res_dict : Dictionary

	res_dict["default_animation_name"] = parent.parse_data_name()
	
	var extra_animation_name_map : Dictionary[String, bool]
	for extra_animation_name in extra_animation_list:
		extra_animation_name_map[extra_animation_name] = true
	
	res_dict["extra_animation_name_map"] = extra_animation_name_map

	return res_dict
	

func _play_animation(
	extra_name : String = "", 
	animation_mode : Animation_Mode = Animation_Mode.播放完整动画, 
	start_frame : int = 0, 
	end_frame : int = 0
):
	var anim_name : String = default_animation_name
	if extra_name != "":
		anim_name += "_" + extra_name
	
	if anim_name == "":
		anim_name = "null"
		print("❌ 动画播放为空")
	
	match animation_mode:
		Animation_Mode.播放完整动画:
			animate_sprite.play(anim_name)
		Animation_Mode.播放单帧动画:
			animate_sprite.play(anim_name)
			animate_sprite.stop()
			animate_sprite.frame = start_frame
	pass

func _add_animation_finish_callback(function : Callable):
	animation_finish_callback_list.append(function)
	
func on_animation_finish():
	if animation_finish_callback_list.size() > 0:
		for function in animation_finish_callback_list: 
			print("执行动画: " ,animate_sprite.animation, " 结束回调, 回调函数: ", function)
			function.call()
		animation_finish_callback_list.clear()
