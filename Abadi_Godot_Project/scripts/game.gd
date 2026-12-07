extends Node2D

# Rural Life - integrated mobile 2.5D prototype
const SAVE_PATH := "user://rural_life_save.json"
const TILE_W := 112.0
const TILE_H := 56.0
const CROP_SELL_PRICE := 125
const EGG_PRICE := 45
const MILK_PRICE := 110
const ATLAS_CELL := 64

var player_pos := Vector2(0, 0)
var player_speed := 3.4
var money := 1200 # Coins
var diamonds := 0
var seeds := 12
var selected_crop := 0
var seed_stock := {"wheat":12, "corn":0, "pumpkin":0, "turnip":0}
var fertilizer := 4
var pesticide := 3
var compost := 4
var crop_pest: Array[int] = []
var crop_disease: Array[int] = []
var soil_quality: Array[int] = []
var crop_kind: Array[String] = []
var crop_fertilized: Array[bool] = []
var crop_quality: Array[int] = []
var farm_effects: Array[Dictionary] = []
var crop_catalog: Array[Dictionary] = [
    {"id":"wheat", "name":"گندم", "seasons":[0,2], "price":125, "yield":3, "growth":1.0},
    {"id":"corn", "name":"ذرت", "seasons":[1], "price":165, "yield":4, "growth":1.08},
    {"id":"pumpkin", "name":"کدو", "seasons":[2], "price":220, "yield":5, "growth":0.92},
    {"id":"turnip", "name":"شلغم", "seasons":[0,1,3], "price":105, "yield":3, "growth":1.18}
]
var harvest := 0
var harvest_stock: Dictionary = {"wheat":0, "corn":0, "pumpkin":0, "turnip":0}
var cargo_stock: Dictionary = {"wheat":0, "corn":0, "pumpkin":0, "turnip":0}
var fuel := 78.0
var day := 1
var clock := 8.0
var message := "به مزرعه خوش آمدی! نزدیک زمین برو و بذر بکار."
var message_time := 5.0
var selected_tool := "plant"
var in_vehicle := false
var truck_pos := Vector2(3.0, 2.0)
var truck_angle := 0.0
var truck_speed := 0.0
var vehicle_index := 0
var owned_vehicles: Array[int] = [0]
var vehicle_damage := 0.0
var cargo := 0
var carried_eggs := 0
var carried_milk := 0
var carried_wool := 0
var land_level := 0
var feed := 8
var daily_goal := 3000
var daily_earned := 0
var daily_reward_claimed := false
var market_price := CROP_SELL_PRICE
var completed_days := 0
var show_help := false
var shop_open := false
var reputation := 0
var mission_index := 0
var mission_progress := 0
var mission_reward_claimed := false
var anim_time := 0.0
var map_visible := false
var animal_bob := 0.0
var villager_pos := Vector2(7.0, -3.0)
var villager_target := Vector2(7.0, -3.0)
var villager_anim := 0.0
var villager_friendship := 0
var villager_last_chat_day := -1
var village_npcs: Array[Dictionary] = [
    {"name":"مریم", "position":Vector2(11.0, -10.0), "target":Vector2(11.0, -10.0), "season":-1, "color":Color("#a95f72"), "phase":0.4},
    {"name":"علی", "position":Vector2(1.0, 1.0), "target":Vector2(1.0, 1.0), "season":1, "color":Color("#4f7896"), "phase":1.7}
]
var engine_audio_player: AudioStreamPlayer
var engine_audio_playback: AudioStreamGeneratorPlayback
var engine_audio_phase := 0.0
const ENGINE_AUDIO_RATE := 22050.0
var mission_defs: Array[Dictionary] = [
    {"title":"اولین برداشت", "desc":"۱۲ واحد محصول برداشت کن", "target":12, "reward":900, "kind":"harvest"},
    {"title":"تاجر روستا", "desc":"۳۰۰۰ سکه از فروش به دست بیاور", "target":3000, "reward":1400, "kind":"sales"},
    {"title":"دامدار نمونه", "desc":"۵ محصول دامی جمع‌آوری کن", "target":5, "reward":1100, "kind":"animal"},
    {"title":"راننده حرفه‌ای", "desc":"با وانت به بازار برو و محصول بفروش", "target":1, "reward":1800, "kind":"delivery"}
]

var crop_cells: Array[Vector2i] = []
var crop_stage: Array[int] = []
var crop_timer: Array[float] = []
var watered: Array[bool] = []

var chickens := 0
var cows := 0
var sheep := 0
var eggs := 0
var milk := 0
var wool := 0
var animal_timer := 0.0
var animal_happiness := 55
var animals_petted_today := false
var traffic: Array[Dictionary] = []

var touch_move := Vector2.ZERO
var joystick_center := Vector2(105, 600)
var joystick_active := false
var action_button_rect := Rect2(1090, 620, 160, 76)
var save_button_rect := Rect2(1005, 18, 112, 48)
var daily_reward_rect := Rect2(575, 155, 390, 34)
var camera_offset := Vector2.ZERO
var ui_font: Font
var studio_font: Font
var title_font: Font
var world_atlas: Texture2D
var item_icons: Texture2D
var shop_services_view := false
var shop_animal_view := false
var shop_clothing_view := false
var character_gender := 0
var outfit_index := 0
var snow_cover := 0.0
var intro_active := true
var intro_phase := 0 # 0: studio logo, 1: cinematic transition, 2: game title
var intro_time := 0.0
var intro_prompt_visible := false

# Main flow and future online-ready architecture (server is intentionally not connected yet).
enum ScreenState { MAIN_MENU, PLAYING, SETTINGS, ABOUT, PAUSED, CHARACTER_SELECT }
enum GamePanel { NONE, INVENTORY, SHOP, JOURNAL, MAP, HOUSE, WAREHOUSE }
var active_panel: int = GamePanel.NONE
var screen_state: int = ScreenState.MAIN_MENU
var settings_return_state: int = ScreenState.MAIN_MENU
var has_save := false
var settings_quality := 2 # 0 low, 1 medium, 2 high
var settings_ui_scale := 1.0
var auto_save_timer := 0.0
var save_revision := 1
var save_schema_version := 14
var achievement_toast_title := ""
var achievement_toast_time := 0.0
var achievement_toast_queue: Array[String] = []
var last_save_time := ""
var buildings_owned: Array[String] = []
var house_level := 1
var house_inside := false
var house_tv_on := false
var house_fade := 0.0
var sleeping := false
var sleep_timer := 0.0
var warehouse_level := 1
var warehouse_stock: Dictionary = {"wheat":0, "corn":0, "pumpkin":0, "turnip":0}
var warehouse_batches: Dictionary = {"wheat":[], "corn":[], "pumpkin":[], "turnip":[]}
const WAREHOUSE_SHELF_LIFE := {"wheat":35, "corn":21, "pumpkin":42, "turnip":12}
var house_enter_rect := Rect2(635, 285, 250, 58)
var house_upgrade_rect := Rect2(365, 285, 250, 58)
var warehouse_upgrade_rect := Rect2(365, 525, 250, 42)
var house_exit_rect := Rect2(430, 590, 170, 52)
var house_tv_rect := Rect2(625, 590, 170, 52)
var house_sleep_rect := Rect2(820, 590, 170, 52)
var order_index := 0
var order_progress := 0
var vehicle_engine_level := 0
var vehicle_capacity_level := 0
var vehicle_fuel_level := 0
var tutorial_step := 0
var tutorial_completed := false

# Weather and achievement progression (local now; cloud sync will be added in the server phase).
var weather_state := 0 # 0 sunny, 1 cloudy, 2 rainy
var lifetime_harvested := 0
var lifetime_sales := 0
var achievements_visible := false
var achievement_claimed: Array[bool] = [false, false, false, false, false, false]
var achievement_button_rect := Rect2(278, 305, 120, 42)
var achievement_defs: Array[Dictionary] = [
    {"title":"دانه امید", "desc":"۳۰ محصول برداشت کن", "reward":500, "kind":"harvest", "target":30},
    {"title":"اولین معامله", "desc":"۵۰۰۰ سکه فروش ثبت کن", "reward":700, "kind":"sales", "target":5000},
    {"title":"دامدار کوچک", "desc":"۳ حیوان پرورش بده", "reward":600, "kind":"animals", "target":3},
    {"title":"ناوگان روستا", "desc":"۳ خودروی متفاوت بخر", "reward":1200, "kind":"vehicles", "target":3},
    {"title":"آشنای آبادی", "desc":"اعتبار روستا را به ۳۰ برسان", "reward":900, "kind":"reputation", "target":30},
    {"title":"سازنده آینده", "desc":"هر دو ساختمان توسعه‌ای را بساز", "reward":1800, "kind":"buildings", "target":2}
]
const TUTORIAL_STEPS := [
    {"id":"plant", "text":"قدم اول: نزدیک زمین شو و یک بذر بکار."},
    {"id":"water", "text":"قدم دوم: محصول کاشته‌شده را آبیاری کن."},
    {"id":"harvest", "text":"قدم سوم: پس از رشد محصول، آن را برداشت کن."},
    {"id":"load", "text":"قدم چهارم: سوار وانت شو و محصول را بارگیری کن."},
    {"id":"sell", "text":"قدم آخر: به بازار برو و محصولت را بفروش."}
]
var order_defs: Array[Dictionary] = [
    {"name":"سفارش سبزی‌فروش", "kind":"crop", "target":12, "reward":1800},
    {"name":"تأمین لبنیات", "kind":"milk", "target":8, "reward":2600},
    {"name":"تخم‌مرغ برای نانوایی", "kind":"egg", "target":10, "reward":2200},
    {"name":"بار بزرگ بازار", "kind":"crop", "target":25, "reward":4200}
]
var menu_start_rect := Rect2(440, 300, 400, 64)
var menu_continue_rect := Rect2(440, 380, 400, 64)
var menu_settings_rect := Rect2(440, 460, 190, 58)
var menu_about_rect := Rect2(650, 460, 190, 58)
var menu_back_rect := Rect2(440, 570, 400, 56)
var gender_male_rect := Rect2(350, 330, 250, 90)
var gender_female_rect := Rect2(680, 330, 250, 90)
var clothing_rect := Rect2(635, 510, 250, 36)
var outfit_rects: Array[Rect2] = [Rect2(350, 270, 165, 130), Rect2(535, 270, 165, 130), Rect2(720, 270, 165, 130)]
var setting_quality_rect := Rect2(340, 235, 600, 58)
var setting_ui_rect := Rect2(340, 315, 600, 58)
var pause_button_rect := Rect2(1160, 18, 100, 48)
var map_button_rect := Rect2(18, 305, 120, 42)
var help_button_rect := Rect2(148, 305, 120, 42)
var quick_refuel_rect := Rect2(1080, 545, 78, 42)
var quick_repair_rect := Rect2(1165, 545, 80, 42)
var tool_plant_rect := Rect2(360, 626, 50, 58)
var tool_water_rect := Rect2(416, 626, 50, 58)
var tool_harvest_rect := Rect2(472, 626, 50, 58)
var tool_fertilize_rect := Rect2(528, 626, 50, 58)
var tool_spray_rect := Rect2(584, 626, 50, 58)
var tool_compost_rect := Rect2(640, 626, 50, 58)
var tool_crop_rect := Rect2(-500, -500, 1, 1)
var quick_order_rect := Rect2(700, 630, 105, 58)
var quick_upgrade_rect := Rect2(815, 630, 85, 58)
var quick_shop_rect := Rect2(350, 555, 120, 48)
var quick_animal_rect := Rect2(480, 555, 120, 48)
var quick_land_rect := Rect2(610, 555, 120, 48)
var quick_build_rect := Rect2(740, 555, 120, 48)
var quick_vehicle_rect := Rect2(870, 555, 120, 48)
var bag_button_rect := Rect2(255, 630, 100, 58)
var village_button_rect := Rect2(840, 630, 110, 58)
var journal_button_rect := Rect2(-500, -500, 1, 1)
var world_map_button_rect := Rect2(-500, -500, 1, 1)
var vehicle_toggle_rect := Rect2(1080, 555, 170, 48)
var panel_rect := Rect2(320, 130, 640, 470)
var panel_close_rect := Rect2(900, 143, 42, 42)
var shop_supplies_rect := Rect2(365, 225, 250, 62)
var shop_animal_rect := Rect2(635, 225, 250, 62)
var shop_chicken_rect := Rect2(350, 285, 185, 150)
var shop_cow_rect := Rect2(555, 285, 185, 150)
var shop_sheep_rect := Rect2(760, 285, 185, 150)
var shop_land_rect := Rect2(365, 300, 250, 62)
var shop_building_rect := Rect2(635, 300, 250, 62)
var shop_vehicle_rect := Rect2(365, 375, 250, 62)
var shop_order_rect := Rect2(635, 375, 250, 62)
var shop_refuel_rect := Rect2(365, 450, 250, 62)
var shop_repair_rect := Rect2(635, 450, 250, 55)
var shop_upgrade_rect := Rect2(365, 510, 250, 36)
var shop_back_to_items_rect := Rect2(365, 550, 520, 36)
var shop_item_rects: Array[Rect2] = []
var journal_reward_rect := Rect2(365, 465, 250, 55)
var journal_order_rect := Rect2(635, 465, 250, 55)
var journal_achievement_rect := Rect2(365, 535, 250, 45)
var journal_help_rect := Rect2(635, 535, 250, 45)

var vehicles: Array[Dictionary] = [
    {"name":"پیکان وانت", "price":0, "speed":3.0, "capacity":18, "fuel":78.0, "color":Color("#b8c2c5")},
    {"name":"مزدا ۲۰۰۰", "price":18000, "speed":4.0, "capacity":26, "fuel":90.0, "color":Color("#527e9b")},
    {"name":"نیسان زامیاد", "price":32000, "speed":3.2, "capacity":42, "fuel":110.0, "color":Color("#d5a33e")},
    {"name":"تویوتا هایلوکس", "price":65000, "speed":5.0, "capacity":30, "fuel":95.0, "color":Color("#557e4e")},
    {"name":"GMC", "price":0, "diamonds":12, "speed":4.2, "capacity":55, "fuel":130.0, "color":Color("#7e5350")}
]

func _ready() -> void:
    _ensure_input_actions()
    ui_font = ThemeDB.fallback_font
    studio_font = load("res://assets/fonts/InterDisplay-BoldItalic.otf")
    # Nastaliq is used as a more expressive, handwritten-style display face for the title.
    title_font = load("res://assets/fonts/NotoNastaliqUrdu-Bold.ttf")
    world_atlas = load("res://assets/generated/abadi_world_atlas.png") as Texture2D
    item_icons = load("res://assets/generated/abadi_item_icons.svg") as Texture2D
    _setup_engine_audio()
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    _make_farm()
    _load_settings()
    _make_traffic()
    has_save = FileAccess.file_exists(SAVE_PATH)
    _load_game()
    screen_state = ScreenState.MAIN_MENU
    queue_redraw()


func _ensure_input_actions() -> void:
    var mapping := {
        "move_up": [KEY_W, KEY_UP],
        "move_down": [KEY_S, KEY_DOWN],
        "move_left": [KEY_A, KEY_LEFT],
        "move_right": [KEY_D, KEY_RIGHT]
    }
    for action in mapping:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        for keycode in mapping[action]:
            var event := InputEventKey.new()
            event.physical_keycode = keycode
            if not InputMap.action_has_event(action, event):
                InputMap.action_add_event(action, event)

func _make_farm() -> void:
    # Keep planted crops intact when the player expands the farm.
    var saved: Dictionary = {}
    for i in range(crop_cells.size()):
        saved[Vector2i(crop_cells[i])] = {"stage": crop_stage[i], "timer": crop_timer[i], "watered": watered[i], "kind": crop_kind[i], "fertilized": crop_fertilized[i], "quality": crop_quality[i], "pest": crop_pest[i], "disease": crop_disease[i], "soil": soil_quality[i]}
    crop_cells.clear()
    crop_stage.clear()
    crop_timer.clear()
    watered.clear()
    crop_kind.clear()
    crop_fertilized.clear()
    crop_quality.clear()
    crop_pest.clear()
    crop_disease.clear()
    soil_quality.clear()
    var rows := 3 + land_level
    var cols := 4 + land_level * 2
    for y in range(-1, rows - 1):
        for x in range(-2, cols - 2):
            var cell := Vector2i(x, y)
            var state: Dictionary = saved.get(cell, {"stage":0, "timer":0.0, "watered":false})
            crop_cells.append(cell)
            crop_stage.append(int(state["stage"]))
            crop_timer.append(float(state["timer"]))
            watered.append(bool(state["watered"]))
            crop_kind.append(str(state.get("kind", "")))
            crop_fertilized.append(bool(state.get("fertilized", false)))
            crop_quality.append(int(state.get("quality", 1)))
            crop_pest.append(int(state.get("pest", 0)))
            crop_disease.append(int(state.get("disease", 0)))
            soil_quality.append(int(state.get("soil", 70)))

func _make_traffic() -> void:
    traffic.clear()
    var traffic_count := 2 if settings_quality == 0 else (3 if settings_quality == 1 else 4)
    for i in range(traffic_count):
        traffic.append({"x":-8.0 + float(i) * 5.0, "dir":1.0 if i % 2 == 0 else -1.0, "speed":1.0 + float(i % 3) * 0.35, "color":[Color("#a84f3e"),Color("#e0c65c"),Color("#527a9a"),Color("#d9d5c7")][i]})

func _current_vehicle() -> Dictionary:
    return vehicles[vehicle_index]

func _vehicle_capacity() -> int:
    return int(_current_vehicle().get("capacity", 18)) + vehicle_capacity_level * 8

func _vehicle_fuel_capacity() -> float:
    return float(_current_vehicle().get("fuel", 78.0)) + float(vehicle_fuel_level) * 8.0

func _tutorial_event(event_id: String) -> void:
    if tutorial_completed or tutorial_step >= TUTORIAL_STEPS.size():
        return
    if str(TUTORIAL_STEPS[tutorial_step]["id"]) != event_id:
        return
    tutorial_step += 1
    if tutorial_step >= TUTORIAL_STEPS.size():
        tutorial_completed = true
        _say("آموزش اولیه تمام شد؛ حالا آبادی را به سلیقه خودت بساز!")
    else:
        _say("آفرین! " + str(TUTORIAL_STEPS[tutorial_step]["text"]))

func _process(delta: float) -> void:
    anim_time += delta
    _update_engine_audio()
    var previous_toast_time := achievement_toast_time
    achievement_toast_time = maxf(0.0, achievement_toast_time - delta)
    if previous_toast_time > 0.0 and achievement_toast_time <= 0.0 and not achievement_toast_queue.is_empty():
        _show_next_achievement_toast()
    house_fade = maxf(0.0, house_fade - delta * 2.0)
    animal_bob = sin(anim_time * 3.2) * 2.0
    villager_anim += delta
    for effect_index in range(farm_effects.size() - 1, -1, -1):
        farm_effects[effect_index]["age"] = float(farm_effects[effect_index]["age"]) + delta
        if float(farm_effects[effect_index]["age"]) >= float(farm_effects[effect_index]["duration"]):
            farm_effects.remove_at(effect_index)
    if intro_active:
        intro_time += delta
        if intro_phase == 0 and intro_time >= 3.7:
            intro_phase = 1
            intro_time = 0.0
        elif intro_phase == 1 and intro_time >= 1.15:
            intro_phase = 2
            intro_time = 0.0
        elif intro_phase == 2 and intro_time >= 4.0:
            intro_prompt_visible = true
        queue_redraw()
        return
    # The in-game pause menu and its settings screen do not stop the farm clock.
    # Main menu / title / standalone settings screens still keep the simulation idle.
    var continue_world_time := screen_state == ScreenState.PLAYING or screen_state == ScreenState.PAUSED or (screen_state == ScreenState.SETTINGS and settings_return_state == ScreenState.PAUSED)
    if not continue_world_time:
        queue_redraw()
        return
    if sleeping:
        sleep_timer += delta
        if sleep_timer >= 1.8:
            _finish_sleep()
        queue_redraw()
        return
    if _season_index() == 3:
        snow_cover = clampf(snow_cover + delta * (0.012 if weather_state == 2 else 0.004), 0.0, 1.0)
    else:
        snow_cover = maxf(0.0, snow_cover - delta * 0.012)
    var gameplay_controls_enabled := screen_state == ScreenState.PLAYING and not house_inside
    _check_achievements()
    auto_save_timer += delta
    if auto_save_timer >= 45.0:
        auto_save_timer = 0.0
        _save_game_silent()
    clock += delta * 0.035
    if clock < 10.0:
        villager_target = Vector2(7.0, -3.0) # market in the morning
    elif clock < 15.0:
        villager_target = Vector2(1.0, 1.0) # fields around midday
    else:
        villager_target = Vector2(-4.0, -2.0) # home before night
    villager_pos = villager_pos.move_toward(villager_target, delta * 0.72)
    _update_village_npcs(delta)
    if clock >= 20.0:
        clock = 6.0
        var previous_season := _season_index()
        day += 1
        completed_days += 1
        var season_changed := _season_index() != previous_season
        if not animals_petted_today:
            animal_happiness = maxi(20, animal_happiness - 8)
        animals_petted_today = false
        daily_earned = 0
        daily_reward_claimed = false
        daily_goal = 3000 + (day - 1) * 500
        if buildings_owned.has("inn"):
            reputation += 2
        market_price = clampi(CROP_SELL_PRICE + int(sin(float(day) * 1.7) * 35.0) + (day % 4) * 8, 75, 190)
        _set_daily_weather()
        if day > 1 and (day - 1) % 7 == 0:
            diamonds += 1
        _say("روز تازه شروع شد؛ هوا %s، قیمت بازار %d و هدف فروش %d سکه است." % [_weather_name(), market_price, daily_goal])
        if season_changed:
            _on_season_changed()
        _advance_crop_health()
        _advance_warehouse_spoilage()

    var move := Vector2.ZERO
    if gameplay_controls_enabled:
        move = Vector2(
            Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
            Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
        )
        if touch_move.length() > 0.12:
            move = touch_move
        if move.length() > 1.0:
            move = move.normalized()

    if in_vehicle:
        if fuel > 0.0 and move.length() > 0.05:
            var spec := _current_vehicle()
            truck_angle += move.x * delta * 1.65
            var forward := Vector2(sin(truck_angle), cos(truck_angle))
            truck_speed = move.y * (float(spec["speed"]) + vehicle_engine_level * 0.45) * (1.0 - vehicle_damage * 0.006)
            truck_pos += forward * truck_speed * delta
            fuel = maxf(0.0, fuel - delta * (0.08 + absf(truck_speed) * 0.018) * (1.0 - vehicle_fuel_level * 0.12))
            if absf(truck_pos.x) > 13.0 or absf(truck_pos.y) > 10.0:
                truck_pos = truck_pos.clamp(Vector2(-12,-9), Vector2(12,9))
                vehicle_damage = minf(100.0, vehicle_damage + 4.0)
                _say("به مانع برخورد کردی؛ خودرو آسیب دید.")
        else:
            truck_speed = move_toward(truck_speed, 0.0, delta * 5.0)
    else:
        player_pos += move * player_speed * delta

    for i in range(crop_stage.size()):
        if crop_stage[i] > 0 and crop_stage[i] < 3:
            var growth_bonus := _season_growth_multiplier()
            if buildings_owned.has("greenhouse"):
                growth_bonus = maxf(growth_bonus, 1.25)
            var crop_data: Dictionary = _crop_data(crop_kind[i])
            var seasonal_factor := _crop_season_factor(crop_kind[i])
            if buildings_owned.has("greenhouse"):
                seasonal_factor = maxf(seasonal_factor, 1.0)
            growth_bonus *= float(crop_data["growth"]) * seasonal_factor
            growth_bonus *= 0.75 + float(soil_quality[i]) / 400.0
            growth_bonus *= 1.0 - float(crop_pest[i]) * 0.09 - float(crop_disease[i]) * 0.14
            if crop_fertilized[i]: growth_bonus *= 1.12
            if weather_state == 1:
                growth_bonus *= 0.9
            elif weather_state == 2:
                growth_bonus *= 1.18
                watered[i] = true
            crop_timer[i] += delta * (1.45 if watered[i] else 1.0) * growth_bonus
            if crop_timer[i] >= 22.0:
                crop_timer[i] = 0.0
                crop_stage[i] += 1
                watered[i] = false

    animal_timer += delta
    if animal_timer >= 35.0:
        animal_timer = 0.0
        _produce_animal_goods()

    for car in traffic:
        car["x"] = float(car["x"]) + float(car["dir"]) * float(car["speed"]) * delta
        if float(car["x"]) > 13.0:
            car["x"] = -13.0
        elif float(car["x"]) < -13.0:
            car["x"] = 13.0

    if message_time > 0.0:
        message_time -= delta
    queue_redraw()

func _draw() -> void:
    if intro_active:
        _draw_cinematic_intro()
        return
    if screen_state != ScreenState.PLAYING:
        _draw_menu_screen()
        return
    var center := get_viewport_rect().size * 0.5
    camera_offset = center - _iso(truck_pos if in_vehicle else player_pos)
    _draw_world()
    if house_inside:
        _draw_house_interior()
    if house_fade > 0.0:
        draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.01, 0.02, 0.015, house_fade * 0.7), true)
    _draw_hud()
    _draw_touch_controls()

func _draw_day_night_overlay() -> void:
    # Full-scene color grading follows the clock, with a warm dawn and cool night.
    var view := get_viewport_rect().size
    var dawn := clampf(1.0 - absf(clock - 6.5) / 2.2, 0.0, 1.0)
    var dusk := clampf(1.0 - absf(clock - 18.0) / 2.8, 0.0, 1.0)
    var night := 0.0
    if clock < 5.5:
        night = clampf((5.5 - clock) / 2.0, 0.0, 1.0)
    elif clock > 19.0:
        night = clampf((clock - 19.0) / 2.5, 0.0, 1.0)
    var vignette := 0.055 + night * 0.045
    draw_rect(Rect2(Vector2.ZERO, Vector2(view.x, 18)), Color(0.025, 0.045, 0.035, vignette), true)
    draw_rect(Rect2(Vector2(0, view.y - 22), Vector2(view.x, 22)), Color(0.025, 0.045, 0.035, vignette), true)
    draw_rect(Rect2(Vector2.ZERO, Vector2(18, view.y)), Color(0.025, 0.045, 0.035, vignette), true)
    draw_rect(Rect2(Vector2(view.x - 18, 0), Vector2(18, view.y)), Color(0.025, 0.045, 0.035, vignette), true)
    if dawn > 0.01:
        draw_rect(Rect2(Vector2.ZERO, view), Color(1.0, 0.68, 0.36, dawn * 0.075), true)
    if dusk > 0.01:
        draw_rect(Rect2(Vector2.ZERO, view), Color(0.94, 0.43, 0.22, dusk * 0.11), true)
    # Subtle sun shafts and a soft halo add depth without obscuring pixel art.
    if night < 0.35 and weather_state == 0:
        var sun_x := view.x * (0.18 + clampf(clock / 24.0, 0.0, 1.0) * 0.64)
        var sun_y := view.y * (0.16 + 0.08 * sin(clock / 24.0 * TAU))
        var sun_alpha := 0.045 * (1.0 - night)
        draw_circle(Vector2(sun_x, sun_y), 92.0, Color(1.0, 0.88, 0.58, sun_alpha * 0.22))
        draw_circle(Vector2(sun_x, sun_y), 48.0, Color(1.0, 0.91, 0.68, sun_alpha * 0.28))
        for ray in range(5):
            var start := Vector2(sun_x - 120.0 + float(ray) * 18.0, sun_y + 20.0)
            var finish := start + Vector2(-95.0 + float(ray) * 48.0, view.y * 0.9)
            draw_line(start, finish, Color(1.0, 0.87, 0.61, sun_alpha * 0.16), 18.0, true)
    if night > 0.01:
        draw_rect(Rect2(Vector2.ZERO, view), Color(0.025, 0.055, 0.13, night * 0.38), true)
        var house_point := _world_point(Vector2(-4, -2))
        # Warm windows and doorway glow create a welcoming village at night.
        draw_circle(house_point + Vector2(0, -20), 54.0, Color(1.0, 0.66, 0.28, night * 0.055))
        draw_circle(house_point + Vector2(0, -26), 25.0, Color(1.0, 0.72, 0.34, night * 0.12))
        draw_circle(house_point + Vector2(0, -26), 9.0, Color(1.0, 0.82, 0.52, night * 0.24))
        if night > 0.35:
            var star_count := 6 if settings_quality == 0 else (12 if settings_quality == 1 else 18)
            for i in range(star_count):
                var sx := fposmod(float(i) * 137.0 + float(i % 4) * 29.0, view.x)
                var sy := fposmod(float(i) * 83.0 + float(i % 5) * 17.0, view.y * 0.72)
                var twinkle := 0.35 + 0.65 * absf(sin(anim_time * 1.7 + float(i)))
                draw_rect(Rect2(Vector2(sx, sy), Vector2(2, 2)), Color(0.98, 0.87, 0.62, night * twinkle * 0.72), true)
            # Fireflies drift in small, independent arcs above the grass.
            var firefly_count := 3 if settings_quality == 0 else (6 if settings_quality == 1 else 9)
            for i in range(firefly_count):
                var fx := fposmod(float(i) * 151.0 + sin(anim_time * 0.8 + float(i)) * 25.0, view.x)
                var fy := fposmod(float(i) * 97.0 + cos(anim_time * 0.65 + float(i) * 1.7) * 20.0, view.y)
                var glow := 0.35 + 0.65 * absf(sin(anim_time * 2.2 + float(i)))
                draw_circle(Vector2(fx, fy), 5.0, Color(0.91, 0.89, 0.43, night * glow * 0.10))
                draw_rect(Rect2(Vector2(fx - 1, fy - 1), Vector2(3, 3)), Color(1.0, 0.96, 0.57, night * glow * 0.8), true)

func _draw_cinematic_intro() -> void:
    var size := get_viewport_rect().size
    var center := size * 0.5
    var dark := Color("#07110f")
    draw_rect(Rect2(Vector2.ZERO, size), dark)

    # Film-like moving light and fine dust particles.
    var sweep := fposmod(anim_time * 150.0, size.x + 500.0) - 250.0
    for i in range(7):
        var x := sweep - float(i) * 24.0
        draw_line(Vector2(x, 0), Vector2(x - 170, size.y), Color(0.82, 0.66, 0.31, 0.025), 18.0 - float(i) * 1.7)
    var particle_count := 12 if settings_quality == 0 else (22 if settings_quality == 1 else 34)
    for i in range(particle_count):
        var px := fposmod(float(i) * 173.0 + anim_time * (14.0 + float(i % 5) * 4.0), size.x)
        var py := fposmod(float(i) * 97.0 + sin(anim_time * 0.8 + float(i)) * 38.0, size.y)
        var alpha := 0.12 + 0.18 * absf(sin(anim_time * 1.6 + float(i)))
        draw_circle(Vector2(px, py), 1.0 + float(i % 3) * 0.45, Color(1.0, 0.82, 0.48, alpha))

    # Fine cinematic frame.
    var inset := 34.0
    var frame_color := Color(0.73, 0.57, 0.27, 0.34)
    draw_rect(Rect2(Vector2(inset, inset), size - Vector2(inset * 2.0, inset * 2.0)), frame_color, false, 1.2)
    var corner := 24.0
    for c in [Vector2(inset, inset), Vector2(size.x-inset, inset), Vector2(inset, size.y-inset), Vector2(size.x-inset, size.y-inset)]:
        var sx := 1.0 if c.x < center.x else -1.0
        var sy := 1.0 if c.y < center.y else -1.0
        draw_line(c, c + Vector2(corner*sx, 0), Color("#c9a45b"), 2.0)
        draw_line(c, c + Vector2(0, corner*sy), Color("#c9a45b"), 2.0)

    if intro_phase == 0:
        var t := clampf(intro_time / 2.5, 0.0, 1.0)
        var fade := _smooth_fade(t)
        var scale := 0.92 + 0.08 * fade + sin(anim_time * 1.5) * 0.008
        var word := "ZARIN STUDIO"
        var font_size := int(64.0 * scale)
        var width := size.x * 0.88
        if studio_font != null:
            var measured := studio_font.get_string_size(word, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size).x
            var pos := Vector2((size.x - measured) * 0.5, center.y + 20.0)
            draw_string(studio_font, pos + Vector2(0, 3), word, HORIZONTAL_ALIGNMENT_LEFT, -1, _ui_font_size(font_size), Color(0.55,0.35,0.12,fade*0.35))
            draw_string(studio_font, pos, word, HORIZONTAL_ALIGNMENT_LEFT, -1, _ui_font_size(font_size), Color(0.96,0.79,0.43,fade))
        draw_line(Vector2(center.x-150, center.y+54), Vector2(center.x+150, center.y+54), Color(0.83,0.66,0.34,fade*0.75), 1.5)
        var sub := "A WORLD BUILT FROM THE GROUND UP"
        draw_string(ui_font, Vector2(0, center.y+91), sub, HORIZONTAL_ALIGNMENT_CENTER, size.x, _ui_font_size(14), Color(0.79,0.77,0.68,fade*0.72))
    elif intro_phase == 1:
        var t := clampf(intro_time / 1.15, 0.0, 1.0)
        var alpha := sin(t * PI)
        draw_circle(center, 70.0 + t * 560.0, Color(0.93,0.72,0.34,0.035 * alpha))
        draw_circle(center, 26.0 + t * 210.0, Color(1.0,0.88,0.58,0.10 * alpha))
        draw_rect(Rect2(Vector2.ZERO, size), Color(0.96,0.80,0.48,0.12*alpha))
    else:
        var t := clampf(intro_time / 2.7, 0.0, 1.0)
        var fade := _smooth_fade(t)
        var scale := 0.82 + 0.18 * fade + sin(anim_time * 1.25) * 0.006
        var title_size := int(116.0 * scale)
        var title_text := "آبادی"
        if title_font != null:
            # Layered soft glow gives the calligraphic title a fantasy-like, hand-inked presence.
            draw_string(title_font, Vector2(0, center.y + 36), title_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, _ui_font_size(title_size + 8), Color(0.78,0.49,0.18,fade*0.16))
            draw_string(title_font, Vector2(0, center.y + 30), title_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, _ui_font_size(title_size + 3), Color(0.96,0.76,0.40,fade*0.38))
            draw_string(title_font, Vector2(0, center.y + 24), title_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, _ui_font_size(title_size), Color(1.0,0.91,0.68,fade))
        # Decorative ink strokes and a small gold ornament.
        var line_y := center.y + 95.0
        var line_w := 90.0 + fade * 115.0
        draw_line(Vector2(center.x-line_w, line_y), Vector2(center.x-34, line_y-5), Color(0.82,0.63,0.31,fade*0.9), 2.0)
        draw_line(Vector2(center.x+34, line_y-5), Vector2(center.x+line_w, line_y), Color(0.82,0.63,0.31,fade*0.9), 2.0)
        draw_circle(center, 3.0, Color(1.0,0.83,0.48,fade))
        draw_string(ui_font, Vector2(0, center.y+145), "اینجا زندگی با طلوع خورشید آغاز می‌شود", HORIZONTAL_ALIGNMENT_CENTER, size.x, _ui_font_size(22), Color(0.91,0.86,0.73,fade*0.9))
        if intro_prompt_visible:
            var pulse := 0.55 + 0.35 * sin(anim_time * 3.0)
            draw_string(ui_font, Vector2(0, size.y-72), "برای ورود به آبادی لمس کن", HORIZONTAL_ALIGNMENT_CENTER, size.x, _ui_font_size(20), Color(1.0,0.86,0.56,pulse))

