extends Resource
class_name CombatSettings

@export var max_health: float = 100.0
@export var max_energy: float = 100.0
@export var first_damage: float = 10.0
@export var second_damage: float = 15.0
@export var charged_damage: float = 25.0
@export var charge_time: float = 0.6
@export var damage_grace: float = 0.8
@export var heal_amount: float = 30.0
@export var heal_cost: float = 40.0
@export var heal_time: float = 0.9
@export var hit_energy: float = 8.0
@export var regen_delay: float = 4.0
@export var regen_speed: float = 3.0
@export var regen_cap: float = 30.0
@export var attack_recovery: float = 0.26
@export var combo_window: float = 0.5
@export var attack_size := Vector2(30, 24)
