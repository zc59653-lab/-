extends Node3D

const ROUTES := [
	{
		"name": "學校", "recipient": "林老師", "item": "數學作業本", "distance": 1200,
		"speed": 400, "time": 3, "missing": "時間", "answer": 3,
		"question": "你要把數學作業本送到學校。路程是 1,200 公尺，腳踏車每分鐘騎 400 公尺，要幾分鐘才能到？",
		"formula": "時間 = 距離 ÷ 速率", "hint": "想一想：1,200 公尺裡有幾個 400 公尺？",
		"position": Vector3(-7.0, 0.0, -4.0), "color": Color("#ef9b56")
	},
	{
		"name": "阿嬤家", "recipient": "阿嬤", "item": "一盒草莓", "distance": 1200,
		"speed": 240, "time": 5, "missing": "距離", "answer": 1200,
		"question": "阿嬤家離學校有一段路。你騎了 5 分鐘，平均每分鐘騎 240 公尺，這段路有多遠？",
		"formula": "距離 = 速率 × 時間", "hint": "每分鐘 240 公尺，騎 5 分鐘：把 240 連加 5 次，或用乘法。",
		"position": Vector3(7.0, 0.0, -4.0), "color": Color("#ef8f8b")
	},
	{
		"name": "公園", "recipient": "好朋友小晴", "item": "風箏", "distance": 1800,
		"speed": 300, "time": 6, "missing": "速率", "answer": 300,
		"question": "你騎了 6 分鐘，將風箏送到 1,800 公尺外的公園。平均每分鐘騎幾公尺？",
		"formula": "速率 = 距離 ÷ 時間", "hint": "把 1,800 公尺平均分成 6 份，每一份就是 1 分鐘騎的距離。",
		"position": Vector3(0.0, 0.0, 0.0), "color": Color("#75bd79")
	}
]

const HOME_POSITION := Vector3(0.0, 0.0, 8.0)
const RETURN_DISTANCE := 2400
const RETURN_TIME := 8
const TOTAL_DISTANCE := 6600
const TOTAL_TIME := 22
const MOVE_SPEED := 5.0
const ARRIVAL_RADIUS := 1.45

var route_index := 0
var delivered_count := 0
var phase := "title" # title, await_question, travel, delivered, return_home, final_question, complete
var game_font: Font
var player: CharacterBody3D
var player_model: Node3D
var camera: Camera3D
var world_root: Node3D
var hud_layer: CanvasLayer
var hud_label: Label
var prompt_label: Label
var dialog_panel: PanelContainer
var dialog_stack: VBoxContainer
var answer_input: LineEdit
var feedback_label: Label
var lesson_hint := false
var route_markers: Array[Node3D] = []
var target_marker: Node3D
var model_bob_time := 0.0

func _ready() -> void:
	var base_font := load("res://assets/fonts/NotoSansTC-VF.ttf") as Font
	var font_variation := FontVariation.new()
	font_variation.base_font = base_font
	font_variation.variation_opentype = {"wght": 500}
	game_font = font_variation
	_build_world()
	_build_ui()
	_show_title()

func _process(delta: float) -> void:
	if phase in ["travel", "return_home"]:
		_check_arrival()
		if is_instance_valid(player_model) and player.velocity.length() > 0.05:
			model_bob_time += delta * 10.0
			player_model.position.y = 0.04 + absf(sin(model_bob_time)) * 0.055
		elif is_instance_valid(player_model):
			player_model.position.y = 0.04
	_update_prompt()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or phase in ["title", "delivered", "final_question", "complete"]:
		return
	if is_instance_valid(dialog_panel) and dialog_panel.visible:
		player.velocity = Vector3.ZERO
		return
	var direction := Vector2.ZERO
	if Input.is_action_pressed("move_forward"):
		direction.y -= 1.0
	if Input.is_action_pressed("move_back"):
		direction.y += 1.0
	if Input.is_action_pressed("move_left"):
		direction.x -= 1.0
	if Input.is_action_pressed("move_right"):
		direction.x += 1.0
	if direction.length_squared() > 0.0:
		direction = direction.normalized()
		player.velocity.x = direction.x * MOVE_SPEED
		player.velocity.z = direction.y * MOVE_SPEED
		player.rotation.y = atan2(-direction.x, -direction.y)
	else:
		player.velocity.x = move_toward(player.velocity.x, 0.0, MOVE_SPEED * 8.0 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0.0, MOVE_SPEED * 8.0 * delta)
	player.move_and_slide()
	player.position.x = clampf(player.position.x, -10.5, 10.5)
	player.position.z = clampf(player.position.z, -8.5, 10.5)
	if is_instance_valid(camera):
		camera.position = player.position + Vector3(0.0, 16.5, 18.0)
		camera.look_at(player.position + Vector3(0.0, 0.2, -0.4), Vector3.UP)

