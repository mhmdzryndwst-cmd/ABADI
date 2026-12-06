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

    print("ABADI interaction smoke tests passed.")
    quit(0)
