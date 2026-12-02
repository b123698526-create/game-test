extends Resource

@export var spell_name: String = "Fireball"
@export_range(0.05, 10.0, 0.05) var cooldown: float = 0.8
@export_range(1, 1000) var damage: int = 20
@export_range(10.0, 300.0) var projectile_speed: float = 180.0
@export_range(0.1, 10.0) var projectile_lifetime: float = 2.0
