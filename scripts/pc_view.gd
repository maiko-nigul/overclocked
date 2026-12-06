extends Control
## Draws the inside of the PC case. Every installed part is visible and its
## look changes with the tier. Fans spin faster when the PC is hot, and the
## case shows heat, overclock, rush order, dust and crash effects.
## Everything is drawn in code (no image files). Size: 860 x 820.

const TIER_ACCENT := [
	Color(0.62, 0.65, 0.70),  # stock
	Color(0.35, 0.90, 0.50),  # T1 green
	Color(0.35, 0.70, 1.00),  # T2 blue
	Color(1.00, 0.78, 0.25),  # T3 gold
]
const WINDOW := Rect2(40, 60, 780, 720)
const BOARD := Rect2(70, 80, 540, 540)
const CPU_POS := Vector2(240, 230)
const RADIATOR := Rect2(660, 350, 130, 280)
const FAN_A := Vector2(725, 420)
const FAN_B := Vector2(725, 560)

var game                # main.gd (untyped: the view reads its state dynamically)
var spin := 0.0         # fan angle in radians
var time := 0.0
var dust_specks := []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 160:
		dust_specks.append([Vector2(rng.randf_range(50.0, 810.0), rng.randf_range(70.0, 630.0)), rng.randf_range(1.5, 4.0)])


func _process(delta: float) -> void:
	time += delta
	if game != null and game.crash_left <= 0.0:
		var speed := 5.0 + 12.0 * clampf((game.heat - 35.0) / 100.0, 0.0, 1.0)
		if game.overclock_left > 0.0:
			speed *= 1.8
		spin = fmod(spin + speed * delta, TAU)
	queue_redraw()


## Short squash when the player clicks the case.
func pulse() -> void:
	pivot_offset = size / 2.0
	scale = Vector2(0.985, 0.985)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2.ONE, 0.12)


func _draw() -> void:
	if game == null:
		return
	var font := ThemeDB.fallback_font

	# case shell and dark glass window
	draw_rect(Rect2(20, 20, 820, 780), Color(0.15, 0.16, 0.19))
	draw_rect(Rect2(20, 20, 820, 780), Color(0.32, 0.35, 0.42), false, 4.0)
	draw_rect(WINDOW, Color(0.04, 0.05, 0.07))

	_draw_board()
	_draw_case_fans(font)
	_draw_storage(font)
	_draw_ram(font)
	_draw_cpu(font)
	_draw_gpu(font)
	_draw_psu(font)
	_draw_effects(font)

	# glass reflection
	draw_colored_polygon(PackedVector2Array([
		Vector2(40, 60), Vector2(300, 60), Vector2(40, 400)]), Color(1, 1, 1, 0.035))


# ---------- parts ----------

func _draw_board() -> void:
	draw_rect(BOARD, Color(0.07, 0.15, 0.11))
	for i in 12:
		var y := BOARD.position.y + 22.0 + i * 44.0
		draw_line(Vector2(BOARD.position.x + 12, y), Vector2(BOARD.end.x - 12, y + 10), Color(0.11, 0.24, 0.17), 2.0)
	draw_rect(BOARD, Color(0.16, 0.32, 0.23), false, 2.0)
	# chipset heatsink
	draw_rect(Rect2(470, 520, 90, 70), Color(0.22, 0.24, 0.28))


func _draw_cpu(font: Font) -> void:
	var t: int = game.tiers["CPU"]
	var c := CPU_POS
	draw_rect(Rect2(c - Vector2(62, 62), Vector2(124, 124)), Color(0.18, 0.2, 0.22))
	var lid: Color = Color(0.72, 0.74, 0.78) if t < 3 else Color(0.85, 0.75, 0.45)
	draw_rect(Rect2(c - Vector2(44, 44), Vector2(88, 88)), lid)

	var ct: int = game.tiers["Cooling"]
	match ct:
		0:
			_draw_fan(c, 42, TIER_ACCENT[0])
		1:
			for i in 9:
				draw_rect(Rect2(c.x - 70 + i * 16, c.y - 78, 6, 156), Color(0.7, 0.72, 0.76))
			_draw_fan(c, 60, TIER_ACCENT[1])
		2:
			var tube := Color(0.09, 0.09, 0.1)
			draw_line(c + Vector2(40, -12), Vector2(RADIATOR.position.x, RADIATOR.position.y + 40), tube, 12.0)
			draw_line(c + Vector2(40, 18), Vector2(RADIATOR.position.x, RADIATOR.position.y + 120), tube, 12.0)
			draw_circle(c, 52, Color(0.1, 0.1, 0.12))
			draw_arc(c, 45, 0.0, TAU, 48, _breathe(TIER_ACCENT[2]), 6.0)
			draw_string(font, c + Vector2(-52, 6), "FREEZR", HORIZONTAL_ALIGNMENT_CENTER, 104, 18, Color(0.8, 0.9, 1.0))
		3:
			draw_circle(c, 78, Color(0.7, 0.9, 1.0, 0.18 + 0.06 * sin(time * 2.0)))
			draw_rect(Rect2(c - Vector2(50, 50), Vector2(100, 100)), Color(0.85, 0.95, 1.0))
			draw_rect(Rect2(c - Vector2(50, 50), Vector2(100, 100)), Color(0.4, 0.8, 1.0), false, 4.0)
			for i in 6:
				var a := i * TAU / 6.0 + 0.3
				draw_line(c + Vector2.from_angle(a) * 55, c + Vector2.from_angle(a) * 82, Color(0.8, 0.95, 1.0, 0.8), 3.0)
			draw_string(font, c + Vector2(-50, 7), "CRYO", HORIZONTAL_ALIGNMENT_CENTER, 100, 22, Color(0.1, 0.35, 0.6))

	_tag(font, Vector2(100, 335), "CPU", t)
	_tag(font, Vector2(100, 358), "Cooling", ct)