func _draw_menu_screen() -> void:
    var size := get_viewport_rect().size
    var center := size * 0.5
    draw_rect(Rect2(Vector2.ZERO, size), Color("#07110f"))
    # Dimmed illustrated farm landscape behind the menu.
    draw_colored_polygon(PackedVector2Array([Vector2(0, 420), Vector2(250, 350), Vector2(520, 430), Vector2(820, 345), Vector2(1280, 420), Vector2(1280, 720), Vector2(0, 720)]), Color("#10251b"))
    draw_colored_polygon(PackedVector2Array([Vector2(0, 520), Vector2(260, 455), Vector2(520, 520), Vector2(840, 445), Vector2(1280, 530), Vector2(1280, 720), Vector2(0, 720)]), Color("#183323"))
    # Illustrated starter crop rows replace the old tree-and-bush backdrop.
    for row in range(3):
        var field_y := 470.0 + float(row) * 55.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(55, field_y), Vector2(320, field_y - 42),
            Vector2(470, field_y + 5), Vector2(205, field_y + 52)
        ]), Color("#5a4930"))
        for plant in range(6):
            var plant_x := 92.0 + float(plant) * 42.0 + float(row) * 12.0
            var plant_y := field_y + 4.0 - float(plant) * 6.0
            draw_line(Vector2(plant_x, plant_y), Vector2(plant_x + 2, plant_y - 24), Color("#9cb96c"), 3)
            draw_line(Vector2(plant_x + 2, plant_y - 18), Vector2(plant_x - 8, plant_y - 24), Color("#c2bd72"), 3)
            draw_line(Vector2(plant_x + 2, plant_y - 18), Vector2(plant_x + 11, plant_y - 27), Color("#c2bd72"), 3)
    _draw_atlas_sprite(Vector2i(2, 1), Vector2(1125, 455), Vector2(205, 200), Color(0.78, 0.87, 0.77, 0.78))
    _draw_atlas_sprite(Vector2i(3, 1), Vector2(1045, 610), Vector2(150, 135), Color(0.72, 0.82, 0.72, 0.72))
    _draw_atlas_sprite(Vector2i(3, 2), Vector2(190, 620), Vector2(150, 105), Color(0.76, 0.86, 0.85, 0.82))

    var menu_particles := 7 if settings_quality == 0 else (12 if settings_quality == 1 else 18)
    for i in range(menu_particles):
        var x := fposmod(float(i) * 91.0 + anim_time * (8.0 + float(i % 4) * 2.0), size.x)
        var y := fposmod(float(i) * 53.0 + sin(anim_time + float(i)) * 30.0, size.y)
        draw_circle(Vector2(x, y), 1.0 + float(i % 3) * 0.4, Color(0.86, 0.70, 0.40, 0.16))

    draw_rect(Rect2(28, 28, size.x - 56, size.y - 56), Color(0.72, 0.56, 0.29, 0.35), false, 1.4)
    if screen_state == ScreenState.MAIN_MENU:
        draw_rect(Rect2(395, 270, 490, 280), Color(0.025, 0.055, 0.043, 0.82), true)
        draw_rect(Rect2(395, 270, 490, 280), Color(0.78, 0.63, 0.35, 0.62), false, 1.3)
        _center_text("آبادی", Vector2(0, 175), 76, Color("#f5d994"))
        _center_text("ABADI  |  ZARIN STUDIO", Vector2(0, 225), 22, Color("#d9c18a"))
        _menu_button(menu_start_rect, "شروع بازی جدید", Color("#315c45"))
        _menu_button(menu_continue_rect, "ادامه بازی" if has_save else "هنوز ذخیره‌ای وجود ندارد", Color("#35483d" if has_save else "#252f2a"))
        _menu_button(menu_settings_rect, "تنظیمات", Color("#34483d"))
        _menu_button(menu_about_rect, "درباره بازی", Color("#34483d"))
        _center_text("اینجا زندگی با طلوع خورشید آغاز می‌شود", Vector2(0, 575), 18, Color("#c9bd9e"))
    elif screen_state == ScreenState.CHARACTER_SELECT:
        _center_text("شخصیتت را انتخاب کن", Vector2(0, 220), 40, Color("#f5d994"))
        draw_rect(Rect2(350, 260, 580, 205), Color("#172b20", 0.94), true)
        draw_rect(Rect2(350, 260, 580, 205), Color("#c7a45e"), false, 1.5)
        _menu_button(gender_male_rect, "پسر", Color("#405b70"))
        _menu_button(gender_female_rect, "دختر", Color("#81516a"))
        _center_text("انتخابت در ذخیره بازی باقی می‌ماند.", Vector2(0, 520), 17, Color("#d8c8a7"))
    elif screen_state == ScreenState.SETTINGS:
        _center_text("تنظیمات بازی", Vector2(0, 175), 42, Color("#f5d994"))
        var quality_names := ["پایین", "متوسط", "بالا"]
        _menu_button(setting_quality_rect, "کیفیت گرافیک: %s" % quality_names[settings_quality], Color("#34483d"))
        _menu_button(setting_ui_rect, "اندازه نوشته‌ها: %d%%" % int(settings_ui_scale * 100.0), Color("#34483d"))
        _menu_button(menu_back_rect, "بازگشت", Color("#315c45"))
        _center_text("کیفیت گرافیک و اندازه رابط کاربری روی همین دستگاه ذخیره می‌شوند.", Vector2(0, 650), 15, Color("#b9b19d"))
    elif screen_state == ScreenState.ABOUT:
        _center_text("درباره آبادی", Vector2(0, 180), 42, Color("#f5d994"))
        _center_text("یک شبیه‌ساز زندگی روستایی از ZARIN STUDIO", Vector2(0, 285), 23, Color.WHITE)
        _center_text("کشت، برداشت، دامداری، تجارت و رانندگی", Vector2(0, 335), 20, Color("#d8d0bc"))
        _center_text("نسخه توسعه‌ای — اطلاعات بازی به‌صورت محلی ذخیره می‌شود", Vector2(0, 400), 17, Color("#d8b978"))
        _menu_button(menu_back_rect, "بازگشت", Color("#315c45"))
    elif screen_state == ScreenState.PAUSED:
        draw_rect(Rect2(395, 270, 490, 370), Color(0.025, 0.055, 0.043, 0.88), true)
        draw_rect(Rect2(395, 270, 490, 370), Color(0.78, 0.63, 0.35, 0.62), false, 1.3)
        _center_text("بازی متوقف شد", Vector2(0, 180), 44, Color("#f5d994"))
        _menu_button(menu_start_rect, "ادامه بازی", Color("#315c45"))
        _menu_button(menu_continue_rect, "ذخیره بازی", Color("#35483d"))
        _menu_button(menu_settings_rect, "تنظیمات", Color("#34483d"))
        _menu_button(menu_back_rect, "بازگشت به منوی اصلی", Color("#5a3d32"))

func _menu_button(rect: Rect2, label: String, color: Color) -> void:
    draw_rect(rect, color, true)
    draw_rect(rect, Color(0.82,0.68,0.39,0.75), false, 1.3)
    draw_string(ui_font, Vector2(rect.position.x, rect.position.y + rect.size.y*0.63), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, _ui_font_size(22), Color.WHITE)

func _center_text(label: String, baseline: Vector2, font_size: int, color: Color) -> void:
    draw_string(ui_font, baseline, label, HORIZONTAL_ALIGNMENT_CENTER, get_viewport_rect().size.x, _ui_font_size(font_size), color)

func _start_new_game() -> void:
    # Preserve the previous local save before starting over.
    if FileAccess.file_exists(SAVE_PATH):
        var old := FileAccess.open(SAVE_PATH, FileAccess.READ)
        if old:
            var previous_text := old.get_as_text()
            old.close()
            var backup := FileAccess.open("user://rural_life_save_backup.json", FileAccess.WRITE)
            if backup:
                backup.store_string(previous_text)
                backup.flush()
                backup.close()

    # Reset all gameplay state so a new farm never inherits progress from
    # the previous save (including animal care timers and transient UI state).
    player_pos = Vector2.ZERO
    house_level = 1
    house_inside = false
    house_tv_on = false
    house_fade = 0.0
    warehouse_level = 1
    warehouse_stock = {"wheat":0,"corn":0,"pumpkin":0,"turnip":0}
    warehouse_batches = {"wheat":[],"corn":[],"pumpkin":[],"turnip":[]}
    money = 1200
    diamonds = 0
    outfit_index = 0
    snow_cover = 0.0
    seeds = 12
    seed_stock = {"wheat":12,"corn":0,"pumpkin":0,"turnip":0}
    selected_crop = 0
    selected_tool = "plant"
    fertilizer = 4
    pesticide = 3
    compost = 4
    harvest = 0
    harvest_stock = {"wheat":0,"corn":0,"pumpkin":0,"turnip":0}
    cargo_stock = {"wheat":0,"corn":0,"pumpkin":0,"turnip":0}
    fuel = 78.0
    day = 1
    clock = 8.0
    truck_pos = Vector2(3, 2)
    truck_angle = 0.0
    truck_speed = 0.0
    in_vehicle = false
    vehicle_index = 0
    owned_vehicles = [0]
    vehicle_damage = 0.0
    cargo = 0
    carried_eggs = 0
    carried_milk = 0
    carried_wool = 0
    land_level = 0
    feed = 8
    chickens = 0
    cows = 0
    eggs = 0
    milk = 0
    animal_timer = 0.0
    animal_happiness = 55
    animals_petted_today = false
    animal_bob = 0.0
    daily_goal = 3000
    daily_earned = 0
    daily_reward_claimed = false
    market_price = CROP_SELL_PRICE
    completed_days = 0
    reputation = 0
    mission_index = 0
    mission_progress = 0
    buildings_owned.clear()
    order_index = 0
    order_progress = 0
    vehicle_engine_level = 0
    vehicle_capacity_level = 0
    vehicle_fuel_level = 0
    tutorial_step = 0
    tutorial_completed = false
    villager_pos = Vector2(7.0, -3.0)
    villager_target = villager_pos
    villager_anim = 0.0
    villager_friendship = 0
    villager_last_chat_day = -1
    weather_state = 0
    lifetime_harvested = 0
    lifetime_sales = 0
    achievements_visible = false
    achievement_claimed = [false,false,false,false,false,false]
    show_help = false
    map_visible = false
    shop_open = false
    shop_services_view = false
    shop_animal_view = false
    shop_clothing_view = false
    active_panel = GamePanel.NONE
    farm_effects.clear()
    touch_move = Vector2.ZERO
    joystick_active = false
    auto_save_timer = 0.0
    save_revision = 0
    last_save_time = ""
    message = "به مزرعه خوش آمدی! نزدیک زمین برو و بذر بکار."
    message_time = 5.0

    crop_cells.clear()
    crop_stage.clear()
    crop_timer.clear()
    watered.clear()
    crop_kind.clear()
    crop_fertilized.clear()
    crop_quality.clear()
    crop_pest.clear()
    crop_disease.clear()
    soil_quality.clear()
    _make_farm()
    _make_traffic()
    _save_game_silent()
    screen_state = ScreenState.PLAYING
    _say("به آبادی خوش آمدی؛ مزرعه تازه‌ات آماده است.")

func _handle_menu_input(pos: Vector2) -> void:
    if screen_state == ScreenState.MAIN_MENU:
        if menu_start_rect.has_point(pos): screen_state = ScreenState.CHARACTER_SELECT
        elif menu_continue_rect.has_point(pos) and has_save: screen_state=ScreenState.PLAYING; _say("به مزرعه‌ات برگشتی.")
        elif menu_settings_rect.has_point(pos): settings_return_state=ScreenState.MAIN_MENU; screen_state=ScreenState.SETTINGS
        elif menu_about_rect.has_point(pos): screen_state=ScreenState.ABOUT
    elif screen_state == ScreenState.CHARACTER_SELECT:
        if gender_male_rect.has_point(pos): character_gender = 0; _start_new_game()
        elif gender_female_rect.has_point(pos): character_gender = 1; _start_new_game()
    elif screen_state == ScreenState.SETTINGS:
        if setting_quality_rect.has_point(pos): settings_quality=(settings_quality+1)%3; _make_traffic(); _save_settings()
        elif setting_ui_rect.has_point(pos): _cycle_ui_scale()
        elif menu_back_rect.has_point(pos): screen_state=settings_return_state; _save_settings()
    elif screen_state == ScreenState.ABOUT:
        if menu_back_rect.has_point(pos): screen_state=ScreenState.MAIN_MENU
    elif screen_state == ScreenState.PAUSED:
        if menu_start_rect.has_point(pos): screen_state=ScreenState.PLAYING
        elif menu_continue_rect.has_point(pos): _save_game(); screen_state=ScreenState.PLAYING
        elif menu_settings_rect.has_point(pos): settings_return_state=ScreenState.PAUSED; screen_state=ScreenState.SETTINGS
        elif menu_back_rect.has_point(pos): _save_game_silent(); screen_state=ScreenState.MAIN_MENU

func _ui_font_size(base_size: int) -> int:
    return maxi(10, roundi(float(base_size) * settings_ui_scale))

func _cycle_ui_scale() -> void:
    var scale_steps: Array[float] = [0.9, 1.0, 1.1, 1.2]
    var next_index := 0
    for i in range(scale_steps.size()):
        if is_equal_approx(settings_ui_scale, scale_steps[i]):
            next_index = (i + 1) % scale_steps.size()
            break
    settings_ui_scale = scale_steps[next_index]
    _save_settings()

func _save_settings() -> void:
    var f := FileAccess.open("user://abadi_settings.json",FileAccess.WRITE)
    if f == null:
        return
    f.store_string(JSON.stringify({"quality":settings_quality,"ui_scale":settings_ui_scale}))
    f.flush()
    f.close()

func _load_settings() -> void:
    if not FileAccess.file_exists("user://abadi_settings.json"):
        return
    var f := FileAccess.open("user://abadi_settings.json",FileAccess.READ)
    if f == null:
        return
    var d = JSON.parse_string(f.get_as_text())
    f.close()
    if typeof(d) != TYPE_DICTIONARY:
        return
    var raw_quality: Variant = d.get("quality", settings_quality)
    if typeof(raw_quality) == TYPE_INT or typeof(raw_quality) == TYPE_FLOAT:
        settings_quality = clampi(int(raw_quality), 0, 2)
    var raw_ui_scale: Variant = d.get("ui_scale", settings_ui_scale)
    if typeof(raw_ui_scale) == TYPE_INT or typeof(raw_ui_scale) == TYPE_FLOAT:
        settings_ui_scale = clampf(float(raw_ui_scale), 0.9, 1.2)

func _safe_loaded_dictionary(value: Variant, fallback: Dictionary) -> Dictionary:
    if typeof(value) != TYPE_DICTIONARY:
        return fallback.duplicate(true)
    return value.duplicate(true)

func _safe_loaded_array(value: Variant) -> Array:
    if typeof(value) != TYPE_ARRAY:
        return []
    return value.duplicate(true)

func _safe_crop_stock(value: Variant, fallback: Dictionary) -> Dictionary:
    var safe_stock: Dictionary = fallback.duplicate(true)
    if typeof(value) != TYPE_DICTIONARY:
        return safe_stock
    var source: Dictionary = value
    for crop in crop_catalog:
        var crop_id := str(crop["id"])
        if not source.has(crop_id):
            continue
        var raw_count: Variant = source[crop_id]
        if typeof(raw_count) == TYPE_INT or typeof(raw_count) == TYPE_FLOAT:
            safe_stock[crop_id] = maxi(0, int(raw_count))
    return safe_stock

func _safe_vehicle_index(value: int) -> int:
    return clampi(value, 0, vehicles.size() - 1)

func _typed_crop_stock_total(stock: Dictionary) -> int:
    var total := 0
    for key in stock:
        var known_crop := false
        for crop in crop_catalog:
            if str(crop["id"]) == str(key):
                known_crop = true
                break
        if not known_crop:
            return -1
        var raw_count: Variant = stock[key]
        if typeof(raw_count) != TYPE_INT or int(raw_count) < 0:
            return -1
        total += int(raw_count)
    return total


func _vehicle_transaction_snapshot() -> Dictionary:
    return {
        "money":money, "diamonds":diamonds, "fuel":fuel, "vehicle_damage":vehicle_damage,
        "vehicle_index":vehicle_index, "owned_vehicles":owned_vehicles.duplicate(),
        "vehicle_engine_level":vehicle_engine_level,
        "vehicle_capacity_level":vehicle_capacity_level,
        "vehicle_fuel_level":vehicle_fuel_level
    }


func _finish_vehicle_transaction(snapshot: Dictionary, success_message: String) -> bool:
    if _save_game_silent():
        _say(success_message)
        return true
    money = int(snapshot["money"])
    diamonds = int(snapshot.get("diamonds", diamonds))
    fuel = float(snapshot["fuel"])
    vehicle_damage = float(snapshot["vehicle_damage"])
    vehicle_index = int(snapshot["vehicle_index"])
    owned_vehicles.clear()
    for previous_vehicle in snapshot["owned_vehicles"]:
        owned_vehicles.append(int(previous_vehicle))
    vehicle_engine_level = int(snapshot["vehicle_engine_level"])
    vehicle_capacity_level = int(snapshot["vehicle_capacity_level"])
    vehicle_fuel_level = int(snapshot["vehicle_fuel_level"])
    _say("ذخیره تغییرات خودرو ناموفق بود؛ پول و وضعیت خودرو به حالت قبل برگشت.")
    return false


func _upgrade_vehicle() -> void:
    var total_level := vehicle_engine_level + vehicle_capacity_level + vehicle_fuel_level
    if total_level >= 6: _say("ارتقای بیشتری برای این خودرو وجود ندارد."); return
    var cost := 1800 + total_level * 1200
    if money < cost: _say("برای ارتقا %d سکه نیاز داری." % cost); return
    var previous := _vehicle_transaction_snapshot()
    money -= cost
    var result_message := ""
    if vehicle_engine_level <= vehicle_capacity_level and vehicle_engine_level <= vehicle_fuel_level:
        vehicle_engine_level += 1
        result_message = "قدرت موتور ارتقا یافت."
    elif vehicle_capacity_level <= vehicle_fuel_level:
        vehicle_capacity_level += 1
        result_message = "ظرفیت بار خودرو ارتقا یافت."
    else:
        vehicle_fuel_level += 1
        result_message = "مصرف سوخت خودرو بهبود یافت."
    _finish_vehicle_transaction(previous, result_message)

func _deliver_order() -> void:
    if not in_vehicle or not _near(truck_pos,Vector2(7,-3),4.0):
        _say("برای تحویل سفارش با وانت به بازار برو.")
        return
    if order_index >= order_defs.size(): _say("همه سفارش‌های ویژه تکمیل شده‌اند."); return
    var order: Dictionary = order_defs[order_index]
    var kind := str(order["kind"])
    var available := cargo if kind == "crop" else (carried_milk if kind == "milk" else (carried_wool if kind == "wool" else carried_eggs))
    var needed := int(order["target"])-order_progress
    var amount := mini(available,needed)
    if amount <= 0: _say("بار مناسب سفارش را همراه وانت بیاور."); return

    # Snapshot every affected value before consuming inventory. If persistence
    # fails, rollback must restore the original cargo, not the already-consumed state.
    var previous_cargo := cargo
    var previous_cargo_stock := cargo_stock.duplicate(true)
    var previous_carried_milk := carried_milk
    var previous_carried_eggs := carried_eggs
    var previous_carried_wool := carried_wool
    var previous_order_index := order_index
    var previous_order_progress := order_progress
    var previous_money := money
    var previous_reputation := reputation

    if kind == "crop":
        # Validate the full typed stock before mutating anything; never partially consume an invalid manifest.
        var typed_total := _typed_crop_stock_total(cargo_stock)
        if typed_total < 0 or typed_total != cargo or typed_total < amount:
            _say("موجودی بار با اطلاعات محصولات هم‌خوانی ندارد؛ سفارش لغو شد.")
            return
        var remaining := amount
        for crop in crop_catalog:
            if remaining <= 0:
                break
            var crop_id := str(crop["id"])
            var in_stock := int(cargo_stock.get(crop_id, 0))
            var taken := mini(in_stock, remaining)
            cargo_stock[crop_id] = in_stock - taken
            remaining -= taken
        cargo -= amount
    elif kind == "milk":
        carried_milk -= amount
    elif kind == "wool":
        carried_wool -= amount
    else:
        carried_eggs -= amount
    order_progress += amount
    var completed_order := order_progress >= int(order["target"])
    if completed_order:
        money += int(order["reward"])
        reputation += 8
        order_index += 1
        order_progress = 0

    # Delivery consumes inventory, so persist the cargo and order ledger together.
    if not _save_game_silent():
        cargo = previous_cargo
        cargo_stock = previous_cargo_stock
        carried_milk = previous_carried_milk
        carried_eggs = previous_carried_eggs
        carried_wool = previous_carried_wool
        order_index = previous_order_index
        order_progress = previous_order_progress
        money = previous_money
        reputation = previous_reputation
        _say("ذخیره تحویل سفارش ناموفق بود؛ بار و سفارش بدون تغییر باقی ماند.")
        return

    if completed_order:
        _say("سفارش %s تحویل شد؛ %d سکه پاداش گرفتی." % [order["name"],order["reward"]])
    else:
        _say("%d واحد از سفارش تحویل شد و ذخیره شد." % amount)

func _buy_building() -> void:
    var choices := [{"id":"greenhouse","name":"گلخانه","price":12000},{"id":"inn","name":"مسافرخانه","price":24000}]
    for item in choices:
        var building_id := str(item["id"])
        if not buildings_owned.has(building_id):
            var price := int(item["price"])
            if money < price:
                _say("برای ساخت %s به %d سکه نیاز داری." % [item["name"],price])
                return
            var previous_money := money
            money -= price
            buildings_owned.append(building_id)
            if _save_game_silent():
                _say("%s ساخته شد و پیشرفتت ذخیره شد." % item["name"])
            else:
                money = previous_money
                buildings_owned.erase(building_id)
                _say("ذخیره ساخت ساختمان ناموفق بود؛ پولت برگشت.")
            return
    _say("همه ساختمان‌های توسعه‌ای را ساخته‌ای.")

func _smooth_fade(value: float) -> float:
    return value * value * (3.0 - 2.0 * value)

func _iso(p: Vector2) -> Vector2:
    return Vector2((p.x - p.y) * TILE_W * 0.5, (p.x + p.y) * TILE_H * 0.5)

func _world_point(p: Vector2) -> Vector2:
    return _iso(p) + camera_offset

func _diamond(p: Vector2, color: Color, outline: Color = Color.TRANSPARENT) -> void:
    var poly := PackedVector2Array([p+Vector2(0,-TILE_H/2),p+Vector2(TILE_W/2,0),p+Vector2(0,TILE_H/2),p+Vector2(-TILE_W/2,0)])
    draw_colored_polygon(poly,color)
    if outline.a > 0.0:
        draw_polyline(PackedVector2Array([poly[0],poly[1],poly[2],poly[3],poly[0]]),outline,2.0)

func _draw_atlas_sprite(cell: Vector2i, center: Vector2, size: Vector2, modulate: Color = Color.WHITE) -> void:
    if world_atlas == null:
        return
    var source := Rect2(Vector2(cell) * float(ATLAS_CELL), Vector2(ATLAS_CELL, ATLAS_CELL))
    var target := Rect2(center - size * 0.5, size)
    draw_texture_rect_region(world_atlas, target, source, modulate, false)

func _draw_ground_tile(cell: Vector2i, center: Vector2) -> void:
    if world_atlas == null:
        _diamond(center, Color("#6e995c"), Color("#547c49"))
        return
    var source := Rect2(Vector2(cell) * float(ATLAS_CELL) + Vector2(0, 13), Vector2(ATLAS_CELL, 33))
    var target := Rect2(center - Vector2(TILE_W * 0.5, TILE_H * 0.5), Vector2(TILE_W, TILE_H))
    draw_texture_rect_region(world_atlas, target, source, Color.WHITE, false)
    if snow_cover > 0.01 and _season_index() == 3:
        var snow_points := PackedVector2Array([center + Vector2(0, -TILE_H * 0.5), center + Vector2(TILE_W * 0.5, 0), center + Vector2(0, TILE_H * 0.5), center + Vector2(-TILE_W * 0.5, 0)])
        draw_colored_polygon(snow_points, Color(0.83, 0.91, 0.96, 0.10 + snow_cover * 0.38))

func _draw_environment_details() -> void:
    # Deterministic pixel-art ground dressing; quality controls density only.
    var stride := 2 if settings_quality == 0 else 1
    for y in range(-9, 10, stride):
        for x in range(-13, 14, stride):
            if x >= -3 and x <= 5 and y >= -2 and y <= 2:
                continue
            var seed: int = absi(x * 37 + y * 71 + x * y * 11)
            var p := _world_point(Vector2(x, y))
            if seed % 3 == 0:
                var grain := p + Vector2(float(seed % 27) - 13.0, 12.0 + float(seed % 7))
                var grain_color := Color("#6f8950", 0.34) if seed % 2 == 0 else Color("#a2ad68", 0.28)
                draw_rect(Rect2(grain, Vector2(3, 2)), grain_color, true)
                if seed % 9 == 0:
                    draw_rect(Rect2(grain + Vector2(4, -2), Vector2(2, 2)), Color("#c2b27a", 0.26), true)
            if seed % 4 == 0:
                # Small stepped grass tufts with alternating greens.
                var tuft := p + Vector2(float(seed % 19) - 9.0, 7.0 + float(seed % 5))
                var green := Color("#668d50") if seed % 8 == 0 else Color("#7d9e59")
                draw_rect(Rect2(tuft + Vector2(-4, -2), Vector2(3, 5)), green, true)
                draw_rect(Rect2(tuft + Vector2(0, -6 - float(seed % 3)), Vector2(3, 8)), Color("#91ad67"), true)
                draw_rect(Rect2(tuft + Vector2(4, -3), Vector2(3, 6)), green.darkened(0.08), true)
                if seed % 3 == 0:
                    draw_rect(Rect2(tuft + Vector2(-1, -8), Vector2(2, 3)), Color("#b0c77b"), true)
            elif seed % 7 == 0:
                # Flat stone pixels with a single highlight, not soft circles.
                var stone := p + Vector2(float(seed % 23) - 11.0, 8.0)
                draw_rect(Rect2(stone + Vector2(-4, -1), Vector2(9, 4)), Color("#777f6d"), true)
                draw_rect(Rect2(stone + Vector2(-2, -3), Vector2(5, 2)), Color("#a5aa8e"), true)
                draw_rect(Rect2(stone + Vector2(3, 1), Vector2(3, 2)), Color("#626d5f"), true)
            elif seed % 11 == 0:
                # Tiny four-pixel wildflowers with a contrasting center.
                var flower := p + Vector2(float(seed % 17) - 8.0, 4.0)
                draw_rect(Rect2(flower + Vector2(-1, -7), Vector2(3, 5)), Color("#63864a"), true)
                var petal := Color("#f0d58b") if seed % 2 == 0 else Color("#e8b8a7")
                draw_rect(Rect2(flower + Vector2(-4, -11), Vector2(3, 3)), petal, true)
                draw_rect(Rect2(flower + Vector2(1, -11), Vector2(3, 3)), petal, true)
                draw_rect(Rect2(flower + Vector2(-1, -13), Vector2(3, 3)), petal.lightened(0.08), true)
                draw_rect(Rect2(flower + Vector2(-1, -9), Vector2(3, 3)), Color("#8b663c"), true)
            elif seed % 13 == 0:
                # Scattered dry leaves add seasonal ground texture.
                var leaf := p + Vector2(float(seed % 15) - 7.0, 9.0)
                var leaf_color := Color("#b78b50") if seed % 2 == 0 else Color("#8b9b54")
                draw_rect(Rect2(leaf, Vector2(5, 2)), leaf_color, true)
                draw_rect(Rect2(leaf + Vector2(2, -2), Vector2(2, 2)), leaf_color.lightened(0.12), true)


func _draw_tree(world_pos: Vector2, scale: float = 1.0, tint: Color = Color.WHITE) -> void:
    # Original chunky pixel-art tree: stepped silhouette, limited palette and crisp clusters.
    var p := _world_point(world_pos)
    var sway := roundf(sin(anim_time * 0.7 + world_pos.x * 1.9 + world_pos.y) * 1.0) if settings_quality >= 2 else 0.0
    var pixel := 6.0 * scale
    # Long, offset ground shadow changes subtly with the sun's position.
    var sun_phase := clampf(clock / 24.0, 0.0, 1.0)
    var shadow_offset := Vector2(10.0 + sun_phase * 15.0, 4.0)
    var shadow := Rect2(p + Vector2(-24, 2) * scale + shadow_offset, Vector2(54, 13) * scale)
    draw_rect(shadow, Color("#263b2b", 0.30), true)
    draw_rect(Rect2(shadow.position + Vector2(7, 2) * scale, shadow.size * Vector2(0.72, 0.58)), Color("#263b2b", 0.12), true)
    # Trunk and roots use hard-edged pixel blocks.
    draw_rect(Rect2(p + Vector2(-6, -34) * scale, Vector2(12, 39) * scale), Color("#69452f"), true)
    draw_rect(Rect2(p + Vector2(-3, -30) * scale, Vector2(3, 29) * scale), Color("#9a6942"), true)
    draw_rect(Rect2(p + Vector2(-12, -3) * scale, Vector2(9, 6) * scale), Color("#69452f"), true)
    draw_rect(Rect2(p + Vector2(3, -3) * scale, Vector2(9, 6) * scale), Color("#69452f"), true)
    var crown := p + Vector2(sway, -48 * scale)
    var dark := Color("#315b38").lerp(tint, 0.12)
    var mid := Color("#4d7f43").lerp(tint, 0.16)
    var light := Color("#79a956").lerp(tint, 0.18)
    var highlight := Color("#a1c66b").lerp(tint, 0.12)
    # Stepped crown silhouette; no smooth circles so the scene reads as pixel art.
    var silhouette := PackedVector2Array([
        crown + Vector2(-30, 8) * scale, crown + Vector2(-30, -4) * scale,
        crown + Vector2(-24, -4) * scale, crown + Vector2(-24, -22) * scale,
        crown + Vector2(-18, -22) * scale, crown + Vector2(-18, -34) * scale,
        crown + Vector2(-6, -34) * scale, crown + Vector2(-6, -40) * scale,
        crown + Vector2(12, -40) * scale, crown + Vector2(12, -34) * scale,
        crown + Vector2(24, -34) * scale, crown + Vector2(24, -22) * scale,
        crown + Vector2(30, -22) * scale, crown + Vector2(30, -4) * scale,
        crown + Vector2(36, -4) * scale, crown + Vector2(36, 8) * scale
    ])
    draw_colored_polygon(silhouette, dark)
    draw_rect(Rect2(crown + Vector2(-24, -22) * scale, Vector2(48, 24) * scale), mid, true)
    draw_rect(Rect2(crown + Vector2(-12, -34) * scale, Vector2(30, 12) * scale), mid, true)
    draw_rect(Rect2(crown + Vector2(-18, -28) * scale, Vector2(12, 12) * scale), light, true)
    draw_rect(Rect2(crown + Vector2(0, -34) * scale, Vector2(12, 12) * scale), light, true)
    draw_rect(Rect2(crown + Vector2(-6, -40) * scale, Vector2(12, 6) * scale), highlight, true)
    draw_rect(Rect2(crown + Vector2(18, -16) * scale, Vector2(12, 12) * scale), dark, true)
    draw_rect(Rect2(crown + Vector2(-30, -4) * scale, Vector2(6, 12) * scale), mid, true)
    # Tiny leaf pixels add texture while keeping the silhouette readable on mobile.
    draw_rect(Rect2(crown + Vector2(-18, -10) * scale, Vector2(pixel, pixel)), highlight, true)
    draw_rect(Rect2(crown + Vector2(6, -22) * scale, Vector2(pixel, pixel)), light, true)
    draw_rect(Rect2(crown + Vector2(24, -4) * scale, Vector2(pixel, pixel)), light, true)
    # Each tree gets a deterministic crown pattern so the orchard is not repetitive.
    var tree_seed: int = absi(int(world_pos.x * 17.0 + world_pos.y * 31.0))
    var side_color := light if tree_seed % 2 == 0 else highlight
    draw_rect(Rect2(crown + Vector2(-36, -10) * scale, Vector2(12, 12) * scale), mid, true)
    draw_rect(Rect2(crown + Vector2(30, -28) * scale, Vector2(12, 12) * scale), side_color, true)
    draw_rect(Rect2(crown + Vector2(-12, 2) * scale, Vector2(12, 6) * scale), side_color.darkened(0.08), true)
    if tree_seed % 3 == 0:
        # A few fruit pixels make selected trees visually distinct.
        var fruit_color := Color("#c85d48") if tree_seed % 2 == 0 else Color("#e0b84e")
        draw_rect(Rect2(crown + Vector2(-18, -4) * scale, Vector2(5, 5) * scale), fruit_color, true)
        draw_rect(Rect2(crown + Vector2(12, -16) * scale, Vector2(5, 5) * scale), fruit_color, true)
        draw_rect(Rect2(crown + Vector2(24, 2) * scale, Vector2(5, 5) * scale), fruit_color.darkened(0.08), true)


