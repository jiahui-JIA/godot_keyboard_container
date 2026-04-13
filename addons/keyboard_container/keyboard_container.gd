@tool
extends Container
class_name KeyboardContainer

var keycode_to_index: Dictionary = {
	# 功能键
	KEY_ESCAPE: 0,
	KEY_F1: 1,
	KEY_F2: 2,
	KEY_F3: 3,
	KEY_F4: 4,
	KEY_F5: 5,
	KEY_F6: 6,
	KEY_F7: 7,
	KEY_F8: 8,
	KEY_F9: 9,
	KEY_F10: 10,
	KEY_F11: 11,
	KEY_F12: 12,
	
	# 数字行
	KEY_QUOTELEFT: 13,  # `~
	KEY_1: 14,
	KEY_2: 15,
	KEY_3: 16,
	KEY_4: 17,
	KEY_5: 18,
	KEY_6: 19,
	KEY_7: 20,
	KEY_8: 21,
	KEY_9: 22,
	KEY_0: 23,
	KEY_MINUS: 24,
	KEY_EQUAL: 25,
	KEY_BACKSPACE: 26,
	
	# 第一行字母
	KEY_TAB: 27,
	KEY_Q: 28,
	KEY_W: 29,
	KEY_E: 30,
	KEY_R: 31,
	KEY_T: 32,
	KEY_Y: 33,
	KEY_U: 34,
	KEY_I: 35,
	KEY_O: 36,
	KEY_P: 37,
	KEY_BRACKETLEFT: 38,
	KEY_BRACKETRIGHT: 39,
	KEY_BACKSLASH: 40,
	
	# 第二行字母
	KEY_CAPSLOCK: 41,
	KEY_A: 42,
	KEY_S: 43,
	KEY_D: 44,
	KEY_F: 45,
	KEY_G: 46,
	KEY_H: 47,
	KEY_J: 48,
	KEY_K: 49,
	KEY_L: 50,
	KEY_SEMICOLON: 51,
	KEY_APOSTROPHE: 52,
	KEY_ENTER: 53,
	
	# 第三行字母
	KEY_SHIFT: 54,  # 左Shift
	KEY_Z: 55,
	KEY_X: 56,
	KEY_C: 57,
	KEY_V: 58,
	KEY_B: 59,
	KEY_N: 60,
	KEY_M: 61,
	KEY_COMMA: 62,
	KEY_PERIOD: 63,
	KEY_SLASH: 64,
	
	# 右Shift（注意：由于Godot的KEY_SHIFT是左右共享的，这里需要特殊处理）
	# 在数组中是第65个，也映射到KEY_SHIFT
	# 如果你需要区分左右，可以使用KEY_SHIFT_LEFT和KEY_SHIFT_RIGHT
	
	# 控制键区域
	KEY_CTRL: 66,  # 左Ctrl
	KEY_META: 67,  # Win键
	KEY_ALT: 68,  # 左Alt
	KEY_SPACE: 69,
	
	# 右Alt（同样，需要特殊处理左右Alt）
	KEY_MENU: 71,
	# 右Ctrl（同样，需要特殊处理左右Ctrl）
	
	# 功能键区域
	KEY_PRINT: 73,  # Print Screen
	KEY_SCROLLLOCK: 74,
	KEY_PAUSE: 75,
	KEY_INSERT: 76,
	KEY_HOME: 77,
	KEY_PAGEUP: 78,
	KEY_DELETE: 79,
	KEY_END: 80,
	KEY_PAGEDOWN: 81,
	
	# 方向键
	KEY_UP: 82,
	KEY_LEFT: 83,
	KEY_DOWN: 84,
	KEY_RIGHT: 85,
	
	# 小键盘
	KEY_NUMLOCK: 86,
	KEY_KP_DIVIDE: 87,
	KEY_KP_MULTIPLY: 88,
	KEY_KP_SUBTRACT: 89,
	KEY_KP_7: 90,
	KEY_KP_8: 91,
	KEY_KP_9: 92,
	KEY_KP_4: 93,
	KEY_KP_5: 94,
	KEY_KP_6: 95,
	KEY_KP_1: 96,
	KEY_KP_2: 97,
	KEY_KP_3: 98,
	KEY_KP_0: 99,
	KEY_KP_PERIOD: 100,
	KEY_KP_ENTER: 101,
	KEY_KP_ADD: 102
}

