extends "res://scripts/nero.gd"
## Propuesta de silueta original en cuadrícula. No cambia el controlador.
const PIXELS: Array[String] = [
	"......oooo......", ".....ohhhho.....", "....ohhhhhho....",
	"....ohhsssho....", "....ohsscsso....", ".....osssso.....",
	"....oeeeeeeo....", "..ooeeeeeooo....", ".oeeeoCCCo......",
	".oeooCLLCoo.....", "..ooCCLLCso.....", "...oCCLLCsso....",
	"...oCCLLCCso....", "..ooCCLLCCoo....", "..oCCCLLCCCo....",
	"..oCCCLLCCCo....", "..oCCCLLCCCo....", ".oCCCCLLCCCCo...",
	".oooooLLooooo...", "....oLooLo......", "....oLooLo......",
	"....oLooLo......", "...oLLoLLoo.....", "...oooooooo....."
]
var phase: float = 0.0
var palette: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/art_review_palette.json"))

func _process(delta: float) -> void:
	phase += delta
	queue_redraw()

func _draw() -> void:
	if has_node("Presentation"):
		return
	var colors := {"o": palette.ink, "h": palette.deep, "s": palette.skin,
		"c": palette.echo, "e": palette.echo, "C": palette.cloak, "L": palette.cloth_light}
	var moving := absf(velocity.x) > 5.0 and is_on_floor()
	var stride := int(phase * 10.0) % 2
	for y in range(PIXELS.size()):
		for x in range(16):
			var key := PIXELS[y].substr(x, 1)
			if not colors.has(key):
				continue
			var px := x - 8 if facing > 0.0 else 7 - x
			if moving and y >= 19:
				px += (1 if x < 8 else -1) * (1 if stride == 0 else -1)
			var color := Color(str(colors[key]))
			if dodge_left > 0.0 and key == "e":
				color = Color(str(palette.amber))
			draw_rect(Rect2(px, y - 24, 1, 1), color)
