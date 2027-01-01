extends RefCounted
## The winding wire sees two round supports in the simulation. Their
## silhouettes use the same centres, but they must not become box obstacles.
const STACK_BASES:=[Vector2(-3.,-1.92),Vector2(3.13,.71)]
const STACK_RADIUS:=1.02

static func layout(s,n:int):
	s.blocks=[]
	s.shelves=[]
	s.fences=[]
	match n:
		35:
			# Rain alley. The tool merchant's island counter splits the
			# high entrance into the market lane and a back passage.
			s.blocks=[Rect2(-12.97,-7.64,2.71,4.69),Rect2(-10.26,-7.64,3.05,1.19),
				Rect2(10.36,-7.64,2.65,6.91),Rect2(8.58,-7.64,1.78,2.46),
				Rect2(8.26,6.,4.75,2.4)]
			s.shelves=[Rect2(-10.63,-.68,1.38,3.24),Rect2(10.12,1.43,2.23,1.44),
				Rect2(1.13,6.37,3.44,1.39)]
		36:
			# Auction galleries follow the flared carpet. A pair of seating
			# banks lets the runners duck around either end of each row.
			s.blocks=[Rect2(-12.97,-7.64,6.15,1.78),Rect2(-4.31,-7.64,4.69,1.96),
				Rect2(9.98,-7.64,3.03,2.8),Rect2(-9.87,-3.65,1.52,3.89),
				Rect2(5.95,4.66,3.73,1.44)]
			s.shelves=[Rect2(-12.31,2.43,3.12,1.26),Rect2(9.43,-2.68,1.21,3.76),
				Rect2(.47,6.59,3.34,1.29)]
		37:
			# The steel collar steps back on both sides of the roof. Red
			# aviation lamps and the suspended catwalk sit beyond its edge.
			s.blocks=[Rect2(-12.97,-7.63,2.34,2.74),Rect2(-10.63,-7.63,3.41,.86),
				Rect2(9.75,-7.63,3.26,2.74),Rect2(7.19,-7.63,2.56,1.95),
				Rect2(10.75,5.09,2.26,3.31),Rect2(7.24,6.15,3.51,2.25)]
			s.shelves=[Rect2(-12.33,-1.89,1.72,3.23),Rect2(10.64,-2.68,1.65,3.55),
				Rect2(1.28,6.51,3.36,1.35)]
		38:
			# The two offset heat exchangers leave a second route behind
			# each stack. Both circular foundations are clear on all sides.
			s.blocks=[Rect2(-12.97,-7.63,3.42,3.39),Rect2(7.04,-7.63,5.97,2.16),
				Rect2(-7.53,-4.43,1.48,3.9),Rect2(6.38,.37,1.51,4.46),
				Rect2(9.94,3.86,3.07,4.54)]
			s.shelves=[Rect2(-12.27,-1.26,1.85,3.57),Rect2(.36,-7.13,3.4,1.52),
				Rect2(.83,6.58,3.58,1.21)]
		39:
			# The south planter divides the two ends of the conservatory.
			# The central crescent splits walkers into the sunlit promenade
			# along the glass and a shorter zigzag through the lower garden.
			s.blocks=[Rect2(-2.14,2.97,4.67,5.43),Rect2(-6.1,-2.39,2.41,2.82),
				Rect2(-3.69,-4.4,7.03,3.58),Rect2(3.34,-2.53,2.84,3.),
				Rect2(-12.97,-3.4,4.4,1.88),Rect2(8.49,-.08,4.52,2.59),
				Rect2(-12.97,-7.66,3.13,2.04)]
			s.shelves=[Rect2(-12.34,1.12,3.26,1.34),Rect2(6.47,4.91,3.81,1.22)]
		40:
			# Airport terminal. The holding pens alternate with open bays
			# at the ends of the conveyors. The exit court stays open.
			s.blocks=[Rect2(-12.97,-7.64,1.64,3.17),Rect2(9.84,-7.64,3.17,2.3),
				Rect2(-1.52,6.24,5.13,2.16),Rect2(9.33,5.99,3.68,2.41),
				Rect2(11.51,2.94,1.5,3.05)]
			s.shelves=[Rect2(-12.54,-1.78,1.23,3.39),Rect2(11.51,-2.89,.98,3.35),
				Rect2(5.79,6.22,1.39,1.76)]
