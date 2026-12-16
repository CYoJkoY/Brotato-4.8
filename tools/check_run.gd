extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var menus = root.get_node("MenuData")
	var debug = root.get_node("DebugService")
	debug.custom_wave_duration = 2
	var progress = root.get_node("ProgressData")
	progress.settings.language = "zh"
	progress.settings.fullscreen = false
	if change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		quit(1)
		return
	if not await _wait_for_scene(menus.title_screen_scene):
		return
	var ui_service: Node = root.get_node("UIService")
	if not _check_legacy_font_metrics():
		quit(1)
		return
	var font_probe := Label.new()
	ui_service.apply_font(font_probe, load("res://resources/fonts/actual/base/font_40_outline.tres"))
	if font_probe.get_theme_constant("outline_size") != 1:
		push_error("Applying an outlined font did not enable the Label outline")
		font_probe.free()
		quit(1)
		return
	ui_service.apply_font(font_probe, load("res://resources/fonts/actual/base/font_22.tres"))
	if font_probe.get_theme_constant("outline_size") != 0:
		push_error("Applying a font without an outline retained the previous outline")
		font_probe.free()
		quit(1)
		return
	font_probe.free()
	var button_font_probe := Button.new()
	ui_service.apply_font(button_font_probe, load("res://resources/fonts/actual/base/font_35_outline.tres"))
	if button_font_probe.get_theme_constant("outline_size") != 2:
		push_error("Applying an outlined font did not enable the Button outline")
		button_font_probe.free()
		quit(1)
		return
	button_font_probe.free()
	var main_menu: Control = current_scene.get_node("%MainMenu")
	var start: Button = main_menu.get_node("%StartButton")
	var left_buttons: VBoxContainer = main_menu.get_node("MarginContainer/VBoxContainer/HBoxContainer/ButtonsLeft")
	var right_buttons: VBoxContainer = main_menu.get_node("MarginContainer/VBoxContainer/HBoxContainer/ButtonsRight")
	if start.alignment != HORIZONTAL_ALIGNMENT_LEFT:
		push_error("Main menu left-column labels must be left-aligned")
		quit(1)
		return
	for button in right_buttons.get_children():
		if button is Button and button.alignment != HORIZONTAL_ALIGNMENT_RIGHT:
			push_error("Main menu right-column labels must be right-aligned: " + button.name)
			quit(1)
			return
	for button in left_buttons.get_children():
		if button is Button and button.alignment != HORIZONTAL_ALIGNMENT_LEFT:
			push_error("Main menu left-column labels must be left-aligned: " + button.name)
			quit(1)
			return
	_check_bounds(start)
	var start_bounds := start.get_global_rect()
	var logo_container: Control = main_menu.get_node("%LogoContainer")
	for artwork in logo_container.find_children("*", "TextureRect", true, false):
		var artwork_bounds: Rect2 = artwork.get_global_rect()
		if artwork_bounds.intersects(start_bounds):
			push_error("Title logo overlaps the start button: %s and %s" % [artwork_bounds, start_bounds])
	await _capture("title")
	if not await _check_title_pages(current_scene.get_node("%Menus")):
		quit(1)
		return
	var music: AudioStreamPlayer = root.get_node("MusicManager").player
	if not music.playing:
		push_error("Expected music playback on the title screen")
	var motion := InputEventMouseMotion.new()
	motion.velocity = Vector2(1500, 0)
	root.push_input(motion)
	start.emit_signal("pressed")
	for path in [menus.character_selection_scene, menus.weapon_selection_scene, menus.difficulty_selection_scene]:
		if not await _wait_for_scene(path):
			return
		var inventory_root: Node = current_scene.get_node("%Inventory1")
		# 用鸭子类型检查，避免冒烟脚本在自动加载注册前编译期依赖游戏单例。
		var inventory: Node = inventory_root
		if not inventory.has_method("set_elements"):
			inventory = inventory_root.find_child("Inventory", true, false)
		if inventory == null or not inventory.has_method("set_elements"):
			inventory = inventory_root.find_child("Elements", true, false)
		if inventory == null or not inventory.has_method("set_elements"):
			push_error("No inventory grid in " + path)
			quit(1)
			return
		if path == menus.character_selection_scene:
			var character_animation: Node = current_scene.find_child("CharacterAnimation", true, false)
			if character_animation == null:
				push_error("Character preview animation node is missing")
				quit(1)
				return
			var preview_character: Node = character_animation.get_node_or_null("Character")
			var character_shadow: Node = preview_character.get_node_or_null("Shadow") if preview_character != null else null
			if character_shadow == null or preview_character == null or character_shadow.get_parent() != preview_character:
				push_error("Character preview shadow must be drawn behind the animated character")
				quit(1)
				return
			var preview_tiles: TileMap = character_animation.get_parent().get_node("TileMap")
			if preview_tiles.get_used_cells(0).size() != 9:
				push_error("Character preview background does not match the legacy tile layout")
				quit(1)
				return
			if not character_shadow.show_behind_parent:
				push_error("Character preview ground shadow is not drawn behind the character")
				quit(1)
				return
			var animation_player: AnimationPlayer = character_animation.get_node_or_null("AnimationPlayer")
			var idle_animation: Animation = animation_player.get_animation("idle") if animation_player != null else null
			var shadow_position_track := -1
			if idle_animation != null:
				for track_index in idle_animation.get_track_count():
					if idle_animation.track_get_path(track_index) == NodePath("Shadow:position"):
						shadow_position_track = track_index
						break
			if shadow_position_track == -1 or not idle_animation.track_is_enabled(shadow_position_track) or idle_animation.track_get_key_value(shadow_position_track, 0) != Vector2(0, 37.7334):
				push_error("Character preview ground shadow is not rendered at its grounded position")
				quit(1)
				return
			# 联机模式会在玩家数为 0 时清空所有已选角色，这条路径曾触发空 Timer 调用。
			# 切换模式会重建库存元素，因此必须在取得 choice 之前完成。
			var run_data = root.get_node("RunData")
			var coop_button: CheckButton = current_scene.get_node("%CoopButton")
			coop_button.button_pressed = true
			for frame in 30:
				await process_frame
			if not run_data.is_coop_run:
				push_error("Coop mode did not activate")
			coop_button.button_pressed = false
			for frame in 30:
				await process_frame
			if run_data.is_coop_run or run_data.get_player_count() != 1:
				push_error("Coop mode did not restore solo play")
			print("Coop mode toggled on and off")
		var choice = null
		for element in inventory.get_children():
			if not element is Button or not element.is_visible_in_tree():
				continue
			if not "is_special" in element:
				continue
			if element.get("is_special") == false and element.get("is_random") == false:
				choice = element
				break
		if choice == null:
			push_error("No selectable entry in " + path)
			quit(1)
			return
		choice.grab_focus()
		await process_frame
		_check_bounds(choice)
		_check_bounds(current_scene.get_node("%BackButton"))
		await _capture(path.get_file().get_basename())
		choice.get_parent().emit_signal("element_pressed", choice)
	if not await _wait_for_scene(menus.game_scene):
		return
	var animations: AnimationPlayer = current_scene._players[0].get_node("AnimationPlayer")
	for animation in ["RESET", "dance", "death", "idle", "landing", "move", "won"]:
		if not animations.has_animation(animation):
			push_error("Missing player animation " + animation)
	for frame in 60:
		await process_frame
	var player: Node2D = current_scene._players[0]
	var wave_timer_label: Label = current_scene.get_node("UI/HUD/WaveContainer/WaveTimerLabel")
	if not wave_timer_label.text.is_valid_int():
		push_error("Wave timer is not displayed as an integer: " + wave_timer_label.text)
		quit(1)
		return
	var starting_position := player.global_position
	_send_physical_key(KEY_D, true)
	for frame in 30:
		await physics_frame
	_send_physical_key(KEY_D, false)
	if player.global_position.x <= starting_position.x + 1.0:
		push_error("Player did not move right in response to input: %s -> %s" % [starting_position, player.global_position])
		quit(1)
		return
	print("Player movement input moved from %s to %s" % [starting_position, player.global_position])
	var effects_manager: Node = current_scene.get_node("EffectsManager")
	var hit_effect_scene: PackedScene = effects_manager.hit_effect
	var pool_id: int = hit_effect_scene.get_instance_id()
	var effects_before: int = effects_manager.current_graphical_effects
	effects_manager.play(hit_effect_scene, player.global_position, Vector2.ZERO)
	var played_hit_effect: Node2D
	for effect in current_scene._effects.get_children():
		if effect.get_meta("pool_id", -1) == pool_id:
			played_hit_effect = effect
			break
	if played_hit_effect == null:
		push_error("Hit effect was not created")
		quit(1)
		return
	for frame in 20:
		await physics_frame
	if not current_scene.is_in_pool(played_hit_effect) or effects_manager.current_graphical_effects >= effects_before + 1:
		push_error("Hit effect did not finish and return to the pool")
		quit(1)
		return
	print("Hit effect finished and returned to the pool")
	_check_bounds(current_scene.get_node("UI/HUD/WaveContainer/CurrentWaveLabel"))
	await _capture("wave")
	if not await _check_pause_and_upgrade(current_scene):
		quit(1)
		return
	if not await _wait_for_scene(menus.shop_scene):
		return
	_check_bounds(current_scene.get_node("%GoButton"))
	_check_bounds(current_scene.get_node("%RerollButton"))
	await _capture("shop")
	print("Wave one reached shop")
	root.emit_signal("close_requested")