func _draw_world() -> void:
    draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color("#719b62"))
    # A continuous isometric ground made from original hand-authored pixel-art tiles.
    for y in range(-10, 11):
        for x in range(-14, 15):
            var p := _world_point(Vector2(x, y))
            var variant := Vector2i(0, 0) if (x * 7 + y * 3) % 5 != 0 else Vector2i(1, 0)
            _draw_ground_tile(variant, p)
    _draw_environment_details()
    # A small pond and wooden crossing give the farm a recognizable landmark.
    for pond_y in range(4, 7):
        for pond_x in range(-10, -7):
            _draw_ground_tile(Vector2i(3, 0), _world_point(Vector2(pond_x, pond_y)))
    for ripple in range(3):
        var water_point := _world_point(Vector2(-9.0 + float(ripple) * 0.55, 5.0))
        var ripple_width := 5.0 + 4.0 * absf(sin(anim_time * 1.4 + float(ripple) * 1.7))
        var ripple_alpha := 0.24 + 0.18 * absf(sin(anim_time * 1.1 + float(ripple)))
        draw_line(water_point + Vector2(-ripple_width, 0), water_point + Vector2(ripple_width, 0), Color(0.72, 0.91, 0.91, ripple_alpha), 1.5, true)
        draw_rect(Rect2(water_point + Vector2(-2, -3), Vector2(3, 2)), Color(0.86, 0.96, 0.91, ripple_alpha * 0.75), true)
    _draw_atlas_sprite(Vector2i(4, 3), _world_point(Vector2(-9, 5)) + Vector2(0, -4), Vector2(120, 74))
    # Pond edge dressing: stepped reeds, lily pads and shoreline stones.
    for reed_index in range(5):
        var reed := _world_point(Vector2(-10.2 + float(reed_index) * 0.62, 4.0)) + Vector2(0, -7)
        draw_rect(Rect2(reed + Vector2(-2, -15), Vector2(3, 17)), Color("#527b49"), true)
        draw_rect(Rect2(reed + Vector2(1, -20 + float(reed_index % 2) * 4), Vector2(3, 7)), Color("#789d58"), true)
        draw_rect(Rect2(reed + Vector2(-4, -4), Vector2(8, 3)), Color("#a2b86d"), true)
    for lily_index in range(3):
        var lily := _world_point(Vector2(-8.8 + float(lily_index) * 0.75, 5.2 + float(lily_index % 2) * 0.45))
        draw_rect(Rect2(lily + Vector2(-9, -3), Vector2(18, 6)), Color("#3d8055"), true)
        draw_rect(Rect2(lily + Vector2(-5, -5), Vector2(10, 3)), Color("#69a768"), true)
        draw_rect(Rect2(lily + Vector2(1, -4), Vector2(3, 4)), Color("#d6d28a"), true)
    for shore_index in range(4):
        var shore := _world_point(Vector2(-11.0 + float(shore_index) * 1.15, 6.6)) + Vector2(0, 3)
        draw_rect(Rect2(shore + Vector2(-5, -2), Vector2(10, 5)), Color("#858d78"), true)
        draw_rect(Rect2(shore + Vector2(-3, -3), Vector2(5, 2)), Color("#b1b59a"), true)
    _draw_road()
    _draw_farm()
    _draw_locked_land()
    _draw_farm_effects()
    _draw_buildings()
    _draw_shop_building()
    _draw_studio_billboard()
    _draw_iran_flag()
    _draw_farm_facilities()
    _draw_decor()
    _draw_traffic()
    _draw_animals()
    _draw_villager()
    _draw_extra_villagers()
    _draw_truck()
    _draw_player()
    _draw_weather_effects()
    _draw_season_effects()
    _draw_day_night_overlay()

func _draw_locked_land() -> void:
    # Two purchasable parcels sit directly beside the starter fields.
    var parcels: Array[Vector2i] = [Vector2i(2, 0), Vector2i(3, 1)]
    for parcel_index in range(land_level, parcels.size()):
        var p := _world_point(Vector2(parcels[parcel_index]))
        _diamond(p, Color("#6c7650", 0.88), Color("#e0c47c", 0.95))
        draw_line(p + Vector2(-38, 0), p + Vector2(38, 0), Color("#c4ad73", 0.8), 2.0, true)
        draw_line(p + Vector2(0, -18), p + Vector2(0, 18), Color("#c4ad73", 0.8), 2.0, true)
        draw_rect(Rect2(p + Vector2(-12, -18), Vector2(24, 20)), Color("#3d3428"), true)
        draw_rect(Rect2(p + Vector2(-9, -15), Vector2(18, 14)), Color("#d2b56e"), false, 2.0)
        draw_rect(Rect2(p + Vector2(-7, -13), Vector2(14, 11)), Color("#6c7650"), true)
        draw_line(p + Vector2(-4, -7), p + Vector2(-4, -2), Color("#f3dfaa"), 2.0)
        draw_line(p + Vector2(4, -7), p + Vector2(4, -2), Color("#f3dfaa"), 2.0)
        draw_arc(p + Vector2(0, -11), 6.0, PI, TAU, 12, Color("#f3dfaa"), 2.0, true)
        _text("زمین قفل", p + Vector2(-28, 29), 11, Color("#fff0c8"))
        _text("%d سکه" % (5000 * (parcel_index + 1)), p + Vector2(-36, 43), 10, Color("#f3d58c"))

func _draw_farm() -> void:
    for i in range(crop_cells.size()):
        var p := _world_point(Vector2(crop_cells[i]))
        _draw_ground_tile(Vector2i(2, 0), p)
        # Fine furrows and a soft rim make each plot read as cultivated soil.
        var soil_edge := Color("#a98759", 0.62)
        var diamond := [p + Vector2(0, -27), p + Vector2(55, 0), p + Vector2(0, 27), p + Vector2(-55, 0)]
        for edge in range(4):
            draw_line(diamond[edge], diamond[(edge + 1) % 4], soil_edge, 1.0, true)
        if crop_stage[i] == 0:
            var furrow := Color("#3d3024", 0.48)
            for row in range(3):
                var y := -9.0 + float(row) * 9.0
                draw_line(p + Vector2(-28, y), p + Vector2(0, y + 9.0), furrow, 1.5, true)
                draw_line(p + Vector2(0, y + 9.0), p + Vector2(28, y), furrow, 1.5, true)
        # Soil condition is visible at a glance without opening a separate panel.
        var soil_ratio := clampf(float(soil_quality[i]) / 100.0, 0.0, 1.0)
        var soil_color := Color("#8ab56b").lerp(Color("#c58c4d"), 1.0 - soil_ratio)
        draw_rect(Rect2(p + Vector2(-19, 18), Vector2(38, 3)), Color("#30271f", 0.72), true)
        draw_rect(Rect2(p + Vector2(-19, 18), Vector2(38.0 * soil_ratio, 3)), soil_color, true)
        if crop_stage[i] > 0:
            var growth_ratio := 1.0 if crop_stage[i] >= 3 else clampf(crop_timer[i] / 22.0, 0.0, 1.0)
            _draw_crop_plant(p, crop_kind[i], crop_stage[i], growth_ratio)
            draw_rect(Rect2(p + Vector2(-18, 24), Vector2(36, 4)), Color("#30271f", 0.82), true)
            draw_rect(Rect2(p + Vector2(-18, 24), Vector2(36.0 * growth_ratio, 4)), Color("#d8c477"), true)
            if watered[i]:
                # Three tiny droplets make the temporary moisture state legible on a phone.
                draw_circle(p + Vector2(29, 8), 2.8, Color("#77c8e3"))
                draw_circle(p + Vector2(34, 11), 1.8, Color("#a5e3ef"))
                draw_line(p + Vector2(25, 12), p + Vector2(28, 9), Color("#77c8e3"), 1.3, true)
            if crop_stage[i] == 3:
                var ready_glow := 0.62 + 0.18 * sin(anim_time * 2.4 + float(i))
                draw_rect(Rect2(p + Vector2(-16, 31), Vector2(32, 3)), Color(0.20, 0.16, 0.10, 0.55), true)
                draw_rect(Rect2(p + Vector2(-16, 31), Vector2(32, 3)), Color(0.96, 0.79, 0.36, ready_glow), true)
            if crop_pest[i] > 0 or crop_disease[i] > 0:
                var health_color := Color("#e7bd54") if crop_pest[i] > 0 else Color("#b58ad4")
                draw_circle(p + Vector2(0, -48), 5.0 + float(maxi(crop_pest[i], crop_disease[i])), health_color)
                draw_circle(p + Vector2(0, -48), 2.0, Color("#342c24"))


func _draw_crop_plant(base: Vector2, crop_id: String, stage: int, growth_ratio: float) -> void:
    # Crisp hand-built pixel clusters: crop silhouettes stay readable at phone scale.
    var height := 12.0 + float(stage) * 9.0 + growth_ratio * 5.0
    var sway := roundf(sin(anim_time * 1.35 + base.x * 0.035 + base.y * 0.025) * (1.0 + float(stage) * 0.45))
    var stem := Color("#456b38")
    var leaf_dark := Color("#5b8b45")
    var leaf_mid := Color("#8fbd5e")
    var leaf_light := Color("#c5e887")
    var top := base + Vector2(sway, -height)
    draw_rect(Rect2(base + Vector2(-14, 4), Vector2(28, 5)), Color("#30271e", 0.24), true)
    # Main stems are deliberately drawn as chunky, square-ended pixels.
    match crop_id:
        "wheat":
            for stalk in range(3):
                var sx := float(stalk - 1) * 7.0
                var lean := float(stalk - 1) * 3.0
                draw_line(base + Vector2(sx, 2), top + Vector2(lean, 0), stem, 4.0, false)
                draw_rect(Rect2(top + Vector2(lean - 3, 1 + float(stalk % 2) * 3), Vector2(6, 5)), Color("#d1a64d") if stage >= 2 else leaf_mid, true)
                draw_rect(Rect2(top + Vector2(lean - 2, -4), Vector2(4, 5)), Color("#e6c66b") if stage >= 2 else leaf_light, true)
                draw_rect(Rect2(base + Vector2(sx - 10, -height * 0.42), Vector2(10, 5)), leaf_mid, true)
                draw_rect(Rect2(base + Vector2(sx + 1, -height * 0.62), Vector2(9, 5)), leaf_light, true)
        "corn":
            draw_rect(Rect2(base + Vector2(-3 + sway, -height), Vector2(7, height + 3)), stem, true)
            draw_rect(Rect2(base + Vector2(-17 + sway, -height * 0.55), Vector2(18, 6)), leaf_mid, true)
            draw_rect(Rect2(base + Vector2(1 + sway, -height * 0.72), Vector2(19, 6)), leaf_light, true)
            draw_rect(Rect2(base + Vector2(-12 + sway, -height * 0.30), Vector2(14, 5)), leaf_dark, true)
            if stage >= 2:
                draw_rect(Rect2(base + Vector2(5, -height * 0.62), Vector2(9, 20)), Color("#b98532"), true)
                draw_rect(Rect2(base + Vector2(7, -height * 0.62), Vector2(5, 17)), Color("#efc84f"), true)
                for kernel in range(3):
                    draw_rect(Rect2(base + Vector2(8, -height * 0.55 + float(kernel) * 5), Vector2(3, 3)), Color("#ffe28a"), true)
        "pumpkin":
            draw_rect(Rect2(base + Vector2(-14, -5), Vector2(28, 6)), stem, true)
            draw_rect(Rect2(base + Vector2(-17 + sway, -height * 0.55), Vector2(15, 6)), leaf_mid, true)
            draw_rect(Rect2(base + Vector2(3 + sway, -height * 0.62), Vector2(16, 6)), leaf_light, true)
            if stage >= 3:
                var fruit := base + Vector2(0, -13)
                draw_rect(Rect2(fruit + Vector2(-10, -5), Vector2(20, 15)), Color("#c96b2d"), true)
                draw_rect(Rect2(fruit + Vector2(-6, -9), Vector2(12, 4)), Color("#ed963b"), true)
                draw_rect(Rect2(fruit + Vector2(-5, -4), Vector2(5, 12)), Color("#f5ad4e"), true)
                draw_rect(Rect2(fruit + Vector2(3, -3), Vector2(5, 10)), Color("#b95827"), true)
                draw_rect(Rect2(fruit + Vector2(-1, -11), Vector2(4, 5)), stem, true)
        "turnip":
            draw_rect(Rect2(base + Vector2(-2 + sway, -height), Vector2(5, height + 4)), stem, true)
            draw_rect(Rect2(base + Vector2(-15 + sway, -height * 0.60), Vector2(14, 6)), leaf_mid, true)
            draw_rect(Rect2(base + Vector2(1 + sway, -height * 0.70), Vector2(15, 6)), leaf_light, true)
            draw_rect(Rect2(base + Vector2(-7 + sway, -height * 0.88), Vector2(14, 6)), leaf_mid, true)
            if stage >= 3:
                draw_rect(Rect2(base + Vector2(-8, -8), Vector2(16, 12)), Color("#d7c4d9"), true)
                draw_rect(Rect2(base + Vector2(-5, -11), Vector2(10, 5)), Color("#f2e7ef"), true)
                draw_rect(Rect2(base + Vector2(-3, 3), Vector2(6, 6)), Color("#b7a0bd"), true)
    # Extra curved foliage breaks up the block silhouettes and adds depth as crops mature.
    if stage >= 1:
        match crop_id:
            "corn":
                _draw_crop_leaf(base + Vector2(-2 + sway, -height * 0.34), PI + 0.35, 22.0 + growth_ratio * 5.0, leaf_mid)
                _draw_crop_leaf(base + Vector2(3 + sway, -height * 0.48), -0.28, 24.0 + growth_ratio * 5.0, leaf_light)
            "pumpkin":
                _draw_crop_leaf(base + Vector2(-1 + sway, -height * 0.38), PI + 0.18, 22.0 + growth_ratio * 7.0, leaf_mid)
                _draw_crop_leaf(base + Vector2(2 + sway, -height * 0.42), -0.20, 23.0 + growth_ratio * 7.0, leaf_light)
            "turnip":
                _draw_crop_leaf(base + Vector2(sway, -height * 0.52), PI + 0.55, 18.0 + growth_ratio * 5.0, leaf_mid)
                _draw_crop_leaf(base + Vector2(sway, -height * 0.62), -0.55, 19.0 + growth_ratio * 5.0, leaf_light)
            "wheat":
                for stalk in range(3):
                    var grain_x := float(stalk - 1) * 7.0 + sway
                    draw_rect(Rect2(base + Vector2(grain_x - 2, -height - 5), Vector2(4, 7)), Color("#f2d47b") if stage >= 2 else leaf_light, true)
    if stage >= 3:
        var glint := Color("#f6d77d", 0.72 + 0.2 * sin(anim_time * 2.8 + base.x * 0.02))
        draw_rect(Rect2(base + Vector2(-15 + sway, -7), Vector2(3, 3)), glint, true)
        draw_rect(Rect2(base + Vector2(12 + sway, -15), Vector2(3, 3)), glint, true)


func _spawn_farm_effect(kind: String, cell: Vector2i) -> void:
    farm_effects.append({"kind":kind, "cell":cell, "age":0.0, "duration":0.72 if kind == "water" else 0.95})
    if farm_effects.size() > 18:
        farm_effects.pop_front()


func _draw_farm_effects() -> void:
    for effect in farm_effects:
        var age := float(effect["age"])
        var duration := float(effect["duration"])
        var progress := clampf(age / duration, 0.0, 1.0)
        var center := _world_point(Vector2(effect["cell"])) + Vector2(0, -13 - progress * 5.0)
        var is_water := str(effect["kind"]) == "water"
        var particle_color := Color("#83d5e8") if is_water else Color("#f4cf70")
        for particle in range(7):
            var angle := TAU * float(particle) / 7.0 + (0.25 if is_water else -0.18)
            var radius := 5.0 + progress * (18.0 if is_water else 25.0)
            var point := center + Vector2(cos(angle) * radius, sin(angle) * radius * 0.55 - progress * 7.0)
            var alpha := 1.0 - progress
            var faded_color := particle_color
            faded_color.a = alpha
            if is_water:
                draw_line(point, point + Vector2(-1.0, 4.0), faded_color, 2.0, true)
            else:
                draw_circle(point, 2.2 * (1.0 - progress * 0.45), faded_color)
        if is_water:
            draw_arc(center + Vector2(0, 7), 8.0 + progress * 15.0, 0.0, TAU, 20, Color(0.48, 0.78, 0.9, 0.55 * (1.0 - progress)), 1.5, true)


func _draw_crop_leaf(origin: Vector2, angle: float, length: float, color: Color) -> void:
    var direction := Vector2(cos(angle), sin(angle))
    var normal := Vector2(-direction.y, direction.x)
    var tip := origin + direction * length
    var points := PackedVector2Array()
    points.append(origin - normal * 2.4)
    points.append(origin + direction * (length * 0.48) - normal * 4.0)
    points.append(tip)
    points.append(origin + direction * (length * 0.52) + normal * 4.0)
    points.append(origin + normal * 2.4)
    draw_colored_polygon(points, color)
    draw_line(origin, tip, Color("#d0d98a", 0.65), 0.8, true)


func draw_ellipse_safe(center: Vector2, radii: Vector2, color: Color) -> void:
    var pts := PackedVector2Array()
    for n in range(12):
        var a := TAU * float(n) / 12.0
        pts.append(center + Vector2(cos(a)*radii.x,sin(a)*radii.y))
    draw_colored_polygon(pts,color)

func _draw_buildings() -> void:
    # Original pixel-art architecture layered over the atlas silhouettes.
    _draw_house(_world_point(Vector2(-4, -2)))
    if house_level >= 3:
        _draw_shed(_world_point(Vector2(3, -2)))
    _draw_barn(_world_point(Vector2(7, -3)), Color("#627d8b"), "بازار")

func _draw_house(p: Vector2) -> void:
    draw_rect(Rect2(p + Vector2(-66, 43), Vector2(140, 20)), Color("#263b2b", 0.30), true)
    draw_rect(Rect2(p + Vector2(-48, 55), Vector2(104, 7)), Color("#263b2b", 0.16), true)
    _draw_atlas_sprite(Vector2i(2, 1), p + Vector2(0, -7), Vector2(142, 142))
    # Warm windows, timber framing and a small chimney give the home a lived-in look.
    draw_rect(Rect2(p + Vector2(-39, -28), Vector2(20, 19)), Color("#654632"), true)
    draw_rect(Rect2(p + Vector2(-36, -25), Vector2(14, 13)), Color("#f0c879"), true)
    draw_rect(Rect2(p + Vector2(-30, -25), Vector2(3, 13)), Color("#80563b"), true)
    draw_rect(Rect2(p + Vector2(22, -28), Vector2(20, 19)), Color("#654632"), true)
    draw_rect(Rect2(p + Vector2(25, -25), Vector2(14, 13)), Color("#e8bd70"), true)
    draw_rect(Rect2(p + Vector2(31, -25), Vector2(3, 13)), Color("#80563b"), true)
    draw_rect(Rect2(p + Vector2(-9, 3), Vector2(20, 35)), Color("#68452f"), true)
    draw_rect(Rect2(p + Vector2(-5, 7), Vector2(12, 27)), Color("#a87549"), true)
    draw_rect(Rect2(p + Vector2(3, 18), Vector2(3, 3)), Color("#e9c879"), true)
    draw_rect(Rect2(p + Vector2(36, -68), Vector2(13, 27)), Color("#8a5a3d"), true)
    draw_rect(Rect2(p + Vector2(33, -72), Vector2(19, 5)), Color("#604333"), true)
    draw_rect(Rect2(p + Vector2(-48, 34), Vector2(96, 4)), Color("#d0a56b"), true)
    # Roof edge pixels, timber joints and flower boxes give the home a crafted finish.
    draw_line(p + Vector2(-54, -39), p + Vector2(0, -72), Color("#e0b77a"), 3.0, false)
    draw_line(p + Vector2(0, -72), p + Vector2(55, -39), Color("#e0b77a"), 3.0, false)
    for tile_row in range(3):
        var roof_y := -57.0 + float(tile_row) * 8.0
        for tile_col in range(5):
            var roof_x := -35.0 + float(tile_col) * 17.0 + float(tile_row % 2) * 4.0
            draw_rect(Rect2(p + Vector2(roof_x, roof_y), Vector2(7, 3)), Color("#9b6549", 0.72), true)
    draw_rect(Rect2(p + Vector2(-40, -7), Vector2(22, 3)), Color("#80563b"), true)
    draw_rect(Rect2(p + Vector2(21, -7), Vector2(22, 3)), Color("#80563b"), true)
    draw_rect(Rect2(p + Vector2(-38, -4), Vector2(18, 3)), Color("#6c9a55"), true)
    draw_rect(Rect2(p + Vector2(23, -4), Vector2(18, 3)), Color("#6c9a55"), true)
    draw_rect(Rect2(p + Vector2(-14, 39), Vector2(30, 7)), Color("#b88a56"), true)
    draw_rect(Rect2(p + Vector2(-11, 40), Vector2(24, 2)), Color("#d9b477"), true)

    if house_level >= 2:
        draw_rect(Rect2(p + Vector2(48, 5), Vector2(48, 34)), Color("#9b6549"), true)
        draw_rect(Rect2(p + Vector2(53, 10), Vector2(38, 24)), Color("#d0a56b"), true)
        draw_rect(Rect2(p + Vector2(61, 13), Vector2(22, 18)), Color("#f0c879"), true)
    if house_level >= 3:
        draw_colored_polygon(PackedVector2Array([p + Vector2(-42, -58), p + Vector2(0, -91), p + Vector2(43, -58)]), Color("#704735"))
        draw_rect(Rect2(p + Vector2(-29, -59), Vector2(58, 38)), Color("#b17b51"), true)
        draw_rect(Rect2(p + Vector2(-20, -50), Vector2(15, 15)), Color("#e8bd70"), true)
        draw_rect(Rect2(p + Vector2(7, -50), Vector2(15, 15)), Color("#e8bd70"), true)

func _draw_shed(p: Vector2) -> void:
    draw_rect(Rect2(p + Vector2(-53, 36), Vector2(108, 17)), Color("#263b2b", 0.30), true)
    draw_rect(Rect2(p + Vector2(-39, 47), Vector2(82, 6)), Color("#263b2b", 0.15), true)
    _draw_atlas_sprite(Vector2i(4, 1), p + Vector2(0, -5), Vector2(112, 112))
    draw_rect(Rect2(p + Vector2(-14, -5), Vector2(28, 43)), Color("#63442f"), true)
    draw_rect(Rect2(p + Vector2(-10, -1), Vector2(20, 39)), Color("#a8794e"), true)
    draw_line(p + Vector2(-8, 3), p + Vector2(8, 35), Color("#6a472f"), 3.0, false)
    draw_line(p + Vector2(8, 3), p + Vector2(-8, 35), Color("#6a472f"), 3.0, false)
    draw_rect(Rect2(p + Vector2(-42, -23), Vector2(17, 15)), Color("#5d4635"), true)
    draw_rect(Rect2(p + Vector2(-39, -20), Vector2(11, 9)), Color("#d5b66e"), true)
    # Stacked crates and a small barrel make the storage yard feel occupied.
    draw_rect(Rect2(p + Vector2(24, 24), Vector2(17, 15)), Color("#8b633e"), true)
    draw_rect(Rect2(p + Vector2(27, 27), Vector2(11, 2)), Color("#c59b61"), true)
    draw_rect(Rect2(p + Vector2(27, 33), Vector2(11, 2)), Color("#c59b61"), true)
    draw_rect(Rect2(p + Vector2(-42, 25), Vector2(13, 16)), Color("#77563b"), true)
    draw_rect(Rect2(p + Vector2(-39, 28), Vector2(7, 2)), Color("#bd9259"), true)
    _text("انبار", p + Vector2(-32, 58), 13, Color.WHITE)

func _draw_barn(p: Vector2, tint: Color, label: String) -> void:
    var sprite_cell := Vector2i(3, 1)
    if label == "بازار" or label == "گلخانه":
        sprite_cell = Vector2i(5, 1)
    elif label == "پمپ":
        sprite_cell = Vector2i(2, 3)
    elif label == "تعمیرگاه":
        sprite_cell = Vector2i(4, 1)
    elif label == "مسافرخانه":
        sprite_cell = Vector2i(2, 1)
    var market_extra := 1.25 if label == "بازار" else 1.0
    draw_rect(Rect2(p + Vector2(-58 * market_extra, 39), Vector2(118 * market_extra, 18)), Color("#263b2b", 0.30), true)
    draw_rect(Rect2(p + Vector2(-42, 51), Vector2(86, 7)), Color("#263b2b", 0.15), true)
    var market_scale := 1.32 if label == "بازار" else 1.0
    var building_size := Vector2(112, 112) * market_scale
    _draw_atlas_sprite(sprite_cell, p + Vector2(0, -6), building_size, tint)
    draw_rect(Rect2(p + Vector2(-35, -26), Vector2(70, 5)), tint.lightened(0.25), true)
    draw_rect(Rect2(p + Vector2(-11, 1), Vector2(22, 38)), Color("#594332"), true)
    draw_rect(Rect2(p + Vector2(-7, 5), Vector2(14, 30)), Color("#bd9560"), true)
    draw_rect(Rect2(p + Vector2(-42, -17), Vector2(13, 13)), Color("#e7c879"), true)
    draw_rect(Rect2(p + Vector2(29, -17), Vector2(13, 13)), Color("#e7c879"), true)
    draw_rect(Rect2(p + Vector2(-45, -20), Vector2(19, 3)), Color("#6a5039"), true)
    draw_rect(Rect2(p + Vector2(26, -20), Vector2(19, 3)), Color("#6a5039"), true)
    # Ridge cap, roof seams and a hanging sign unify the village architecture.
    draw_line(p + Vector2(-48, -32), p + Vector2(0, -58), tint.lightened(0.38), 3.0, false)
    draw_line(p + Vector2(0, -58), p + Vector2(49, -32), tint.lightened(0.38), 3.0, false)
    for seam in range(4):
        var seam_x := -30.0 + float(seam) * 20.0
        draw_line(p + Vector2(seam_x, -28), p + Vector2(seam_x + 3.0, -8), tint.darkened(0.18), 1.0, false)
    draw_rect(Rect2(p + Vector2(-4, -42), Vector2(8, 12)), Color("#6a5039"), true)
    draw_rect(Rect2(p + Vector2(-20, -45), Vector2(40, 13)), Color("#f0d79c"), true)
    draw_rect(Rect2(p + Vector2(-17, -42), Vector2(34, 7)), Color("#9a6942"), true)
    if label == "بازار":
        draw_rect(Rect2(p + Vector2(-96, 38), Vector2(192, 22)), Color("#76563a"), true)
        draw_rect(Rect2(p + Vector2(-91, 41), Vector2(182, 3)), Color("#d2b16d"), true)
        for stall_index in range(2):
            var stall_x := -74.0 + float(stall_index) * 78.0
            draw_rect(Rect2(p + Vector2(stall_x, 3), Vector2(58, 25)), Color("#8d6743"), true)
            draw_rect(Rect2(p + Vector2(stall_x - 2, -3), Vector2(62, 9)), Color("#b84f3e") if stall_index == 0 else Color("#4d7b57"), true)
            for awning_stripe in range(4):
                draw_rect(Rect2(p + Vector2(stall_x + float(awning_stripe) * 15, -3), Vector2(7, 9)), Color("#f0d7a1"), true)
            draw_rect(Rect2(p + Vector2(stall_x + 7, 10), Vector2(12, 8)), Color("#e0b34e"), true)
            draw_rect(Rect2(p + Vector2(stall_x + 25, 10), Vector2(12, 8)), Color("#7da65a"), true)
            # Distinct produce crates and bright pixel fruit make the market read as a working bazaar.
            draw_rect(Rect2(p + Vector2(stall_x + 4, 17), Vector2(20, 10)), Color("#765039"), true)
            draw_rect(Rect2(p + Vector2(stall_x + 26, 17), Vector2(22, 10)), Color("#765039"), true)
            draw_line(p + Vector2(stall_x + 5, 20), p + Vector2(stall_x + 23, 20), Color("#c59a61"), 1.0, false)
            draw_line(p + Vector2(stall_x + 27, 20), p + Vector2(stall_x + 47, 20), Color("#c59a61"), 1.0, false)
            for fruit in range(4):
                var fruit_x := stall_x + 8.0 + float(fruit) * 9.0
                var fruit_color := Color("#d95b43") if (fruit + stall_index) % 2 == 0 else Color("#e8c34f")
                draw_circle(p + Vector2(fruit_x, 12.0 - float(fruit % 2) * 2.0), 3.2, fruit_color)
                draw_rect(Rect2(p + Vector2(fruit_x - 1, 7), Vector2(2, 3)), Color("#557d43"), true)
            draw_rect(Rect2(p + Vector2(stall_x + 3, -9), Vector2(3, 5)), Color("#f4dfaa"), true)
            draw_rect(Rect2(p + Vector2(stall_x + 52, -9), Vector2(3, 5)), Color("#f4dfaa"), true)
        draw_rect(Rect2(p + Vector2(-88, 30), Vector2(176, 3)), Color("#d9bd83"), true)
        _text("بازار محصولات و دام", p + Vector2(-62, 76), 13, Color("#fff0c8"))
    else:
        _text(label, p + Vector2(-42, 59), 13, Color.WHITE)

func _draw_road() -> void:
    # The village lane gets a layered edge, packed-earth texture and stepping stones.
    for x in range(-14, 15):
        var p := _world_point(Vector2(x, 3))
        _draw_ground_tile(Vector2i(4, 0), p)
        if x % 2 == 0:
            draw_rect(Rect2(p + Vector2(-22, -5), Vector2(11, 4)), Color("#c7b38b", 0.28), true)
            draw_rect(Rect2(p + Vector2(9, 7), Vector2(8, 3)), Color("#665640", 0.24), true)
        if x % 3 == 0:
            draw_rect(Rect2(p + Vector2(-43, -10), Vector2(7, 4)), Color("#8f927b"), true)
            draw_rect(Rect2(p + Vector2(35, 9), Vector2(6, 3)), Color("#a6a18a"), true)
    var center := _world_point(Vector2(0, 3))
    draw_line(center + Vector2(-700, -20), center + Vector2(700, -20), Color("#5d7449", 0.48), 3.0, false)
    draw_line(center + Vector2(-700, 20), center + Vector2(700, 20), Color("#5d7449", 0.48), 3.0, false)
    draw_line(center + Vector2(-700, 0), center + Vector2(700, 0), Color(0.94, 0.86, 0.66, 0.22), 1.5, false)
    # A few flat stepping stones connect the farm edge to the main road.
    for step in range(5):
        var stone := _world_point(Vector2(-2.0 + float(step) * 0.75, 2.0)) + Vector2(0, 8)
        draw_rect(Rect2(stone + Vector2(-9, -3), Vector2(18, 7)), Color("#a9a28a"), true)
        draw_rect(Rect2(stone + Vector2(-6, -2), Vector2(12, 3)), Color("#c8c0a3"), true)

func _draw_traffic() -> void:
    for car in traffic:
        var p := _world_point(Vector2(float(car["x"]), 3.0))
        _draw_atlas_sprite(Vector2i(3, 2), p + Vector2(0, -3), Vector2(66, 48), car["color"])

