class_name Fonts
## Chakra Petch everywhere (HUD, rich text and 3D labels).
static var regular: Font = load("res://assets/fonts/ChakraPetch-Medium.ttf")
static var bold: Font = load("res://assets/fonts/ChakraPetch-Bold.ttf")
static var caps: Font = _spaced(bold, 1)   # bold with a pixel of letter spacing: capitals in card heads and the dock

static func _spaced(base: Font, glyph: int) -> FontVariation:
	var v := FontVariation.new(); v.base_font = base; v.spacing_glyph = glyph; return v
