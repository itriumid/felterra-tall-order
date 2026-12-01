class_name InterfaceArt
extends RefCounted
## The interface's drawing kit: framed panels, bars, bold titles, key caps and small icons, all in
## palette pixels on whole pixels, so the interface keeps to the same style rules as the art.

## Icons, 7 by 7: "x" is the icon's color, "." is clear.
const ICONS := {
	"health": ".xx.xx. xxxxxxx xxxxxxx .xxxxx. ..xxx.. ...x... .......",
	"level": "...x... ..xxx.. xxxxxxx .xxxxx. .xx.xx. x.....x .......",
	"dodge": "..xxx.. .x...x. x..x... x.x.... x...x.. .x...x. ..xxx..",
	"aim": "...x... .xxxxx. .x.x.x. xxx.xxx .x.x.x. .xxxxx. ...x...",
	"kills": "x.x.x.. x.x.x.. .xxx... xxxxx.. xxxxx.. .xxx... .......",
	"time": "..xxx.. .x.x.x. x..x..x x..xx.x x.....x .x...x. ..xxx..",
	"cage": "xxxxxxx x.x.x.x x.x.x.x x.x.x.x x.x.x.x x.x.x.x xxxxxxx",
	"salvage": "..xxx.. .xx.xx. xx...xx .xx.xx. ..xxx.. ...x... ...x...",
	"cloth": "xxxxxxx x.x.x.x xxxxxxx x.x.x.x xxxxxxx x.x.x.x xxxxxxx",
	"cats": "x.....x xx...xx xxxxxxx x.xxx.x xxxxxxx .xxxxx. ..xxx..",
	"fire": "...x... ..xx... .xxx.x. .xxxxx. xxx.xxx xx...xx .xxxxx.",
	"water": ".xxxxx. x.....x xxxxxxx xxxxxxx .xxxxx. .xxxxx. ..xxx..",
}


## A framed panel: a dark rim, a lit edge on top and left, a shadowed edge below and right, as if
## lit from the top left like everything else.
static func panel(canvas: CanvasItem, box: Rect2, fill := Palette.GRAPHITE) -> void:
	box = Rect2(box.position.round(), box.size.round())
	canvas.draw_rect(box, Palette.PANEL_DARK)
	canvas.draw_rect(box.grow(-1), fill)
	canvas.draw_rect(Rect2(box.position + Vector2(1, 1), Vector2(box.size.x - 2, 1)), Palette.PANEL_LIGHT)
	canvas.draw_rect(Rect2(box.position + Vector2(1, 1), Vector2(1, box.size.y - 2)), Palette.PANEL_LIGHT)
	canvas.draw_rect(Rect2(box.position + Vector2(1, box.size.y - 2), Vector2(box.size.x - 2, 1)), Palette.PANEL_DARK)
	canvas.draw_rect(Rect2(box.position + Vector2(box.size.x - 2, 1), Vector2(1, box.size.y - 2)), Palette.PANEL_DARK)


## A sunken box, for a picture or a bar to sit in.
static func well(canvas: CanvasItem, box: Rect2) -> void:
	box = Rect2(box.position.round(), box.size.round())
	canvas.draw_rect(box, Palette.PANEL_DARK)
	canvas.draw_rect(Rect2(box.position + Vector2(0, box.size.y - 1), Vector2(box.size.x, 1)), Palette.PANEL_LIGHT)


## A bar filled to a share, in a well.
static func bar(canvas: CanvasItem, box: Rect2, share: float, fill: Color) -> void:
	well(canvas, box)
	var inner := box.grow(-1)
	# Rounded down, so only a full share fills the bar; a sliver left still shows as a pixel.
	var shown := clampf(share, 0.0, 1.0)
	inner.size.x = maxf(floorf(inner.size.x * shown), 1.0 if shown > 0.0 else 0.0)
	if inner.size.x > 0.0:
		canvas.draw_rect(inner, fill)


