extends RefCounted
## Only permanent structures and breakable market stock live here. Water
## contact, glass tanks, walkways, boats and moving islands are simulated.
const WEST_TANK:=Rect2(-8.,-4.,5.,7.)
const EAST_TANK:=Rect2(-1.,-5.,9.,8.5)
const POST_POOL:=Rect2(-9.,-5.35,18.,9.65)
const POST_PIER:=Rect2(-3.6,-2.4,7.2,3.8)
const POST_RAMP:=Rect2(-8.,4.3,5.,.9)
const SUSHI_CENTER:=Vector2(0.,-.4)
const SUSHI_RADIUS:=5.25
const DUCK_POOL:=Rect2(-5.5,-2.75,9.,5.7)
const DRY_DOCK:=Rect2(-8.3,-4.5,16.6,8.8)
const MOON_POOL:=[Vector2(-10.,-5.4),Vector2(10.,-5.4),Vector2(10.,-2.),
	Vector2(4.,4.4),Vector2(-5.,4.4),Vector2(-10.,-1.2)]

static func layout(s,n:int):
	s.blocks=[]
	s.shelves=[]
	s.fences=[]
	match n:
		29:
			# Pump rooms at opposite ends of the two galleries. Both sides
			# of the narrower tank have an uninterrupted two metre aisle.
			s.blocks=[Rect2(-12.97,-7.67,2.71,3.47),Rect2(10.32,-7.67,2.68,3.41),
				Rect2(6.12,5.87,6.89,2.51),Rect2(-5.68,-7.67,3.03,1.29)]
			s.shelves=[Rect2(-12.34,-2.08,1.62,3.26),Rect2(10.43,-1.92,1.59,3.14),
				Rect2(.48,6.42,3.42,1.28)]
		30:
			# Postal service quay. The island and the western landing ramp
			# are part of the floor, not colliders.
			s.blocks=[Rect2(-12.95,-7.64,1.99,3.02),Rect2(10.97,-7.64,2.04,3.05),
				Rect2(7.16,6.41,5.84,1.97)]
			s.shelves=[Rect2(-12.44,-1.98,1.38,3.07),Rect2(11.12,-1.94,1.21,2.86),
				Rect2(1.31,6.54,3.33,1.33)]
		31:
			# Tide palace. A round well separates the restaurant floor
			# from the rotating platter. All bridge approaches stay open.
			s.blocks=[Rect2(-12.98,-7.65,4.12,3.62),Rect2(8.86,-7.65,4.14,3.62),
				Rect2(7.51,3.47,5.49,4.9)]
			s.shelves=[Rect2(-11.89,-1.08,3.13,1.52),Rect2(8.83,-1.59,3.26,1.54),
				Rect2(1.58,6.81,3.44,1.16)]
		32:
			# Three-sided shelter with a dry apron on the long eastern
			# route. Leave both ends of the floating board accessible.
			s.blocks=[Rect2(-12.97,-7.63,4.26,3.43),Rect2(8.49,-7.63,4.52,3.67),
				Rect2(-12.97,-4.2,2.23,5.92),Rect2(10.74,-3.96,2.27,5.74),
				Rect2(7.11,1.04,1.29,3.36)]
			s.shelves=[Rect2(-5.32,-7.16,2.94,1.31),Rect2(-.88,6.64,3.14,1.22),
				Rect2(7.13,6.72,3.24,1.15)]
		33:
			# Dry dock. Service channels are left open on all four sides.
			s.blocks=[Rect2(-12.96,-7.66,2.53,3.27),Rect2(10.52,-7.66,2.48,3.26),
				Rect2(7.29,6.4,5.71,2.01)]
			s.shelves=[Rect2(-12.33,-1.97,1.67,3.31),Rect2(10.65,-1.78,1.49,3.37),
				Rect2(.76,6.56,3.59,1.34)]
		34:
			# The narrowing sides leave room for a tide gauge in the west
			# and the observatory in the east. Keep the southwest slip clear.
			s.blocks=[Rect2(-12.93,1.51,2.47,2.29),Rect2(9.72,1.94,3.29,2.43),
				Rect2(7.48,4.37,5.53,4.04)]
			s.shelves=[Rect2(2.23,6.72,2.93,1.09)]

