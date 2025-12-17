@tool
extends I_Tool_Node

enum OutStyle
{
	样式01,
	样式02,
	样式03
}

enum Decorate
{
	带草丛,
	无草丛
}

@export var out_style : OutStyle
@export var decorate : Decorate

func _ready() -> void:
	super()

func _process(_delta: float) -> void:
	super(_delta)

## 解析选择名称
func parse_data_name() -> String:
	var unique_name : String = ""
	var key = ""
	match out_style:
		OutStyle.样式01:
			key = "样式01"
		OutStyle.样式02:
			key = "样式02"
	unique_name = key
	
	match decorate:
		Decorate.带草丛:
			key = "带草丛"
		Decorate.无草丛:
			key = "无草丛"
	
	unique_name += "_" + key
	return unique_name
