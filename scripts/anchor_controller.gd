extends RefCounted
## Extensión acotada sobre Echo existente, sin duplicar plataformas o colisiones.
var manager
var platform = null
var candidate = null
var held_time: float = 0.0
var finish_after_tick: bool = false
var reason: String = ""

func _init(echo_manager) -> void:
	manager = echo_manager

func input_step(delta: float, pressed: bool, held: bool) -> void:
	if pressed:
		if manager.anchor_toggle and platform != null:
			stop("Ancla liberada.", false)
			candidate = null
			return
		candidate = manager.target
		held_time = 0
		if candidate != null and candidate.state < candidate.State.ACTIVE:
			manager.request(candidate)
		if manager.anchor_toggle:
			begin(candidate)
	if manager.anchor_toggle:
		return
	if not held:
		candidate = null
		held_time = 0
		if platform != null:
			stop("Ancla liberada.", false)
	elif platform == null and candidate != null:
		held_time += delta
		if held_time >= manager.settings.anchor_hold_delay:
			begin(candidate)

func begin(target) -> bool:
	if not manager.anchor_unlocked or not is_instance_valid(target) or not manager.eligible(target):
		return false
	if target.state < target.State.ACTIVE or target.anchor_exiting or target.anchor_extension >= manager.settings.anchor_extra:
		return false
	if not target.powered and manager.energy<=0:
		manager.message = "Ancla sin Resonancia: usa un terminal alimentado."
		return false
	if platform != null and platform != target:
		stop("Ancla transferida.", false)
	platform = target
	platform.anchored = true
	finish_after_tick = false
	reason = ""
	manager.message = "Ancla conectada · terminal sin coste." if target.powered else "Ancla conectada · 5 RES/s."
	return true

func advance(delta: float) -> void:
	if not is_instance_valid(platform):
		platform = null
		return
	var origin: Vector2 = manager.player.global_position+Vector2(0,-12)
	if origin.distance_to(platform.global_position)>manager.settings.anchor_reach:
		stop("Ancla rota por distancia · salida 0,5 s.",true)
		return
	var ray := PhysicsRayQueryParameters2D.create(origin,platform.global_position,1,[platform.get_rid()])
	ray.hit_from_inside = true
	if not manager.get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
		stop("Conexión obstruida · salida 0,5 s.",true)
		return
	if platform.state < platform.State.ACTIVE:
		stop("Eco extinguido.",false)
		return
	var extension := minf(delta,manager.settings.anchor_extra-platform.anchor_extension)
	if not platform.powered:
		extension = minf(extension,manager.energy/manager.settings.anchor_cost)
		manager.energy -= extension*manager.settings.anchor_cost
	platform.remaining += extension
	platform.anchor_extension += extension
	if not platform.powered and (extension<delta or manager.energy<=0):
		stop("Resonancia agotada · salida 0,5 s.",true)
	elif platform.anchor_extension>=manager.settings.anchor_extra:
		finish_after_tick = true

func connection_valid() -> bool:
	if not is_instance_valid(platform) or not platform.anchored or platform.state<platform.State.ACTIVE:
		return false
	var origin: Vector2 = manager.player.global_position+Vector2(0,-12)
	if origin.distance_to(platform.global_position)>manager.settings.anchor_reach:
		return false
	var ray := PhysicsRayQueryParameters2D.create(origin,platform.global_position,1,[platform.get_rid()])
	ray.hit_from_inside = true
	return manager.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func after_tick() -> void:
	if finish_after_tick:
		finish_after_tick = false
		stop("Extensión máxima alcanzada; el Eco conserva su tiempo restante.",false)

func stop(message: String, forced: bool) -> void:
	if is_instance_valid(platform):
		platform.anchored = false
		if forced:
			platform.remaining = manager.settings.anchor_exit
			platform.state = platform.State.WARNING
			platform.anchor_exiting = true
		manager.message = message
	platform = null
	finish_after_tick = false
	reason = message

func on_damage() -> void:
	if platform != null:
		stop("Ancla rota por daño · salida 0,5 s.",true)
	candidate = null

func clear() -> void:
	stop("",false)
	candidate = null
	held_time = 0
