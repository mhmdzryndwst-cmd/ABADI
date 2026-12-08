extends SceneTree

func _initialize() -> void:
    var watchdog := create_timer(60.0)
    watchdog.timeout.connect(func():
        push_error("ABADI TEST FAILED: smoke test watchdog expired")
        quit(1)
    )
    call_deferred("_run_tests")

func _run_tests() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    if not _expect(packed != null, "Main scene must load"): return
    var game := packed.instantiate()
    get_root().add_child(game)
    await process_frame

    game.set("intro_active", false)
    game.set("screen_state", 1)
    if not _expect(int(game.call("_safe_vehicle_index", 999)) == 4, "Out-of-range saved vehicle index must be clamped before vehicle access"): return
    if not _expect(game.call("_safe_loaded_dictionary", "broken", {"wheat":3}) == {"wheat":3}, "Malformed saved dictionaries should fall back safely"): return
    if not _expect((game.call("_safe_loaded_array", "broken") as Array).is_empty(), "Malformed saved arrays should fall back to an empty array"): return
    var sanitized_stock: Dictionary = game.call("_safe_crop_stock", {"wheat":"broken","corn":4,"unknown_crop":99}, {"wheat":2,"corn":0,"pumpkin":0,"turnip":0})
    if not _expect(int(sanitized_stock["wheat"]) == 2 and int(sanitized_stock["corn"]) == 4 and not sanitized_stock.has("unknown_crop"), "Malformed saved crop counts should use safe defaults and ignore unknown identifiers"): return
    if not _expect(int(game.call("_typed_crop_stock_total", {"wheat":2,"corn":3,"pumpkin":0,"turnip":1})) == 6, "Typed crop inventory total should include all known crops"): return
    if not _expect(int(game.call("_typed_crop_stock_total", {"wheat":-1,"corn":9})) == -1, "Negative typed crop inventory must be rejected"): return
    if not _expect(int(game.call("_typed_crop_stock_total", {"wheat":8,"unknown_crop":1})) == -1, "Unknown crop identifiers must be rejected"): return
    game.set("settings_ui_scale", 0.9)
    if not _expect(int(game.call("_ui_font_size", 20)) == 18, "Small UI scale should reduce text size consistently"): return
    game.set("settings_ui_scale", 1.2)
    if not _expect(int(game.call("_ui_font_size", 20)) == 24, "Large UI scale should enlarge all shared UI text"): return
    game.set("settings_ui_scale", 1.0)
    game.call("_cycle_ui_scale")
    if not _expect(is_equal_approx(float(game.get("settings_ui_scale")), 1.1), "UI scale control should cycle from 100% to 110%"): return

    game.call("_handle_game_pointer", Vector2(345, 663))
    if not _expect(int(game.get("active_panel")) == 1, "Backpack button should open inventory"): return
    game.set("selected_crop", 1)
    game.call("_handle_panel_input", Vector2(400, 292))
    if not _expect(int(game.get("selected_crop")) == 0, "Tapping a seed slot should select wheat"): return
    if not _expect(int(game.get("active_panel")) == 0, "Selecting a seed should close the backpack"): return
    if not _expect(str(game.get("selected_tool")) == "plant", "Selecting a seed should ready direct planting"): return

    game.set("in_vehicle", false)
    game.set("player_pos", Vector2(0, 8))
    game.call("_handle_game_pointer", Vector2(1170, 658))
    if not _expect(int(game.get("active_panel")) == 0, "Shop must not open from the distant village button position"): return
    game.set("in_vehicle", false)
    game.set("player_pos", Vector2(11, -10))
    game.call("_handle_game_pointer", Vector2(1170, 658))
    if not _expect(int(game.get("active_panel")) == 2, "Approaching the shop and using the action button should open it"): return
    if not _expect(game.get("item_icons") != null, "Illustrated item icon atlas should load"): return
    var initial_wheat := int((game.get("seed_stock") as Dictionary).get("wheat", 0))
    game.call("_handle_panel_input", Vector2(400, 270))
    if not _expect(int((game.get("seed_stock") as Dictionary).get("wheat", 0)) == initial_wheat + 10, "Tapping the wheat card should buy ten wheat seeds"): return
    if not _expect(int(game.get("money")) == 1080, "Wheat seed purchase should charge the displayed price"): return
    var seed_purchase_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(seed_purchase_file != null, "Shop purchase should create a save file"): return
    var seed_purchase_save = JSON.parse_string(seed_purchase_file.get_as_text())
    seed_purchase_file.close()
    if not _expect(int(seed_purchase_save["seed_stock"]["wheat"]) == initial_wheat + 10 and int(seed_purchase_save["money"]) == 1080, "Purchased seeds and payment should persist together"): return

    game.call("_handle_panel_input", Vector2(625, 568))
    if not _expect(bool(game.get("shop_services_view")), "Shop services tab should open"): return
    game.call("_handle_panel_input", Vector2(921, 164))
    if not _expect(int(game.get("active_panel")) == 0, "Close button should dismiss the panel"): return

    # Test the dialogue action directly. Pointer hit-testing is covered by
    # separate input/UI checks and should not make this dialogue test flaky.
    game.set("villager_pos", Vector2(3.0, 3.0))
    game.set("player_pos", game.get("villager_pos"))
    # Avoid testing disk persistence here; save behavior has its own tests.
    game.set("villager_last_chat_day", game.get("day"))
    game.call("_talk_to_villager")
    if not _expect(str(game.get("message")).begins_with("حاج رضا"), "NPC dialogue should start"): return

    game.set("active_panel", 3)
    game.call("_handle_panel_input", Vector2(760, 557))
    if not _expect(bool(game.get("show_help")), "Journal help tab should open help content"): return

    game.set("chickens", 1)
    game.set("cows", 1)
    game.set("animal_happiness", 40)
    game.set("animals_petted_today", false)
    game.call("_care_for_animals")
    if not _expect(int(game.get("animal_happiness")) == 55, "Daily animal care should raise happiness by 15"): return
    if not _expect(bool(game.get("animals_petted_today")), "Animal care should be limited to once per day"): return
    game.call("_care_for_animals")
    if not _expect(int(game.get("animal_happiness")) == 55, "Repeated care on the same day must not stack"): return
    game.set("chickens", 1)
    game.set("cows", 1)
    var one_ration: Dictionary = game.call("_allocate_animal_feed", 1)
    if not _expect(int(one_ration["chickens"]) + int(one_ration["cows"]) == 1, "One ration should feed exactly one animal rather than being wasted by rounding"): return
    game.set("chickens", 1)
    game.set("cows", 2)
    var two_rations: Dictionary = game.call("_allocate_animal_feed", 2)
    if not _expect(int(two_rations["chickens"]) + int(two_rations["cows"]) == 2, "Partial feed allocation should preserve every available ration"): return
    if not _expect(int(two_rations["chickens"]) == 1 and int(two_rations["cows"]) == 1, "Partial rations should be distributed proportionally across animal types"): return

    game.set("day", 1)
    if not _expect(int(game.call("_season_index")) == 0, "Day 1 should be spring"): return
    if not _expect(str(game.call("_season_name")) == "بهار", "Spring label should be Persian"): return
    if not _expect(is_equal_approx(float(game.call("_season_growth_multiplier")), 1.20), "Spring growth multiplier should be 1.20"): return
    game.set("day", 8)
    if not _expect(int(game.call("_season_index")) == 1, "Day 8 should be summer"): return
    game.set("day", 15)
    if not _expect(int(game.call("_season_index")) == 2, "Day 15 should be autumn"): return
    game.set("day", 22)
    if not _expect(int(game.call("_season_index")) == 3, "Day 22 should be winter"): return
    if not _expect(is_equal_approx(float(game.call("_season_growth_multiplier")), 0.55), "Winter growth should slow without a greenhouse"): return
    game.set("day", 29)
    if not _expect(int(game.call("_season_year")) == 2, "Day 29 should start year two"): return
    if not _expect(int(game.call("_season_index")) == 0, "Day 29 should return to spring"): return
    game.set("day", 1)
    game.set("market_price", 100)
    game.call("_on_season_changed")
    if not _expect(int(game.get("market_price")) == 112, "Spring transition should apply its market adjustment"): return

    game.set("day", 1)
    if not _expect(is_equal_approx(float(game.call("_crop_season_factor", "wheat")), 1.0), "Wheat should grow normally in spring"): return
    if not _expect(is_equal_approx(float(game.call("_crop_season_factor", "turnip")), 1.0), "Turnip should grow normally in spring"): return
    game.set("day", 8)
    if not _expect(is_equal_approx(float(game.call("_crop_season_factor", "wheat")), 0.35), "Out-of-season wheat should grow slowly"): return
    if not _expect(is_equal_approx(float(game.call("_crop_season_factor", "corn")), 1.0), "Corn should grow normally in summer"): return
    game.set("selected_crop", 0)
    game.call("_cycle_crop_selection")
    if not _expect(int(game.get("selected_crop")) == 1, "Crop selector should cycle to corn"): return
    game.set("selected_crop", 0)
    game.set("day", 1)
    var farm_cells: Array = game.get("crop_cells")
    var first_plot: Vector2i = farm_cells[0]
    var plot_screen_position: Vector2 = game.call("_world_point", Vector2(first_plot))
    game.call("_use_tool_at", plot_screen_position)
    var planted_stages: Array = game.get("crop_stage")
    var planted_kinds: Array = game.get("crop_kind")
    if not _expect(int(planted_stages[0]) == 1, "Selected crop seed should plant on an empty field"): return
    if not _expect(str(planted_kinds[0]) == "wheat", "The planted plot should remember its crop type"): return
    game.set("selected_tool", "fertilize")
    game.set("fertilizer", 1)
    game.call("_apply_tool", 0)
    var fertilized: Array = game.get("crop_fertilized")
    if not _expect(bool(fertilized[0]), "Fertilizer should be applied to a growing crop"): return
    if not _expect(int(game.get("fertilizer")) == 0, "Applying fertilizer should consume one unit"): return
    var fertilizer_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(fertilizer_save_file != null, "Fertilizer use should save immediately"): return
    var fertilizer_save = JSON.parse_string(fertilizer_save_file.get_as_text())
    fertilizer_save_file.close()
    if not _expect(int(fertilizer_save.get("fertilizer", -1)) == 0 and bool(fertilizer_save["crop_records"][0]["fertilized"]), "Fertilizer use and plot state must persist together"): return
    var pests: Array = game.get("crop_pest")
    var diseases: Array = game.get("crop_disease")
    var soils: Array = game.get("soil_quality")
    pests[0] = 2
    diseases[0] = 1
    game.set("crop_pest", pests)
    game.set("crop_disease", diseases)
    game.set("pesticide", 1)
    game.set("selected_tool", "spray")
    game.call("_apply_tool", 0)
    if not _expect(int(game.get("pesticide")) == 0, "Spraying should consume one pesticide"): return
    if not _expect(int((game.get("crop_pest") as Array)[0]) == 0, "Spraying should reduce pest pressure"): return
    if not _expect(int((game.get("crop_disease") as Array)[0]) == 0, "Spraying should reduce disease pressure"): return
    game.set("compost", 1)
    game.set("selected_tool", "compost")
    game.call("_apply_tool", 0)
    if not _expect(int(game.get("compost")) == 0, "Compost should be consumed"): return
    if not _expect(int((game.get("soil_quality") as Array)[0]) == 92, "Compost should improve soil quality"): return

    game.set("selected_tool", "water")
    game.call("_apply_tool", 0)
    if not _expect(bool((game.get("watered") as Array)[0]), "Watering should mark the crop as watered"): return
    var water_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(water_save_file != null, "Watering should save immediately"): return
    var water_save = JSON.parse_string(water_save_file.get_as_text())
    water_save_file.close()
    if not _expect(bool(water_save["crop_records"][0]["watered"]), "Watering state must persist immediately"): return
    if not _expect((game.get("farm_effects") as Array).size() > 0, "Watering should spawn a visible farm effect"): return
    var stages: Array = game.get("crop_stage")
    stages[0] = 3
    game.set("crop_stage", stages)
    game.set("selected_tool", "harvest")
    game.call("_apply_tool", 0)
    if not _expect(int((game.get("crop_stage") as Array)[0]) == 0, "Harvesting should clear the mature plot"): return
    if not _expect(int((game.get("harvest_stock") as Dictionary)["wheat"]) == 5, "Fertilizer and compost quality improvements should increase the wheat harvest yield"): return
    var harvest_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(harvest_save_file != null, "Harvest should save immediately"): return
    var harvest_save = JSON.parse_string(harvest_save_file.get_as_text())
    harvest_save_file.close()
    if not _expect(int(harvest_save["harvest_stock"]["wheat"]) == 5 and int(harvest_save["crop_records"][0]["stage"]) == 0, "Harvested yield and cleared plot must persist in the same transaction"): return
    if not _expect((game.get("farm_effects") as Array).size() >= 2, "Harvesting should spawn a harvest burst"): return
    var farm_status: Dictionary = game.call("_farm_status")
    if not _expect(int(farm_status["ready"]) == 0, "Harvested plot should no longer count as ready"): return
    if not _expect(int(farm_status["growing"]) == 0, "Harvested plot should no longer count as growing"): return
    if not _expect(int(farm_status["poor_soil"]) == 0, "Healthy soil should not be flagged as poor"): return
    var vehicle_names: Array = []
    for vehicle in game.get("vehicles"):
        vehicle_names.append(str(vehicle["name"]))
    if not _expect(vehicle_names.size() == 5, "All five pickup families should remain available"): return
    if not _expect(vehicle_names.has("نیسان زامیاد") and vehicle_names.has("تویوتا هایلوکس"), "Named utility vehicles should remain distinct"): return
    var vehicle_profiles: Array[Dictionary] = game.get("vehicles")
    if not _expect(int(vehicle_profiles[0]["capacity"]) == 18 and int(vehicle_profiles[2]["capacity"]) == 42 and int(vehicle_profiles[4]["capacity"]) == 55, "Pickup families must retain their distinct payload capacities"): return
    if not _expect(float(vehicle_profiles[3]["speed"]) > float(vehicle_profiles[0]["speed"]), "Hilux should retain a higher base speed than the classic Pikan pickup"): return

    # Building, animal and land purchases must persist their payment and unlock together.
    game.set("money", 50000)
    (game.get("buildings_owned") as Array).clear()
    game.call("_buy_building")
    var building_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    var building_save = JSON.parse_string(building_file.get_as_text())
    building_file.close()
    if not _expect((building_save["buildings_owned"] as Array).has("greenhouse") and int(building_save["money"]) == 38000, "Greenhouse purchase and payment should persist together"): return

    game.set("player_pos", Vector2(-5, -4))
    game.set("money", 5000)
    game.set("chickens", 0)
    game.call("_buy_animal")
    var animal_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    var animal_save = JSON.parse_string(animal_file.get_as_text())
    animal_file.close()
    if not _expect(int(animal_save["chickens"]) == 1 and int(animal_save["money"]) == 4750, "Chicken purchase and payment should persist together"): return

    game.set("land_level", 0)
    game.set("money", 10000)
    game.call("_buy_land")
    var land_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    var land_save = JSON.parse_string(land_file.get_as_text())
    land_file.close()
    if not _expect(int(land_save["land_level"]) == 1 and int(land_save["money"]) == 5000, "Land expansion and payment should persist together"): return
    if not _expect((game.get("crop_cells") as Array).size() == 24, "First land expansion should unlock the larger field grid"): return

    game.set("chickens", 2)
    game.set("cows", 1)
    game.set("feed", 3)
    game.set("eggs", 0)
    game.set("milk", 0)
    game.set("animal_happiness", 55)
    if not _expect(bool(game.call("_produce_animal_goods")), "Animal production should complete when the save succeeds"): return
    if not _expect(int(game.get("feed")) == 0 and int(game.get("eggs")) == 2 and int(game.get("milk")) == 1, "Fed animals should consume feed and produce their matching goods"): return
    var production_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    var production_save = JSON.parse_string(production_file.get_as_text())
    production_file.close()
    if not _expect(int(production_save["feed"]) == 0 and int(production_save["eggs"]) == 2 and int(production_save["milk"]) == 1, "Animal production and feed use should persist together"): return

    game.set("animals_petted_today", false)
    game.set("animal_happiness", 55)
    game.call("_care_for_animals")
    var care_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    var care_save = JSON.parse_string(care_file.get_as_text())
    care_file.close()
    if not _expect(int(care_save["animal_happiness"]) == 70 and bool(care_save["animals_petted_today"]), "Animal care and daily limit should persist together"): return

    # Collecting eggs and milk must atomically move stock into vehicle cargo and save mission progress.
    game.set("eggs", 2)
    game.set("milk", 1)
    game.set("carried_eggs", 0)
    game.set("carried_milk", 0)
    game.set("cargo", 0)
    game.set("in_vehicle", true)
    game.set("vehicle_index", 0)
    game.set("mission_index", 2)
    game.set("mission_progress", 0)
    game.call("_collect_eggs")
    if not _expect(int(game.get("eggs")) == 0 and int(game.get("carried_eggs")) == 2, "Egg collection must move eggs from farm stock into vehicle cargo"): return
    game.call("_collect_milk")
    if not _expect(int(game.get("milk")) == 0 and int(game.get("carried_milk")) == 1, "Milk collection must move milk from farm stock into vehicle cargo"): return
    if not _expect(int(game.get("mission_progress")) == 3 and int(game.get("mission_index")) == 2, "Animal collection must advance the animal mission without skipping its target"): return
    var collection_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(collection_file != null, "Animal collection should immediately create a save"): return
    var collection_save = JSON.parse_string(collection_file.get_as_text())
    collection_file.close()
    if not _expect(int(collection_save.get("eggs", -1)) == 0 and int(collection_save.get("carried_eggs", -1)) == 2 and int(collection_save.get("milk", -1)) == 0 and int(collection_save.get("carried_milk", -1)) == 1, "Collected animal products and their source stock must persist together"): return
    if not _expect(int(collection_save.get("mission_progress", -1)) == 3 and int(collection_save.get("mission_index", -1)) == 2, "Animal mission progress must persist with collected goods"): return

    # Vehicle purchases, switching, refueling, repairs and upgrades must persist atomically.
    game.set("money", 1000000)
    game.set("owned_vehicles", [0])
    game.set("vehicle_index", 0)
    game.set("fuel", 50.0)
    game.set("vehicle_damage", 20.0)
    var next_vehicle_price := int(vehicle_profiles[1]["price"])
    game.call("_buy_next_vehicle")
    var purchased_vehicles: Array = game.get("owned_vehicles")
    if not _expect(purchased_vehicles.has(1) and int(game.get("vehicle_index")) == 1, "Buying a pickup should add ownership and select the new vehicle"): return
    if not _expect(int(game.get("money")) == 1000000-next_vehicle_price and is_equal_approx(float(game.get("vehicle_damage")), 0.0), "Vehicle purchase should charge once and initialize the purchased vehicle"): return
    var purchase_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(purchase_file != null, "Vehicle purchase should write a save file"): return
    var purchase_save = JSON.parse_string(purchase_file.get_as_text())
    purchase_file.close()
    var saved_owned_vehicles: Array = purchase_save.get("owned_vehicles", [])
    var saved_pickup_owned := false
    for saved_vehicle in saved_owned_vehicles:
        if int(saved_vehicle) == 1:
            saved_pickup_owned = true
    if not _expect(saved_pickup_owned, "Vehicle ownership should be present in the persisted save; got: " + JSON.stringify(saved_owned_vehicles)): return

    game.set("in_vehicle", false)
    game.call("_cycle_vehicle", -1)
    if not _expect(int(game.get("vehicle_index")) == 0, "Switching owned pickups should select the previous vehicle; got: " + str(game.get("vehicle_index"))): return
    var switch_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    var switch_save = JSON.parse_string(switch_file.get_as_text())
    switch_file.close()
    if not _expect(int(switch_save["vehicle_index"]) == 0, "Selected vehicle should persist after switching"): return

    game.set("in_vehicle", true)
    game.set("truck_pos", Vector2(5, -5))
    game.set("fuel", 0.0)
    game.set("money", 1000000)
    var tank_capacity := float(game.call("_vehicle_fuel_capacity"))
    var refuel_cost := int(tank_capacity*35.0)
    game.call("_refuel")
    if not _expect(is_equal_approx(float(game.get("fuel")), tank_capacity) and int(game.get("money")) == 1000000-refuel_cost, "Refueling should fill the tank and charge the calculated cost"): return
    var refuel_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    var refuel_save = JSON.parse_string(refuel_file.get_as_text())
    refuel_file.close()
    if not _expect(is_equal_approx(float(refuel_save["fuel"]), tank_capacity) and int(refuel_save["money"]) == 1000000-refuel_cost, "Refueling result and payment should persist together"): return

    game.set("truck_pos", Vector2(8, -5))
    game.set("vehicle_damage", 20.0)
    game.set("money", 1000000)
    game.call("_repair_vehicle")
    if not _expect(is_equal_approx(float(game.get("vehicle_damage")), 0.0) and int(game.get("money")) == 998200, "Repairing should clear damage and charge the repair bill"): return
    var repair_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    var repair_save = JSON.parse_string(repair_file.get_as_text())
    repair_file.close()
    if not _expect(is_equal_approx(float(repair_save["vehicle_damage"]), 0.0) and int(repair_save["money"]) == 998200, "Repair state and payment should persist together"): return

    game.set("in_vehicle", false)
    game.set("money", 1000000)
    game.set("vehicle_engine_level", 0)
    game.set("vehicle_capacity_level", 0)
    game.set("vehicle_fuel_level", 0)
    game.call("_upgrade_vehicle")
    if not _expect(int(game.get("vehicle_engine_level")) == 1 and int(game.get("money")) == 998200, "Vehicle upgrade should apply one level and deduct its price"): return
    var upgrade_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    var upgrade_save = JSON.parse_string(upgrade_file.get_as_text())
    upgrade_file.close()
    if not _expect(int(upgrade_save["vehicle_engine_level"]) == 1 and int(upgrade_save["money"]) == 998200, "Vehicle upgrade and payment should persist together"): return
    var crop_value_wheat := int(game.call("_crop_market_value", "wheat", 2))
    var crop_value_pumpkin := int(game.call("_crop_market_value", "pumpkin", 2))
    if not _expect(crop_value_pumpkin > crop_value_wheat, "Pumpkin should retain a higher crop-specific market value than wheat"): return
    var stock: Dictionary = {"wheat":0, "corn":0, "pumpkin":5, "turnip":0}
    game.set("harvest_stock", stock)
    game.set("harvest", 5)
    game.set("in_vehicle", true)
    game.set("truck_pos", Vector2(0, 1))
    game.call("_load_cargo")
    if not _expect(int((game.get("cargo_stock") as Dictionary)["pumpkin"]) == 5, "Loading should preserve the crop type in vehicle cargo"): return
    if not _expect(int(game.get("harvest")) == 0 and int(game.get("cargo")) == 5, "Loading should move stock from farm inventory into vehicle capacity"): return
    var load_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(load_save_file != null, "Cargo loading should save immediately"): return
    var load_save_data = JSON.parse_string(load_save_file.get_as_text())
    load_save_file.close()
    if not _expect(typeof(load_save_data) == TYPE_DICTIONARY and int(load_save_data.get("harvest", -1)) == 0 and int(load_save_data.get("cargo", -1)) == 5 and int(load_save_data["cargo_stock"].get("pumpkin", -1)) == 5 and int(load_save_data["harvest_stock"].get("pumpkin", -1)) == 0, "Farm stock deduction and typed vehicle cargo must persist in one transaction"): return
    var inventory: Array = game.call("_inventory_items")
    var pumpkin_slot := false
    for item in inventory:
        if str(item["id"]) == "pumpkin" and str(item["kind"]) == "crop" and int(item["count"]) == 0:
            pumpkin_slot = true
    if not _expect(pumpkin_slot, "Backpack should show a separate slot for each harvested crop"): return

    # Crop orders must consume both aggregate cargo and the matching per-crop inventory.
    game.set("in_vehicle", true)
    game.set("truck_pos", Vector2(7, -3))
    game.set("order_index", 0)
    game.set("order_progress", 0)
    game.set("cargo", 7)
    game.set("cargo_stock", {"wheat":3, "corn":4, "pumpkin":0, "turnip":0})
    game.call("_deliver_order")
    var remaining_cargo_stock: Dictionary = game.get("cargo_stock")
    var remaining_typed_cargo := 0
    for crop_id in remaining_cargo_stock:
        remaining_typed_cargo += int(remaining_cargo_stock[crop_id])
    if not _expect(int(game.get("cargo")) == 0 and remaining_typed_cargo == 0, "Crop order delivery must consume typed cargo stock as well as aggregate cargo"): return
    if not _expect(int(game.get("order_progress")) == 7, "Partial crop order delivery should preserve order progress"): return

    # Deliver only the remaining six units of an order while retaining surplus cargo.
    game.set("order_index", 0)
    game.set("order_progress", 6)
    game.set("cargo", 18)
    game.set("cargo_stock", {"wheat":8, "corn":10, "pumpkin":0, "turnip":0})
    game.call("_deliver_order")
    var surplus_stock: Dictionary = game.get("cargo_stock")
    var surplus_total := 0
    for crop_id in surplus_stock:
        surplus_total += int(surplus_stock[crop_id])
    if not _expect(int(game.get("order_index")) == 1, "Completing an order should advance to the next order"): return
    if not _expect(int(game.get("cargo")) == 12 and surplus_total == 12, "Order delivery must preserve cargo beyond the order requirement"): return
    if not _expect(int(surplus_stock["wheat"]) == 2 and int(surplus_stock["corn"]) == 10, "Order delivery should deduct crops in a deterministic catalog order"): return

    # An inconsistent cargo manifest must be rejected without mutating any stock.
    game.set("order_index", 0)
    game.set("order_progress", 0)
    game.set("cargo", 12)
    game.set("cargo_stock", {"wheat":5, "corn":0, "pumpkin":0, "turnip":0})
    game.call("_deliver_order")
    var invalid_stock: Dictionary = game.get("cargo_stock")
    if not _expect(int(game.get("cargo")) == 12 and int(invalid_stock["wheat"]) == 5, "Invalid cargo manifests must be rejected atomically without losing stock"): return

    # Negative or unknown crop entries must not be hidden by a clamped sum.
    game.set("cargo", 8)
    game.set("cargo_stock", {"wheat":-1, "corn":9, "pumpkin":0, "turnip":0})
    game.set("order_progress", 0)
    game.call("_deliver_order")
    var negative_manifest: Dictionary = game.get("cargo_stock")
    if not _expect(int(game.get("cargo")) == 8 and int(negative_manifest["wheat"]) == -1 and int(negative_manifest["corn"]) == 9 and int(game.get("order_progress")) == 0, "Negative crop manifest must be rejected without losing or delivering stock"): return

    # Dairy orders support partial and final deliveries without touching crop cargo.
    game.set("order_index", 1)
    game.set("order_progress", 0)
    game.set("cargo", 0)
    game.set("cargo_stock", {"wheat":0, "corn":0, "pumpkin":0, "turnip":0})
    game.set("carried_milk", 3)
    game.set("carried_eggs", 0)
    game.call("_deliver_order")
    if not _expect(int(game.get("order_index")) == 1 and int(game.get("order_progress")) == 3 and int(game.get("carried_milk")) == 0, "Partial milk delivery should advance progress and consume only delivered milk"): return
    var partial_order_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(partial_order_file != null, "Partial order delivery should persist immediately"): return
    var partial_order_save = JSON.parse_string(partial_order_file.get_as_text())
    partial_order_file.close()
    if not _expect(typeof(partial_order_save) == TYPE_DICTIONARY and int(partial_order_save.get("order_progress", -1)) == 3 and int(partial_order_save.get("carried_milk", -1)) == 0, "Order progress and consumed milk must be saved together"): return
    game.set("carried_milk", 5)
    game.call("_deliver_order")
    if not _expect(int(game.get("order_index")) == 2 and int(game.get("order_progress")) == 0 and int(game.get("carried_milk")) == 0, "Completing the milk order should advance to the egg order"): return

    # Crop delivery with excess cargo must consume only the requested amount.
    game.set("order_index", 0)
    game.set("order_progress", 0)
    game.set("cargo", 15)
    game.set("cargo_stock", {"wheat":10, "corn":5, "pumpkin":0, "turnip":0})
    game.call("_deliver_order")
    var crop_delivery_stock: Dictionary = game.get("cargo_stock")
    if not _expect(int(game.get("cargo")) == 3 and int(crop_delivery_stock["wheat"]) == 0 and int(crop_delivery_stock["corn"]) == 3, "Crop delivery should consume the 12 units requested by the current order and preserve the remaining typed cargo"): return

    # Egg orders use their own carried stock and retain partial progress.
    game.set("order_index", 2)
    game.set("order_progress", 0)
    game.set("carried_eggs", 4)
    game.call("_deliver_order")
    if not _expect(int(game.get("order_index")) == 2 and int(game.get("order_progress")) == 4 and int(game.get("carried_eggs")) == 0, "Partial egg delivery should update only egg order progress"): return
    game.set("carried_eggs", 6)
    game.call("_deliver_order")
    if not _expect(int(game.get("order_index")) == 3 and int(game.get("order_progress")) == 0 and int(game.get("carried_eggs")) == 0, "Completing the egg order should advance to the next crop order"): return

    # Mission progress ignores unrelated and non-positive events, and pays only
    # after the target is reached. The completed state is persisted immediately.
    game.set("mission_index", 0)
    game.set("mission_progress", 0)
    game.set("money", 200)
    game.set("reputation", 10)
    game.call("_advance_mission", "sales", 50)
    if not _expect(int(game.get("mission_progress")) == 0 and int(game.get("money")) == 200, "Unrelated events must not advance or reward the active mission"): return
    game.call("_advance_mission", "harvest", -4)
    if not _expect(int(game.get("mission_progress")) == 0, "Negative mission progress must be ignored"): return
    game.call("_advance_mission", "harvest", 0)
    if not _expect(int(game.get("mission_progress")) == 0, "Zero mission progress must be ignored"): return
    game.call("_advance_mission", "harvest", 11)
    if not _expect(int(game.get("mission_progress")) == 11 and int(game.get("mission_index")) == 0, "Mission should retain partial progress until its target is met"): return
    if not _expect(int(game.get("money")) == 200, "Mission reward must not be paid before completion"): return
    game.call("_advance_mission", "harvest", 1)
    if not _expect(int(game.get("mission_index")) == 1 and int(game.get("mission_progress")) == 0, "Completing a mission should advance exactly one mission"): return
    if not _expect(int(game.get("money")) == 1100 and int(game.get("reputation")) == 15, "Mission completion should grant its reward and reputation exactly once"): return
    var mission_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(mission_save_file != null, "Mission completion should save progress immediately"): return
    var mission_save_data = JSON.parse_string(mission_save_file.get_as_text())
    mission_save_file.close()
    if not _expect(typeof(mission_save_data) == TYPE_DICTIONARY and int(mission_save_data.get("mission_index", -1)) == 1 and int(mission_save_data.get("money", -1)) == 1100, "Saved mission index and reward must be committed together"): return
    game.call("_advance_mission", "harvest", 12)
    if not _expect(int(game.get("mission_index")) == 1 and int(game.get("money")) == 1100, "A repeated event must not pay the previous mission again"): return

    # Haji Reza's relationship grows once per in-game day and is saved.
    game.set("day", 6)
    game.set("villager_friendship", 0)
    game.set("villager_last_chat_day", -1)
    game.call("_talk_to_villager")
    if not _expect(int(game.get("villager_friendship")) == 1 and int(game.get("villager_last_chat_day")) == 6, "First daily conversation should increase friendship once"): return
    game.call("_talk_to_villager")
    if not _expect(int(game.get("villager_friendship")) == 1, "Repeated conversations on the same day must not farm friendship"): return
    game.call("_save_game")
    var villager_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(villager_save_file != null, "Villager relationship should persist immediately"): return
    var villager_save_data = JSON.parse_string(villager_save_file.get_as_text())
    villager_save_file.close()
    if not _expect(typeof(villager_save_data) == TYPE_DICTIONARY and int(villager_save_data.get("villager_friendship", -1)) == 1 and int(villager_save_data.get("villager_last_chat_day", -1)) == 6, "Villager relationship and daily chat lock must be saved together"): return

    # Daily rewards are claimable once and cannot be farmed by repeated taps.
    game.set("daily_goal", 3000)
    game.set("daily_earned", 3000)
    game.set("daily_reward_claimed", false)
    game.set("money", 100)
    game.set("reputation", 0)
    game.call("_claim_daily_reward")
    if not _expect(int(game.get("money")) == 800 and int(game.get("reputation")) == 3 and bool(game.get("daily_reward_claimed")), "Daily reward should grant its exact money and reputation once"): return
    var daily_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(daily_save_file != null, "Daily reward should persist immediately"): return
    var daily_save_data = JSON.parse_string(daily_save_file.get_as_text())
    daily_save_file.close()
    if not _expect(typeof(daily_save_data) == TYPE_DICTIONARY and bool(daily_save_data.get("daily_reward_claimed", false)) and int(daily_save_data.get("money", -1)) == 800, "Daily reward flag and payout must be saved together"): return
    game.call("_claim_daily_reward")
    if not _expect(int(game.get("money")) == 800 and int(game.get("reputation")) == 3, "Repeated daily reward claim must not duplicate payment"): return

    # A completed achievement pays once and persists its claimed flag.
    game.set("lifetime_harvested", 30)
    game.set("lifetime_sales", 0)
    game.set("chickens", 1)
    game.set("cows", 1)
    game.set("money", 100)
    game.set("reputation", 0)
    game.call("_check_achievements")
    if not _expect(int(game.get("money")) == 600 and bool((game.get("achievement_claimed") as Array)[0]), "First harvest achievement should grant its reward and claimed state"): return
    var achievement_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(achievement_save_file != null, "Achievement reward should persist immediately"): return
    var achievement_save_data = JSON.parse_string(achievement_save_file.get_as_text())
    achievement_save_file.close()
    if not _expect(typeof(achievement_save_data) == TYPE_DICTIONARY and int(achievement_save_data.get("money", -1)) == 600 and bool((achievement_save_data.get("achievement_claimed", []) as Array)[0]), "Achievement reward and claimed flag must be saved together"): return
    game.call("_check_achievements")
    if not _expect(int(game.get("money")) == 600, "Claimed achievement must never pay twice"): return
    # Reset daily counters after isolated reward tests so the later sale test starts clean.
    game.set("daily_earned", 0)
    game.set("daily_reward_claimed", false)

    # Loading must reject a mismatched farm inventory without moving any product.
    game.set("cargo", 12)
    game.set("in_vehicle", true)
    game.set("truck_pos", Vector2(0, 1))
    game.set("harvest", 7)
    game.set("harvest_stock", {"wheat":3, "corn":0, "pumpkin":0, "turnip":0})
    game.call("_load_cargo")
    if not _expect(int(game.get("harvest")) == 7 and int(game.get("cargo")) == 12, "Invalid harvest manifests must not be loaded"): return

    # Selling is now done directly at the village market on foot; no vehicle cargo is required.
    game.set("player_pos", Vector2(7, -3))
    game.set("cargo", 0)
    game.set("cargo_stock", {"wheat":0, "corn":0, "pumpkin":0, "turnip":0})
    game.set("harvest", 2)
    game.set("harvest_stock", {"wheat":1, "corn":1, "pumpkin":0, "turnip":0})
    game.set("carried_eggs", 2)
    game.set("carried_milk", 1)
    game.set("market_price", 125)
    game.set("money", 1000)
    # This isolated transaction test starts immediately before the final
    # tutorial event; the normal playthrough reaches it after plant/water/harvest.
    game.set("tutorial_step", game.get("TUTORIAL_STEPS").size() - 1)
    game.set("tutorial_completed", false)
    var mixed_sale_earned := int(game.call("_crop_market_value", "wheat", 1)) + int(game.call("_crop_market_value", "corn", 1)) + 2 * 45 + 110
    game.call("_try_sell")
    if not _expect(int(game.get("money")) == 1000 + mixed_sale_earned, "Mixed crop, egg and milk sale should calculate the exact seasonal payout"): return
    if not _expect(int(game.get("daily_earned")) == mixed_sale_earned and int(game.get("lifetime_sales")) == mixed_sale_earned, "Successful sale must update daily and lifetime sales counters"): return
    if not _expect(int(game.get("reputation")) > 0, "Successful sale should increase village reputation"): return
    if not _expect(int(game.get("harvest")) == 0 and int(game.get("carried_eggs")) == 0 and int(game.get("carried_milk")) == 0, "Successful sale should clear all sold inventory"): return
    var sold_stock: Dictionary = game.get("harvest_stock")
    if not _expect(int(sold_stock["wheat"]) == 0 and int(sold_stock["corn"]) == 0, "Successful sale should clear each harvested crop slot"): return
    var before_save_revision := int(game.get("save_revision"))
    if not _expect(bool(game.call("_save_game_silent")) and int(game.get("save_revision")) == before_save_revision + 1, "Successful silent save should advance the save revision exactly once"): return
    var sale_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(sale_save_file != null, "Successful sale should persist immediately"): return
    var sale_save_data = JSON.parse_string(sale_save_file.get_as_text())
    sale_save_file.close()
    if not _expect(typeof(sale_save_data) == TYPE_DICTIONARY and int(sale_save_data.get("money", -1)) == 1000 + mixed_sale_earned and int(sale_save_data.get("harvest", -1)) == 0 and int(sale_save_data.get("carried_eggs", -1)) == 0 and int(sale_save_data.get("carried_milk", -1)) == 0, "Sale payout and cleared cargo must be committed in the same save"): return
    if not _expect(int(sale_save_data.get("daily_earned", -1)) == mixed_sale_earned and int(sale_save_data.get("lifetime_sales", -1)) == mixed_sale_earned, "Sale counters must be persisted with the payout"): return
    if not _expect(int(sale_save_data.get("tutorial_step", -1)) == game.get("TUTORIAL_STEPS").size() and bool(sale_save_data.get("tutorial_completed", false)), "Final sale tutorial progress must persist in the same sale transaction"): return

    # Weather must follow the deterministic daily cycle and rain must water active crops.
    game.set("day", 5)
    var weather_stages: Array = game.get("crop_stage")
    weather_stages[0] = 1
    game.set("crop_stage", weather_stages)
    var weather_watered: Array = game.get("watered")
    weather_watered[0] = false
    game.set("watered", weather_watered)
    game.call("_set_daily_weather")
    if not _expect(int(game.get("weather_state")) == 2, "Every fifth day should be rainy"): return
    if not _expect(bool((game.get("watered") as Array)[0]), "Rain should automatically water growing crops"): return
    game.set("day", 2)
    game.call("_set_daily_weather")
    if not _expect(int(game.get("weather_state")) == 1, "Day two of the weather cycle should be cloudy"): return
    game.set("day", 3)
    game.call("_set_daily_weather")
    if not _expect(int(game.get("weather_state")) == 0, "Other days in the weather cycle should be sunny"): return

    # Tutorial steps must advance only for the expected event and finish exactly once.
    game.set("tutorial_step", 0)
    game.set("tutorial_completed", false)
    game.call("_tutorial_event", "water")
    if not _expect(int(game.get("tutorial_step")) == 0, "Out-of-order tutorial events must not skip steps"): return
    game.call("_tutorial_event", "plant")
    if not _expect(int(game.get("tutorial_step")) == 1, "Planting should advance the first tutorial step"): return
    game.call("_tutorial_event", "water")
    game.call("_tutorial_event", "harvest")
    game.call("_tutorial_event", "load")
    game.call("_tutorial_event", "sell")
    if not _expect(bool(game.get("tutorial_completed")) and int(game.get("tutorial_step")) == game.get("TUTORIAL_STEPS").size(), "Completing the final tutorial event should finish the tutorial"): return
    game.call("_tutorial_event", "plant")
    if not _expect(int(game.get("tutorial_step")) == 5, "Completed tutorial must not restart or advance again"): return

    # Traffic density follows the selected graphics quality.
    game.set("settings_quality", 0)
    game.call("_make_traffic")
    if not _expect((game.get("traffic") as Array).size() == 2, "Low graphics quality should create two traffic vehicles"): return
    game.set("settings_quality", 1)
    game.call("_make_traffic")
    if not _expect((game.get("traffic") as Array).size() == 3, "Medium graphics quality should create three traffic vehicles"): return
    game.set("settings_quality", 2)
    game.call("_make_traffic")
    if not _expect((game.get("traffic") as Array).size() == 4, "High graphics quality should create four traffic vehicles"): return

    # Settings must survive a save/load round trip and clamp unsafe values.
    game.set("settings_quality", 1)
    game.set("settings_ui_scale", 1.2)
    game.call("_save_settings")
    game.set("settings_quality", 0)
    game.set("settings_ui_scale", 0.9)
    game.call("_load_settings")
    if not _expect(int(game.get("settings_quality")) == 1, "Graphics quality should persist in the settings file; got: " + str(game.get("settings_quality")) + "; file: " + (FileAccess.get_file_as_string("user://abadi_settings.json") if FileAccess.file_exists("user://abadi_settings.json") else "<missing>")): return
    if not _expect(is_equal_approx(float(game.get("settings_ui_scale")), 1.2), "UI scale should persist in the settings file"): return
    var invalid_settings := FileAccess.open("user://abadi_settings.json", FileAccess.WRITE)
    if not _expect(invalid_settings != null, "Test should be able to write numeric boundary settings"): return
    invalid_settings.store_string(JSON.stringify({"quality":99,"ui_scale":0.1}))
    invalid_settings.close()
    game.set("settings_quality", 1)
    game.set("settings_ui_scale", 1.0)
    game.call("_load_settings")
    if not _expect(int(game.get("settings_quality")) == 2 and is_equal_approx(float(game.get("settings_ui_scale")), 0.9), "Out-of-range numeric settings should be clamped to supported limits"): return
    invalid_settings = FileAccess.open("user://abadi_settings.json", FileAccess.WRITE)
    if not _expect(invalid_settings != null, "Test should be able to write wrong-type settings"): return
    invalid_settings.store_string(JSON.stringify({"quality":"high","ui_scale":"large"}))
    invalid_settings.close()
    game.set("settings_quality", 1)
    game.set("settings_ui_scale", 1.0)
    game.call("_load_settings")
    if not _expect(int(game.get("settings_quality")) == 1 and is_equal_approx(float(game.get("settings_ui_scale")), 1.0), "Wrong-type setting values must be ignored without overwriting valid preferences"): return
    invalid_settings = FileAccess.open("user://abadi_settings.json", FileAccess.WRITE)
    if not _expect(invalid_settings != null, "Test should be able to write malformed settings"): return
    invalid_settings.store_string("{ broken")
    invalid_settings.close()
    game.set("settings_quality", 2)
    game.call("_load_settings")
    if not _expect(int(game.get("settings_quality")) == 2, "Malformed settings must leave current settings unchanged"): return
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://abadi_settings.json"))

    # A corrupt primary save must recover the last valid backup without resetting progress.
    var primary_save := FileAccess.open("user://rural_life_save.json", FileAccess.WRITE)
    if not _expect(primary_save != null, "Test should be able to create a temporary primary save"): return
    primary_save.store_string("{ definitely broken")
    primary_save.close()
    var backup_save := FileAccess.open("user://rural_life_save_backup.json", FileAccess.WRITE)
    if not _expect(backup_save != null, "Test should be able to create a temporary backup save"): return
    backup_save.store_string(JSON.stringify({
        "schema_version":11,
        "save_revision":7,
        "money":3210,
        "day":4,
        "owned_vehicles":[0],
        "vehicle_index":0,
        "seed_stock":{"wheat":12,"corn":0,"pumpkin":0,"turnip":0},
        "harvest_stock":{"wheat":0,"corn":0,"pumpkin":0,"turnip":0},
        "cargo_stock":{"wheat":0,"corn":0,"pumpkin":0,"turnip":0},
        "crop_records":[]
    }))
    backup_save.close()
    game.call("_load_game")
    if not _expect(int(game.get("money")) == 3210 and int(game.get("day")) == 4, "Corrupt primary save should restore money and day from backup"): return
    if not _expect(str(game.get("message")).contains("پشتیبان بازیابی شد"), "Backup recovery should be reported to the player"): return
    if not _expect(bool(game.call("_save_game_silent")), "Recovered progress should be saveable after backup recovery"): return
    var preserved_backup := FileAccess.open("user://rural_life_save_backup.json", FileAccess.READ)
    if not _expect(preserved_backup != null, "A valid recovery backup must remain available after the first post-recovery save"): return
    var preserved_backup_data = JSON.parse_string(preserved_backup.get_as_text())
    preserved_backup.close()
    if not _expect(typeof(preserved_backup_data) == TYPE_DICTIONARY and int(preserved_backup_data.get("money", -1)) == 3210, "A corrupt primary must never overwrite the last known-good backup"): return

    # A save from a newer build must be refused without overwriting current progress.
    var future_save := FileAccess.open("user://rural_life_save.json", FileAccess.WRITE)
    future_save.store_string(JSON.stringify({"schema_version":999,"money":999999}))
    future_save.close()
    game.set("money", 4321)
    game.call("_load_game")
    if not _expect(int(game.get("money")) == 4321 and not bool(game.get("has_save")), "Future-schema save must be refused without changing current progress"): return

    # Legacy saves used untyped crop arrays; restore their implicit wheat type.
    var legacy_save := FileAccess.open("user://rural_life_save.json", FileAccess.WRITE)
    if not _expect(legacy_save != null, "Test should be able to create a legacy save"): return
    legacy_save.store_string(JSON.stringify({
        "schema_version":1,
        "money":1234,
        "day":3,
        "seeds":9,
        "harvest":6,
        "crop_stage":[2],
        "crop_timer":[4.5],
        "watered":[true],
        "owned_vehicles":[0],
        "vehicle_index":0
    }))
    legacy_save.close()
    game.call("_load_game")
    if not _expect(int(game.get("money")) == 1234 and int(game.get("day")) == 3, "Legacy save money and day should migrate"): return
    if not _expect(int((game.get("seed_stock") as Dictionary).get("wheat", -1)) == 9 and int((game.get("harvest_stock") as Dictionary).get("wheat", -1)) == 6, "Legacy untyped seed and harvest totals should migrate to wheat stock"): return
    if not _expect(int((game.get("crop_stage") as Array)[0]) == 2 and is_equal_approx(float((game.get("crop_timer") as Array)[0]), 4.5) and bool((game.get("watered") as Array)[0]), "Legacy crop growth and watering state should be restored"): return
    if not _expect(str((game.get("crop_kind") as Array)[0]) == "wheat", "Legacy planted crops should be assigned their original wheat type"): return
    if not _expect(bool(game.get("tutorial_completed")), "Legacy saves should not restart the first-time tutorial"): return
    var legacy_stages: Array = game.get("crop_stage")
    legacy_stages[0] = 3
    game.set("crop_stage", legacy_stages)
    game.set("selected_tool", "harvest")
    game.call("_apply_tool", 0)
    var migrated_stock: Dictionary = game.get("harvest_stock")
    if not _expect(int(migrated_stock.get("wheat", 0)) > 6 and not migrated_stock.has(""), "A migrated legacy crop should harvest into typed wheat stock, not an invalid empty key"): return
    if not _expect(int(game.call("_typed_crop_stock_total", migrated_stock)) >= 0, "Harvested legacy inventory should remain valid for later loading and sale"): return
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://rural_life_save.json"))
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://rural_life_save_backup.json"))

    # Coordinate-based records must not inject unknown crop IDs into inventory.
    var invalid_crop_save := FileAccess.open("user://rural_life_save.json", FileAccess.WRITE)
    if not _expect(invalid_crop_save != null, "Test should be able to create a malformed typed crop save"): return
    invalid_crop_save.store_string(JSON.stringify({
        "schema_version":11,
        "money":2000,
        "seed_stock":{"wheat":2,"corn":0,"pumpkin":0,"turnip":0},
        "harvest_stock":{"wheat":0,"corn":0,"pumpkin":0,"turnip":0},
        "cargo_stock":{"wheat":0,"corn":0,"pumpkin":0,"turnip":0},
        "crop_records":[
            {"x":-2,"y":-1,"stage":2,"timer":3.0,"kind":"unknown_crop"},
            {"x":"0","y":"0","stage":2,"timer":3.0,"kind":"wheat"}
        ]
    }))
    invalid_crop_save.close()
    game.call("_load_game")
    if not _expect(str((game.get("crop_kind") as Array)[0]) == "wheat", "Unknown saved crop IDs should be normalized safely without poisoning typed inventory"): return
    if not _expect(int((game.get("crop_stage") as Array)[6]) == 0, "Malformed string coordinates must not be coerced onto a valid farm plot"): return
    if not _expect(int(game.call("_typed_crop_stock_total", {"wheat":1,"corn":0,"pumpkin":0,"turnip":0})) == 1, "Inventory validation should remain healthy after loading malformed crop records"): return
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://rural_life_save.json"))
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://rural_life_save_backup.json"))

    # Force persistence to fail by occupying the save-file path with a directory.
    # Farm actions and sales must restore every mutated value instead of granting
    # free seeds, harvesting items, money, or losing cargo.
    var save_path := ProjectSettings.globalize_path("user://rural_life_save.json")
    var save_block_result := DirAccess.make_dir_absolute(save_path)
    if not _expect(save_block_result == OK, "Test must be able to block the save destination"): return
    # Failed reward commits must restore progress, flags and balances.
    game.set("mission_index", 0)
    game.set("mission_progress", 0)
    game.set("money", 1000)
    game.set("reputation", 0)
    game.call("_advance_mission", "harvest", 12)
    if not _expect(int(game.get("mission_index")) == 0 and int(game.get("mission_progress")) == 0 and int(game.get("money")) == 1000 and int(game.get("reputation")) == 0, "Failed mission save must roll back completion, money and reputation"): return
    game.set("daily_goal", 3000)
    game.set("daily_earned", 3000)
    game.set("daily_reward_claimed", false)
    game.set("money", 1000)
    game.set("reputation", 0)
    game.call("_claim_daily_reward")
    if not _expect(not bool(game.get("daily_reward_claimed")) and int(game.get("money")) == 1000 and int(game.get("reputation")) == 0, "Failed daily reward save must restore its claim flag and both balances"): return
    var reset_achievement_claims: Array[bool] = [false,false,false,false,false,false]
    game.set("achievement_claimed", reset_achievement_claims)
    game.set("lifetime_harvested", 30)
    game.set("money", 1000)
    game.set("reputation", 0)
    game.call("_check_achievements")
    if not _expect(not bool((game.get("achievement_claimed") as Array)[0]) and int(game.get("money")) == 1000 and int(game.get("reputation")) == 0, "Failed achievement save must restore its claim flag and both balances; claimed=" + str(game.get("achievement_claimed")) + ", money=" + str(game.get("money")) + ", reputation=" + str(game.get("reputation"))): return
    game.set("chickens", 1)
    game.set("cows", 0)
    game.set("feed", 1)
    game.set("eggs", 0)
    game.set("milk", 0)
    if not _expect(not bool(game.call("_produce_animal_goods")) and int(game.get("feed")) == 1 and int(game.get("eggs")) == 0, "Failed animal production save must restore feed and produced goods"): return
    game.set("selected_tool", "plant")
    game.set("selected_crop", 0)
    var reset_crop_stages: Array[int] = (game.get("crop_stage") as Array[int]).duplicate()
    reset_crop_stages[0] = 0
    game.set("crop_stage", reset_crop_stages)
    game.set("seed_stock", {"wheat":1,"corn":0,"pumpkin":0,"turnip":0})
    game.set("seeds", 1)
    game.call("_apply_tool", 0)
    if not _expect(int((game.get("crop_stage") as Array)[0]) == 0 and int((game.get("seed_stock") as Dictionary)["wheat"]) == 1, "Failed farm save must roll back planting and seed consumption"): return
    if not _expect(int(game.get("seeds")) == 1, "Failed planting must also restore the legacy wheat seed counter"): return
    game.set("in_vehicle", false)
    game.set("player_pos", Vector2(7, -3))
    game.set("harvest", 1)
    game.set("harvest_stock", {"wheat":1,"corn":0,"pumpkin":0,"turnip":0})
    game.set("cargo", 0)
    game.set("cargo_stock", {"wheat":0,"corn":0,"pumpkin":0,"turnip":0})
    game.set("carried_eggs", 0)
    game.set("carried_milk", 0)
    game.set("money", 1000)
    game.set("daily_earned", 0)
    game.set("lifetime_sales", 0)
    game.call("_try_sell")
    if not _expect(int(game.get("money")) == 1000 and int(game.get("harvest")) == 1 and int((game.get("harvest_stock") as Dictionary)["wheat"]) == 1, "Failed sale save must roll back payout and preserve harvested stock"): return
    if not _expect(int(game.get("daily_earned")) == 0 and int(game.get("lifetime_sales")) == 0, "Failed sale must restore both daily and lifetime sales counters"): return
    game.set("in_vehicle", true)
    game.set("truck_pos", Vector2(7, -3))
    game.set("cargo", 12)
    game.set("cargo_stock", {"wheat":12,"corn":0,"pumpkin":0,"turnip":0})
    game.set("order_index", 0)
    game.set("order_progress", 0)
    game.set("money", 1000)
    game.call("_deliver_order")
    if not _expect(int(game.get("order_index")) == 0 and int(game.get("order_progress")) == 0 and int(game.get("cargo")) == 12 and int(game.get("money")) == 1000, "Failed order delivery save must restore the order ledger, payout and full cargo"): return
    if not _expect(int(game.get("reputation")) == 0, "Failed order delivery must restore the reputation reward"): return
    game.set("in_vehicle", false)
    game.set("owned_vehicles", [0])
    game.set("vehicle_index", 0)
    game.set("money", 20000)
    game.call("_buy_next_vehicle")
    if not _expect((game.get("owned_vehicles") as Array) == [0] and int(game.get("vehicle_index")) == 0 and int(game.get("money")) == 20000, "Failed vehicle purchase save must roll back ownership, selection and payment"): return
    game.set("money", 1000)
    # Failed cargo loading and animal collection must preserve both source and destination stock.
    game.set("in_vehicle", true)
    game.set("truck_pos", Vector2(0, 1))
    game.set("harvest", 6)
    game.set("harvest_stock", {"wheat":6,"corn":0,"pumpkin":0,"turnip":0})
    game.set("cargo", 0)
    game.set("cargo_stock", {"wheat":0,"corn":0,"pumpkin":0,"turnip":0})
    game.call("_load_cargo")
    if not _expect(int(game.get("harvest")) == 6 and int(game.get("cargo")) == 0 and int((game.get("harvest_stock") as Dictionary)["wheat"]) == 6, "Failed cargo-load save must restore warehouse and vehicle manifests"): return
    game.set("truck_pos", Vector2(7, -3))
    game.set("eggs", 3)
    game.set("carried_eggs", 0)
    game.call("_collect_animal_goods", "eggs")
    if not _expect(int(game.get("eggs")) == 3 and int(game.get("carried_eggs")) == 0, "Failed animal collection save must restore coop stock and carried goods"): return
    game.set("fertilizer", 0)
    var blocked_fertilizer_item: Dictionary = (game.call("_shop_items") as Array)[4]
    game.call("_purchase_shop_item", blocked_fertilizer_item)
    if not _expect(int(game.get("money")) == 1000 and int(game.get("fertilizer")) == 0, "Failed shop save must roll back payment and supply stock"): return
    game.set("in_vehicle", true)
    game.set("truck_pos", Vector2(5, -5))
    game.set("fuel", 20.0)
    game.set("money", 10000)
    game.call("_refuel")
    if not _expect(is_equal_approx(float(game.get("fuel")), 20.0) and int(game.get("money")) == 10000, "Failed vehicle save must roll back refueling and payment"): return
    game.set("in_vehicle", false)
    DirAccess.remove_absolute(save_path)
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://rural_life_save.tmp"))

    # Starting a fresh farm must reset animal condition, production timers,
    # weather, vehicle motion and open panels instead of leaking old-save state.
    game.set("animal_happiness", 12)
    game.set("animals_petted_today", true)
    game.set("animal_timer", 29.0)
    game.set("weather_state", 2)
    game.set("truck_speed", 4.5)
    game.set("active_panel", 2)
    game.set("show_help", true)
    game.set("villager_friendship", 17)
    game.call("_start_new_game")
    if not _expect(int(game.get("animal_happiness")) == 55 and not bool(game.get("animals_petted_today")), "New game must reset animal happiness and daily care state"): return
    if not _expect(is_equal_approx(float(game.get("animal_timer")), 0.0), "New game must reset animal production timer"): return
    if not _expect(int(game.get("weather_state")) == 0 and is_equal_approx(float(game.get("truck_speed")), 0.0), "New game must reset weather and vehicle motion"): return
    if not _expect(int(game.get("active_panel")) == 0 and not bool(game.get("show_help")), "New game must close old panels and overlays"): return
    if not _expect(int(game.get("villager_friendship")) == 0 and int(game.get("save_revision")) == 1, "New game must reset relationship progress and begin a fresh save revision"): return
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://rural_life_save.json"))
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://rural_life_save_backup.json"))

    # Additional regression coverage: crop catalog, crop health, shop transactions,
    # vehicle controls/capacity/fuel, and animal cargo limits.
    if not _expect(str(game.call("_crop_data", "not_a_crop")["id"]) == "wheat", "Unknown crop lookups must fall back to the safe catalog entry"): return
    if not _expect(int(game.call("_crop_data", "corn")["yield"]) == 4, "Corn must retain its crop-specific harvest yield"): return
    if not _expect(str(game.call("_quality_name", 1)) == "معمولی" and str(game.call("_quality_name", 3)) == "عالی", "Product quality labels should map the supported quality range"): return
    if not _expect(str(game.call("_quality_name", 99)) == "عالی" and str(game.call("_quality_name", -5)) == "معمولی", "Out-of-range quality labels should clamp safely"): return

    game.set("day", 12)
    game.set("weather_state", 2)
    var health_stages: Array = game.get("crop_stage")
    var health_pests: Array = game.get("crop_pest")
    var health_diseases: Array = game.get("crop_disease")
    health_stages[0] = 1
    health_stages[1] = 3
    health_pests[0] = 2
    health_diseases[0] = 2
    health_pests[1] = 1
    health_diseases[1] = 1
    game.set("crop_stage", health_stages)
    game.set("crop_pest", health_pests)
    game.set("crop_disease", health_diseases)
    game.call("_advance_crop_health")
    if not _expect(int((game.get("crop_pest") as Array)[0]) == 3 and int((game.get("crop_disease") as Array)[0]) == 3, "Rain-cycle crop health pressure should increase and cap pest and disease levels"): return
    if not _expect(int((game.get("crop_pest") as Array)[1]) == 1 and int((game.get("crop_disease") as Array)[1]) == 1, "Mature crops must be excluded from growing-crop health progression"): return
    game.set("weather_state", 0)

    game.set("money", 100)
    game.set("fertilizer", 2)
    var fertilizer_item: Dictionary = (game.call("_shop_items") as Array)[4]
    game.call("_purchase_shop_item", fertilizer_item)
    if not _expect(int(game.get("money")) == 100 and int(game.get("fertilizer")) == 2, "Shop must reject unaffordable purchases without changing money or stock"): return
    game.set("money", 1000)
    game.set("fertilizer", 0)
    game.call("_purchase_shop_item", fertilizer_item)
    if not _expect(int(game.get("money")) == 840 and int(game.get("fertilizer")) == 2, "Buying fertilizer should apply the exact price and item quantity"): return
    var extra_shop_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(extra_shop_file != null, "Successful supply purchase should create a save file"): return
    var extra_shop_save = JSON.parse_string(extra_shop_file.get_as_text())
    extra_shop_file.close()
    if not _expect(int(extra_shop_save.get("money", -1)) == 840 and int(extra_shop_save.get("fertilizer", -1)) == 2, "Supply stock and payment must persist in the same shop transaction"): return

    game.set("vehicle_index", 0)
    game.set("vehicle_capacity_level", 0)
    if not _expect(int(game.call("_vehicle_capacity")) == 18, "Base pickup capacity should match its profile"): return
    game.set("vehicle_capacity_level", 2)
    if not _expect(int(game.call("_vehicle_capacity")) == 34, "Each capacity upgrade should add eight cargo units"): return
    game.set("vehicle_capacity_level", 0)
    if not _expect(is_equal_approx(float(game.call("_vehicle_fuel_capacity")), 78.0), "Base pickup fuel capacity should match its profile"): return
    game.set("vehicle_fuel_level", 2)
    if not _expect(is_equal_approx(float(game.call("_vehicle_fuel_capacity")), 94.0), "Fuel upgrades should add eight tank units per level"): return
    game.set("vehicle_fuel_level", 0)

    var cycle_test_owned_vehicles: Array[int] = [0, 1]
    game.set("owned_vehicles", cycle_test_owned_vehicles)
    game.set("vehicle_index", 0)
    game.set("in_vehicle", false)
    game.call("_cycle_vehicle", -1)
    if not _expect(int(game.get("vehicle_index")) == 1, "Cycling backward should wrap to the last owned pickup; index=" + str(game.get("vehicle_index")) + ", owned=" + str(game.get("owned_vehicles")) + ", in_vehicle=" + str(game.get("in_vehicle"))): return
    game.call("_cycle_vehicle", 1)
    if not _expect(int(game.get("vehicle_index")) == 0, "Cycling forward should wrap to the first owned pickup"): return
    game.set("player_pos", Vector2(50, 50))
    game.set("truck_pos", Vector2(0, 0))
    game.call("_toggle_vehicle")
    if not _expect(not bool(game.get("in_vehicle")), "Player must not enter a pickup from outside the boarding radius"): return
    game.set("player_pos", Vector2(0.5, 0.5))
    game.call("_toggle_vehicle")
    if not _expect(bool(game.get("in_vehicle")), "Player should board a pickup when standing nearby"): return
    game.call("_toggle_vehicle")
    if not _expect(not bool(game.get("in_vehicle")) and game.get("player_pos") == Vector2(1.0, 0.8), "Exiting a pickup should place the player beside the vehicle"): return

    game.set("vehicle_index", 0)
    game.set("in_vehicle", true)
    game.set("truck_pos", Vector2(5, -5))
    game.set("fuel", 20.0)
    game.set("money", 10000)
    game.call("_refuel")
    if not _expect(is_equal_approx(float(game.get("fuel")), 78.0), "Refueling at the pump should fill the tank to its capacity"): return
    if not _expect(int(game.get("money")) == 7970, "Refueling should charge exactly 35 toman per missing fuel unit"): return
    game.set("fuel", 30.0)
    game.set("money", 10)
    game.call("_refuel")
    if not _expect(is_equal_approx(float(game.get("fuel")), 30.0) and int(game.get("money")) == 10, "Refueling must not change fuel or money when funds are insufficient"): return
    game.set("money", 200000)
    var purchase_test_owned_vehicles: Array[int] = [0]
    game.set("owned_vehicles", purchase_test_owned_vehicles)
    game.set("vehicle_index", 0)
    game.call("_buy_next_vehicle")
    if not _expect((game.get("owned_vehicles") as Array).has(1) and int(game.get("vehicle_index")) == 1, "Buying the next pickup should unlock and select the Mazda 2000; owned=" + str(game.get("owned_vehicles")) + ", index=" + str(game.get("vehicle_index")) + ", money=" + str(game.get("money")) + ", in_vehicle=" + str(game.get("in_vehicle"))): return
    if not _expect(int(game.get("money")) == 182000, "Buying the next pickup should charge its exact listed price"): return
    game.call("_upgrade_vehicle")
    if not _expect(int(game.get("vehicle_engine_level")) == 1 and int(game.get("vehicle_capacity_level")) == 0, "First vehicle upgrade should improve the engine"): return
    game.call("_upgrade_vehicle")
    if not _expect(int(game.get("vehicle_capacity_level")) == 1, "Second vehicle upgrade should improve cargo capacity"): return
    game.call("_upgrade_vehicle")
    if not _expect(int(game.get("vehicle_fuel_level")) == 1, "Third vehicle upgrade should improve fuel capacity"): return
    if not _expect(int(game.get("money")) == 173000, "Three vehicle upgrades should charge their escalating prices exactly"): return
    game.set("in_vehicle", true)
    game.set("truck_pos", Vector2(8, -5))
    game.set("vehicle_damage", 50.0)
    game.set("money", 20000)
    game.call("_repair_vehicle")
    if not _expect(is_equal_approx(float(game.get("vehicle_damage")), 0.0) and int(game.get("money")) == 15500, "Repair shop should restore vehicle condition and charge ninety per damage point"): return
    game.set("vehicle_damage", 20.0)
    game.set("money", 10)
    game.call("_repair_vehicle")
    if not _expect(is_equal_approx(float(game.get("vehicle_damage")), 20.0) and int(game.get("money")) == 10, "Repair shop must leave the vehicle unchanged when funds are insufficient"): return
    game.set("in_vehicle", false)

    game.set("vehicle_index", 0)
    game.set("owned_vehicles", [0])
    game.set("vehicle_capacity_level", 0)
    game.set("cargo", 17)
    game.set("carried_eggs", 0)
    game.set("carried_milk", 0)
    game.set("eggs", 2)
    game.set("in_vehicle", true)
    game.call("_collect_eggs")
    if not _expect(int(game.get("carried_eggs")) == 1 and int(game.get("eggs")) == 1, "Animal collection must respect remaining cargo; carried=" + str(game.get("carried_eggs")) + ", eggs=" + str(game.get("eggs")) + ", cargo=" + str(game.get("cargo")) + ", capacity=" + str(game.call("_vehicle_capacity")) + ", in_vehicle=" + str(game.get("in_vehicle"))): return
    game.call("_collect_eggs")
    if not _expect(int(game.get("carried_eggs")) == 1 and int(game.get("eggs")) == 1, "A full vehicle must reject additional animal products without consuming them"): return
    game.set("in_vehicle", false)
    game.set("cargo", 0)
    game.set("carried_eggs", 0)
    game.set("eggs", 0)
    game.set("money", 1200)
    game.set("day", 1)
    var preserved_stage: Array = game.get("crop_stage")
    var preserved_kind: Array = game.get("crop_kind")
    preserved_stage[0] = 2
    preserved_kind[0] = "wheat"
    game.set("crop_stage", preserved_stage)
    game.set("crop_kind", preserved_kind)
    game.call("_make_farm")
    if not _expect((game.get("crop_cells") as Array).size() == 12, "Fresh unexpanded land should contain twelve crop plots"): return
    if not _expect(int((game.get("crop_stage") as Array)[0]) == 2 and str((game.get("crop_kind") as Array)[0]) == "wheat", "Rebuilding the farm grid must preserve existing crop records"): return

    # Achievement counters must read their matching progression sources.
    game.set("lifetime_harvested", 31)
    game.set("lifetime_sales", 5200)
    game.set("chickens", 2)
    game.set("cows", 1)
    var achievement_owned_vehicles: Array[int] = [0, 1, 2]
    game.set("owned_vehicles", achievement_owned_vehicles)
    game.set("reputation", 30)
    var achievement_buildings: Array[String] = ["greenhouse", "inn"]
    game.set("buildings_owned", achievement_buildings)
    if not _expect(int(game.call("_achievement_progress", 0)) == 31, "Harvest achievement should use lifetime harvest totals"): return
    if not _expect(int(game.call("_achievement_progress", 1)) == 5200, "Sales achievement should use lifetime sales totals"): return
    if not _expect(int(game.call("_achievement_progress", 2)) == 3, "Animal achievement should count both animal species"): return
    if not _expect(int(game.call("_achievement_progress", 3)) == 3, "Vehicle achievement should count distinct owned vehicles"): return
    if not _expect(int(game.call("_achievement_progress", 4)) == 30, "Reputation achievement should use village reputation"): return
    if not _expect(int(game.call("_achievement_progress", 5)) == 2, "Building achievement should count owned development buildings"): return

    # Farm action snapshots must restore every mutated value, including typed stock.
    game.set("money", 456)
    game.set("seed_stock", {"wheat":7,"corn":2,"pumpkin":0,"turnip":1})
    var farm_snapshot: Dictionary = game.call("_farm_action_snapshot")
    game.set("money", 999)
    game.set("seed_stock", {"wheat":0,"corn":0,"pumpkin":0,"turnip":0})
    game.call("_restore_farm_action_snapshot", farm_snapshot)
    if not _expect(int(game.get("money")) == 456, "Farm transaction rollback must restore the previous money balance"): return
    if not _expect(int((game.get("seed_stock") as Dictionary)["wheat"]) == 7 and int((game.get("seed_stock") as Dictionary)["corn"]) == 2, "Farm transaction rollback must restore every typed seed count"): return

    # Greenhouse growth must overcome an out-of-season crop penalty.
    game.set("intro_active", false)
    game.set("screen_state", 1)
    game.set("day", 8)
    game.set("weather_state", 0)
    game.set("animal_timer", 0.0)
    game.set("auto_save_timer", 0.0)
    game.set("crop_stage", [1] + (game.get("crop_stage") as Array).slice(1))
    game.set("crop_kind", ["wheat"] + (game.get("crop_kind") as Array).slice(1))
    game.set("crop_timer", [0.0] + (game.get("crop_timer") as Array).slice(1))
    game.set("crop_pest", [0] + (game.get("crop_pest") as Array).slice(1))
    game.set("crop_disease", [0] + (game.get("crop_disease") as Array).slice(1))
    game.set("soil_quality", [70] + (game.get("soil_quality") as Array).slice(1))
    game.set("crop_fertilized", [false] + (game.get("crop_fertilized") as Array).slice(1))
    game.set("buildings_owned", [])
    game.call("_process", 0.1)
    var out_of_season_growth := float((game.get("crop_timer") as Array)[0])
    game.set("crop_timer", [0.0] + (game.get("crop_timer") as Array).slice(1))
    game.set("buildings_owned", ["greenhouse"])
    game.call("_process", 0.1)
    if not _expect(float((game.get("crop_timer") as Array)[0]) > out_of_season_growth, "Greenhouse should materially improve out-of-season crop growth"): return

    # Crossing the day boundary resets daily systems and applies animal neglect.
    game.set("day", 1)
    game.set("clock", 19.99)
    game.set("animal_happiness", 55)
    game.set("animals_petted_today", false)
    game.set("daily_earned", 4200)
    game.set("daily_reward_claimed", true)
    game.set("daily_goal", 3000)
    game.set("achievement_claimed", [true, true, true, true, true, true])
    game.set("animal_timer", 0.0)
    game.call("_process", 1.0)
    if not _expect(int(game.get("day")) == 2, "Passing the evening boundary should advance the in-game day"): return
    if not _expect(int(game.get("animal_happiness")) == 47 and not bool(game.get("animals_petted_today")), "Uncared-for animals should lose eight happiness at day rollover"): return
    if not _expect(int(game.get("daily_earned")) == 0 and not bool(game.get("daily_reward_claimed")), "Day rollover should reset daily sales and reward eligibility"): return
    if not _expect(int(game.get("weather_state")) == 1, "The new day should apply its deterministic weather cycle"): return

    # Crop catalog prices, yields and seasonal compatibility.
    game.set("day", 8) # Summer: corn and turnip are in season; wheat and pumpkin carry a scarcity premium.
    game.set("market_price", 125)
    if not _expect(int(game.call("_crop_market_value", "wheat", 2)) == 280, "Out-of-season wheat should include the scarcity premium"): return
    if not _expect(int(game.call("_crop_market_value", "corn", 2)) == 330, "In-season corn should use its catalog price without a seasonal penalty"): return
    if not _expect(int(game.call("_crop_market_value", "pumpkin", 2)) == 493, "Out-of-season pumpkin should include the scarcity premium"): return
    if not _expect(int(game.call("_crop_market_value", "turnip", 2)) == 210, "In-season turnip should use its distinct catalog price"): return
    if not _expect((game.call("_crop_data", "wheat")["seasons"] as Array).has(0) and not (game.call("_crop_data", "wheat")["seasons"] as Array).has(1), "Wheat should be seasonally suited to spring and autumn only"): return
    if not _expect((game.call("_crop_data", "corn")["seasons"] as Array) == [1], "Corn should be a summer crop"): return
    if not _expect((game.call("_crop_data", "pumpkin")["seasons"] as Array) == [2], "Pumpkin should be an autumn crop"): return
    if not _expect((game.call("_crop_data", "turnip")["seasons"] as Array) == [0, 1, 3], "Turnip should remain suited to spring, summer and winter"): return

    # Empty plots must reject care items without consuming inventory.
    var empty_plot := 2
    game.set("fertilizer", 2)
    game.set("pesticide", 2)
    game.set("compost", 2)
    game.set("selected_tool", "water")
    game.call("_apply_tool", empty_plot)
    if not _expect(not bool((game.get("watered") as Array)[empty_plot]), "Watering an empty plot must not mark it as watered"): return
    game.set("selected_tool", "fertilize")
    game.call("_apply_tool", empty_plot)
    if not _expect(int(game.get("fertilizer")) == 2, "Fertilizer must not be consumed on an empty plot"): return
    game.set("selected_tool", "spray")
    game.call("_apply_tool", empty_plot)
    if not _expect(int(game.get("pesticide")) == 2, "Pesticide must not be consumed when no crop has pests or disease"): return
    game.set("selected_tool", "compost")
    game.call("_apply_tool", empty_plot)
    if not _expect(int(game.get("compost")) == 2, "Compost must not be consumed on an empty plot"): return

    # Farm status summarizes ready crops, growing crops, moisture and poor soil independently.
    var status_stages: Array[int] = (game.get("crop_stage") as Array[int]).duplicate()
    var status_watered: Array[bool] = (game.get("watered") as Array[bool]).duplicate()
    var status_soil: Array[int] = (game.get("soil_quality") as Array[int]).duplicate()
    status_stages[0] = 3
    status_stages[1] = 1
    status_stages[2] = 0
    status_watered[0] = true
    status_watered[1] = false
    status_watered[2] = true
    status_soil[0] = 30
    status_soil[1] = 40
    status_soil[2] = 70
    game.set("crop_stage", status_stages)
    game.set("watered", status_watered)
    game.set("soil_quality", status_soil)
    var detailed_status: Dictionary = game.call("_farm_status")
    if not _expect(int(detailed_status["ready"]) == 1 and int(detailed_status["growing"]) == 1, "Farm status should separate mature crops from growing crops"): return
    if not _expect(int(detailed_status["moist"]) == 2 and int(detailed_status["poor_soil"]) == 2, "Farm status should independently count watered plots and poor soil"): return

    # A rainy day automatically waters only growing crops, never mature ones.
    game.set("day", 10)
    var rainy_test_watered: Array[bool] = (game.get("watered") as Array[bool]).duplicate()
    rainy_test_watered[0] = false
    rainy_test_watered[1] = false
    game.set("watered", rainy_test_watered)
    game.call("_set_daily_weather")
    if not _expect(int(game.get("weather_state")) == 2, "Day ten should produce the deterministic rainy weather state"): return
    if not _expect(bool((game.get("watered") as Array)[1]) and not bool((game.get("watered") as Array)[0]), "Rain should water growing crops while leaving mature plots unchanged"): return

    # Animal production consumes only the feed allocated to animals and applies care bonuses.
    game.set("chickens", 2)
    game.set("cows", 1)
    game.set("feed", 3)
    game.set("animal_happiness", 100)
    game.set("eggs", 0)
    game.set("milk", 0)
    if not _expect(bool(game.call("_produce_animal_goods")), "Animal production should report a successful persisted production cycle"): return
    if not _expect(int(game.get("feed")) == 0 and int(game.get("eggs")) == 3 and int(game.get("milk")) == 1, "Fully fed animals should consume three rations and receive the maximum care production bonus"): return
    game.set("chickens", 1)
    game.set("cows", 2)
    game.set("feed", 1)
    game.set("eggs", 0)
    game.set("milk", 0)
    game.call("_produce_animal_goods")
    if not _expect(int(game.get("feed")) == 0 and int(game.get("eggs")) == 0 and int(game.get("milk")) == 1, "Partial feed should be allocated proportionally to the animal type with the larger remainder"): return
    game.call("_produce_animal_goods")
    if not _expect(int(game.get("feed")) == 0 and int(game.get("milk")) == 1, "Animals without feed must not produce additional goods"): return

    # Haji Reza friendship increases at most once per in-game day and is capped.
    game.set("day", 3)
    game.set("villager_friendship", 0)
    game.set("villager_last_chat_day", -1)
    game.call("_talk_to_villager")
    if not _expect(int(game.get("villager_friendship")) == 1 and int(game.get("villager_last_chat_day")) == 3, "First daily conversation should increase friendship and record the day"): return
    game.call("_talk_to_villager")
    if not _expect(int(game.get("villager_friendship")) == 1, "Repeated conversation on the same day must not increase friendship"): return
    game.set("day", 4)
    game.call("_talk_to_villager")
    if not _expect(int(game.get("villager_friendship")) == 2, "A new day's conversation should increase friendship again"): return
    game.set("day", 5)
    game.set("villager_friendship", 30)
    game.call("_talk_to_villager")
    if not _expect(int(game.get("villager_friendship")) == 30, "Villager friendship must never exceed its level cap of thirty"): return

    # Menu transitions and touch joystick must remain responsive across UI states.
    game.set("screen_state", 0)
    game.call("_handle_menu_input", (game.get("menu_settings_rect") as Rect2).get_center())
    if not _expect(int(game.get("screen_state")) == 2, "Main-menu settings button should open the settings screen"): return
    game.call("_handle_menu_input", (game.get("menu_back_rect") as Rect2).get_center())
    if not _expect(int(game.get("screen_state")) == 0, "Settings back button should return to the main menu"): return
    game.call("_handle_menu_input", (game.get("menu_about_rect") as Rect2).get_center())
    if not _expect(int(game.get("screen_state")) == 3, "About button should open the about screen"): return
    game.call("_handle_menu_input", (game.get("menu_back_rect") as Rect2).get_center())
    if not _expect(int(game.get("screen_state")) == 0, "About back button should return to the main menu"): return
    game.set("screen_state", 4)
    game.call("_handle_menu_input", (game.get("menu_start_rect") as Rect2).get_center())
    if not _expect(int(game.get("screen_state")) == 1, "Resume button should leave the paused state and return to gameplay"): return
    game.call("_update_joystick", game.get("joystick_center") + Vector2(116, 0))
    if not _expect(is_equal_approx((game.get("touch_move") as Vector2).x, 1.0) and is_equal_approx((game.get("touch_move") as Vector2).y, 0.0), "Touch joystick should normalize an over-range drag to unit horizontal input"): return
    game.call("_update_joystick", game.get("joystick_center"))
    if not _expect((game.get("touch_move") as Vector2).length() < 0.001, "Touch joystick should return to neutral at its center"): return

    # Exercise the real frame-driven day rollover, not only its helper methods.
    game.set("screen_state", 1)
    game.set("day", 1)
    game.set("completed_days", 0)
    game.set("clock", 19.99)
    game.set("animal_happiness", 55)
    game.set("animals_petted_today", false)
    game.set("daily_earned", 1200)
    game.set("daily_reward_claimed", true)
    game.set("daily_goal", 3000)
    game.set("buildings_owned", [])
    game.set("animal_timer", 0.0)
    game.set("auto_save_timer", 0.0)
    game.call("_process", 1.0)
    if not _expect(int(game.get("day")) == 2, "Crossing the evening clock boundary should advance the in-game day"): return
    if not _expect(int(game.get("completed_days")) == 1, "A day rollover should increment completed-day statistics exactly once"): return
    if not _expect(is_equal_approx(float(game.get("clock")), 6.0), "A new day should restart the clock at six in the morning"): return
    if not _expect(int(game.get("animal_happiness")) == 47, "Skipping animal care should apply the daily happiness penalty at rollover"): return
    if not _expect(not bool(game.get("animals_petted_today")), "Daily animal-care state should reset after rollover"): return
    if not _expect(int(game.get("daily_earned")) == 0 and not bool(game.get("daily_reward_claimed")), "Daily earnings and reward-claim state should reset together"): return
    if not _expect(int(game.get("daily_goal")) == 3500, "The next day's sales goal should increase by five hundred"): return
    if not _expect(int(game.get("weather_state")) == 1, "Day rollover should select the deterministic weather for the new day"): return

    # House progression, warehouse transactions, seasonal prices and animated sleep.
    game.set("screen_state", 1)
    game.set("house_level", 1)
    game.set("money", 100000)
    game.set("diamonds", 20)
    game.set("player_pos", Vector2(-4, -2))
    game.call("_handle_game_pointer", (game.get("action_button_rect") as Rect2).get_center())
    if not _expect(int(game.get("active_panel")) == 5, "Near-house action should open the house panel"): return
    game.call("_handle_panel_input", (game.get("house_enter_rect") as Rect2).get_center())
    if not _expect(bool(game.get("house_inside")), "House panel entry button should enter the interior"): return
    game.set("house_inside", false)
    game.set("active_panel", 0)
    game.call("_upgrade_house")
    if not _expect(int(game.get("house_level")) == 2, "First house upgrade should reach level two"): return
    game.call("_upgrade_house")
    if not _expect(int(game.get("house_level")) == 3, "Second house upgrade should reach level three"): return
    game.set("player_pos", Vector2(3, -2))
    game.set("truck_pos", Vector2(3, 1)) # Deliberately park the pickup close to the warehouse.
    game.call("_handle_game_pointer", (game.get("action_button_rect") as Rect2).get_center())
    if not _expect(int(game.get("active_panel")) == 6, "Warehouse should unlock and open only after house level three"): return
    game.set("harvest_stock", {"wheat":8,"corn":0,"pumpkin":0,"turnip":0})
    game.set("harvest", 8)
    game.set("warehouse_stock", {"wheat":0,"corn":0,"pumpkin":0,"turnip":0})
    game.call("_handle_panel_input", Vector2(690, 304))
    if not _expect(int((game.get("warehouse_stock") as Dictionary)["wheat"]) == 8 and int(game.get("harvest")) == 0, "Depositing produce should transfer stock from backpack into warehouse"): return
    game.call("_warehouse_withdraw", "wheat")
    if not _expect(int((game.get("warehouse_stock") as Dictionary)["wheat"]) == 0 and int(game.get("harvest")) == 8, "Withdrawing produce should return stock to the backpack"): return

    # Stored crops have independent expiry clocks and clear staged warnings.
    game.set("day", 1)
    game.set("harvest_stock", {"wheat":0,"corn":3,"pumpkin":0,"turnip":0})
    game.set("harvest", 3)
    game.call("_warehouse_deposit", "corn")
    var corn_batches: Array = (game.get("warehouse_batches") as Dictionary)["corn"]
    if not _expect(corn_batches.size() == 1 and int(corn_batches[0]["expiry_day"]) == 22, "Corn stored on day one should expire after its 21-day shelf life"): return
    var corn_expiry: Dictionary = game.call("_warehouse_expiry_info", "corn")
    if not _expect(int(corn_expiry["days_left"]) == 21 and is_equal_approx(float(corn_expiry["freshness"]), 1.0), "Warehouse should show the full remaining shelf life and freshness for a new batch"): return
    game.set("day", 15)
    game.call("_advance_warehouse_spoilage")
    corn_batches = (game.get("warehouse_batches") as Dictionary)["corn"]
    if not _expect(bool(corn_batches[0]["warned_7"]) and str(game.get("message")).contains("7 روز"), "Player should receive a clear seven-day spoilage warning"): return
    game.set("day", 19)
    game.call("_advance_warehouse_spoilage")
    corn_batches = (game.get("warehouse_batches") as Dictionary)["corn"]
    if not _expect(bool(corn_batches[0]["warned_3"]) and str(game.get("message")).contains("3 روز"), "Player should receive a serious three-day spoilage warning"): return
    game.set("day", 21)
    game.call("_advance_warehouse_spoilage")
    corn_batches = (game.get("warehouse_batches") as Dictionary)["corn"]
    if not _expect(bool(corn_batches[0]["warned_1"]) and str(game.get("message")).contains("فردا فاسد"), "Player should receive a final one-day spoilage warning"): return
    game.set("day", 22)
    game.call("_advance_warehouse_spoilage")
    if not _expect(int((game.get("warehouse_stock") as Dictionary)["corn"]) == 0 and ((game.get("warehouse_batches") as Dictionary)["corn"] as Array).is_empty(), "Expired corn should be removed from both warehouse stock and its batch ledger"): return
    game.set("day", 1)
    var spring_price := int(game.call("_crop_market_value", "wheat", 1))
    game.set("day", 22)
    var winter_price := int(game.call("_crop_market_value", "wheat", 1))
    if not _expect(winter_price > spring_price, "Stored wheat should have a higher market value in winter than spring"): return
    if not _expect((game.get("village_npcs") as Array).size() >= 2, "The village should include additional scheduled NPCs"): return
    var engine_player := game.get("engine_audio_player") as AudioStreamPlayer
    if not _expect(engine_player != null and engine_player.stream is AudioStreamGenerator, "The pickup should have a procedural engine audio stream"): return
    game.set("day", 21)
    game.set("clock", 15.0)
    game.set("house_inside", true)
    game.set("sleeping", false)
    game.call("_sleep_until_morning")
    if not _expect(bool(game.get("sleeping")) and int(game.get("day")) == 21, "Sleep should animate before advancing the day"): return
    game.call("_process", 2.0)
    if not _expect(not bool(game.get("sleeping")) and not bool(game.get("house_inside")), "Sleep animation should finish and wake the player outside the interior"): return
    if not _expect(int(game.get("day")) == 22 and is_equal_approx(float(game.get("clock")), 8.0), "Waking should advance one day and set the clock to exactly 08:00"): return
    var final_save_file := FileAccess.open("user://rural_life_save.json", FileAccess.READ)
    if not _expect(final_save_file != null, "House and warehouse actions should persist a save file"): return
    var final_save = JSON.parse_string(final_save_file.get_as_text())
    final_save_file.close()
    if not _expect(int(final_save.get("house_level", 0)) == 3 and int(final_save.get("warehouse_level", 0)) == 1 and int(final_save["warehouse_stock"].get("wheat", -1)) == 0, "House level and warehouse stock should persist in the save"): return

    print("ABADI regression tests passed: existing gameplay plus house progression, warehouse stock transfers, seasonal crop prices, sleep animation, day rollover and persistence.")
    quit(0)


func _expect(condition: bool, message: String) -> bool:
    if condition:
        return true
    push_error("ABADI TEST FAILED: " + message)
    quit(1)
    return false