func _build_world() -> void:
	world_root = Node3D.new()
	world_root.name = "CourierDiorama"
	add_child(world_root)
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#b7dced")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#fff0d2")
	environment.ambient_light_energy = 0.78
	environment_node.environment = environment
	world_root.add_child(environment_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -26.0, 0.0)
	sun.light_color = Color("#fff3cf")
	sun.light_energy = 1.15
	world_root.add_child(sun)
	camera = Camera3D.new()
	camera.name = "DioramaCamera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 22.5
	camera.position = Vector3(0.0, 16.5, 26.0)
	world_root.add_child(camera)
	camera.look_at(Vector3(0.0, 0.0, 0.0), Vector3.UP)
	camera.current = true

	_add_box("浮空草地底座", Vector3(0.0, -0.42, 0.0), Vector3(25.0, 0.8, 23.0), Color("#72ae72"), world_root)
	_add_box("中央草地", Vector3(0.0, 0.0, 0.0), Vector3(23.8, 0.08, 21.8), Color("#a8ce85"), world_root)
	_build_road(HOME_POSITION, ROUTES[0]["position"])
	_build_road(ROUTES[0]["position"], ROUTES[1]["position"])
	_build_road(ROUTES[1]["position"], ROUTES[2]["position"])
	_build_road(ROUTES[2]["position"], HOME_POSITION)
	_build_home(HOME_POSITION, "我的家", Color("#e9bd71"))
	_build_school(ROUTES[0]["position"])
	_build_grandma_home(ROUTES[1]["position"])
	_build_park(ROUTES[2]["position"])
	_build_trees()
	_build_start_board()
	for route in ROUTES:
		_add_board(route["position"] + Vector3(-1.85, 0.0, 0.0), "下一站路線板", Color("#277b77"))
	for i in range(ROUTES.size()):
		route_markers.append(_build_marker(ROUTES[i]["position"], ROUTES[i]["name"], Color(ROUTES[i]["color"])))
	_build_player()

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "CourierPlayer"
	player.position = HOME_POSITION + Vector3(0.0, 0.04, -1.55)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.75
	collision.shape = capsule
	collision.position.y = 0.9
	player.add_child(collision)
	world_root.add_child(player)
	var courier_scene := load("res://assets/courier.glb") as PackedScene
	if courier_scene:
		player_model = courier_scene.instantiate() as Node3D
		player_model.name = "BlenderCourierModel"
		player_model.scale = Vector3(0.63, 0.63, 0.63)
		player_model.position.y = 0.04
		player.add_child(player_model)
	else:
		player_model = _build_fallback_courier()
		player.add_child(player_model)

func _build_fallback_courier() -> Node3D:
	var model := Node3D.new()
	_add_sphere("fallback_body", Vector3(0, 1.0, 0), Vector3(0.35, 0.55, 0.28), Color("#16827f"), model)
	_add_sphere("fallback_head", Vector3(0, 1.75, 0), Vector3(0.42, 0.42, 0.39), Color("#f3c696"), model)
	_add_sphere("fallback_cap", Vector3(0, 2.08, 0), Vector3(0.46, 0.18, 0.43), Color("#205b70"), model)
	_add_box("fallback_pack", Vector3(0, 1.1, 0.32), Vector3(0.5, 0.6, 0.25), Color("#ef7c44"), model)
	return model