func _draw_truck() -> void:
    var p := _world_point(truck_pos)
    var body: Color = _current_vehicle()["color"]
    var dark := body.darkened(0.42)
    var light := body.lightened(0.28)
    var cab_length := 35.0
    var bed_length := 34.0
    var width := 28.0
    match vehicle_index:
        1: # Mazda B2000: longer rounded cab, compact bed
            cab_length = 39.0
            bed_length = 29.0
            width = 29.0
        2: # Zamyad Z24: short square cab, long work bed
            cab_length = 29.0
            bed_length = 45.0
            width = 31.0
        3: # Hilux: broad double cab and short utility bed
            cab_length = 43.0
            bed_length = 28.0
            width = 32.0
        4: # GMC: large cab and wide heavy-duty bed
            cab_length = 42.0
            bed_length = 42.0
            width = 35.0
    draw_ellipse_safe(p + Vector2(0, 20), Vector2(39, 17), Color(0, 0, 0, 0.24))
    draw_set_transform(p + Vector2(0, -7), truck_angle - 0.42, Vector2(1.62, 1.62))
    # Pixel-art wheels and chassis, drawn separately so each pickup has its own silhouette.
    var total := cab_length + bed_length
    var front_y := -total * 0.5
    var cab_back_y := front_y + cab_length
    var bed_end_y := cab_back_y + bed_length
    # Reinforced ladder chassis and four layered off-road tyres.
    draw_rect(Rect2(Vector2(-width * 0.5 + 2.0, front_y + 8.0), Vector2(width - 4.0, total - 16.0)), Color("#343a35"))
    for side in [-1.0, 1.0]:
        for axle_y in [front_y + cab_length * 0.48, cab_back_y + bed_length * 0.68]:
            var wheel_pos := Vector2(side * (width * 0.5 - 1.0), axle_y)
            draw_rect(Rect2(wheel_pos + Vector2(-5.0, -9.0), Vector2(10.0, 20.0)), Color("#171d1b"))
            draw_rect(Rect2(wheel_pos + Vector2(-3.7, -7.0), Vector2(7.4, 16.0)), Color("#39413e"))
            draw_rect(Rect2(wheel_pos + Vector2(-2.0, -5.0), Vector2(4.0, 12.0)), Color("#89918a"))
            draw_rect(Rect2(wheel_pos + Vector2(-1.0, -3.0), Vector2(2.0, 8.0)), Color("#c1c5b9"))
            for tread in range(3):
                draw_line(wheel_pos + Vector2(-4.0, -5.0 + float(tread) * 6.0), wheel_pos + Vector2(4.0, -3.0 + float(tread) * 6.0), Color("#69716b"), 1.0)
    var bed := PackedVector2Array([
        Vector2(-width * 0.5, cab_back_y), Vector2(width * 0.5, cab_back_y),
        Vector2(width * 0.5, bed_end_y - 4), Vector2(width * 0.5 - 3, bed_end_y),
        Vector2(-width * 0.5 + 3, bed_end_y), Vector2(-width * 0.5, bed_end_y - 4)
    ])
    draw_colored_polygon(bed, dark)
    draw_rect(Rect2(Vector2(-width * 0.5 + 4, cab_back_y + 4), Vector2(width - 8, bed_length - 9)), body.darkened(0.16))
    draw_line(Vector2(-width * 0.5 + 4, cab_back_y + 4), Vector2(width * 0.5 - 4, cab_back_y + 4), light, 2)
    draw_line(Vector2(-width * 0.5 + 4, bed_end_y - 5), Vector2(width * 0.5 - 4, bed_end_y - 5), light, 2)
    # Cabin silhouette varies with the real-world vehicle family.
    var cab := PackedVector2Array([
        Vector2(-width * 0.5, cab_back_y), Vector2(width * 0.5, cab_back_y),
        Vector2(width * 0.5 + 1, front_y + cab_length * 0.32),
        Vector2(width * 0.5 - 5, front_y), Vector2(-width * 0.5 + 5, front_y),
        Vector2(-width * 0.5 - 1, front_y + cab_length * 0.32)
    ])
    draw_colored_polygon(cab, body)
    draw_line(Vector2(-width * 0.5 + 4, front_y + cab_length * 0.30), Vector2(width * 0.5 - 4, front_y + cab_length * 0.30), dark, 2)
    # Windshield reflections, dashboard and clearly separated A-pillars.
    draw_line(Vector2(-width * 0.5 + 7, front_y + 7), Vector2(-width * 0.5 + 9, front_y + cab_length * 0.38), Color("#e0f0e9", 0.72), 1.2)
    draw_line(Vector2(width * 0.5 - 7, front_y + 7), Vector2(width * 0.5 - 9, front_y + cab_length * 0.38), Color("#e0f0e9", 0.72), 1.2)
    draw_line(Vector2(-width * 0.5 + 8, front_y + cab_length * 0.39), Vector2(width * 0.5 - 8, front_y + cab_length * 0.39), Color("#33464a"), 1.5)
    var glass := Color("#9fc5c8")
    draw_colored_polygon(PackedVector2Array([
        Vector2(-width * 0.5 + 5, front_y + 5), Vector2(width * 0.5 - 5, front_y + 5),
        Vector2(width * 0.5 - 7, front_y + cab_length * 0.42), Vector2(-width * 0.5 + 7, front_y + cab_length * 0.42)
    ]), glass)
    draw_line(Vector2(0, front_y + 5), Vector2(0, front_y + cab_length * 0.42), Color("#5d7777"), 2)
    draw_rect(Rect2(Vector2(-width * 0.5 + 4, front_y - 2), Vector2(5, 4)), Color("#f4e3a1"))
    draw_rect(Rect2(Vector2(width * 0.5 - 9, front_y - 2), Vector2(5, 4)), Color("#f4e3a1"))
    draw_rect(Rect2(Vector2(-width * 0.5 + 2, front_y - 5), Vector2(width - 4, 3)), dark)
    draw_line(Vector2(-width * 0.5 + 3, front_y - 5), Vector2(width * 0.5 - 3, front_y - 5), light, 1.2)
    # Mirrors, door handles and lower side protection.
    for side in [-1.0, 1.0]:
        draw_rect(Rect2(Vector2(side * (width * 0.5 + 1.5) - 2.0, front_y + cab_length * 0.28), Vector2(4, 6)), Color("#303a38"))
        draw_rect(Rect2(Vector2(side * (width * 0.5 + 2.0) - 2.5, front_y + cab_length * 0.25), Vector2(5, 4)), glass.darkened(0.15))
        draw_line(Vector2(side * (width * 0.5 - 4), front_y + cab_length * 0.52), Vector2(side * (width * 0.5 - 1), front_y + cab_length * 0.52), Color("#d7d2bd"), 1.3)
        draw_line(Vector2(side * (width * 0.5 - 3), front_y + cab_length * 0.84), Vector2(side * (width * 0.5 - 3), bed_end_y - 5), Color("#222b29"), 2.0)
    # Distinct front fascia, side glass and trim for each pickup family.
    # Bed ribs, rear lamps and a tiny plate sharpen the utility-truck silhouette.
    for rib in range(3):
        var rib_y := cab_back_y + 8.0 + float(rib) * maxf(5.0, (bed_length - 17.0) / 3.0)
        draw_line(Vector2(-width * 0.5 + 6, rib_y), Vector2(width * 0.5 - 6, rib_y), light.darkened(0.24), 1.0, false)
    draw_rect(Rect2(Vector2(-width * 0.5 + 2, bed_end_y - 4), Vector2(5, 4)), Color("#d85b49"), true)
    draw_rect(Rect2(Vector2(width * 0.5 - 7, bed_end_y - 4), Vector2(5, 4)), Color("#d85b49"), true)
    draw_rect(Rect2(Vector2(-5, bed_end_y - 4), Vector2(10, 4)), Color("#e5d6b7"), true)
    var grille_width := width * 0.34
    if vehicle_index == 4:
        grille_width = width * 0.52
    draw_rect(Rect2(Vector2(-grille_width * 0.5, front_y - 3), Vector2(grille_width, 5)), Color("#303a38"))
    for bar in range(3 if vehicle_index == 4 else 2):
        var bar_y := front_y - 2.0 + float(bar) * 2.0
        draw_line(Vector2(-grille_width * 0.42, bar_y), Vector2(grille_width * 0.42, bar_y), Color("#a8aaa0"), 1)
    draw_rect(Rect2(Vector2(-width * 0.5 - 2, front_y + cab_length * 0.12), Vector2(4, cab_length * 0.20)), Color("#9fc5c8"))
    draw_rect(Rect2(Vector2(width * 0.5 - 2, front_y + cab_length * 0.12), Vector2(4, cab_length * 0.20)), Color("#9fc5c8"))
    if vehicle_index == 1 or vehicle_index == 3 or vehicle_index == 4:
        draw_rect(Rect2(Vector2(-width * 0.5 - 2, front_y + cab_length * 0.58), Vector2(4, cab_length * 0.18)), Color("#9fc5c8"))
        draw_rect(Rect2(Vector2(width * 0.5 - 2, front_y + cab_length * 0.58), Vector2(4, cab_length * 0.18)), Color("#9fc5c8"))
    draw_line(Vector2(-width * 0.5, cab_back_y), Vector2(width * 0.5, cab_back_y), light, 2)
    if vehicle_index == 0:
        draw_line(Vector2(-width * 0.5 + 3, front_y + cab_length * 0.52), Vector2(width * 0.5 - 3, front_y + cab_length * 0.52), dark, 2)
    elif vehicle_index == 1:
        draw_circle(Vector2(-width * 0.5 + 5, front_y - 1), 2.4, Color("#f7e6a8"))
        draw_circle(Vector2(width * 0.5 - 5, front_y - 1), 2.4, Color("#f7e6a8"))
    elif vehicle_index == 3:
        draw_line(Vector2(-width * 0.5 + 2, cab_back_y - 3), Vector2(width * 0.5 - 2, cab_back_y - 3), Color("#d5d8ce"), 2)
    elif vehicle_index == 4:
        draw_rect(Rect2(Vector2(-width * 0.5 + 3, front_y - 5), Vector2(width - 6, 2)), Color("#c1c4bd"))

    # Each pickup receives a different front-end signature instead of a recoloured
    # generic truck: classic Pikan, rounded Mazda, upright Zamyad, modern Hilux, heavy GMC.
    match vehicle_index:
        0:
            # Pikan pickup: flat bonnet edge, simple square lamps and slim chrome bumper.
            draw_rect(Rect2(Vector2(-width * 0.5 + 3, front_y - 1), Vector2(5, 5)), Color("#f0e5b7"))
            draw_rect(Rect2(Vector2(width * 0.5 - 8, front_y - 1), Vector2(5, 5)), Color("#f0e5b7"))
            draw_line(Vector2(-width * 0.5 + 4, front_y + 5), Vector2(width * 0.5 - 4, front_y + 5), Color("#bfc4bd"), 2.0)
            draw_line(Vector2(-width * 0.5 + 7, front_y + cab_length * 0.19), Vector2(width * 0.5 - 7, front_y + cab_length * 0.19), light, 1.0)
        1:
            # Mazda B2000: round headlamps, split grille and curved bumper corners.
            draw_circle(Vector2(-width * 0.5 + 5, front_y + 1), 3.2, Color("#f7e9b5"))
            draw_circle(Vector2(width * 0.5 - 5, front_y + 1), 3.2, Color("#f7e9b5"))
            draw_rect(Rect2(Vector2(-4, front_y - 3), Vector2(8, 4)), Color("#303b3c"))
            draw_line(Vector2(-width * 0.5 + 3, front_y + 7), Vector2(width * 0.5 - 3, front_y + 7), Color("#d0d5d0"), 2.0)
            draw_line(Vector2(0, front_y + 9), Vector2(0, front_y + cab_length * 0.28), light, 1.0)
        2:
            # Zamyad Z24: upright work-truck nose, vertical lamps and heavy steel bumper.
            draw_rect(Rect2(Vector2(-width * 0.5 + 3, front_y - 1), Vector2(6, 9)), Color("#e8e0bd"))
            draw_rect(Rect2(Vector2(width * 0.5 - 9, front_y - 1), Vector2(6, 9)), Color("#e8e0bd"))
            for grille_x in range(-3, 4, 2):
                draw_line(Vector2(float(grille_x), front_y - 2), Vector2(float(grille_x), front_y + 5), Color("#c0c2b9"), 1.0)
            draw_rect(Rect2(Vector2(-width * 0.5 - 1, front_y + 8), Vector2(width + 2, 4)), Color("#68716e"))
            draw_line(Vector2(-width * 0.5 + 2, front_y + 8), Vector2(width * 0.5 - 2, front_y + 8), Color("#c1c4bd"), 1.0)
        3:
            # Hilux: broad modern grille, low fog lamps and sculpted bonnet crease.
            draw_rect(Rect2(Vector2(-width * 0.5 + 7, front_y - 2), Vector2(width - 14, 6)), Color("#26383a"))
            for grille_y in range(0, 3):
                draw_line(Vector2(-width * 0.5 + 8, front_y + float(grille_y)), Vector2(width * 0.5 - 8, front_y + float(grille_y)), Color("#aab8b4"), 1.0)
            draw_circle(Vector2(-width * 0.5 + 5, front_y + 8), 2.0, Color("#f4e8c1"))
            draw_circle(Vector2(width * 0.5 - 5, front_y + 8), 2.0, Color("#f4e8c1"))
            draw_line(Vector2(-width * 0.5 + 6, front_y + cab_length * 0.22), Vector2(0, front_y + cab_length * 0.28), light, 1.2)
            draw_line(Vector2(width * 0.5 - 6, front_y + cab_length * 0.22), Vector2(0, front_y + cab_length * 0.28), light, 1.2)
        4:
            # GMC heavy-duty face: wide chrome grille, paired lamps and thick bumper.
            draw_rect(Rect2(Vector2(-width * 0.5 + 8, front_y - 3), Vector2(width - 16, 8)), Color("#293334"))
            for grille_y in range(4):
                draw_line(Vector2(-width * 0.5 + 9, front_y - 2 + float(grille_y) * 2.0), Vector2(width * 0.5 - 9, front_y - 2 + float(grille_y) * 2.0), Color("#c2c7c1"), 1.0)
            for lamp_x in [-width * 0.5 + 4, width * 0.5 - 4]:
                draw_rect(Rect2(Vector2(lamp_x - 2.5, front_y + 1), Vector2(5, 7)), Color("#f1e7c2"))
                draw_rect(Rect2(Vector2(lamp_x - 2.5, front_y + 9), Vector2(5, 3)), Color("#d49a4b"))
            draw_rect(Rect2(Vector2(-width * 0.5 - 1, front_y + 13), Vector2(width + 2, 4)), Color("#8d9691"))
            draw_line(Vector2(-width * 0.5 + 2, front_y + 13), Vector2(width * 0.5 - 2, front_y + 13), Color("#e0e1d8"), 1.2)

    if vehicle_index == 2:
        # Zamyad's tall cargo rails and unmistakable work-truck bed.
        for rail_x in [-width * 0.5 + 3, width * 0.5 - 3]:
            draw_line(Vector2(rail_x, cab_back_y + 5), Vector2(rail_x, bed_end_y - 5), light, 3)
    elif vehicle_index == 3 or vehicle_index == 4:
        # Double-cab side window and wider front grille on modern pickups.
        draw_rect(Rect2(Vector2(-width * 0.5 + 4, front_y + cab_length * 0.34), Vector2(width - 8, 5)), Color("#25363a"))
    # Rear lamps and reflective side markers make the vehicle readable at a glance.
    draw_rect(Rect2(Vector2(-width * 0.5 + 3, bed_end_y - 4), Vector2(5, 4)), Color("#c84c3f"))
    draw_rect(Rect2(Vector2(width * 0.5 - 8, bed_end_y - 4), Vector2(5, 4)), Color("#c84c3f"))
    draw_rect(Rect2(Vector2(-width * 0.5 + 3, cab_back_y - 3), Vector2(4, 3)), Color("#e6c46b"))
    draw_rect(Rect2(Vector2(width * 0.5 - 7, cab_back_y - 3), Vector2(4, 3)), Color("#e6c46b"))
    if cargo > 0 or carried_eggs > 0 or carried_milk > 0 or carried_wool > 0:
        draw_rect(Rect2(Vector2(-width * 0.5 + 6, cab_back_y + 10), Vector2(width - 12, 12)), Color("#d0a65e"))
        draw_line(Vector2(-width * 0.5 + 8, cab_back_y + 10), Vector2(width * 0.5 - 8, cab_back_y + 10), Color("#f1d59a"), 1.2)
    # Model-specific utility details: flat classic bed, Mazda bed ribs, Zamyad rails,
    # Hilux roll bar and GMC heavy-duty rear protection.
    match vehicle_index:
        0:
            for rib in range(3):
                var rib_y := cab_back_y + 10.0 + float(rib) * 7.0
                draw_line(Vector2(-width * 0.5 + 6, rib_y), Vector2(width * 0.5 - 6, rib_y), Color("#c1c6c1", 0.65), 1.0)
        1:
            for rib in range(4):
                var rib_y := cab_back_y + 7.0 + float(rib) * 6.0
                draw_line(Vector2(-width * 0.5 + 5, rib_y), Vector2(width * 0.5 - 5, rib_y), Color("#a9c1c8", 0.72), 1.0)
        2:
            draw_line(Vector2(-width * 0.5 + 4, cab_back_y + 8), Vector2(width * 0.5 - 4, cab_back_y + 8), Color("#e5c27b"), 2.0)
            draw_line(Vector2(-width * 0.5 + 4, bed_end_y - 8), Vector2(width * 0.5 - 4, bed_end_y - 8), Color("#e5c27b"), 2.0)
        3:
            for side in [-1.0, 1.0]:
                draw_line(Vector2(side * (width * 0.5 - 4), cab_back_y + 5), Vector2(side * (width * 0.5 - 4), bed_end_y - 5), Color("#303b32"), 3.0)
            draw_line(Vector2(-width * 0.5 + 4, cab_back_y + 5), Vector2(width * 0.5 - 4, cab_back_y + 5), Color("#303b32"), 3.0)
        4:
            draw_rect(Rect2(Vector2(-width * 0.5 + 2, bed_end_y - 7), Vector2(width - 4, 4)), Color("#c3c4bd"))
            draw_line(Vector2(-width * 0.5 + 5, cab_back_y + 6), Vector2(width * 0.5 - 5, cab_back_y + 6), Color("#d0cfc5"), 1.5)
    if vehicle_damage > 35.0:
        var damage_alpha := clampf(vehicle_damage / 100.0, 0.25, 0.8)
        draw_line(Vector2(-width * 0.5 + 5, front_y + cab_length * 0.7), Vector2(-width * 0.5 + 11, front_y + cab_length * 0.78), Color(0.28, 0.20, 0.16, damage_alpha), 1.5)
        draw_line(Vector2(width * 0.5 - 8, bed_end_y - 13), Vector2(width * 0.5 - 3, bed_end_y - 8), Color(0.28, 0.20, 0.16, damage_alpha), 1.5)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_shop_building() -> void:
    # A dedicated village general store placed away from the starter farm.
    var p := _world_point(Vector2(11, -10))
    draw_ellipse_safe(p + Vector2(0, 34), Vector2(76, 19), Color(0, 0, 0, 0.22))
    draw_rect(Rect2(p + Vector2(-49, -42), Vector2(98, 76)), Color("#8c6847"), true)
    draw_rect(Rect2(p + Vector2(-43, -36), Vector2(86, 66)), Color("#c49a62"), true)
    draw_colored_polygon(PackedVector2Array([p + Vector2(-58, -37), p + Vector2(0, -82), p + Vector2(58, -37)]), Color("#713f32"))
    draw_colored_polygon(PackedVector2Array([p + Vector2(-50, -39), p + Vector2(0, -76), p + Vector2(50, -39)]), Color("#a65c43"))
    draw_rect(Rect2(p + Vector2(-18, -4), Vector2(36, 40)), Color("#4d3529"), true)
    draw_rect(Rect2(p + Vector2(-13, 1), Vector2(26, 34)), Color("#a8794e"), true)
    draw_rect(Rect2(p + Vector2(-37, -22), Vector2(19, 20)), Color("#9fc5c8"), true)
    draw_rect(Rect2(p + Vector2(18, -22), Vector2(19, 20)), Color("#9fc5c8"), true)
    draw_rect(Rect2(p + Vector2(-34, -67), Vector2(68, 17)), Color("#49372b"), true)
    draw_rect(Rect2(p + Vector2(-32, -65), Vector2(64, 13)), Color("#d6b66e"), false, 1.0)
    # Shop entry is proximity-based; no permanent shop sign is displayed.

func _draw_studio_billboard() -> void:
    var p := _world_point(Vector2(-2.2, 4.1))
    draw_rect(Rect2(p + Vector2(-4, 4), Vector2(8, 58)), Color("#594632"), true)
    draw_rect(Rect2(p + Vector2(-57, -43), Vector2(114, 48)), Color("#3d3027"), true)
    draw_rect(Rect2(p + Vector2(-53, -39), Vector2(106, 40)), Color("#20382f"), true)
    draw_rect(Rect2(p + Vector2(-53, -39), Vector2(106, 40)), Color("#d9b66d"), false, 2.0)
    _text("ZARIN STUDIO", p + Vector2(-43, -15), 13, Color("#ffe4a0"))
    draw_line(p + Vector2(-4, 8), p + Vector2(-4, 56), Color("#7d6244"), 5.0)


func _purchase_outfit(index: int) -> void:
    if index < 0 or index > 2:
        return
    if outfit_index == index:
        _say("این لباس همین حالا پوشیده شده است.")
        return
    if index > 0 and (money < 3 or diamonds < 1):
        _say("برای این لباس به ۳ سکه و ۱ الماس نیاز داری.")
        return
    var previous_money := money
    var previous_diamonds := diamonds
    var previous_outfit := outfit_index
    if index > 0:
        money -= 3
        diamonds -= 1
    outfit_index = index
    if _save_game_silent():
        _say("لباس جدید انتخاب شد؛ ظاهر کاراکترت تغییر کرد.")
    else:
        money = previous_money
        diamonds = previous_diamonds
        outfit_index = previous_outfit
        _say("ذخیره لباس ناموفق بود؛ خرید لغو شد.")


func _draw_farm_facilities() -> void:
    # Small practical details make the farm feel worked-in without cluttering the starter fields.
    var tank := _world_point(Vector2(4.0, -0.8)) + Vector2(0, -4)
    draw_ellipse_safe(tank + Vector2(0, 19), Vector2(19, 7), Color(0, 0, 0, 0.20))
    draw_rect(Rect2(tank + Vector2(-14, -20), Vector2(28, 38)), Color("#806247"), true)
    draw_rect(Rect2(tank + Vector2(-11, -17), Vector2(22, 32)), Color("#9b7954"), true)
    draw_rect(Rect2(tank + Vector2(-12, -9), Vector2(24, 9)), Color("#4c91a0"), true)
    draw_line(tank + Vector2(-11, -8), tank + Vector2(10, -8), Color("#a8d7d7"), 1.2, true)
    draw_ellipse_safe(tank + Vector2(0, -20), Vector2(14, 4), Color("#5d4632"))
    draw_ellipse_safe(tank + Vector2(0, -21), Vector2(10, 2.5), Color("#b18a5e"))
    draw_line(tank + Vector2(14, 1), tank + Vector2(23, 1), Color("#657b79"), 3.0, true)
    draw_line(tank + Vector2(23, 1), tank + Vector2(23, 13), Color("#657b79"), 3.0, true)
    var compost_point := _world_point(Vector2(4.0, 1.0))
    draw_ellipse_safe(compost_point + Vector2(0, 7), Vector2(19, 8), Color("#59452e"))
    draw_ellipse_safe(compost_point + Vector2(0, 2), Vector2(15, 7), Color("#765333"))
    draw_line(compost_point + Vector2(-8, 0), compost_point + Vector2(7, -5), Color("#a78a57"), 2.0, true)
    _text("آب", tank + Vector2(-6, -29), 10, Color("#d6e8df"))

func _farm_status() -> Dictionary:
    var ready := 0
    var growing := 0
    var moist := 0
    var poor_soil := 0
    for i in range(crop_stage.size()):
        if crop_stage[i] == 3:
            ready += 1
        elif crop_stage[i] > 0:
            growing += 1
        if watered[i]:
            moist += 1
        if soil_quality[i] < 45:
            poor_soil += 1
    return {"ready":ready, "growing":growing, "moist":moist, "poor_soil":poor_soil}

func _draw_decor() -> void:
    var horizon := _world_point(Vector2(0, -9)) + Vector2(0, -28)
    draw_rect(Rect2(Vector2(0, horizon.y + 35), Vector2(get_viewport_rect().size.x, 120)), Color("#8fae72", 0.12), true)
    for ridge in range(5):
        var rx := float(ridge) * 270.0 - 120.0
        var ry := horizon.y + float((ridge * 17) % 29)
        draw_rect(Rect2(Vector2(rx, ry), Vector2(190, 42)), Color("#6f9866", 0.16), true)
        draw_rect(Rect2(Vector2(rx + 28, ry - 15), Vector2(128, 18)), Color("#a7bd7d", 0.12), true)
    for village in range(4):
        var vx := 90.0 + float(village) * 285.0
        var vy := horizon.y + 24.0 + float((village * 11) % 18)
        draw_rect(Rect2(Vector2(vx, vy), Vector2(48, 34)), Color("#b99568", 0.26), true)
        draw_colored_polygon(PackedVector2Array([Vector2(vx - 5, vy + 2), Vector2(vx + 24, vy - 18), Vector2(vx + 54, vy + 2)]), Color("#8d5947", 0.30))
        draw_rect(Rect2(Vector2(vx + 19, vy + 15), Vector2(10, 19)), Color("#594b3b", 0.25), true)
    # Layered tree line, bushes and a small flower border frame the farm.
    _draw_tree(Vector2(-11, -7), 1.18, Color("#a5bd77"))
    _draw_tree(Vector2(-8, -8), 0.92, Color("#b2c987"))
    _draw_tree(Vector2(10, -8), 1.12, Color("#9ebd78"))
    _draw_tree(Vector2(12, -4), 0.98, Color("#b4c47d"))
    _draw_tree(Vector2(-12, 2), 1.05, Color("#a8c27d"))
    _draw_tree(Vector2(-10, 7), 1.2, Color("#91b36e"))
    _draw_tree(Vector2(10, 7), 1.16, Color("#a6c27b"))
    _draw_tree(Vector2(13, 3), 0.9, Color("#b7c987"))
    # Fence posts and rails now form a readable enclosure rather than isolated stakes.
    for x in range(-2, 4):
        var post := _world_point(Vector2(x, -2))
        draw_rect(Rect2(post + Vector2(-3, -22), Vector2(6, 24)), Color("#76543a"), true)
        draw_rect(Rect2(post + Vector2(-5, -25), Vector2(10, 5)), Color("#c29a62"), true)
        draw_rect(Rect2(post + Vector2(-4, -15), Vector2(8, 3)), Color("#d0a56b"), true)
    for x in range(-2, 3):
        var rail_start := _world_point(Vector2(x, -2)) + Vector2(4, -15)
        var rail_end := _world_point(Vector2(x + 1, -2)) + Vector2(-4, -15)
        draw_line(rail_start, rail_end, Color("#b88a56"), 4.0, false)
        draw_line(rail_start + Vector2(0, 7), rail_end + Vector2(0, 7), Color("#8a6240"), 3.0, false)
    for y in range(-1, 2):
        var post := _world_point(Vector2(4, y))
        draw_rect(Rect2(post + Vector2(-3, -22), Vector2(6, 24)), Color("#76543a"), true)
        draw_rect(Rect2(post + Vector2(-5, -25), Vector2(10, 5)), Color("#c29a62"), true)
    for y in range(-1, 1):
        var rail_start := _world_point(Vector2(4, y)) + Vector2(-3, -15)
        var rail_end := _world_point(Vector2(4, y + 1)) + Vector2(-3, -15)
        draw_line(rail_start, rail_end, Color("#b88a56"), 4.0, false)
        draw_line(rail_start + Vector2(0, 7), rail_end + Vector2(0, 7), Color("#8a6240"), 3.0, false)
    # Pixel-cluster flower beds add color near paths, not over the usable crop plots.
    for flower_index in range(7):
        var fp := _world_point(Vector2(-7.0 + float(flower_index) * 0.55, -1.0)) + Vector2(0, -4)
        draw_rect(Rect2(fp + Vector2(-1, -2), Vector2(2, 7)), Color("#527b43"), true)
        var petal := Color("#f0d27c") if flower_index % 2 == 0 else Color("#e8a9a0")
        draw_rect(Rect2(fp + Vector2(-4, -7), Vector2(4, 4)), petal, true)
        draw_rect(Rect2(fp + Vector2(2, -7), Vector2(4, 4)), petal, true)
        draw_rect(Rect2(fp + Vector2(-1, -4), Vector2(3, 3)), Color("#9b7041"), true)
    # Low shrubs use chunky stepped silhouettes and a two-tone leaf palette.
    var bush_count := 2 if settings_quality == 0 else 4
    for bush_index in range(bush_count):
        var bp := _world_point(Vector2(8.0 + float(bush_index) * 0.65, 1.0)) + Vector2(0, -5)
        draw_rect(Rect2(bp + Vector2(-13, -8), Vector2(26, 13)), Color("#3e693b"), true)
        draw_rect(Rect2(bp + Vector2(-9, -13), Vector2(18, 8)), Color("#5d8a48"), true)
        draw_rect(Rect2(bp + Vector2(-5, -15), Vector2(7, 4)), Color("#8eb65c"), true)

func _draw_animals() -> void:
    # Separate pens keep poultry and cattle visually distinct.
    _draw_livestock_pen(Vector2(-5.0, -4.0), Color("#b58a58"), "مرغداری")
    _draw_livestock_pen(Vector2(-5.0, -6.8), Color("#9c7951"), "گاوداری")
    _draw_livestock_pen(Vector2(-9.0, -6.8), Color("#b58a58"), "گوسفندداری")
    for i in range(chickens):
        var p := _world_point(Vector2(-5.0 + float(i % 4) * 0.45, -3.2 + float(i / 4) * 0.35))
        var bob := roundf(animal_bob * (0.5 + float(i % 3) * 0.2))
        p.y += bob
        var peck := roundf(sin(anim_time * 4.0 + float(i)) * 1.5)
        draw_rect(Rect2(p + Vector2(-17, 15), Vector2(34, 6)), Color("#2c3928", 0.22), true)
        draw_rect(Rect2(p + Vector2(-7, 9), Vector2(3, 8)), Color("#c77b3f"), true)
        draw_rect(Rect2(p + Vector2(5, 9), Vector2(3, 8)), Color("#c77b3f"), true)
        draw_rect(Rect2(p + Vector2(-14, -3), Vector2(28, 17)), Color("#f0e5c7"), true)
        draw_rect(Rect2(p + Vector2(-10, -7), Vector2(20, 6)), Color("#fff4d8"), true)
        draw_rect(Rect2(p + Vector2(-12, 3), Vector2(12, 8)), Color("#d9c8a4"), true)
        draw_rect(Rect2(p + Vector2(7, -13 + peck), Vector2(13, 13)), Color("#f3e8ce"), true)
        draw_rect(Rect2(p + Vector2(9, -17 + peck), Vector2(4, 5)), Color("#bd5142"), true)
        draw_rect(Rect2(p + Vector2(19, -8 + peck), Vector2(6, 4)), Color("#e4a449"), true)
        draw_rect(Rect2(p + Vector2(16, -10 + peck), Vector2(2, 2)), Color("#342d27"), true)
        draw_rect(Rect2(p + Vector2(-12, -1), Vector2(10, 3)), Color("#fffaf0"), true)
        draw_rect(Rect2(p + Vector2(-4, 5), Vector2(9, 3)), Color("#cbb993"), true)
        draw_circle(p + Vector2(24, -10 + peck), 1.2, Color("#fff7df"))
    for i in range(sheep):
        var p := _world_point(Vector2(-9.0 + float(i % 3) * 0.55, -6.8 + float(i / 3) * 0.45))
        p.y += roundf(animal_bob * 0.25)
        var wool_bob := roundf(sin(anim_time * 1.8 + float(i)) * 1.0)
        draw_rect(Rect2(p + Vector2(-24, 19), Vector2(48, 7)), Color("#2c3928", 0.20), true)
        for leg in range(4):
            var lx := -16.0 + float(leg % 2) * 22.0
            var ly := 11.0 + float(int(leg / 2)) * 9.0
            draw_rect(Rect2(p + Vector2(lx, ly), Vector2(6, 12)), Color("#4b4039"), true)
            draw_rect(Rect2(p + Vector2(lx - 1, ly + 9), Vector2(8, 4)), Color("#3a302b"), true)
        draw_circle(p + Vector2(-15, 0 + wool_bob), 12, Color("#f4efe2"))
        draw_circle(p + Vector2(-4, -7 + wool_bob), 13, Color("#fff9eb"))
        draw_circle(p + Vector2(9, -5 + wool_bob), 13, Color("#eee8d9"))
        draw_circle(p + Vector2(17, 3 + wool_bob), 10, Color("#f7f1e5"))
        draw_rect(Rect2(p + Vector2(15, -12 + wool_bob), Vector2(17, 22)), Color("#eee7d9"), true)
        draw_rect(Rect2(p + Vector2(24, -6 + wool_bob), Vector2(14, 14)), Color("#c99b7d"), true)
        draw_rect(Rect2(p + Vector2(34, -2 + wool_bob), Vector2(4, 4)), Color("#332c29"), true)
        draw_rect(Rect2(p + Vector2(25, -16 + wool_bob), Vector2(7, 5)), Color("#c8b7a3"), true)
    for i in range(cows):
        var p := _world_point(Vector2(-5.5 + float(i % 3) * 0.8, -6.8 + float(i / 3) * 0.5))
        var bob := roundf(animal_bob * 0.35)
        p.y += bob
        var tail_sway := roundf(sin(anim_time * 2.0 + float(i)) * 3.0)
        draw_rect(Rect2(p + Vector2(-29, 22), Vector2(58, 8)), Color("#2c3928", 0.22), true)
        draw_rect(Rect2(p + Vector2(-26, -1 + tail_sway), Vector2(4, 24)), Color("#eee9dc"), true)
        draw_rect(Rect2(p + Vector2(-27, 18 + tail_sway), Vector2(5, 7)), Color("#55453b"), true)
        for leg in range(4):
            var lx := -20.0 + float(leg) * 13.0
            draw_rect(Rect2(p + Vector2(lx, 13), Vector2(7, 17)), Color("#f0eee3"), true)
            draw_rect(Rect2(p + Vector2(lx - 1, 28), Vector2(9, 5)), Color("#594b43"), true)
        var breath := roundf(sin(anim_time * 1.6 + float(i) * 1.4) * 1.2) if settings_quality >= 1 else 0.0
        draw_rect(Rect2(p + Vector2(-27, -10 - breath), Vector2(53, 29 + breath)), Color("#f3efe3"), true)
        draw_rect(Rect2(p + Vector2(-20, -14), Vector2(39, 6)), Color("#fffaf0"), true)
        draw_rect(Rect2(p + Vector2(-22, -7), Vector2(13, 12)), Color("#4c4540"), true)
        draw_rect(Rect2(p + Vector2(5, -11), Vector2(13, 14)), Color("#4c4540"), true)
        draw_rect(Rect2(p + Vector2(-5, 7), Vector2(12, 8)), Color("#4c4540"), true)
        draw_rect(Rect2(p + Vector2(18, -12), Vector2(15, 20)), Color("#f1ede2"), true)
        draw_rect(Rect2(p + Vector2(24, -6), Vector2(14, 14)), Color("#f0e7d8"), true)
        draw_rect(Rect2(p + Vector2(27, 2), Vector2(13, 9)), Color("#d69a91"), true)
        draw_rect(Rect2(p + Vector2(35, -8), Vector2(3, 3)), Color("#34302b"), true)
        draw_rect(Rect2(p + Vector2(20, -16), Vector2(5, 5)), Color("#d7c8a9"), true)
        draw_rect(Rect2(p + Vector2(31, -15), Vector2(5, 4)), Color("#d7c8a9"), true)
        draw_line(p + Vector2(22, -13), p + Vector2(17, -20), Color("#e7dfc9"), 3.0, false)
        draw_line(p + Vector2(31, -13), p + Vector2(37, -20), Color("#e7dfc9"), 3.0, false)
        draw_circle(p + Vector2(34, 1), 1.6, Color("#76544a"))
        draw_rect(Rect2(p + Vector2(-22, 27), Vector2(9, 3)), Color("#bcb7a9"), true)


