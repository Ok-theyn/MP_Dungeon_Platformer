class_name TrapFactory

static func make(def_key: String, p_tx: int, p_ty: int) -> Trap:
	var t: Trap
	match def_key:
		"traps/beamTrap", "traps/sideBeamTrap", "traps/poleTrap": t = ExtendingTrap.new()
		"traps/pressurePlate": t = PressurePlate.new()
		"traps/steelJumpPad": t = SteelJumpPad.new()
		"traps/hammerTrap": t = HammerTrap.new()
		"traps/projectileLauncher": t = ProjectileLauncher.new()
		_: t = Trap.new()
	t.setup_trap(def_key, p_tx, p_ty)
	return t
