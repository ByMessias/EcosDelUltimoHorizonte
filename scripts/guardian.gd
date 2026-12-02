extends "res://scripts/encounter_enemy.gd"
var armored: bool = true
var block_flash: float = 0

func _init() -> void:
	role = "guardian"
	settings = preload("res://resources/guardian_settings.tres")

func tick(delta: float) -> void:
	block_flash = maxf(0,block_flash-delta)
	super.tick(delta)

func receive_attack(amount: float, charged: bool, attacker: Node2D) -> bool:
	if state==State.DEAD or amount<=0:
		return false
	var frontal := is_instance_valid(attacker) and (attacker.global_position.x-global_position.x)*facing>=0
	var rupture: bool = charged and sector != null and sector.has_h1()
	if armored and frontal and not rupture:
		if block_flash <= 0 and has_node("Presentation"):
			$Presentation.feedback("block")
		block_flash = 0.18
		queue_redraw()
		return false
	if armored and rupture:
		armored = false
		block_flash = 0
	return super.receive_hit(amount,charged)

func receive_hit(amount: float, charged: bool) -> bool:
	return receive_attack(amount,charged,player)

func _draw() -> void:
	if state==State.ATTACK:
		var tip := Vector2(facing*(settings.width/2+settings.melee_range),-14)
		draw_line(Vector2(facing*11,-14),tip,Color(0.71,0.91,0.87,0.22),5)
		draw_line(Vector2(facing*11,-14),tip,Color("#b5e7df"),2)
		draw_line(tip,tip+Vector2(-facing*4,-3),Color("#b5e7df"),1)
		draw_line(tip,tip+Vector2(-facing*4,3),Color("#b5e7df"),1)
	if block_flash>0:
		draw_arc(Vector2(facing*10,-17),12,-PI/2 if facing>0 else PI/2,PI/2 if facing>0 else PI*1.5,16,Color("#eac58b"),2)