func _draw_livestock_pen(world_position: Vector2, wood_color: Color, sign_text: String) -> void:
    var pen := _world_point(world_position)
    draw_rect(Rect2(pen + Vector2(-52, 18), Vector2(104, 7)), Color("#59442f", 0.22), true)
    for side in range(6):
        var fx := pen.x - 46.0 + float(side) * 18.0
        draw_rect(Rect2(Vector2(fx, pen.y - 7), Vector2(4, 29)), wood_color.darkened(0.12), true)
        draw_rect(Rect2(Vector2(fx - 2, pen.y - 10), Vector2(8, 4)), wood_color.lightened(0.18), true)
    draw_line(pen + Vector2(-46, 1), pen + Vector2(46, 1), wood_color, 4.0, false)
    draw_line(pen + Vector2(-46, 11), pen + Vector2(46, 11), wood_color.darkened(0.15), 3.0, false)
    draw_rect(Rect2(pen + Vector2(34, 18), Vector2(22, 10)), Color("#806247"), true)
    draw_rect(Rect2(pen + Vector2(37, 19), Vector2(16, 6)), Color("#70b7c0"), true)
    # Bedding, feed rack and water trough give every enclosure a functional farm identity.
    draw_rect(Rect2(pen + Vector2(-39, 5), Vector2(30, 8)), Color("#b99a61", 0.72), true)
    for straw in range(5):
        var straw_x := pen.x - 36.0 + float(straw) * 6.0
        draw_line(Vector2(straw_x, pen.y + 8), Vector2(straw_x + 4, pen.y + 3), Color("#e4c879"), 1.4, false)
    draw_rect(Rect2(pen + Vector2(20, 4), Vector2(23, 13)), Color("#75513a"), true)
    draw_rect(Rect2(pen + Vector2(22, 2), Vector2(19, 5)), Color("#b58a54"), true)
    draw_rect(Rect2(pen + Vector2(22, 8), Vector2(19, 6)), Color("#7b9d58"), true)
    draw_rect(Rect2(pen + Vector2(-31, -31), Vector2(62, 16)), Color("#5b402c"), true)
    draw_rect(Rect2(pen + Vector2(-29, -29), Vector2(58, 12)), Color("#d4b16e"), false, 1.0)
    _text(sign_text, pen + Vector2(-26, -20), 10, Color("#fff0c8"))


func _draw_villager() -> void:
    var p := _world_point(villager_pos)
    var bob := roundf(sin(villager_anim * 2.4) * 1.5)
    var step := roundf(sin(villager_anim * 5.0) * 2.0)
    draw_rect(Rect2(p + Vector2(-16, 24), Vector2(32, 6)), Color("#263528", 0.22), true)
    # حاج رضا: a distinct village elder silhouette in original chunky pixel art.
    draw_rect(Rect2(p + Vector2(-11, 12 + step), Vector2(8, 15)), Color("#39465a"), true)
    draw_rect(Rect2(p + Vector2(3, 12 - step), Vector2(8, 15)), Color("#39465a"), true)
    draw_rect(Rect2(p + Vector2(-12, 24 + step), Vector2(10, 5)), Color("#4b3428"), true)
    draw_rect(Rect2(p + Vector2(2, 24 - step), Vector2(10, 5)), Color("#4b3428"), true)
    var arm_swing := roundf(sin(villager_anim * 5.0 + 1.2) * 2.0)
    draw_rect(Rect2(p + Vector2(-20, 2 + bob - arm_swing), Vector2(7, 15)), Color("#b98562"), true)
    draw_rect(Rect2(p + Vector2(13, 2 + bob + arm_swing), Vector2(7, 15)), Color("#b98562"), true)
    draw_rect(Rect2(p + Vector2(-17, -2 + bob), Vector2(34, 24)), Color("#536d4c"), true)
    draw_rect(Rect2(p + Vector2(-14, 1 + bob), Vector2(28, 17)), Color("#6f8955"), true)
    draw_rect(Rect2(p + Vector2(-19, 1 + bob), Vector2(7, 17)), Color("#b98562"), true)
    draw_rect(Rect2(p + Vector2(12, 1 + bob), Vector2(7, 17)), Color("#b98562"), true)
    draw_rect(Rect2(p + Vector2(-6, -8 + bob), Vector2(12, 10)), Color("#c58e68"), true)
    draw_rect(Rect2(p + Vector2(-10, -23 + bob), Vector2(20, 17)), Color("#c9916d"), true)
    draw_rect(Rect2(p + Vector2(-10, -24 + bob), Vector2(20, 7)), Color("#554334"), true)
    draw_rect(Rect2(p + Vector2(-13, -20 + bob), Vector2(26, 5)), Color("#76543a"), true)
    draw_rect(Rect2(p + Vector2(-7, -15 + bob), Vector2(3, 3)), Color("#342d27"), true)
    draw_rect(Rect2(p + Vector2(4, -15 + bob), Vector2(3, 3)), Color("#342d27"), true)
    draw_rect(Rect2(p + Vector2(-3, -9 + bob), Vector2(7, 3)), Color("#f0e2d0"), true)
    draw_rect(Rect2(p + Vector2(-2, -8 + bob), Vector2(5, 2)), Color("#765b49"), true)
    draw_rect(Rect2(p + Vector2(-6, 8 + bob), Vector2(12, 3)), Color("#d6b06b"), true)


func _produce_animal_goods() -> bool:
    var animals := chickens + cows + sheep
    if animals <= 0:
        return true
    var ration: Dictionary = _allocate_animal_feed(feed)
    var fed_chickens := int(ration["chickens"])
    var fed_cows := int(ration["cows"])
    var fed_sheep := int(ration["sheep"])
    var fed_animals := fed_chickens + fed_cows + fed_sheep
    if fed_animals <= 0:
        _say("خوراک دام تمام شده است؛ برای تولید دوباره خوراک تهیه کن.")
        return true
    var previous_feed := feed
    var previous_eggs := eggs
    var previous_milk := milk
    var previous_wool := wool
    feed -= fed_animals
    var care_bonus := 1.0 + float(animal_happiness) / 100.0 * 0.25
    eggs += int(round(float(fed_chickens) * care_bonus))
    milk += int(round(float(fed_cows) * care_bonus))
    wool += int(round(float(fed_sheep) * care_bonus))
    if not _save_game_silent():
        feed = previous_feed
        eggs = previous_eggs
        milk = previous_milk
        wool = previous_wool
        _say("ذخیره تولید دام ناموفق بود؛ خوراک و محصولات به حالت قبل برگشت.")
        return false
    if fed_animals == animals:
        _say("همه دام‌ها تغذیه شدند؛ شادی %d%% تولید را افزایش داد." % animal_happiness)
    else:
        _say("خوراک فقط به بخشی از دام‌ها رسید؛ تولید متناسب با دام‌های تغذیه‌شده ذخیره شد.")
    return true


func _allocate_animal_feed(available_feed: int) -> Dictionary:
    var animal_total := chickens + cows + sheep
    if animal_total <= 0 or available_feed <= 0:
        return {"chickens":0, "cows":0, "sheep":0}
    var ration_total := mini(available_feed, animal_total)
    var animal_counts: Array[int] = [chickens, cows, sheep]
    var fed_counts: Array[int] = [0, 0, 0]
    var remainders: Array[float] = [0.0, 0.0, 0.0]
    var allocated := 0
    for i in range(3):
        var exact_share := float(ration_total * animal_counts[i]) / float(animal_total)
        fed_counts[i] = mini(animal_counts[i], int(floor(exact_share)))
        remainders[i] = exact_share - float(fed_counts[i])
        allocated += fed_counts[i]
    var remaining := ration_total - allocated
    while remaining > 0:
        var best_index := -1
        var best_remainder := -1.0
        for i in range(3):
            if fed_counts[i] < animal_counts[i] and remainders[i] > best_remainder:
                best_remainder = remainders[i]
                best_index = i
        if best_index < 0:
            break
        fed_counts[best_index] += 1
        remainders[best_index] = -1.0
        remaining -= 1
    return {"chickens":fed_counts[0], "cows":fed_counts[1], "sheep":fed_counts[2]}

func _care_for_animals() -> void:
    if chickens + cows + sheep <= 0:
        _say("هنوز دامی نداری؛ از فروشگاه روستا مرغ، گاو یا گوسفند بخر.")
        return
    if animals_petted_today:
        _say("امروز به دام‌ها رسیدگی کرده‌ای؛ فردا دوباره به دیدنشان بیا.")
        return
    var previous_happiness := animal_happiness
    var previous_petted := animals_petted_today
    animals_petted_today = true
    animal_happiness = mini(100, animal_happiness + 15)
    if _save_game_silent():
        _say("به دام‌ها رسیدگی کردی. شادابی آن‌ها به %d%% رسید؛ خوراک کافی هم برای تولید لازم است." % animal_happiness)
    else:
        animal_happiness = previous_happiness
        animals_petted_today = previous_petted
        _say("ذخیره رسیدگی به دام‌ها ناموفق بود؛ تغییرات اعمال نشد.")

func _talk_to_villager() -> void:
    if villager_last_chat_day != day:
        var previous_friendship := villager_friendship
        var previous_chat_day := villager_last_chat_day
        villager_friendship = mini(30, villager_friendship + 1)
        villager_last_chat_day = day
        if not _save_game_silent():
            villager_friendship = previous_friendship
            villager_last_chat_day = previous_chat_day
            _say("گفتگو ثبت نشد؛ دوباره امتحان کن.")
            return

    var line := "سلام همسایه! خوشحالم که هر روز به آبادی سر می‌زنی."
    if mission_index == 0:
        line = "اول چند بذر بکار و محصولت را آبیاری کن؛ زمین با صبر به تو برکت می‌دهد."
    elif mission_index == 1:
        line = "محصول رسیده را با وانت به بازار ببر؛ صبح‌ها قیمت‌ها را بررسی کن."
    elif villager_friendship >= 10:
        line = "به تو اعتماد دارم؛ اگر همین‌طور ادامه بدهی، این روستا روزی به یک آبادی بزرگ تبدیل می‌شود."
    elif weather_state == 2:
        line = "باران نعمت خداست؛ امروز زمین‌هایت بدون آب‌پاش هم سیراب می‌شوند."
    elif chickens + cows + sheep == 0:
        line = "اگر خواستی دامداری راه بیندازی، اول خوراک دام کافی تهیه کن."
    elif money < 2500:
        line = "فعلاً خرج اضافه نکن؛ فروش منظم محصول، سرمایه مزرعه را زیاد می‌کند."
    elif villager_friendship >= 5:
        line = "بازار را خوب زیر نظر بگیر؛ قیمت محصولات هر روز کمی تغییر می‌کند."
    else:
        line = "آبادی با تلاش تو آبادتر می‌شود. هر روز سری به بازار و همسایه‌ها بزن."
    _say("حاج رضا (رفاقت %d/30): %s" % [villager_friendship, line])

func _draw_player() -> void:
    if in_vehicle:
        return
    var p := _world_point(player_pos)
    var input_move := Input.get_vector("move_left", "move_right", "move_up", "move_down")
    var moving := touch_move.length() > 0.12 or input_move.length() > 0.12
    var phase := sin(anim_time * 11.0) if moving else 0.0
    var bob := roundf(absf(phase) * 1.2) if moving else roundf(sin(anim_time * 2.0) * 0.5)
    var leg_left := roundf(phase * 3.0) if moving else 0.0
    var leg_right := -leg_left
    draw_rect(Rect2(p + Vector2(-20, 25), Vector2(40, 7)), Color("#263528", 0.24), true)
    var arm_swing := roundf(phase * 2.5) if moving else roundf(sin(anim_time * 1.5) * 0.7)
    draw_rect(Rect2(p + Vector2(-19, bob - arm_swing), Vector2(7, 16)), Color("#bd8651"), true)
    draw_rect(Rect2(p + Vector2(12, bob + arm_swing), Vector2(7, 16)), Color("#bd8651"), true)
    # Boots and animated trouser legs.
    draw_rect(Rect2(p + Vector2(-11, 13 + leg_left), Vector2(8, 15)), Color("#34485a"), true)
    draw_rect(Rect2(p + Vector2(3, 13 + leg_right), Vector2(8, 15)), Color("#34485a"), true)
    draw_rect(Rect2(p + Vector2(-13, 25 + leg_left), Vector2(12, 5)), Color("#4b3428"), true)
    draw_rect(Rect2(p + Vector2(1, 25 + leg_right), Vector2(12, 5)), Color("#4b3428"), true)
    # Jacket, belt and sleeves, each with a one-pixel highlight.
    var outfit_colors: Array[Color] = [Color("#a66d3f"), Color("#547c9d"), Color("#8d4b5c")]
    var shirt_color := outfit_colors[clampi(outfit_index, 0, outfit_colors.size() - 1)]
    draw_rect(Rect2(p + Vector2(-17, -4 + bob), Vector2(34, 24)), shirt_color.darkened(0.28), true)
    draw_rect(Rect2(p + Vector2(-14, -2 + bob), Vector2(28, 18)), shirt_color, true)
    draw_rect(Rect2(p + Vector2(-19, -1 + bob), Vector2(7, 18)), Color("#bd8651"), true)
    draw_rect(Rect2(p + Vector2(12, -1 + bob), Vector2(7, 18)), Color("#bd8651"), true)
    draw_rect(Rect2(p + Vector2(-14, 14 + bob), Vector2(28, 4)), Color("#59412e"), true)
    draw_rect(Rect2(p + Vector2(-2, -1 + bob), Vector2(4, 17)), Color("#e0b875"), true)
    draw_rect(Rect2(p + Vector2(-1, 6 + bob), Vector2(3, 3)), Color("#f2d58a"), true)
    # Neck, face, hair and the recognizable straw farmer hat.
    draw_rect(Rect2(p + Vector2(-6, -11 + bob), Vector2(12, 10)), Color("#c58b65"), true)
    draw_rect(Rect2(p + Vector2(-11, -27 + bob), Vector2(22, 18)), Color("#dca47b"), true)
    var hair_color := Color("#65442f")
    draw_rect(Rect2(p + Vector2(-12, -28 + bob), Vector2(24, 7)), hair_color, true)
    draw_rect(Rect2(p + Vector2(-12, -23 + bob), Vector2(5, 12)), hair_color, true)
    draw_rect(Rect2(p + Vector2(7, -23 + bob), Vector2(5, 12)), hair_color, true)
    if character_gender == 1:
        draw_rect(Rect2(p + Vector2(-13, -25 + bob), Vector2(4, 17)), Color("#4c3329"), true)
        draw_rect(Rect2(p + Vector2(9, -25 + bob), Vector2(4, 17)), Color("#4c3329"), true)
    draw_rect(Rect2(p + Vector2(-7, -20 + bob), Vector2(3, 3)), Color("#382c27"), true)
    draw_rect(Rect2(p + Vector2(4, -20 + bob), Vector2(3, 3)), Color("#382c27"), true)
    draw_rect(Rect2(p + Vector2(-2, -15 + bob), Vector2(5, 3)), Color("#9c604e"), true)
    draw_rect(Rect2(p + Vector2(-19, -31 + bob), Vector2(38, 6)), Color("#8d693d"), true)
    draw_rect(Rect2(p + Vector2(-13, -38 + bob), Vector2(26, 9)), Color("#bd9654"), true)
    draw_rect(Rect2(p + Vector2(-10, -36 + bob), Vector2(20, 3)), Color("#d9b66f"), true)
    draw_rect(Rect2(p + Vector2(-18, -28 + bob), Vector2(36, 3)), Color("#e2c27a"), true)
    # Backpack strap and tiny stitched pocket make the farmer silhouette readable.
    draw_rect(Rect2(p + Vector2(10, -1 + bob), Vector2(3, 15)), Color("#59412e"), true)
    draw_rect(Rect2(p + Vector2(-10, 4 + bob), Vector2(8, 7)), Color("#805234"), true)
    draw_rect(Rect2(p + Vector2(-8, 5 + bob), Vector2(4, 2)), Color("#d8ad67"), true)


func _draw_hud() -> void:
    # Compact, readable top strip: date and a dedicated clock block.
    draw_rect(Rect2(18, 18, 455, 112), Color(0.035, 0.075, 0.06, 0.92), true)
    draw_rect(Rect2(18, 18, 455, 112), Color("#c7a45e"), false, 1.5)
    _text_left("آبادی  •  روز %d  •  %s  •  سال %d" % [day, _season_name(), _season_year()], Vector2(36, 48), 19, Color("#f5dfaa"), 330)
    draw_rect(Rect2(350, 29, 105, 45), Color("#263d30"), true)
    draw_rect(Rect2(350, 29, 105, 45), Color("#d8b66d"), false, 1.2)
    _text_left("%02d:00" % int(clock), Vector2(360, 61), 25, Color("#fff0c8"), 88)
    _text_left("سکه %d   •   الماس %d   •   بذر %d   •   محصول %d" % [money, diamonds, seeds, harvest], Vector2(36, 83), 16, Color.WHITE, 410)
    _text_left("هوا  %s   •   مرغ %d   گاو %d   گوسفند %d" % [_weather_name(), chickens, cows, sheep], Vector2(36, 111), 14, Color("#d5e5cf"), 410)
    _hud_button(pause_button_rect, "تنظیمات", Color("#594532"))
    var farm_info := _farm_status()
    # Tutorial and farm status sit together directly below the date/time strip.
    var status_rect := Rect2(490, 18, 330, 112)
    draw_rect(status_rect, Color(0.035, 0.075, 0.06, 0.90), true)
    draw_rect(status_rect, Color("#c7a45e", 0.78), false, 1.2)
    _text_left("وضعیت مزرعه", Vector2(506, 44), 16, Color("#f0d99f"), 295)
    _text_left("رسیده %d   •   درحال‌رشد %d   •   مرطوب %d" % [farm_info["ready"], farm_info["growing"], farm_info["moist"]], Vector2(506, 70), 14, Color("#e5ead7"), 295)
    _text_left("خاک ضعیف: %d قطعه" % int(farm_info["poor_soil"]), Vector2(506, 98), 13, Color("#e8bf83") if int(farm_info["poor_soil"]) > 0 else Color("#b8c8b3"), 295)
    if not tutorial_completed and tutorial_step < TUTORIAL_STEPS.size():
        var tutorial_card := Rect2(835, 18, 390, 112)
        draw_rect(tutorial_card, Color("#213a2d", 0.94), true)
        draw_rect(tutorial_card, Color("#d8b66d"), false, 1.5)
        _text_left("راهنمای بازی  •  %d از %d" % [tutorial_step + 1, TUTORIAL_STEPS.size()], Vector2(852, 45), 15, Color("#f1d89c"), 355)
        _text_left(str(TUTORIAL_STEPS[tutorial_step]["text"]), Vector2(852, 77), 14, Color("#fff5df"), 355)
        draw_rect(Rect2(852, 103, 350, 5), Color("#4b5943"), true)
        draw_rect(Rect2(852, 103, 350.0 * float(tutorial_step) / float(TUTORIAL_STEPS.size()), 5), Color("#d8b66d"), true)
    if message_time > 0.0:
        var message_rect := Rect2(490, 142, 735, 48)
        draw_rect(message_rect, Color("#172820", 0.94), true)
        draw_rect(message_rect, Color("#d8b66d", 0.85), false, 1.2)
        _text_left(message, Vector2(508, 172), 15, Color("#fff5df"), 700)
    if daily_earned >= daily_goal and not daily_reward_claimed:
        _text_left("هدف روزانه کامل شد؛ پاداش در دفتر مأموریت‌ها آماده است.", Vector2(490, 207), 14, Color("#c4e7a4"), 650)
    if chickens + cows + sheep > 0:
        _text_left("شادابی دام‌ها: %d%%" % animal_happiness, Vector2(490, 229), 14, Color("#c4e7a4"), 250)
    if not in_vehicle and house_inside:
        _text_left("داخل خانه هستی؛ خروج، تلویزیون یا خوابیدن را انتخاب کن.", Vector2(490, 252), 14, Color("#f4df9a"), 650)
    elif not in_vehicle and _near(player_pos, Vector2(-4, -2), 2.8):
        _text_left("کنار خانه هستی؛ برای ورود یا ارتقا «اقدام» را بزن.", Vector2(490, 252), 14, Color("#f4df9a"), 650)
    elif not in_vehicle and house_level >= 3 and _near(player_pos, Vector2(3, -2), 2.5):
        _text_left("کنار انبار هستی؛ برای ذخیره محصولات «اقدام» را بزن.", Vector2(490, 252), 14, Color("#f4df9a"), 650)
    elif not in_vehicle and (_near(player_pos, Vector2(-5, -4), 2.2) or _near(player_pos, Vector2(-5, -6), 2.2) or _near(player_pos, Vector2(-9, -7), 2.2)):
        _text_left("کنار دام‌ها هستی؛ برای نوازش «اقدام» را بزن.", Vector2(490, 252), 14, Color("#f4df9a"), 650)
    elif not in_vehicle and _near(player_pos, villager_pos, 1.8):
        _text_left("حاج رضا نزدیک توست؛ اقدام برای گفتگو (رفاقت %d/30)." % villager_friendship, Vector2(490, 252), 14, Color("#f4df9a"), 650)
    elif not in_vehicle and _near(player_pos, Vector2(11, -10), 2.8):
        _text_left("به بقالی آبادی رسیدی؛ برای ورود «اقدام» را بزن.", Vector2(490, 252), 14, Color("#f4df9a"), 650)
    if achievement_toast_time > 0.0:
        _draw_achievement_toast()
    if active_panel != GamePanel.NONE:
        _draw_game_panel()

func _text_left(s: String, p: Vector2, size: int, color: Color, width: float = -1.0) -> void:
    draw_string(ui_font, p, s, HORIZONTAL_ALIGNMENT_LEFT, width, _ui_font_size(size), color)

func _hud_button(rect: Rect2, label: String, color: Color, selected: bool = false) -> void:
    draw_rect(rect, color.lightened(0.12) if selected else color, true)
    draw_rect(rect, Color("#d5b875") if selected else Color(0.75, 0.67, 0.48, 0.72), false, 1.3)
    draw_line(rect.position + Vector2(8, 5), rect.position + Vector2(rect.size.x - 8, 5), Color(1, 1, 1, 0.12), 1.0)
    draw_string(ui_font, Vector2(rect.position.x, rect.position.y + rect.size.y * 0.64), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, _ui_font_size(17), Color("#fff8e6"))

func _draw_game_panel() -> void:
    draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.015, 0.03, 0.025, 0.45), true)
    draw_rect(panel_rect, Color("#172820"), true)
    draw_rect(panel_rect, Color("#c7a45e"), false, 2.0)
    draw_rect(Rect2(332, 142, 616, 58), Color("#243d30"), true)
    var heading := "کوله‌پشتی" if active_panel == GamePanel.INVENTORY else ("فروشگاه آبادی" if active_panel == GamePanel.SHOP else ("دفتر روستا" if active_panel == GamePanel.JOURNAL else ("نقشه آبادی" if active_panel == GamePanel.MAP else ("خانه" if active_panel == GamePanel.HOUSE else "انبار محصولات"))))
    _text(heading, Vector2(0, 180), 27, Color("#f5dfaa"))
    _hud_button(panel_close_rect, "×", Color("#68483a"))
    match active_panel:
        GamePanel.INVENTORY:
            _text_left("کوله‌پشتی", Vector2(365, 225), 19, Color("#f1dfb8"), 520)
            _text_left("بذر موردنظرت را لمس کن تا برای کاشت انتخاب شود.", Vector2(365, 247), 13, Color("#b8c8b3"), 520)
            var inventory_items := _inventory_items()
            for i in range(inventory_items.size()):
                var col := i % 3
                var row := int(i / 3)
                var r := Rect2(350 + col * 198, 263 + row * 66, 186, 58)
                var item: Dictionary = inventory_items[i]
                var item_kind := str(item["kind"])
                var is_selected: bool = (item_kind == "seed" and str(crop_catalog[selected_crop]["id"]) == str(item["id"])) or (item_kind == "fertilizer" and selected_tool == "fertilize") or (item_kind == "pesticide" and selected_tool == "spray") or (item_kind == "compost" and selected_tool == "compost")
                var slot_color := Color("#38553d") if is_selected else Color("#263b30")
                draw_rect(r, Color("#18271f"), true)
                draw_rect(r, slot_color, true)
                draw_rect(r, Color("#e3c27b", 0.95) if is_selected else Color(0.78, 0.69, 0.49, 0.42), false, 1.5 if is_selected else 1.0)
                draw_rect(Rect2(r.position + Vector2(7, 7), Vector2(42, 42)), Color("#d2b56e", 0.16), true)
                _draw_item_icon(str(item["id"]), str(item["kind"]), r.position + Vector2(28, 29), Vector2(44, 44))
                _text_left(str(item["name"]), Vector2(r.position.x + 56, r.position.y + 23), 13, Color("#e5dcc4"), 124)
                _text_left("× " + str(item["count"]), Vector2(r.position.x + 56, r.position.y + 46), 17, Color("#fff0c8"), 124)
            _text_left("محصولات برداشت‌شده در چهار خانه جداگانه نگهداری می‌شوند.", Vector2(365, 590), 11, Color("#b8c8b3"), 520)
        GamePanel.SHOP:
            if shop_clothing_view:
                _text_left("لباس‌فروشی آبادی | ظاهر کاراکترت را تغییر بده", Vector2(365, 225), 15, Color("#f0dba9"), 540)
                var outfit_names := ["لباس کشاورزی", "لباس آبی", "لباس زرشکی"]
                for outfit_i in range(outfit_rects.size()):
                    var outfit_r := outfit_rects[outfit_i]
                    _hud_button(outfit_r, outfit_names[outfit_i] + "\\n" + ("انتخاب‌شده" if outfit_index == outfit_i else ("رایگان" if outfit_i == 0 else "۳ سکه + ۱ الماس")), Color("#526c43") if outfit_index == outfit_i else Color("#65465a"))
                _hud_button(shop_back_to_items_rect, "بازگشت به خدمات فروشگاه", Color("#526c43"))
            elif shop_animal_view:
                _text_left("دام موردنظرت را انتخاب کن؛ خرید از همین‌جا انجام می‌شود.", Vector2(365, 225), 14, Color("#d8d0bc"), 540)
                _hud_button(shop_chicken_rect, "🐔 مرغ\n۲۵۰ سکه", Color("#526c43"))
                _hud_button(shop_cow_rect, "🐄 گاو\n۹۰۰ سکه", Color("#526c43"))
                _hud_button(shop_sheep_rect, "🐑 گوسفند\n۶۵۰ سکه", Color("#526c43"))
                _text_left("مرغ تخم‌مرغ، گاو شیر و گوسفند پشم تولید می‌کند؛ خوراک دام فراموش نشود.", Vector2(365, 475), 13, Color("#f0dba9"), 540)
                _hud_button(shop_back_to_items_rect, "بازگشت به خدمات فروشگاه", Color("#526c43"))
            elif not shop_services_view:
                _text_left("برای خرید هر وسیله، تصویر آن را لمس کن.", Vector2(365, 218), 15, Color("#d8d0bc"), 520)
                var shop_items := _shop_items()
                for i in range(shop_items.size()):
                    var col := i % 3
                    var row := int(i / 3)
                    var r := Rect2(350 + col * 190, 232 + row * 96, 180, 86)
                    var item: Dictionary = shop_items[i]
                    draw_rect(r, Color("#20382b"), true)
                    draw_rect(r, Color("#c7a45e", 0.8), false, 1.2)
                    draw_rect(Rect2(r.position + Vector2(6, 6), Vector2(72, 72)), Color("#d2b56e", 0.12), true)
                    _draw_item_icon(str(item["id"]), str(item["kind"]), r.position + Vector2(42, 42), Vector2(62, 62))
                    _text_left(str(item["name"]), r.position + Vector2(84, 31), 13, Color("#fff0c8"), 90)
                    _text_left(str(item["amount"]) + " عدد  •  " + str(item["price"]) + " سکه", r.position + Vector2(84, 57), 11, Color("#d9c18a"), 92)
                _hud_button(shop_back_to_items_rect, "خدمات دیگر فروشگاه", Color("#526c43"))
            else:
                _text_left("خدمات و توسعه‌های روستا", Vector2(365, 218), 15, Color("#d8d0bc"), 520)
                _text_left("سکه: %d    الماس: %d" % [money, diamonds], Vector2(680, 218), 14, Color("#f0d99f"), 230)
                _hud_button(shop_supplies_rect, "کالاهای فروشگاه", Color("#526c43"))
                _hud_button(shop_animal_rect, "خرید دام", Color("#526c43"))
                _hud_button(shop_land_rect, "گسترش زمین", Color("#405b70"))
                _hud_button(shop_building_rect, "ساخت‌وساز", Color("#66513a"))
                var next_vehicle_index := -1
                for vehicle_option in range(vehicles.size()):
                    if not owned_vehicles.has(vehicle_option):
                        next_vehicle_index = vehicle_option
                        break
                var vehicle_cost_label := "همه خودروها خریداری شده‌اند" if next_vehicle_index < 0 else ("هزینه: %d سکه + %d الماس" % [int(vehicles[next_vehicle_index]["price"]), int(vehicles[next_vehicle_index].get("diamonds", 0))])
                _text_left(vehicle_cost_label, Vector2(640, 366), 12, Color("#f0d99f"), 240)
                _hud_button(shop_vehicle_rect, "خرید خودروی بعدی", Color("#4b5961"))
                _hud_button(shop_order_rect, "تحویل سفارش", Color("#66513a"))
                _hud_button(shop_refuel_rect, "سوخت‌گیری", Color("#405b70"))
                _hud_button(shop_repair_rect, "تعمیر خودرو", Color("#66513a"))
                _hud_button(shop_upgrade_rect, "ارتقای موتور، ظرفیت و باک خودرو", Color("#526c43"))
                _hud_button(clothing_rect, "ورود به لباس‌فروشی", Color("#81516a"))
                _hud_button(shop_back_to_items_rect, "بازگشت به بذر و لوازم", Color("#526c43"))
        GamePanel.JOURNAL:
            if show_help:
                _text_left("راهنمای آبادی", Vector2(365, 220), 17, Color("#d8d0bc"), 520)
                var help_lines := [
                    "حرکت: جوی‌استیک سمت چپ یا کلیدهای WASD",
                    "کاشت، آبیاری و برداشت: ابزار را انتخاب کن و زمین را لمس کن",
                    "نزدیک حاج رضا برو و دکمه اقدام را برای گفتگو بزن",
                    "محصول را با وانت بارگیری کن و در بازار بفروش",
                    "فروشگاه: خرید بذر، خوراک دام، مرغ، گاو، گوسفند، زمین و خودرو",
                    "دامداری: هر دام جایگاه جدا دارد؛ خوراک بده و از آن‌ها مراقبت کن؛ گوسفند پشم می‌دهد.",
                    "دفتر روستا: مأموریت‌ها، دستاوردها و پاداش روزانه"
                ]
                for i in range(help_lines.size()):
                    _text_left("• " + help_lines[i], Vector2(380, 265 + i * 42), 15, Color("#fff0c8"), 500)
            elif achievements_visible:
                _text_left("دستاوردها و جایزه‌های یک‌باره", Vector2(365, 220), 16, Color("#d8d0bc"), 520)
                for i in range(achievement_defs.size()):
                    var item: Dictionary = achievement_defs[i]
                    var y := 248.0 + float(i) * 34.0
                    var done := achievement_claimed[i]
                    draw_rect(Rect2(365, y - 21, 520, 29), Color("#294333" if done else "#202f28"), true)
                    _text_left(("✓ " if done else "○ ") + str(item["title"]), Vector2(380, y), 15, Color("#d7e8c8") if done else Color("#fff0c8"), 330)
                    _text_left("جایزه: %d" % int(item["reward"]), Vector2(720, y), 14, Color("#e9c879"), 150)
            else:
                _text_left("ماموریت‌ها، هدف روزانه و پیشرفت تو", Vector2(365, 220), 16, Color("#d8d0bc"), 520)
                for i in range(mission_defs.size()):
                    var m: Dictionary = mission_defs[i]
                    var y := 260.0 + float(i) * 42.0
                    var done := i < mission_index
                    draw_rect(Rect2(365, y - 25, 520, 34), Color("#294333" if done else "#202f28"), true)
                    _text_left(("✓ " if done else "○ ") + str(m["title"]), Vector2(380, y), 15, Color("#d7e8c8") if done else Color("#fff0c8"), 330)
                    if i == mission_index:
                        _text_left("%d/%d" % [mission_progress, int(m["target"])], Vector2(790, y), 14, Color("#e9c879"), 80)
            _hud_button(journal_reward_rect, "دریافت پاداش روزانه", Color("#526c43"), daily_earned >= daily_goal and not daily_reward_claimed)
            _hud_button(journal_order_rect, "تحویل سفارش تجاری", Color("#66513a"))
            _hud_button(journal_achievement_rect, "دستاوردها", Color("#405b70"), achievements_visible)
            _hud_button(journal_help_rect, "راهنما", Color("#526c43"), show_help)
        GamePanel.MAP:
            _text_left("موقعیت مزرعه، بازار و مسیرهای اطراف", Vector2(365, 220), 16, Color("#d8d0bc"), 520)
            _draw_minimap()
        GamePanel.HOUSE:
            _text_left("خانه سطح %d از ۳" % house_level, Vector2(365, 230), 20, Color("#f0dba9"), 520)
            _text_left("هر ارتقا ظاهر و فضای داخلی خانه را گسترش می‌دهد.", Vector2(365, 260), 14, Color("#d8d0bc"), 520)
            _hud_button(house_enter_rect, "ورود به خانه", Color("#405b70"))
            if house_level < 3:
                var hc := [0, 8000, 20000]
                var hg := [0, 2, 5]
                _hud_button(house_upgrade_rect, "ارتقا: %d سکه + %d الماس" % [hc[house_level], hg[house_level]], Color("#66513a"))
            else:
                _text_left("انبار آزاد است؛ ظرفیت فعلی %d محصول." % (warehouse_level * 100), Vector2(365, 355), 16, Color("#c4e7a4"), 520)
        GamePanel.WAREHOUSE:
            _text_left("محصولات را نگه دار و در فصل‌های گران‌تر بفروش.", Vector2(365, 220), 14, Color("#d8d0bc"), 540)
            _text_left("ظرفیت: %d / %d" % [_warehouse_total(), warehouse_level * 100], Vector2(365, 245), 15, Color("#f0dba9"), 520)
            _text_left("ماندگاری از زمان ذخیره: گندم ۳۵، ذرت ۲۱، کدو ۴۲، شلغم ۱۲ روز", Vector2(365, 266), 10, Color("#e8d5a9"), 550)
            _text_left("هر نوبت ذخیره‌سازی تاریخ جدا دارد؛ با برداشت محصول، فساد متوقف می‌شود.", Vector2(365, 282), 10, Color("#c7c0ad"), 550)
            for i in range(crop_catalog.size()):
                var cid := str(crop_catalog[i]["id"])
                var yy := 310.0 + float(i) * 54.0
                _text_left(str(crop_catalog[i]["name"]) + " | کوله %d | انبار %d" % [int(harvest_stock.get(cid, 0)), int(warehouse_stock.get(cid, 0))], Vector2(365, yy), 13, Color("#fff0c8"), 250)
                var expiry_info := _warehouse_expiry_info(cid)
                var expiry_text := "بدون موجودی در انبار"
                var expiry_color := Color("#9eae9d")
                var freshness := 0.0
                if not expiry_info.is_empty():
                    var days_left := int(expiry_info["days_left"])
                    var expiry_day := int(expiry_info["expiry_day"])
                    freshness = float(expiry_info["freshness"])
                    var oldest_amount := int(expiry_info["amount"])
                    var batch_count := int(expiry_info["batch_count"])
                    var batch_label := ("نزدیک‌ترین از %d نوبت" % batch_count) if batch_count > 1 else "این نوبت"
                    if days_left <= 1:
                        expiry_text = ("%s: فردا فاسد می‌شود! %d عدد؛ روز %d" % [batch_label, oldest_amount, expiry_day]) if days_left == 1 else ("%s: امروز فاسد می‌شود! %d عدد" % [batch_label, oldest_amount])
                        expiry_color = Color("#ff7770")
                    elif days_left <= 3:
                        expiry_text = "%s: فقط %d روز مانده؛ %d عدد" % [batch_label, days_left, oldest_amount]
                        expiry_color = Color("#f0b45e")
                    elif days_left <= 7:
                        expiry_text = "%s: %d روز تا فساد؛ %d عدد" % [batch_label, days_left, oldest_amount]
                        expiry_color = Color("#e5c16e")
                    else:
                        expiry_text = "%s: سالم؛ %d روز مانده؛ %d عدد" % [batch_label, days_left, oldest_amount]
                        expiry_color = Color("#a9d69a")
                    expiry_text += " | تازگی %d%%" % roundi(freshness * 100.0)
                _text_left(expiry_text, Vector2(365, yy + 18), 9, expiry_color, 260)
                draw_rect(Rect2(365, yy + 25, 245, 5), Color("#423d32"), true)
                if not expiry_info.is_empty():
                    var bar_color := Color("#8abf75") if freshness > 0.35 else (Color("#e2ae58") if freshness > 0.12 else Color("#dc6d62"))
                    draw_rect(Rect2(365, yy + 25, 245.0 * freshness, 5), bar_color, true)
                _hud_button(Rect2(635, yy - 24, 125, 36), "ذخیره", Color("#526c43"))
                _hud_button(Rect2(770, yy - 24, 125, 36), "برداشت", Color("#405b70"))
            _hud_button(warehouse_upgrade_rect, "افزایش ظرفیت: ۸۰۰۰ سکه", Color("#66513a"))

