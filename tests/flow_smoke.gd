extends SceneTree

var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.call("_start_game")
	await process_frame
	_check(game.get("phase") == "await_question", "新旅程從第一站開始")

	var player: CharacterBody3D = game.get("player")
	var start_position := player.position
	Input.action_press("move_forward")
	await create_timer(0.6).timeout
	Input.action_release("move_forward")
	_check(player.position.z < start_position.z - 1.0, "按住前進鍵會連續移動角色")
	player.position = Vector3(0.0, 0.04, 6.45)

	var answers: Array[String] = ["3", "1,200", "300"]
	var destinations: Array[Vector3] = [Vector3(-7.0, 0.0, -4.0), Vector3(7.0, 0.0, -4.0), Vector3(0.0, 0.0, 0.0)]
	var expected_names: Array[String] = ["學校", "阿嬤家", "公園"]

	for i in range(3):
		game.set("route_index", i)
		game.set("phase", "await_question")
		game.call("_show_route_question")
		var answer_input: LineEdit = game.get("answer_input")
		answer_input.text = "0"
		game.call("_check_route_answer")
		_check(game.get("phase") == "await_question", "%s 錯答後不會解鎖" % expected_names[i])
		var feedback: Label = game.get("feedback_label")
		_check(feedback.text.contains("提示") or feedback.text.contains("想一想") or feedback.text.contains("每分鐘"), "%s 錯答顯示解題提示" % expected_names[i])

		answer_input.text = answers[i]
		game.call("_check_route_answer")
		_check(game.get("phase") == "travel", "%s 正確答案解鎖路線" % expected_names[i])
		game.call("_close_dialog")
		player.position = destinations[i]
		game.call("_check_arrival")
		_check(game.get("phase") == "delivered", "%s 到達後完成配送" % expected_names[i])
		_check(game.get("delivered_count") == i + 1, "%s 配送計數正確" % expected_names[i])
		game.call("_continue_after_delivery")
		if i < 2:
			_check(game.get("phase") == "await_question", "下一站需先解答數學題")
		else:
			_check(game.get("phase") == "return_home", "三站完成後進入返家階段")

	player.position = Vector3(0.0, 0.04, 8.0)
	game.call("_check_arrival")
	_check(game.get("phase") == "final_question", "回家後出現平均速率題")
	var final_input: LineEdit = game.get("answer_input")
	final_input.text = "0"
	game.call("_check_final_answer")
	_check(game.get("phase") == "final_question", "平均速率錯答後可重試")
	_check(game.get("feedback_label").text.contains("6,600 ÷ 22"), "平均速率錯答顯示提示")
	final_input.text = "300"
	game.call("_check_final_answer")
	_check(game.get("phase") == "complete", "答出 300 公尺／分鐘後通關")
	_check(game.get("dialog_stack").get_child(1).text.contains("布丁"), "通關畫面顯示飲料和甜點獎勵")

	if errors.is_empty():
		print("FLOW_SMOKE_OK: 操作移動、三站提示與答案、配送順序、返家平均速率與通關獎勵皆通過。")
		quit(0)
	else:
		for issue in errors:
			push_error(issue)
		quit(1)

func _check(condition: bool, description: String) -> void:
	if not condition:
		errors.append(description)
