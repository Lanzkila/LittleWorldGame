extends Area3D

@export var display_name: String = "Sign"
@export_multiline var interaction_description: String = "Nothing to read yet."

func _ready() -> void:
    add_to_group("interactable")
    monitoring = true
    monitorable = true

func get_interaction_prompt() -> String:
    return display_name

func interact() -> String:
    return interaction_description