func _inventory_items() -> Array[Dictionary]:
    var items: Array[Dictionary] = []
    for c in crop_catalog:
        items.append({"name":"بذر " + str(c["name"]), "count":int(seed_stock.get(str(c["id"]), 0)), "kind":"seed", "id":str(c["id"])})
    for c in crop_catalog:
        var crop_id := str(c["id"])
        items.append({"name":"محصول " + str(c["name"]), "count":int(harvest_stock.get(crop_id, 0)), "kind":"crop", "id":crop_id})
    items.append_array([
        {"name":"تخم‌مرغ", "count":eggs, "kind":"egg", "id":"egg"},
        {"name":"شیر", "count":milk, "kind":"milk", "id":"milk"},
        {"name":"پشم", "count":wool, "kind":"wool", "id":"wool"},
        {"name":"خوراک دام", "count":feed, "kind":"feed", "id":"feed"},
        {"name":"کود", "count":fertilizer, "kind":"fertilizer", "id":"fertilizer"},
        {"name":"سم دفع آفت", "count":pesticide, "kind":"pesticide", "id":"pesticide"},
        {"name":"کمپوست", "count":compost, "kind":"compost", "id":"compost"},
        {"name":"پول نقد", "count":money, "kind":"money", "id":"money"}
    ])
    return items

func _purchase_shop_item(item: Dictionary) -> void:
    var cost := int(item["price"])
    if money < cost:
        _say("برای خرید %s به %d سکه نیاز داری." % [item["name"], cost])
        return
    var item_id := str(item["id"])
    var item_kind := str(item["kind"])
    var previous_money := money
    var previous_seeds := seed_stock.duplicate(true)
    var previous_seed_count := seeds
    var previous_fertilizer := fertilizer
    var previous_pesticide := pesticide
    var previous_compost := compost
    var previous_feed := feed
    money -= cost
    match item_kind:
        "seed":
            seed_stock[item_id] = int(seed_stock.get(item_id, 0)) + int(item["amount"])
            if item_id == "wheat": seeds = int(seed_stock[item_id])
        "fertilizer": fertilizer += int(item["amount"])
        "pesticide": pesticide += int(item["amount"])
        "compost": compost += int(item["amount"])
        "feed": feed += int(item["amount"])
    if _save_game_silent():
        _say("%s خریدی؛ %d عدد به موجودی اضافه شد." % [item["name"], item["amount"]])
    else:
        money = previous_money
        seed_stock = previous_seeds
        seeds = previous_seed_count
        fertilizer = previous_fertilizer
        pesticide = previous_pesticide
        compost = previous_compost
        feed = previous_feed
        _say("ذخیره خرید ناموفق بود؛ پول و موجودی به حالت قبل برگشت.")

func _shop_items() -> Array[Dictionary]:
    return [
        {"id":"wheat","name":"بذر گندم","kind":"seed","amount":10,"price":120},
        {"id":"corn","name":"بذر ذرت","kind":"seed","amount":10,"price":180},
        {"id":"pumpkin","name":"بذر کدو","kind":"seed","amount":10,"price":220},
        {"id":"turnip","name":"بذر شلغم","kind":"seed","amount":10,"price":110},
        {"id":"fertilizer","name":"کود تقویتی","kind":"fertilizer","amount":2,"price":160},
        {"id":"pesticide","name":"سم دفع آفت","kind":"pesticide","amount":2,"price":180},
        {"id":"compost","name":"کمپوست","kind":"compost","amount":2,"price":130},
        {"id":"feed","name":"خوراک دام","kind":"feed","amount":10,"price":100}
    ]

func _draw_item_icon(item_id: String, kind: String, center: Vector2, size: Vector2) -> void:
    if item_icons != null:
        var icon_index := 11
        match item_id:
            "wheat": icon_index = 0
            "corn": icon_index = 1
            "pumpkin": icon_index = 2
            "turnip": icon_index = 3
            "fertilizer": icon_index = 4
            "pesticide": icon_index = 5
            "compost": icon_index = 6
            "feed": icon_index = 7
            "egg": icon_index = 8
            "milk": icon_index = 9
            "wool": icon_index = 12
            "crop": icon_index = 10
            "money": icon_index = 11
        var source := Rect2(Vector2((icon_index % 4) * 128, int(icon_index / 4) * 128), Vector2(128, 128))
        draw_texture_rect_region(item_icons, Rect2(center - size * 0.5, size), source, Color.WHITE, false)
        return
    _draw_inventory_icon(kind, center, Color("#d8b86c"))

func _draw_inventory_icon(kind: String, center: Vector2, tint: Color) -> void:
    var ink := tint.darkened(0.42)
    match kind:
        "seed":
            draw_colored_polygon(PackedVector2Array([center + Vector2(-12, -8), center + Vector2(12, -8), center + Vector2(9, 12), center + Vector2(-9, 12)]), tint)
            draw_rect(Rect2(center + Vector2(-8, -12), Vector2(16, 5)), ink)
            draw_circle(center, 3, ink)
        "egg":
            draw_ellipse_safe(center, Vector2(9, 12), Color("#f2e7cb"))
        "milk", "wool", "fertilizer", "pesticide", "compost", "feed":
            draw_rect(Rect2(center + Vector2(-9, -12), Vector2(18, 24)), tint)
        "crop":
            draw_line(center + Vector2(0, 12), center + Vector2(0, -12), ink, 3)
            draw_line(center + Vector2(0, 2), center + Vector2(-10, -8), tint, 4)
            draw_line(center + Vector2(0, -3), center + Vector2(9, -12), tint, 4)
        _:
            draw_circle(center, 10, tint)

func _handle_panel_input(pos: Vector2) -> void:
    if panel_close_rect.has_point(pos):
        active_panel = GamePanel.NONE
        return
    if bag_button_rect.has_point(pos):
        active_panel = GamePanel.INVENTORY
        return
    if village_button_rect.has_point(pos):
        active_panel = GamePanel.SHOP
        return
    if journal_button_rect.has_point(pos):
        active_panel = GamePanel.JOURNAL
        return
    if world_map_button_rect.has_point(pos):
        active_panel = GamePanel.MAP
        return
    match active_panel:
        GamePanel.SHOP:
            if shop_clothing_view:
                for outfit_i in range(outfit_rects.size()):
                    if outfit_rects[outfit_i].has_point(pos):
                        _purchase_outfit(outfit_i)
                        return
                if shop_back_to_items_rect.has_point(pos): shop_clothing_view = false
            elif shop_animal_view:
                if shop_chicken_rect.has_point(pos): _buy_animal("chicken")
                elif shop_cow_rect.has_point(pos): _buy_animal("cow")
                elif shop_sheep_rect.has_point(pos): _buy_animal("sheep")
                elif shop_back_to_items_rect.has_point(pos): shop_animal_view = false
            elif shop_back_to_items_rect.has_point(pos):
                shop_services_view = not shop_services_view
            elif not shop_services_view:
                var shop_items := _shop_items()
                for i in range(shop_items.size()):
                    var col := i % 3
                    var row := int(i / 3)
                    var r := Rect2(350 + col * 190, 232 + row * 96, 180, 86)
                    if r.has_point(pos):
                        _purchase_shop_item(shop_items[i])
                        return
            else:
                if shop_supplies_rect.has_point(pos): shop_services_view = false
                elif shop_animal_rect.has_point(pos): shop_animal_view = true
                elif shop_land_rect.has_point(pos): _buy_land()
                elif shop_building_rect.has_point(pos): _buy_building()
                elif shop_vehicle_rect.has_point(pos): _buy_next_vehicle()
                elif shop_order_rect.has_point(pos): _deliver_order()
                elif shop_refuel_rect.has_point(pos): _refuel()
                elif shop_repair_rect.has_point(pos): _repair_vehicle()
                elif shop_upgrade_rect.has_point(pos): _upgrade_vehicle()
                elif clothing_rect.has_point(pos): shop_clothing_view = true; shop_animal_view = false
        GamePanel.JOURNAL:
            if journal_reward_rect.has_point(pos): _claim_daily_reward()
            elif journal_order_rect.has_point(pos): _deliver_order()
            elif journal_achievement_rect.has_point(pos):
                achievements_visible = not achievements_visible
                show_help = false
            elif journal_help_rect.has_point(pos):
                show_help = not show_help
                achievements_visible = false
        GamePanel.INVENTORY:
            var inventory_items := _inventory_items()
            for i in range(inventory_items.size()):
                var col := i % 3
                var row := int(i / 3)
                var slot := Rect2(350 + col * 198, 263 + row * 66, 186, 58)
                if slot.has_point(pos):
                    var item: Dictionary = inventory_items[i]
                    var kind := str(item["kind"])
                    if kind == "seed":
                        var crop_id := str(item["id"])
                        var count := int(seed_stock.get(crop_id, 0))
                        if count <= 0:
                            _say("از این بذر موجودی نداری؛ از فروشگاه تهیه کن.")
                            return
                        for crop_index in range(crop_catalog.size()):
                            if str(crop_catalog[crop_index]["id"]) == crop_id:
                                selected_crop = crop_index
                                break
                        selected_tool = "plant"
                        active_panel = GamePanel.NONE
                        _say("بذر %s انتخاب شد؛ حالا زمین شخم‌خورده را لمس کن." % item["name"])
                    elif kind == "fertilizer":
                        selected_tool = "fertilize"; active_panel = GamePanel.NONE; _say("کود انتخاب شد؛ زمین در حال رشد را لمس کن.")
                    elif kind == "pesticide":
                        selected_tool = "spray"; active_panel = GamePanel.NONE; _say("سم انتخاب شد؛ زمین آلوده را لمس کن.")
                    elif kind == "compost":
                        selected_tool = "compost"; active_panel = GamePanel.NONE; _say("کمپوست انتخاب شد؛ قطعه موردنظر را لمس کن.")
                    else:
                        _say(str(item["name"]) + " در کوله‌پشتی انتخاب شد.")
                    return
        GamePanel.MAP:
            pass
        GamePanel.HOUSE:
            if house_enter_rect.has_point(pos):
                house_inside = true
                house_fade = 1.0
                active_panel = GamePanel.NONE
            elif house_upgrade_rect.has_point(pos):
                _upgrade_house()
        GamePanel.WAREHOUSE:
            if warehouse_upgrade_rect.has_point(pos):
                _upgrade_warehouse()
                return
            for i in range(crop_catalog.size()):
                var yy := 310.0 + float(i) * 54.0
                var cid := str(crop_catalog[i]["id"])
                if Rect2(635, yy - 24, 125, 36).has_point(pos):
                    _warehouse_deposit(cid)
                    return
                if Rect2(770, yy - 24, 125, 36).has_point(pos):
                    _warehouse_withdraw(cid)
                    return

func _advance_crop_health() -> void:
    var affected := 0
    for i in range(crop_stage.size()):
        if crop_stage[i] <= 0 or crop_stage[i] >= 3:
            continue
        if weather_state == 2 and day % 3 == 0:
            crop_pest[i] = mini(3, crop_pest[i] + 1)
        if weather_state == 2 and day % 4 == 0:
            crop_disease[i] = mini(3, crop_disease[i] + 1)
        if crop_pest[i] > 0 or crop_disease[i] > 0:
            affected += 1
    if affected > 0:
        _say("%d قطعه نیاز به بررسی آفت یا بیماری دارد؛ سم‌پاشی را فراموش نکن." % affected)

func _crop_data(crop_id: String) -> Dictionary:
    for crop in crop_catalog:
        if str(crop["id"]) == crop_id:
            return crop
    return crop_catalog[0]

func _crop_season_factor(crop_id: String) -> float:
    var crop: Dictionary = _crop_data(crop_id)
    var suitable_seasons: Array = crop["seasons"]
    return 1.0 if suitable_seasons.has(_season_index()) else 0.35

func _quality_name(quality: int) -> String:
    return ["معمولی", "خوب", "عالی"][clampi(quality - 1, 0, 2)]

func _cycle_crop_selection() -> void:
    selected_crop = (selected_crop + 1) % crop_catalog.size()
    var crop: Dictionary = crop_catalog[selected_crop]
    _say("بذر انتخاب‌شده: %s | موجودی: %d" % [crop["name"], int(seed_stock.get(str(crop["id"]), 0))])

func _season_index() -> int:
    return int(floor(float(day - 1) / 7.0)) % 4

func _season_year() -> int:
    return int(floor(float(day - 1) / 28.0)) + 1

func _season_name() -> String:
    return ["بهار", "تابستان", "پاییز", "زمستان"][_season_index()]

func _season_growth_multiplier() -> float:
    match _season_index():
        0: return 1.20 # spring
        1: return 1.05 # summer
        2: return 0.85 # autumn
        _: return 0.55 # winter

func _on_season_changed() -> void:
    var season := _season_name()
    market_price = clampi(market_price + [12, 4, 18, 28][_season_index()], 75, 220)
    if _season_index() == 3:
        _say("زمستان از راه رسید؛ رشد محصولات کندتر می‌شود. گلخانه از کشت محافظت می‌کند.")
    elif _season_index() == 2:
        _say("پاییز رسید؛ بازار محصولات پاییزی پررونق‌تر شده است.")
    elif _season_index() == 1:
        _say("تابستان آغاز شد؛ مراقب آبیاری زمین‌ها باش.")
    else:
        _say("بهار از راه رسید؛ فصل طلایی کاشت و رشد محصولات است.")

func _draw_season_effects() -> void:
    var view := get_viewport_rect().size
    # Seasonal overlays use small pixel clusters so they blend with the world art.
    match _season_index():
        0:
            draw_rect(Rect2(Vector2.ZERO, view), Color(0.30, 0.62, 0.34, 0.025), true)
            var petal_count := 8 if settings_quality == 0 else (14 if settings_quality == 1 else 20)
            for i in range(petal_count):
                var x := fposmod(float(i) * 131.0 + anim_time * (9.0 + float(i % 3) * 2.0), view.x)
                var y := fposmod(float(i) * 79.0 + sin(anim_time * 0.8 + float(i)) * 18.0, view.y)
                var drift := roundf(sin(anim_time * 1.7 + float(i) * 2.1) * 3.0)
                var petal := Vector2(x, y)
                draw_rect(Rect2(petal + Vector2(-2, 0), Vector2(5, 3)), Color("#d9829b", 0.62), true)
                draw_rect(Rect2(petal + Vector2(-1 + drift, -2), Vector2(3, 3)), Color("#f3b4bd", 0.72), true)
                draw_rect(Rect2(petal + Vector2(0, 1), Vector2(2, 1)), Color("#ffe0d2", 0.68), true)
        1:
            draw_rect(Rect2(Vector2.ZERO, view), Color(1.0, 0.67, 0.22, 0.035), true)
            var sun := Vector2(view.x - 104.0, 112.0)
            var pulse := 1.0 + sin(anim_time * 0.65) * 2.0
            draw_circle(sun, 43.0 + pulse, Color(1.0, 0.78, 0.34, 0.055))
            draw_circle(sun, 28.0, Color(1.0, 0.83, 0.42, 0.10))
            draw_circle(sun, 17.0, Color(1.0, 0.91, 0.62, 0.20))
            for ray in range(8):
                var angle := TAU * float(ray) / 8.0 + anim_time * 0.025
                var ray_start := sun + Vector2(cos(angle), sin(angle)) * 34.0
                var ray_end := sun + Vector2(cos(angle), sin(angle)) * 48.0
                draw_line(ray_start, ray_end, Color(1.0, 0.84, 0.49, 0.16), 2.0, true)
        2:
            draw_rect(Rect2(Vector2.ZERO, view), Color(0.72, 0.36, 0.14, 0.045), true)
            var leaf_count := 9 if settings_quality == 0 else (16 if settings_quality == 1 else 24)
            for i in range(leaf_count):
                var x := fposmod(float(i) * 103.0 + anim_time * (17.0 + float(i % 4) * 3.0), view.x)
                var y := fposmod(float(i) * 67.0 + anim_time * (24.0 + float(i % 3) * 2.0), view.y)
                var sway := roundf(sin(anim_time * 1.3 + float(i)) * 3.0)
                var leaf := Vector2(x, y)
                var leaf_color := Color("#bd7135") if i % 3 == 0 else (Color("#d49a42") if i % 3 == 1 else Color("#8f9b45"))
                draw_rect(Rect2(leaf + Vector2(-3 + sway, -1), Vector2(7, 4)), leaf_color, true)
                draw_rect(Rect2(leaf + Vector2(-1 + sway, -3), Vector2(4, 8)), leaf_color.lightened(0.12), true)
                draw_rect(Rect2(leaf + Vector2(2 + sway, 0), Vector2(3, 2)), leaf_color.darkened(0.16), true)
        3:
            draw_rect(Rect2(Vector2.ZERO, view), Color(0.58, 0.72, 0.88, 0.075), true)
            var snow_count := 10 if settings_quality == 0 else (18 if settings_quality == 1 else 28)
            for i in range(snow_count):
                var x := fposmod(float(i) * 89.0 + anim_time * (7.0 + float(i % 3) * 2.0), view.x)
                var y := fposmod(float(i) * 53.0 + anim_time * (17.0 + float(i % 5) * 2.0), view.y)
                var flake := Vector2(x, y)
                var flake_size := 2.0 if i % 3 == 0 else 1.0
                var snow_color := Color("#edf6ff", 0.76)
                draw_rect(Rect2(flake + Vector2(-flake_size, -1), Vector2(flake_size * 2.0 + 1.0, 2.0)), snow_color, true)
                draw_rect(Rect2(flake + Vector2(-1, -flake_size), Vector2(2.0, flake_size * 2.0 + 1.0)), snow_color, true)
                if i % 2 == 0:
                    draw_rect(Rect2(flake + Vector2(-1, -1), Vector2(2, 2)), Color("#ffffff", 0.9), true)

func _weather_name() -> String:
    match weather_state:
        1: return "ابری"
        2: return "بارانی"
        _: return "آفتابی"

func _set_daily_weather() -> void:
    # Predictable weather cycle: no random/network dependency.
    match day % 5:
        0: weather_state = 2
        2: weather_state = 1
        _: weather_state = 0
    if weather_state == 2:
        for i in range(watered.size()):
            if crop_stage[i] > 0 and crop_stage[i] < 3:
                watered[i] = true

func _draw_weather_effects() -> void:
    var view := get_viewport_rect().size
    if weather_state == 1:
        # Overcast air: a gentle cool haze and drifting cloud-shadow bands.
        draw_rect(Rect2(Vector2.ZERO, view), Color(0.08, 0.10, 0.13, 0.10), true)
        for band in range(3):
            var x := fposmod(float(band) * 430.0 + anim_time * 12.0, view.x + 500.0) - 250.0
            draw_rect(Rect2(Vector2(x, 80.0 + float(band) * 145.0), Vector2(220, 48)), Color(0.16, 0.20, 0.19, 0.025), true)
    elif weather_state == 2:
        draw_rect(Rect2(Vector2.ZERO, view), Color(0.05, 0.09, 0.14, 0.12), true)
        var count := 18 if settings_quality == 0 else (32 if settings_quality == 1 else 48)
        for i in range(count):
            var x := fposmod(float(i) * 137.0 + anim_time * 210.0, view.x)
            var y := fposmod(float(i) * 83.0 + anim_time * 330.0, view.y)
            draw_line(Vector2(x, y), Vector2(x - 8, y + 18), Color(0.66, 0.79, 0.91, 0.42), 1.2, true)
        # Tiny splash pixels make rainfall feel connected to the ground.
        for i in range(10):
            var sx := fposmod(float(i) * 173.0 + anim_time * 95.0, view.x)
            var sy := fposmod(float(i) * 109.0 + anim_time * 170.0, view.y)
            draw_line(Vector2(sx - 3, sy), Vector2(sx + 3, sy), Color(0.72, 0.86, 0.91, 0.25), 1.0, true)
    # Ambient drifting pollen / leaves keep clear-weather scenes from feeling static.
    elif settings_quality >= 1:
        var count := 5 if settings_quality == 1 else 9
        for i in range(count):
            var px := fposmod(float(i) * 181.0 + anim_time * (8.0 + float(i % 3) * 2.0), view.x)
            var py := fposmod(float(i) * 113.0 + sin(anim_time * 0.9 + float(i)) * 24.0, view.y)
            var leaf_color := Color("#d9c477", 0.28) if i % 2 == 0 else Color("#b6c982", 0.24)
            draw_rect(Rect2(Vector2(px, py), Vector2(3, 2)), leaf_color, true)

func _achievement_progress(index: int) -> int:
    var item: Dictionary = achievement_defs[index]
    match str(item["kind"]):
        "harvest": return lifetime_harvested
        "sales": return lifetime_sales
        "animals": return chickens + cows + sheep
        "vehicles": return owned_vehicles.size()
        "reputation": return reputation
        "buildings": return buildings_owned.size()
    return 0

func _check_achievements() -> void:
    for i in range(achievement_defs.size()):
        if achievement_claimed[i]:
            continue
        var item: Dictionary = achievement_defs[i]
        if _achievement_progress(i) >= int(item["target"]):
            var previous_money := money
            var previous_diamonds := diamonds
            var previous_reputation := reputation
            achievement_claimed[i] = true
            money += int(item["reward"])
            diamonds += 1
            reputation += 1
            if _save_game_silent():
                _queue_achievement_toast(str(item["title"]))
                _say("دستاورد «%s» باز شد؛ %d سکه جایزه گرفتی!" % [item["title"], item["reward"]])
            else:
                achievement_claimed[i] = false
                money = previous_money
                diamonds = previous_diamonds
                reputation = previous_reputation
                _say("ذخیره جایزه دستاورد ناموفق بود؛ جایزه ثبت نشد.")
            break


func _draw_minimap() -> void:
    var rect := Rect2(390, 240, 500, 300)
    draw_rect(rect, Color("#66885b"), true)
    draw_rect(rect, Color("#c8b078"), false, 2.0)
    draw_line(rect.position + Vector2(20, 210), rect.position + Vector2(480, 90), Color("#9b8867"), 34)
    draw_line(rect.position + Vector2(20, 210), rect.position + Vector2(480, 90), Color("#d5c69b"), 2)
    draw_rect(Rect2(rect.position + Vector2(70, 50), Vector2(110, 82)), Color("#8d704f"), true)
    draw_rect(Rect2(rect.position + Vector2(325, 50), Vector2(105, 72)), Color("#9b7850"), true)
    draw_circle(rect.position + Vector2(125, 95), 12, Color("#f1d27b"))
    draw_circle(rect.position + Vector2(380, 86), 10, Color("#f1d27b"))
    var player := rect.position + Vector2(250, 150) + Vector2(player_pos.x * 7.0, player_pos.y * 4.0)
    var truck := rect.position + Vector2(250, 150) + Vector2(truck_pos.x * 7.0, truck_pos.y * 4.0)
    draw_circle(player, 8, Color("#55b9e8"))
    draw_circle(truck, 9, Color("#e5a84c"))
    _text_left("مزرعه", rect.position + Vector2(78, 45), 14, Color.WHITE, 90)
    _text_left("بازار", rect.position + Vector2(337, 45), 14, Color.WHITE, 90)
    _text_left("آبی: تو     طلایی: وانت", rect.position + Vector2(15, 285), 14, Color("#fff0c8"), 300)

func _advance_mission(kind: String, amount: int, persist: bool = true) -> void:
    if amount <= 0 or mission_index < 0 or mission_index >= mission_defs.size():
        return
    var m: Dictionary = mission_defs[mission_index]
    if str(m["kind"]) != kind:
        return
    var target := maxi(1, int(m["target"]))
    var previous_progress := mission_progress
    mission_progress = mini(target, maxi(0, mission_progress) + amount)
    if mission_progress < target:
        return

    # Commit the reward and next mission together so a normal restart cannot
    # pay the same completed objective a second time.
    var previous_money := money
    var previous_reputation := reputation
    money += int(m["reward"])
    diamonds += 1
    reputation += 5
    mission_index += 1
    mission_progress = 0
    if not persist:
        _say("ماموریت «%s» کامل شد؛ پاداش %d سکه!" % [m["title"],m["reward"]])
        return
    if _save_game_silent():
        _say("ماموریت «%s» کامل شد؛ پاداش %d سکه!" % [m["title"],m["reward"]])
    else:
        money = previous_money
        diamonds = maxi(0, diamonds - 1)
        reputation = previous_reputation
        mission_index -= 1
        mission_progress = previous_progress
        _say("ذخیره پاداش ماموریت ناموفق بود؛ پیشرفت قبلی حفظ شد.")

func _draw_touch_controls() -> void:
    if active_panel != GamePanel.NONE:
        _hud_button(bag_button_rect, "کوله‌پشتی", Color("#465b48"), active_panel == GamePanel.INVENTORY)
        return
    draw_circle(joystick_center, 59, Color(0.035, 0.07, 0.06, 0.42))
    draw_circle(joystick_center, 48, Color(0.74, 0.82, 0.68, 0.12))
    draw_circle(joystick_center + touch_move * 30.0, 23, Color(0.92, 0.93, 0.82, 0.78))
    _hud_button(bag_button_rect, "کوله‌پشتی", Color("#465b48"))
    _draw_tool_slot(tool_plant_rect, "plant", "کاشت")
    _draw_tool_slot(tool_water_rect, "water", "آب")
    _draw_tool_slot(tool_harvest_rect, "harvest", "برداشت")
    _draw_tool_slot(tool_fertilize_rect, "fertilize", "کود")
    _draw_tool_slot(tool_spray_rect, "spray", "سم")
    _draw_tool_slot(tool_compost_rect, "compost", "کمپوست")
    var seed_slot := Rect2(700, 626, 60, 58)
    draw_rect(seed_slot.grow(2), Color("#17251d", 0.95), true)
    draw_rect(seed_slot, Color("#263b30", 0.98), true)
    draw_rect(seed_slot, Color("#d8b66d", 0.95), false, 2.0)
    _draw_item_icon(str(crop_catalog[selected_crop]["id"]), "seed", seed_slot.get_center() + Vector2(0, -4), Vector2(34, 34))
    _text_left("×%d" % int(seed_stock.get(str(crop_catalog[selected_crop]["id"]), 0)), Vector2(702, 679), 12, Color("#fff0c8"), 56)
    if in_vehicle or player_pos.distance_to(truck_pos) <= 5.0:
        var vehicle_prompt := "پیاده شو" if in_vehicle else "سوار وانت شو"
        _hud_button(vehicle_toggle_rect, vehicle_prompt, Color("#4b5961"), true)
    _hud_button(action_button_rect, "اقدام", Color("#315d83"))


func _draw_tool_slot(rect: Rect2, tool_id: String, label: String) -> void:
    var selected := selected_tool == tool_id
    draw_rect(rect.grow(2), Color("#101a15", 0.78), true)
    draw_rect(rect, Color("#395440") if selected else Color("#26372d"), true)
    draw_rect(rect, Color("#f0cd79") if selected else Color("#8e9b7d", 0.8), false, 2.0 if selected else 1.0)
    var center := rect.position + Vector2(rect.size.x * 0.5, 23)
    _draw_tool_icon(tool_id, center)
    _text_left(label, Vector2(rect.position.x + 2, rect.position.y + 52), 11, Color("#fff2d5"), rect.size.x - 4)


func _draw_tool_icon(tool_id: String, center: Vector2) -> void:
    var dark := Color("#4b3929")
    var metal := Color("#d5c9a8")
    match tool_id:
        "plant":
            draw_colored_polygon(PackedVector2Array([center + Vector2(-10, 4), center + Vector2(0, -10), center + Vector2(10, 4), center + Vector2(0, 10)]), Color("#d6b66e"))
            draw_line(center + Vector2(0, 8), center + Vector2(0, 15), dark, 3.0)
        "water":
            draw_colored_polygon(PackedVector2Array([center + Vector2(0, -15), center + Vector2(-9, -1), center + Vector2(-8, 8), center + Vector2(0, 13), center + Vector2(8, 8), center + Vector2(9, -1)]), Color("#79c9e2"))
            draw_circle(center + Vector2(-3, 3), 2, Color("#e6f7fb"))
        "harvest":
            draw_line(center + Vector2(-11, 12), center + Vector2(9, -10), dark, 5.0)
            draw_line(center + Vector2(-9, 10), center + Vector2(11, -12), metal, 2.0)
            draw_arc(center + Vector2(8, -8), 11, -1.0, 1.7, 16, Color("#e0d5b9"), 4.0)
        "fertilize":
            draw_rect(Rect2(center + Vector2(-9, -11), Vector2(18, 24)), Color("#c59b57"), true)
            draw_rect(Rect2(center + Vector2(-6, -15), Vector2(12, 5)), Color("#e2c47d"), true)
            draw_circle(center + Vector2(0, 1), 3, Color("#5d7544"))
        "spray":
            draw_rect(Rect2(center + Vector2(-8, -4), Vector2(15, 15)), Color("#7d9d75"), true)
            draw_line(center + Vector2(0, -4), center + Vector2(7, -13), metal, 3.0)
            draw_line(center + Vector2(7, -13), center + Vector2(15, -13), metal, 2.0)
            draw_circle(center + Vector2(15, -13), 2, Color("#9bd8e8"))
        "compost":
            draw_colored_polygon(PackedVector2Array([center + Vector2(-10, -8), center + Vector2(10, -8), center + Vector2(8, 12), center + Vector2(-8, 12)]), Color("#9a7045"))
            draw_line(center + Vector2(-8, -8), center + Vector2(8, -8), Color("#e1c17a"), 3.0)
            draw_colored_polygon(PackedVector2Array([center + Vector2(0, -16), center + Vector2(-7, -8), center + Vector2(0, -5), center + Vector2(7, -8)]), Color("#83b86b"))

func _text(s: String, p: Vector2, size: int, color: Color) -> void:
    draw_string(ui_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,_ui_font_size(size),color)

