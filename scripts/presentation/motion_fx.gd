extends RefCounted
## Partículas en coordenadas de mundo: no arrastran el impacto al moverse el actor.
## Sin nodos, colisiones, aleatoriedad global ni escrituras en el juego.
var settings = preload("res://resources/motion_settings.tres")
var particles: Array[Dictionary] = []
var rings: Array[Dictionary] = []

func burst(at: Vector2, color: Color, heavy: bool = false, dust: bool = false) -> void:
	var count := 4 if settings.reduced_motion else (12 if heavy else 7)
	count = int(count * settings.intensity)
	for i in range(count):
		if particles.size() >= settings.particle_limit:
			break
		var angle := -PI * (0.12 + 0.76 * float(i) / maxf(1, count - 1)) if dust else i * 2.399963
		var speed := (12.0 if dust else 30.0) + (i % 4) * (3.0 if settings.reduced_motion else 7.0)
		particles.append({"at": at, "velocity": Vector2.from_angle(angle) * speed,
			"age": 0.0, "life": 0.24 + (i % 3) * 0.055, "color": color,
			"dust": dust, "size": 1.0 if dust else (1.6 if heavy else 1.1)})
	if heavy and rings.size() < 3 and not settings.reduced_motion and not settings.reduced_flashes and settings.intensity > 0:
		rings.append({"at": at, "age": 0.0, "color": color})

func tick(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p.age += delta
		if p.age >= p.life:
			particles.remove_at(i)
			continue
		p.at += p.velocity * delta
		p.velocity.y += (24 if p.dust else 65) * delta
	for i in range(rings.size() - 1, -1, -1):
		rings[i].age += delta
		if rings[i].age >= 0.25:
			rings.remove_at(i)

func clear() -> void:
	particles.clear()
	rings.clear()

func draw(canvas: Node2D) -> void:
	for p in particles:
		var color: Color = p.color
		if settings.reduced_flashes: color.a*=0.35
		color.a *= 1.0 - p.age / p.life
		var at: Vector2 = canvas.to_local(p.at)
		if p.dust:
			canvas.draw_line(at, at + Vector2(3, 0), color, 1)
		else:
			canvas.draw_line(at, at - p.velocity.normalized() * p.size * 2, color, 1)
	for ring in rings:
		var progress: float = ring.age / 0.25
		var center := canvas.to_local(ring.at)
		canvas.draw_arc(center, 3 + progress * 15, 0, TAU, 24,
			Color(ring.color, (1 - progress) * 0.6), 1)
		if progress < 0.5:
			for axis in [Vector2(1, -0.35), Vector2(0.35, 1)]:
				var extent: Vector2 = axis * (1 - progress * 2) * 7
				canvas.draw_line(center - extent, center + extent, Color("#fff0cb"), 1)
