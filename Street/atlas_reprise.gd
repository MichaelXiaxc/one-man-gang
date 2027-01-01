extends RefCounted
## Return engagements. Distances are metres, x east, z south. Rectangles
## in layout() are fixed scenery and stock only. Deck openings, overhead
## bars and movable fittings have separate contacts in the simulation.
const Quay=preload("res://atlas_tide.gd")

# 49. The west box opens on a raised gallery. Both ends of the gallery
# descend to the main floor. The floral box is an isolated island.
const SOUP_POOL:=Rect2(-9.60,-5.23,14.85,5.65)
const SOUP_Y:=-.18
const BALCONY_Y:=1.05
const WEST_BOX:=Rect2(-6.40,-5.23,5.36,2.51)
const EAST_BOX:=Rect2(1.12,-4.58,2.76,1.86)
const BOX_GALLERY:=Rect2(-6.40,-7.43,5.36,2.20)
const WEST_RAMP:=Rect2(-9.60,-7.43,3.20,2.20)
const EAST_RAMP:=Rect2(-1.04,-7.43,3.20,2.20)
const RACK_Z:=-4.88
const BOX_Z:=-3.73
const NAPKIN_STONE:=Vector2(-7.50,-3.73)
const STONE_RADIUS:=.66
const STONE_Y:=.10
const SPRINGS:=[Vector2(-2.50,1.47),Vector2(2.50,1.47)]

# 50. All sizes are relative to the old sushi basin. The lip of each
# boat overlaps the quay slightly to close the seam at the bow.
const MILL_CENTER:=Quay.SUSHI_CENTER
const MILL_RADIUS:=Quay.SUSHI_RADIUS
const MILL_Y:=-.16
const DISC_RADIUS:=4.24
const HUB_RADIUS:=.70
const BILL_REACH:=5.05
const LANDINGS:=[Rect2(-5.38,-1.11,.33,1.42),Rect2(-.71,-5.78,1.42,.33),
	Rect2(5.05,-1.11,.33,1.42)]
const NESTS:=[Vector2(-7.77,-.40),Vector2(-2.57,-6.55),Vector2(7.77,-.40)]
const MILL_BRIDGE:=Rect2(-.75,3.76,1.50,1.19)
const WHEEL_OFFSET:=2.38
const WHEEL_LANES:=[Rect2(-2.93,3.06,1.10,1.43),Rect2(1.83,-5.29,1.10,1.43)]

# 51. Keeping the stone and the catch 5.01 m apart gives both pieces
# a clean flight down their respective alleys.
const CROSSING:=Vector2(1.60,-1.86)
const BREAK_STONE:=Vector2(5.60,-1.86)
const BACKSTOP_X:=-3.30
const WEST_BEAM_X:=-.80
const SOUTH_BEAM_Z:=.45
const SHORT_DIVIDER:=Rect2(-4.10,-.03,4.38,.18)
const REVERSE_BELT:=Rect2(-.60,2.10,2.20,2.10)
const LOW_BAR:=Rect2(-4.10,4.29,4.93,.26)
const BOTTOM_LANDING:=Vector2(-2.90,3.15)

# 52. The shade is cantilevered from the west wall. The supports do not
# obstruct the camera, operator or path of the developing paper.
const SHADE_ZONE:=Rect2(-10.10,-.12,5.30,2.56)
const SHADE_Y:=2.25
const TRACK_Z:=-4.37
const SHOPPING_Z:=-3.15
const CAMERA_Z:=1.10
const GONG:=Vector2(7.80,-1.50)

# 53. No solid curb on the south side of the fork channel.
const WEST_TANK:=Quay.WEST_TANK
const EAST_TANK:=Quay.EAST_TANK
const TANK_BOTTOM:=-1.40
const FORK_LINE:=-.135
const FORK_EXIT:=Vector2(.91,3.61)
const REEF_X:=3.35
const HAUL_Z:=5.66

# 54. The entire top is the delivery cat's running surface.
const CAT_COUNTER:=Rect2(-6.12,-4.82,13.68,1.34)
const COUNTER_Y:=1.62
const CAT_Z:=-4.15
const RETURN_Z:=-2.53
const LASER_Z:=-1.05
const RECEIVING_PLATE:=Vector2(-7.20,-4.15)
const COIN_POST:=Vector2(8.60,-4.15)
const CURTAIN_X:=-5.30

