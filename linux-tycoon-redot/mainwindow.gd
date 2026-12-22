extends Control

var day_timer: Timer
var sys_timer: Timer 
var lbl_date: Label
var lbl_sys_time: Label 
var btn_pause: Button
var btn_speed: Button
var lbl_paused: Label
var btn_settings_top: Button 
var btn_close_top: Button
var can_main: Control

var sys_time_format: int = 1

var audio_player: AudioStreamPlayer
var playlist: Array[Dictionary] = []
var current_track_idx: int = 0
var is_muted: bool = false
var music_volume: float = 50.0

var btn_skip_prev: Button
var btn_skip_next: Button
var btn_mute: Button
var lbl_mp3: Label
var chk_mute: CheckBox
var chk_fullscreen: CheckBox

var btn_mp3_player: Button 
var con_mp3_player: DraggableWindow 
var playlist_vbox: VBoxContainer 

# --- NEW: Global references for the Jukebox controls ---
var btn_mp3_play: Button
var btn_mp3_pause: Button
var btn_mp3_stop: Button
var btn_mp3_shuf: Button
var lbl_mp3_time: Label
# -------------------------------------------------------

var tex_list: Texture2D
var tex_shuffle: Texture2D
var tex_stop: Texture2D
var tex_music_note: Texture2D # NEW: Music note icon for the MP3 ticker
var mp3_icon: TextureRect

var is_mp3_playing: bool = true 
var is_mp3_paused: bool = false # NEW: Tracks stream suspension
var is_shuffled: bool = true

var tex_save_as: Texture2D
var btn_save_as_top: Button
var con_confirm_save: DraggableWindow
var current_save_path: String = ""
var confirm_save_lbl: Label

# Sub-containers
var con_main_menu: DraggableWindow
var con_intro: DraggableWindow
var con_distro_stats: DraggableWindow
var con_distro_rank: DraggableWindow
var con_overview: DraggableWindow
var con_notifications: DraggableWindow
var con_package_selection: DraggableWindow
var con_worker_assignment: DraggableWindow
var con_sacrifice_worker: DraggableWindow
var con_new_release: DraggableWindow
var con_settings: DraggableWindow
var con_confirm_release: DraggableWindow 
var con_confirm_quit: DraggableWindow 
var con_confirm_desktop: DraggableWindow
var con_credits: DraggableWindow
var con_license: DraggableWindow
var con_music: DraggableWindow

# UI Element References for dynamic updates
var lbl_scenario: Label
var intro_step: int = 0
var intro_lbl: Label
var intro_txt_name: LineEdit
var intro_btn_next: Button

var stats_logo: TextureRect
var stats_lbl_name: Label
var stats_lbl_ver: Label
var stats_lbl_hype: Label
var stats_lbl_bugs: Label
var stats_lbl_size: Label
var stats_lbl_vol: Label
var stats_lbl_paid: Label
var stats_btn_packages: Button
var stats_btn_workers: Button
var stats_btn_release: Button
var stats_btn_save: Button

var overview_lbl_name: Label
var overview_lbl_users: Label
var overview_lbl_age: Label
var overview_lbl_rank: Label

var show_mp3_player: bool = true
var mp3_bg: ColorRect

var rank_vbox: VBoxContainer
var notif_lbl: RichTextLabel
var pkg_vbox: VBoxContainer
var pkg_sort_mode: int = 0
var btn_auto_select: Button

var work_list_vbox: VBoxContainer
var work_selected_idx: int = 0
var work_sort_mode: int = 0 # NEW: Tracks the Worker Assignment sort mode
var work_lbl_avail_paid: Label
var work_lbl_avail_vol: Label
var work_lbl_pkg_name: Label
var work_lbl_assign_paid: Label
var work_lbl_assign_vol: Label

var sac_lbl_avail: Label
var sac_lbl_results: Label
var release_lbl_text: Label

var file_dlg_save: FileDialog
var file_dlg_load: FileDialog
var file_dlg_scenario: FileDialog

var tex_tux: Texture2D
var tex_bryan: Texture2D
var tex_redot: Texture2D

var tex_pause: Texture2D
var tex_play: Texture2D
var tex_speed: Texture2D
var tex_settings: Texture2D
var tex_close: Texture2D
var tex_skip_prev: Texture2D
var tex_skip_next: Texture2D
var tex_mute: Texture2D
var tex_volume_up: Texture2D
var tex_add: Texture2D
var tex_remove: Texture2D

var tex_arrow_up: Texture2D
var tex_arrow_down: Texture2D
var tex_crown: Texture2D

var tex_cultist: Texture2D

var bryan_new_release: TextureRect
var btn_ok_new_release: Button

var tux_click_count: int = 0
var con_adventure: DraggableWindow
var adventure_terminal: RichTextLabel
var con_adventure_license: DraggableWindow
var con_confirm_leave_adventure: DraggableWindow

const HOTKEYS_CFG_PATH := "user://hotkeys.cfg"
const SPEED_WAIT_TIMES := {
	1: 1.0,
	2: 0.45,
	3: 0.15
}
const HOTKEY_ACTIONS := [
	["pause_toggle", "Pause / Play", KEY_SPACE],
	["speed_0", "Speed 0 (Pause)", KEY_0],
	["speed_1", "Speed 1 (Normal)", KEY_1],
	["speed_2", "Speed 2 (Fast)", KEY_2],
	["speed_3", "Speed 3 (Extreme)", KEY_3],
	["packages", "Edit Packages", KEY_P],
	["workers", "Assign Workers", KEY_A],
	["save", "Save Game", KEY_S],
	["quicksave", "Quicksave", KEY_F5],
	["mp3_player", "MP3 Player", KEY_M]
]

var game_speed: int = 1
var hotkeys: Dictionary = {}
var con_hotkeys: DraggableWindow
var hotkeys_vbox: VBoxContainer
var hotkeys_lbl_hint: Label
var rebinding_action: String = ""

var con_distro_inspect: DraggableWindow
var inspected_distro: DistroData = null
var inspect_lbl_title: Label
var inspect_lbl_stats: Label
var inspect_lbl_pkgs: Label
var inspect_graph: _UserGraphCanvas
var inspect_pkg_vbox: VBoxContainer

var con_medals: DraggableWindow
var medals_lbl_summary: Label
var medals_vbox: VBoxContainer