func _send_physical_key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _check_legacy_font_metrics() -> bool:
	var font_directory := "res://resources/fonts/actual/base"
	for filename in DirAccess.get_files_at(font_directory):
		if not filename.ends_with(".tres"):
			continue
		var font: Font = load(font_directory.path_join(filename))
		var point_size: int = font.get_meta("point_size", 0)
		if point_size <= 0:
			push_error("Missing point size metadata in " + filename)
			return false
		var expected_height := font.get_height(point_size)
		var latin_height := font.get_string_size("Ag", HORIZONTAL_ALIGNMENT_LEFT, -1, point_size).y
		var cjk_height := font.get_string_size("中文", HORIZONTAL_ALIGNMENT_LEFT, -1, point_size).y
		if abs(latin_height - expected_height) > 1.0 or abs(cjk_height - expected_height) > 1.0:
			push_error("Font fallback line height differs for %s: font=%s latin=%s CJK=%s" % [filename, expected_height, latin_height, cjk_height])
			return false
	return true


func _check_title_pages(menus: Node) -> bool:
	var main_menu: Control = current_scene.get_node("%MainMenu")
	var title_pages: Array = [
		["%OptionsButton", "MenuOptions", "%MasterSlider", "options", 8],
		["%CodexButton", "MenuCodex", "%but_tab_challenger", "codex", 32],
		["%ModsButton", "MenuMods", "%ModInfoContainer", "mods", 8],
	]
	for page in title_pages:
		var button: Button = main_menu.get_node(page[0])
		var page_node: Control = menus.get_node(page[1])
		var label: String = page[3]
		if not button.is_visible_in_tree() or button.disabled:
			push_error("Unavailable title menu button for " + label)
			return false
		button.grab_focus()
		button.emit_signal("pressed")
		for frame in int(page[4]):
			await process_frame
		if not page_node.is_visible_in_tree():
			push_error("Failed to open " + label + " page")
			return false
		var viewport_bounds := root.get_visible_rect()
		var page_bounds := page_node.get_global_rect()
		if not page_bounds.grow(1).encloses(viewport_bounds) or not viewport_bounds.grow(1).encloses(page_bounds):
			push_error("Expected %s to fill %s, got %s" % [label, viewport_bounds, page_bounds])
			return false
		var back: Button = page_node.get_node("%BackButton")
		if back.tr(back.text) != "返回":
			push_error("Expected the Chinese Back label on the %s page, got %s" % [label, back.tr(back.text)])
			return false
		_check_bounds(back)
		_check_bounds(page_node.get_node(page[2]))
		if label == "options":
			var mute: CheckButton = page_node.get_node("%MuteOnFocusLostButton")
			if mute.get_theme_icon("checked") != load("res://ui/menus/global/check_button_on.png") or mute.get_theme_icon("unchecked") != load("res://ui/menus/global/check_button_off.png"):
				push_error("Options switch is not using the original checked and unchecked artwork")
				return false
			var audio_scroll: ScrollContainer = page_node.get_node("%AudioContainer").get_parent()
			_check_scroll_width(audio_scroll)
			_check_options_slider_values(page_node, audio_scroll)
		elif label == "codex":
			_check_scroll_width(page_node.get_node("%tab_challenges/VBoxContainer/HBoxContainer/ScrollContainer"))
		await _capture(label)
		back.emit_signal("pressed")
		for frame in 120:
			await process_frame
			if not page_node.is_visible_in_tree():
				break
		if page_node.is_visible_in_tree() or not main_menu.is_visible_in_tree():
			push_error("Failed to close " + label + " page")
			return false
	print("Title pages opened and closed: options, codex, mods")
	return true