## A pointer, outlined, its tip at a spot, pointing the way of the eight nearest to the way given:
## rows 1, 3, 5, 7 and 9 pixels wide, from the tip back.
static func pointer(canvas: CanvasItem, tip: Vector2, way: Vector2, color: Color) -> void:
	var angle := snappedf(way.angle(), PI / 4.0) if way.length() > 0.0 else PI / 2.0
	var turned := Vector2(roundf(cos(angle)), roundf(sin(angle)))
	var back := -turned
	var side := Vector2(-turned.y, turned.x)
	for outline in [true, false]:
		for row in 5:
			var center := tip + back * (row + (0 if outline else 1))
			for across in range(-row, row + 1):
				var spot := (center + side * across).floor()
				# On a diagonal, the rows step two ways at once and leave a checker of gaps: each
				# pixel fills the one beside it, back from the tip, as well.
				var size := Vector2(2, 1) if turned.x != 0.0 and turned.y != 0.0 else Vector2.ONE
				var at := spot + (Vector2(minf(back.x, 0.0), 0.0) if size.x > 1.0 else Vector2.ZERO)
				if outline:
					canvas.draw_rect(Rect2(at - Vector2.ONE, size + Vector2(2, 2)), Palette.OUTLINE)
				else:
					canvas.draw_rect(Rect2(at, size), color)


## Text drawn twice, a pixel apart: bold without a second font.
static func bold(canvas: CanvasItem, at: Vector2, text: String, color: Color) -> void:
	PixelFont.draw(canvas, at, text, color)
	PixelFont.draw(canvas, at + Vector2(1, 0), text, color)


static func bold_width(text: String) -> int:
	return PixelFont.width(text) + 1


static func icon(canvas: CanvasItem, at: Vector2, name: String, color: Color) -> void:
	var rows: PackedStringArray = (ICONS[name] as String).split(" ")
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "x":
				canvas.draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), color)


## A key, drawn as a cap with its label, so controls read as keys to press; or a gamepad's button,
## as "pad:<family>:<button>" (InputActions.prompt), drawn the way that pad prints it.
static func key_cap(canvas: CanvasItem, at: Vector2, label: String) -> float:
	if label.begins_with("pad:"):
		return _pad_cap(canvas, at.round(), label)
	var width := PixelFont.width(label) + 6
	var box := Rect2(at.round(), Vector2(width, PixelFont.HEIGHT + 3))
	canvas.draw_rect(box, Palette.PANEL_DARK)
	canvas.draw_rect(Rect2(box.position, box.size - Vector2(0, 1)), Palette.PANEL_LIGHT)
	PixelFont.draw(canvas, box.position + Vector2(3, 1), label, Palette.OFF_WHITE)
	return width


## How wide a key cap or a button is drawn.
static func cap_width(label: String) -> float:
	if not label.begins_with("pad:"):
		return PixelFont.width(label) + 6
	var parts := label.split(":")
	if not parts[2].is_valid_int() or _round(int(parts[2])) or int(parts[2]) in InputActions.DPAD_NAMES:
		return ROUND_SIZE
	return PixelFont.width(InputActions.button_name(int(parts[2]), parts[1])) + 6


