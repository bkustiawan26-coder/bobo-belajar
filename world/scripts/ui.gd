class_name UI
extends RefCounted

const INK := Color(0.12, 0.15, 0.25)
const PRIMARY := Color(0.2, 0.45, 0.95)
const ACCENT := Color(0.98, 0.65, 0.15)
const GOOD := Color(0.18, 0.65, 0.35)
const BAD := Color(0.88, 0.3, 0.3)
const PANEL := Color(1, 1, 1, 0.96)

static func box(bg: Color, radius: int = 22, border: Color = Color(0, 0, 0, 0), bw: int = 0, pad: int = 16) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.7
	s.content_margin_bottom = pad * 0.7
	if bw > 0:
		s.border_color = border
		s.set_border_width_all(bw)
	s.shadow_color = Color(0, 0, 0, 0.18)
	s.shadow_size = 4
	s.shadow_offset = Vector2(0, 2)
	return s

static func button(text: String, bg: Color = PRIMARY, fg: Color = Color.WHITE, size: int = 26, min_h: int = 64) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_disabled_color", Color(0.35, 0.37, 0.45, 0.85))
	if Game.font_bold:
		b.add_theme_font_override("font", Game.font_bold)
	b.add_theme_stylebox_override("normal", box(bg))
	b.add_theme_stylebox_override("hover", box(bg.lightened(0.08)))
	b.add_theme_stylebox_override("pressed", box(bg.darkened(0.15)))
	b.add_theme_stylebox_override("focus", box(bg, 22, Color.WHITE, 3))
	b.add_theme_stylebox_override("disabled", box(bg.lerp(Color(0.8, 0.8, 0.8), 0.6)))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.x = text_width(text, size, 320.0)
	return b

static func text_width(text: String, size: int, cap: float) -> float:
	var f: Font = Game.font_bold if Game.font_bold else ThemeDB.fallback_font
	var longest := 0.0
	for line in text.split("\n"):
		longest = maxf(longest, f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
	return minf(longest + 40.0, cap)

static func round_button(text: String, bg: Color, diameter: int = 110, size: int = 40) -> Button:
	var b := button(text, bg, Color.WHITE, size, diameter)
	b.custom_minimum_size = Vector2(diameter, diameter)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		var s: StyleBoxFlat = b.get_theme_stylebox(st).duplicate()
		s.set_corner_radius_all(diameter / 2)
		s.bg_color.a = 0.82 if st != "pressed" else 0.95
		b.add_theme_stylebox_override(st, s)
	b.autowrap_mode = TextServer.AUTOWRAP_OFF
	return b

static func label(text: String, size: int = 26, color: Color = INK, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if bold and Game.font_bold:
		l.add_theme_font_override("font", Game.font_bold)
	elif Game.font:
		l.add_theme_font_override("font", Game.font)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

static func panel(bg: Color = PANEL, radius: int = 28, pad: int = 22) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(bg, radius, Color(0, 0, 0, 0), 0, pad))
	return p

static func vbox(sep: int = 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func hbox(sep: int = 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func progress(value: float, color: Color = ACCENT, h: int = 18) -> ProgressBar:
	var p := ProgressBar.new()
	p.min_value = 0
	p.max_value = 1
	p.value = value
	p.show_percentage = false
	p.custom_minimum_size = Vector2(0, h)
	var bg := box(Color(0, 0, 0, 0.12), h / 2, Color(0, 0, 0, 0), 0, 0)
	var fg := box(color, h / 2, Color(0, 0, 0, 0), 0, 0)
	fg.shadow_size = 0
	bg.shadow_size = 0
	p.add_theme_stylebox_override("background", bg)
	p.add_theme_stylebox_override("fill", fg)
	return p

static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

static func style_slider(s: HSlider) -> void:
	var track := box(Color(0.82, 0.86, 0.94), 8, Color(0, 0, 0, 0), 0, 0)
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	track.shadow_size = 0
	var fill := box(PRIMARY, 8, Color(0, 0, 0, 0), 0, 0)
	fill.content_margin_top = 6
	fill.content_margin_bottom = 6
	fill.shadow_size = 0
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	var img := Image.create_empty(40, 40, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 40:
		for x in 40:
			var d := Vector2(x - 19.5, y - 19.5).length()
			if d <= 19.0:
				img.set_pixel(x, y, PRIMARY if d > 14.0 else Color.WHITE)
	var tex := ImageTexture.create_from_image(img)
	s.add_theme_icon_override("grabber", tex)
	s.add_theme_icon_override("grabber_highlight", tex)

static func style_line_edit(e: LineEdit, size: int = 23) -> void:
	e.add_theme_font_size_override("font_size", size)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_placeholder_color", Color(0.5, 0.52, 0.6))
	e.add_theme_color_override("caret_color", PRIMARY)
	var n := box(Color.WHITE, 16, Color(0.75, 0.8, 0.9), 2, 16)
	n.shadow_size = 0
	var f := box(Color.WHITE, 16, PRIMARY, 3, 16)
	f.shadow_size = 0
	e.add_theme_stylebox_override("normal", n)
	e.add_theme_stylebox_override("focus", f)
	e.add_theme_stylebox_override("read_only", n)
