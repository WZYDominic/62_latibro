extends Resource

class_name Damage

@export var amount : float
@export var stunTime : float
@export var knock_x : float
@export var knock_y : float
@export_enum("light", "heavy", "lightAir", "heavyAir", "lightSide", "heavySide") var type : String = "light"
