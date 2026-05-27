extends Resource

class_name Damage

@export var amount : float # Damage
@export var stunTime : float # Stun Duration
@export var knock_x : float # Knockback along X
@export var knock_y : float # Knockback along Y
@export var move_x : float # How the Attacker Moves along X
@export var move_y : float # How the Attacker Moves along Y

# Types of Attacks
@export_enum("light", "heavy", "lightAir", "heavyAir", "lightSide", "heavySide") var type : String = "light"