var key_text: Array[String] = [
	"Esc", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12",
	"`~", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-_", "=+", "Backspace",
	"Tab", "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "[{", "]}", "\\|",
	"CapsLock", "A", "S", "D", "F", "G", "H", "J", "K", "L", "；：", "’”", "Enter",
	"Shift", "Z", "X", "C", "V", "B", "N", "M", ",<", ".>", "/?", "Shift",
	"Ctrl", "Sys", "Alt", "Space", "Alt", "Menu", "Ctrl",
	"PS", "SCR", "PB", "INS", "HOM", "PGUP", "DEL", "END", "PGDN",
	"↑", "←", "↓", "→", "NUM", "KP/", "KP*", "KP-", "KP7", "KP8", "KP9", "KP4", "KP5", "KP6", "KP1", "KP2", "KP3", "KP0",  "KP.", "Enter", "KP+" 
	]

# 导出变量
@export_range(10, 100) var key_size: float = 40.0:
	set(value):
		key_size = value
		queue_sort()
@export_range(0, 20) var key_interval: float = 2.0:
	set(value):
		key_interval = value
		queue_sort()
@export_range(0, 40) var area_interval: float = 10.0:
	set(value):
		area_interval = value
		queue_sort()

# 内部变量
var _current_child_index := 0

# 重新排序子节点
func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		_arrange_children()
	#var text_index: int = 0
	#for index in get_children():
		#index.text = key_text[text_index]
		#text_index += 1

# 排列子节点
func _arrange_children() -> void:
	_current_child_index = 0
	var children = get_children()

	
	#if children.size() < 104:
		#print("警告: 需要至少104个子节点来实现完整的键盘布局")
		#return
	
	# 计算各区域起始位置
	var function_keys_start = Vector2(0, 0)
	var main_keys_start = Vector2(0, key_size +  area_interval)
	var edit_keys_start = Vector2((15 * key_size) + (13 * key_interval) + area_interval, 0)
	var arrow_keys_start = Vector2(edit_keys_start.x, (4 * key_size) + (3 * key_interval) + area_interval)
	var numpad_start = Vector2(edit_keys_start.x + (3 * key_size) + (2 * key_interval) + area_interval, key_size +  area_interval)
	
	# 排列功能键区
	_arrange_function_keys(children, function_keys_start)
	
	# 排列主键盘区
	_arrange_main_keys(children, main_keys_start)
	
	# 排列编辑键区
	_arrange_edit_keys(children, edit_keys_start)
	
	# 排列方向键区
	_arrange_arrow_keys(children, arrow_keys_start)
	
	# 排列数字键区
	_arrange_numpad_keys(children, numpad_start)
	
	# 更新容器最小尺寸
	_update_minimum_size()

# 排列功能键区
func _arrange_function_keys(children: Array, start_pos: Vector2) -> void:
	var pos = start_pos
	var _interval = ((2 * key_size) + (4 * key_interval)) / 3
	# Esc键
	_set_child_position(children, 0, pos, Vector2(key_size, key_size))
	pos.x += key_size + _interval
	
	# F1-F4
	for i in range(1, 5):
		_set_child_position(children, i, pos, Vector2(key_size, key_size))
		pos.x += key_size + key_interval
	
	pos.x += _interval - key_interval
	
	# F5-F8
	for i in range(5, 9):
		_set_child_position(children, i, pos, Vector2(key_size, key_size))
		pos.x += key_size + key_interval
	
	pos.x += _interval - key_interval
	
	# F9-F12
	for i in range(9, 13):
		_set_child_position(children, i, pos, Vector2(key_size, key_size))
		pos.x += key_size + key_interval
	
	_current_child_index = 13