func _check_pause_and_upgrade(game: Node) -> bool:
	var pause_menu = game.get_node("UI/PauseMenu")
	pause_menu.pause(0)
	for frame in 8:
		await process_frame
	if not pause_menu.is_visible_in_tree():
		push_error("Pause menu did not open")
		return false
	var main_menu: Control = pause_menu.get_node("Menus/MainMenu")
	for button_path in ["%ResumeButton", "%RestartButton", "%EndRunButton", "%CodexButton", "%OptionsButton", "%QuitButton"]:
		_check_bounds(main_menu.get_node(button_path))
	await _capture("pause")
	main_menu.get_node("%QuitButton").emit_signal("pressed")
	for frame in 2:
		await process_frame
	var confirmation: Control = pause_menu.get_node("Menus/MenuConfirm")
	var buttons: Control = confirmation.get_node("Buttons")
	var confirmation_bounds := buttons.get_global_rect()
	var viewport_center := root.get_visible_rect().get_center()
	if not confirmation.is_visible_in_tree() or confirmation_bounds.get_center().distance_to(viewport_center) > 2.0:
		push_error("Pause confirmation is not centered in the viewport: %s vs %s" % [confirmation_bounds, viewport_center])
		return false
	await _capture("pause_confirmation")
	confirmation.get_node("Buttons/CancelButton").emit_signal("pressed")
	for frame in 2:
		await process_frame
	pause_menu.unpause()
	for frame in 8:
		await process_frame
	if pause_menu.is_visible_in_tree() or get_tree_paused():
		push_error("Pause menu did not close")
		return false
	var upgrades_ui = game.get_node("UI/UpgradesUI")
	var upgrade = upgrades_ui.UpgradeToProcess.new()
	upgrade.level = 1
	upgrade.player_index = 0
	var upgrades_to_process := [[]]
	var consumables_to_process := [[]]
	upgrades_to_process[0].push_back(upgrade)
	if not upgrades_ui.show_options(consumables_to_process, upgrades_to_process):
		push_error("Upgrade selection did not open")
		return false
	for frame in 8:
		await process_frame
	_check_bounds(upgrades_ui)
	await _capture("upgrade")
	var player_container = upgrades_ui.get_node("%UpgradesUIPlayerContainer1")
	var upgrade_ui = null
	for child in player_container.find_children("*", "Control", true, false):
		if child.has_signal("choose_button_pressed") and child.is_visible_in_tree():
			upgrade_ui = child
			break
	if upgrade_ui == null:
		push_error("No visible upgrade choice")
		return false
	upgrade_ui.get_node("%ChooseButton").emit_signal("pressed")
	for frame in 8:
		await process_frame
	upgrades_ui.hide()
	print("Pause menu and upgrade selection opened")
	return true


