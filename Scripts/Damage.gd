extends Resource
class_name Damage

# Attack IDs
@export_enum(
	"lightNeutral",
	"heavyNeutral",
	"lightAir",
	"heavyAir",
	"lightSide",
	"heavySide"
)
var attack_id : String = "light"

# Hitbox Names
@export_enum(
	"HitBoxlNeutral",
	"HitBoxhNeutral",
	"HitBoxlAir",
	"HitBoxhAir",
	"HitBoxlSide",
	"HitBoxhSide"
)
var hitbox_name : String = "HitBoxlNeutral"

# Animation
@export_enum(
	"lightNeutral",
	"heavyNeutral",
	"lightAir",
	"heavyAir",
	"lightSide",
	"heavySide"
)
var animation : String = "light"

# Attack Stats
@export var amount : float # Damage
@export var stunTime : float # Stun Duration
@export var knock_x : float # Knockback along X
@export var knock_y : float # Knockback along Y
@export var velocity_x : float = 1.0 # Velocity of Attacker along X
@export var velocity_y : float # Velocity of Attacker along Y

# Attack Properties
@export var gravity_enabled : bool
@export var lock_movement : bool
@export var lock_direction : bool

# HitBox Active Frames 
@export var active_start : int
@export var active_end : int