func _build_road(from: Vector3, to: Vector3) -> void:
	var start := Vector3(from.x, 0.075, from.z)
	var finish := Vector3(to.x, 0.075, to.z)
	var direction := finish - start
	var length := direction.length()
	var road := _add_box("奶油色小路", (start + finish) * 0.5, Vector3(1.28, 0.06, length + 0.35), Color("#e8d4aa"), world_root)
	road.rotation.y = atan2(direction.x, direction.z)
	for t in range(1, 9):
		var position := start.lerp(finish, float(t) / 9.0)
		var dash := _add_box("路線虛線", position + Vector3(0, 0.045, 0), Vector3(0.07, 0.025, 0.44), Color("#f8f3de"), world_root)
		dash.rotation.y = road.rotation.y

func _build_home(position: Vector3, label_text: String, wall_color: Color) -> void:
	var house := Node3D.new()
	house.position = position
	world_root.add_child(house)
	_add_box("溫暖小屋", Vector3(0, 1.0, 0), Vector3(2.9, 2.0, 2.5), wall_color, house)
	_add_box("小屋屋頂", Vector3(0, 2.15, 0), Vector3(3.3, 0.42, 2.85), Color("#c45f4e"), house)
	_add_box("門", Vector3(0.0, 0.55, -1.27), Vector3(0.72, 1.15, 0.08), Color("#754d3c"), house)
	_add_box("窗戶左", Vector3(-0.88, 1.28, -1.29), Vector3(0.52, 0.55, 0.08), Color("#8ed4df"), house)
	_add_box("窗戶右", Vector3(0.88, 1.28, -1.29), Vector3(0.52, 0.55, 0.08), Color("#8ed4df"), house)
	_add_location_label(label_text, position + Vector3(0, 3.0, 0), Color("#633f34"))

func _build_school(position: Vector3) -> void:
	var school := Node3D.new()
	school.position = position
	world_root.add_child(school)
	_add_box("學校主樓", Vector3(0, 1.25, 0), Vector3(4.2, 2.5, 2.8), Color("#f2cb7e"), school)
	_add_box("學校屋頂", Vector3(0, 2.66, 0), Vector3(4.55, 0.38, 3.08), Color("#e87854"), school)
	_add_box("學校門", Vector3(0, 0.63, -1.43), Vector3(0.86, 1.25, 0.08), Color("#6d5545"), school)
	for x in [-1.35, 1.35]:
		_add_box("教室窗戶", Vector3(x, 1.75, -1.45), Vector3(0.78, 0.72, 0.08), Color("#8bd1df"), school)
	_add_box("校徽底板", Vector3(0, 2.22, -1.5), Vector3(0.52, 0.48, 0.08), Color("#fff0cf"), school)
	_add_location_label("學校", position + Vector3(0, 3.25, 0), Color("#6d462e"))

func _build_grandma_home(position: Vector3) -> void:
	_build_home(position, "阿嬤家", Color("#efaaa0"))
	var tree := _add_sphere("阿嬤家的小樹冠", position + Vector3(2.2, 1.6, 0.4), Vector3(0.9, 0.9, 0.9), Color("#6ea96d"), world_root)
	_add_cylinder("阿嬤家的樹幹", position + Vector3(2.2, 0.65, 0.4), 0.22, 1.25, Color("#8b6440"), world_root)

func _build_park(position: Vector3) -> void:
	var patch := _add_cylinder("公園草坪", position + Vector3(0, 0.06, 0), 4.4, 0.13, Color("#8ec77d"), world_root)
	_add_cylinder("花圃", position + Vector3(-2.4, 0.12, 0.1), 1.15, 0.15, Color("#f0d7a5"), world_root)
	for x in [-2.65, -2.25]:
		_add_sphere("小花", position + Vector3(x, 0.42, 0.05), Vector3(0.18, 0.18, 0.18), Color("#f1899a"), world_root)
	_add_box("公園長椅", position + Vector3(2.0, 0.42, -0.45), Vector3(1.55, 0.17, 0.5), Color("#c47e4f"), world_root)
	_add_box("長椅椅腳", position + Vector3(2.0, 0.18, -0.45), Vector3(1.2, 0.4, 0.18), Color("#80563e"), world_root)
	_add_location_label("彩虹公園", position + Vector3(0, 3.0, 0), Color("#3d713e"))

