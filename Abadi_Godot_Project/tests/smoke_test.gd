extends SceneTree

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    assert(packed != null, "Main scene must load")
    var game := packed.instantiate()
    get_root().add_child(game)
    await process_frame

    game.set("intro_active", false)
    game.set("screen_state", 1)
    game.call("_handle_game_pointer", Vector2(345, 663))
    assert(int(game.get("active_panel")) == 1, "Backpack button should open inventory")

    game.call("_handle_panel_input", Vector2(490, 663))
    assert(int(game.get("active_panel")) == 2, "Village tab should switch to shop")

    game.call("_handle_panel_input", Vector2(921, 164))
    assert(int(game.get("active_panel")) == 0, "Close button should dismiss the panel")

    game.set("player_pos", game.get("villager_pos"))
    game.call("_handle_game_pointer", Vector2(1170, 658))
    assert(str(game.get("message")).begins_with("حاج رضا:"), "Action near NPC should start a dialogue")

    game.set("active_panel", 3)
    game.call("_handle_panel_input", Vector2(760, 557))
    assert(bool(game.get("show_help")), "Journal help tab should open help content")

    game.set("chickens", 1)
    game.set("cows", 1)
    game.set("animal_happiness", 40)
    game.set("animals_petted_today", false)
    game.call("_care_for_animals")
    assert(int(game.get("animal_happiness")) == 55, "Daily animal care should raise happiness by 15")
    assert(bool(game.get("animals_petted_today")), "Animal care should be limited to once per day")
    game.call("_care_for_animals")
    assert(int(game.get("animal_happiness")) == 55, "Repeated care on the same day must not stack")

    game.set("day", 1)
    assert(int(game.call("_season_index")) == 0, "Day 1 should be spring")
    assert(str(game.call("_season_name")) == "بهار", "Spring label should be Persian")
    assert(is_equal_approx(float(game.call("_season_growth_multiplier")), 1.20), "Spring growth multiplier should be 1.20")
    game.set("day", 8)
    assert(int(game.call("_season_index")) == 1, "Day 8 should be summer")
    game.set("day", 15)
    assert(int(game.call("_season_index")) == 2, "Day 15 should be autumn")
    game.set("day", 22)
    assert(int(game.call("_season_index")) == 3, "Day 22 should be winter")
    assert(is_equal_approx(float(game.call("_season_growth_multiplier")), 0.55), "Winter growth should slow without a greenhouse")
    game.set("day", 29)
    assert(int(game.call("_season_year")) == 2, "Day 29 should start year two")
    assert(int(game.call("_season_index")) == 0, "Day 29 should return to spring")
    game.set("day", 1)
    game.set("market_price", 100)
    game.call("_on_season_changed")
    assert(int(game.get("market_price")) == 112, "Spring transition should apply its market adjustment")

    print("ABADI interaction, animal-care and four-season smoke tests passed.")
    quit(0)