# 排列主键盘区
func _arrange_main_keys(children: Array, start_pos: Vector2) -> void:
	var row_starts = [
		start_pos,  # 第1行
		Vector2(start_pos.x, start_pos.y + key_size + key_interval),  # 第2行
		Vector2(start_pos.x, start_pos.y + 2 * (key_size + key_interval)),  # 第3行
		Vector2(start_pos.x, start_pos.y + 3 * (key_size + key_interval)),  # 第4行
		Vector2(start_pos.x, start_pos.y + 4 * (key_size + key_interval))   # 第5行
	]
	
	# 第1行: 14个键
	var row1_widths = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 2.0]
	_arrange_key_row(children, row_starts[0], row1_widths, 14)
	
	# 第2行: 14个键
	var row2_widths = [1.5, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.5]
	_arrange_key_row(children, row_starts[1], row2_widths, 14)
	
	# 第3行: 13个键
	var row3_widths = [1.8, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 2.2]
	_arrange_key_row(children, row_starts[2], row3_widths, 13)
	
	# 第4行: 12个键
	var row4_widths = [2.2, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 2.8]
	_arrange_key_row(children, row_starts[3], row4_widths, 12)
	
	# 第5行: 7个键
	var row5_widths = [1.5, 1, 1.5, 7, 1.5, 1, 1.5]
	_arrange_key_row(children, row_starts[4], row5_widths, 7)

# 排列键行
func _arrange_key_row(children: Array, start_pos: Vector2, key_widths: Array, key_count: int) -> void:
	var pos = start_pos
	
	for i in range(key_count):
		if _current_child_index >= children.size():
			return
			
		var width_scale = key_widths[i] if i < key_widths.size() else 1.0
		var width = key_size * width_scale
		
		if i == key_count - 1:
			width += (14 - key_count) * key_interval
		
		_set_child_position(children, _current_child_index, pos, Vector2(width, key_size))
		_current_child_index += 1
		pos.x += width + key_interval

# 排列编辑键区
func _arrange_edit_keys(children: Array, start_pos: Vector2) -> void:
	var pos = start_pos
	
	# 上面3个键
	for i in range(3):
		if _current_child_index >= children.size():
			return
			
		var current_pos = Vector2(
			pos.x + i * (key_size + key_interval),
			pos.y
		)
		
		_set_child_position(children, _current_child_index, current_pos, Vector2(key_size, key_size))
		_current_child_index += 1
	
	# 下面6个键，对齐主键盘区的第1、2行
	var y_offset = key_size + area_interval
	for row in range(2):
		for col in range(3):
			if _current_child_index >= children.size():
				return
				
			var current_pos = Vector2(
				pos.x + col * (key_size + key_interval),
				pos.y + y_offset + row * (key_size + key_interval)
			)
			
			_set_child_position(children, _current_child_index, current_pos, Vector2(key_size, key_size))
			_current_child_index += 1

# 排列方向键区
func _arrange_arrow_keys(children: Array, start_pos: Vector2) -> void:
	# 2x2网格
	if _current_child_index + 3 >= children.size():
		return
	
	# 计算三列的x坐标
	var col1_x = start_pos.x
	var col2_x = start_pos.x + key_size + key_interval
	var col3_x = start_pos.x + 2 * (key_size + key_interval)
	
	# 计算两行的y坐标
	var row1_y = start_pos.y
	var row2_y = start_pos.y + key_size + key_interval
	
	# 上键（第一个键）
	_set_child_position(
		children, 
		_current_child_index, 
		Vector2(col2_x, row1_y),  # 中间列，第一行
		Vector2(key_size, key_size)
	)
	_current_child_index += 1
	
	# 左键（第二个键）
	_set_child_position(
		children, 
		_current_child_index, 
		Vector2(col1_x, row2_y),  # 第一列，第二行
		Vector2(key_size, key_size)
	)
	_current_child_index += 1
	
	# 下键（第三个键）
	_set_child_position(
		children, 
		_current_child_index, 
		Vector2(col2_x, row2_y),  # 中间列，第二行
		Vector2(key_size, key_size)
	)
	_current_child_index += 1
	
	# 右键（第四个键）
	_set_child_position(
		children, 
		_current_child_index, 
		Vector2(col3_x, row2_y),  # 第三列，第二行
		Vector2(key_size, key_size)
	)
	_current_child_index += 1