func _build_trees() -> void:
	var tree_positions := [Vector3(-10.2, 0, 6.7), Vector3(10.0, 0, 6.4), Vector3(-10.1, 0, -6.4), Vector3(10.0, 0, -6.4), Vector3(3.3, 0, 2.6), Vector3(-3.3, 0, 3.0)]
	for i in range(tree_positions.size()):
		var p: Vector3 = tree_positions[i]
		_add_cylinder("樹幹", p + Vector3(0, 0.65, 0), 0.30, 1.3, Color("#956443"), world_root)
		var color := Color("#6fa975") if i % 2 == 0 else Color("#82b57b")
		_add_sphere("樹冠", p + Vector3(0, 1.55, 0), Vector3(0.93, 0.95, 0.93), color, world_root)

func _build_start_board() -> void:
	_add_board(HOME_POSITION + Vector3(-1.85, 0.0, 0.0), "郵差小站", Color("#277b77"))

func _add_board(position: Vector3, title: String, color: Color) -> void:
	var board := Node3D.new()
	board.position = position
	world_root.add_child(board)
	_add_cylinder("小站立柱", Vector3(0, 0.65, 0), 0.12, 1.3, Color("#8a6546"), board)
	_add_box("小站牌", Vector3(0, 1.48, 0), Vector3(1.85, 0.84, 0.18), color, board)
	var label := Label3D.new()
	label.text = title
	label.font_size = 48
	label.outline_size = 9
	label.modulate = Color.WHITE
	label.font = game_font
	label.position = Vector3(0, 1.48, -0.12)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	board.add_child(label)

