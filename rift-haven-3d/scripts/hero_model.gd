extends Node3D
## Low-poly stand-in for a character, built from primitive meshes.
## The default palette follows the first hero's concept art: bandana
## headband, green cape, brown leather vest and bracers, slate-blue shirt
## and trousers, tall brown boots, a sword on the left hip and a round
## wooden shield on the left arm.
## Replace it later with a real rigged model (.glb) without touching the
## player code: the player only calls `animate()`.
## The model faces -Z (Godot's forward direction).

const Kit = preload("res://scripts/kit.gd")

const HERO := {
	"skin": Color(0.88, 0.69, 0.56),
	"hair": Color(0.38, 0.24, 0.13),
	"eyes": Color(0.12, 0.10, 0.09),
	"shirt": Color(0.45, 0.52, 0.61),
	"vest": Color(0.50, 0.31, 0.18),
	"strap": Color(0.31, 0.19, 0.11),
	"pants": Color(0.36, 0.42, 0.52),
	"boots": Color(0.47, 0.30, 0.17),
	"cape": Color(0.21, 0.42, 0.33),
	"headband": Color(0.80, 0.72, 0.54),
	"metal": Color(0.74, 0.76, 0.78),
	"wood": Color(0.52, 0.33, 0.18),
	"gold": Color(0.86, 0.68, 0.26),
	"cape_on": true,
	"headband_on": true,
	"shield_on": true,
	"sword_on": true,
	"robe": null,     # Color: long robe instead of the vest skirt
	"hat": null,      # Color: pointy hat
	"beard": null,    # Color: beard
	"apron": null,    # Color: work apron
	"chef_hat": null, # Color: puffy chef hat
	"bun": null,      # Color: hair bun at the back
}

var pal := {}
var body: Node3D
var head: Node3D
var leg_l: Node3D
var leg_r: Node3D
var arm_l: Node3D
var arm_r: Node3D
var cape_pivot: Node3D

var _phase := 0.0
var _t := 0.0


func setup(overrides: Dictionary = {}) -> void:
	pal = HERO.duplicate()
	pal.merge(overrides, true)
	_t = randf() * 10.0
	body = Kit.pivot(self, Vector3.ZERO)
	_build_legs()
	_build_torso()
	_build_head()
	_build_arms()
	if pal.cape_on:
		_build_cape()
	if pal.sword_on:
		_build_sword()


func _build_legs() -> void:
	leg_l = Kit.pivot(body, Vector3(-0.11, 0.92, 0))
	leg_r = Kit.pivot(body, Vector3(0.11, 0.92, 0))
	var boots: Color = pal.boots
	for leg in [leg_l, leg_r]:
		Kit.box(leg, Vector3(0.16, 0.56, 0.18), Vector3(0, -0.30, 0), pal.pants)
		Kit.box(leg, Vector3(0.19, 0.40, 0.22), Vector3(0, -0.70, -0.01), boots)
		Kit.box(leg, Vector3(0.22, 0.10, 0.25), Vector3(0, -0.50, -0.01), boots.lightened(0.1))
		Kit.box(leg, Vector3(0.20, 0.10, 0.32), Vector3(0, -0.87, -0.06), boots.darkened(0.2))
		Kit.box(leg, Vector3(0.20, 0.035, 0.03), Vector3(0, -0.66, -0.125), pal.strap)


func _build_torso() -> void:
	var vest: Color = pal.vest
	if pal.robe != null:
		Kit.cyl(body, 0.22, 0.34, 0.90, Vector3(0, 0.52, 0), pal.robe, 10)
	# Leather tunic skirt below the belt, belt, buckle and pouches.
	Kit.box(body, Vector3(0.42, 0.30, 0.27), Vector3(0, 0.84, 0), vest.darkened(0.05))
	Kit.box(body, Vector3(0.45, 0.08, 0.30), Vector3(0, 0.98, 0), pal.strap)
	Kit.box(body, Vector3(0.08, 0.07, 0.02), Vector3(0, 0.98, -0.155), pal.metal)
	Kit.box(body, Vector3(0.11, 0.11, 0.07), Vector3(0.14, 0.90, -0.16), vest.darkened(0.15))
	Kit.box(body, Vector3(0.09, 0.12, 0.12), Vector3(0.24, 0.90, 0.02), vest.darkened(0.15))
	# Shirt shows at the collar; the vest covers the chest.
	Kit.box(body, Vector3(0.40, 0.48, 0.24), Vector3(0, 1.24, 0), pal.shirt)
	Kit.box(body, Vector3(0.43, 0.44, 0.27), Vector3(0, 1.21, 0), vest)
	Kit.box(body, Vector3(0.18, 0.08, 0.20), Vector3(0, 1.46, -0.01), pal.shirt.darkened(0.1))
	# Crossed chest straps (front and back) with small buckles.
	for z in [-0.14, 0.14]:
		Kit.box(body, Vector3(0.05, 0.56, 0.012), Vector3(0, 1.20, z), pal.strap, Vector3(0, 0, 0.62))
		Kit.box(body, Vector3(0.05, 0.56, 0.012), Vector3(0, 1.20, z), pal.strap, Vector3(0, 0, -0.62))
	Kit.box(body, Vector3(0.05, 0.04, 0.02), Vector3(-0.07, 1.30, -0.15), pal.metal)
	Kit.box(body, Vector3(0.05, 0.04, 0.02), Vector3(0.07, 1.12, -0.15), pal.metal)
	if pal.apron != null:
		Kit.box(body, Vector3(0.36, 0.70, 0.02), Vector3(0, 0.98, -0.16), pal.apron)
	Kit.cyl(body, 0.055, 0.06, 0.10, Vector3(0, 1.50, 0), pal.skin, 8)


