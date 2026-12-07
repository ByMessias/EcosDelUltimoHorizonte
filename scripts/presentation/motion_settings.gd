extends Resource
@export var reduced_flashes: bool = false
## Ajustes exclusivamente visuales. F8 cambia reduced_motion durante la sesión.
@export_range(0.0, 1.5) var intensity: float = 1.0
@export var reduced_motion: bool = false
@export_range(0, 5) var afterimage_limit: int = 3
@export_range(0, 64) var particle_limit: int = 32
@export var hero_color: Color = Color("#8ae0ce")
@export var heavy_color: Color = Color("#f6cc72")
@export var enemy_color: Color = Color("#e29c79")
