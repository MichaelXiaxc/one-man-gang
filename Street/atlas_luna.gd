extends RefCounted
## Chapters 41 through 48. Only permanent rectangular structures and
## breakable stock go in the tables. The simulation owns round supports,
## the pier, handling equipment, ramps and the moving parts of the parade.
const WATER_Y:=-.16
const MIRROR_POOL:=Rect2(-9.1,-5.31,18.2,9.65)
const ARCH_CENTRES:=[Vector2(3.7,-2.72),Vector2(-2.74,.75)]
const ARCH_SPAN:=5.35
const ARCH_RADIUS:=.476
const ARCH_POSTS:=[Vector2(1.025,-2.72),Vector2(6.375,-2.72),
	Vector2(-5.415,.75),Vector2(-.065,.75)]
const MOON_POOL:=[Vector2(-9.7,-5.3),Vector2(6.6,-5.3),Vector2(6.6,-1.2),
	Vector2(3.1,3.4),Vector2(-6.24,3.4),Vector2(-9.7,-.66)]
const MOON_RAMP:=Rect2(-5.83,3.4,4.7,.7)
const STACK_BASES:=[Vector2(8.71,-1.14),Vector2(6.36,2.64)]
const STACK_RADIUS:=.931

static func layout(s,n:int):
	s.blocks=[]
	s.shelves=[]
	s.fences=[]
	match n:
		41:
			# A walk all the way around the lantern pool is still possible.
			s.blocks=[Rect2(-12.97,-7.63,1.79,3.82),Rect2(11.16,-7.63,1.85,3.47),
				Rect2(7.06,6.45,5.95,1.95)]
			s.shelves=[Rect2(-12.54,-1.38,1.34,3.17),Rect2(11.21,-1.78,1.16,3.29),
				Rect2(.42,6.51,3.61,1.42)]
		42:
			# Stepped west stand. The whole eastern side opens to the field.
			s.blocks=[Rect2(-12.97,-7.63,2.8,2.85),Rect2(-10.17,-7.63,2.65,.927),
				Rect2(-12.97,-2.68,2.76,3.78),Rect2(7.39,6.517,5.62,1.883)]
			s.shelves=[Rect2(-.29,6.63,3.49,1.27),Rect2(11.847,-6.91,.644,3.18)]
		43:
			# Two towers flank the proscenium. The diagonal touring stage
			# has no interior fixtures to catch the brims of the three hats.
			s.blocks=[Rect2(-12.97,-7.63,2.073,3.78),Rect2(11.167,-7.63,1.843,3.66),
				Rect2(-.82,6.517,4.14,1.883)]
			s.shelves=[Rect2(-12.493,-1.61,1.482,3.38),Rect2(11.216,-1.628,1.21,3.4),
				Rect2(7.323,6.596,3.431,1.27)]
		44:
			# Offsetting the two gates leaves room for an inner and outer
			# passage. The entire south run from 4.08 to 6.84 remains open.
			s.blocks=[Rect2(-12.97,-7.63,4.42,2.391),Rect2(8.983,-7.63,4.027,2.021),
				Rect2(-12.97,1.642,3.73,2.263),Rect2(9.012,6.96,3.998,1.44)]
			s.shelves=[Rect2(-10.57,-3.061,1.36,2.68),Rect2(-4.872,-7.18,3.53,1.27),
				Rect2(2.136,6.971,3.833,1.054)]
		45:
			# A stepped hill market with two openings along the east wall.
			s.blocks=[Rect2(-12.97,-7.63,2.466,3.7),Rect2(-10.504,-7.63,3.244,1.127),
				Rect2(10.987,-7.63,2.023,3.81),Rect2(10.989,-1.278,2.021,3.646),
				Rect2(7.68,6.49,5.33,1.91)]
			s.shelves=[Rect2(-12.46,-.93,1.942,3.263),Rect2(-.138,6.613,3.674,1.24)]
		46:
			# The diagonal press and roller occupy the long unobstructed
			# centre, with continuous narrow footways close to the shops.
			s.blocks=[Rect2(-12.989,-7.63,1.38,3.37),Rect2(9.824,-7.63,3.186,2.104),
				Rect2(7.86,6.928,5.15,1.472)]
			s.shelves=[Rect2(-12.481,-1.757,.877,3.176),Rect2(11.536,-2.107,.862,3.404),
				Rect2(.424,6.975,3.52,1.061)]
		47:
			# Leave both track boundaries open. Patisserie stands sit
			# beyond the outside bend and the departure straight.
			s.blocks=[Rect2(10.663,-7.63,2.347,1.953),Rect2(7.138,6.973,5.872,1.427)]
			s.shelves=[Rect2(-.582,6.963,3.873,1.094)]
		48:
			# A cut in the western sill joins the sloping landing. The
			# south and west approaches are free of stock and buildings.
			s.blocks=[Rect2(-12.989,-7.63,1.161,3.586),Rect2(10.236,-7.63,2.774,2.741),
				Rect2(8.985,5.691,4.025,2.709)]
			s.shelves=[Rect2(11.567,-2.239,.917,3.498)]