func _unhandled_input(event: InputEvent) -> void:
    if intro_active:
        if intro_phase == 2 and intro_prompt_visible:
            if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed and not event.echo):
                intro_active = false
                queue_redraw()
                get_viewport().set_input_as_handled()
                return
        return

    if screen_state != ScreenState.PLAYING:
        if event is InputEventScreenTouch and event.pressed:
            _handle_menu_input(event.position)
        elif event is InputEventMouseButton and event.pressed:
            _handle_menu_input(event.position)
        elif event is InputEventKey and event.pressed and not event.echo:
            if screen_state == ScreenState.SETTINGS:
                match event.keycode:
                    KEY_Q: settings_quality = (settings_quality + 1) % 3; _make_traffic(); _save_settings()
                    KEY_U: _cycle_ui_scale()
                    KEY_ESCAPE: screen_state = ScreenState.MAIN_MENU
            elif event.keycode == KEY_ESCAPE:
                if screen_state == ScreenState.PAUSED:
                    screen_state = ScreenState.PLAYING
                elif screen_state == ScreenState.ABOUT:
                    screen_state = ScreenState.MAIN_MENU
                else:
                    screen_state = ScreenState.PAUSED
        queue_redraw()
        return

    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_ESCAPE: screen_state = ScreenState.PAUSED; active_panel = GamePanel.NONE; _save_game_silent()
            KEY_2: selected_tool = "water"; _say("ابزار آبیاری انتخاب شد.")
            KEY_3: selected_tool = "harvest"; _say("ابزار برداشت انتخاب شد.")
            KEY_4: selected_tool = "fertilize"; _say("ابزار کود انتخاب شد.")
            KEY_5: selected_tool = "compost"; _say("ابزار کمپوست انتخاب شد.")
            KEY_P: selected_tool = "spray"; _say("سم‌پاش انتخاب شد.")
            KEY_E: _toggle_vehicle()
            KEY_SPACE: _use_tool()
            KEY_L: _load_cargo()
            KEY_B: _buy_animal()
            KEY_N: _buy_land()
            KEY_V: _buy_next_vehicle()
            KEY_F: _refuel()
            KEY_R: _repair_vehicle()
            KEY_H: show_help = not show_help; achievements_visible = false
            KEY_M: active_panel = GamePanel.MAP if active_panel != GamePanel.MAP else GamePanel.NONE
            KEY_U: _upgrade_vehicle()
            KEY_K: _deliver_order()
            KEY_O: _buy_building()
            KEY_J: _claim_daily_reward()
            KEY_BRACKETRIGHT: _cycle_vehicle(1)
            KEY_BRACKETLEFT: _cycle_vehicle(-1)

    if event is InputEventScreenTouch:
        if event.pressed:
            _handle_game_pointer(event.position)
        else:
            joystick_active = false
            touch_move = Vector2.ZERO
    elif event is InputEventMouseButton and event.pressed:
        _handle_game_pointer(event.position)
    elif event is InputEventScreenDrag and joystick_active:
        _update_joystick(event.position)
    queue_redraw()

func _handle_game_pointer(pos: Vector2) -> void:
    if active_panel != GamePanel.NONE:
        _handle_panel_input(pos)
        return
    if house_inside:
        if sleeping:
            return
        if house_exit_rect.has_point(pos):
            house_inside = false
            house_fade = 1.0
        elif house_tv_rect.has_point(pos):
            house_tv_on = not house_tv_on
        elif house_sleep_rect.has_point(pos):
            _sleep_until_morning()
        return
    if pause_button_rect.has_point(pos):
        screen_state = ScreenState.PAUSED
        _save_game_silent()
    elif bag_button_rect.has_point(pos):
        active_panel = GamePanel.INVENTORY
    elif journal_button_rect.has_point(pos):
        active_panel = GamePanel.JOURNAL
    elif world_map_button_rect.has_point(pos):
        active_panel = GamePanel.MAP
    elif tool_plant_rect.has_point(pos):
        selected_tool = "plant"
    elif tool_water_rect.has_point(pos):
        selected_tool = "water"
    elif tool_harvest_rect.has_point(pos):
        selected_tool = "harvest"
    elif tool_fertilize_rect.has_point(pos):
        selected_tool = "fertilize"
    elif tool_spray_rect.has_point(pos):
        selected_tool = "spray"
    elif tool_compost_rect.has_point(pos):
        selected_tool = "compost"
    elif vehicle_toggle_rect.has_point(pos) and (in_vehicle or player_pos.distance_to(truck_pos) <= 5.0):
        _toggle_vehicle()
    elif (in_vehicle or player_pos.distance_to(truck_pos) <= 5.0) and pos.distance_to(_world_point(truck_pos)) <= 92.0:
        # The truck itself is also a large, forgiving touch target on mobile.
        _toggle_vehicle()
    elif action_button_rect.has_point(pos):
        if not in_vehicle and _near(player_pos, Vector2(-4, -2), 2.8):
            active_panel = GamePanel.HOUSE
        elif not in_vehicle and house_level >= 3 and _near(player_pos, Vector2(3, -2), 2.5):
            active_panel = GamePanel.WAREHOUSE
        elif not in_vehicle and _near(player_pos, Vector2(11, -10), 2.8):
            active_panel = GamePanel.SHOP
            shop_services_view = false
            shop_animal_view = false
        elif not in_vehicle and (_near(player_pos, Vector2(-5, -4), 2.2) or _near(player_pos, Vector2(-5, -6), 2.2) or _near(player_pos, Vector2(-9, -7), 2.2)):
            _care_for_animals()
        elif not in_vehicle and _near(player_pos, villager_pos, 1.8):
            _talk_to_villager()
        elif in_vehicle:
            if _near(truck_pos, Vector2(7, -3), 3.0):
                _try_sell()
            else:
                _load_cargo()
        elif player_pos.distance_to(truck_pos) <= 5.0:
            _toggle_vehicle()
        else:
            _use_tool()
    elif pos.distance_to(joystick_center) < 100.0:
        joystick_active = true
        _update_joystick(pos)
    else:
        _use_tool_at(pos)

func _update_joystick(pos: Vector2) -> void:
    touch_move=(pos-joystick_center)/58.0
    if touch_move.length()>1.0: touch_move=touch_move.normalized()

func _use_tool_at(screen_pos: Vector2) -> void:
    var world := screen_pos-camera_offset
    var approx := Vector2i(roundi((world.x/TILE_W)+(world.y/TILE_H)),roundi((world.y/TILE_H)-(world.x/TILE_W)))
    var parcels: Array[Vector2i] = [Vector2i(2, 0), Vector2i(3, 1)]
    for parcel_index in range(land_level, parcels.size()):
        if Vector2(parcels[parcel_index] - approx).length() < 0.8:
            _buy_land()
            return
    var best := -1
    var best_dist := 999.0
    for i in range(crop_cells.size()):
        var d := Vector2(crop_cells[i]-approx).length()
        if d<best_dist: best_dist=d; best=i
    if best>=0 and best_dist<1.6: _apply_tool(best)

func _use_tool() -> void:
    if in_vehicle:
        _interact_vehicle()
        return
    var target := Vector2i(roundi(player_pos.x),roundi(player_pos.y))
    var best := -1
    var dist := 999.0
    for i in range(crop_cells.size()):
        var d := Vector2(crop_cells[i]-target).length()
        if d<dist: dist=d; best=i
    if best>=0 and dist<2.2:
        _apply_tool(best)
    elif _near(player_pos,Vector2(-5,-4),2.0):
        _collect_eggs()
    elif _near(player_pos,Vector2(-5,-6),2.0):
        _collect_milk()
    elif _near(player_pos,Vector2(-9,-7),2.0):
        _collect_wool()
    else:
        _say("به زمین، مرغداری، گاوداری یا گوسفندداری نزدیک شو.")

func _farm_action_snapshot() -> Dictionary:
    return {
        "crop_stage": crop_stage.duplicate(true),
        "crop_timer": crop_timer.duplicate(true),
        "watered": watered.duplicate(true),
        "crop_kind": crop_kind.duplicate(true),
        "crop_fertilized": crop_fertilized.duplicate(true),
        "crop_quality": crop_quality.duplicate(true),
        "crop_pest": crop_pest.duplicate(true),
        "crop_disease": crop_disease.duplicate(true),
        "soil_quality": soil_quality.duplicate(true),
        "seed_stock": seed_stock.duplicate(true),
        "seeds": seeds,
        "fertilizer": fertilizer,
        "pesticide": pesticide,
        "compost": compost,
        "harvest": harvest,
        "harvest_stock": harvest_stock.duplicate(true),
        "lifetime_harvested": lifetime_harvested,
        "money": money,
        "reputation": reputation,
        "mission_index": mission_index,
        "mission_progress": mission_progress,
        "tutorial_step": tutorial_step,
        "tutorial_completed": tutorial_completed,
        "diamonds": diamonds
    }

func _restore_farm_action_snapshot(snapshot: Dictionary) -> void:
    crop_stage = snapshot["crop_stage"].duplicate(true)
    crop_timer = snapshot["crop_timer"].duplicate(true)
    watered = snapshot["watered"].duplicate(true)
    crop_kind = snapshot["crop_kind"].duplicate(true)
    crop_fertilized = snapshot["crop_fertilized"].duplicate(true)
    crop_quality = snapshot["crop_quality"].duplicate(true)
    crop_pest = snapshot["crop_pest"].duplicate(true)
    crop_disease = snapshot["crop_disease"].duplicate(true)
    soil_quality = snapshot["soil_quality"].duplicate(true)
    seed_stock = snapshot["seed_stock"].duplicate(true)
    seeds = int(snapshot["seeds"])
    fertilizer = int(snapshot["fertilizer"])
    pesticide = int(snapshot["pesticide"])
    compost = int(snapshot["compost"])
    harvest = int(snapshot["harvest"])
    harvest_stock = snapshot["harvest_stock"].duplicate(true)
    lifetime_harvested = int(snapshot["lifetime_harvested"])
    money = int(snapshot["money"])
    reputation = int(snapshot["reputation"])
    mission_index = int(snapshot["mission_index"])
    mission_progress = int(snapshot["mission_progress"])
    tutorial_step = int(snapshot["tutorial_step"])
    tutorial_completed = bool(snapshot["tutorial_completed"])
    diamonds = int(snapshot.get("diamonds", diamonds))

func _apply_tool(i: int) -> void:
    var previous_state := _farm_action_snapshot()
    match selected_tool:
        "plant":
            var crop: Dictionary = crop_catalog[selected_crop]
            var crop_id := str(crop["id"])
            if crop_stage[i] == 0 and int(seed_stock.get(crop_id, 0)) > 0:
                crop_stage[i] = 1; crop_timer[i] = 0.0; watered[i] = false
                crop_kind[i] = crop_id; crop_fertilized[i] = false; crop_quality[i] = 1
                seed_stock[crop_id] = int(seed_stock[crop_id]) - 1
                seeds = int(seed_stock.get("wheat", 0))
                _say("بذر %s کاشته شد." % crop["name"])
                _tutorial_event("plant")
            elif crop_stage[i] > 0:
                _say("این زمین قبلاً زیر کشت است.")
            else:
                _say("از بذر %s موجودی نداری؛ از فروشگاه تهیه کن." % crop["name"])
        "water":
            if crop_stage[i]>0 and crop_stage[i]<3:
                watered[i]=true; crop_timer[i]=maxf(0.0,crop_timer[i]-7.0)
                _spawn_farm_effect("water", crop_cells[i])
                _say("آبیاری انجام شد؛ رشد سریع‌تر می‌شود.")
                _tutorial_event("water")
            else: _say("محصول در حال رشد برای آبیاری وجود ندارد.")
        "harvest":
            if crop_stage[i] == 3:
                var crop: Dictionary = _crop_data(crop_kind[i])
                var quantity := int(crop["yield"])
                var quality := crop_quality[i]
                if soil_quality[i] >= 85: quality += 1
                if crop_pest[i] >= 2 or crop_disease[i] >= 2: quality -= 1
                if watered[i] or weather_state == 2: quality += 1
                quality = clampi(quality, 1, 3)
                if quality == 2: quantity += 1
                elif quality == 3: quantity += 2
                harvest += quantity
                harvest_stock[crop_kind[i]] = int(harvest_stock.get(crop_kind[i], 0)) + quantity
                lifetime_harvested += quantity
                _advance_mission("harvest", quantity, false)
                _spawn_farm_effect("harvest", crop_cells[i])
                _say("برداشت %s: %d محصول با کیفیت %s" % [crop["name"], quantity, _quality_name(quality)])
                crop_stage[i] = 0; crop_timer[i] = 0.0; watered[i] = false; crop_kind[i] = ""; crop_fertilized[i] = false; crop_quality[i] = 1
                crop_pest[i] = 0; crop_disease[i] = 0; soil_quality[i] = maxi(35, soil_quality[i] - 8)
                _tutorial_event("harvest")
            else: _say("محصول هنوز آماده برداشت نیست.")
        "fertilize":
            if crop_stage[i] > 0 and crop_stage[i] < 3 and not crop_fertilized[i] and fertilizer > 0:
                fertilizer -= 1; crop_fertilized[i] = true; crop_quality[i] = mini(3, crop_quality[i] + 1); crop_timer[i] = maxf(0.0, crop_timer[i] - 5.0)
                _say("کوددهی انجام شد؛ رشد و کیفیت محصول بهتر می‌شود.")
            elif crop_fertilized[i]: _say("این قطعه قبلاً کوددهی شده است.")
            elif fertilizer <= 0: _say("کود نداری؛ از فروشگاه تهیه کن.")
            else: _say("برای کوددهی، محصول در حال رشد لازم است.")
        "spray":
            if crop_stage[i] > 0 and (crop_pest[i] > 0 or crop_disease[i] > 0) and pesticide > 0:
                pesticide -= 1
                crop_pest[i] = maxi(0, crop_pest[i] - 2)
                crop_disease[i] = maxi(0, crop_disease[i] - 2)
                _say("سم‌پاشی انجام شد؛ آفت و بیماری کاهش یافت.")
            elif pesticide <= 0:
                _say("سم نداری؛ از فروشگاه تهیه کن.")
            else:
                _say("این قطعه آفت یا بیماری قابل درمان ندارد.")
        "compost":
            if crop_stage[i] > 0 and compost > 0:
                compost -= 1
                soil_quality[i] = mini(100, soil_quality[i] + 22)
                crop_quality[i] = mini(3, crop_quality[i] + 1)
                crop_timer[i] = maxf(0.0, crop_timer[i] - 3.0)
                _say("کمپوست اضافه شد؛ سلامت خاک به %d رسید." % soil_quality[i])
            elif compost <= 0:
                _say("کمپوست نداری؛ از فروشگاه تهیه کن.")
            else:
                _say("برای تقویت خاک، ابتدا در این قطعه کشت کن.")

    var current_state := _farm_action_snapshot()
    if current_state != previous_state:
        if _save_game_silent():
            return
        _restore_farm_action_snapshot(previous_state)
        _say("ذخیره عملیات مزرعه ناموفق بود؛ تغییرات به حالت قبل برگشتند.")


func _near(a: Vector2,b: Vector2,r: float) -> bool:
    return a.distance_to(b)<=r

func _load_cargo() -> void:
    if not in_vehicle:
        _say("برای بارگیری باید سوار وانت باشی.")
        return
    if not _near(truck_pos,Vector2(0,1),4.0):
        _say("برای بارگیری کنار مزرعه و انبار بیا.")
        return
    var typed_harvest := _typed_crop_stock_total(harvest_stock)
    var typed_cargo := _typed_crop_stock_total(cargo_stock)
    if typed_harvest < 0 or typed_harvest != harvest or typed_cargo < 0 or typed_cargo != cargo:
        _say("موجودی انبار یا بار وانت با اطلاعات محصولات هم‌خوانی ندارد؛ بارگیری لغو شد.")
        return
    var room := _vehicle_capacity()-cargo-carried_eggs-carried_milk-carried_wool
    if room<=0:
        _say("ظرفیت وانت پر است.")
        return
    var previous_harvest := harvest
    var previous_harvest_stock := harvest_stock.duplicate(true)
    var previous_cargo := cargo
    var previous_cargo_stock := cargo_stock.duplicate(true)
    var previous_tutorial_step := tutorial_step
    var previous_tutorial_completed := tutorial_completed
    var loaded := 0
    for crop in crop_catalog:
        if room <= 0:
            break
        var crop_id := str(crop["id"])
        var amount := mini(room, int(harvest_stock.get(crop_id, 0)))
        if amount > 0:
            harvest_stock[crop_id] = int(harvest_stock[crop_id]) - amount
            cargo_stock[crop_id] = int(cargo_stock.get(crop_id, 0)) + amount
            loaded += amount
            room -= amount
    cargo += loaded
    harvest = maxi(0, harvest - loaded)
    if loaded > 0:
        _tutorial_event("load")
        if _save_game_silent():
            _say("%d واحد محصول با نوع و قیمت جداگانه بارگیری و ذخیره شد." % loaded)
        else:
            harvest = previous_harvest
            harvest_stock = previous_harvest_stock
            cargo = previous_cargo
            cargo_stock = previous_cargo_stock
            tutorial_step = previous_tutorial_step
            tutorial_completed = previous_tutorial_completed
            _say("ذخیره بارگیری ناموفق بود؛ موجودی انبار و وانت به حالت قبل برگشت.")
    else:
        _say("محصولی برای بارگیری در انبار نداری.")

func _crop_market_value(crop_id: String, quantity: int) -> int:
    var crop: Dictionary = _crop_data(crop_id)
    var base_price := int(crop["price"])
    var seasonal_factor: float = [0.85, 1.0, 1.18, 1.55][_season_index()]
    var scarcity_factor: float = 1.12 if not crop["seasons"].has(_season_index()) else 1.0
    return maxi(0, int(round(float(base_price * quantity * market_price) / float(CROP_SELL_PRICE) * seasonal_factor * scarcity_factor)))

func _try_sell() -> void:
    if not in_vehicle:
        _say("برای فروش باید با وانت به بازار بروی.")
        return
    if not _near(truck_pos,Vector2(7,-3),3.0):
        _say("برای فروش، وانت را تا بازار بران.")
        return
    var typed_cargo := _typed_crop_stock_total(cargo_stock)
    if typed_cargo < 0 or typed_cargo != cargo:
        _say("موجودی بار با اطلاعات محصولات هم‌خوانی ندارد؛ فروش لغو شد.")
        return
    var crop_earned := 0
    for crop in crop_catalog:
        var crop_id := str(crop["id"])
        crop_earned += _crop_market_value(crop_id, int(cargo_stock.get(crop_id, 0)))
    var earned := crop_earned + carried_eggs * EGG_PRICE + carried_milk * MILK_PRICE + carried_wool * 140
    if earned <= 0:
        _say("بار وانت خالی است.")
        return
    var previous_money := money
    var previous_daily_earned := daily_earned
    var previous_lifetime_sales := lifetime_sales
    var previous_reputation := reputation
    var previous_cargo := cargo
    var previous_cargo_stock := cargo_stock.duplicate(true)
    var previous_carried_eggs := carried_eggs
    var previous_carried_milk := carried_milk
    var previous_carried_wool := carried_wool
    var previous_mission_index := mission_index
    var previous_mission_progress := mission_progress
    var previous_tutorial_step := tutorial_step
    var previous_tutorial_completed := tutorial_completed

    money += earned
    daily_earned += earned
    lifetime_sales += earned
    reputation += maxi(1, int(earned / 1500))
    _advance_mission("sales", earned, false)
    if cargo > 0:
        _advance_mission("delivery", 1, false)
    cargo = 0
    for crop in crop_catalog:
        cargo_stock[str(crop["id"])] = 0
    carried_eggs = 0
    carried_milk = 0
    carried_wool = 0
    _tutorial_event("sell")

    # A sale is one transaction: money, counters, mission/tutorial progress and
    # cleared cargo must reach disk together or all of them are restored.
    if not _save_game_silent():
        money = previous_money
        daily_earned = previous_daily_earned
        lifetime_sales = previous_lifetime_sales
        reputation = previous_reputation
        cargo = previous_cargo
        cargo_stock = previous_cargo_stock
        carried_eggs = previous_carried_eggs
        carried_milk = previous_carried_milk
        carried_wool = previous_carried_wool
        mission_index = previous_mission_index
        mission_progress = previous_mission_progress
        tutorial_step = previous_tutorial_step
        tutorial_completed = previous_tutorial_completed
        _say("ذخیره فروش ناموفق بود؛ پول و بار بدون تغییر باقی ماند.")
        return

    _say("فروش انجام شد؛ %d سکه دریافت کردی. محصولات مختلف قیمت مخصوص خودشان را دارند." % earned)
    if daily_earned >= daily_goal and not daily_reward_claimed:
        _say("هدف فروش روزانه تکمیل شد؛ با J پاداش را دریافت کن.")

func _claim_daily_reward() -> void:
    if daily_reward_claimed:
        _say("پاداش امروز را قبلاً گرفته‌ای.")
    elif daily_earned < daily_goal:
        _say("برای پاداش باید %d سکه دیگر فروش داشته باشی." % (daily_goal-daily_earned))
    else:
        var previous_money := money
        var previous_reputation := reputation
        daily_reward_claimed = true
        money += 700
        reputation += 3
        if _save_game_silent():
            _say("پاداش روزانه ۷۰۰ سکه و ۳ اعتبار دریافت شد!")
        else:
            daily_reward_claimed = false
            money = previous_money
            reputation = previous_reputation
            _say("ذخیره پاداش روزانه ناموفق بود؛ مبلغی دریافت نشد.")

func _collect_animal_goods(kind: String) -> void:
    var is_eggs := kind == "eggs"
    var available := eggs if is_eggs else (milk if kind == "milk" else wool)
    var product_name := "تخم‌مرغ" if is_eggs else ("شیر" if kind == "milk" else "پشم")
    if available <= 0:
        _say("فعلاً %s برای جمع‌آوری نیست." % product_name)
        return
    var room := _vehicle_capacity() - cargo - carried_eggs - carried_milk - carried_wool
    if room <= 0:
        _say("ظرفیت وانت پر است.")
        return
    var amount := mini(room, available)
    var previous_eggs := eggs
    var previous_milk := milk
    var previous_carried_eggs := carried_eggs
    var previous_carried_milk := carried_milk
    var previous_carried_wool := carried_wool
    var previous_money := money
    var previous_reputation := reputation
    var previous_mission_index := mission_index
    var previous_mission_progress := mission_progress
    if is_eggs:
        eggs -= amount
        carried_eggs += amount
    elif kind == "milk":
        milk -= amount
        carried_milk += amount
    else:
        wool -= amount
        carried_wool += amount
    _advance_mission("animal", amount, false)
    if _save_game_silent():
        _say("%d واحد %s جمع‌آوری و در وانت بارگیری شد." % [amount, product_name])
    else:
        eggs = previous_eggs
        milk = previous_milk
        carried_eggs = previous_carried_eggs
        carried_milk = previous_carried_milk
        carried_wool = previous_carried_wool
        money = previous_money
        reputation = previous_reputation
        mission_index = previous_mission_index
        mission_progress = previous_mission_progress
        _say("ذخیره جمع‌آوری ناموفق بود؛ محصولات به انبار برگشتند.")

func _collect_eggs() -> void:
    _collect_animal_goods("eggs")

func _collect_milk() -> void:
    _collect_animal_goods("milk")

func _collect_wool() -> void:
    _collect_animal_goods("wool")


func _buy_supplies() -> void:
    _say("برای خرید هر بذر یا وسیله، تصویر همان کالا را در فروشگاه لمس کن.")

func _buy_animal(animal_kind_override: String = "") -> void:
    var animal_kind := animal_kind_override
    var price := 0
    if animal_kind == "chicken":
        price = 250
    elif animal_kind == "cow":
        price = 900
    elif animal_kind == "sheep":
        price = 650
    elif _near(player_pos,Vector2(-5,-4),3.0):
        animal_kind = "chicken"
        price = 250
    elif animal_kind.is_empty() and _near(player_pos,Vector2(-5,-6),3.0):
        animal_kind = "cow"
        price = 900
    elif animal_kind.is_empty() and _near(player_pos,Vector2(-9,-7),3.0):
        animal_kind = "sheep"
        price = 650
    elif animal_kind.is_empty():
        _say("برای خرید مرغ، گاو یا گوسفند کنار جایگاه همان دام برو.")
        return
    if money < price:
        _say("برای خرید این دام پول کافی نداری.")
        return
    var previous_money := money
    money -= price
    if animal_kind == "chicken":
        chickens += 1
    elif animal_kind == "cow":
        cows += 1
    else:
        sheep += 1
    if _save_game_silent():
        if animal_kind == "chicken":
            _say("یک مرغ خریدی؛ هر ۳۵ ثانیه تخم‌مرغ تولید می‌کند.")
        elif animal_kind == "cow":
            _say("یک گاو خریدی؛ هر ۳۵ ثانیه شیر تولید می‌کند.")
        else:
            _say("یک گوسفند خریدی؛ با خوراک کافی پشم تولید می‌کند.")
    else:
        money = previous_money
        if animal_kind == "chicken":
            chickens -= 1
        elif animal_kind == "cow":
            cows -= 1
        else:
            sheep -= 1
        _say("ذخیره خرید دام ناموفق بود؛ پولت برگشت.")


func _buy_land() -> void:
    if land_level>=2:
        _say("تمام زمین‌های قابل خرید را گرفته‌ای.")
        return
    var price := 5000*(land_level+1)
    if money<price:
        _say("برای توسعه زمین %d سکه لازم داری." % price)
        return
    var previous_money := money
    money -= price
    land_level += 1
    _make_farm()
    if _save_game_silent():
        _say("زمین جدید خریدی؛ قطعه‌های بیشتری باز شد و پیشرفت ذخیره شد.")
    else:
        money = previous_money
        land_level -= 1
        _make_farm()
        _say("ذخیره توسعه زمین ناموفق بود؛ پول و زمین به حالت قبل برگشت.")

func _buy_next_vehicle() -> void:
    var next := -1
    for i in range(vehicles.size()):
        if not owned_vehicles.has(i):
            next=i
            break
    if next<0: _say("همه خودروها را خریده‌ای."); return
    var price := int(vehicles[next]["price"])
    var diamond_cost := int(vehicles[next].get("diamonds", 0))
    if money < price or diamonds < diamond_cost:
        _say("برای خرید %s به %d سکه و %d الماس نیاز داری." % [vehicles[next]["name"], price, diamond_cost]); return
    var previous := _vehicle_transaction_snapshot()
    money -= price
    diamonds -= diamond_cost
    owned_vehicles.append(next)
    vehicle_index = next
    fuel = float(vehicles[next]["fuel"])
    vehicle_damage = 0.0
    _finish_vehicle_transaction(previous, "%s خریداری شد." % vehicles[next]["name"])


func _cycle_vehicle(direction: int) -> void:
    if in_vehicle: return
    if owned_vehicles.size()<2: _say("فعلاً فقط یک خودرو داری."); return
    var previous := _vehicle_transaction_snapshot()
    var idx := owned_vehicles.find(vehicle_index)
    idx=(idx+direction+owned_vehicles.size())%owned_vehicles.size()
    vehicle_index=owned_vehicles[idx]
    fuel=minf(fuel,float(_current_vehicle()["fuel"]))
    _finish_vehicle_transaction(previous, "خودروی انتخاب‌شده: %s" % _current_vehicle()["name"])


func _refuel() -> void:
    if not in_vehicle or not _near(truck_pos,Vector2(5,-5),3.0):
        _say("برای سوخت‌گیری با وانت کنار پمپ بنزین برو."); return
    var tank_capacity := _vehicle_fuel_capacity()
    var cost := int(maxf(0.0, tank_capacity-fuel)*35.0)
    if cost <= 0:
        _say("باک خودرو پر است.")
        return
    if money<cost: _say("پول کافی برای سوخت‌گیری نداری."); return
    var previous := _vehicle_transaction_snapshot()
    money -= cost
    fuel = tank_capacity
    _finish_vehicle_transaction(previous, "باک پر شد؛ %d سکه پرداخت کردی." % cost)


func _repair_vehicle() -> void:
    if not in_vehicle or not _near(truck_pos,Vector2(8,-5),3.0):
        _say("برای تعمیر با وانت کنار تعمیرگاه برو."); return
    if vehicle_damage <= 0.0:
        _say("خودرو نیازی به تعمیر ندارد.")
        return
    var cost := int(vehicle_damage*90.0)
    if money<cost: _say("پول کافی برای تعمیر نداری."); return
    var previous := _vehicle_transaction_snapshot()
    money -= cost
    vehicle_damage = 0.0
    _finish_vehicle_transaction(previous, "خودرو تعمیر شد.")

func _interact_vehicle() -> void:
    if _near(truck_pos,Vector2(7,-3),3.0): _try_sell()
    elif _near(truck_pos,Vector2(5,-5),3.0): _refuel()
    elif _near(truck_pos,Vector2(8,-5),3.0): _repair_vehicle()
    elif _near(truck_pos,Vector2(0,1),4.0): _load_cargo()
    else: _say("برای بارگیری، بازار، پمپ یا تعمیرگاه نزدیک شو.")

func _toggle_vehicle() -> void:
    if in_vehicle:
        in_vehicle = false
        player_pos = truck_pos + Vector2(1.0, 0.8)
        truck_speed = 0.0
        _save_game_silent()
        _say("از وانت پیاده شدی.")
    elif player_pos.distance_to(truck_pos) <= 5.0:
        player_pos = truck_pos
        truck_speed = 0.0
        in_vehicle = true
        _save_game_silent()
        queue_redraw()
        _say("سوار وانت شدی؛ حالا با دسته حرکت کن.")
    else:
        _say("برای سوار شدن به وانت نزدیک شو.")

func _say(s: String) -> void:
    message=s
    message_time=4.0

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
        _save_game_silent()

func _write_save_atomically(data: Dictionary) -> bool:
    var temp_path := "user://rural_life_save.tmp"
    var temp := FileAccess.open(temp_path, FileAccess.WRITE)
    if temp == null:
        return false
    temp.store_string(JSON.stringify(data))
    temp.flush()
    temp.close()

    # Rotate only a valid, supported primary save into the backup. If the
    # primary is corrupt, preserve the last known-good backup during recovery.
    if FileAccess.file_exists(SAVE_PATH):
        var current := FileAccess.open(SAVE_PATH, FileAccess.READ)
        if current:
            var previous_text := current.get_as_text()
            current.close()
            var previous_data = JSON.parse_string(previous_text)
            if typeof(previous_data) == TYPE_DICTIONARY:
                var previous_schema: Variant = previous_data.get("schema_version", 1)
                var supported_schema := typeof(previous_schema) == TYPE_INT and int(previous_schema) <= save_schema_version
                if supported_schema:
                    var backup := FileAccess.open("user://rural_life_save_backup.json", FileAccess.WRITE)
                    if backup:
                        backup.store_string(previous_text)
                        backup.flush()
                        backup.close()

    var absolute_temp := ProjectSettings.globalize_path(temp_path)
    var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
    var rename_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
    if rename_error == OK:
        return true

    # Some Android filesystems cannot replace an existing destination by rename.
    # Preserve the backup, copy the complete temporary file, close both handles,
    # and parse the written result before reporting success.
    var source := FileAccess.open(temp_path, FileAccess.READ)
    if source == null:
        return false
    var pending_text := source.get_as_text()
    source.close()
    if typeof(JSON.parse_string(pending_text)) != TYPE_DICTIONARY:
        return false

    var destination := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if destination == null:
        return false
    destination.store_string(pending_text)
    destination.flush()
    destination.close()

    var verification := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if verification == null:
        return false
    var verified_data = JSON.parse_string(verification.get_as_text())
    verification.close()
    if typeof(verified_data) != TYPE_DICTIONARY:
        return false

    DirAccess.remove_absolute(absolute_temp)
    return true

func _save_game_silent() -> bool:
    var next_revision := save_revision + 1
    var crop_records: Array[Dictionary] = []
    for i in range(crop_cells.size()):
        crop_records.append({"x":crop_cells[i].x,"y":crop_cells[i].y,"stage":crop_stage[i],"timer":crop_timer[i],"watered":watered[i],"kind":crop_kind[i],"fertilized":crop_fertilized[i],"quality":crop_quality[i],"pest":crop_pest[i],"disease":crop_disease[i],"soil":soil_quality[i]})
    var data := {
        "schema_version":save_schema_version,"save_revision":next_revision,"saved_at":Time.get_datetime_string_from_system(true),
        "crop_records":crop_records,
        "seed_stock":seed_stock,"selected_crop":selected_crop,"fertilizer":fertilizer,"pesticide":pesticide,"compost":compost,
        "money":money,"diamonds":diamonds,"character_gender":character_gender,"outfit_index":outfit_index,"snow_cover":snow_cover,"house_level":house_level,"warehouse_level":warehouse_level,"warehouse_stock":warehouse_stock,"warehouse_batches":warehouse_batches,"seeds":seeds,"harvest":harvest,"harvest_stock":harvest_stock,"cargo_stock":cargo_stock,"fuel":fuel,"day":day,"clock":clock,
        "player_x":player_pos.x,"player_y":player_pos.y,"truck_x":truck_pos.x,"truck_y":truck_pos.y,
        "truck_angle":truck_angle,"in_vehicle":in_vehicle,"crop_stage":crop_stage,"crop_timer":crop_timer,
        "watered":watered,"chickens":chickens,"cows":cows,"sheep":sheep,"eggs":eggs,"milk":milk,"wool":wool,
        "cargo":cargo,"carried_eggs":carried_eggs,"carried_milk":carried_milk,"carried_wool":carried_wool,
        "land_level":land_level,"vehicle_index":vehicle_index,"owned_vehicles":owned_vehicles,
        "vehicle_damage":vehicle_damage,"feed":feed,"animal_happiness":animal_happiness,"animals_petted_today":animals_petted_today,"daily_goal":daily_goal,
        "daily_earned":daily_earned,"daily_reward_claimed":daily_reward_claimed,
        "market_price":market_price,"completed_days":completed_days,
        "reputation":reputation,"mission_index":mission_index,"mission_progress":mission_progress,
        "buildings_owned":buildings_owned,"order_index":order_index,"order_progress":order_progress,
        "vehicle_engine_level":vehicle_engine_level,"vehicle_capacity_level":vehicle_capacity_level,"vehicle_fuel_level":vehicle_fuel_level,
        "tutorial_step":tutorial_step,"tutorial_completed":tutorial_completed,
        "villager_friendship":villager_friendship,"villager_last_chat_day":villager_last_chat_day,
        "weather_state":weather_state,"lifetime_harvested":lifetime_harvested,"lifetime_sales":lifetime_sales,"achievement_claimed":achievement_claimed
    }
    var saved := _write_save_atomically(data)
    if saved:
        save_revision = next_revision
        has_save = true
    return saved