func get_tree_paused() -> bool:
	return root.get_tree().paused


func _wait_for_scene(path: String) -> bool:
	for frame in 900:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == path:
			print("Entered " + path)
			for settle_frame in 8:
				await process_frame
			return true
	push_error("Timed out waiting for " + path)
	quit(1)
	return false


func _check_bounds(control: Control) -> void:
	var bounds := control.get_global_rect()
	if not control.is_visible_in_tree() or not bounds.has_area() or not root.get_visible_rect().grow(1).encloses(bounds):
		push_error("Misplaced %s at %s in %s" % [control.get_path(), bounds, root.get_visible_rect()])


func _check_scroll_width(scroll: ScrollContainer) -> void:
	_check_bounds(scroll)
	var content: Control = scroll.get_child(0)
	var scroll_bounds := scroll.get_global_rect()
	var scrollbar := scroll.get_v_scroll_bar()
	var right_edge := scrollbar.get_global_rect().position.x if scrollbar.visible else scroll_bounds.end.x
	var content_bounds := content.get_global_rect()
	if scroll.get_h_scroll_bar().visible or content_bounds.position.x < scroll_bounds.position.x - 1.0 or content_bounds.end.x > right_edge + 1.0:
		push_error("Horizontally clipped %s at %s (right edge %s)" % [content.get_path(), content_bounds, right_edge])


func _check_options_slider_values(options_page: Control, audio_scroll: ScrollContainer) -> void:
	var right_edge := audio_scroll.get_v_scroll_bar().get_global_rect().position.x if audio_scroll.get_v_scroll_bar().visible else audio_scroll.get_global_rect().end.x
	var sliders: VBoxContainer = options_page.get_node("%AudioContainer/VBoxContainer")
	for slider in sliders.get_children():
		var value: Control = slider.get_node("Value")
		var bounds := value.get_global_rect()
		if bounds.end.x > right_edge + 1.0:
			push_error("Options value label overlaps the scroll bar: %s ends at %s beyond %s" % [value.get_path(), bounds.end.x, right_edge])


func _capture(label: String) -> void:
	var output := OS.get_environment("SMOKE_SCREENSHOTS")
	if output.is_empty():
		return
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(output.path_join(label + ".png")) != OK:
		push_error("Failed to capture " + label)