# 55. The inward faces of the tyres are tangent to the contact planes.
const PIANO_DOCK:=Rect2(-8.,-2.12,16.70,4.24)
const PIANO_Y:=-.22
const CATWALK_WIDTH:=1.20
const FLOE_CENTRES:=[Vector2(-5.70,0.),Vector2(6.40,0.)]
const FLOE_SIZE:=Vector2(4.60,3.60)

# 56. The two shafts are open. The third trench carries a level glass
# walk and the moving recovery channel, both supplied by the simulation.
const ORCHESTRA:=Rect2(1.02,-.93,2.56,1.47)
const EAST_WELL:=Rect2(10.15,-2.07,1.77,1.94)
const SHAFT_Y:=-.95
const GLASS_STREET:=Rect2(-8.15,4.47,18.78,1.77)
const GLASS_BED_Y:=-.82
const DRUMS:=[Vector2(5.55,-.75),Vector2(-.60,-.45)]
const DRUM_RADIUS:=.52
const CATCH_POINT:=Vector2(-7.80,2.40)
const STOP_Z:=6.54

static func dining_height(p:Vector2) -> float:
	if WEST_BOX.has_point(p) or EAST_BOX.has_point(p) or BOX_GALLERY.has_point(p):
		return BALCONY_Y
	if WEST_RAMP.has_point(p):
		return BALCONY_Y*(p.x-WEST_RAMP.position.x)/WEST_RAMP.size.x
	if EAST_RAMP.has_point(p):
		return BALCONY_Y*(EAST_RAMP.end.x-p.x)/EAST_RAMP.size.x
	return .0

static func layout(s,n:int):
	s.blocks=[]
	s.shelves=[]
	s.fences=[]
	match n:
		49:
			s.blocks=[Rect2(8.27,-7.43,4.28,4.28),Rect2(9.31,.52,3.24,3.12),
				Rect2(4.82,5.87,7.73,2.25)]
			s.shelves=[Rect2(6.58,.02,1.96,1.34)]
		50:
			s.blocks=[Rect2(-12.65,-7.43,3.07,3.87),Rect2(7.26,-7.43,5.29,2.95),
				Rect2(8.58,2.89,3.97,5.23)]
			s.shelves=[Rect2(-12.19,.62,1.88,1.65),Rect2(4.67,5.95,2.29,1.27)]
		51:
			s.blocks=[Rect2(-12.65,-7.43,9.35,4.38),Rect2(-6.32,-3.05,3.02,2.40),
				Rect2(-6.32,-.65,2.22,5.20),Rect2(-3.30,-7.43,3.60,4.38),
				Rect2(7.04,-7.43,5.51,6.61),Rect2(8.12,1.78,4.43,6.34),
				Rect2(2.90,-.65,1.32,2.62)]
		52:
			s.blocks=[Rect2(-12.65,-7.43,2.25,10.37),Rect2(10.40,-7.43,2.15,9.88),
				Rect2(6.65,3.54,5.90,4.58),Rect2(3.13,5.13,3.52,2.99)]
		53:
			s.blocks=[Rect2(-12.65,-7.43,2.93,3.86),Rect2(-12.65,-.90,1.91,3.64),
				Rect2(10.76,-7.43,1.79,3.99)]
			s.shelves=[Rect2(10.89,3.60,1.66,3.24)]
		54:
			s.blocks=[CAT_COUNTER,Rect2(-12.65,-7.43,2.38,3.95),
				Rect2(8.79,2.68,3.76,5.44),Rect2(-1.07,2.11,4.22,1.33)]
			s.shelves=[Rect2(-11.99,.81,2.26,1.28),Rect2(4.80,5.93,1.60,1.19)]
		55:
			s.blocks=[Rect2(-8.,-7.43,16.70,4.11),Rect2(-6.15,3.32,14.85,1.36),
				Rect2(-1.83,4.68,10.53,3.44)]
		56:
			s.blocks=[Rect2(-12.65,-7.43,2.83,3.61),Rect2(-12.65,-1.58,2.04,3.06)]

