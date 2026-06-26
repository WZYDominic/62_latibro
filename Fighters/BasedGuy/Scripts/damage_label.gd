extends Label

@onready var damage_label: Label = $"."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player = get_parent()
	
	damage_label.text = "P" + str(player.player_id)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player = get_parent()
	
	damage_label.text = "P" + str(player.player_id) # + "\n" + player.State.keys()[player.current_state]