## A gamepad's buttons as they're drawn: the four on its face round, in the family's way (Xbox's
## letters ringed in their colors, PlayStation's shapes in theirs, Nintendo's letters plain); the
## D-pad and the stick as small pictures of themselves; the rest as caps with their printed names.
const ROUND_SIZE := 12
const ROUND := [
	"....xxxx....", "..xxxxxxxx..", ".xxxxxxxxxx.", ".xxxxxxxxxx.", "xxxxxxxxxxxx", "xxxxxxxxxxxx",
	"xxxxxxxxxxxx", "xxxxxxxxxxxx", ".xxxxxxxxxx.", ".xxxxxxxxxx.", "..xxxxxxxx..", "....xxxx....",
]
## The same, a pixel in all round: inside its ring.
const ROUND_INSIDE := [
	"............", "....xxxx....", "..xxxxxxxx..", "..xxxxxxxx..", ".xxxxxxxxxx.", ".xxxxxxxxxx.",
	".xxxxxxxxxx.", ".xxxxxxxxxx.", "..xxxxxxxx..", "..xxxxxxxx..", "....xxxx....", "............",
]
## PlayStation's shapes, six pixels square, by the button they're on.
const SHAPES := {
	JOY_BUTTON_A: ["x....x", ".x..x.", "..xx..", "..xx..", ".x..x.", "x....x"],
	JOY_BUTTON_B: [".xxxx.", "x....x", "x....x", "x....x", "x....x", ".xxxx."],
	JOY_BUTTON_X: ["xxxxxx", "x....x", "x....x", "x....x", "x....x", "xxxxxx"],
	JOY_BUTTON_Y: ["..xx..", "..xx..", ".x..x.", ".x..x.", "x....x", "xxxxxx"],
}
## The D-pad, nine pixels square, and which arm each of its buttons is.
const DPAD := ["...xxx...", "...xxx...", "...xxx...", "xxxxxxxxx", "xxxxxxxxx", "xxxxxxxxx", "...xxx...", "...xxx...", "...xxx..."]
const DPAD_ARMS := {
	JOY_BUTTON_DPAD_UP: Rect2i(3, 0, 3, 3), JOY_BUTTON_DPAD_DOWN: Rect2i(3, 6, 3, 3),
	JOY_BUTTON_DPAD_LEFT: Rect2i(0, 3, 3, 3), JOY_BUTTON_DPAD_RIGHT: Rect2i(6, 3, 3, 3),
}
const STICK := ["..xxxx..", ".x....x.", "x......x", "x..xx..x", "x..xx..x", "x......x", ".x....x.", "..xxxx.."]


static func _round(button: int) -> bool:
	return button in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y]


## Each family's colors for its face buttons: Xbox rings its letters, PlayStation colors its shapes.
static func _face_color(family: String, button: int) -> Color:
	if family == "xbox":
		return {JOY_BUTTON_A: Palette.LEAF_LIGHT, JOY_BUTTON_B: Palette.SCARF_RED, JOY_BUTTON_X: Palette.CLOTH_LIGHT, JOY_BUTTON_Y: Palette.BRASS}[button]
	if family == "playstation":
		return {JOY_BUTTON_A: Palette.CLOTH_LIGHT, JOY_BUTTON_B: Palette.PINK, JOY_BUTTON_X: Palette.PINK, JOY_BUTTON_Y: Palette.PAINT_TEAL}[button]
	return Palette.PANEL_LIGHT


static func _pixels(canvas: CanvasItem, at: Vector2, rows: Array, color: Color) -> void:
	for y in rows.size():
		for x in (rows[y] as String).length():
			if rows[y][x] == "x":
				canvas.draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), color)