func _build_head() -> void:
	head = Kit.pivot(body, Vector3(0, 1.54, 0))
	var skin: Color = pal.skin
	Kit.sphere(head, 0.125, Vector3(0, 0.13, 0), skin, Vector3(0.95, 1.1, 1.0), 14)
	Kit.box(head, Vector3(0.03, 0.05, 0.04), Vector3(0, 0.12, -0.125), skin.darkened(0.08))
	for x in [-0.045, 0.045]:
		Kit.sphere(head, 0.018, Vector3(x, 0.15, -0.112), pal.eyes, Vector3.ONE, 6)
		Kit.box(head, Vector3(0.05, 0.014, 0.02), Vector3(x, 0.185, -0.113), pal.hair.darkened(0.2))
	# Shaggy hair: crown, back and a couple of front locks.
	Kit.sphere(head, 0.13, Vector3(0, 0.20, 0.03), pal.hair, Vector3(1.05, 0.85, 1.05), 12)
	Kit.box(head, Vector3(0.22, 0.15, 0.08), Vector3(0, 0.09, 0.10), pal.hair)
	Kit.sphere(head, 0.05, Vector3(-0.055, 0.245, -0.09), pal.hair, Vector3(1, 0.8, 1), 6)
	Kit.sphere(head, 0.045, Vector3(0.06, 0.24, -0.09), pal.hair, Vector3(1, 0.8, 1), 6)
	Kit.sphere(head, 0.04, Vector3(0.11, 0.17, -0.04), pal.hair, Vector3(0.8, 1.3, 1), 6)
	Kit.sphere(head, 0.04, Vector3(-0.11, 0.17, -0.04), pal.hair, Vector3(0.8, 1.3, 1), 6)
	if pal.headband_on:
		Kit.cyl(head, 0.133, 0.133, 0.035, Vector3(0, 0.215, 0.005), pal.headband, 14)
		Kit.sphere(head, 0.03, Vector3(0, 0.215, 0.14), pal.headband, Vector3.ONE, 6)
		for s in [-1.0, 1.0]:
			Kit.box(head, Vector3(0.035, 0.16, 0.01), Vector3(s * 0.04, 0.15, 0.15),
					pal.headband, Vector3(0.35, 0, s * 0.55))
	if pal.beard != null:
		Kit.box(head, Vector3(0.17, 0.13, 0.07), Vector3(0, 0.04, -0.09), pal.beard)
	if pal.chef_hat != null:
		Kit.cyl(head, 0.13, 0.12, 0.14, Vector3(0, 0.31, 0.01), pal.chef_hat, 12)
		Kit.sphere(head, 0.17, Vector3(0, 0.44, 0.01), pal.chef_hat, Vector3(1, 0.75, 1), 10)
	if pal.bun != null:
		Kit.sphere(head, 0.075, Vector3(0, 0.25, 0.13), pal.bun, Vector3.ONE, 8)
	if pal.hat != null:
		Kit.cyl(head, 0.27, 0.27, 0.03, Vector3(0, 0.25, 0.01), pal.hat, 14)
		Kit.cyl(head, 0.0, 0.16, 0.42, Vector3(0, 0.46, 0.03), pal.hat, 10, Vector3(0.15, 0, 0))


