@tool
extends FontVariation

const LEGACY_METRICS: Dictionary = {
	17: Vector2(13.5, 4.5),
	21: Vector2(18.0, 6.0),
	22: Vector2(18.0, 6.0),
	26: Vector2(21.0, 7.5),
	32: Vector2(25.5, 9.0),
	35: Vector2(28.5, 9.0),
	40: Vector2(31.5, 10.5),
	50: Vector2(40.5, 12.0),
	60: Vector2(48.0, 15.0),
	100: Vector2(79.5, 24.0),
}

@export var compatibility_size: int = 0:
	set(value):
		compatibility_size = value
		if value <= 0 or base_font == null or not LEGACY_METRICS.has(value):
			return
		var text_server := TextServerManager.get_primary_interface()
		var primary_metrics: Vector2 = LEGACY_METRICS[value]
		for fallback in fallbacks:
			for rid in fallback.get_rids():
				text_server.font_set_ascent(rid, value, primary_metrics.x)
				text_server.font_set_descent(rid, value, primary_metrics.y)