func _save_game() -> void:
    var next_revision := save_revision + 1
    var crop_records: Array[Dictionary] = []
    for i in range(crop_cells.size()):
        crop_records.append({"x":crop_cells[i].x,"y":crop_cells[i].y,"stage":crop_stage[i],"timer":crop_timer[i],"watered":watered[i],"kind":crop_kind[i],"fertilized":crop_fertilized[i],"quality":crop_quality[i],"pest":crop_pest[i],"disease":crop_disease[i],"soil":soil_quality[i]})
    var data := {
        "schema_version":save_schema_version,"save_revision":next_revision,"saved_at":Time.get_datetime_string_from_system(true),
        "crop_records":crop_records,
        "seed_stock":seed_stock,"selected_crop":selected_crop,"fertilizer":fertilizer,"pesticide":pesticide,"compost":compost,
        "money":money,"diamonds":diamonds,"character_gender":character_gender,"outfit_index":outfit_index,"snow_cover":snow_cover,"house_level":house_level,"warehouse_level":warehouse_level,"warehouse_stock":warehouse_stock,"warehouse_batches":warehouse_batches,"seeds":seeds,"harvest":harvest,"harvest_stock":harvest_stock,"cargo_stock":cargo_stock,"fuel":fuel,"day":day,"clock":clock,
        "player_x":player_pos.x,"player_y":player_pos.y,"truck_x":truck_pos.x,"truck_y":truck_pos.y,
        "truck_angle":truck_angle,"in_vehicle":in_vehicle,"crop_stage":crop_stage,"crop_timer":crop_timer,
        "watered":watered,"chickens":chickens,"cows":cows,"eggs":eggs,"milk":milk,
        "cargo":cargo,"carried_eggs":carried_eggs,"carried_milk":carried_milk,
        "land_level":land_level,"vehicle_index":vehicle_index,"owned_vehicles":owned_vehicles,
        "vehicle_damage":vehicle_damage,"feed":feed,"animal_happiness":animal_happiness,"animals_petted_today":animals_petted_today,"daily_goal":daily_goal,
        "daily_earned":daily_earned,"daily_reward_claimed":daily_reward_claimed,
        "market_price":market_price,"completed_days":completed_days,
        "reputation":reputation,"mission_index":mission_index,
        "mission_progress":mission_progress,
        "buildings_owned":buildings_owned,"order_index":order_index,"order_progress":order_progress,
        "vehicle_engine_level":vehicle_engine_level,"vehicle_capacity_level":vehicle_capacity_level,"vehicle_fuel_level":vehicle_fuel_level,
        "tutorial_step":tutorial_step,"tutorial_completed":tutorial_completed,
        "villager_friendship":villager_friendship,"villager_last_chat_day":villager_last_chat_day,
        "weather_state":weather_state,"lifetime_harvested":lifetime_harvested,"lifetime_sales":lifetime_sales,"achievement_claimed":achievement_claimed
    }
    if _write_save_atomically(data):
        save_revision = next_revision
        has_save = true
        _say("بازی با موفقیت ذخیره شد.")
    else:
        _say("ذخیره‌سازی ناموفق بود؛ نسخه قبلی حفظ شد.")

func _load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH): return
    var f := FileAccess.open(SAVE_PATH,FileAccess.READ)
    if not f: return
    var parsed = JSON.parse_string(f.get_as_text())
    f.close()
    if typeof(parsed)!=TYPE_DICTIONARY:
        if FileAccess.file_exists("user://rural_life_save_backup.json"):
            var backup_file := FileAccess.open("user://rural_life_save_backup.json",FileAccess.READ)
            if backup_file:
                parsed = JSON.parse_string(backup_file.get_as_text())
                backup_file.close()
        if typeof(parsed)!=TYPE_DICTIONARY:
            has_save = false
            _say("فایل ذخیره قابل خواندن نیست و نسخه پشتیبان هم پیدا نشد.")
            return
        _say("فایل ذخیره آسیب دیده بود؛ نسخه پشتیبان بازیابی شد.")
    has_save = true
    # Versioned local save migration: absent fields keep safe defaults; old crop arrays remain supported.
    var loaded_schema := int(parsed.get("schema_version",1))
    if loaded_schema > save_schema_version:
        has_save = false
        _say("این ذخیره متعلق به نسخه جدیدتری است؛ برای جلوگیری از آسیب، بارگذاری انجام نشد.")
        return
    money=maxi(0,int(parsed.get("money",money))); diamonds=maxi(0,int(parsed.get("diamonds",0))); character_gender=clampi(int(parsed.get("character_gender",0)),0,1); outfit_index=clampi(int(parsed.get("outfit_index",0)),0,2); snow_cover=clampf(float(parsed.get("snow_cover",0.0)),0.0,1.0)
    house_level=clampi(int(parsed.get("house_level",1)),1,3)
    warehouse_level=clampi(int(parsed.get("warehouse_level",1)),1,5)
    warehouse_stock=_safe_crop_stock(parsed.get("warehouse_stock", {"wheat":0,"corn":0,"pumpkin":0,"turnip":0}), {"wheat":0,"corn":0,"pumpkin":0,"turnip":0})
    for stored in crop_catalog:
        var stored_id := str(stored["id"])
        warehouse_stock[stored_id] = maxi(0, int(warehouse_stock.get(stored_id, 0)))
    _load_warehouse_batches(parsed.get("warehouse_batches", {}))
    seeds=maxi(0,int(parsed.get("seeds",seeds)))
    harvest=maxi(0,int(parsed.get("harvest",harvest))); fuel=maxf(0.0,float(parsed.get("fuel",fuel)))
    day=maxi(1,int(parsed.get("day",day))); clock=clampf(float(parsed.get("clock",clock)),6.0,20.0)
    player_pos=Vector2(float(parsed.get("player_x",0)),float(parsed.get("player_y",0)))
    truck_pos=Vector2(float(parsed.get("truck_x",3)),float(parsed.get("truck_y",2)))
    truck_angle=float(parsed.get("truck_angle",0.0)); in_vehicle=bool(parsed.get("in_vehicle",false))
    chickens=maxi(0,int(parsed.get("chickens",0))); cows=maxi(0,int(parsed.get("cows",0))); sheep=maxi(0,int(parsed.get("sheep",0)))
    eggs=maxi(0,int(parsed.get("eggs",0))); milk=maxi(0,int(parsed.get("milk",0))); wool=maxi(0,int(parsed.get("wool",0)))
    cargo=maxi(0,int(parsed.get("cargo",0))); carried_eggs=maxi(0,int(parsed.get("carried_eggs",0)))
    carried_milk=maxi(0,int(parsed.get("carried_milk",0))); carried_wool=maxi(0,int(parsed.get("carried_wool",0))); land_level=clampi(int(parsed.get("land_level",0)),0,2)
    vehicle_index=_safe_vehicle_index(int(parsed.get("vehicle_index",0))); vehicle_damage=clampf(float(parsed.get("vehicle_damage",0.0)),0.0,100.0)
    feed=maxi(0,int(parsed.get("feed",feed))); animal_happiness=clampi(int(parsed.get("animal_happiness",55)),0,100); animals_petted_today=bool(parsed.get("animals_petted_today",false)); daily_goal=int(parsed.get("daily_goal",daily_goal))
    if daily_goal < 500:
        daily_goal = 3000 + maxi(0, day - 1) * 500
    daily_earned=int(parsed.get("daily_earned",daily_earned))
    daily_reward_claimed=bool(parsed.get("daily_reward_claimed",false))
    market_price=int(parsed.get("market_price",market_price))
    completed_days=int(parsed.get("completed_days",completed_days))
    reputation=int(parsed.get("reputation",reputation))
    mission_index=clampi(int(parsed.get("mission_index",mission_index)),0,mission_defs.size())
    mission_progress=maxi(0,int(parsed.get("mission_progress",mission_progress)))
    buildings_owned.clear()
    for b in _safe_loaded_array(parsed.get("buildings_owned", [])): buildings_owned.append(str(b))
    order_index=clampi(int(parsed.get("order_index",0)),0,order_defs.size())
    order_progress=maxi(0,int(parsed.get("order_progress",0)))
    vehicle_engine_level=clampi(int(parsed.get("vehicle_engine_level",0)),0,3)
    vehicle_capacity_level=clampi(int(parsed.get("vehicle_capacity_level",0)),0,3)
    vehicle_fuel_level=clampi(int(parsed.get("vehicle_fuel_level",0)),0,3)
    seed_stock = _safe_crop_stock(parsed.get("seed_stock", {"wheat":seeds, "corn":0, "pumpkin":0, "turnip":0}), {"wheat":seeds, "corn":0, "pumpkin":0, "turnip":0})
    for crop in crop_catalog:
        var crop_id := str(crop["id"])
        seed_stock[crop_id] = maxi(0, int(seed_stock.get(crop_id, 0)))
    harvest_stock = _safe_crop_stock(parsed.get("harvest_stock", {"wheat":harvest, "corn":0, "pumpkin":0, "turnip":0}), {"wheat":harvest, "corn":0, "pumpkin":0, "turnip":0})
    cargo_stock = _safe_crop_stock(parsed.get("cargo_stock", {"wheat":cargo, "corn":0, "pumpkin":0, "turnip":0}), {"wheat":cargo, "corn":0, "pumpkin":0, "turnip":0})
    harvest = 0
    cargo = 0
    for crop in crop_catalog:
        var stock_crop_id := str(crop["id"])
        harvest_stock[stock_crop_id] = maxi(0, int(harvest_stock.get(stock_crop_id, 0)))
        cargo_stock[stock_crop_id] = maxi(0, int(cargo_stock.get(stock_crop_id, 0)))
        harvest += int(harvest_stock[stock_crop_id])
        cargo += int(cargo_stock[stock_crop_id])
    selected_crop = clampi(int(parsed.get("selected_crop", 0)), 0, crop_catalog.size()-1)
    fertilizer = maxi(0, int(parsed.get("fertilizer", 4)))
    pesticide = maxi(0, int(parsed.get("pesticide", 3)))
    compost = maxi(0, int(parsed.get("compost", 4)))
    tutorial_step=clampi(int(parsed.get("tutorial_step",0)),0,TUTORIAL_STEPS.size())
    tutorial_completed=bool(parsed.get("tutorial_completed", loaded_schema < 7 or tutorial_step >= TUTORIAL_STEPS.size()))
    villager_friendship=clampi(int(parsed.get("villager_friendship",0)),0,30)
    villager_last_chat_day=clampi(int(parsed.get("villager_last_chat_day",-1)),-1,day)
    weather_state=clampi(int(parsed.get("weather_state",0)),0,2)
    lifetime_harvested=maxi(0,int(parsed.get("lifetime_harvested",harvest)))
    lifetime_sales=maxi(0,int(parsed.get("lifetime_sales",daily_earned)))
    var saved_achievements: Array = _safe_loaded_array(parsed.get("achievement_claimed", []))
    for i in range(mini(achievement_claimed.size(), saved_achievements.size())):
        achievement_claimed[i] = bool(saved_achievements[i])
    owned_vehicles.clear()
    for v in _safe_loaded_array(parsed.get("owned_vehicles", [0])):
        var vehicle_id := clampi(int(v),0,vehicles.size()-1)
        if not owned_vehicles.has(vehicle_id): owned_vehicles.append(vehicle_id)
    if owned_vehicles.is_empty(): owned_vehicles=[0]
    vehicle_index = _safe_vehicle_index(vehicle_index)
    if not owned_vehicles.has(vehicle_index):
        vehicle_index = owned_vehicles[0]
    fuel = minf(fuel, _vehicle_fuel_capacity())
    save_revision=int(parsed.get("save_revision",1))
    last_save_time=str(parsed.get("saved_at",""))
    _make_farm()
    var records: Array = _safe_loaded_array(parsed.get("crop_records", []))
    if not records.is_empty():
        for record in records:
            if typeof(record) != TYPE_DICTIONARY:
                continue
            var raw_x: Variant = record.get("x", null)
            var raw_y: Variant = record.get("y", null)
            # JSON numeric values may be decoded as ints or floats. Accept
            # only whole-number coordinates; reject strings and fractional cells.
            if (typeof(raw_x) != TYPE_INT and typeof(raw_x) != TYPE_FLOAT) or (typeof(raw_y) != TYPE_INT and typeof(raw_y) != TYPE_FLOAT):
                continue
            if not is_equal_approx(float(raw_x), roundf(float(raw_x))) or not is_equal_approx(float(raw_y), roundf(float(raw_y))):
                continue
            var cell := Vector2i(int(raw_x), int(raw_y))
            var idx := crop_cells.find(cell)
            if idx >= 0:
                var raw_stage: Variant = record.get("stage", 0)
                var raw_timer: Variant = record.get("timer", 0.0)
                if typeof(raw_stage) != TYPE_INT and typeof(raw_stage) != TYPE_FLOAT:
                    raw_stage = 0
                if typeof(raw_timer) != TYPE_INT and typeof(raw_timer) != TYPE_FLOAT:
                    raw_timer = 0.0
                crop_stage[idx] = clampi(int(raw_stage), 0, 3)
                crop_timer[idx] = maxf(0.0, float(raw_timer))
                watered[idx] = bool(record.get("watered", false))
                var loaded_crop_kind := str(record.get("kind", "wheat" if crop_stage[idx] > 0 else ""))
                var crop_kind_is_valid := false
                for crop_definition in crop_catalog:
                    if str(crop_definition["id"]) == loaded_crop_kind:
                        crop_kind_is_valid = true
                        break
                crop_kind[idx] = loaded_crop_kind if crop_kind_is_valid else ("wheat" if crop_stage[idx] > 0 else "")
                crop_fertilized[idx] = bool(record.get("fertilized", false))
                crop_quality[idx] = clampi(int(record.get("quality", 1)), 1, 3)
                crop_pest[idx] = clampi(int(record.get("pest", 0)), 0, 3)
                crop_disease[idx] = clampi(int(record.get("disease", 0)), 0, 3)
                soil_quality[idx] = clampi(int(record.get("soil", 70)), 0, 100)
    else:
        # Backward compatibility with saves created before coordinate-based crop records.
        var stages: Array = _safe_loaded_array(parsed.get("crop_stage", []))
        var timers: Array = _safe_loaded_array(parsed.get("crop_timer", []))
        var water_data: Array = _safe_loaded_array(parsed.get("watered", []))
        for i in range(mini(crop_stage.size(), stages.size())):
            var raw_legacy_stage: Variant = stages[i]
            if typeof(raw_legacy_stage) != TYPE_INT and typeof(raw_legacy_stage) != TYPE_FLOAT:
                raw_legacy_stage = 0
            crop_stage[i] = clampi(int(raw_legacy_stage), 0, 3)
        # Saves created before typed crop inventories only contained wheat crops.
        # Restore that implicit type so legacy planted plots remain harvestable and sellable.
        for i in range(mini(crop_kind.size(), stages.size())):
            if crop_stage[i] > 0:
                crop_kind[i] = "wheat"
        for i in range(mini(crop_timer.size(), timers.size())):
            var raw_legacy_timer: Variant = timers[i]
            if typeof(raw_legacy_timer) != TYPE_INT and typeof(raw_legacy_timer) != TYPE_FLOAT:
                raw_legacy_timer = 0.0
            crop_timer[i] = maxf(0.0, float(raw_legacy_timer))
        for i in range(mini(watered.size(),water_data.size())): watered[i]=bool(water_data[i])

func _draw_achievement_toast() -> void:
    var alpha := clampf(achievement_toast_time / 0.35, 0.0, 1.0)
    var slide := (1.0 - alpha) * 22.0
    var rect := Rect2(430, 145 - slide, 420, 72)
    draw_rect(rect, Color("#172820", 0.96 * alpha), true)
    draw_rect(rect, Color("#e4c47d", 0.95 * alpha), false, 2.0)
    draw_circle(rect.position + Vector2(38, 36), 19.0 + sin(anim_time * 8.0) * 2.0, Color("#d6ad4f", alpha))
    _text_left("دستاورد تکمیل شد", rect.position + Vector2(70, 29), 16, Color("#fff0c8", alpha), 320)
    _text_left(achievement_toast_title, rect.position + Vector2(70, 54), 17, Color("#d7e8c8", alpha), 320)


func _draw_iran_flag() -> void:
    var p := _world_point(Vector2(-0.4, 4.2)) + Vector2(0, -34)
    var wind_strength := 4.0 if weather_state != 2 else 9.0
    var wind := sin(anim_time * (1.8 if weather_state != 2 else 3.2)) * wind_strength
    draw_rect(Rect2(p + Vector2(-2, 0), Vector2(4, 82)), Color("#6a5138"), true)
    for band in range(3):
        var y := float(band) * 12.0
        var wave := sin(anim_time * 2.0 + float(band) * 0.6) * wind
        var points := PackedVector2Array([
            p + Vector2(2, y), p + Vector2(48 + wave, y + 3),
            p + Vector2(46 + wave * 0.8, y + 12), p + Vector2(2, y + 12)
        ])
        var flag_color := Color("#239b56") if band == 0 else (Color.WHITE if band == 1 else Color("#da3333"))
        draw_colored_polygon(points, flag_color)
    # Small pixel-scale rendering of the official central emblem.
    draw_string(ui_font, p + Vector2(10, 25), "الله", HORIZONTAL_ALIGNMENT_CENTER, 30, _ui_font_size(14), Color("#d52b35"))


func _warehouse_shelf_life(cid: String) -> int:
    return int(WAREHOUSE_SHELF_LIFE.get(cid, 21))

func _load_warehouse_batches(raw_batches: Variant) -> void:
    warehouse_batches = {"wheat":[], "corn":[], "pumpkin":[], "turnip":[]}
    var source: Dictionary = _safe_loaded_dictionary(raw_batches, {})
    for crop in crop_catalog:
        var cid := str(crop["id"])
        var raw_list: Array = _safe_loaded_array(source.get(cid, []))
        for raw_batch in raw_list:
            if typeof(raw_batch) != TYPE_DICTIONARY:
                continue
            var amount := maxi(0, int(raw_batch.get("amount", 0)))
            if amount <= 0:
                continue
            var stored_day := maxi(1, int(raw_batch.get("stored_day", day)))
            var expiry_day := int(raw_batch.get("expiry_day", stored_day + _warehouse_shelf_life(cid)))
            if expiry_day <= stored_day:
                expiry_day = stored_day + _warehouse_shelf_life(cid)
            (warehouse_batches[cid] as Array).append({
                "amount":amount, "stored_day":stored_day, "expiry_day":expiry_day,
                "warned_7":bool(raw_batch.get("warned_7", false)),
                "warned_3":bool(raw_batch.get("warned_3", false)),
                "warned_1":bool(raw_batch.get("warned_1", false))
            })
        var batch_total := _warehouse_batch_total(cid)
        if batch_total < int(warehouse_stock.get(cid, 0)):
            (warehouse_batches[cid] as Array).append({
                "amount":int(warehouse_stock[cid]) - batch_total, "stored_day":day,
                "expiry_day":day + _warehouse_shelf_life(cid), "warned_7":false, "warned_3":false, "warned_1":false
            })
        elif batch_total > int(warehouse_stock.get(cid, 0)):
            warehouse_stock[cid] = batch_total

func _warehouse_batch_total(cid: String) -> int:
    var total := 0
    for batch in _safe_loaded_array(warehouse_batches.get(cid, [])):
        if typeof(batch) == TYPE_DICTIONARY:
            total += maxi(0, int(batch.get("amount", 0)))
    return total

func _warehouse_expiry_info(cid: String) -> Dictionary:
    var earliest: Dictionary = {}
    var batch_count := 0
    for batch in _safe_loaded_array(warehouse_batches.get(cid, [])):
        if typeof(batch) != TYPE_DICTIONARY or int(batch.get("amount", 0)) <= 0:
            continue
        batch_count += 1
        if earliest.is_empty() or int(batch.get("expiry_day", 0)) < int(earliest.get("expiry_day", 0)):
            earliest = batch
    if earliest.is_empty():
        return {}
    var expiry_day := int(earliest.get("expiry_day", day))
    var days_left := maxi(0, expiry_day - day)
    var shelf_life := _warehouse_shelf_life(cid)
    return {
        "expiry_day":expiry_day,
        "days_left":days_left,
        "amount":int(earliest.get("amount", 0)),
        "batch_count":batch_count,
        "freshness":clampf(float(days_left) / float(maxi(1, shelf_life)), 0.0, 1.0)
    }

func _advance_warehouse_spoilage() -> void:
    var changed := false
    var spoiled_summary: Array[String] = []
    var warning_summary: Array[String] = []
    for crop in crop_catalog:
        var cid := str(crop["id"])
        var batches: Array = _safe_loaded_array(warehouse_batches.get(cid, []))
        var kept: Array[Dictionary] = []
        var spoiled := 0
        for raw_batch in batches:
            if typeof(raw_batch) != TYPE_DICTIONARY:
                continue
            var batch: Dictionary = raw_batch.duplicate(true)
            var remaining := int(batch.get("expiry_day", day)) - day
            var amount := maxi(0, int(batch.get("amount", 0)))
            if remaining <= 0:
                spoiled += amount
                changed = true
                continue
            if remaining <= 7 and not bool(batch.get("warned_7", false)):
                batch["warned_7"] = true
                changed = true
                warning_summary.append("%s: %d عدد، %d روز تا فساد" % [str(crop["name"]), amount, remaining])
            if remaining <= 3 and not bool(batch.get("warned_3", false)):
                batch["warned_3"] = true
                changed = true
                warning_summary.append("هشدار جدی %s: %d روز مانده" % [str(crop["name"]), remaining])
            if remaining == 1 and not bool(batch.get("warned_1", false)):
                batch["warned_1"] = true
                changed = true
                warning_summary.append("فوری! %s فردا فاسد می‌شود" % str(crop["name"]))
            kept.append(batch)
        warehouse_batches[cid] = kept
        if spoiled > 0:
            warehouse_stock[cid] = maxi(0, int(warehouse_stock.get(cid, 0)) - spoiled)
            spoiled_summary.append("%d %s" % [spoiled, str(crop["name"])])
    if not spoiled_summary.is_empty():
        changed = true
    if not warning_summary.is_empty() or not spoiled_summary.is_empty():
        var report_parts: Array[String] = []
        if not warning_summary.is_empty():
            report_parts.append("هشدار انبار: " + " | ".join(warning_summary))
        if not spoiled_summary.is_empty():
            report_parts.append("محصولات فاسد و دورریخته‌شده: " + "، ".join(spoiled_summary))
        _say(" / ".join(report_parts))
    if changed:
        _save_game_silent()

func _warehouse_total() -> int:
    var total := 0
    for crop in crop_catalog:
        total += int(warehouse_stock.get(str(crop["id"]), 0))
    return total

func _upgrade_house() -> void:
    if house_level >= 3:
        _say("خانه در بالاترین سطح است.")
        return
    var costs := [0, 8000, 20000]
    var gems := [0, 2, 5]
    var cost := int(costs[house_level])
    var gem_cost := int(gems[house_level])
    if money < cost or diamonds < gem_cost:
        _say("برای ارتقای خانه به %d سکه و %d الماس نیاز داری." % [cost, gem_cost])
        return
    var old_money := money
    var old_gems := diamonds
    money -= cost
    diamonds -= gem_cost
    house_level += 1
    if not _save_game_silent():
        house_level -= 1
        money = old_money
        diamonds = old_gems
        _say("ذخیره ارتقا ناموفق بود؛ خرید لغو شد.")
    else:
        _say("خانه به سطح %d ارتقا پیدا کرد." % house_level)

func _upgrade_warehouse() -> void:
    if warehouse_level >= 5:
        _say("انبار به بیشترین ظرفیت رسیده است.")
        return
    var cost := 8000 * warehouse_level
    if money < cost:
        _say("برای ارتقای انبار به %d سکه نیاز داری." % cost)
        return
    var old_money := money
    money -= cost
    warehouse_level += 1
    if not _save_game_silent():
        money = old_money
        warehouse_level -= 1
        _say("ذخیره ارتقا ناموفق بود؛ پول برگشت.")
    else:
        _say("ظرفیت انبار به %d محصول رسید." % (warehouse_level * 100))

func _warehouse_deposit(cid: String) -> void:
    var amount := int(harvest_stock.get(cid, 0))
    amount = mini(amount, maxi(0, warehouse_level * 100 - _warehouse_total()))
    if amount <= 0:
        _say("محصولی برای ذخیره نداری یا انبار پر است.")
        return
    var old_batches: Array = (warehouse_batches.get(cid, []) as Array).duplicate(true)
    harvest_stock[cid] = int(harvest_stock[cid]) - amount
    warehouse_stock[cid] = int(warehouse_stock.get(cid, 0)) + amount
    (warehouse_batches[cid] as Array).append({"amount":amount,"stored_day":day,"expiry_day":day + _warehouse_shelf_life(cid),"warned_7":false,"warned_3":false,"warned_1":false})
    harvest = maxi(0, harvest - amount)
    if not _save_game_silent():
        harvest_stock[cid] = int(harvest_stock[cid]) + amount
        warehouse_stock[cid] = int(warehouse_stock[cid]) - amount
        warehouse_batches[cid] = old_batches
        harvest += amount
        _say("ذخیره‌سازی ناموفق بود؛ موجودی برگشت.")
    else:
        _say("%d محصول در انبار ذخیره شد." % amount)

func _warehouse_withdraw(cid: String) -> void:
    var amount := int(warehouse_stock.get(cid, 0))
    if amount <= 0:
        _say("از این محصول در انبار موجود نیست.")
        return
    var old_batches: Array = (warehouse_batches.get(cid, []) as Array).duplicate(true)
    warehouse_stock[cid] = 0
    warehouse_batches[cid] = []
    harvest_stock[cid] = int(harvest_stock.get(cid, 0)) + amount
    harvest += amount
    if not _save_game_silent():
        warehouse_stock[cid] = amount
        warehouse_batches[cid] = old_batches
        harvest_stock[cid] = int(harvest_stock[cid]) - amount
        harvest = maxi(0, harvest - amount)
        _say("برداشت از انبار ذخیره نشد؛ موجودی برگشت.")
    else:
        _say("%d محصول از انبار خارج شد." % amount)

func _sleep_until_morning() -> void:
    if not house_inside or sleeping:
        return
    sleeping = true
    sleep_timer = 0.0
    house_tv_on = false
    _say("شب بخیر... شخصیتت در حال استراحت است.")

func _finish_sleep() -> void:
    if not sleeping:
        return
    sleeping = false
    sleep_timer = 0.0
    var old_season := _season_index()
    day += 1
    completed_days += 1
    clock = 8.0
    daily_earned = 0
    daily_reward_claimed = false
    daily_goal = 3000 + (day - 1) * 500
    market_price = clampi(CROP_SELL_PRICE + int(sin(float(day) * 1.7) * 35.0) + (day % 4) * 8, 75, 190)
    _set_daily_weather()
    if day > 1 and (day - 1) % 7 == 0:
        diamonds += 1
    if _season_index() != old_season:
        _on_season_changed()
    if not animals_petted_today:
        animal_happiness = maxi(20, animal_happiness - 8)
    animals_petted_today = false
    _advance_crop_health()
    _advance_warehouse_spoilage()
    _produce_animal_goods()
    house_inside = false
    house_tv_on = false
    house_fade = 1.0
    _save_game_silent()
    _say("صبح بخیر! ساعت ۸:۰۰ است؛ روز %d آغاز شد." % day)

func _draw_house_interior() -> void:
    var view := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, view), Color("#5b4938"), true)
    draw_rect(Rect2(72, 48, view.x - 144, view.y - 96), Color("#d6b98b"), true)
    for x in range(110, int(view.x) - 110, 48):
        draw_line(Vector2(x, 66), Vector2(x, view.y - 66), Color("#b38e63", 0.65), 2.0)
    draw_rect(Rect2(150, 170, 285, 150), Color("#6d4a36"), true)
    draw_rect(Rect2(165, 185, 255, 120), Color("#e6d5b6"), true)
    draw_rect(Rect2(180, 195, 115, 24), Color("#c8d6d3"), true)
    draw_rect(Rect2(640, 155, 210, 135), Color("#5b3d2c"), true)
    draw_rect(Rect2(650, 165, 190, 115), Color("#202b2b"), true)
    if house_tv_on:
        draw_rect(Rect2(660, 175, 170, 95), Color("#8dc6c3"), true)
        for i in range(8):
            var yy := 180.0 + float(i) * 11.0
            draw_line(Vector2(665, yy), Vector2(825, yy + sin(anim_time * 3.0 + float(i)) * 3.0), Color("#e9f2d8", 0.55), 2.0)
    if house_level >= 2:
        draw_rect(Rect2(900, 140, 210, 170), Color("#806044"), true)
        draw_rect(Rect2(920, 160, 170, 130), Color("#d6c09a"), true)
        _text_left("آشپزخانه", Vector2(950, 190), 17, Color("#684b32"), 150)
    if house_level >= 3:
        draw_rect(Rect2(900, 350, 210, 140), Color("#6b513d"), true)
        draw_rect(Rect2(920, 370, 170, 100), Color("#c5a77d"), true)
        _text_left("اتاق اضافه", Vector2(950, 405), 16, Color("#684b32"), 150)
    _text_left("خانه آبادی • سطح %d" % house_level, Vector2(105, 105), 25, Color("#fff0c8"), 420)
    if sleeping:
        draw_ellipse_safe(Vector2(245, 242), Vector2(38, 13), Color("#263d4b"))
        draw_circle(Vector2(282, 236), 13, Color("#d5a276"))
        draw_rect(Rect2(264, 242, 14, 5), Color("#d5a276"), true)
        var z_phase := fposmod(sleep_timer * 1.6, 1.0)
        _text_left("Z", Vector2(305 + z_phase * 18.0, 205 - z_phase * 22.0), 22, Color("#f4e3b2"))
        _text_left("z", Vector2(330 + z_phase * 15.0, 190 - z_phase * 18.0), 16, Color("#f4e3b2"))
        _text_left("در حال خواب...", Vector2(210, 355), 18, Color("#684b32"), 250)
        var sleep_darkness := clampf((sleep_timer - 0.75) / 1.05, 0.0, 0.78)
        draw_rect(Rect2(Vector2.ZERO, view), Color(0.015, 0.025, 0.02, sleep_darkness), true)
    else:
        _hud_button(house_exit_rect, "خروج", Color("#68483a"))
        _hud_button(house_tv_rect, "خاموش کردن تلویزیون" if house_tv_on else "روشن کردن تلویزیون", Color("#405b70"))
        _hud_button(house_sleep_rect, "خوابیدن", Color("#526c43"))


func _queue_achievement_toast(title: String) -> void:
    achievement_toast_queue.append(title)
    if achievement_toast_time <= 0.0:
        _show_next_achievement_toast()

func _show_next_achievement_toast() -> void:
    if achievement_toast_queue.is_empty():
        return
    achievement_toast_title = achievement_toast_queue.pop_front()
    achievement_toast_time = 3.2


func _setup_engine_audio() -> void:
    var generator := AudioStreamGenerator.new()
    generator.mix_rate = ENGINE_AUDIO_RATE
    generator.buffer_length = 0.18
    engine_audio_player = AudioStreamPlayer.new()
    engine_audio_player.stream = generator
    engine_audio_player.volume_db = -10.0
    add_child(engine_audio_player)
    engine_audio_player.play()
    engine_audio_playback = engine_audio_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _update_engine_audio() -> void:
    if engine_audio_player == null:
        return
    if engine_audio_playback == null:
        engine_audio_playback = engine_audio_player.get_stream_playback() as AudioStreamGeneratorPlayback
    if engine_audio_playback == null:
        return
    var frames_available := engine_audio_playback.get_frames_available()
    var frequency := 48.0 + absf(truck_speed) * 22.0
    var volume := 0.0
    if in_vehicle and fuel > 0.0:
        volume = 0.035 + minf(absf(truck_speed) * 0.018, 0.075)
    while frames_available > 0:
        engine_audio_phase = fposmod(engine_audio_phase + TAU * frequency / ENGINE_AUDIO_RATE, TAU)
        var motor_wave := sin(engine_audio_phase) * 0.72 + sin(engine_audio_phase * 2.0) * 0.20 + sin(engine_audio_phase * 3.0) * 0.08
        var sample := motor_wave * volume
        engine_audio_playback.push_frame(Vector2(sample, sample))
        frames_available -= 1

func _update_village_npcs(delta: float) -> void:
    for npc_index in range(village_npcs.size()):
        var npc: Dictionary = village_npcs[npc_index]
        var npc_season := int(npc.get("season", -1))
        if npc_season >= 0 and npc_season != _season_index():
            continue
        var schedule_target := Vector2(11.0, -10.0) if clock < 10.0 else (Vector2(1.0, 1.0) if clock < 15.0 else Vector2(-4.0, -2.0))
        var offset := Vector2(float(npc_index) * 0.8, float(npc_index) * 0.45)
        var current_position: Vector2 = npc["position"]
        npc["target"] = schedule_target + offset
        npc["position"] = current_position.move_toward(schedule_target + offset, delta * 0.55)
        npc["phase"] = float(npc.get("phase", 0.0)) + delta

func _draw_extra_villagers() -> void:
    for npc in village_npcs:
        var npc_season := int(npc.get("season", -1))
        if npc_season >= 0 and npc_season != _season_index():
            continue
        var npc_position: Vector2 = npc["position"]
        var p := _world_point(npc_position)
        var phase := float(npc.get("phase", 0.0))
        var bob := sin(anim_time * 3.0 + phase) * 1.5
        var clothing: Color = npc["color"]
        draw_ellipse_safe(p + Vector2(0, 18), Vector2(13, 6), Color(0, 0, 0, 0.22))
        draw_rect(Rect2(p + Vector2(-7, -3 + bob), Vector2(14, 19)), clothing, true)
        draw_rect(Rect2(p + Vector2(-5, 0 + bob), Vector2(10, 12)), clothing.lightened(0.16), true)
        draw_circle(p + Vector2(0, -11 + bob), 7.0, Color("#d6a078"))
        draw_rect(Rect2(p + Vector2(-7, -19 + bob), Vector2(14, 4)), Color("#473b32"), true)
        draw_line(p + Vector2(-4, 15 + bob), p + Vector2(-5, 22 + bob), Color("#463b31"), 3.0)
        draw_line(p + Vector2(4, 15 + bob), p + Vector2(5, 22 + bob), Color("#463b31"), 3.0)