func _build_arms() -> void:
	arm_l = Kit.pivot(body, Vector3(-0.27, 1.42, 0))
	arm_r = Kit.pivot(body, Vector3(0.27, 1.42, 0))
	arm_l.rotation.z = -0.1
	arm_r.rotation.z = 0.1
	var vest: Color = pal.vest
	for arm in [arm_l, arm_r]:
		Kit.box(arm, Vector3(0.16, 0.09, 0.19), Vector3(0, 0.02, 0), vest)
		Kit.box(arm, Vector3(0.12, 0.30, 0.13), Vector3(0, -0.15, 0), pal.shirt)
		Kit.box(arm, Vector3(0.135, 0.06, 0.145), Vector3(0, -0.31, 0), pal.shirt.lightened(0.1))
		Kit.box(arm, Vector3(0.135, 0.24, 0.145), Vector3(0, -0.45, 0), vest.darkened(0.12))
		Kit.box(arm, Vector3(0.14, 0.025, 0.15), Vector3(0, -0.40, 0), pal.strap)
		Kit.box(arm, Vector3(0.14, 0.025, 0.15), Vector3(0, -0.50, 0), pal.strap)
		Kit.box(arm, Vector3(0.09, 0.10, 0.10), Vector3(0, -0.62, 0), pal.skin)
	if pal.shield_on:
		_build_shield()


func _build_shield() -> void:
	# Round wooden shield on the outside of the left forearm.
	var s := Kit.pivot(arm_l, Vector3(-0.12, -0.40, 0))
	var side := Vector3(0, 0, PI * 0.5)
	Kit.cyl(s, 0.30, 0.30, 0.04, Vector3.ZERO, pal.wood, 18, side)
	for z in [-0.1, 0.0, 0.1]:
		Kit.box(s, Vector3(0.006, 0.52, 0.008), Vector3(-0.021, 0, z), pal.wood.darkened(0.35))
	Kit.torus(s, 0.28, 0.32, Vector3.ZERO, pal.metal, side)
	Kit.sphere(s, 0.075, Vector3(-0.025, 0, 0), pal.metal, Vector3(0.55, 1, 1), 10)


func _build_cape() -> void:
	var cape: Color = pal.cape
	# Shoulder drape plus the hanging cape (on its own pivot so it can flutter).
	Kit.cyl(body, 0.17, 0.30, 0.20, Vector3(0, 1.46, 0.0), cape, 12)
	Kit.sphere(body, 0.035, Vector3(-0.10, 1.43, -0.225), pal.gold, Vector3(1, 1, 0.5), 8)
	cape_pivot = Kit.pivot(body, Vector3(0, 1.42, 0.14))
	Kit.box(cape_pivot, Vector3(0.52, 0.95, 0.03), Vector3(0, -0.47, 0.02), cape)
	for i in 4:
		Kit.box(cape_pivot, Vector3(0.11, 0.08, 0.03),
				Vector3(-0.19 + i * 0.13, -0.97 + (i % 2) * 0.03, 0.02), cape.darkened(0.08))


func _build_sword() -> void:
	# Sheathed sword on the left hip, hilt forward, tip angled back.
	var s := Kit.pivot(body, Vector3(-0.25, 0.98, -0.02))
	s.rotation = Vector3(-0.6, 0, -0.12)
	Kit.box(s, Vector3(0.07, 0.80, 0.04), Vector3(0, -0.40, 0), pal.wood.darkened(0.2))
	Kit.box(s, Vector3(0.075, 0.06, 0.045), Vector3(0, -0.80, 0), pal.metal)
	Kit.box(s, Vector3(0.20, 0.03, 0.04), Vector3(0, 0.02, 0), pal.metal)
	Kit.box(s, Vector3(0.035, 0.16, 0.035), Vector3(0, 0.11, 0), pal.strap)
	Kit.sphere(s, 0.03, Vector3(0, 0.21, 0), pal.metal, Vector3.ONE, 6)


## Call every frame. `amount` is 0 when standing still and 1 at full run.
func animate(delta: float, amount: float) -> void:
	_t += delta
	var swing := clampf(amount, 0.0, 1.0)
	if swing > 0.02:
		_phase += delta * (5.0 + 6.0 * swing)
	var s := sin(_phase)
	leg_l.rotation.x = s * 0.7 * swing
	leg_r.rotation.x = -s * 0.7 * swing
	arm_l.rotation.x = -s * 0.45 * swing
	arm_r.rotation.x = s * 0.55 * swing
	var breathe := sin(_t * 2.0) * 0.006 * (1.0 - swing)
	body.position.y = absf(s) * 0.05 * swing + breathe
	body.rotation.x = -0.08 * swing
	if cape_pivot:
		cape_pivot.rotation.x = -(0.06 + 0.55 * swing) - sin(_phase * 2.0) * 0.05 * swing \
				- sin(_t * 1.7) * 0.025
