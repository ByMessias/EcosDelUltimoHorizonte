extends "res://scripts/encounter_enemy.gd"
var draining: bool = false
var attack_kind: String = "drain"
var drained_total: float = 0
var beam_clock: float = 0

func _init() -> void:
	role = "devorador"
	settings = preload("res://resources/devorador_settings.tres")

func tick(delta: float) -> void:
	beam_clock += delta
	super.tick(delta)

func ready_to_attack() -> bool:
	return sees_player(settings.drain_reach)

func begin_attack() -> void:
	attack_kind = "melee" if gap_to_player()<=settings.melee_range and absf(player.global_position.y-global_position.y)<28 else "drain"
	super.begin_attack()

func attack_duration() -> float:
	return settings.drain_duration if attack_kind=="drain" else settings.active_time

func attack_step(delta: float) -> void:
	if attack_kind=="melee":
		if gap_to_player()<=settings.melee_range:
			melee_hit()
		return
	if not sees_player(settings.drain_reach) or player.dodge_left>0:
		recover()
		return
	var combat = player.get_node_or_null("Combat")
	if combat==null or combat.dead:
		recover()
		return
	draining = true
	var amount := minf(combat.energy,settings.drain_rate*minf(delta,remaining))
	combat.energy = maxf(0,combat.energy-amount)
	drained_total += amount

func recover() -> void:
	draining = false
	super.recover()

func receive_attack(amount: float, _charged: bool, _attacker: Node2D) -> bool:
	# Todo golpe físico válido interrumpe el vínculo, no solo el cargado.
	draining = false
	return super.receive_hit(amount,true)

func receive_hit(amount: float, _charged: bool) -> bool:
	return receive_attack(amount,false,player)

func _draw() -> void:
	if not is_instance_valid(player):
		return
	if state==State.TELEGRAPH and attack_kind=="drain" and sees_player(settings.drain_reach):
		draw_line(Vector2(0,-18),to_local(player.global_position+Vector2(0,-12)),Color(settings.drain_color,0.35),1)
	if state==State.ATTACK and attack_kind=="melee":
		var angle: float = 0.0 if facing>0 else PI
		draw_arc(Vector2(0,-12),settings.width/2+settings.melee_range,angle-PI/6,angle+PI/6,12,Color("#88e6db"),2)
	if draining and state==State.ATTACK and sees_player(settings.drain_reach):
		var start := Vector2(0,-18)
		var end := to_local(player.global_position+Vector2(0,-12))
		var reduced: bool = preload("res://resources/motion_settings.tres").reduced_motion
		if not reduced:
			draw_line(start,end,Color(settings.drain_color,0.16),5)
		draw_line(start,end,settings.drain_color,2)
		for i in range(2 if reduced else 4):
			var packet := end.lerp(start,fmod(beam_clock*1.5+i/3.0,1))
			draw_rect(Rect2(packet-Vector2.ONE,Vector2(2,2)),Color("#fff0cb"))