class _UserGraphCanvas extends Control:
	var history: Array[int] = []

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w <= 0.0 or h <= 0.0:
			return
		draw_rect(Rect2(0, 0, w, h), Color.WHITE)
		draw_rect(Rect2(0, 0, w, h), Color8(60, 107, 173), false, 1.0)

		var pad_l := 52.0
		var pad_r := 12.0
		var pad_t := 12.0
		var pad_b := 20.0
		var plot_w := maxf(1.0, w - pad_l - pad_r)
		var plot_h := maxf(1.0, h - pad_t - pad_b)
		var font := get_theme_default_font()

		# Subtle horizontal grid lines
		for step in range(4):
			var gy := pad_t + plot_h * (float(step) / 3.0)
			draw_line(Vector2(pad_l, gy), Vector2(w - pad_r, gy), Color8(230, 236, 244), 1.0)

		if history.is_empty():
			if font != null:
				draw_string(font, Vector2(pad_l + 10.0, pad_t + plot_h * 0.5), "No history recorded yet.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color8(100, 100, 100))
			return

		var min_v: int = history[0]
		var max_v: int = history[0]
		for v in history:
			if v < min_v: min_v = v
			if v > max_v: max_v = v
		var span := maxf(1.0, float(max_v - min_v))

		var first_v: int = history[0]
		var last_v: int = history[history.size() - 1]
		var line_col := Color8(46, 139, 87) if last_v > first_v else (Color8(192, 57, 43) if last_v < first_v else Color8(60, 107, 173))

		var pts := PackedVector2Array()
		var n := history.size()
		if n == 1:
			var y_mid := pad_t + plot_h * 0.5
			pts.append(Vector2(pad_l, y_mid))
			pts.append(Vector2(pad_l + plot_w, y_mid))
		else:
			for i in range(n):
				var x := pad_l + plot_w * (float(i) / float(n - 1))
				var norm := (float(history[i] - min_v) / span) if max_v != min_v else 0.5
				var y := pad_t + plot_h * (1.0 - norm)
				pts.append(Vector2(x, y))

		draw_polyline(pts, line_col, 2.0, true)
		if n <= 30:
			for pt in pts:
				draw_circle(pt, 2.2, line_col)

		if font != null:
			draw_string(font, Vector2(4.0, pad_t + 9.0), str(max_v), HORIZONTAL_ALIGNMENT_LEFT, pad_l - 6.0, 9, Color8(70, 70, 70))
			draw_string(font, Vector2(4.0, pad_t + plot_h + 2.0), str(min_v), HORIZONTAL_ALIGNMENT_LEFT, pad_l - 6.0, 9, Color8(70, 70, 70))
			var start_lbl := "%dd ago" % (n - 1) if n > 1 else "Start"
			draw_string(font, Vector2(pad_l, h - 5.0), start_lbl, HORIZONTAL_ALIGNMENT_LEFT, 80.0, 9, Color8(90, 90, 90))
			draw_string(font, Vector2(w - pad_r - 45.0, h - 5.0), "Today", HORIZONTAL_ALIGNMENT_RIGHT, 45.0, 9, Color8(90, 90, 90))

func _ready() -> void:
	if ResourceLoader.exists("res://Tux32x32.png"):
		tex_tux = load("res://Tux32x32.png")
	if ResourceLoader.exists("res://Bryan.png"):
		tex_bryan = load("res://Bryan.png")
	if ResourceLoader.exists("res://redot.png"):
		tex_redot = load("res://redot.png")
		
	if ResourceLoader.exists("res://icons/pause_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_pause = load("res://icons/pause_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/play_arrow_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_play = load("res://icons/play_arrow_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/speed_48dp_E3E3E3_FILL0_wght400_GRAD0_opsz48.png"):
		tex_speed = load("res://icons/speed_48dp_E3E3E3_FILL0_wght400_GRAD0_opsz48.png")
	if ResourceLoader.exists("res://icons/settings_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_settings = load("res://icons/settings_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/close_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_close = load("res://icons/close_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/save_as_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_save_as = load("res://icons/save_as_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
		
	if ResourceLoader.exists("res://icons/skip_previous_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_skip_prev = load("res://icons/skip_previous_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/skip_next_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_skip_next = load("res://icons/skip_next_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/volume_off_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_mute = load("res://icons/volume_off_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/volume_up_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_volume_up = load("res://icons/volume_up_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
		
	if ResourceLoader.exists("res://icons/add_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_add = load("res://icons/add_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/remove_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_remove = load("res://icons/remove_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")

	if ResourceLoader.exists("res://icons/list_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_list = load("res://icons/list_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/stop_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_stop = load("res://icons/stop_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/shuffle_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png"):
		tex_shuffle = load("res://icons/shuffle_18dp_E3E3E3_FILL1_wght700_GRAD0_opsz20.png")
	if ResourceLoader.exists("res://icons/music_note_2_18dp_E3E3E3_FILL1_wght400_GRAD0_opsz20.png"):
		tex_music_note = load("res://icons/music_note_2_18dp_E3E3E3_FILL1_wght400_GRAD0_opsz20.png")
# Arrow Up
	if ResourceLoader.exists("res://icons/arrow_upward_18dp_000000_FILL0_wght400_GRAD0_opsz20.png"):
		tex_arrow_up = load("res://icons/arrow_upward_18dp_000000_FILL0_wght400_GRAD0_opsz20.png")
	elif ResourceLoader.exists("res://arrow_upward_18dp_000000_FILL0_wght400_GRAD0_opsz20.png"):
		tex_arrow_up = load("res://arrow_upward_18dp_000000_FILL0_wght400_GRAD0_opsz20.png")
		
	# Arrow Down
	if ResourceLoader.exists("res://icons/arrow_downward_18dp_000000_FILL0_wght400_GRAD0_opsz20.png"):
		tex_arrow_down = load("res://icons/arrow_downward_18dp_000000_FILL0_wght400_GRAD0_opsz20.png")
	elif ResourceLoader.exists("res://arrow_downward_18dp_000000_FILL0_wght400_GRAD0_opsz20.png"):
		tex_arrow_down = load("res://arrow_downward_18dp_000000_FILL0_wght400_GRAD0_opsz20.png")
	
	if ResourceLoader.exists("res://icons/crown_18dp_000000_FILL0_wght400_GRAD0_opsz20.png"):
		tex_crown = load("res://icons/crown_18dp_000000_FILL0_wght400_GRAD0_opsz20.png")
	elif ResourceLoader.exists("res://crown_18dp_000000_FILL0_wght400_GRAD0_opsz20.png"):
		tex_crown = load("res://crown_18dp_000000_FILL0_wght400_GRAD0_opsz20.png")

	if ResourceLoader.exists("res://Cultist.png"):
		tex_cultist = load("res://Cultist.png")

	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	audio_player.finished.connect(_on_track_finished)
	
	_add_track("res://music/alex-morgan-downtempo-chill-electronic-528322.mp3", "Alex Morgan — Downtempo Chill Electronic")
	_add_track("res://music/amplify_music-jazz-cafe-music-electric-velvet-groove-337638.mp3", "Amplify Music — Jazz Cafe Music")
	_add_track("res://music/kulakovka-inspiring-downtempo-278455.mp3", "Kulakovka — Inspiring Downtempo")
	_add_track("res://music/soundsurfer-downtempo-613674.mp3", "Soundsurfer — Downtempo")
	_add_track("res://music/turning_pages-kindling-the-flame-479806.mp3", "Turning Pages — Kindling The Flame")
	_add_track("res://music/alex-morgan-acid-jazz-cafe-lounge-groove-573653.mp3", "Alex Morgan — Acid Jazz Cafe")
	_add_track("res://music/tunetank-inspiring-downtempo-348057.mp3", "Tunetank — Inspiring Downtempo")
	_add_track("res://music/pavetraxx-digital-beauty-264973.mp3", "Pavetraxx — Digital Beauty")
	_add_track("res://music/sergepavkinmusic-looking-at-the-horizon-148802.mp3", "Serge Pavkin — Looking at the Horizon")
	_add_track("res://music/tunetank-downtempo-beat-347779.mp3", "Tunetank — Downtempo Beat") # NEW: Track 10
	
	playlist.shuffle()

	_load_hotkeys()
	_apply_xojo_theme()
	_build_base_layout()
	_build_con_main_menu()
	_build_con_intro()
	_build_con_distro_stats()
	_build_con_overview()
	_build_con_distro_rank()
	_build_con_notifications()
	_build_con_package_selection()
	_build_con_worker_assignment()
	_build_con_sacrifice_worker()
	_build_con_new_release()
	_build_con_settings()
	_build_con_hotkeys()
	_build_con_medals()
	_build_con_distro_inspect()
	_build_con_confirm_release() 
	_build_con_confirm_quit()
	_build_con_confirm_desktop()
	_build_con_confirm_save()
	_build_con_credits()
	_build_con_music()
	_build_con_mp3_player()
	_build_con_license()
	_build_dialogs()
	_build_con_adventure()
	_build_con_adventure_license()
	_build_con_confirm_leave_adventure()
	_refresh_hotkey_tooltips()

	GameManager.stats_updated.connect(_on_stats_updated)
	GameManager.message_added.connect(_on_message_added)
	GameManager.scenario_loaded.connect(func(s_name: String): lbl_scenario.text = "Scenario: " + s_name)

	resized.connect(_setup_initial_positions)
	_setup_initial_positions()
	_hide_all_containers()
	con_main_menu.visible = true
	
	pause_game() 
	lbl_date.text = ""
	
	if playlist.size() > 0:
		_play_track(0)
		_update_volume()

func _add_track(path: String, title: String) -> void:
	if ResourceLoader.exists(path):
		var stream = load(path)
		# NEW: Added "enabled" state
		playlist.append({"stream": stream, "title": title, "enabled": true})

func _play_track(idx: int, step: int = 1) -> void:
	if playlist.is_empty():
		return

	# Prevent infinite loops if everything is disabled
	var any_enabled := false
	for track in playlist:
		if track["enabled"]:
			any_enabled = true
			break
	if not any_enabled:
		audio_player.stop()
		is_mp3_playing = false
		is_mp3_paused = false
		audio_player.stream_paused = false
		if lbl_mp3 != null:
			lbl_mp3.text = "No Tracks Enabled"
		_sync_mp3_ui()
		if playlist_vbox != null:
			_refresh_mp3_list()
		return

	# Step forward or backward until we find an enabled track
	var dir := -1 if step < 0 else 1
	var attempts := 0
	current_track_idx = posmod(idx, playlist.size())
	while not playlist[current_track_idx]["enabled"] and attempts < playlist.size():
		current_track_idx = posmod(current_track_idx + dir, playlist.size())
		attempts += 1

	var track = playlist[current_track_idx]
	
	# Purge the engine lockup state before assigning a new track
	audio_player.stream_paused = false 
	audio_player.stream = track["stream"]
	
	if is_mp3_playing:
		audio_player.play()
		if is_mp3_paused:
			audio_player.stream_paused = true
	else:
		audio_player.stop()
		
	if lbl_mp3 != null:
		lbl_mp3.text = track["title"]
		
	_sync_mp3_ui()
	_update_mp3_time_label()

	if playlist_vbox != null:
		_refresh_mp3_list()

func _format_mmss(sec: float) -> String:
	var s := maxi(0, int(sec))
	return "%d:%02d" % [s / 60, s % 60]

func _update_mp3_time_label() -> void:
	if lbl_mp3_time == null:
		return
	if audio_player == null or audio_player.stream == null or not is_mp3_playing:
		var total_str := "0:00"
		if audio_player != null and audio_player.stream != null:
			total_str = _format_mmss(audio_player.stream.get_length())
		lbl_mp3_time.text = "0:00 / " + total_str
		return
	var pos := audio_player.get_playback_position()
	var total := audio_player.stream.get_length()
	lbl_mp3_time.text = "%s / %s" % [_format_mmss(pos), _format_mmss(total)]

func _on_track_finished() -> void:
	_play_track(current_track_idx + 1)

func _update_volume() -> void:
	if audio_player == null: return
	if is_muted or music_volume <= 0.0:
		audio_player.volume_db = -80.0
	else:
		audio_player.volume_db = linear_to_db(music_volume / 100.0)
		
func _on_mute_toggled() -> void:
	is_muted = !is_muted
	btn_mute.icon = tex_mute if is_muted else tex_volume_up
	_set_desktop_tooltip(btn_mute, "Unmute Music" if is_muted else "Mute Music")
	if chk_mute != null:
		chk_mute.set_pressed_no_signal(is_muted)
	_update_volume()

func _update_mp3_visibility() -> void:
	if btn_mp3_player != null: btn_mp3_player.visible = show_mp3_player
	if btn_skip_prev != null: btn_skip_prev.visible = show_mp3_player
	if btn_skip_next != null: btn_skip_next.visible = show_mp3_player
	if btn_mute != null: btn_mute.visible = show_mp3_player
	if mp3_bg != null: mp3_bg.visible = show_mp3_player

func _sync_mp3_ui() -> void:
	if btn_mp3_play != null:
		btn_mp3_play.disabled = (is_mp3_playing and not is_mp3_paused)
		
		btn_mp3_pause.disabled = (not is_mp3_playing or is_mp3_paused)
		
		btn_mp3_stop.disabled = not is_mp3_playing
		
		btn_mp3_shuf.modulate = Color.WHITE if is_shuffled else Color(0.5, 0.5, 0.5, 1.0)

func _has_blocking_modal_open() -> bool:
	for modal in [con_package_selection, con_worker_assignment, con_sacrifice_worker, con_new_release, con_confirm_release, con_confirm_save, con_confirm_quit, con_adventure]:
		if modal != null and modal.visible:
			return true
	return false

func _load_hotkeys() -> void:
	hotkeys.clear()
	for entry in HOTKEY_ACTIONS:
		hotkeys[entry[0]] = entry[2]
	var cfg := ConfigFile.new()
	if cfg.load(HOTKEYS_CFG_PATH) == OK:
		for entry in HOTKEY_ACTIONS:
			var action_id: String = entry[0]
			var saved_code: int = int(cfg.get_value("hotkeys", action_id, entry[2]))
			if saved_code != KEY_NONE:
				hotkeys[action_id] = saved_code

func _save_hotkeys() -> void:
	var cfg := ConfigFile.new()
	for entry in HOTKEY_ACTIONS:
		var action_id: String = entry[0]
		cfg.set_value("hotkeys", action_id, int(hotkeys.get(action_id, entry[2])))
	cfg.save(HOTKEYS_CFG_PATH)

func _get_hotkey_label(action_id: String) -> String:
	var code: int = int(hotkeys.get(action_id, KEY_NONE))
	if code == KEY_NONE:
		return "Unbound"
	var text := OS.get_keycode_string(code)
	return text if not text.is_empty() else str(code)

func _refresh_hotkey_tooltips() -> void:
	if btn_mp3_player != null:
		_set_desktop_tooltip(btn_mp3_player, "MP3 Player (%s)" % _get_hotkey_label("mp3_player"))
	if btn_pause != null:
		var pause_verb := "Resume Game" if GameManager.is_paused else "Pause Game"
		_set_desktop_tooltip(btn_pause, "%s (%s)" % [pause_verb, _get_hotkey_label("pause_toggle")])
	if btn_speed != null:
		var spd_names := {1: "Normal (1x)", 2: "Fast (2x)", 3: "Extreme (3x)"}
		var spd_label: String = "Paused (0x)" if GameManager.is_paused else spd_names.get(game_speed, "Normal (1x)")
		_set_desktop_tooltip(btn_speed, "Game Speed: %s — Click to cycle (%s/%s/%s)" % [
			spd_label, _get_hotkey_label("speed_1"), _get_hotkey_label("speed_2"), _get_hotkey_label("speed_3")
		])
	if stats_btn_packages != null:
		_set_desktop_tooltip(stats_btn_packages, "Edit Packages (%s)" % _get_hotkey_label("packages"))
	if stats_btn_workers != null:
		_set_desktop_tooltip(stats_btn_workers, "Assign Workers (%s)" % _get_hotkey_label("workers"))
	if stats_btn_save != null:
		_set_desktop_tooltip(stats_btn_save, "Save (%s) / Quicksave (%s)" % [_get_hotkey_label("save"), _get_hotkey_label("quicksave")])

func _is_text_input_focused() -> bool:
	var focused := get_viewport().gui_get_focus_owner()
	if focused is LineEdit or focused is TextEdit:
		return true
	if (file_dlg_save != null and file_dlg_save.visible) or (file_dlg_load != null and file_dlg_load.visible) or (file_dlg_scenario != null and file_dlg_scenario.visible):
		return true
	return false

func _open_settings_window() -> void:
	if chk_fullscreen != null:
		var mode := DisplayServer.window_get_mode()
		chk_fullscreen.set_pressed_no_signal(mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	center_container(con_settings)
	con_settings.visible = true
	con_settings.move_to_front()

func _reset_pause_button_ui() -> void:
	GameManager.is_paused = false
	game_speed = 1
	if day_timer != null:
		day_timer.wait_time = SPEED_WAIT_TIMES[1]
	if btn_pause != null:
		btn_pause.icon = tex_pause
	_refresh_hotkey_tooltips()

func _update_speed_indicator() -> void:
	if lbl_paused == null:
		return
	var not_started := GameManager.my_distro == null or GameManager.my_distro.released_ver <= 0
	if not_started or (con_main_menu != null and (con_main_menu.visible or con_intro.visible)):
		lbl_paused.visible = false
		return
	if GameManager.is_paused or _has_blocking_modal_open() or (day_timer != null and day_timer.is_stopped()):
		lbl_paused.text = "Paused"
		lbl_paused.visible = true
	elif game_speed == 2:
		lbl_paused.text = "2x Speed"
		lbl_paused.visible = true
	elif game_speed == 3:
		lbl_paused.text = "3x Speed"
		lbl_paused.visible = true
	else:
		lbl_paused.visible = false

func _cycle_game_speed() -> void:
	if GameManager.is_paused:
		_set_game_speed(game_speed if game_speed >= 1 else 1)
	else:
		var next_spd := (game_speed % 3) + 1
		_set_game_speed(next_spd)

func _set_game_speed(spd: int) -> void:
	if con_main_menu.visible or con_intro.visible or _has_blocking_modal_open():
		return
	if GameManager.my_distro == null or GameManager.my_distro.released_ver <= 0:
		return
	if spd <= 0:
		GameManager.is_paused = true
		if btn_pause != null:
			btn_pause.icon = tex_play
		if btn_speed != null:
			btn_speed.disabled = true
		_refresh_hotkey_tooltips()
		_update_speed_indicator()
	else:
		game_speed = clampi(spd, 1, 3)
		day_timer.wait_time = SPEED_WAIT_TIMES[game_speed]
		if GameManager.is_paused:
			GameManager.is_paused = false
		if day_timer.is_stopped():
			day_timer.start()
		if btn_pause != null:
			btn_pause.icon = tex_pause
		if btn_speed != null:
			btn_speed.disabled = false
		_refresh_hotkey_tooltips()
		_update_speed_indicator()

func _toggle_mp3_player() -> void:
	if con_mp3_player.visible:
		con_mp3_player.visible = false
	else:
		_update_mp3_time_label()
		center_container(con_mp3_player)
		con_mp3_player.visible = true
		con_mp3_player.move_to_front()

func _open_package_selection() -> void:
	pause_game()
	_hide_all_containers()
	_set_distro_stats_compact(true)
	con_distro_stats.visible = true
	_refresh_distro_stats()
	_position_beside_dev_window(con_package_selection)
	_refresh_package_selection()
	con_package_selection.visible = true

func _open_worker_assignment() -> void:
	pause_game()
	_hide_all_containers()
	_set_distro_stats_compact(true)
	con_distro_stats.visible = true
	_refresh_distro_stats()
	work_selected_idx = 0
	_position_beside_dev_window(con_worker_assignment)
	_refresh_worker_assignment()
	con_worker_assignment.visible = true

func _get_default_save_filename() -> String:
	if GameManager.my_distro != null and not GameManager.my_distro.name.strip_edges().is_empty():
		return GameManager.my_distro.name.strip_edges().validate_filename() + ".json"
	return "SaveGame.json"

func _trigger_save() -> void:
	pause_game()
	if current_save_path.is_empty() or not FileAccess.file_exists(current_save_path):
		file_dlg_save.current_file = _get_default_save_filename()
		file_dlg_save.popup_centered()
	else:
		confirm_save_lbl.text = "Overwrite existing save file\n\"%s\"?" % current_save_path.get_file()
		center_container(con_confirm_save)
		con_confirm_save.visible = true
		con_confirm_save.move_to_front()

func _trigger_quicksave() -> void:
	if current_save_path.is_empty() or not FileAccess.file_exists(current_save_path):
		pause_game()
		file_dlg_save.current_file = _get_default_save_filename()
		file_dlg_save.popup_centered()
		return
	var f := FileAccess.open(current_save_path, FileAccess.WRITE)
	if f:
		var out := GameManager.generate_save_xml() if current_save_path.ends_with(".lts") else GameManager.generate_save_json()
		f.store_string(out)
		f.close()
		GameManager.show_message("Quicksaved: %s" % current_save_path.get_file())

func _is_hud_action_available() -> bool:
	return con_distro_stats != null and con_distro_stats.visible and not con_main_menu.visible and not con_intro.visible and not _has_blocking_modal_open()

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.is_echo():
		return

	# Key capture mode inside the Hotkeys rebinding window
	if not rebinding_action.is_empty():
		var code: int = event.keycode
		if code == KEY_ESCAPE:
			rebinding_action = ""
			if hotkeys_lbl_hint != null:
				hotkeys_lbl_hint.text = "Rebinding cancelled. Click a key to rebind."
			_refresh_hotkeys_list()
			get_viewport().set_input_as_handled()
			return
		if code in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_CAPSLOCK]:
			return
		var prev_code: int = int(hotkeys.get(rebinding_action, KEY_NONE))
		var swapped_name := ""
		for entry in HOTKEY_ACTIONS:
			var other_id: String = entry[0]
			if other_id != rebinding_action and int(hotkeys.get(other_id, KEY_NONE)) == code:
				hotkeys[other_id] = prev_code
				swapped_name = entry[1]
				break
		hotkeys[rebinding_action] = code
		var bound_name := rebinding_action
		for entry in HOTKEY_ACTIONS:
			if entry[0] == rebinding_action:
				bound_name = entry[1]
				break
		rebinding_action = ""
		_save_hotkeys()
		_refresh_hotkey_tooltips()
		_refresh_hotkeys_list()
		if hotkeys_lbl_hint != null:
			if not swapped_name.is_empty():
				hotkeys_lbl_hint.text = "Bound \"%s\" to %s (swapped with \"%s\")." % [bound_name, OS.get_keycode_string(code), swapped_name]
			else:
				hotkeys_lbl_hint.text = "Bound \"%s\" to %s." % [bound_name, OS.get_keycode_string(code)]
		get_viewport().set_input_as_handled()
		return

	if _is_text_input_focused():
		return
	if con_hotkeys != null and con_hotkeys.visible:
		if event.keycode == KEY_ESCAPE:
			con_hotkeys.visible = false
			_open_settings_window()
			get_viewport().set_input_as_handled()
		return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return

	var key: int = event.keycode
	if key == KEY_MEDIAPLAY:
		if is_mp3_playing and not is_mp3_paused:
			is_mp3_paused = true
			audio_player.stream_paused = true
		else:
			is_mp3_playing = true
			is_mp3_paused = false
			audio_player.stream_paused = false
			if not audio_player.playing and audio_player.stream != null:
				audio_player.play()
		_sync_mp3_ui()
		_update_mp3_time_label()
		get_viewport().set_input_as_handled()
		return
	elif key == KEY_MEDIASTOP:
		is_mp3_playing = false
		is_mp3_paused = false
		audio_player.stream_paused = false
		audio_player.stop()
		_sync_mp3_ui()
		_update_mp3_time_label()
		get_viewport().set_input_as_handled()
		return
	elif key == KEY_MEDIAPREVIOUS:
		_play_track(current_track_idx - 1, -1)
		get_viewport().set_input_as_handled()
		return
	elif key == KEY_MEDIANEXT:
		_play_track(current_track_idx + 1, 1)
		get_viewport().set_input_as_handled()
		return

	if key == int(hotkeys.get("mp3_player", KEY_M)):
		_toggle_mp3_player()
		get_viewport().set_input_as_handled()
	elif key == int(hotkeys.get("pause_toggle", KEY_SPACE)):
		if _is_hud_action_available() and btn_pause != null and not btn_pause.disabled:
			_on_btn_pause_pressed()
			get_viewport().set_input_as_handled()
	elif key == int(hotkeys.get("speed_0", KEY_0)):
		if _is_hud_action_available() and btn_pause != null and not btn_pause.disabled:
			_set_game_speed(0)
			get_viewport().set_input_as_handled()
	elif key == int(hotkeys.get("speed_1", KEY_1)):
		if _is_hud_action_available() and btn_pause != null and not btn_pause.disabled:
			_set_game_speed(1)
			get_viewport().set_input_as_handled()
	elif key == int(hotkeys.get("speed_2", KEY_2)):
		if _is_hud_action_available() and btn_pause != null and not btn_pause.disabled:
			_set_game_speed(2)
			get_viewport().set_input_as_handled()
	elif key == int(hotkeys.get("speed_3", KEY_3)):
		if _is_hud_action_available() and btn_pause != null and not btn_pause.disabled:
			_set_game_speed(3)
			get_viewport().set_input_as_handled()
	elif key == int(hotkeys.get("packages", KEY_P)):
		if _is_hud_action_available() and stats_btn_packages != null and not stats_btn_packages.disabled:
			_open_package_selection()
			get_viewport().set_input_as_handled()
	elif key == int(hotkeys.get("workers", KEY_A)):
		if _is_hud_action_available() and stats_btn_workers != null and not stats_btn_workers.disabled:
			_open_worker_assignment()
			get_viewport().set_input_as_handled()
	elif key == int(hotkeys.get("save", KEY_S)):
		if _is_hud_action_available() and stats_btn_save != null and not stats_btn_save.disabled:
			_trigger_save()
			get_viewport().set_input_as_handled()
	elif key == int(hotkeys.get("quicksave", KEY_F5)):
		if _is_hud_action_available() and stats_btn_save != null and not stats_btn_save.disabled:
			_trigger_quicksave()
			get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.is_echo():
		if event.keycode == KEY_ESCAPE:
			if con_hotkeys != null and con_hotkeys.visible:
				rebinding_action = ""
				con_hotkeys.visible = false
				_open_settings_window()
			elif con_medals != null and con_medals.visible:
				con_medals.visible = false
				_open_settings_window()
			elif con_distro_inspect != null and con_distro_inspect.visible:
				con_distro_inspect.visible = false
			elif con_confirm_leave_adventure.visible:
				con_confirm_leave_adventure.visible = false
			elif con_adventure_license.visible:
				con_adventure_license.visible = false
			elif con_adventure.visible:
				center_container(con_confirm_leave_adventure)
				con_confirm_leave_adventure.visible = true
				con_confirm_leave_adventure.move_to_front()
			elif con_confirm_desktop.visible:
				con_confirm_desktop.visible = false
			elif con_confirm_quit.visible:
				con_confirm_quit.visible = false
				unpause_game()
			elif con_confirm_release.visible:
				con_confirm_release.visible = false
				unpause_game()
			elif con_confirm_save.visible:
				con_confirm_save.visible = false
				unpause_game()
			elif con_license.visible:
				con_license.visible = false
				con_credits.visible = true
			elif con_music.visible:
				con_music.visible = false
				con_credits.visible = true
			elif con_credits.visible:
				con_credits.visible = false
			elif con_settings.visible:
				con_settings.visible = false
			elif con_mp3_player.visible:
				con_mp3_player.visible = false
			else:
				_trigger_quit_dialog()
			get_viewport().set_input_as_handled()

func _trigger_quit_dialog() -> void:
	pause_game()
	if con_main_menu.visible:
		center_container(con_confirm_desktop)
		con_confirm_desktop.visible = true
		con_confirm_desktop.move_to_front()
	else:
		center_container(con_confirm_quit)
		con_confirm_quit.visible = true
		con_confirm_quit.move_to_front()

func _apply_xojo_theme() -> void:
	var t := Theme.new()
	t.default_font_size = 13 

	var sb_normal := _make_btn_style(Color8(89, 131, 192), Color8(60, 107, 173))
	var sb_hover := _make_btn_style(Color8(47, 92, 159), Color8(60, 107, 173))
	var sb_pressed := _make_btn_style(Color8(35, 75, 140), Color8(60, 107, 173))
	var sb_disabled := _make_btn_style(Color8(59, 101, 162), Color8(60, 107, 173))

	t.set_stylebox("normal", "Button", sb_normal)
	t.set_stylebox("hover", "Button", sb_hover)
	t.set_stylebox("pressed", "Button", sb_pressed)
	t.set_stylebox("disabled", "Button", sb_disabled)
	t.set_stylebox("focus", "Button", sb_normal)

	t.set_color("font_color", "Button", Color.WHITE)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color8(200, 200, 200))
	t.set_color("icon_disabled_color", "Button", Color(1, 1, 1, 0.5)) # Updated for perfect disabled wash

	var sb_empty := StyleBoxEmpty.new()
	t.set_stylebox("normal", "CheckBox", sb_empty)
	t.set_stylebox("hover", "CheckBox", sb_empty)
	t.set_stylebox("pressed", "CheckBox", sb_empty)
	t.set_stylebox("hover_pressed", "CheckBox", sb_empty)
	t.set_stylebox("focus", "CheckBox", sb_empty)

	var sb_edit := _make_btn_style(Color.WHITE, Color8(60, 107, 173))
	t.set_stylebox("normal", "LineEdit", sb_edit)
	t.set_stylebox("focus", "LineEdit", sb_edit)
	t.set_color("font_color", "LineEdit", Color.BLACK)
	t.set_color("caret_color", "LineEdit", Color.BLACK)
	
	var sb_window := StyleBoxFlat.new()
	sb_window.bg_color = Color8(180, 198, 228) 
	sb_window.border_color = Color8(60, 107, 173) 
	sb_window.set_border_width_all(4)
	t.set_stylebox("panel", "Window", sb_window)
	
	var sb_embedded := sb_window.duplicate()
	sb_embedded.expand_margin_top = 28 
	t.set_stylebox("embedded_border", "Window", sb_embedded)
	t.set_stylebox("embedded_unfocused_border", "Window", sb_embedded)
	
	var sb_inner := StyleBoxFlat.new()
	sb_inner.bg_color = Color8(89, 131, 192) 
	sb_inner.border_color = Color8(60, 107, 173)
	sb_inner.set_border_width_all(1)
	t.set_stylebox("panel", "Tree", sb_inner)
	t.set_stylebox("panel", "ItemList", sb_inner)
	
	t.set_color("font_color", "Tree", Color.WHITE)
	t.set_color("font_color", "ItemList", Color.WHITE)
	t.set_color("title_color", "Window", Color.BLACK)
	t.set_font_size("title_font_size", "Window", 13)

	var sb_tooltip := _make_btn_style(Color.BLACK, Color.BLACK)
	sb_tooltip.content_margin_left = 8
	sb_tooltip.content_margin_right = 8
	sb_tooltip.content_margin_top = 4
	sb_tooltip.content_margin_bottom = 4
	t.set_stylebox("panel", "TooltipPanel", sb_tooltip)
	t.set_color("font_color", "TooltipLabel", Color.WHITE)
	t.set_font_size("font_size", "TooltipLabel", 11)

	theme = t

func _set_desktop_tooltip(ctrl: Control, tip: String) -> void:
	if OS.get_name() in ["Windows", "macOS", "Linux", "FreeBSD", "NetBSD", "OpenBSD", "BSD"]:
		ctrl.tooltip_text = tip

func _make_btn_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb

func _build_base_layout() -> void:
	var bg := ColorRect.new()
	bg.color = Color8(180, 198, 228)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	if ResourceLoader.exists("res://WinBorder/Background.png"):
		var bg_tex := TextureRect.new()
		bg_tex.texture = load("res://WinBorder/Background.png")
		bg_tex.stretch_mode = TextureRect.STRETCH_TILE
		bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(bg_tex)

	var top_bar := Control.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 26 
	add_child(top_bar)
	
	lbl_sys_time = Label.new()
	lbl_sys_time.anchor_left = 0.0
	lbl_sys_time.anchor_right = 0.0
	lbl_sys_time.offset_left = 5 
	lbl_sys_time.offset_right = 85
	lbl_sys_time.offset_top = 2
	lbl_sys_time.offset_bottom = 24
	lbl_sys_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lbl_sys_time.add_theme_color_override("font_color", Color.BLACK)
	lbl_sys_time.visible = false
	top_bar.add_child(lbl_sys_time)

	lbl_date = Label.new()
	lbl_date.anchor_left = 0.0
	lbl_date.anchor_right = 0.5
	lbl_date.offset_left = 85
	lbl_date.offset_right = -215
	lbl_date.offset_top = 2
	lbl_date.offset_bottom = 24
	lbl_date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_date.mouse_filter = Control.MOUSE_FILTER_STOP
	lbl_date.add_theme_color_override("font_color", Color.BLACK)
	lbl_date.visible = false
	top_bar.add_child(lbl_date)

	var sb_icon_btn := StyleBoxFlat.new()
	sb_icon_btn.bg_color = Color8(89, 131, 192)
	sb_icon_btn.border_color = Color8(60, 107, 173)
	sb_icon_btn.set_border_width_all(1)
	
	var sb_icon_hover := sb_icon_btn.duplicate()
	sb_icon_hover.bg_color = Color8(47, 92, 159)
	
	var sb_icon_pressed := sb_icon_btn.duplicate()
	sb_icon_pressed.bg_color = Color8(35, 75, 140)

	# Game Speed Button (left of the MP3 Player)
	btn_speed = Button.new()
	btn_speed.anchor_left = 0.5
	btn_speed.anchor_right = 0.5
	btn_speed.offset_left = -215
	btn_speed.offset_right = -185
	btn_speed.offset_top = 2
	btn_speed.offset_bottom = 24
	btn_speed.icon = tex_speed
	btn_speed.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_speed.expand_icon = true
	btn_speed.add_theme_constant_override("icon_max_width", 16)
	btn_speed.add_theme_stylebox_override("normal", sb_icon_btn)
	btn_speed.add_theme_stylebox_override("hover", sb_icon_hover)
	btn_speed.add_theme_stylebox_override("pressed", sb_icon_pressed)
	btn_speed.add_theme_stylebox_override("disabled", sb_icon_btn)
	btn_speed.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_speed.visible = false
	btn_speed.pressed.connect(_cycle_game_speed)
	top_bar.add_child(btn_speed)

	# MP3 Player List Button
	btn_mp3_player = Button.new()
	btn_mp3_player.anchor_left = 0.5
	btn_mp3_player.anchor_right = 0.5
	btn_mp3_player.offset_left = -180
	btn_mp3_player.offset_right = -150
	btn_mp3_player.offset_top = 2
	btn_mp3_player.offset_bottom = 24
	btn_mp3_player.icon = tex_list
	btn_mp3_player.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_mp3_player.add_theme_stylebox_override("normal", sb_icon_btn)
	btn_mp3_player.add_theme_stylebox_override("hover", sb_icon_hover)
	btn_mp3_player.add_theme_stylebox_override("pressed", sb_icon_pressed)
	btn_mp3_player.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_mp3_player.pressed.connect(_toggle_mp3_player)
	top_bar.add_child(btn_mp3_player)

	# Previous Button
	btn_skip_prev = Button.new()
	btn_skip_prev.anchor_left = 0.5
	btn_skip_prev.anchor_right = 0.5
	btn_skip_prev.offset_left = -145
	btn_skip_prev.offset_right = -115
	btn_skip_prev.offset_top = 2
	btn_skip_prev.offset_bottom = 24
	btn_skip_prev.icon = tex_skip_prev
	btn_skip_prev.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_skip_prev.add_theme_stylebox_override("normal", sb_icon_btn)
	btn_skip_prev.add_theme_stylebox_override("hover", sb_icon_hover)
	btn_skip_prev.add_theme_stylebox_override("pressed", sb_icon_pressed)
	btn_skip_prev.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_skip_prev.pressed.connect(func(): _play_track(current_track_idx - 1, -1))
	top_bar.add_child(btn_skip_prev)

	mp3_bg = ColorRect.new()
	mp3_bg.color = Color.BLACK
	mp3_bg.clip_contents = true
	mp3_bg.anchor_left = 0.5
	mp3_bg.anchor_right = 0.5
	mp3_bg.offset_left = -110
	mp3_bg.offset_right = 140
	mp3_bg.offset_top = 2
	mp3_bg.offset_bottom = 24
	top_bar.add_child(mp3_bg)

	var mp3_hbox := HBoxContainer.new()
	mp3_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	mp3_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	mp3_hbox.add_theme_constant_override("separation", 4)
	mp3_bg.add_child(mp3_hbox)

	mp3_icon = TextureRect.new()
	mp3_icon.texture = tex_music_note
	mp3_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mp3_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mp3_icon.custom_minimum_size = Vector2(12, 12) 
	mp3_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mp3_icon.modulate = Color.GREEN
	mp3_hbox.add_child(mp3_icon)

	lbl_mp3 = Label.new()
	lbl_mp3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_mp3.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_mp3.add_theme_color_override("font_color", Color.GREEN)
	lbl_mp3.add_theme_font_size_override("font_size", 11)
	lbl_mp3.text = "Artist — Song Name"
	mp3_hbox.add_child(lbl_mp3)

	# Next Button
	btn_skip_next = Button.new()
	btn_skip_next.anchor_left = 0.5
	btn_skip_next.anchor_right = 0.5
	btn_skip_next.offset_left = 145
	btn_skip_next.offset_right = 175
	btn_skip_next.offset_top = 2
	btn_skip_next.offset_bottom = 24
	btn_skip_next.icon = tex_skip_next
	btn_skip_next.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_skip_next.add_theme_stylebox_override("normal", sb_icon_btn)
	btn_skip_next.add_theme_stylebox_override("hover", sb_icon_hover)
	btn_skip_next.add_theme_stylebox_override("pressed", sb_icon_pressed)
	btn_skip_next.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_skip_next.pressed.connect(func(): _play_track(current_track_idx + 1))
	top_bar.add_child(btn_skip_next)

	btn_mute = Button.new()
	btn_mute.anchor_left = 0.5
	btn_mute.anchor_right = 0.5
	btn_mute.offset_left = 180
	btn_mute.offset_right = 210
	btn_mute.offset_top = 2
	btn_mute.offset_bottom = 24
	btn_mute.icon = tex_volume_up
	btn_mute.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_mute.expand_icon = true
	btn_mute.add_theme_constant_override("icon_max_width", 14) 
	btn_mute.add_theme_stylebox_override("normal", sb_icon_btn)
	btn_mute.add_theme_stylebox_override("hover", sb_icon_hover)
	btn_mute.add_theme_stylebox_override("pressed", sb_icon_pressed)
	btn_mute.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_mute.pressed.connect(_on_mute_toggled)
	top_bar.add_child(btn_mute)

	btn_pause = Button.new()
	btn_pause.anchor_left = 1.0
	btn_pause.anchor_right = 1.0
	btn_pause.offset_left = -140
	btn_pause.offset_right = -110
	btn_pause.offset_top = 2
	btn_pause.offset_bottom = 24
	btn_pause.icon = tex_pause
	btn_pause.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_pause.add_theme_stylebox_override("normal", sb_icon_btn)
	btn_pause.add_theme_stylebox_override("hover", sb_icon_hover)
	btn_pause.add_theme_stylebox_override("pressed", sb_icon_pressed)
	btn_pause.add_theme_stylebox_override("disabled", sb_icon_btn) # ADDED
	btn_pause.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_pause.visible = false
	btn_pause.pressed.connect(_on_btn_pause_pressed)
	top_bar.add_child(btn_pause)

	btn_save_as_top = Button.new()
	btn_save_as_top.anchor_left = 1.0
	btn_save_as_top.anchor_right = 1.0
	btn_save_as_top.offset_left = -105
	btn_save_as_top.offset_right = -75
	btn_save_as_top.offset_top = 2
	btn_save_as_top.offset_bottom = 24
	btn_save_as_top.icon = tex_save_as
	btn_save_as_top.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_save_as_top.expand_icon = true
	btn_save_as_top.add_theme_constant_override("icon_max_width", 16)
	btn_save_as_top.add_theme_stylebox_override("normal", sb_icon_btn)
	btn_save_as_top.add_theme_stylebox_override("hover", sb_icon_hover)
	btn_save_as_top.add_theme_stylebox_override("pressed", sb_icon_pressed)
	btn_save_as_top.add_theme_stylebox_override("disabled", sb_icon_btn) # ADDED
	btn_save_as_top.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_save_as_top.visible = false
	btn_save_as_top.pressed.connect(func():
		pause_game()
		if current_save_path.is_empty():
			file_dlg_save.current_file = _get_default_save_filename()
		else:
			file_dlg_save.current_file = current_save_path.get_file()
		file_dlg_save.popup_centered()
	)
	top_bar.add_child(btn_save_as_top)

	# --- FIXED: Paused Label ---
	# Moved below the button instantiations so it renders correctly
	lbl_paused = Label.new()
	lbl_paused.anchor_left = 0.5
	lbl_paused.anchor_right = 1.0
	lbl_paused.offset_left = 210
	lbl_paused.offset_right = -140
	lbl_paused.offset_top = 2
	lbl_paused.offset_bottom = 24
	lbl_paused.text = "Paused"
	lbl_paused.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_paused.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_paused.add_theme_color_override("font_color", Color.BLACK)
	lbl_paused.add_theme_font_size_override("font_size", 13)
	lbl_paused.visible = false
	top_bar.add_child(lbl_paused)

	btn_settings_top = Button.new()
	btn_settings_top.anchor_left = 1.0
	btn_settings_top.anchor_right = 1.0
	btn_settings_top.offset_left = -70 
	btn_settings_top.offset_right = -40
	btn_settings_top.offset_top = 2
	btn_settings_top.offset_bottom = 24
	btn_settings_top.icon = tex_settings
	btn_settings_top.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_settings_top.add_theme_stylebox_override("normal", sb_icon_btn)
	btn_settings_top.add_theme_stylebox_override("hover", sb_icon_hover)
	btn_settings_top.add_theme_stylebox_override("pressed", sb_icon_pressed)
	btn_settings_top.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_settings_top.visible = true
	btn_settings_top.pressed.connect(_open_settings_window)
	top_bar.add_child(btn_settings_top)

	btn_close_top = Button.new()
	btn_close_top.anchor_left = 1.0
	btn_close_top.anchor_right = 1.0
	btn_close_top.offset_left = -35 
	btn_close_top.offset_right = -5
	btn_close_top.offset_top = 2
	btn_close_top.offset_bottom = 24
	btn_close_top.icon = tex_close
	btn_close_top.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	var sb_close_btn := StyleBoxFlat.new()
	sb_close_btn.bg_color = Color("#be1616")
	sb_close_btn.border_color = Color("#8a1010")
	sb_close_btn.set_border_width_all(1)
	
	var sb_close_hover := sb_close_btn.duplicate()
	sb_close_hover.bg_color = Color("#d61c1c")
	
	var sb_close_pressed := sb_close_btn.duplicate()
	sb_close_pressed.bg_color = Color("#961212")
	
	btn_close_top.add_theme_stylebox_override("normal", sb_close_btn)
	btn_close_top.add_theme_stylebox_override("hover", sb_close_hover)
	btn_close_top.add_theme_stylebox_override("pressed", sb_close_pressed)
	btn_close_top.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_close_top.visible = true
	btn_close_top.pressed.connect(_trigger_quit_dialog)

	top_bar.add_child(btn_close_top)

	_set_desktop_tooltip(btn_mp3_player, "MP3 Player")
	_set_desktop_tooltip(btn_skip_prev, "Previous Track")
	_set_desktop_tooltip(btn_skip_next, "Next Track")
	_set_desktop_tooltip(btn_mute, "Mute Music")
	_set_desktop_tooltip(btn_pause, "Pause Game")
	_set_desktop_tooltip(btn_save_as_top, "Save Game As...")
	_set_desktop_tooltip(btn_settings_top, "Settings")
	_set_desktop_tooltip(btn_close_top, "Quit (Esc)")

	can_main = Control.new()
	can_main.set_anchors_preset(Control.PRESET_FULL_RECT)
	can_main.offset_top = 26
	add_child(can_main)

	day_timer = Timer.new()
	day_timer.wait_time = 1.0
	day_timer.timeout.connect(_on_day_timer_timeout)
	add_child(day_timer)
	
	sys_timer = Timer.new()
	sys_timer.wait_time = 1.0
	sys_timer.autostart = true
	sys_timer.timeout.connect(_update_system_time)
	add_child(sys_timer)
	
	_update_system_time()

func _build_con_main_menu() -> void:
	con_main_menu = DraggableWindow.new()
	con_main_menu.size = Vector2(620, 430) 
	can_main.add_child(con_main_menu)

	var icon := TextureRect.new()
	icon.texture = tex_tux
	icon.position = Vector2(30, 30)
	icon.size = Vector2(32, 32)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_STOP
	icon.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	con_main_menu.add_child(icon)
	icon.gui_input.connect(_on_tux_gui_input)

	_add_label(con_main_menu, "Linux Tycoon Classic (Redot)", Vector2(75, 30), Vector2(340, 32), 22)
	_add_label(con_main_menu, "v?, derived from Linux Tycoon v1.1.2", Vector2(75, 75), Vector2(340, 22), 13)
	lbl_scenario = _add_label(con_main_menu, "Scenario: Standard", Vector2(75, 110), Vector2(340, 22), 13)
	
	var link_lunduke := LinkButton.new()
	link_lunduke.text = "https://www.Lunduke.com/"
	link_lunduke.position = Vector2(75, 145)
	link_lunduke.add_theme_font_size_override("font_size", 13)
	link_lunduke.add_theme_color_override("font_color", Color.WHITE)
	link_lunduke.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_lunduke.uri = "https://lunduke.com/"
	con_main_menu.add_child(link_lunduke)

	var support_lbl := _add_label(con_main_menu, "Support Bryan Lunduke by purchasing the\nLinux Tycoon Mega Collection for $12 on itch.io:", Vector2(75, 185), Vector2(330, 45), 13)
	support_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	support_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	var link_itch := LinkButton.new()
	link_itch.text = "https://lunduke.itch.io/linux-tycoon-mega-collection/"
	link_itch.position = Vector2(75, 230)
	link_itch.add_theme_font_size_override("font_size", 13)
	link_itch.add_theme_color_override("font_color", Color.WHITE)
	link_itch.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_itch.uri = "https://lunduke.itch.io/linux-tycoon-mega-collection/"
	con_main_menu.add_child(link_itch)

	# --- Redot Engine Branding ---
	var redot_icon := TextureRect.new()
	redot_icon.texture = tex_redot
	redot_icon.position = Vector2(30, 332) # Aligned vertically with the text block
	redot_icon.size = Vector2(32, 32)
	redot_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	con_main_menu.add_child(redot_icon)

	var redot_lbl := _add_label(con_main_menu, "Powered by Redot Engine v26.3:", Vector2(75, 330), Vector2(330, 20), 13)
	
	var link_redot := LinkButton.new()
	link_redot.text = "https://www.redotengine.org/"
	link_redot.position = Vector2(75, 355)
	link_redot.add_theme_font_size_override("font_size", 13)
	link_redot.add_theme_color_override("font_color", Color.WHITE)
	link_redot.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_redot.uri = "https://www.redotengine.org/"
	con_main_menu.add_child(link_redot)
	var vbox := VBoxContainer.new()
	vbox.position = Vector2(430, 30)
	vbox.size = Vector2(160, 370)
	vbox.add_theme_constant_override("separation", 12) 
	con_main_menu.add_child(vbox)

	var btn_new := Button.new()
	btn_new.text = "New Game"
	btn_new.pressed.connect(func():
		current_save_path = ""
		_reset_pause_button_ui()
		GameManager.reset_new_game_state()
		con_main_menu.visible = false
		_start_intro()
	)
	vbox.add_child(btn_new)

	var btn_load := Button.new()
	btn_load.text = "Resume Game"
	btn_load.pressed.connect(func(): file_dlg_load.popup_centered())
	vbox.add_child(btn_load)

	var btn_import := Button.new()
	btn_import.text = "Import Scenario"
	btn_import.pressed.connect(func(): file_dlg_scenario.popup_centered())
	vbox.add_child(btn_import)
	
	var btn_online := Button.new()
	btn_online.text = "Online Game"
	btn_online.disabled = true
	vbox.add_child(btn_online)
	
	var btn_server := Button.new()
	btn_server.text = "Run Server"
	btn_server.disabled = true
	vbox.add_child(btn_server)
	
	var btn_settings := Button.new()
	btn_settings.text = "Settings"
	btn_settings.pressed.connect(_open_settings_window)
	vbox.add_child(btn_settings)

	var btn_credits := Button.new()
	btn_credits.text = "Credits"
	btn_credits.pressed.connect(func():
		center_container(con_credits)
		con_credits.visible = true
		con_credits.move_to_front() # <--- ADDED
	)
	vbox.add_child(btn_credits)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	var btn_quit := Button.new()
	btn_quit.text = "Quit"
	btn_quit.pressed.connect(func(): 
		center_container(con_confirm_desktop)
		con_confirm_desktop.visible = true
		con_confirm_desktop.move_to_front() # <--- ADDED
	)
	vbox.add_child(btn_quit)

func _build_con_intro() -> void:
	con_intro = DraggableWindow.new()
	con_intro.size = Vector2(500, 360)
	can_main.add_child(con_intro)

	var bryan := TextureRect.new()
	bryan.texture = tex_bryan
	bryan.position = Vector2(25, 25)
	bryan.size = Vector2(46, 99)
	bryan.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	con_intro.add_child(bryan)

	intro_lbl = _add_label(con_intro, "", Vector2(90, 25), Vector2(380, 260), 13)
	intro_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	intro_txt_name = LineEdit.new()
	intro_txt_name.position = Vector2(90, 295)
	intro_txt_name.size = Vector2(180, 34)
	intro_txt_name.text = "MyLinuxDistro"
	con_intro.add_child(intro_txt_name)

	intro_btn_next = _add_button(con_intro, "Set Distro Name", Vector2(285, 295), Vector2(185, 34))
	intro_btn_next.pressed.connect(_on_intro_next_pressed)

func _start_intro() -> void:
	intro_step = 0
	center_container(con_intro)
	con_intro.visible = true
	intro_txt_name.visible = true
	intro_txt_name.text = "MyLinuxDistro"
	intro_btn_next.text = "Set Distro Name"
	intro_lbl.text = "Want to build the greatest Linux Distribution (aka \"Distro\") in the history of mankind?\n\nGood. Because this is Linux Tycoon, not \"Cute Fuzzy Puppy Tycoon.\"\n\nMy name is Bryan. I will be your guide to the cut-throat world of Linux Distro building.\n\nTo get started, you should probably name your Linux Distro. Think hard. You'll be stuck with this name for a long, long time."

func _on_intro_next_pressed() -> void:
	if intro_step == 0:
		var chosen := intro_txt_name.text.strip_edges()
		GameManager.my_distro.name = chosen if not chosen.is_empty() else "MyLinuxDistro"
		intro_step = 1
		intro_txt_name.visible = false
		intro_btn_next.text = "Edit Packages"
		intro_lbl.text = "Great name! Now let's put together %s 1.0.\n\nA \"package\" is an app included in your Distro. Grab the basics—a Desktop Environment, Web Browser, Office Suite, and a Game or two so people don't call it boring.\n\nKeep your ISO under %d MB to fit on a CD (later decades unlock 4.7 GB DVDs and 8 GB USB drives!). Use the sorter to browse—or hit \"Auto-Select\" if you're feeling lazy!" % [GameManager.my_distro.name, GameManager.max_media_mb]
	elif intro_step == 1:
		con_intro.visible = false
		_set_distro_stats_compact(true)
		con_distro_stats.visible = true
		_refresh_distro_stats()
		_position_beside_dev_window(con_package_selection)
		_refresh_package_selection()
		con_package_selection.visible = true
	elif intro_step == 2:
		intro_step = 3
		intro_btn_next.text = "Get Started"
		intro_lbl.text = "A few quick tips before you launch:\n\n• Speed & Pause: Use the top-bar Speed button or keys 0–3 (Space to pause).\n• Hotkeys: P (Packages), A (Workers), S (Save), F5 (Quicksave), M (MP3 Player)—all rebindable in Settings > Hotkeys.\n• Medals & Playtime: Track milestones and save playtime in Settings > Medals.\n\nHit \"Release Version\" on the left when you're ready to ship 1.0!"
	elif intro_step == 3:
		stats_btn_packages.disabled = false
		stats_btn_release.disabled = false
		con_intro.visible = false
		GameManager.is_first_run = false
		_refresh_distro_stats()

func _build_con_distro_stats() -> void:
	con_distro_stats = DraggableWindow.new()
	con_distro_stats.size = Vector2(185, 464)
	can_main.add_child(con_distro_stats)

	stats_logo = TextureRect.new()
	stats_logo.texture = tex_tux
	stats_logo.position = Vector2(76, 13) 
	stats_logo.size = Vector2(32, 32)
	stats_logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	con_distro_stats.add_child(stats_logo)

	var lbl_dev := _add_label(con_distro_stats, "In Development", Vector2(20, 44), Vector2(145, 20), 10, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_dev.add_theme_color_override("font_color", Color8(229, 229, 229))

	stats_lbl_name = _add_label(con_distro_stats, "", Vector2(20, 63), Vector2(145, 20), 12, HORIZONTAL_ALIGNMENT_CENTER)
	stats_lbl_ver = _add_label(con_distro_stats, "Version 1.0", Vector2(20, 82), Vector2(145, 20), 11, HORIZONTAL_ALIGNMENT_CENTER)

	_add_label(con_distro_stats, "Hype :", Vector2(20, 106), Vector2(100, 20), 11)
	stats_lbl_hype = _add_label(con_distro_stats, "0", Vector2(80, 106), Vector2(85, 20), 11, HORIZONTAL_ALIGNMENT_RIGHT)

	_add_label(con_distro_stats, "Bugs :", Vector2(20, 131), Vector2(100, 20), 11)
	stats_lbl_bugs = _add_label(con_distro_stats, "0", Vector2(80, 131), Vector2(85, 20), 11, HORIZONTAL_ALIGNMENT_RIGHT)

	_add_label(con_distro_stats, "Size (MB) :", Vector2(20, 156), Vector2(100, 20), 11)
	stats_lbl_size = _add_label(con_distro_stats, "0", Vector2(120, 156), Vector2(45, 20), 11, HORIZONTAL_ALIGNMENT_RIGHT)

	_add_label(con_distro_stats, "Volunteers :", Vector2(20, 182), Vector2(100, 20), 11)
	stats_lbl_vol = _add_label(con_distro_stats, "0 / 0", Vector2(100, 182), Vector2(65, 20), 11, HORIZONTAL_ALIGNMENT_RIGHT)

	_add_label(con_distro_stats, "Paid Workers :", Vector2(20, 207), Vector2(100, 20), 11)
	stats_lbl_paid = _add_label(con_distro_stats, "0 / 0", Vector2(100, 207), Vector2(65, 20), 11, HORIZONTAL_ALIGNMENT_RIGHT)

	# Centered vertically between Paid Workers (y=227) and the inner bottom border (y=452)
	stats_btn_packages = _add_button(con_distro_stats, "Edit Packages", Vector2(20, 260), Vector2(145, 32))
	stats_btn_packages.pressed.connect(_open_package_selection)

	stats_btn_workers = _add_button(con_distro_stats, "Assign Workers", Vector2(20, 302), Vector2(145, 32))
	stats_btn_workers.pressed.connect(_open_worker_assignment)

	stats_btn_release = _add_button(con_distro_stats, "Release Version", Vector2(20, 344), Vector2(145, 32))
	stats_btn_release.pressed.connect(func(): 
		pause_game()
		center_container(con_confirm_release)
		for child in con_confirm_release.get_children():
			if child is CanvasItem:
				child.show()
		con_confirm_release.visible = true
		con_confirm_release.move_to_front() # <--- ADDED
	)

	stats_btn_save = _add_button(con_distro_stats, "Save", Vector2(20, 386), Vector2(145, 32))
	stats_btn_save.disabled = true
	stats_btn_save.pressed.connect(_trigger_save)

func _refresh_distro_stats() -> void:
	var d := GameManager.my_distro
	if d == null:
		return
	stats_lbl_name.text = d.name
	stats_lbl_bugs.text = str(d.get_distro_bugs())
	stats_lbl_hype.text = str(d.hype)
	stats_lbl_ver.text = "Version %d.0" % d.version
	stats_lbl_paid.text = "%d / %d" % [d.get_distro_worker_available_paid(), d.workers_paid]
	stats_lbl_vol.text = "%d / %d" % [d.get_distro_worker_available_volunteer(), d.workers_volunteers]
	stats_lbl_size.text = str(d.get_distro_size_in_mb())

	var has_workers := (d.workers_paid > 0 or d.workers_volunteers > 0) and d.packages_included.size() > 0
	stats_btn_workers.disabled = not has_workers or GameManager.is_first_run
	stats_btn_save.disabled = d.released_ver <= 0

func _build_con_overview() -> void:
	con_overview = DraggableWindow.new()
	con_overview.size = Vector2(650, 50) # Fits precisely between stats and right edge
	can_main.add_child(con_overview)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.offset_left = 20
	hbox.offset_right = -20
	hbox.offset_top = 10
	hbox.offset_bottom = -10
	hbox.add_theme_constant_override("separation", 0)
	con_overview.add_child(hbox)

	var make_lbl = func(stretch_ratio: float, align: HorizontalAlignment) -> Label:
		var l := Label.new()
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		l.size_flags_stretch_ratio = stretch_ratio
		l.horizontal_alignment = align
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 12)
		hbox.add_child(l)
		return l

	# Balanced columns that match 850px proportions and expand cleanly on 16:9 (1080p/4K)
	overview_lbl_name = make_lbl.call(2.1, HORIZONTAL_ALIGNMENT_LEFT)
	overview_lbl_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

	overview_lbl_users = make_lbl.call(1.4, HORIZONTAL_ALIGNMENT_CENTER)
	overview_lbl_age = make_lbl.call(1.5, HORIZONTAL_ALIGNMENT_CENTER)
	overview_lbl_rank = make_lbl.call(1.1, HORIZONTAL_ALIGNMENT_RIGHT)

func _refresh_overview() -> void:
	var d := GameManager.my_distro
	if d == null:
		return
	overview_lbl_name.text = "Name: %s %d.0" % [d.name, d.released_ver]
	overview_lbl_users.text = "Users: %d" % d.users
	overview_lbl_age.text = "Age: %d days" % d.get_distro_age_in_days()
	overview_lbl_rank.text = "Rank: #%d" % GameManager._get_my_rank()

func _build_con_distro_rank() -> void:
	con_distro_rank = DraggableWindow.new()
	# Widened to 220px; height 401px aligns bottom with con_distro_stats (68 + 401 = 469)
	con_distro_rank.size = Vector2(220, 401)
	can_main.add_child(con_distro_rank)

	_add_label(con_distro_rank, "DistroRank", Vector2(12, 11), Vector2(196, 20), 11, HORIZONTAL_ALIGNMENT_CENTER)

	var bg := ColorRect.new()
	bg.color = Color.WHITE
	bg.position = Vector2(12, 33)
	bg.size = Vector2(196, 354)
	con_distro_rank.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(12, 33)
	scroll.size = Vector2(196, 354)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	con_distro_rank.add_child(scroll)

	rank_vbox = VBoxContainer.new()
	rank_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rank_vbox.add_theme_constant_override("separation", 0)
	scroll.add_child(rank_vbox)

func _refresh_distro_rank() -> void:
	for child in rank_vbox.get_children():
		child.queue_free()

	var all_list: Array[DistroData] = []
	all_list.append(GameManager.my_distro)
	for d in GameManager.other_distros:
		all_list.append(d)

	all_list.sort_custom(func(a: DistroData, b: DistroData): return a.users > b.users)

	for i in range(all_list.size()):
		var d := all_list[i]
		var row := ColorRect.new()
		row.custom_minimum_size = Vector2(182, 34)

		# Apply dynamic background colors for the Top 3 (Stronger Colors)
		var is_me := (d == GameManager.my_distro)
		if i == 0: # Strong Gold
			row.color = Color8(255, 185, 15) if is_me else Color8(255, 215, 0)
		elif i == 1: # Strong Silver
			row.color = Color8(150, 155, 160) if is_me else Color8(192, 192, 192)
		elif i == 2: # Strong Bronze
			row.color = Color8(184, 115, 51) if is_me else Color8(205, 127, 50)
		else: # Standard rows
			row.color = Color8(205, 225, 255) if is_me else (Color.WHITE if i % 2 == 0 else Color8(242, 242, 242))

		var l_num := _add_label(row, str(i + 1), Vector2(3, 7), Vector2(24, 20), 13)
		l_num.add_theme_color_override("font_color", Color.BLACK)

		# Restore text positioning and set width to 112 to stop right before the crown
		var text_x := 28
		var text_w := 112 

		var l_name := _add_label(row, d.name, Vector2(text_x, 2), Vector2(text_w, 16), 11)
		l_name.add_theme_color_override("font_color", Color.BLACK)
		l_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS 

		var l_users := _add_label(row, "Users: %d" % d.users, Vector2(text_x, 18), Vector2(98, 14), 9)
		l_users.add_theme_color_override("font_color", Color8(60, 60, 60))
		l_users.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

		var l_size := _add_label(row, "%d MB" % d.get_distro_size_in_mb(), Vector2(128, 18), Vector2(50, 14), 9, HORIZONTAL_ALIGNMENT_RIGHT)
		l_size.offset_left = 128
		l_size.offset_right = 178
		l_size.add_theme_color_override("font_color", Color8(60, 60, 60))

		# Crown for #1 spot on the top row, right before the arrow
		if i == 0 and tex_crown != null:
			var crown := TextureRect.new()
			crown.texture = tex_crown
			crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			crown.position = Vector2(144, 2)
			crown.size = Vector2(16, 16)
			row.add_child(crown)

		# Trend arrows on the top row, flush right at x = 178
		if d.new_user_change > 0 and tex_arrow_up != null:
			var arrow := TextureRect.new()
			arrow.texture = tex_arrow_up
			arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			arrow.position = Vector2(162, 2)
			arrow.size = Vector2(16, 16)
			row.add_child(arrow)
		elif d.new_user_change < 0 and tex_arrow_down != null:
			var arrow := TextureRect.new()
			arrow.texture = tex_arrow_down
			arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			arrow.position = Vector2(162, 2)
			arrow.size = Vector2(16, 16)
			row.add_child(arrow)

		var click_btn := Button.new()
		click_btn.flat = true
		click_btn.focus_mode = Control.FOCUS_NONE
		click_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		click_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		_set_desktop_tooltip(click_btn, "Click to inspect %s" % d.name)
		var cap_distro := d
		click_btn.pressed.connect(func():
			_open_distro_inspect(cap_distro)
		)
		row.add_child(click_btn)

		rank_vbox.add_child(row)

func _build_con_distro_inspect() -> void:
	con_distro_inspect = DraggableWindow.new()
	con_distro_inspect.size = Vector2(460, 440)
	con_distro_inspect.z_index = 90
	can_main.add_child(con_distro_inspect)

	inspect_lbl_title = _add_label(con_distro_inspect, "Distro Inspector", Vector2(15, 12), Vector2(430, 24), 15)
	inspect_lbl_stats = _add_label(con_distro_inspect, "", Vector2(15, 38), Vector2(430, 20), 11)
	inspect_lbl_stats.add_theme_color_override("font_color", Color.WHITE)

	inspect_graph = _UserGraphCanvas.new()
	inspect_graph.position = Vector2(15, 64)
	inspect_graph.size = Vector2(430, 120)
	con_distro_inspect.add_child(inspect_graph)

	inspect_lbl_pkgs = _add_label(con_distro_inspect, "Included Packages:", Vector2(15, 190), Vector2(430, 20), 12)
	inspect_lbl_pkgs.add_theme_color_override("font_color", Color.WHITE)

	var bg := ColorRect.new()
	bg.color = Color.WHITE
	bg.position = Vector2(15, 214)
	bg.size = Vector2(430, 166)
	con_distro_inspect.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(15, 214)
	scroll.size = Vector2(430, 166)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	con_distro_inspect.add_child(scroll)

	inspect_pkg_vbox = VBoxContainer.new()
	inspect_pkg_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspect_pkg_vbox.add_theme_constant_override("separation", 0)
	scroll.add_child(inspect_pkg_vbox)

	var btn_ok := _add_button(con_distro_inspect, "OK!", Vector2(370, 390), Vector2(75, 30))
	btn_ok.pressed.connect(func(): con_distro_inspect.visible = false)

func _open_distro_inspect(d: DistroData) -> void:
	if d == null:
		return
	inspected_distro = d
	_refresh_distro_inspect()
	center_container(con_distro_inspect)
	con_distro_inspect.visible = true
	con_distro_inspect.move_to_front()

func _refresh_distro_inspect() -> void:
	if inspected_distro == null or con_distro_inspect == null:
		return
	var d := inspected_distro
	var is_me := (d == GameManager.my_distro)
	var rank := GameManager._get_my_rank() if is_me else GameManager._get_rival_rank(d)
	var role_str := "Your Distro" if is_me else (d.ai_personality.capitalize() if not d.ai_personality.is_empty() else "Rival")
	var ver_shown := d.released_ver if d.released_ver > 0 else d.version
	inspect_lbl_title.text = "%s v%d.0  (#%d — %s)" % [d.name, ver_shown, rank, role_str]

	var delta_str := ""
	if d.user_history.size() >= 2:
		var diff := d.user_history[d.user_history.size() - 1] - d.user_history[0]
		delta_str = " (%s%d / %dd)" % ["+" if diff >= 0 else "", diff, d.user_history.size() - 1]
	inspect_lbl_stats.text = "Users: %d%s   |   Size: %d MB   |   Bugs: %d   |   Hype: %d" % [
		d.users, delta_str, d.get_distro_size_in_mb(), d.get_distro_bugs(), d.hype
	]

	inspect_graph.history = d.user_history.duplicate()
	inspect_graph.queue_redraw()

	inspect_lbl_pkgs.text = "Included Packages (%d):" % d.packages_included.size()
	for child in inspect_pkg_vbox.get_children():
		child.queue_free()

	var row_i := 0
	for pkg_idx in d.packages_included:
		if pkg_idx < 0 or pkg_idx >= GameManager.packages_available.size():
			continue
		var p := GameManager.packages_available[pkg_idx]
		var row := ColorRect.new()
		row.custom_minimum_size = Vector2(414, 26)
		row.color = Color.WHITE if row_i % 2 == 0 else Color8(242, 242, 242)

		var tag := ""
		if p.is_abandoned:
			tag = " [ABANDONED]"
		elif not p.is_open_source:
			tag = " [Closed]"

		var l_name := _add_label(row, "%s %d.0 — %s%s" % [p.name, p.version, p.get_category_name(), tag], Vector2(8, 0), Vector2(275, 26), 10)
		l_name.add_theme_color_override("font_color", Color8(160, 30, 30) if p.is_abandoned else Color.BLACK)
		l_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

		var l_meta := _add_label(row, "%d MB | %d bugs" % [p.size_in_mb, p.bugs], Vector2(285, 0), Vector2(124, 26), 10, HORIZONTAL_ALIGNMENT_RIGHT)
		l_meta.add_theme_color_override("font_color", Color8(70, 70, 70))

		inspect_pkg_vbox.add_child(row)
		row_i += 1

func _build_con_notifications() -> void:
	con_notifications = DraggableWindow.new()
	# Narrowed to 420px to leave a 10px gap before DistroRank; height 401px aligns bottom with Distro Stats
	con_notifications.size = Vector2(420, 401)
	can_main.add_child(con_notifications)

	var bryan := TextureRect.new()
	bryan.texture = tex_bryan
	bryan.position = Vector2(14, 17)
	bryan.size = Vector2(46, 99)
	bryan.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	con_notifications.add_child(bryan)

	notif_lbl = RichTextLabel.new()
	notif_lbl.position = Vector2(68, 17)
	notif_lbl.size = Vector2(338, 370)
	notif_lbl.add_theme_font_size_override("normal_font_size", 10)
	notif_lbl.add_theme_color_override("default_color", Color.WHITE)
	con_notifications.add_child(notif_lbl)

func _refresh_notifications() -> void:
	var lines: PackedStringArray = []
	for i in range(GameManager.msg_text.size() - 1, -1, -1):
		var d_str := GameManager.format_date(GameManager.msg_date[i])
		lines.append("[%s] – %s" % [d_str, GameManager.msg_text[i]])
	notif_lbl.text = "\n\n".join(lines)

func _set_distro_stats_compact(compact: bool) -> void:
	stats_btn_packages.visible = not compact
	stats_btn_workers.visible = not compact
	stats_btn_release.visible = not compact
	stats_btn_save.visible = not compact
	con_distro_stats.size = Vector2(185, 245 if compact else 464)
	con_distro_stats.position = Vector2(5, 5)
	con_distro_stats.queue_redraw()

func _position_beside_dev_window(ctrl: Control) -> void:
	var w := size.x if size.x > 0 else 850.0
	var h := (size.y - 26.0) if size.y > 26.0 else 474.0
	var left_edge := con_distro_stats.position.x + con_distro_stats.size.x + 10.0
	var avail_w := maxf(ctrl.size.x, w - left_edge)
	ctrl.position = Vector2(
		roundf(left_edge + (avail_w - ctrl.size.x) / 2.0),
		roundf((h - ctrl.size.y) / 2.0)
	)

func _build_con_package_selection() -> void:
	con_package_selection = DraggableWindow.new()
	con_package_selection.size = Vector2(600, 460)
	can_main.add_child(con_package_selection)

	_add_label(con_package_selection, "Package Selection", Vector2(15, 12), Vector2(200, 20), 13)

	var bg := ColorRect.new()
	bg.color = Color.WHITE
	bg.position = Vector2(15, 40)
	bg.size = Vector2(570, 350) # Reduced from 360
	con_package_selection.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(15, 40)
	scroll.size = Vector2(570, 350) # Reduced from 360
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	con_package_selection.add_child(scroll)

	pkg_vbox = VBoxContainer.new()
	pkg_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pkg_vbox.add_theme_constant_override("separation", 0)
	scroll.add_child(pkg_vbox)

	btn_auto_select = _add_button(con_package_selection, "Auto-Select", Vector2(15, 405), Vector2(115, 30))
	_set_desktop_tooltip(btn_auto_select, "Automatically pick a balanced starter lineup under the media size limit")
	btn_auto_select.pressed.connect(_auto_select_starter_packages)

	var opt_sort := OptionButton.new()
	opt_sort.position = Vector2(270, 405) # Moved up from 415
	opt_sort.size = Vector2(230, 30)
	opt_sort.add_item("Sort: Default")
	opt_sort.add_item("Sort: Selected First")
	opt_sort.add_item("Sort: Unselected First")
	opt_sort.add_item("Sort: Alphabetical")
	opt_sort.add_item("Sort: Category")
	opt_sort.add_item("Sort: Bug Count")
	opt_sort.add_item("Sort: Nerd Cred")
	opt_sort.add_item("Sort: Open Source")
	opt_sort.add_item("Sort: Popularity")
	opt_sort.add_item("Sort: Size")
	opt_sort.add_theme_color_override("font_color", Color.WHITE)
	opt_sort.add_theme_color_override("font_hover_color", Color.WHITE)
	opt_sort.add_theme_color_override("font_pressed_color", Color.WHITE)
	opt_sort.add_theme_color_override("font_focus_color", Color.WHITE)
	
	var popup := opt_sort.get_popup()
	popup.add_theme_color_override("font_color", Color.WHITE)
	popup.add_theme_color_override("font_hover_color", Color.WHITE)

	opt_sort.selected = pkg_sort_mode
	opt_sort.item_selected.connect(func(idx: int):
		pkg_sort_mode = idx
		_refresh_package_selection()
	)
	con_package_selection.add_child(opt_sort)

	var btn_ok := _add_button(con_package_selection, "OK!", Vector2(510, 405), Vector2(75, 30)) # Moved up from 415
	btn_ok.pressed.connect(_on_package_selection_ok)

func _auto_select_starter_packages() -> void:
	var d := GameManager.my_distro
	if d == null or GameManager.packages_available.is_empty():
		return

	d.packages_included.clear()
	d.workers_paid_assigned.clear()
	d.workers_volunteers_assigned.clear()

	var budget := int(float(GameManager.max_media_mb) * 0.85)
	var cur_size := 0
	var T := PackageData.SoftwareType
	var core_order := [
		T.DESKTOP_ENVIRONMENT,
		T.WEB_BROWSER,
		T.OFFICE_SUITE,
		T.GAME,
		T.GRAPHICS_EDITING,
		T.UTILITY,
		T.COMMUNICATION,
		T.MULTIMEDIA,
		T.PROGRAMMING
	]

	# Pick 1 solid, reasonably compact starter from each category
	for cat in core_order:
		var cands: Array[Dictionary] = []
		for i in range(GameManager.packages_available.size()):
			var p := GameManager.packages_available[i]
			if p.type_of_software != cat or p.is_abandoned:
				continue
			if cur_size + p.size_in_mb > budget:
				continue
			# Prefer compact, low-bug, popular/high-cred early picks
			if p.size_in_mb > int(float(budget) * 0.35):
				continue
			var score := float(p.popularity) * 1.4 + float(p.nerd_cred) * 1.1 - float(p.bugs) * 3.0 - float(p.size_in_mb) * 0.08
			if p.is_open_source:
				score += 4.0
			cands.append({"idx": i, "score": score})
		if not cands.is_empty():
			cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["score"] > b["score"])
			var pick_i := int(cands[randi_range(0, mini(2, cands.size() - 1))]["idx"])
			d.add_package_to_distro(pick_i)
			cur_size += GameManager.packages_available[pick_i].size_in_mb

	# Top up with 2 lightweight bonus favorites if plenty of room remains
	for _extra in range(2):
		if cur_size >= int(float(budget) * 0.75):
			break
		var extras: Array[Dictionary] = []
		for i in range(GameManager.packages_available.size()):
			if d.is_package_in_distro(i):
				continue
			var p := GameManager.packages_available[i]
			if p.is_abandoned or p.type_of_software in [T.DESKTOP_ENVIRONMENT, T.WEB_BROWSER]:
				continue
			if cur_size + p.size_in_mb > budget or p.size_in_mb > 80:
				continue
			var score := float(p.popularity) * 1.3 + float(p.nerd_cred) * 1.1 - float(p.bugs) * 3.0 - float(p.size_in_mb) * 0.06
			extras.append({"idx": i, "score": score})
		if extras.is_empty():
			break
		extras.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["score"] > b["score"])
		var pick_i := int(extras[randi_range(0, mini(3, extras.size() - 1))]["idx"])
		d.add_package_to_distro(pick_i)
		cur_size += GameManager.packages_available[pick_i].size_in_mb

	_refresh_package_selection()
	_refresh_distro_stats()

func _refresh_package_selection() -> void:
	for child in pkg_vbox.get_children():
		child.queue_free()

	var d := GameManager.my_distro
	if btn_auto_select != null:
		btn_auto_select.visible = (d != null and d.released_ver <= 0)
	
	var sorted_indices: Array[int] = []
	for i in range(GameManager.packages_available.size()):
		sorted_indices.append(i)

	if pkg_sort_mode == 1: # Selected First
		sorted_indices.sort_custom(func(a: int, b: int) -> bool:
			var sel_a := d.is_package_in_distro(a)
			var sel_b := d.is_package_in_distro(b)
			if sel_a != sel_b: return sel_a
			return GameManager.packages_available[a].name < GameManager.packages_available[b].name
		)
	elif pkg_sort_mode == 2: # Unselected First
		sorted_indices.sort_custom(func(a: int, b: int) -> bool:
			var sel_a := d.is_package_in_distro(a)
			var sel_b := d.is_package_in_distro(b)
			if sel_a != sel_b: return not sel_a
			return GameManager.packages_available[a].name < GameManager.packages_available[b].name
		)
	elif pkg_sort_mode == 3: # Alphabetical
		sorted_indices.sort_custom(func(a: int, b: int) -> bool: 
			return GameManager.packages_available[a].name < GameManager.packages_available[b].name
		)
	elif pkg_sort_mode == 4: # Category
		sorted_indices.sort_custom(func(a: int, b: int) -> bool:
			var cat_a := GameManager.packages_available[a].get_category_name()
			var cat_b := GameManager.packages_available[b].get_category_name()
			if cat_a != cat_b: return cat_a < cat_b
			return GameManager.packages_available[a].name < GameManager.packages_available[b].name
		)
	elif pkg_sort_mode == 5: # Bug Count
		sorted_indices.sort_custom(func(a: int, b: int) -> bool: 
			var val_a = GameManager.packages_available[a].bugs
			var val_b = GameManager.packages_available[b].bugs
			if val_a != val_b: return val_a > val_b
			return GameManager.packages_available[a].name < GameManager.packages_available[b].name
		)
	elif pkg_sort_mode == 6: # Nerd Cred
		sorted_indices.sort_custom(func(a: int, b: int) -> bool: 
			var val_a = GameManager.packages_available[a].nerd_cred
			var val_b = GameManager.packages_available[b].nerd_cred
			if val_a != val_b: return val_a > val_b
			return GameManager.packages_available[a].name < GameManager.packages_available[b].name
		)
	elif pkg_sort_mode == 7: # Open Source (True > False)
		sorted_indices.sort_custom(func(a: int, b: int) -> bool: 
			var val_a = GameManager.packages_available[a].is_open_source
			var val_b = GameManager.packages_available[b].is_open_source
			if val_a != val_b: return val_a
			return GameManager.packages_available[a].name < GameManager.packages_available[b].name
		)
	elif pkg_sort_mode == 8: # Popularity
		sorted_indices.sort_custom(func(a: int, b: int) -> bool:
			var val_a = GameManager.packages_available[a].popularity
			var val_b = GameManager.packages_available[b].popularity
			if val_a != val_b: return val_a > val_b
			return GameManager.packages_available[a].name < GameManager.packages_available[b].name
		)
	elif pkg_sort_mode == 9: # Size
		sorted_indices.sort_custom(func(a: int, b: int) -> bool:
			var val_a = GameManager.packages_available[a].size_in_mb
			var val_b = GameManager.packages_available[b].size_in_mb
			if val_a != val_b: return val_a > val_b
			return GameManager.packages_available[a].name < GameManager.packages_available[b].name
		)

	var row_index := 0
	for pkg_idx in sorted_indices:
		var p := GameManager.packages_available[pkg_idx]
		var row := ColorRect.new()
		row.custom_minimum_size = Vector2(550, 60)
		row.color = Color.WHITE if row_index % 2 == 0 else Color8(242, 242, 242)

		var chk := CheckBox.new()
		chk.position = Vector2(10, 16)
		chk.size = Vector2(24, 24) 
		chk.button_pressed = d.is_package_in_distro(pkg_idx)
		
		var capture_idx := pkg_idx
		chk.toggled.connect(func(pressed: bool):
			if pressed:
				d.add_package_to_distro(capture_idx)
			else:
				d.remove_package_from_distro(capture_idx)
			_refresh_distro_stats()
		)
		row.add_child(chk)

		var status_tag := " [ABANDONED]" if p.is_abandoned else ""
		var title := "%s %d.0 - %s%s" % [p.name, p.version, p.get_category_name(), status_tag]
		var l_title := _add_label(row, title, Vector2(50, 6), Vector2(490, 16), 13)
		l_title.add_theme_color_override("font_color", Color8(160, 30, 30) if p.is_abandoned else Color.BLACK)

		var l_desc := _add_label(row, p.description, Vector2(50, 22), Vector2(490, 16), 11)
		l_desc.add_theme_color_override("font_color", Color8(50, 50, 50))

		var os_txt := "Yes" if p.is_open_source else "No"
		var stats_line := "OpenSource: %s    Nerd Cred: %d    Popularity: %d    Size(MB): %d    Bugs: %d" % [
			os_txt, p.nerd_cred, p.popularity, p.size_in_mb, p.bugs
		]
		var l_stats := _add_label(row, stats_line, Vector2(50, 38), Vector2(490, 14), 10)
		l_stats.add_theme_color_override("font_color", Color8(80, 80, 80))

		pkg_vbox.add_child(row)
		row_index += 1

func _on_package_selection_ok() -> void:
	con_package_selection.visible = false
	_set_distro_stats_compact(false)
	con_distro_stats.visible = true
	_refresh_distro_stats()

	if GameManager.is_first_run:
		intro_step = 2
		con_intro.position = Vector2(con_distro_stats.position.x + con_distro_stats.size.x + 20, con_distro_stats.position.y)
		stats_btn_packages.disabled = true
		stats_btn_release.disabled = true
		stats_btn_workers.disabled = true
		intro_btn_next.text = "Next >"
		intro_lbl.text = "Looking good! On the left is the summary for %s 1.0. Don't sweat the bugs yet—once people use your Distro, volunteers and paid workers will join to squash them.\n\nWatch out: rival distros aren't sitting still! They ship their own releases, swap packages, and chase your users. Click any distro in DistroRank to inspect its 30-day trend graph and package lineup—and ship fresh updates before 180 days or users will drift away!" % GameManager.my_distro.name
		con_intro.visible = true
	elif GameManager.my_distro.released_ver > 0:
		unpause_game()
		show_main_hud()

func _build_con_worker_assignment() -> void:
	con_worker_assignment = DraggableWindow.new()
	con_worker_assignment.size = Vector2(550, 380)
	can_main.add_child(con_worker_assignment)

	_add_label(con_worker_assignment, "Worker Assignment", Vector2(15, 12), Vector2(200, 20), 13)

	var bg := ColorRect.new()
	bg.color = Color.WHITE
	bg.position = Vector2(15, 36)
	bg.size = Vector2(200, 324) # Fits 9 rows of 36px cleanly with a 20px bottom margin
	con_worker_assignment.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(15, 36)
	scroll.size = Vector2(200, 324)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	con_worker_assignment.add_child(scroll)

	work_list_vbox = VBoxContainer.new()
	work_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	work_list_vbox.add_theme_constant_override("separation", 0)
	scroll.add_child(work_list_vbox)

	# Availability counts (Right edge aligned at X = 505)
	_add_label(con_worker_assignment, "Available Paid Workers :", Vector2(230, 38), Vector2(180, 20), 11)
	work_lbl_avail_paid = _add_label(con_worker_assignment, "0 / 0", Vector2(425, 38), Vector2(80, 20), 11, HORIZONTAL_ALIGNMENT_RIGHT)

	_add_label(con_worker_assignment, "Available Volunteers :", Vector2(230, 70), Vector2(180, 20), 11)
	work_lbl_avail_vol = _add_label(con_worker_assignment, "0 / 0", Vector2(425, 70), Vector2(80, 20), 11, HORIZONTAL_ALIGNMENT_RIGHT)

	work_lbl_pkg_name = _add_label(con_worker_assignment, "", Vector2(230, 125), Vector2(275, 22), 13)

	var setup_icon_btn = func(b: Button, tex: Texture2D, pos: Vector2):
		b.position = pos
		b.size = Vector2(22, 22)
		b.icon = tex
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color8(89, 131, 192)
		sb.border_color = Color8(60, 107, 173)
		sb.set_border_width_all(1)
		b.add_theme_stylebox_override("normal", sb)
		
		var sb_h := sb.duplicate()
		sb_h.bg_color = Color8(47, 92, 159)
		b.add_theme_stylebox_override("hover", sb_h)
		
		var sb_p := sb.duplicate()
		sb_p.bg_color = Color8(35, 75, 140)
		b.add_theme_stylebox_override("pressed", sb_p)
		
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		con_worker_assignment.add_child(b)

	# Indented left so the '+' button right edge (483 + 22 = 505) matches the availability counts
	_add_label(con_worker_assignment, "Paid Workers", Vector2(242, 162), Vector2(130, 20), 11)
	work_lbl_assign_paid = _add_label(con_worker_assignment, "0", Vector2(390, 162), Vector2(50, 20), 11, HORIZONTAL_ALIGNMENT_RIGHT)
	
	var btn_p_minus := Button.new()
	setup_icon_btn.call(btn_p_minus, tex_remove, Vector2(455, 161))
	_set_desktop_tooltip(btn_p_minus, "Remove Paid Worker")
	
	var btn_p_plus := Button.new()
	setup_icon_btn.call(btn_p_plus, tex_add, Vector2(483, 161))
	_set_desktop_tooltip(btn_p_plus, "Assign Paid Worker")
	btn_p_minus.pressed.connect(func():
		var d := GameManager.my_distro
		if work_selected_idx < d.workers_paid_assigned.size() and d.workers_paid_assigned[work_selected_idx] > 0:
			d.workers_paid_assigned[work_selected_idx] -= 1
			_refresh_worker_assignment()
	)
	btn_p_plus.pressed.connect(func():
		var d := GameManager.my_distro
		if work_selected_idx < d.workers_paid_assigned.size() and d.get_distro_worker_available_paid() > 0:
			d.workers_paid_assigned[work_selected_idx] += 1
			_refresh_worker_assignment()
	)

	_add_label(con_worker_assignment, "Volunteers", Vector2(242, 194), Vector2(130, 20), 11)
	work_lbl_assign_vol = _add_label(con_worker_assignment, "0", Vector2(390, 194), Vector2(50, 20), 11, HORIZONTAL_ALIGNMENT_RIGHT)
	
	var btn_v_minus := Button.new()
	setup_icon_btn.call(btn_v_minus, tex_remove, Vector2(455, 193))
	_set_desktop_tooltip(btn_v_minus, "Remove Volunteer")
	
	var btn_v_plus := Button.new()
	setup_icon_btn.call(btn_v_plus, tex_add, Vector2(483, 193))
	_set_desktop_tooltip(btn_v_plus, "Assign Volunteer")

	btn_v_minus.pressed.connect(func():
		var d := GameManager.my_distro
		if work_selected_idx < d.workers_volunteers_assigned.size() and d.workers_volunteers_assigned[work_selected_idx] > 0:
			d.workers_volunteers_assigned[work_selected_idx] -= 1
			_refresh_worker_assignment()
	)
	btn_v_plus.pressed.connect(func():
		var d := GameManager.my_distro
		if work_selected_idx < d.workers_volunteers_assigned.size() and d.get_distro_worker_available_volunteer() > 0:
			d.workers_volunteers_assigned[work_selected_idx] += 1
			_refresh_worker_assignment()
	)

	# Sorter positioned above the bottom buttons
	var opt_sort := OptionButton.new()
	opt_sort.position = Vector2(230, 290)
	opt_sort.size = Vector2(305, 30) # Spans to align with the OK button's right edge
	opt_sort.add_item("Sort: Default")
	opt_sort.add_item("Sort: Alphabetical")
	opt_sort.add_item("Sort: Bug Count")
	opt_sort.add_item("Sort: Paid Workers Assigned")
	opt_sort.add_item("Sort: Volunteers Assigned")
	opt_sort.add_theme_color_override("font_color", Color.WHITE)
	opt_sort.add_theme_color_override("font_hover_color", Color.WHITE)
	opt_sort.add_theme_color_override("font_pressed_color", Color.WHITE)
	opt_sort.add_theme_color_override("font_focus_color", Color.WHITE)

	var popup := opt_sort.get_popup()
	popup.add_theme_color_override("font_color", Color.WHITE)
	popup.add_theme_color_override("font_hover_color", Color.WHITE)

	opt_sort.selected = work_sort_mode
	opt_sort.item_selected.connect(func(idx: int):
		work_sort_mode = idx
		_refresh_worker_assignment()
	)
	con_worker_assignment.add_child(opt_sort)

	# Narrower Sacrifice Worker positioned next to the OK! button
	var btn_sac := _add_button(con_worker_assignment, "Sacrifice Worker", Vector2(230, 330), Vector2(150, 30))
	btn_sac.pressed.connect(func():
		con_worker_assignment.visible = false
		sac_lbl_results.text = ""
		_position_beside_dev_window(con_sacrifice_worker)
		_refresh_sacrifice_worker()
		con_sacrifice_worker.visible = true
	)

	var btn_ok := _add_button(con_worker_assignment, "OK!", Vector2(460, 330), Vector2(75, 30))
	btn_ok.pressed.connect(func():
		con_worker_assignment.visible = false
		unpause_game()
		show_main_hud()
	)

func _refresh_worker_assignment() -> void:
	for child in work_list_vbox.get_children():
		child.queue_free()

	var d := GameManager.my_distro
	if d.packages_included.is_empty():
		return

	work_selected_idx = clampi(work_selected_idx, 0, d.packages_included.size() - 1)

	var sorted_inc_indices: Array[int] = []
	for i in range(d.packages_included.size()):
		sorted_inc_indices.append(i)

	if work_sort_mode == 1: # Alphabetical
		sorted_inc_indices.sort_custom(func(a: int, b: int) -> bool:
			var pkg_a := GameManager.packages_available[d.packages_included[a]]
			var pkg_b := GameManager.packages_available[d.packages_included[b]]
			return pkg_a.name < pkg_b.name
		)
	elif work_sort_mode == 2: # Bug Count
		sorted_inc_indices.sort_custom(func(a: int, b: int) -> bool:
			var pkg_a := GameManager.packages_available[d.packages_included[a]]
			var pkg_b := GameManager.packages_available[d.packages_included[b]]
			if pkg_a.bugs != pkg_b.bugs: return pkg_a.bugs > pkg_b.bugs
			return pkg_a.name < pkg_b.name
		)
	elif work_sort_mode == 3: # Paid Workers Assigned
		sorted_inc_indices.sort_custom(func(a: int, b: int) -> bool:
			var paid_a := d.workers_paid_assigned[a]
			var paid_b := d.workers_paid_assigned[b]
			if paid_a != paid_b: return paid_a > paid_b
			var pkg_a := GameManager.packages_available[d.packages_included[a]]
			var pkg_b := GameManager.packages_available[d.packages_included[b]]
			return pkg_a.name < pkg_b.name
		)
	elif work_sort_mode == 4: # Volunteers Assigned
		sorted_inc_indices.sort_custom(func(a: int, b: int) -> bool:
			var vol_a := d.workers_volunteers_assigned[a]
			var vol_b := d.workers_volunteers_assigned[b]
			if vol_a != vol_b: return vol_a > vol_b
			var pkg_a := GameManager.packages_available[d.packages_included[a]]
			var pkg_b := GameManager.packages_available[d.packages_included[b]]
			return pkg_a.name < pkg_b.name
		)

	var row_index := 0
	for inc_idx in sorted_inc_indices:
		var pkg_idx := d.packages_included[inc_idx]
		var p := GameManager.packages_available[pkg_idx]

		var row := ColorRect.new()
		row.custom_minimum_size = Vector2(186, 36)
		row.color = Color8(205, 225, 255) if inc_idx == work_selected_idx else (Color.WHITE if row_index % 2 == 0 else Color8(242, 242, 242))

		var l_title := _add_label(row, "%s %d.0" % [p.name, p.version], Vector2(4, 2), Vector2(178, 16), 11)
		l_title.add_theme_color_override("font_color", Color.BLACK)

		var sub := "Bugs: %d  Vol: %d  Paid: %d" % [p.bugs, d.workers_volunteers_assigned[inc_idx], d.workers_paid_assigned[inc_idx]]
		var l_sub := _add_label(row, sub, Vector2(4, 18), Vector2(178, 14), 9)
		l_sub.add_theme_color_override("font_color", Color8(70, 70, 70))

		var click_btn := Button.new()
		click_btn.flat = true
		click_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		var idx_capture := inc_idx
		click_btn.pressed.connect(func():
			work_selected_idx = idx_capture
			_refresh_worker_assignment()
		)
		row.add_child(click_btn)
		work_list_vbox.add_child(row)
		row_index += 1

	work_lbl_avail_paid.text = "%d / %d" % [d.get_distro_worker_available_paid(), d.workers_paid]
	work_lbl_avail_vol.text = "%d / %d" % [d.get_distro_worker_available_volunteer(), d.workers_volunteers]

	var sel_pkg := GameManager.packages_available[d.packages_included[work_selected_idx]]
	work_lbl_pkg_name.text = sel_pkg.name + (" [ABANDONED]" if sel_pkg.is_abandoned else "")
	work_lbl_assign_paid.text = str(d.workers_paid_assigned[work_selected_idx])
	work_lbl_assign_vol.text = str(d.workers_volunteers_assigned[work_selected_idx])

	_refresh_distro_stats()

func _build_con_sacrifice_worker() -> void:
	con_sacrifice_worker = DraggableWindow.new()
	con_sacrifice_worker.size = Vector2(580, 240)
	can_main.add_child(con_sacrifice_worker)

	_add_label(con_sacrifice_worker, "Sacrifice Worker", Vector2(15, 12), Vector2(200, 20), 13)

	if tex_cultist != null:
		var cultist := TextureRect.new()
		cultist.texture = tex_cultist
		cultist.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cultist.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cultist.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cultist.position = Vector2(15, 45)
		cultist.size = Vector2(48, 64)
		con_sacrifice_worker.add_child(cultist)

	var desc := _add_label(con_sacrifice_worker, "You may sacrifice volunteers for immediate, but highly mysterious, boosts.", Vector2(75, 45), Vector2(490, 45), 13)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Consolidated into a single centered label stretching across the 580px width
	sac_lbl_avail = _add_label(con_sacrifice_worker, "Available Volunteers : 0 / 0", Vector2(0, 100), Vector2(580, 20), 13, HORIZONTAL_ALIGNMENT_CENTER)

	# Centered in the new 580px width: (580 - 150) / 2 = 215
	var btn_boost := _add_button(con_sacrifice_worker, "Sacrifice Worker", Vector2(215, 135), Vector2(150, 28))
	btn_boost.pressed.connect(func():
		var d := GameManager.my_distro
		if d.get_distro_worker_available_volunteer() > 0:
			d.workers_volunteers -= 1
			GameManager.volunteers_sacrificed += 1
			var hype_change := randi_range(-4, 18)
			var user_change := randi_range(-25, 95)
			d.hype += hype_change
			d.users = maxi(0, d.users + user_change)

			var u_str := ("+" + str(user_change)) if user_change > -1 else str(user_change)
			var h_str := ("+" + str(hype_change)) if hype_change > -1 else str(hype_change)
			sac_lbl_results.text = "Users: %s    Hype: %s" % [u_str, h_str]
			_refresh_sacrifice_worker()
			GameManager.stats_updated.emit()
	)

	# Stretches across the entire window for perfect centering
	sac_lbl_results = _add_label(con_sacrifice_worker, "", Vector2(0, 165), Vector2(580, 20), 13, HORIZONTAL_ALIGNMENT_CENTER)

	# Centered in the new 580px width: (580 - 80) / 2 = 250
	var btn_ok := _add_button(con_sacrifice_worker, "No more!", Vector2(250, 190), Vector2(80, 30))
	btn_ok.pressed.connect(func():
		con_sacrifice_worker.visible = false
		_refresh_worker_assignment()
		con_worker_assignment.visible = true
	)

func _refresh_sacrifice_worker() -> void:
	var d := GameManager.my_distro
	# Include the full text here so the single label centers correctly
	sac_lbl_avail.text = "Available Volunteers : %d / %d" % [d.get_distro_worker_available_volunteer(), d.workers_volunteers]

func _build_con_new_release() -> void:
	con_new_release = DraggableWindow.new()
	con_new_release.size = Vector2(410, 195)
	can_main.add_child(con_new_release)

	bryan_new_release = TextureRect.new()
	bryan_new_release.texture = tex_bryan
	bryan_new_release.position = Vector2(14, 17)
	bryan_new_release.size = Vector2(46, 99)
	bryan_new_release.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	con_new_release.add_child(bryan_new_release)

	release_lbl_text = _add_label(con_new_release, "", Vector2(72, 17), Vector2(314, 99), 11)
	release_lbl_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	btn_ok_new_release = _add_button(con_new_release, "OK!", Vector2(315, 145), Vector2(80, 30))
	btn_ok_new_release.pressed.connect(_on_new_release_ok_clicked)

func _build_con_settings() -> void:
	con_settings = DraggableWindow.new()
	con_settings.size = Vector2(340, 340) # Increased height to add space below the OK button
	can_main.add_child(con_settings)

	_add_label(con_settings, "Settings", Vector2(15, 12), Vector2(200, 20), 16)

	var lbl_lang := _add_label(con_settings, "Language:", Vector2(25, 45), Vector2(100, 20), 13)
	lbl_lang.add_theme_color_override("font_color", Color.WHITE)

	var opt_lang := OptionButton.new()
	opt_lang.position = Vector2(125, 40)
	opt_lang.size = Vector2(180, 25)
	opt_lang.add_item("English")
	opt_lang.add_theme_color_override("font_color", Color.WHITE)
	opt_lang.add_theme_color_override("font_hover_color", Color.WHITE)
	opt_lang.add_theme_color_override("font_pressed_color", Color.WHITE)
	opt_lang.add_theme_color_override("font_focus_color", Color.WHITE)
	
	# ADDED: Extract the popup menu to override its font color to white as well
	var pop_lang := opt_lang.get_popup()
	pop_lang.add_theme_color_override("font_color", Color.WHITE)
	pop_lang.add_theme_color_override("font_hover_color", Color.WHITE)
	con_settings.add_child(opt_lang)

	var lbl_vol := _add_label(con_settings, "Music Volume:", Vector2(25, 85), Vector2(100, 20), 13)
	lbl_vol.add_theme_color_override("font_color", Color.WHITE)

	var sld_vol := HSlider.new()
	sld_vol.position = Vector2(125, 85)
	sld_vol.size = Vector2(180, 20)
	sld_vol.min_value = 0
	sld_vol.max_value = 100
	sld_vol.value = music_volume
	sld_vol.value_changed.connect(func(val: float):
		music_volume = val
		if is_muted and val > 0:
			_on_mute_toggled() 
		_update_volume()
	)
	con_settings.add_child(sld_vol)

	chk_mute = CheckBox.new()
	chk_mute.text = "Mute Music"
	chk_mute.position = Vector2(120, 120) 
	chk_mute.size = Vector2(150, 24)
	chk_mute.add_theme_color_override("font_color", Color.WHITE)
	chk_mute.add_theme_color_override("font_hover_color", Color.WHITE)
	chk_mute.add_theme_color_override("font_pressed_color", Color.WHITE)
	chk_mute.add_theme_color_override("font_focus_color", Color.WHITE)
	chk_mute.add_theme_font_size_override("font_size", 13)
	chk_mute.button_pressed = is_muted
	chk_mute.toggled.connect(func(pressed: bool):
		is_muted = pressed
		btn_mute.icon = tex_mute if is_muted else tex_volume_up
		_set_desktop_tooltip(btn_mute, "Unmute Music" if is_muted else "Mute Music")
		_update_volume()
	)
	con_settings.add_child(chk_mute)
	
	var lbl_sys := _add_label(con_settings, "System Time:", Vector2(25, 160), Vector2(100, 20), 13)
	lbl_sys.add_theme_color_override("font_color", Color.WHITE)

	var opt_sys := OptionButton.new()
	opt_sys.position = Vector2(125, 155)
	opt_sys.size = Vector2(180, 25)
	opt_sys.add_item("None")
	opt_sys.add_item("12-Hour (AM/PM)")
	opt_sys.add_item("12-Hour (with seconds)")
	opt_sys.add_item("24-Hour (HH:MM)")
	opt_sys.add_item("24-Hour (with seconds)")
	opt_sys.add_theme_color_override("font_color", Color.WHITE)
	opt_sys.add_theme_color_override("font_hover_color", Color.WHITE)
	opt_sys.add_theme_color_override("font_pressed_color", Color.WHITE)
	opt_sys.add_theme_color_override("font_focus_color", Color.WHITE)
	
	# ADDED: Extract the popup menu to override its font color to white as well
	var pop_sys := opt_sys.get_popup()
	pop_sys.add_theme_color_override("font_color", Color.WHITE)
	pop_sys.add_theme_color_override("font_hover_color", Color.WHITE)

	opt_sys.selected = sys_time_format
	opt_sys.item_selected.connect(func(idx: int):
		sys_time_format = idx
		_update_system_time()
	)
	con_settings.add_child(opt_sys)

	chk_fullscreen = CheckBox.new()
	chk_fullscreen.text = "Fullscreen"
	chk_fullscreen.position = Vector2(120, 195) 
	chk_fullscreen.size = Vector2(150, 24)
	chk_fullscreen.add_theme_color_override("font_color", Color.WHITE)
	chk_fullscreen.add_theme_color_override("font_hover_color", Color.WHITE)
	chk_fullscreen.add_theme_color_override("font_pressed_color", Color.WHITE)
	chk_fullscreen.add_theme_color_override("font_focus_color", Color.WHITE)
	chk_fullscreen.add_theme_font_size_override("font_size", 13)
	chk_fullscreen.button_pressed = (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	chk_fullscreen.toggled.connect(func(pressed: bool):
		if pressed:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	)
	con_settings.add_child(chk_fullscreen)

	var chk_hide_mp3 := CheckBox.new()
	chk_hide_mp3.text = "Hide MP3 Player"
	chk_hide_mp3.position = Vector2(120, 230) 
	chk_hide_mp3.size = Vector2(150, 24)
	chk_hide_mp3.add_theme_color_override("font_color", Color.WHITE)
	chk_hide_mp3.add_theme_color_override("font_hover_color", Color.WHITE)
	chk_hide_mp3.add_theme_color_override("font_pressed_color", Color.WHITE)
	chk_hide_mp3.add_theme_color_override("font_focus_color", Color.WHITE)
	chk_hide_mp3.add_theme_font_size_override("font_size", 13)
	chk_hide_mp3.button_pressed = !show_mp3_player
	chk_hide_mp3.toggled.connect(func(pressed: bool):
		show_mp3_player = !pressed
		_update_mp3_visibility()
	)
	con_settings.add_child(chk_hide_mp3)

	var btn_medals := _add_button(con_settings, "Medals", Vector2(15, 275), Vector2(75, 30))
	btn_medals.pressed.connect(func():
		con_settings.visible = false
		_refresh_medals_list()
		center_container(con_medals)
		con_medals.visible = true
		con_medals.move_to_front()
	)

	var btn_hotkeys := _add_button(con_settings, "Hotkeys", Vector2(165, 275), Vector2(75, 30))
	btn_hotkeys.pressed.connect(func():
		con_settings.visible = false
		rebinding_action = ""
		if hotkeys_lbl_hint != null:
			hotkeys_lbl_hint.text = "Click a key to rebind. Press Esc to cancel."
		_refresh_hotkeys_list()
		center_container(con_hotkeys)
		con_hotkeys.visible = true
		con_hotkeys.move_to_front()
	)

	var btn_ok := _add_button(con_settings, "OK!", Vector2(250, 275), Vector2(75, 30))
	btn_ok.pressed.connect(func(): con_settings.visible = false)

func _build_con_medals() -> void:
	con_medals = DraggableWindow.new()
	con_medals.size = Vector2(460, 450)
	con_medals.z_index = 95
	can_main.add_child(con_medals)

	_add_label(con_medals, "Medals", Vector2(15, 12), Vector2(150, 22), 16)
	medals_lbl_summary = _add_label(con_medals, "", Vector2(15, 38), Vector2(430, 20), 11)
	medals_lbl_summary.add_theme_color_override("font_color", Color.WHITE)

	var bg := ColorRect.new()
	bg.color = Color.WHITE
	bg.position = Vector2(15, 64)
	bg.size = Vector2(430, 326)
	con_medals.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(15, 64)
	scroll.size = Vector2(430, 326)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	con_medals.add_child(scroll)

	medals_vbox = VBoxContainer.new()
	medals_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	medals_vbox.add_theme_constant_override("separation", 0)
	scroll.add_child(medals_vbox)

	var btn_ok := _add_button(con_medals, "OK!", Vector2(370, 400), Vector2(75, 30))
	btn_ok.pressed.connect(func():
		con_medals.visible = false
		_open_settings_window()
	)

func _update_medals_summary() -> void:
	if medals_lbl_summary == null:
		return
	var total := GameManager.MEDAL_DEFS.size()
	var unlocked_count := 0
	for m in GameManager.MEDAL_DEFS:
		if GameManager.has_medal(m[0]):
			unlocked_count += 1
	medals_lbl_summary.text = "Unlocked: %d / %d   |   Playtime: %s" % [unlocked_count, total, GameManager.format_playtime()]

func _refresh_medals_list() -> void:
	if medals_vbox == null:
		return
	for child in medals_vbox.get_children():
		child.queue_free()

	_update_medals_summary()
	var total := GameManager.MEDAL_DEFS.size()

	for i in range(total):
		var m: Array = GameManager.MEDAL_DEFS[i]
		var is_unlocked := GameManager.has_medal(m[0])
		var row := ColorRect.new()
		row.custom_minimum_size = Vector2(414, 42)
		if is_unlocked:
			row.color = Color8(220, 240, 222) if i % 2 == 0 else Color8(208, 234, 211)
		else:
			row.color = Color.WHITE if i % 2 == 0 else Color8(242, 242, 242)

		var badge := "★ " if is_unlocked else "○ "
		var l_title := _add_label(row, badge + m[1], Vector2(10, 4), Vector2(290, 18), 12)
		l_title.add_theme_color_override("font_color", Color.BLACK if is_unlocked else Color8(110, 110, 110))

		var l_status := _add_label(row, "UNLOCKED" if is_unlocked else "LOCKED", Vector2(305, 4), Vector2(100, 18), 10, HORIZONTAL_ALIGNMENT_RIGHT)
		l_status.add_theme_color_override("font_color", Color8(30, 115, 50) if is_unlocked else Color8(140, 140, 140))

		var l_desc := _add_label(row, m[2], Vector2(10, 22), Vector2(395, 16), 10)
		l_desc.add_theme_color_override("font_color", Color8(50, 50, 50) if is_unlocked else Color8(130, 130, 130))

		medals_vbox.add_child(row)

func _build_con_hotkeys() -> void:
	con_hotkeys = DraggableWindow.new()
	con_hotkeys.size = Vector2(420, 440)
	con_hotkeys.z_index = 95
	can_main.add_child(con_hotkeys)

	_add_label(con_hotkeys, "Hotkeys", Vector2(15, 12), Vector2(200, 22), 16)

	hotkeys_lbl_hint = _add_label(con_hotkeys, "Click a key to rebind. Press Esc to cancel.", Vector2(15, 38), Vector2(390, 20), 11)
	hotkeys_lbl_hint.add_theme_color_override("font_color", Color.WHITE)

	var bg := ColorRect.new()
	bg.color = Color.WHITE
	bg.position = Vector2(15, 64)
	bg.size = Vector2(390, 316)
	con_hotkeys.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(15, 64)
	scroll.size = Vector2(390, 316)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	con_hotkeys.add_child(scroll)

	hotkeys_vbox = VBoxContainer.new()
	hotkeys_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hotkeys_vbox.add_theme_constant_override("separation", 0)
	scroll.add_child(hotkeys_vbox)

	var btn_reset := _add_button(con_hotkeys, "Reset Defaults", Vector2(15, 390), Vector2(125, 30))
	btn_reset.pressed.connect(func():
		rebinding_action = ""
		for entry in HOTKEY_ACTIONS:
			hotkeys[entry[0]] = entry[2]
		_save_hotkeys()
		_refresh_hotkey_tooltips()
		_refresh_hotkeys_list()
		hotkeys_lbl_hint.text = "Hotkeys reset to defaults."
	)

	var btn_ok := _add_button(con_hotkeys, "OK!", Vector2(330, 390), Vector2(75, 30))
	btn_ok.pressed.connect(func():
		rebinding_action = ""
		con_hotkeys.visible = false
		_open_settings_window()
	)

	_refresh_hotkeys_list()

func _refresh_hotkeys_list() -> void:
	if hotkeys_vbox == null:
		return
	for child in hotkeys_vbox.get_children():
		child.queue_free()

	var sb_key := StyleBoxFlat.new()
	sb_key.bg_color = Color8(89, 131, 192)
	sb_key.border_color = Color8(60, 107, 173)
	sb_key.set_border_width_all(1)
	sb_key.content_margin_left = 6
	sb_key.content_margin_right = 6
	sb_key.content_margin_top = 2
	sb_key.content_margin_bottom = 2

	var sb_key_hover := sb_key.duplicate()
	sb_key_hover.bg_color = Color8(47, 92, 159)

	var sb_listening := sb_key.duplicate()
	sb_listening.bg_color = Color8(190, 115, 25)
	sb_listening.border_color = Color8(135, 75, 10)

	for i in range(HOTKEY_ACTIONS.size()):
		var entry: Array = HOTKEY_ACTIONS[i]
		var action_id: String = entry[0]
		var action_name: String = entry[1]
		var is_listening := (rebinding_action == action_id)

		var row := ColorRect.new()
		row.custom_minimum_size = Vector2(376, 30)
		row.color = Color8(205, 225, 255) if is_listening else (Color.WHITE if i % 2 == 0 else Color8(242, 242, 242))

		var lbl_action := _add_label(row, action_name, Vector2(10, 0), Vector2(230, 30), 12)
		lbl_action.add_theme_color_override("font_color", Color.BLACK)

		var btn_bind := Button.new()
		btn_bind.position = Vector2(252, 3)
		btn_bind.size = Vector2(120, 24)
		btn_bind.focus_mode = Control.FOCUS_NONE
		btn_bind.text = "Press a key..." if is_listening else _get_hotkey_label(action_id)
		btn_bind.add_theme_font_size_override("font_size", 11)
		btn_bind.add_theme_stylebox_override("normal", sb_listening if is_listening else sb_key)
		btn_bind.add_theme_stylebox_override("hover", sb_listening if is_listening else sb_key_hover)
		btn_bind.add_theme_stylebox_override("pressed", sb_listening if is_listening else sb_key_hover)
		btn_bind.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var cap_id := action_id
		var cap_name := action_name
		btn_bind.pressed.connect(func():
			rebinding_action = cap_id
			hotkeys_lbl_hint.text = "Press a new key for \"%s\" (Esc to cancel)..." % cap_name
			_refresh_hotkeys_list()
		)
		row.add_child(btn_bind)
		hotkeys_vbox.add_child(row)

func _build_con_confirm_release() -> void:
	con_confirm_release = DraggableWindow.new()
	con_confirm_release.size = Vector2(400, 180)
	con_confirm_release.z_index = 100
	can_main.add_child(con_confirm_release)

	_add_label(con_confirm_release, "Release Version", Vector2(15, 12), Vector2(370, 20), 13)

	var lbl_text := _add_label(con_confirm_release, "Are you ready to release this version?\nYou won't be able to change any packages or fix any bugs\nin this version once it is released.", Vector2(0, 45), Vector2(400, 56), 11, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_text.add_theme_color_override("font_color", Color.WHITE) 
	lbl_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var btn_yes := _add_button(con_confirm_release, "Yes", Vector2(115, 130), Vector2(80, 30))
	btn_yes.pressed.connect(func():
		con_confirm_release.visible = false
		_on_release_version_confirmed()
	)

	var btn_no := _add_button(con_confirm_release, "No", Vector2(205, 130), Vector2(80, 30))
	btn_no.pressed.connect(func():
		con_confirm_release.visible = false
		unpause_game()
	)

func _build_con_confirm_save() -> void:
	con_confirm_save = DraggableWindow.new()
	con_confirm_save.size = Vector2(340, 180)
	con_confirm_save.z_index = 100
	can_main.add_child(con_confirm_save)

	_add_label(con_confirm_save, "Overwrite Save", Vector2(15, 12), Vector2(310, 20), 13)

	confirm_save_lbl = _add_label(con_confirm_save, "", Vector2(15, 35), Vector2(310, 95), 13, HORIZONTAL_ALIGNMENT_CENTER)
	confirm_save_lbl.add_theme_color_override("font_color", Color.WHITE)
	confirm_save_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var btn_yes := _add_button(con_confirm_save, "Yes", Vector2(85, 130), Vector2(80, 30))
	btn_yes.pressed.connect(func():
		con_confirm_save.visible = false
		var f := FileAccess.open(current_save_path, FileAccess.WRITE)
		if f:
			var out := GameManager.generate_save_xml() if current_save_path.ends_with(".lts") else GameManager.generate_save_json()
			f.store_string(out)
			f.close()
			GameManager.show_message("Game successfully overwritten: %s" % current_save_path.get_file())
		unpause_game()
	)

	var btn_no := _add_button(con_confirm_save, "No", Vector2(175, 130), Vector2(80, 30))
	btn_no.pressed.connect(func():
		con_confirm_save.visible = false
		unpause_game()
	)

func _build_con_confirm_quit() -> void:
	con_confirm_quit = DraggableWindow.new()
	con_confirm_quit.size = Vector2(340, 180)
	con_confirm_quit.z_index = 100 
	can_main.add_child(con_confirm_quit)

	_add_label(con_confirm_quit, "Quit Game", Vector2(15, 12), Vector2(310, 20), 13)

	# Removed the ColorRect completely so it uses the window's natural background

	# Centered text in the gap between the title and buttons, increased font to 13
	var lbl_text := _add_label(con_confirm_quit, "Do you want to quit to the main menu?\nUnsaved progress will be lost.", Vector2(0, 35), Vector2(340, 95), 13, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_text.add_theme_color_override("font_color", Color.WHITE)
	lbl_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var btn_ok := _add_button(con_confirm_quit, "OK!", Vector2(85, 130), Vector2(80, 30))
	btn_ok.pressed.connect(func():
		con_confirm_quit.visible = false
		_hide_all_containers()
		GameManager.my_distro = null
		current_save_path = ""
		_reset_pause_button_ui()

		btn_save_as_top.visible = false
		btn_speed.visible = false
		lbl_date.visible = false
		btn_pause.visible = false
		lbl_paused.visible = false

		center_container(con_main_menu)
		con_main_menu.visible = true
		lbl_date.text = ""
	)

	var btn_cancel := _add_button(con_confirm_quit, "Cancel", Vector2(175, 130), Vector2(80, 30))
	btn_cancel.pressed.connect(func():
		con_confirm_quit.visible = false
		unpause_game()
	)

func _build_con_confirm_desktop() -> void:
	con_confirm_desktop = DraggableWindow.new()
	con_confirm_desktop.size = Vector2(340, 180)
	con_confirm_desktop.z_index = 100
	can_main.add_child(con_confirm_desktop)

	_add_label(con_confirm_desktop, "Quit Linux Tycoon", Vector2(15, 12), Vector2(310, 20), 13)

	# Increased font size to 13.
	# Expanded the Y-size to 95 to span the exact gap between the title (Y=35) 
	# and the buttons (Y=130). Your _add_label helper already uses VERTICAL_ALIGNMENT_CENTER, 
	# so this perfectly centers the text in that empty space.
	var lbl_text := _add_label(con_confirm_desktop, "Are you sure you want to quit Linux Tycoon?", Vector2(0, 35), Vector2(340, 95), 13, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_text.add_theme_color_override("font_color", Color.WHITE)
	lbl_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var btn_ok := _add_button(con_confirm_desktop, "OK!", Vector2(85, 130), Vector2(80, 30))
	btn_ok.pressed.connect(func():
		get_tree().quit()
	)

	var btn_cancel := _add_button(con_confirm_desktop, "Cancel", Vector2(175, 130), Vector2(80, 30))
	btn_cancel.pressed.connect(func():
		con_confirm_desktop.visible = false
	)

func _build_con_credits() -> void:
	con_credits = DraggableWindow.new()
	con_credits.size = Vector2(490, 370) # Increased height to accommodate Cultist credit
	can_main.add_child(con_credits)

	_add_label(con_credits, "Credits", Vector2(15, 12), Vector2(200, 20), 16)

	var bryan := TextureRect.new()
	bryan.texture = tex_bryan
	bryan.position = Vector2(15, 40) 
	bryan.size = Vector2(46, 99)
	bryan.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	con_credits.add_child(bryan)

	var lbl_dev := _add_label(con_credits, "Originally developed by Bryan Lunduke:", Vector2(75, 40), Vector2(400, 20), 13) 
	lbl_dev.add_theme_color_override("font_color", Color.WHITE)

	var link_lunduke := LinkButton.new()
	link_lunduke.text = "https://www.Lunduke.com/"
	link_lunduke.position = Vector2(75, 60)
	link_lunduke.add_theme_font_size_override("font_size", 13) 
	link_lunduke.add_theme_color_override("font_color", Color.WHITE)
	link_lunduke.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_lunduke.uri = "https://www.lunduke.com/"
	con_credits.add_child(link_lunduke)

	var lbl_port := _add_label(con_credits, "Ported to the Redot Engine by Hal Motley (inferno986return):", Vector2(75, 90), Vector2(400, 20), 13)
	lbl_port.add_theme_color_override("font_color", Color.WHITE)

	var link_motley := LinkButton.new()
	link_motley.text = "https://paypal.me/HalMotley/"
	link_motley.position = Vector2(75, 110)
	link_motley.add_theme_font_size_override("font_size", 13) 
	link_motley.add_theme_color_override("font_color", Color.WHITE)
	link_motley.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_motley.uri = "https://paypal.me/HalMotley/"
	con_credits.add_child(link_motley)

	var link_github := LinkButton.new()
	link_github.text = "https://github.com/inferno986return/"
	link_github.position = Vector2(75, 130)
	link_github.add_theme_font_size_override("font_size", 13)
	link_github.add_theme_color_override("font_color", Color.WHITE)
	link_github.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_github.uri = "https://github.com/inferno986return/"
	con_credits.add_child(link_github)

	var lbl_icons := _add_label(con_credits, "UI Icons by Google Material Icons (Apache License 2.0):", Vector2(75, 160), Vector2(400, 20), 13)
	lbl_icons.add_theme_color_override("font_color", Color.WHITE)

	var link_icons := LinkButton.new()
	link_icons.text = "https://www.apache.org/licenses/LICENSE-2.0"
	link_icons.position = Vector2(75, 180)
	link_icons.add_theme_font_size_override("font_size", 13)
	link_icons.add_theme_color_override("font_color", Color.WHITE)
	link_icons.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_icons.uri = "https://www.apache.org/licenses/LICENSE-2.0"
	con_credits.add_child(link_icons)

	# --- NEW: Cultist Credit ---
	var lbl_cultist := _add_label(con_credits, "Cultist pixel art by Elthen on itch.io:", Vector2(75, 210), Vector2(400, 20), 13)
	lbl_cultist.add_theme_color_override("font_color", Color.WHITE)

	var link_cultist := LinkButton.new()
	link_cultist.text = "https://elthen.itch.io/2d-pixel-art-cultist-sprites"
	link_cultist.position = Vector2(75, 230)
	link_cultist.add_theme_font_size_override("font_size", 13)
	link_cultist.add_theme_color_override("font_color", Color.WHITE)
	link_cultist.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_cultist.uri = "https://elthen.itch.io/2d-pixel-art-cultist-sprites"
	con_credits.add_child(link_cultist)
	# ---------------------------

	# Shifted down by 50px
	var lbl_ip := _add_label(con_credits, "Linux is a registered trademark of Linus Torvalds.\nTux the penguin was created by Larry Ewing.", Vector2(75, 260), Vector2(400, 40), 13)
	lbl_ip.add_theme_color_override("font_color", Color.WHITE)

	# Shifted down by 40px
	var btn_music := _add_button(con_credits, "Music", Vector2(230, 320), Vector2(75, 30))
	btn_music.pressed.connect(func():
		con_credits.visible = false
		center_container(con_music)
		con_music.visible = true
		con_music.move_to_front()
	)

	var btn_license := _add_button(con_credits, "License", Vector2(315, 320), Vector2(75, 30))
	btn_license.pressed.connect(func():
		con_credits.visible = false
		center_container(con_license)
		con_license.visible = true
		con_license.move_to_front()
	)

	var btn_ok := _add_button(con_credits, "OK!", Vector2(400, 320), Vector2(75, 30))
	btn_ok.pressed.connect(func(): con_credits.visible = false)

func _build_con_music() -> void:
	con_music = DraggableWindow.new()
	con_music.size = Vector2(400, 415) # 20px bottom clearance below OK button
	can_main.add_child(con_music)

	_add_label(con_music, "Music Credits", Vector2(15, 12), Vector2(200, 20), 16)

	var lbl_music := _add_label(con_music, "Music provided by Pixabay:", Vector2(20, 45), Vector2(360, 20), 13)
	lbl_music.add_theme_color_override("font_color", Color.WHITE)

	var link_pixabay := LinkButton.new()
	link_pixabay.text = "https://pixabay.com/service/license-summary/"
	link_pixabay.position = Vector2(20, 65)
	link_pixabay.add_theme_font_size_override("font_size", 11)
	link_pixabay.add_theme_color_override("font_color", Color.WHITE)
	link_pixabay.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_pixabay.uri = "https://pixabay.com/service/license-summary/"
	con_music.add_child(link_pixabay)

	var tracks = [
		"Alex Morgan — Downtempo Chill Electronic",
		"Amplify Music — Jazz Cafe Music",
		"Kulakovka — Inspiring Downtempo",
		"Soundsurfer — Downtempo",
		"Turning Pages — Kindling The Flame",
		"Alex Morgan — Acid Jazz Cafe",
		"Tunetank — Inspiring Downtempo",
		"Pavetraxx — Digital Beauty",
		"Serge Pavkin — Looking at the Horizon",
		"Tunetank — Downtempo Beat"
	]
	
	for i in range(tracks.size()):
		var y_pos = 95 + (i * 22)
		var lbl_t := _add_label(con_music, "• " + tracks[i], Vector2(20, y_pos), Vector2(360, 20), 11)
		lbl_t.add_theme_color_override("font_color", Color.WHITE)

	var lbl_cid := _add_label(con_music, "Note: Most of these tracks are registered to YouTube Content ID.", Vector2(20, 322), Vector2(360, 32), 11)
	lbl_cid.add_theme_color_override("font_color", Color.WHITE)
	lbl_cid.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var btn_ok := _add_button(con_music, "OK!", Vector2(310, 365), Vector2(75, 30))
	btn_ok.pressed.connect(func():
		con_music.visible = false
		con_credits.visible = true
	)


func _build_con_mp3_player() -> void:
	con_mp3_player = DraggableWindow.new()
	# Increased height from 440 to 455 to add more space below the bottom buttons
	con_mp3_player.size = Vector2(400, 455) 
	can_main.add_child(con_mp3_player)

	_add_label(con_mp3_player, "MP3 Player", Vector2(15, 12), Vector2(200, 20), 16)
	lbl_mp3_time = _add_label(con_mp3_player, "0:00 / 0:00", Vector2(220, 14), Vector2(165, 20), 12, HORIZONTAL_ALIGNMENT_RIGHT)
	lbl_mp3_time.add_theme_color_override("font_color", Color.WHITE)

	# --- Control Buttons (Centered at Y=45) ---
	var sb_icon_btn := StyleBoxFlat.new()
	sb_icon_btn.bg_color = Color8(89, 131, 192)
	sb_icon_btn.border_color = Color8(60, 107, 173)
	sb_icon_btn.set_border_width_all(1)
	
	var sb_icon_hover := sb_icon_btn.duplicate()
	sb_icon_hover.bg_color = Color8(47, 92, 159)
	
	var sb_icon_pressed := sb_icon_btn.duplicate()
	sb_icon_pressed.bg_color = Color8(35, 75, 140)

	var build_ctrl_btn = func(tex: Texture2D, pos: Vector2) -> Button:
		var b := Button.new()
		b.position = pos
		b.size = Vector2(30, 30)
		b.icon = tex
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_stylebox_override("normal", sb_icon_btn)
		b.add_theme_stylebox_override("hover", sb_icon_hover)
		b.add_theme_stylebox_override("pressed", sb_icon_pressed)
		b.add_theme_stylebox_override("disabled", sb_icon_btn)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		con_mp3_player.add_child(b)
		return b

	btn_mp3_play = build_ctrl_btn.call(tex_play, Vector2(85, 45)) as Button
	_set_desktop_tooltip(btn_mp3_play, "Play")
	btn_mp3_pause = build_ctrl_btn.call(tex_pause, Vector2(125, 45)) as Button
	_set_desktop_tooltip(btn_mp3_pause, "Pause")
	btn_mp3_stop = build_ctrl_btn.call(tex_stop, Vector2(165, 45)) as Button
	_set_desktop_tooltip(btn_mp3_stop, "Stop")
	var btn_prev: Button = build_ctrl_btn.call(tex_skip_prev, Vector2(205, 45)) as Button
	_set_desktop_tooltip(btn_prev, "Previous Track")
	var btn_next: Button = build_ctrl_btn.call(tex_skip_next, Vector2(245, 45)) as Button
	_set_desktop_tooltip(btn_next, "Next Track")
	btn_mp3_shuf = build_ctrl_btn.call(tex_shuffle, Vector2(285, 45)) as Button
	_set_desktop_tooltip(btn_mp3_shuf, "Toggle Shuffle")

	btn_mp3_play.pressed.connect(func():
		is_mp3_playing = true
		is_mp3_paused = false
		audio_player.stream_paused = false
		if not audio_player.playing:
			audio_player.play()
		_sync_mp3_ui()
	)

	btn_mp3_pause.pressed.connect(func():
		if is_mp3_playing:
			is_mp3_paused = true
			audio_player.stream_paused = true
			_sync_mp3_ui()
	)

	btn_mp3_stop.pressed.connect(func():
		is_mp3_playing = false
		is_mp3_paused = false
		audio_player.stream_paused = false
		audio_player.stop()
		_sync_mp3_ui()
	)
	
	btn_prev.pressed.connect(func(): _play_track(current_track_idx - 1, -1))
	btn_next.pressed.connect(func(): _play_track(current_track_idx + 1, 1))
	
	btn_mp3_shuf.pressed.connect(func():
		is_shuffled = not is_shuffled
		if is_shuffled:
			playlist.shuffle()
			_play_track(0)
			_refresh_mp3_list() 
		else:
			_sync_mp3_ui()
	)

	# --- Track List Background ---
	var bg := ColorRect.new()
	bg.color = Color.WHITE
	bg.position = Vector2(15, 85)
	bg.size = Vector2(370, 300)
	con_mp3_player.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(15, 85)
	scroll.size = Vector2(370, 300)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	con_mp3_player.add_child(scroll)

	playlist_vbox = VBoxContainer.new()
	playlist_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	playlist_vbox.add_theme_constant_override("separation", 0)
	scroll.add_child(playlist_vbox)

	_refresh_mp3_list()
	_sync_mp3_ui()

	# --- Bottom Row Buttons (Y = 395) ---
	# With the window height at 455 and buttons ending at 425 (395 + 30), 
	# there is now a comfortable 30px gap at the bottom.
	var btn_enable_all := _add_button(con_mp3_player, "Enable All", Vector2(15, 395), Vector2(90, 30))
	btn_enable_all.pressed.connect(func():
		for t in playlist:
			t["enabled"] = true
		_refresh_mp3_list()
	)

	var btn_disable_all := _add_button(con_mp3_player, "Disable All", Vector2(115, 395), Vector2(90, 30))
	btn_disable_all.pressed.connect(func():
		for t in playlist:
			t["enabled"] = false
		audio_player.stop()
		is_mp3_playing = false
		is_mp3_paused = false
		audio_player.stream_paused = false
		if lbl_mp3 != null:
			lbl_mp3.text = "No Tracks Enabled"
		_sync_mp3_ui()
		_refresh_mp3_list()
	)

	var btn_ok := _add_button(con_mp3_player, "OK!", Vector2(310, 395), Vector2(75, 30))
	btn_ok.pressed.connect(func(): con_mp3_player.visible = false)

func _refresh_mp3_list() -> void:
	if playlist_vbox == null:
		return
	for child in playlist_vbox.get_children():
		child.queue_free()

	for i in range(playlist.size()):
		var track = playlist[i]
		var is_selected := (i == current_track_idx)
		var row := ColorRect.new()
		row.custom_minimum_size = Vector2(360, 30)
		if is_selected:
			row.color = Color8(89, 131, 192)
		else:
			row.color = Color.WHITE if i % 2 == 0 else Color8(242, 242, 242)

		# Invisible button sits in background without stealing focus box
		var btn_play_direct := Button.new()
		btn_play_direct.flat = true
		btn_play_direct.focus_mode = Control.FOCUS_NONE
		btn_play_direct.set_anchors_preset(Control.PRESET_FULL_RECT)
		var cap_idx := i
		btn_play_direct.pressed.connect(func():
			playlist[cap_idx]["enabled"] = true
			is_mp3_playing = true
			is_mp3_paused = false
			_play_track(cap_idx)
			_sync_mp3_ui()
		)
		row.add_child(btn_play_direct)

		# Checkbox sits on top
		var chk := CheckBox.new()
		chk.position = Vector2(10, 3)
		chk.size = Vector2(24, 24) 
		chk.button_pressed = track["enabled"]
		chk.toggled.connect(func(pressed: bool):
			playlist[cap_idx]["enabled"] = pressed
			if not pressed:
				var any_enabled := false
				for t in playlist:
					if t["enabled"]:
						any_enabled = true
						break
				if not any_enabled:
					audio_player.stop()
					is_mp3_playing = false
					is_mp3_paused = false
					audio_player.stream_paused = false
					if lbl_mp3 != null:
						lbl_mp3.text = "No Tracks Enabled"
					_sync_mp3_ui()
		)
		row.add_child(chk)

		var display_title = "%d. %s" % [i + 1, track["title"]]
		var l_title := _add_label(row, display_title, Vector2(45, 0), Vector2(260, 30), 11)
		l_title.add_theme_color_override("font_color", Color.WHITE if is_selected else Color.BLACK)
		l_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

		var dur_str := _format_mmss(track["stream"].get_length()) if track["stream"] != null else ""
		var l_dur := _add_label(row, dur_str, Vector2(308, 0), Vector2(45, 30), 10, HORIZONTAL_ALIGNMENT_RIGHT)
		l_dur.add_theme_color_override("font_color", Color.WHITE if is_selected else Color8(90, 90, 90))
		
		playlist_vbox.add_child(row)

func _build_con_license() -> void:
	con_license = DraggableWindow.new()
	con_license.size = Vector2(550, 460)
	can_main.add_child(con_license)

	_add_label(con_license, "License", Vector2(15, 12), Vector2(200, 20), 16)

	var lbl_intro := _add_label(con_license, "Linux Tycoon is licensed under GNU General Public License v2 (GPLv2):", Vector2(15, 40), Vector2(520, 20), 13)
	lbl_intro.add_theme_color_override("font_color", Color.WHITE)

	var link_lic := LinkButton.new()
	link_lic.text = "https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html"
	link_lic.position = Vector2(15, 62)
	link_lic.add_theme_font_size_override("font_size", 13)
	link_lic.add_theme_color_override("font_color", Color.WHITE)
	link_lic.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_lic.uri = "https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html"
	con_license.add_child(link_lic)

	var bg := ColorRect.new()
	# --- FIXED: Background is now the standard blue, not white ---
	bg.color = Color8(89, 131, 192)
	# -------------------------------------------------------------
	bg.position = Vector2(15, 90)
	bg.size = Vector2(520, 310)
	con_license.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(20, 95)
	scroll.size = Vector2(510, 300)
	# --- FIXED: Horizontal scrolling is disabled so the text wraps properly ---
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# --------------------------------------------------------------------------
	con_license.add_child(scroll)

	var lbl_lic := Label.new()
	lbl_lic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_lic.custom_minimum_size = Vector2(490, 0)
	# --- FIXED: Font color changed to white ---
	lbl_lic.add_theme_color_override("font_color", Color.WHITE)
	# ------------------------------------------
	lbl_lic.add_theme_font_size_override("font_size", 11)
	
	lbl_lic.text = """GNU GENERAL PUBLIC LICENSE
Version 2, June 1991

Copyright (C) 1989, 1991 Free Software Foundation, Inc.,
51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
Everyone is permitted to copy and distribute verbatim copies
of this license document, but changing it is not allowed.

Preamble

The licenses for most software are designed to take away your
freedom to share and change it.  By contrast, the GNU General Public
License is intended to guarantee your freedom to share and change free
software--to make sure the software is free for all its users.  This
General Public License applies to most of the Free Software
Foundation's software and to any other program whose authors commit to
using it.  (Some other Free Software Foundation software is covered by
the GNU Lesser General Public License instead.)  You can apply it to
your programs, too.

When we speak of free software, we are referring to freedom, not
price.  Our General Public Licenses are designed to make sure that you
have the freedom to distribute copies of free software (and charge for
this service if you wish), that you receive source code or can get it
if you want it, that you can change the software or use pieces of it
in new free programs; and that you know you can do these things.

To protect your rights, we need to make restrictions that forbid
anyone to deny you these rights or to ask you to surrender the rights.
These restrictions translate to certain responsibilities for you if you
distribute copies of the software, or if you modify it.

For example, if you distribute copies of such a program, whether
gratis or for a fee, you must give the recipients all the rights that
you have.  You must make sure that they, too, receive or can get the
source code.  And you must show them these terms so they know their
rights.

We protect your rights with two steps: (1) copyright the software, and
(2) offer you this license which gives you legal permission to copy,
distribute and/or modify the software.

Also, for each author's protection and ours, we want to make certain
that everyone understands that there is no warranty for this free
software.  If the software is modified by someone else and passed on, we
want its recipients to know that what they have is not the original, so
that any problems introduced by others will not reflect on the original
authors' reputations.

Finally, any free program is threatened constantly by software
patents.  We wish to avoid the danger that redistributors of a free
program will individually obtain patent licenses, in effect making the
program proprietary.  To prevent this, we have made it clear that any
patent must be licensed for everyone's free use or not licensed at all.

The precise terms and conditions for copying, distribution and
modification follow.

GNU GENERAL PUBLIC LICENSE
TERMS AND CONDITIONS FOR COPYING, DISTRIBUTION AND MODIFICATION

0. This License applies to any program or other work which contains
a notice placed by the copyright holder saying it may be distributed
under the terms of this General Public License.  The "Program", below,
refers to any such program or work, and a "work based on the Program"
means either the Program or any derivative work under copyright law:
that is to say, a work containing the Program or a portion of it,
either verbatim or with modifications and/or translated into another
language.  (Hereinafter, translation is included without limitation in
the term "modification".)  Each licensee is addressed as "you".

Activities other than copying, distribution and modification are not
covered by this License; they are outside its scope.  The act of
running the Program is not restricted, and the output from the Program
is covered only if its contents constitute a work based on the
Program (independent of having been made by running the Program).
Whether that is true depends on what the Program does.

1. You may copy and distribute verbatim copies of the Program's
source code as you receive it, in any medium, provided that you
conspicuously and appropriately publish on each copy an appropriate
copyright notice and disclaimer of warranty; keep intact all the
notices that refer to this License and to the absence of any warranty;
and give any other recipients of the Program a copy of this License
along with the Program.

You may charge a fee for the physical act of transferring a copy, and
you may at your option offer warranty protection in exchange for a fee.

2. You may modify your copy or copies of the Program or any portion
of it, thus forming a work based on the Program, and copy and
distribute such modifications or work under the terms of Section 1
above, provided that you also meet all of these conditions:

a) You must cause the modified files to carry prominent notices
stating that you changed the files and the date of any change.

b) You must cause any work that you distribute or publish, that in
whole or in part contains or is derived from the Program or any
part thereof, to be licensed as a whole at no charge to all third
parties under the terms of this License.

c) If the modified program normally reads commands interactively
when run, you must cause it, when started running for such
interactive use in the most ordinary way, to print or display an
announcement including an appropriate copyright notice and a
notice that there is no warranty (or else, saying that you provide
a warranty) and that users may redistribute the program under
these conditions, and telling the user how to view a copy of this
License.  (Exception: if the Program itself is interactive but
does not normally print such an announcement, your work based on
the Program is not required to print an announcement.)

These requirements apply to the modified work as a whole.  If
identifiable sections of that work are not derived from the Program,
and can be reasonably considered independent and separate works in
themselves, then this License, and its terms, do not apply to those
sections when you distribute them as separate works.  But when you
distribute the same sections as part of a whole which is a work based
on the Program, the distribution of the whole must be on the terms of
this License, whose permissions for other licensees extend to the
entire whole, and thus to each and every part regardless of who wrote it.

Thus, it is not the intent of this section to claim rights or contest
your rights to work written entirely by you; rather, the intent is to
exercise the right to control the distribution of derivative or
collective works based on the Program.

In addition, mere aggregation of another work not based on the Program
with the Program (or with a work based on the Program) on a volume of
a storage or distribution medium does not bring the other work under
the scope of this License.

3. You may copy and distribute the Program (or a work based on it,
under Section 2) in object code or executable form under the terms of
Sections 1 and 2 above provided that you also do one of the following:

a) Accompany it with the complete corresponding machine-readable
source code, which must be distributed under the terms of Sections
1 and 2 above on a medium customarily used for software interchange; or,

b) Accompany it with a written offer, valid for at least three
years, to give any third party, for a charge no more than your
cost of physically performing source distribution, a complete
machine-readable copy of the corresponding source code, to be
distributed under the terms of Sections 1 and 2 above on a medium
customarily used for software interchange; or,

c) Accompany it with the information you received as to the offer
to distribute corresponding source code.  (This alternative is
allowed only for noncommercial distribution and only if you
received the program in object code or executable form with such
an offer, in accord with Subsection b above.)

The source code for a work means the preferred form of the work for
making modifications to it.  For an executable work, complete source
code means all the source code for all modules it contains, plus any
associated interface definition files, plus the scripts used to
control compilation and installation of the executable.  However, as a
special exception, the source code distributed need not include
anything that is normally distributed (in either source or binary
form) with the major components (compiler, kernel, and so on) of the
operating system on which the executable runs, unless that component
itself accompanies the executable.

If distribution of executable or object code is made by offering
access to copy from a designated place, then offering equivalent
access to copy the source code from the same place counts as
distribution of the source code, even though third parties are not
compelled to copy the source along with the object code.

4. You may not copy, modify, sublicense, or distribute the Program
except as expressly provided under this License.  Any attempt
otherwise to copy, modify, sublicense or distribute the Program is
void, and will automatically terminate your rights under this License.
However, parties who have received copies, or rights, from you under
this License will not have their licenses terminated so long as such
parties remain in full compliance.

5. You are not required to accept this License, since you have not
signed it.  However, nothing else grants you permission to modify or
distribute the Program or its derivative works.  These actions are
prohibited by law if you do not accept this License.  Therefore, by
modifying or distributing the Program (or any work based on the
Program), you indicate your acceptance of this License to do so, and
all its terms and conditions for copying, distributing or modifying
the Program or works based on it.

6. Each time you redistribute the Program (or any work based on the
Program), the recipient automatically receives a license from the
original licensor to copy, distribute or modify the Program subject to
these terms and conditions.  You may not impose any further
restrictions on the recipients' exercise of the rights granted herein.
You are not responsible for enforcing compliance by third parties to
this License.

7. If, as a consequence of a court judgment or allegation of patent
infringement or for any other reason (not limited to patent issues),
conditions are imposed on you (whether by court order, agreement or
otherwise) that contradict the conditions of this License, they do not
excuse you from the conditions of this License.  If you cannot
distribute so as to satisfy simultaneously your obligations under this
License and any other pertinent obligations, then as a consequence you
may not distribute the Program at all.  For example, if a patent
license would not permit royalty-free redistribution of the Program by
all those who receive copies directly or indirectly through you, then
the only way you could satisfy both it and this License would be to
refrain entirely from distribution of the Program.

If any portion of this section is held invalid or unenforceable under
any particular circumstance, the balance of the section is intended to
apply and the section as a whole is intended to apply in other
circumstances.

It is not the purpose of this section to induce you to infringe any
patents or other property right claims or to contest validity of any
such claims; this section has the sole purpose of protecting the
integrity of the free software distribution system, which is
implemented by public license practices.  Many people have made
generous contributions to the wide range of software distributed
through that system in reliance on consistent application of that
system; it is up to the author/donor to decide if he or she is willing
to distribute software through any other system and a licensee cannot
impose that choice.

This section is intended to make thoroughly clear what is believed to
be a consequence of the rest of this License.

8. If the distribution and/or use of the Program is restricted in
certain countries either by patents or by copyrighted interfaces, the
original copyright holder who places the Program under this License
may add an explicit geographical distribution limitation excluding
those countries, so that distribution is permitted only in or among
countries not thus excluded.  In such case, this License incorporates
the limitation as if written in the body of this License.

9. The Free Software Foundation may publish revised and/or new versions
of the General Public License from time to time.  Such new versions will
be similar in spirit to the present version, but may differ in detail to
address new problems or concerns.

Each version is given a distinguishing version number.  If the Program
specifies a version number of this License which applies to it and "any
later version", you have the option of following the terms and conditions
either of that version or of any later version published by the Free
Software Foundation.  If the Program does not specify a version number of
this License, you may choose any version ever published by the Free Software
Foundation.

10. If you wish to incorporate parts of the Program into other free
programs whose distribution conditions are different, write to the author
to ask for permission.  For software which is copyrighted by the Free
Software Foundation, write to the Free Software Foundation; we sometimes
make exceptions for this.  Our decision will be guided by the two goals
of preserving the free status of all derivatives of our free software and
of promoting the sharing and reuse of software generally.

NO WARRANTY

11. BECAUSE THE PROGRAM IS LICENSED FREE OF CHARGE, THERE IS NO WARRANTY
FOR THE PROGRAM, TO THE EXTENT PERMITTED BY APPLICABLE LAW.  EXCEPT WHEN
OTHERWISE STATED IN WRITING THE COPYRIGHT HOLDERS AND/OR OTHER PARTIES
PROVIDE THE PROGRAM "AS IS" WITHOUT WARRANTY OF ANY KIND, EITHER EXPRESSED
OR IMPLIED, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE.  THE ENTIRE RISK AS
TO THE QUALITY AND PERFORMANCE OF THE PROGRAM IS WITH YOU.  SHOULD THE
PROGRAM PROVE DEFECTIVE, YOU ASSUME THE COST OF ALL NECESSARY SERVICING,
REPAIR OR CORRECTION.

12. IN NO EVENT UNLESS REQUIRED BY APPLICABLE LAW OR AGREED TO IN WRITING
WILL ANY COPYRIGHT HOLDER, OR ANY OTHER PARTY WHO MAY MODIFY AND/OR
REDISTRIBUTE THE PROGRAM AS PERMITTED ABOVE, BE LIABLE TO YOU FOR DAMAGES,
INCLUDING ANY GENERAL, SPECIAL, INCIDENTAL OR CONSEQUENTIAL DAMAGES ARISING
OUT OF THE USE OR INABILITY TO USE THE PROGRAM (INCLUDING BUT NOT LIMITED
TO LOSS OF DATA OR DATA BEING RENDERED INACCURATE OR LOSSES SUSTAINED BY
YOU OR THIRD PARTIES OR A FAILURE OF THE PROGRAM TO OPERATE WITH ANY OTHER
PROGRAMS), EVEN IF SUCH HOLDER OR OTHER PARTY HAS BEEN ADVISED OF THE
POSSIBILITY OF SUCH DAMAGES."""
	scroll.add_child(lbl_lic)

	var btn_ok := _add_button(con_license, "OK!", Vector2(460, 410), Vector2(75, 30))
	btn_ok.pressed.connect(func():
		con_license.visible = false
		con_credits.visible = true
	)

func _build_dialogs() -> void:
	file_dlg_save = FileDialog.new()
	file_dlg_save.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dlg_save.access = FileDialog.ACCESS_USERDATA
	file_dlg_save.current_file = "SaveGame.json"
	file_dlg_save.add_filter("*.json ; Linux Tycoon Save Game (JSON)")
	file_dlg_save.add_filter("*.lts ; Linux Tycoon Classic Save (XML)")
	file_dlg_save.canceled.connect(unpause_game)
	file_dlg_save.file_selected.connect(func(path: String):
		current_save_path = path
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			var out := GameManager.generate_save_xml() if path.ends_with(".lts") else GameManager.generate_save_json()
			f.store_string(out)
			f.close()
			GameManager.show_message("Game successfully saved: %s" % path.get_file())
		unpause_game() 
	)
	add_child(file_dlg_save)

	file_dlg_load = FileDialog.new()
	file_dlg_load.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dlg_load.access = FileDialog.ACCESS_USERDATA
	file_dlg_load.add_filter("*.json, *.lts ; Linux Tycoon Save Games")
	file_dlg_load.canceled.connect(unpause_game)
	file_dlg_load.file_selected.connect(func(path: String):
		var f := FileAccess.open(path, FileAccess.READ)
		if f:
			var raw := f.get_as_text()
			f.close()
			if GameManager.load_file_string(raw, true):
				current_save_path = path
				_reset_pause_button_ui()
				_hide_all_containers()
				unpause_game()
				show_main_hud()
				_refresh_notifications()
			else:
				unpause_game()
		else:
			unpause_game()
	)
	add_child(file_dlg_load)

	file_dlg_scenario = FileDialog.new()
	file_dlg_scenario.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dlg_scenario.access = FileDialog.ACCESS_FILESYSTEM
	file_dlg_scenario.add_filter("*.json, *.ltx ; Linux Tycoon Scenarios")
	file_dlg_scenario.canceled.connect(unpause_game)
	file_dlg_scenario.file_selected.connect(func(path: String):
		var f := FileAccess.open(path, FileAccess.READ)
		if f:
			var raw := f.get_as_text()
			f.close()
			GameManager.load_file_string(raw, false, path.get_file().get_basename())
		unpause_game()
	)
	add_child(file_dlg_scenario)

func _add_label(parent: Control, text: String, pos: Vector2, sz: Vector2, font_sz: int = 11, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = sz
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_sz)
	parent.add_child(l)
	return l

func _add_button(parent: Control, text: String, pos: Vector2, sz: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = sz
	parent.add_child(b)
	return b

func _setup_initial_positions() -> void:
	var w := floorf(size.x) if size.x > 0 else 850.0
	con_distro_stats.position = Vector2(5, 5)

	var right_x := 195.0
	var overview_w := maxf(650.0, w - right_x - 5.0)
	con_overview.position = Vector2(right_x, 5)
	con_overview.size = Vector2(overview_w, 50)

	con_distro_rank.position = Vector2(w - con_distro_rank.size.x - 5.0, 68)

	var notif_w := maxf(420.0, con_distro_rank.position.x - right_x - 10.0)
	con_notifications.position = Vector2(right_x, 68)
	con_notifications.size = Vector2(notif_w, 401)
	if notif_lbl != null:
		notif_lbl.size = Vector2(notif_w - 82.0, 370)

	var compact_dev := con_distro_stats.visible and not stats_btn_packages.visible
	for beside in [con_package_selection, con_worker_assignment, con_sacrifice_worker]:
		if beside != null:
			if compact_dev and beside.visible:
				_position_beside_dev_window(beside)
			else:
				center_container(beside)

	for centered in [con_main_menu, con_intro, con_new_release, con_settings, con_hotkeys, con_medals, con_distro_inspect, con_confirm_release, con_confirm_quit, con_confirm_desktop, con_confirm_save, con_credits, con_license, con_music, con_mp3_player, con_adventure, con_adventure_license, con_confirm_leave_adventure]:
		if centered != null:
			center_container(centered)

func center_container(ctrl: Control) -> void:
	var w := size.x if size.x > 0 else 850.0
	var h := (size.y - 26.0) if size.y > 26.0 else 474.0
	ctrl.position = Vector2(roundf((w - ctrl.size.x) / 2.0), roundf((h - ctrl.size.y) / 2.0))

func _hide_all_containers() -> void:
	for child in can_main.get_children():
		if child is Control:
			child.visible = false

func pause_game() -> void:
	day_timer.stop()
	
	# Grey out instead of hiding
	if btn_pause != null:
		btn_pause.disabled = true
	if btn_speed != null:
		btn_speed.disabled = true
	if btn_save_as_top != null:
		btn_save_as_top.disabled = true
		
	_update_speed_indicator()

func unpause_game() -> void:
	if con_main_menu.visible or con_intro.visible or _has_blocking_modal_open():
		return
	if GameManager.my_distro == null or GameManager.my_distro.released_ver <= 0:
		return
	day_timer.wait_time = SPEED_WAIT_TIMES.get(game_speed, 1.0)
	day_timer.start()
	
	# Re-enable the buttons
	if btn_pause != null:
		btn_pause.disabled = false
		btn_pause.visible = true
	if btn_speed != null:
		btn_speed.disabled = GameManager.is_paused
		btn_speed.visible = true
	if btn_save_as_top != null:
		btn_save_as_top.disabled = false
		
	_update_speed_indicator()

func _on_btn_pause_pressed() -> void:
	GameManager.is_paused = not GameManager.is_paused
	if GameManager.is_paused:
		btn_pause.icon = tex_play
	else:
		btn_pause.icon = tex_pause
	if btn_speed != null:
		btn_speed.disabled = GameManager.is_paused
	_refresh_hotkey_tooltips()
	_update_speed_indicator()

func _on_day_timer_timeout() -> void:
	if not GameManager.is_paused and GameManager.my_distro != null:
		GameManager.increment_by_a_day()

func _update_system_time() -> void:
	if GameManager.my_distro != null and con_main_menu != null and not con_main_menu.visible and not con_intro.visible:
		GameManager.playtime_seconds += 1.0
		if con_medals != null and con_medals.visible:
			_update_medals_summary()
	if con_mp3_player != null and con_mp3_player.visible:
		_update_mp3_time_label()
	if sys_time_format == 0:
		lbl_sys_time.visible = false
		if lbl_date != null:
			lbl_date.offset_left = 5
	else:
		lbl_sys_time.visible = true
		var t := Time.get_time_dict_from_system()
		if sys_time_format == 1:
			var h: int = t.hour % 12
			if h == 0: h = 12
			var ampm: String = "AM" if t.hour < 12 else "PM"
			lbl_sys_time.text = "%d:%02d %s" % [h, t.minute, ampm]
		elif sys_time_format == 2:
			var h: int = t.hour % 12
			if h == 0: h = 12
			var ampm: String = "AM" if t.hour < 12 else "PM"
			lbl_sys_time.text = "%d:%02d:%02d %s" % [h, t.minute, t.second, ampm]
		elif sys_time_format == 3:
			lbl_sys_time.text = "%02d:%02d" % [t.hour, t.minute]
		elif sys_time_format == 4:
			lbl_sys_time.text = "%02d:%02d:%02d" % [t.hour, t.minute, t.second]
			
		if lbl_date != null:
			lbl_date.offset_left = 5 + ceilf(lbl_sys_time.get_minimum_size().x)

func _on_stats_updated() -> void:
	if GameManager.my_distro == null:
		lbl_date.text = ""
		lbl_date.tooltip_text = ""
	else:
		lbl_date.text = GameManager.format_date(GameManager.the_date)
		var elapsed_sec := maxi(0, GameManager.the_date - GameManager.start_date)
		var elapsed_days := int(elapsed_sec / 86400.0)
		_set_desktop_tooltip(lbl_date, "Day %d (%d in-game seconds elapsed)" % [elapsed_days, elapsed_sec])
	if con_distro_stats.visible:
		_refresh_distro_stats()
	if con_overview.visible:
		_refresh_overview()
	if con_distro_rank.visible:
		_refresh_distro_rank()
	if con_distro_inspect != null and con_distro_inspect.visible:
		_refresh_distro_inspect()

func _on_message_added(_msg: String, _date: int) -> void:
	_refresh_notifications()

func show_main_hud() -> void:
	_set_distro_stats_compact(false)
	con_distro_stats.visible = true
	con_distro_rank.visible = true
	con_overview.visible = true
	con_notifications.visible = true
	btn_save_as_top.visible = true
	btn_speed.visible = true
	lbl_date.visible = true 
	_on_stats_updated()

func _on_release_version_confirmed() -> void:
	pause_game()
	_hide_all_containers()
	release_lbl_text.text = "%s version %d.0 has been successfully released to the public!\n\nNow just sit back and let the fame and riches pour in! (Or get to work on the next version.)" % [
		GameManager.my_distro.name, GameManager.my_distro.version
	]
	center_container(con_new_release)
	for child in con_new_release.get_children():
		if child is CanvasItem:
			child.show()
	con_new_release.visible = true

func _on_new_release_ok_clicked() -> void:
	var had_prev := GameManager.my_distro.released_ver > 0
	var prev_bugs := GameManager.my_distro.released_bugs
	if not had_prev or GameManager.my_distro.get_distro_age_in_days() >= 30:
		GameManager.my_distro.hype += 5
		if had_prev and GameManager.my_distro.get_distro_bugs() < prev_bugs:
			GameManager.my_distro.hype += 3

	GameManager.my_distro.release_new_version()
	GameManager.triggered_milestones.erase("stale_release_warn")
	GameManager.check_medals()
	con_new_release.visible = false
	unpause_game()
	show_main_hud()
	GameManager.show_message("%s version %d.0 released!" % [GameManager.my_distro.name, GameManager.my_distro.released_ver])

func _on_tux_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tux_click_count += 1
		if tux_click_count >= 3:
			tux_click_count = 0
			pause_game()
			_show_adventure_part("part1")
			center_container(con_adventure)
			con_adventure.visible = true
			con_adventure.move_to_front()

func _build_con_adventure() -> void:
	con_adventure = DraggableWindow.new()
	con_adventure.size = Vector2(580, 460)
	con_adventure.z_index = 90
	can_main.add_child(con_adventure)

	_add_label(con_adventure, "Linux is Badass – The Adventure", Vector2(15, 12), Vector2(550, 24), 16)

	var lbl_sub := _add_label(con_adventure, "Play the text adventure from Bryan Lunduke's book Linux is Badass", Vector2(15, 38), Vector2(550, 20), 11)
	lbl_sub.add_theme_color_override("font_color", Color.WHITE)

	var term_bg := ColorRect.new()
	term_bg.color = Color.BLACK
	term_bg.position = Vector2(15, 65)
	term_bg.size = Vector2(550, 335)
	con_adventure.add_child(term_bg)

	adventure_terminal = RichTextLabel.new()
	adventure_terminal.position = Vector2(23, 73)
	adventure_terminal.size = Vector2(534, 319)
	adventure_terminal.bbcode_enabled = true
	adventure_terminal.scroll_following = false
	adventure_terminal.add_theme_color_override("default_color", Color8(0, 255, 0))
	adventure_terminal.add_theme_font_size_override("normal_font_size", 12)
	adventure_terminal.add_theme_font_size_override("bold_font_size", 13)
	adventure_terminal.meta_clicked.connect(func(meta):
		_show_adventure_part(str(meta))
	)
	con_adventure.add_child(adventure_terminal)

	var btn_lic := _add_button(con_adventure, "License", Vector2(405, 410), Vector2(75, 30))
	btn_lic.pressed.connect(func():
		center_container(con_adventure_license)
		con_adventure_license.visible = true
		con_adventure_license.move_to_front()
	)

	var btn_ok := _add_button(con_adventure, "OK!", Vector2(490, 410), Vector2(75, 30))
	btn_ok.pressed.connect(func():
		center_container(con_confirm_leave_adventure)
		con_confirm_leave_adventure.visible = true
		con_confirm_leave_adventure.move_to_front()
	)

func _build_con_adventure_license() -> void:
	con_adventure_license = DraggableWindow.new()
	con_adventure_license.size = Vector2(550, 460)
	con_adventure_license.z_index = 100
	can_main.add_child(con_adventure_license)

	_add_label(con_adventure_license, "License", Vector2(15, 12), Vector2(200, 20), 16)

	var lbl_intro := _add_label(con_adventure_license, "Linux is Badass – The Adventure is licensed under CC BY-NC-SA 4.0:", Vector2(15, 40), Vector2(520, 20), 13)
	lbl_intro.add_theme_color_override("font_color", Color.WHITE)

	var link_lic := LinkButton.new()
	link_lic.text = "https://creativecommons.org/licenses/by-nc-sa/4.0/"
	link_lic.position = Vector2(15, 62)
	link_lic.add_theme_font_size_override("font_size", 13)
	link_lic.add_theme_color_override("font_color", Color.WHITE)
	link_lic.add_theme_color_override("font_hover_color", Color8(200, 200, 255))
	link_lic.uri = "https://creativecommons.org/licenses/by-nc-sa/4.0/"
	con_adventure_license.add_child(link_lic)

	var bg := ColorRect.new()
	bg.color = Color8(89, 131, 192)
	bg.position = Vector2(15, 90)
	bg.size = Vector2(520, 310)
	con_adventure_license.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(20, 95)
	scroll.size = Vector2(510, 300)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	con_adventure_license.add_child(scroll)

	var lbl_lic := Label.new()
	lbl_lic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_lic.custom_minimum_size = Vector2(490, 0)
	lbl_lic.add_theme_color_override("font_color", Color.WHITE)
	lbl_lic.add_theme_font_size_override("font_size", 11)
	if FileAccess.file_exists("res://license.txt"):
		lbl_lic.text = FileAccess.get_file_as_string("res://license.txt")
	else:
		lbl_lic.text = "Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)\nSee https://creativecommons.org/licenses/by-nc-sa/4.0/"
	scroll.add_child(lbl_lic)

	var btn_ok := _add_button(con_adventure_license, "OK!", Vector2(460, 410), Vector2(75, 30))
	btn_ok.pressed.connect(func():
		con_adventure_license.visible = false
	)

func _build_con_confirm_leave_adventure() -> void:
	con_confirm_leave_adventure = DraggableWindow.new()
	con_confirm_leave_adventure.size = Vector2(360, 180)
	con_confirm_leave_adventure.z_index = 110
	can_main.add_child(con_confirm_leave_adventure)

	_add_label(con_confirm_leave_adventure, "Leave Adventure", Vector2(15, 12), Vector2(330, 20), 13)

	var lbl_text := _add_label(con_confirm_leave_adventure, "Are you sure you want to leave\nLinux is Badass – The Adventure?", Vector2(15, 35), Vector2(330, 95), 13, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_text.add_theme_color_override("font_color", Color.WHITE)
	lbl_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var btn_yes := _add_button(con_confirm_leave_adventure, "Yes", Vector2(95, 130), Vector2(80, 30))
	btn_yes.pressed.connect(func():
		con_confirm_leave_adventure.visible = false
		con_adventure_license.visible = false
		con_adventure.visible = false
		unpause_game()
	)

	var btn_no := _add_button(con_confirm_leave_adventure, "No", Vector2(185, 130), Vector2(80, 30))
	btn_no.pressed.connect(func():
		con_confirm_leave_adventure.visible = false
	)

func _show_adventure_part(part_id: String) -> void:
	var data: Dictionary = ADVENTURE_PARTS.get(part_id, ADVENTURE_PARTS["part1"])
	var bb := "[b]=== %s ===[/b]\n\n%s\n\n" % [data["title"], data["body"]]
	for i in range(data["choices"].size()):
		var c: Array = data["choices"][i]
		bb += "[url=%s]> %d. %s[/url]\n" % [c[1], i + 1, c[0]]
	adventure_terminal.text = bb
	adventure_terminal.scroll_to_line(0)

const ADVENTURE_PARTS := {
	"part1": {
		"title": "Part 1",
		"body": "What follows is an old school, choose your own adventure style... adventure. As you read, you will be presented with choices of what to do next.\n\nIt's a pretty simple mechanic. If you don't get it, just pretend like you do. Or people will make fun of you on the Internet.\n\nAnd by \"people\", I mean me. And your mom.\n\n[Wooo! Worked in a \"mom\" joke!]\n\nI should also note that there is, most definitely, a \"right path\" to follow in this adventure. And I think you'll be smart enough to quickly figure out what that right path is. In fact, if you follow the right path the entire adventure is pretty quick, easy and pleasant. If you deviate from that path though, shit can get bad in a hurry.\n\nAnd, with that, we begin...\n\nOPERATING SYSTEM NOT FOUND\n\nThat's all. Just a black screen and those words, in pale white, on your gorgeous new 32\" LCD screen. At least you know your newly built computer is working. The RAM check passed and, apparently, you managed to shove the CPU into the right spot. That wasn't a foregone conclusion, so you're pretty psyched about that little victory.\n\nYou fold your arms across your chest and lean back, confidently, in your chair – smiling and slowly nod your head. You probably look badass right now. Like a young Charlton Heston after showing those damned dirty apes a what-for. The smile vanishes as the meaning of those bold, all-caps words slowly dawns on you: You had forgotten to get an Operating System to put on your new, glorious tower of a computer. Luckily, there's only a few real choices, right?",
		"choices": [
			["Choose Windows – turn to part 4", "part4"],
			["Choose MacOS – turn to part 5", "part5"],
			["Choose Linux – turn to part 6", "part6"],
			["Choose DOS – turn to part 2", "part2"]
		]
	},
	"part2": {
		"title": "Part 2",
		"body": "As luck would have it, you happen to have a few DOS floppies laying in a box right by your desk.\n\nWhy these floppies are in the box, and why the box is, itself, right next to your desk, would make for an interesting story. One involving old boxes filled with old computer crap. Pretty riveting stuff.\n\nAlso lucky: the fact that you had the foresight to install a floppy drive in your brand new PC.\n\nSure, floppies are outdated. But what if you \"needed to get some important files off a floppy sometime\" you thought to yourself. The guy down at your local Nerd Stuff, who helped you ring up the parts, made fun of you. Something about him never having seen one in person before. Who's laughing now, kid?\n\nYou slide the floppy into the disk drive and reboot.\n\nA:\\> SETUP.EXE\n\nThe letters are on the screen before you even knew what was happening. It's almost like... your fingers remember. They knew what you needed to type. \"It's good to be home\", you think to yourself – confident in your decision to just use DOS.\n\n\"What do I need a newer Operating System for anyway? DOS has everything I'd ever need, right?\" you say, rather loudly, to the empty room that was busy not giving a shit.\n\nThe Setup program finishes up, you reboot and your computer comes to rest at a C:\\>... when it dawns on you. You don't actually have any DOS software to run. Also you have no idea how to get online with DOS. The last time you did that was with an old 28.8 modem – and you don't have one of those.",
		"choices": [
			["Give up and install Windows – turn to part 4", "part4"],
			["Give up and install MacOS – turn to part 5", "part5"],
			["Regain your sanity and install Linux – turn to part 6", "part6"],
			["Stick to the plan and make DOS work – turn to part 3", "part3"]
		]
	},
	"part3": {
		"title": "Part 3",
		"body": "They didn't have any of those, newfangled graphical operating systems in the old days! DOS will do just fine!\n\nOh-ho! What's this? Out of the corner of your eye you spy a Commander Keen install floppy in the box. Looks like this is your lucky day! You slip the floppy in the disk drive, run the installer, and spend the rest of the afternoon enjoying the best that early 1990's gaming could offer. Around 6pm you realize that you would, in fact, like to have a modern web browser.",
		"choices": [
			["Give up and install Windows – turn to part 4", "part4"],
			["Give up and install MacOS – turn to part 5", "part5"],
			["Regain your sanity and install Linux – turn to part 6", "part6"]
		]
	},
	"part4": {
		"title": "Part 4",
		"body": "Just then, you are struck by a brilliant thought. \"Everyone uses Windows. I'll just install that.\"\n\nUnfortunately the most recent copy of Windows you have in your \"box of old computer crap\" is 3.1. And, as nostalgic as it might be to relive the early 1990's... you just can't bring yourself to install it. So, to the store it is!\n\nAfter perusing the aisles of your local computer store – and dodging no less than 37 blueshirted marauders, assaulting you with a declaration of \"Welcome to Nerd Stuff\" – you decide on just picking up a copy of Windows 8. The reason why you decide to buy Windows 8 may remain shrouded in mystery until the end of time... though it may have something to do with the fact that you wanted to use Windows... and that was the only version available.",
		"choices": [
			["Head home and install Windows – turn to part 7", "part7"],
			["Get some froyo – turn to part 8", "part8"]
		]
	},
	"part5": {
		"title": "Part 5",
		"body": "You head straight to the Apple Store to pick up a copy of Mac OS, confident in your, obviously amazing, decision.\n\n\"I'd like a copy of your finest MacOS,\" you declare, to the first Apple Store employee you find, with a ridiculous swagger that you instantly regret.\n\n\"MacOS is free,\" says the Apple dude. \"You already have it with your Mac. And updates are free now.\"\n\n\"But, can I buy a copy to do a fresh install?\"\n\nTurns out you can. So you do.",
		"choices": [
			["Time to head home and install this bad mamajama – turn to part 11", "part11"]
		]
	},
	"part6": {
		"title": "Part 6",
		"body": "After thinking it over, you decide to put Linux on your new behemoth. Really, you wondered why you even needed to think it over. Kind of an obvious choice really. You want a fast, cool looking system. Boom. Linux. Decision made.\n\nOnly one problem. You don't actually have any way to install Linux. And, with no working PC to download Linux, the options are pretty limited. Ah, but where there's a will there's a way. You hop in the car and head down to the college.\n\nThe college, you say? Yes. The college. You see, there's two things that you can find at every college on the planet – college girls and Linux CDs.\n\nYou head to the computer science department, walk into one of the labs, and begin to say \"Hey, anyone have any Linux distribution discs I can use?\" but only get as far as \"Hey, anyone ha\" when someone shoves a DVD into your hand with a penguin drawn onto the top with a purple highlighter.\n\nJust then a college girl strolls by. Not just any college girl... a NERDY college girl. Nay. College WOMAN. You begin to, mindlessly, move towards what, you are pretty sure, is the most amazing lady you've ever seen. She would love to go to Comic Con with you, all you need to do is ask.\n\nOf this you are sure.\n\nThe man who gave you the Linux DVD speaks, \"No, dude. Not yet. You're not ready.\"\n\nYou have no idea what he means by that. But he sounds like a mixture between Yoda and Ted \"Theodore\" Logan, so you go with it.",
		"choices": [
			["Celebrate with some froyo – turn to part 14", "part14"],
			["Head home and install Linux – turn to part 15", "part15"],
			["Throw the DVD in his face and install Windows – turn to part 4", "part4"],
			["Give up your dreams and buy a turtleneck – turn to part 5", "part5"],
			["Break the DVD, go home and install DOS – turn to part 2", "part2"]
		]
	},
	"part7": {
		"title": "Part 7",
		"body": "You get home, let Scruffy out to go potty, and set about installing Windows 8 on your beast of a PC.\n\n[It should be noted, at this point, that you, the reader, has no idea what \"Scruffy\" is. Nothing in the sentence above tells you what \"Scruffy\" is. You assume it is a dog, because its name is \"Scruffy\". You know what that is? That's racist. You are racist. What if it's a cat? Or a person with real person feelings. You also assume that \"Scruffy\" is a boy. Which also makes you sexist. You are a sexist, racist. Side note: \"Sexist, racist\" is not at all the same as \"Sexy, racy\". How weird is that?]\n\nAfter you let your dog back inside you plop yourself back at your desk and enjoy the final moments of the Windows 8 installer. It is glorious. The Windows 8 installer installs the shit out of Windows 8. Redmond should be proud. In fact, the installer is so excellent, a small tear develops in the corner of your eye – and you are suddenly compelled to write a nice letter to Microsoft.\n\n\"Dear Microsoft Guys,\nThank you for the Windows 8 installer and how it installs the shit out of Windows 8.\nSincerely, NAME REDACTED\"\n\nAs you finish spritzing your letter with just a dash of cologne (that's how Microsoft knows you care) the installer finishes its epic task (that being to install Windows 8 which, as has been previously discussed, it does the shit out of). First things first: time to install a better web browser!\n\nSo you click on the old Internet Explorer icon – taking a brief moment to marvel at how quickly it launched on your super duper new machine – and... there's no Internet connection. Why is there no Internet connection?\n\nTroubleshooting wizard? Huh? No. You can handle that on your own.\n\nLuckily, you're smarter than your average bear. You unplug the Ethernet cable from the back of your GENERIC BRAND VIDEO GAME CONSOLE and hook that up to your new PC tower. You know that connection works, you use it to play GAME ABOUT SHOOTING on the Internet with 12 year olds all the time.\n\nStill no dice. And that little troubleshooting wizard is really starting to piss you off.\n\nAfter much investigating (and swearing) you realize that Windows does not have the driver for your Ethernet card. So you'll need to go online to download it. Unfortunately you can't get online.\n\nBecause you don't already have the driver that lets you get online. Which sort of makes you want to punch a hobo.",
		"choices": [
			["Go to library and use their Internet – turn to part 9", "part9"],
			["Bag it. Try MacOS – turn to part 5", "part5"],
			["I bet Linux can access the Internet – turn to part 6", "part6"],
			["Who needs the Internet? Time for DOS! – turn to part 2", "part2"]
		]
	},
	"part8": {
		"title": "Part 8",
		"body": "You get some frozen yogurt. It is incredible. Because it is frozen yogurt. And that's how the universe works.",
		"choices": [
			["Home. Windows. Install. – turn to part 7", "part7"]
		]
	},
	"part9": {
		"title": "Part 9",
		"body": "Luckily you've got a USB flash drive ready. So you hop in the car and drive down to the library. It's only 3 blocks, but you're in a hurry here. No time for walking! You need Internet, man!\n\nI'm not going to bore you with the tale of how you utilized one of the public library computers to search for, and download, the driver for the Ethernet card you have in your PC. Suffice to say: it happened as you would expect. Except for the whole \"lifetime ban from ever setting foot in the library\" thing. That feels a bit excessive. I mean, that guy was mostly bald already.\n\n2 hours later, you return home, stick the flash drive in your tower and run the driver setup.exe.\n\nAt this point there is good news and bad news.\n\nThe Good News: You downloaded the wrong driver. Which means you still have no Internet.\n\nThe Bad News: You can't think of anyone nearby that you can beg to use their computer to download the right driver.",
		"choices": [
			["Head to the store and buy a new Ethernet card. – turn to part 10", "part10"],
			["There's always MacOS... – turn to part 5", "part5"],
			["Seriously. Internet. – turn to part 6", "part6"],
			["Who needs the Internet? Time for DOS! – turn to part 2", "part2"]
		]
	},
	"part10": {
		"title": "Part 10",
		"body": "Feeling defeated – and all alone in this cruel, cruel world – you head back to the local Nerd Stuff to buy a new network card. This may seem like a drastic move to some, but you are a man with needs. Specifically, you need Internet access so that you can download and install updates to your new PC all night long.\n\n\"Welcome to Nerd Stuff! Anything I can help you find?\" says the blue-shirted, happy man.\n\n\"I need a NIC.\"\n\n\"I'm sorry, what's that?\"\n\nYou smile. But deep inside you want this man to die. \"Ethernet card. I need an Ethernet card.\"\n\n\"Oh, no problem! Though you probably mean you want a wireless router...\"\n\nYou cut him off. \"No. Ethernet card.\"\n\n\"Totally understand. Let me show you what we've got. Ah! Here's a great 802.11...\"\n\nAgain. Cut him off. Because he's an idiot. \"No. Ethernet card.\"\n\n\"Hmm. I see. Hold one while I get someone from the computer department.\"\n\nAs the man heads off to find help, you finally allow yourself to breathe and begin hunting for your new network card. Unfortunately there seems to be only one option. And it is the exact same card you already have. You are, needless to say, both bummed and frustrated.\n\nJust then, inspiration strikes! You look around – like a super sneaky spy dude – to make sure nobody is looking. Then, acting as casually as possible, you pop open the box of the NIC. Which is harder to open than you'd think, what with all that tape on the end. The box now looks like it was chewed on by a Tauntaun.\n\nWhat's more... no CD inside. No driver. You just molested that poor box for nothing.\n\nYou casually place it back on the rack, angled so that the \"chewed on\" side is less visible, and try to decide what to do next.",
		"choices": [
			["Buy a copy of MacOS to install on your PC at home – turn to part 5", "part5"],
			["Just install Linux, already – turn to part 6", "part6"],
			["Hey, I heard DOS is pretty cool – turn to part 2", "part2"]
		]
	},
	"part11": {
		"title": "Part 11",
		"body": "You get home, plop yourself down at your desk, turn on the PC and stick the MacOS install DVD in the drive.\n\nAnd... it's... wait... something's not quite right...\n\nAbout 20 reboots later you come to a pretty major decision: This isn't working. Apparently MacOS doesn't like something about your PC. Huh. You'd love to do some quick research to figure out what the problem is... but, you know... no working PC.",
		"choices": [
			["Back to the Apple Store for help! – turn to part 12", "part12"],
			["Give up and try Windows – turn to part 4", "part4"],
			["Why are you not using Linux? – turn to part 6", "part6"],
			["Desperate enough for DOS? – turn to part 2", "part2"]
		]
	},
	"part12": {
		"title": "Part 12",
		"body": "You stroll into the Apple Store and head up to the first employee you see.\n\n\"Hey, I can't seem to get MacOS installed and I was hoping someone could,\" you get cut off before you can finish.\n\n\"Do you have an appointment?\" asks the snarky little man.\n\n\"Well. No. I really just had a quick question about which components are compatible with,\" again you get cut off.\n\n\"You'll need an appointment for the Genius Bar.\"\n\n...\n\nYou have no idea how to reply to what is, without a doubt, one of the single dumbest things you have ever heard. After, what seems like, several minutes of a stupidity-induced coma, you finally manage to reply. \"Soooo...\"\n\nThe man points to a big screen behind the \"Genius Bar\" – which, and this seems worth noting, looks just like a normal counter. \"Is your name on that screen?\"\n\nIt isn't. But, you have an idea.\n\n\"Hey, look over there!\"\n\nYou hustle over to one of the \"Geniuses\" and the \"Bar\" and quickly explain your issue before the little turd figures out your clever ruse.\n\n\"You can't install Mac OS on a PC! Bwahahahaha! Hey everyone! This guy is trying to use MacOS on a boring old PC! Bwahahaha!\" the genius laughs, the whole store joining in the gaiety.",
		"choices": [
			["Break down and buy a new Mac – turn to part 13", "part13"],
			["Just freaking install Windows – turn to part 4", "part4"],
			["L.I.N.U.X. – turn to part 6", "part6"]
		]
	},
	"part13": {
		"title": "Part 13",
		"body": "Your will broken and, since you are already at the Apple Store, you decide to buy a Mac. Not an expensive Mac, mind you. Just something, anything, that you can actually use to, you know, do computery things with.\n\nAfter selecting the cheapest Mac money can buy (which is still about twice as much as you built your PC for), and engaging in the full contact, mixed martial arts cage match that is required in order to decline Apple Care, you slowly head home. A defeated husk of a man.\n\nYour next few days actually go pretty well. You get your shiny, new Mac setup easily enough and things seem to mostly be working without too much hassle.\n\nAs the weeks and months roll on you become convinced that your Mac is superior hardware to all other hardware – and that Mac OS is doubly superior to all other Operating Systems. This conviction quickly turns into an annoying habit where, every time a friend mentions a computer problem, you snarkily suggest getting a Mac.\n\nYou die alone. With your Mac. Because nobody likes you.\n\nGame fucking over.",
		"choices": [
			["Play Again – return to part 1", "part1"]
		]
	},
	"part14": {
		"title": "Part 14",
		"body": "Holy CRAP that is good froyo! You resolve to enjoy froyo more often. With sprinkles. Hell yes. Sprinkles like a mother fucker!",
		"choices": [
			["Get home and install Linux – turn to part 15", "part15"]
		]
	},
	"part15": {
		"title": "Part 15",
		"body": "Computer on. Disc in. Boots right up. Even gives the option to test drive the system before installing it. How cool is that?\n\nSo you do the \"test drive\" just to be sure all of your hardware works – and it does – then you proceed to install to your hard drive. While the installer copies files around you decide to take advantage of the moment to take Scruffy for a walk.\n\nWhile walking in the late afternoon sun, you reflect on what a great decision you made that day.\n\nPlus you saw a hot, nerdy college girl. Yessir, life is good.\n\nBy the time you return home your system is finished installing. A quick reboot later and you've got a fully working system.\n\nKnock, knock, knock. What's that noise, you wonder? You resolve to check into it some day.\n\nKnock, knock, knock. What the hell is... Oh. Right.\n\nYou open the front door to find... the college girl. She smiles at you. You blurt out something along the lines of \"Hi I'm door\". She holds up two tickets to Comic Con.\n\nA man in a suit walks by on the sidewalk outside your home. He almost passes by, but then stops suddenly. \"Hey! Did you just install Linux?\"\n\n\"Uh-huh.\"\n\n\"Well, I'm looking for a new vice president to run my video game company. Interested?\"\n\n\"Uh-huh.\"\n\n\"Great! You start tomorrow! But don't come to work before 10am. That's when the breakfast pizza is delivered.\"\n\n\"Okay.\"\n\nThe girl of your dreams turns to you. \"Let's go to comic book and video game conventions together and have a very low-pressure relationship filled with lots and lots of uninhibited sex. Do you mind if I dress up like Princess Leia sometimes while we watch Star Wars in Machete Order?\"\n\n\"Nope.\"\n\nTHE END",
		"choices": [
			["Play Again – return to part 1", "part1"]
		]
	}
}