func _draw_ram(font: Font) -> void:
	var t: int = game.tiers["RAM"]
	var sticks: int = [1, 1, 2, 4][t]
	for i in 4:
		var x := 372.0 + i * 26.0
		draw_rect(Rect2(x - 2, 132, 18, 200), Color(0.09, 0.09, 0.11))
		if i >= sticks:
			continue
		var body: Color = Color(0.18, 0.45, 0.28) if t <= 1 else Color(0.16, 0.18, 0.24)
		draw_rect(Rect2(x, 136, 14, 192), body)
		for k in 6:
			draw_rect(Rect2(x + 3, 150 + k * 28, 8, 18), Color(0.07, 0.07, 0.08))
		if t == 3:
			draw_rect(Rect2(x, 128, 14, 10), _rainbow(i * 0.12))
		elif t == 2:
			draw_rect(Rect2(x, 130, 14, 6), TIER_ACCENT[2])
	_tag(font, Vector2(362, 118), "RAM", t)


func _draw_gpu(font: Font) -> void:
	var t: int = game.tiers["GPU"]
	draw_rect(Rect2(90, 470, 470, 12), Color(0.09, 0.09, 0.11))   # PCIe slot
	if t == 0:
		_tag(font, Vector2(90, 510), "GPU", 0, "empty slot")
		return
	var w: float = [0.0, 280.0, 400.0, 500.0][t]
	var h: float = [0.0, 80.0, 100.0, 120.0][t]
	var card := Rect2(90, 420, w, h)
	var shroud: Color = [Color(),Color(0.3, 0.31, 0.34), Color(0.12, 0.12, 0.14), Color(0.08, 0.08, 0.09)][t]
	draw_rect(card, shroud)
	draw_rect(card, Color(0.45, 0.47, 0.52), false, 2.0)
	if t == 3:
		draw_rect(Rect2(card.position, Vector2(w, 6)), _rainbow(0.0))
	elif t == 2:
		draw_rect(Rect2(card.position, Vector2(w, 4)), Color(0.75, 0.77, 0.8))
	var r := h * 0.38
	for k in t:
		var cx := card.position.x + w * (k + 0.5) / t
		_draw_fan(Vector2(cx, card.position.y + h / 2.0), r, TIER_ACCENT[t], k % 2 == 1)
	_tag(font, Vector2(90, card.end.y + 24), "GPU", t)


func _draw_storage(font: Font) -> void:
	var t: int = game.tiers["Storage"]
	var cage := Rect2(640, 90, 180, 230)
	draw_rect(cage, Color(0.1, 0.11, 0.13))
	draw_rect(cage, Color(0.3, 0.32, 0.36), false, 2.0)
	match t:
		0:
			draw_rect(Rect2(655, 110, 150, 95), Color(0.55, 0.56, 0.58))
			draw_circle(Vector2(710, 157), 34, Color(0.68, 0.69, 0.72))
			draw_circle(Vector2(710, 157), 6, Color(0.3, 0.3, 0.32))
		1, 2:
			draw_rect(Rect2(660, 120, 140, 70), Color(0.14, 0.2, 0.4))
			draw_string(font, Vector2(660, 162), "SSD", HORIZONTAL_ALIGNMENT_CENTER, 140, 22, Color(0.85, 0.9, 1.0))
			if t == 2:
				draw_rect(Rect2(300, 585, 150, 22), Color(0.1, 0.1, 0.12))
				draw_rect(Rect2(306, 589, 100, 14), Color(0.25, 0.27, 0.3))
				draw_string(font, Vector2(306, 601), "NVMe", HORIZONTAL_ALIGNMENT_CENTER, 100, 12, Color(0.9, 0.9, 0.9))
		3:
			for i in 3:
				var y := 104.0 + i * 70.0
				draw_rect(Rect2(655, y, 150, 58), Color(0.12, 0.12, 0.15))
				draw_rect(Rect2(655, y, 150, 58), TIER_ACCENT[3], false, 2.0)
				var on := fmod(time * 5.0 + i * 0.7, 2.0) < 1.0
				draw_circle(Vector2(790, y + 29), 5, Color(0.3, 1.0, 0.4) if on else Color(0.1, 0.3, 0.12))
	_tag(font, Vector2(600, 342), "Storage", t, "old HDD")


