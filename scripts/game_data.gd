class_name GameData
## Static tables transcribed from the AS3 tile / trap / background-element classes.
## "off" = frame top-left relative to the entity (FlashPunk centerOO + graphic offsets).
## "hit" = [width, height, originX, originY] as passed to setHitbox().
## "cls" = key into data/animations.json.

const DEFAULT_TILE_HIT := [64, 128, 32, 64]

const TILES := {
	"tiles/redStoneTile":       {"img": "redStoneTile", "fw": 96, "fh": 40, "off": Vector2(-48, -80), "hit": [64, 8, 32, 64]},
	"tiles/clayTile":           {"img": "clayTile", "fw": 96, "fh": 40, "off": Vector2(-48, -80), "hit": [64, 8, 32, 64]},
	"tiles/thickStoneTile":     {"img": "thickStoneTile", "fw": 96, "fh": 160, "off": Vector2(-48, -80)},
	"tiles/thickClayTile":      {"img": "thickClayTile", "fw": 96, "fh": 160, "off": Vector2(-48, -80)},
	"tiles/halfThickStoneTile": {"img": "halfThickStoneTile", "fw": 96, "fh": 96, "off": Vector2(-48, -16), "hit": [64, 64, 32, 0]},
	"tiles/halfThickClayTile":  {"img": "halfThickClayTile", "fw": 96, "fh": 96, "off": Vector2(-48, -16), "hit": [64, 64, 32, 0]},
	"tiles/sideLog":            {"img": "sideLogTile", "fw": 32, "fh": 32, "off": Vector2(-16, -16), "hit": [16, 16, 8, 8]},
	# Dynamic tiles: static first frame only for now (behaviour TODO).
	"tiles/thickDoor":          {"img": "thickDoor", "fw": 16, "fh": 160, "off": Vector2(-8, -80), "hit": [16, 128, 8, 64], "cls": "ThickDoor"},
	"tiles/hidingTile":         {"img": "hidingTile", "fw": 64, "fh": 32, "off": Vector2(-32, -16), "hit": [64, 8, 32, 0], "cls": "HidingTile"},
	"tiles/dropTile":           {"img": "dropTile", "fw": 80, "fh": 64, "off": Vector2(-40, -80), "hit": [64, 8, 32, 64], "cls": "DropTile"},
	"tiles/metalElevator":      {"img": "metalElevatorTile", "fw": 64, "fh": 32, "off": Vector2(-32, -16), "hit": [64, 8, 32, 0], "cls": "MetalElevatorTile"},
}

## "place" = Trap._placementHeight (added to ty*128).
## "layer_adj" = added to (tx + ty - 1020); "layer_fixed" = layer set to a constant (UNVERIFIED, see notes).
const TRAPS := {
	"traps/staticBeam":             {"flags": ["horizontal_attach"], "img": "staticBeam", "fw": 64, "fh": 7, "off": Vector2(-32, -3.5), "hit": [64, 4, 32, 1], "place": -63, "layer_adj": -2},
	"traps/brightWoodenStaticBeam": {"flags": ["horizontal_attach"], "img": "brightWoodenStaticBeam", "fw": 64, "fh": 7, "off": Vector2(-32, -3.5), "hit": [64, 4, 32, 1], "place": -63, "layer_adj": -2},
	"traps/staticPole":             {"flags": ["static_grounding", "vertical_attach"], "img": "staticPole", "fw": 96, "fh": 160, "off": Vector2(-48, -80), "hit": [13, 128, 6, 64], "place": 0, "layer_adj": -2},
	"traps/antiqueStaticPole":      {"flags": ["static_grounding", "vertical_attach"], "img": "antiqueStaticPole", "fw": 96, "fh": 160, "off": Vector2(-48, -80), "hit": [13, 128, 6, 64], "place": 0, "layer_adj": -2},
	"traps/staticSideBeam":         {"flags": ["static_grounding", "depth_attach"], "img": "staticSideBeam", "fw": 16, "fh": 32, "off": Vector2(-8, -16), "hit": [8, 8, 4, 4], "place": -60, "layer_adj": 102},
	"traps/poleTrap":               {"flags": ["static_grounding"], "img": "poleTrap", "fw": 48, "fh": 112, "off": Vector2(-24, -56), "hit": [7, 65, 3, 16], "place": 15, "layer_adj": -2, "cls": "PoleTrap"},
	"traps/beamTrap":               {"img": "beamTrap", "fw": 48, "fh": 112, "off": Vector2(-24, -56), "hit": [30, 50, 15, 0], "place": 14, "layer_adj": -2, "cls": "BeamTrap"},
	"traps/sideBeamTrap":           {"img": "sideBeamTrap", "fw": 64, "fh": 8, "off": Vector2(-32, -4), "hit": [64, 6, 32, 2], "place": 20, "layer_adj": -2, "cls": "SideBeamTrap"},
	"traps/pressurePlate":          {"img": "pressurePlateTrap", "fw": 64, "fh": 24, "off": Vector2(-32, -12), "hit": [62, 4, 31, 2], "place": 60, "layer_fixed": 1000, "cls": "PressurePlate", "type": "trigger"},
	"traps/steelJumpPad":           {"img": "steelJumpPad", "fw": 64, "fh": 24, "off": Vector2(-32, -12), "hit": [62, 4, 31, -4], "place": 54, "layer_fixed": 1000, "cls": "SteelJumpPad", "type": "launchPad"},
	"traps/hammerTrap":             {"flags": ["static_grounding", "depth_attach"], "img": "hammerTrap", "fw": 64, "fh": 32, "off": Vector2(-32, -16), "hit": [0, 0, 0, 0], "place": 20, "layer_fixed": 1000, "cls": "HammerTrap"},
	"traps/projectileLauncher":     {"img": "projectileLauncher", "fw": 64, "fh": 32, "off": Vector2(-32, -16), "hit": [32, 5, 0, 2], "place": 20, "cls": "ProjectileLauncherTrap"},
}

## Background elements, starts and ends (all BackgroundObject: layer = tx + ty + 1000, no collision).
## "elev" = BackgroundObject._elevation, added to y (Start/End/Totem/Memorial/WindChime -8, Torch -16).
const ELEMENTS := {
	"backgroundElements/torch":               {"elev": -16, "img": "torchBackgroundElement", "fw": 32, "fh": 48, "cls": "Torch"},
	"backgroundElements/totem":               {"elev": -8, "img": "totemBackgroundElement", "fw": 64, "fh": 128, "cls": "Totem"},
	"backgroundElements/primitiveMemorial":   {"elev": -8, "img": "primitiveMemorialBackgroundElement", "fw": 64, "fh": 128, "cls": "PrimitiveMemorial"},
	"backgroundElements/primitiveWindChime":  {"elev": -8, "img": "primitiveWindChimeBackgroundElement", "fw": 64, "fh": 96, "cls": "PrimitiveWindChime"},
	"starts/primitive": {"elev": -8, "img": "primitiveStart", "fw": 64, "fh": 128, "cls": "PrimitiveStart"},
	"starts/antique":   {"elev": -8, "img": "antiqueStart", "fw": 64, "fh": 128, "cls": "AntiqueStart"},
	"ends/primitive":   {"elev": -8, "img": "primitiveEnd", "fw": 64, "fh": 128, "cls": "PrimitiveEnd"},
	"ends/antique":     {"elev": -8, "img": "antiqueEnd", "fw": 64, "fh": 128, "cls": "AntiqueEnd"},
}

const BACKGROUND_IMAGES := {
	"backgrounds/redWall": "redWallBackground",
	"backgrounds/clayFireWall": "clayFireWallBackground",
}
