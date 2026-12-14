extends Label


func override_theme_color(name: String, color: Color) -> void :
	if name == "font_color":
		
		return
	super.add_theme_color_override(name, color)


func override_theme_font(name: String, font: Font) -> void :
	if name == "font":
		
		return
	super.add_theme_font_override(name, font)
