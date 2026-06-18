extends Resource
class_name Damage

# Attack IDs
@export_enum(
	"lightNeutral",
	"lightDown",
	"lightSide",
	"lightAir",
	"lightDownAir",
	"lightSideAir",
	"heavyNeutral",
	"heavyDown",
	"heavySide",
	"heavyAir",
	"heavyDownAir"
)
var attack_id : String = "lightNeutral"

# Animation
@export_enum(
	"lightNeutral",
	"lightDown",
	"lightSide",
	"lightAir",
	"lightDownAir",
	"lightSideAir",
	"heavyNeutral",
	"heavyDown",
	"heavySide",
	"heavyAir",
	"heavyDownAir"
)
var animation : String = "lightNeutral"

# Attack Stats
@export var amount : float # Damage
@export var stunTime : float # Stun Duration
@export var knock_x : float # Knockback along X
@export var knock_y : float # Knockback along Y
@export var knock_scaling: float = 1.0 # 0.0 -> fixed, 1.0 -> full scaling, >1.0 -> extra scaling 

# Movement of Attacker
@export var move_x : Curve
@export var move_y : Curve

# Attack Properties
@export var lock_movement : bool


#@export var gravity_enabled : bool

## Hitbox Names
#@export_enum(
	#"HitBoxlNeutral",
	#"HitBoxhNeutral",
	#"HitBoxlAir",
	#"HitBoxhAir",
	#"HitBoxlSide",
	#"HitBoxhSide"
#)
#var hitbox_name : String = "HitBoxlNeutral"

# HitBox Active Frames 
#@export var active_start : int
#@export var active_end : int