func _draw_case_fans(_font: Font) -> void:
	var ct: int = game.tiers["Cooling"]
	if ct == 2:
		draw_rect(RADIATOR, Color(0.12, 0.12, 0.14))
		for i in 26:
			var y := RADIATOR.position.y + 6 + i * 10.5
			draw_line(Vector2(RADIATOR.position.x + 4, y), Vector2(RADIATOR.end.x - 4, y), Color(0.3, 0.31, 0.34), 2.0)
	var ring: Color = TIER_ACCENT[ct]
	_draw_fan(FAN_A, 58, ring)
	_draw_fan(FAN_B, 58, ring)


func _draw_psu(font: Font) -> void:
	var t: int = game.tiers["PSU"]
	draw_rect(Rect2(40, 640, 780, 140), Color(0.11, 0.12, 0.15))
	draw_line(Vector2(40, 640), Vector2(820, 640), Color(0.3, 0.32, 0.38), 3.0)
	var box := Rect2(60, 660, 280, 100)
	var body: Color = Color(0.62, 0.6, 0.52) if t == 0 else Color(0.1, 0.1, 0.12)
	draw_rect(box, body)
	draw_rect(box, TIER_ACCENT[t], false, 3.0)
	var watts: int = game.psu_capacity()
	var ink: Color = Color(0.15, 0.15, 0.15) if t == 0 else TIER_ACCENT[t]
	draw_string(font, box.position + Vector2(0, 62), "%d W" % watts, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 34, ink)
	_tag(font, Vector2(360, 700), "PSU", t, "stock 250 W")

	# logo on the shroud, rainbow when the rig is maxed
	var logo: Color = _rainbow(0.0) if game.won else Color(0.35, 0.75, 1.0, 0.7)
	draw_string(font, Vector2(360, 755), "OVERCLOCKED", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, logo)
	# power LED
	var led: Color = Color(0.2, 1.0, 0.4) if game.crash_left <= 0.0 else Color(1.0, 0.2, 0.2) * (0.6 + 0.4 * sin(time * 10.0))
	draw_circle(Vector2(790, 750), 7, led)


# ---------- state effects ----------

func _draw_effects(font: Font) -> void:
	if game.dusty:
		for s in dust_specks:
			draw_circle(s[0], s[1], Color(0.62, 0.57, 0.5, 0.85))

	var limit: float = game.cool_limit()
	var hot := clampf((game.heat - (limit - 10.0)) / 25.0, 0.0, 1.0)
	if hot > 0.0 and game.crash_left <= 0.0:
		draw_rect(WINDOW, Color(1.0, 0.2, 0.05, 0.28 * hot * (0.75 + 0.25 * sin(time * 6.0))))

	if game.overclock_left > 0.0:
		draw_rect(WINDOW, Color(1.0, 0.55, 0.1, 0.65 + 0.35 * sin(time * 12.0)), false, 6.0)
	if game.rush_left > 0.0:
		draw_rect(WINDOW.grow(-8), Color(1.0, 0.85, 0.2, 0.5 + 0.5 * sin(time * 8.0)), false, 5.0)

	if game.crash_left > 0.0:
		draw_rect(WINDOW, Color(0, 0, 0, 0.75))
		draw_string(font, Vector2(WINDOW.position.x, 380), "SYSTEM CRASHED", HORIZONTAL_ALIGNMENT_CENTER, WINDOW.size.x, 56, Color(1.0, 0.3, 0.25))
		draw_string(font, Vector2(WINDOW.position.x, 440), "rebooting in %d s" % int(ceil(game.crash_left)), HORIZONTAL_ALIGNMENT_CENTER, WINDOW.size.x, 30, Color(0.9, 0.9, 0.9))


# ---------- helpers ----------

func _draw_fan(c: Vector2, r: float, ring: Color, reverse := false) -> void:
	draw_circle(c, r, Color(0.07, 0.07, 0.09))
	var a0: float = -spin if reverse else spin
	for i in 7:
		var a := a0 + i * TAU / 7.0
		draw_colored_polygon(PackedVector2Array([
			c + Vector2.from_angle(a) * r * 0.2,
			c + Vector2.from_angle(a - 0.25) * r * 0.9,
			c + Vector2.from_angle(a + 0.35) * r * 0.92,
		]), Color(0.27, 0.28, 0.32))
	draw_circle(c, r * 0.22, Color(0.17, 0.17, 0.2))
	draw_arc(c, r, 0.0, TAU, 40, ring, 3.0)


## Part name tag with a dark backing, coloured by tier.
func _tag(font: Font, pos: Vector2, slot: String, t: int, stock_text := "stock") -> void:
	var text := "%s: %s" % [slot, game.part(slot)["name"] if t > 0 else stock_text]
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	draw_rect(Rect2(pos + Vector2(-5, -17), Vector2(w + 10, 23)), Color(0, 0, 0, 0.65))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, TIER_ACCENT[t])


func _breathe(c: Color) -> Color:
	var k := 0.75 + 0.25 * sin(time * 3.0)
	return Color(c.r * k, c.g * k, c.b * k, c.a)


func _rainbow(offset: float) -> Color:
	return Color.from_hsv(fmod(time * 0.15 + offset, 1.0), 0.75, 1.0)