static func _pad_cap(canvas: CanvasItem, at: Vector2, label: String) -> float:
	var parts := label.split(":")
	var family := parts[1]
	if parts[2].begins_with("dpad") or (parts[2].is_valid_int() and int(parts[2]) in InputActions.DPAD_NAMES):
		# A light cap, the cross sunk into it dark, and the arms meant lit.
		_pixels(canvas, at, ROUND, Palette.PANEL_LIGHT)
		_pixels(canvas, at + Vector2(1, 1), DPAD, Palette.PANEL_DARK)
		var lit: Array = []
		match parts[2]:
			"dpad": lit = DPAD_ARMS.keys()
			"dpad_vertical": lit = [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]
			"dpad_horizontal": lit = [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
			_: lit = [int(parts[2])]
		for arm: int in lit:
			var rect: Rect2i = DPAD_ARMS[arm]
			canvas.draw_rect(Rect2(at + Vector2(1, 1) + Vector2(rect.position), Vector2(rect.size)), Palette.BRASS_LIGHT)
		return ROUND_SIZE
	if parts[2] == "stick":
		_pixels(canvas, at, ROUND, Palette.PANEL_LIGHT)
		_pixels(canvas, at + Vector2(2, 2), STICK, Palette.PANEL_DARK)
		canvas.draw_rect(Rect2(at + Vector2(5, 5), Vector2(2, 2)), Palette.BRASS_LIGHT)
		return ROUND_SIZE
	var button := int(parts[2])
	if not _round(button):
		return key_cap(canvas, at, InputActions.button_name(button, family))
	_pixels(canvas, at, ROUND, _face_color(family, button))
	_pixels(canvas, at, ROUND_INSIDE, Palette.PANEL_DARK)
	if family == "playstation":
		_pixels(canvas, at + Vector2(3, 3), SHAPES[button], _face_color(family, button))
	else:
		var letter := InputActions.button_name(button, family)
		PixelFont.draw(canvas, at + Vector2(floorf((ROUND_SIZE - PixelFont.width(letter)) / 2.0), 1), letter, Palette.OFF_WHITE)
	return ROUND_SIZE


## A line of key caps and what they do: ["R", "rerolls", "Tab", "reads"], laid out from a point.
## Returns the width it took.
static func key_line(canvas: CanvasItem, at: Vector2, pairs: Array[String]) -> float:
	var x := at.x
	for index in range(0, pairs.size(), 2):
		x += key_cap(canvas, Vector2(x, at.y), pairs[index]) + 3
		PixelFont.draw(canvas, Vector2(x, at.y + 2), pairs[index + 1], Palette.OFF_WHITE)
		x += PixelFont.width(pairs[index + 1]) + 10
	return x - at.x - 10


static func key_line_width(pairs: Array[String]) -> float:
	var width := 0.0
	for index in range(0, pairs.size(), 2):
		width += cap_width(pairs[index]) + 3 + PixelFont.width(pairs[index + 1]) + 10
	return width - 10


## The game's name as the title shows it, drawn at its own size and not in the font: chunky
## capitals with the outline everything of the cats' has, lit along their tops, and TALL standing
## half as tall again as ORDER, the way a giant stands over a cat.
const LOGO_LETTERS := {
	"T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
	"A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
	"O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
	"D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
	"E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
}
## Each word, and how many pixels a cell of its letters is: TALL's are taller.
const LOGO_WORDS: Array = [["TALL", Vector2i(2, 3)], ["ORDER", Vector2i(2, 2)]]
const LOGO_LETTER_GAP := 2
const LOGO_WORD_GAP := 8
const LOGO_HEIGHT := 21


static func logo_width() -> int:
	var width := 0
	for word: Array in LOGO_WORDS:
		var letters: String = word[0]
		width += letters.length() * 5 * (word[1] as Vector2i).x + (letters.length() - 1) * LOGO_LETTER_GAP
	return width + (LOGO_WORDS.size() - 1) * LOGO_WORD_GAP


## Draws it with its top-left corner there: its shadow, its outline, its face, then the light.
static func logo(canvas: CanvasItem, at: Vector2) -> void:
	var cells: Array[Rect2] = []
	var lit: Array[Rect2] = []
	var x := at.x
	for word: Array in LOGO_WORDS:
		var cell: Vector2i = word[1]
		var top := at.y + LOGO_HEIGHT - 7 * cell.y
		for letter: String in word[0]:
			var rows: Array = LOGO_LETTERS[letter]
			for row in rows.size():
				for column in 5:
					if rows[row][column] != "#":
						continue
					var box := Rect2(x + column * cell.x, top + row * cell.y, cell.x, cell.y)
					cells.append(box)
					if row == 0 or rows[row - 1][column] != "#":
						lit.append(Rect2(box.position, Vector2(cell.x, 1)))
			x += 5 * cell.x + LOGO_LETTER_GAP
		x += LOGO_WORD_GAP - LOGO_LETTER_GAP
	for box in cells:
		canvas.draw_rect(Rect2(box.position + Vector2(0, 3), box.size + Vector2(2, 0)), Palette.GROUND_SHADOW)
	for box in cells:
		canvas.draw_rect(box.grow(1), Palette.OUTLINE)
	for box in cells:
		canvas.draw_rect(box, Palette.PINK)
	for box in lit:
		canvas.draw_rect(box, Palette.OFF_WHITE)