func _build_marker(position: Vector3, label_text: String, color: Color) -> Node3D:
	var marker := Node3D.new()
	marker.position = position + Vector3(0, 0.16, 0)
	world_root.add_child(marker)
	var ring := _add_cylinder("地點圓環", Vector3(0, 0.05, 0), 0.78, 0.12, color, marker)
	ring.scale.y = 0.38
	_add_sphere("地點旗幟圓點", Vector3(0, 0.38, 0), Vector3(0.23, 0.23, 0.23), color.lightened(0.18), marker)
	var label := Label3D.new()
	label.text = label_text
	label.font_size = 48
	label.outline_size = 10
	label.modulate = Color("#263b3a")
	label.font = game_font
	label.position = Vector3(0, 1.1, 0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	marker.add_child(label)
	marker.visible = false
	return marker

func _add_location_label(text: String, position: Vector3, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 64
	label.outline_size = 12
	label.modulate = color
	label.font = game_font
	label.position = position
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	world_root.add_child(label)

func _add_box(name: String, position: Vector3, size: Vector3, color: Color, parent: Node3D) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	mesh.material = material
	instance.mesh = mesh
	instance.position = position
	parent.add_child(instance)
	return instance

func _add_sphere(name: String, position: Vector3, size: Vector3, color: Color, parent: Node3D) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 8
	mesh.material = _material(color)
	instance.mesh = mesh
	instance.scale = size * 2.0
	instance.position = position
	parent.add_child(instance)
	return instance

func _add_cylinder(name: String, position: Vector3, radius: float, height: float, color: Color, parent: Node3D) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.material = _material(color)
	instance.mesh = mesh
	instance.position = position
	parent.add_child(instance)
	return instance

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func _build_ui() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.name = "Interface"
	add_child(hud_layer)
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var interface_theme := Theme.new()
	interface_theme.default_font = game_font
	interface_theme.default_font_size = 18
	root.theme = interface_theme
	hud_layer.add_child(root)
	var top_panel := PanelContainer.new()
	top_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_panel.offset_left = 18
	top_panel.offset_top = 16
	top_panel.offset_right = -18
	top_panel.offset_bottom = 76
	top_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fff8e8"), Color("#d6ac68"), 18))
	root.add_child(top_panel)
	hud_label = Label.new()
	hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hud_label.add_theme_font_size_override("font_size", 23)
	hud_label.add_theme_color_override("font_color", Color("#334b4a"))
	top_panel.add_child(hud_label)
	prompt_label = Label.new()
	prompt_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	prompt_label.offset_left = 24
	prompt_label.offset_top = -82
	prompt_label.offset_right = -24
	prompt_label.offset_bottom = -22
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 20)
	prompt_label.add_theme_color_override("font_color", Color("#263f3e"))
	prompt_label.add_theme_color_override("font_shadow_color", Color(1, 1, 1, 0.92))
	prompt_label.add_theme_constant_override("shadow_offset_x", 1)
	prompt_label.add_theme_constant_override("shadow_offset_y", 1)
	root.add_child(prompt_label)
	_build_touch_pad(root)
	dialog_panel = PanelContainer.new()
	dialog_panel.name = "DialogPanel"
	dialog_panel.set_anchors_preset(Control.PRESET_CENTER)
	dialog_panel.offset_left = -390
	dialog_panel.offset_top = -255
	dialog_panel.offset_right = 390
	dialog_panel.offset_bottom = 255
	dialog_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fff8e8"), Color("#d6ac68"), 24))
	dialog_panel.visible = false
	root.add_child(dialog_panel)
	dialog_stack = VBoxContainer.new()
	dialog_stack.add_theme_constant_override("separation", 14)
	dialog_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialog_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialog_panel.add_child(dialog_stack)
	_update_hud()

func _build_touch_pad(root: Control) -> void:
	var pad := GridContainer.new()
	pad.columns = 3
	pad.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	pad.offset_left = -190
	pad.offset_top = -192
	pad.offset_right = -22
	pad.offset_bottom = -20
	pad.add_theme_constant_override("h_separation", 6)
	pad.add_theme_constant_override("v_separation", 6)
	root.add_child(pad)
	var blank_top := Control.new()
	blank_top.custom_minimum_size = Vector2(52, 52)
	pad.add_child(blank_top)
	_add_direction_button(pad, "↑", "move_forward")
	var blank_top_right := Control.new()
	blank_top_right.custom_minimum_size = Vector2(52, 52)
	pad.add_child(blank_top_right)
	_add_direction_button(pad, "←", "move_left")
	var center := Label.new()
	center.text = "移動"
	center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	center.custom_minimum_size = Vector2(52, 52)
	center.add_theme_font_size_override("font_size", 16)
	center.add_theme_color_override("font_color", Color("#31504a"))
	pad.add_child(center)
	_add_direction_button(pad, "→", "move_right")
	var blank_bottom := Control.new()
	blank_bottom.custom_minimum_size = Vector2(52, 52)
	pad.add_child(blank_bottom)
	_add_direction_button(pad, "↓", "move_back")
	var blank_bottom_right := Control.new()
	blank_bottom_right.custom_minimum_size = Vector2(52, 52)
	pad.add_child(blank_bottom_right)

func _add_direction_button(parent: Control, text_value: String, action_name: String) -> void:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(52, 52)
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color("#284847"))
	button.add_theme_stylebox_override("normal", _button_style(Color("#fff8e8"), Color("#d6ac68")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#fff0cc"), Color("#be8240")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#cce7d1"), Color("#548d6a")))
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	parent.add_child(button)

func _panel_style(background: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 25
	style.content_margin_right = 25
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	return style

func _button_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _show_title() -> void:
	phase = "title"
	_update_prompt()
	_show_dialog("小小快遞員", "今天，你是一位小小快遞員！\n\n先算出每一段路要走的時間、距離或速率，路線解鎖後就能自由操作角色，把包裹送到學校、阿嬤家和公園。\n\n完成三份配送，再回到自己的家，算出整趟旅程的平均速率，就能享用飲料和甜點！\n\n鍵盤：WASD／方向鍵移動　E 查看路線板\n觸控：使用右下角方向按鈕", "開始送件", _start_game)

func _start_game() -> void:
	route_index = 0
	delivered_count = 0
	phase = "await_question"
	dialog_panel.visible = false
	if player:
		player.position = HOME_POSITION + Vector3(0.0, 0.04, -1.55)
		player.velocity = Vector3.ZERO
	_update_markers()
	_update_hud()
	_show_toast("第一份包裹：送作業本到學校。先到自家門口的郵差小站看路線題。")

func _update_hud() -> void:
	if not is_instance_valid(hud_label):
		return
	if phase == "title":
		hud_label.text = "小小快遞員　｜　距離・速率・時間"
	elif phase == "complete":
		hud_label.text = "旅程完成！　｜　已送達 3／3 份包裹"
	elif phase == "return_home" or phase == "final_question":
		hud_label.text = "最後一站　｜　回到自己的家，計算整趟旅程的平均速率"
	else:
		var current_name := String(ROUTES[min(route_index, ROUTES.size() - 1)]["name"])
		hud_label.text = "小小快遞員　｜　第 %d 站：%s　｜　已送達 %d／3 份" % [route_index + 1, current_name, delivered_count]
	_update_prompt()

func _update_prompt() -> void:
	if not is_instance_valid(prompt_label):
		return
	if phase == "title":
		prompt_label.text = ""
	elif phase == "await_question":
		prompt_label.text = "走到郵差小站附近，按 E 開啟這一站的數學路線題。"
	elif phase == "travel":
		prompt_label.text = "路線已解鎖！用 WASD／方向鍵或右下角按鈕，自由走到 %s 送件。" % String(ROUTES[route_index]["name"])
	elif phase == "delivered":
		prompt_label.text = "包裹已送達！閱讀配送紀錄，再按下方按鈕繼續。"
	elif phase == "return_home":
		prompt_label.text = "三份包裹都送到了！現在走回自己的家，完成平均速率挑戰。"
	elif phase == "final_question":
		prompt_label.text = "回家成功！請用全程總距離 ÷ 全程總時間，找出平均速率。"
	else:
		prompt_label.text = "任務完成！你是今天最棒的小小快遞員。"

func _show_toast(message: String) -> void:
	_update_hud()
	if is_instance_valid(prompt_label):
		prompt_label.text = message

func _update_markers() -> void:
	for marker in route_markers:
		marker.visible = false
	if is_instance_valid(target_marker):
		target_marker.queue_free()
		target_marker = null
	if phase == "travel" and route_index < route_markers.size():
		route_markers[route_index].visible = true
	elif phase == "return_home":
		target_marker = _build_marker(HOME_POSITION, "回家", Color("#f1c452"))
		target_marker.visible = true

func _update_prompt_nearby() -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not (event is InputEventKey and event.is_echo()):
		if phase == "await_question" and _near_current_source():
			_show_route_question()
		elif phase == "final_question" and is_instance_valid(dialog_panel) and not dialog_panel.visible:
			_show_final_question()

func _near_current_source() -> bool:
	if not is_instance_valid(player):
		return false
	var source := HOME_POSITION if route_index == 0 else Vector3(ROUTES[route_index - 1]["position"])
	return Vector2(player.position.x - source.x, player.position.z - source.z).length() < 3.3

func _check_arrival() -> void:
	if not is_instance_valid(player):
		return
	var destination := HOME_POSITION
	if phase == "travel":
		destination = ROUTES[route_index]["position"]
	var distance := Vector2(player.position.x - destination.x, player.position.z - destination.z).length()
	if distance <= ARRIVAL_RADIUS:
		if phase == "travel":
			_complete_delivery()
		elif phase == "return_home":
			phase = "final_question"
			_update_hud()
			_show_final_question()

func _complete_delivery() -> void:
	var route: Dictionary = ROUTES[route_index]
	delivered_count += 1
	phase = "delivered"
	_update_markers()
	_update_hud()
	var result := ""
	if route["missing"] == "時間":
		result = "時間 = %s 公尺 ÷ 每分鐘 %s 公尺 = %s 分鐘" % [_format_number(int(route["distance"])), _format_number(int(route["speed"])), _format_number(int(route["time"]))]
	elif route["missing"] == "距離":
		result = "距離 = 每分鐘 %s 公尺 × %s 分鐘 = %s 公尺" % [_format_number(int(route["speed"])), _format_number(int(route["time"])), _format_number(int(route["distance"]))]
	else:
		result = "速率 = %s 公尺 ÷ %s 分鐘 = 每分鐘 %s 公尺" % [_format_number(int(route["distance"])), _format_number(int(route["time"])), _format_number(int(route["speed"]))]
	var body := "太棒了！你已經把「%s」交給%s。\n\n這一段的算式：%s\n\n" % [route["item"], route["recipient"], result]
	body += "已完成 %d／3 份配送。" % delivered_count
	var button_text := "繼續下一站" if delivered_count < 3 else "全部送達，準備回家"
	_show_dialog("送件成功！", body, button_text, _continue_after_delivery)

func _continue_after_delivery() -> void:
	dialog_panel.visible = false
	if delivered_count < 3:
		route_index += 1
		phase = "await_question"
		_update_hud()
		_update_markers()
		_show_toast("下一份包裹：%s。到目前位置附近的郵差小站按 E 看路線題。" % String(ROUTES[route_index]["item"]))
	else:
		phase = "return_home"
		_update_hud()
		_update_markers()
		_show_toast("三份包裹都送達了！回到自己的家，還有最後的平均速率題。")

func _show_route_question() -> void:
	var route: Dictionary = ROUTES[route_index]
	lesson_hint = false
	var body := "%s 要送到%s，這一題請算出：%s。\n\n%s\n\n%s\n輸入數字，單位是：%s。答錯會有提示，可以再試。" % [route["item"], route["name"], route["missing"], route["question"], route["formula"], _answer_unit(route["missing"])]
	_show_input_dialog("第 %d 站｜%s" % [route_index + 1, route["name"]], body, "解鎖路線", _check_route_answer)

func _check_route_answer() -> void:
	if phase != "await_question":
		return
	var route: Dictionary = ROUTES[route_index]
	var entered := _parse_number(answer_input.text)
	if entered == int(route["answer"]):
		phase = "travel"
		_update_markers()
		_update_hud()
		var result := "答對了！%s = %s %s。\n\n路線解鎖，現在可以走到%s送件。" % [route["missing"], _format_number(int(route["answer"])), _answer_unit(route["missing"]), route["name"]]
		_set_dialog_feedback(result, true)
		_set_primary_button("出發送件！", _close_dialog)
	else:
		lesson_hint = true
		feedback_label.text = "再想一想：%s\n%s" % [route["formula"], route["hint"]]
		feedback_label.add_theme_color_override("font_color", Color("#9a5535"))
		answer_input.grab_focus()

func _show_final_question() -> void:
	var body := "三個包裹都送到了，你也回到自己的家了！\n\n全程總距離：%s 公尺\n全程總時間：%s 分鐘\n\n平均速率 = 全程總距離 ÷ 全程總時間\n\n請輸入平均速率，單位是公尺／分鐘。" % [_format_number(TOTAL_DISTANCE), _format_number(TOTAL_TIME)]
	_show_input_dialog("回家囉！最後一題", body, "計算平均速率", _check_final_answer)

func _check_final_answer() -> void:
	if phase != "final_question":
		return
	var entered := _parse_number(answer_input.text)
	if entered == 300:
		phase = "complete"
		_update_hud()
		_set_dialog_contents("任務全部完成！", "6,600 公尺 ÷ 22 分鐘 = 300 公尺／分鐘\n\n你不但把三份包裹平安送達，也算出了整趟旅程的平均速率。\n\n阿嬤準備了果汁、布丁和草莓蛋糕，快來享用吧！\n\n學習回顧：距離 = 速率 × 時間；速率 = 距離 ÷ 時間；時間 = 距離 ÷ 速率。", "再玩一次", _start_game)
	else:
		feedback_label.text = "檢查一下：平均速率 = 6,600 ÷ 22。可以先想 22 × 幾 = 6,600？再試一次。"
		feedback_label.add_theme_color_override("font_color", Color("#9a5535"))
		answer_input.grab_focus()

func _answer_unit(missing: String) -> String:
	if missing == "時間":
		return "分鐘"
	if missing == "距離":
		return "公尺"
	return "公尺／分鐘"

func _parse_number(value: String) -> int:
	var normalized := value.strip_edges().replace(",", "").replace("，", "")
	if normalized.is_valid_int():
		return int(normalized)
	if normalized.is_valid_float():
		return int(round(float(normalized)))
	return -999999

func _format_number(value: int) -> String:
	var digits := str(value)
	var result := ""
	for i in range(digits.length()):
		result += digits[i]
		var remaining := digits.length() - i - 1
		if remaining > 0 and remaining % 3 == 0:
			result += ","
	return result

func _show_dialog(title_text: String, body_text: String, button_text: String, action: Callable) -> void:
	_set_dialog_contents(title_text, body_text, button_text, action)
	dialog_panel.visible = true

func _show_input_dialog(title_text: String, body_text: String, button_text: String, action: Callable) -> void:
	_clear_dialog()
	_add_dialog_title(title_text)
	_add_dialog_body(body_text)
	answer_input = LineEdit.new()
	answer_input.placeholder_text = "輸入數字，例如：300"
	answer_input.custom_minimum_size = Vector2(0, 52)
	answer_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	answer_input.add_theme_font_size_override("font_size", 23)
	answer_input.add_theme_color_override("font_color", Color("#263f3e"))
	dialog_stack.add_child(answer_input)
	feedback_label = Label.new()
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback_label.add_theme_font_size_override("font_size", 17)
	feedback_label.add_theme_color_override("font_color", Color("#315d47"))
	dialog_stack.add_child(feedback_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	dialog_stack.add_child(row)
	var hint_button := _make_button("看公式提示")
	hint_button.pressed.connect(_show_hint)
	row.add_child(hint_button)
	var submit_button := _make_button(button_text)
	submit_button.pressed.connect(action)
	row.add_child(submit_button)
	answer_input.text_submitted.connect(func(_text: String): action.call())
	dialog_panel.visible = true
	answer_input.grab_focus()

func _set_dialog_contents(title_text: String, body_text: String, button_text: String, action: Callable) -> void:
	_clear_dialog()
	_add_dialog_title(title_text)
	_add_dialog_body(body_text)
	var button := _make_button(button_text)
	button.pressed.connect(action)
	dialog_stack.add_child(button)
	dialog_panel.visible = true

func _clear_dialog() -> void:
	for child in dialog_stack.get_children():
		dialog_stack.remove_child(child)
		child.queue_free()

func _add_dialog_title(text_value: String) -> void:
	var title := Label.new()
	title.text = text_value
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 31)
	title.add_theme_color_override("font_color", Color("#245d59"))
	dialog_stack.add_child(title)

func _add_dialog_body(text_value: String) -> void:
	var body := Label.new()
	body.text = text_value
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	body.add_theme_font_size_override("font_size", 19)
	body.add_theme_color_override("font_color", Color("#354947"))
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialog_stack.add_child(body)

func _make_button(text_value: String) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(230, 54)
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color("#294947"))
	button.add_theme_stylebox_override("normal", _button_style(Color("#f3d18f"), Color("#c78a42")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#ffe4ab"), Color("#ad7140")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#d4e9c9"), Color("#548d6a")))
	return button

func _set_primary_button(text_value: String, action: Callable) -> void:
	for child in dialog_stack.get_children():
		if child is Button:
			child.queue_free()
	var button := _make_button(text_value)
	button.pressed.connect(action)
	dialog_stack.add_child(button)

func _set_dialog_feedback(text_value: String, good: bool) -> void:
	if feedback_label:
		feedback_label.text = text_value
		feedback_label.add_theme_color_override("font_color", Color("#2d754d") if good else Color("#9a5535"))

func _show_hint() -> void:
	if phase == "await_question" and route_index < ROUTES.size():
		var route: Dictionary = ROUTES[route_index]
		feedback_label.text = "%s\n%s" % [route["formula"], route["hint"]]
		feedback_label.add_theme_color_override("font_color", Color("#95652d"))
	elif phase == "final_question":
		feedback_label.text = "平均速率 = 總距離 ÷ 總時間。把 6,600 公尺平均分成 22 份。"
		feedback_label.add_theme_color_override("font_color", Color("#95652d"))

func _close_dialog() -> void:
	dialog_panel.visible = false
	_update_hud()

