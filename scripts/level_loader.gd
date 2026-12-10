class_name LevelLoader
## Parses the level XML (see assets/levels). Regex-based on purpose: the map text
## contains meaningful spaces that XML whitespace handling could trim.

static func load_file(path: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(path)
	var bg_i := text.find("<background>")
	var head := text.substr(0, bg_i)
	var bg := text.substr(bg_i)
	var size_m := RegEx.create_from_string('<size x="(\\d+)" y="(\\d+)"').search(head)
	var next_m := RegEx.create_from_string("<nextmap>([^<]*)</nextmap>").search(head)
	var ts_m := RegEx.create_from_string("<tileset>([^<]*)</tileset>").search(bg)
	return {
		"w": int(size_m.get_string(1)),
		"h": int(size_m.get_string(2)),
		"nextmap": next_m.get_string(1).strip_edges() if next_m else "",
		"defs": _defs(head),
		"map": _map(head),
		"bg_tileset": ts_m.get_string(1).strip_edges() if ts_m else "",
		"bg_defs": _defs(bg),
		"bg_map": _map(bg),
	}

static func _map(t: String) -> String:
	var m := RegEx.create_from_string("(?s)<map>(.*?)</map>").search(t)
	var s := m.get_string(1)
	for c in ["\t", "\n", "\r"]:
		s = s.replace(c, "")
	return s

## char -> {attr: value}
static func _defs(t: String) -> Dictionary:
	var out := {}
	var attr_re := RegEx.create_from_string('(\\w+)="([^"]*)"')
	var def_re := RegEx.create_from_string("<definition([^>]*)>([^<]*)</definition>")
	for m in def_re.search_all(t):
		var attrs := {}
		for a in attr_re.search_all(m.get_string(1)):
			attrs[a.get_string(1)] = a.get_string(2)
		out[m.get_string(2)] = attrs
	return out