# 排列数字键区
func _arrange_numpad_keys(children: Array, start_pos: Vector2) -> void:
	if _current_child_index + 16 >= children.size():
		print("数字小键盘需要至少17个子节点")
		return
	
	# 计算列位置
	var col1_x = start_pos.x
	var col2_x = start_pos.x + key_size + key_interval
	var col3_x = start_pos.x + 2 * (key_size + key_interval)
	var col4_x = start_pos.x + 3 * (key_size + key_interval)
	
	# 计算行位置
	var row1_y = start_pos.y
	var row2_y = start_pos.y + key_size + key_interval
	var row3_y = start_pos.y + 2 * (key_size + key_interval)
	var row4_y = start_pos.y + 3 * (key_size + key_interval)
	var row5_y = start_pos.y + 4 * (key_size + key_interval)
	
	# 第1行：NumLock, /, *, -
	_set_child_position(children, _current_child_index, Vector2(col1_x, row1_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col2_x, row1_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col3_x, row1_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col4_x, row1_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	# 第2行：7, 8, 9
	_set_child_position(children, _current_child_index, Vector2(col1_x, row2_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col2_x, row2_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col3_x, row2_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	# 第3行：4, 5, 6
	_set_child_position(children, _current_child_index, Vector2(col1_x, row3_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col2_x, row3_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col3_x, row3_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	# 第4行：1, 2, 3
	_set_child_position(children, _current_child_index, Vector2(col1_x, row4_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col2_x, row4_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col3_x, row4_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	# 第5行：0键（两键宽）, .键
	_set_child_position(children, _current_child_index, Vector2(col1_x, row5_y), Vector2(2 * key_size + key_interval, key_size))
	_current_child_index += 1
	
	_set_child_position(children, _current_child_index, Vector2(col3_x, row5_y), Vector2(key_size, key_size))
	_current_child_index += 1
	
	# 竖向大键：Enter键（竖向两键高，位于第3-4行，第4列）
	_set_child_position(children, _current_child_index, Vector2(col4_x, row4_y), Vector2(key_size, 2 * key_size + key_interval))
	_current_child_index += 1
	
	# 竖向大键：+键（竖向两键高，位于第2-3行，第4列）
	_set_child_position(children, _current_child_index, Vector2(col4_x, row2_y), Vector2(key_size, 2 * key_size + key_interval))
	_current_child_index += 1

# 设置子节点位置和大小
func _set_child_position(children: Array, index: int, _position: Vector2, _size: Vector2) -> void:
	if index < children.size():
		var child: Control = children[index]
		
		# 设置大小
		child.size = _size
		
		# 设置位置
		child.position = _position
		
		# 对于Control节点，设置定位
		if child is Control:
			child.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			child.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			child.custom_minimum_size = _size

# 更新容器最小尺寸
func _update_minimum_size() -> void:
	# 计算容器总尺寸
	var container_width = (22 * key_size) + (18 * key_interval) + 2 * area_interval
	var container_height = (6 * key_size) + (4 * key_interval) + area_interval
	
	# 设置最小尺寸
	custom_minimum_size = Vector2(container_width, container_height)

# 自动创建键盘按键
func create_keyboard_keys() -> void:
	# 清空现有子节点
	for child in get_children():
		child.queue_free()
	
	# 创建104个按钮
	for i in range(104):
		var button = Button.new()
		button.name = "Key_%d" % i
		button.text = "Key %d" % i
		add_child(button)
	
	# 触发重新布局
	queue_sort()
