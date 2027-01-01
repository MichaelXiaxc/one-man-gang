extends RefCounted
## Rectangles are shared by the simulation and set builders. The first two
## entries of 23 are cuts through the deck. The open basin of 28 is omitted
## here so that the simulation can resolve moving ice and water separately.
static func layout(s,n:int):
	s.blocks=[]
	s.shelves=[]
	s.fences=[]
	match n:
		23:
			# Old street, river and bird stalls. A broad stone span faces a
			# narrower towpath. Both ways round connect on either bank.
			s.blocks=[Rect2(-5.6,-7.65,12.5,4.95),Rect2(-4.3,1.,11.2,2.55),
				Rect2(-12.96,-7.66,3.75,3.03),Rect2(9.76,-7.61,3.26,3.24),
				Rect2(-12.94,-1.94,2.44,3.58),Rect2(9.32,5.71,3.68,2.67)]
			s.shelves=[Rect2(-8.58,-6.74,2.36,1.29),Rect2(-7.65,1.84,1.83,1.21),
				Rect2(10.93,-.91,1.13,3.04),Rect2(2.51,6.56,3.44,1.23)]
		24:
			# Staggered edges form the inside of the turning bay. The long
			# northern arc and the opening towards the van stay clear.
			s.blocks=[Rect2(-4.3,-.8,6.9,2.66),Rect2(-3.24,1.86,4.84,.94),
				Rect2(-12.96,-7.65,3.21,2.07),Rect2(7.82,-7.65,5.19,3.51),
				Rect2(10.65,2.76,2.32,5.65),Rect2(-12.96,.16,1.91,3.23)]
			s.shelves=[Rect2(-6.94,-7.28,3.06,1.07),Rect2(2.92,-7.29,2.25,1.13),
				Rect2(6.28,6.46,2.65,1.34)]
		25:
			# A stepped inner courtyard. The sheet passes through the
			# central bay without brushing the loading balcony.
			s.blocks=[Rect2(-12.95,-7.67,4.19,2.91),Rect2(-12.95,-4.76,5.87,3.14),
				Rect2(-12.95,-1.62,2.61,3.41),Rect2(8.87,-7.67,4.16,4.24),
				Rect2(7.48,-3.43,5.55,2.74),Rect2(9.39,-.69,3.64,4.24),
				Rect2(6.43,5.38,6.6,3.),Rect2(4.59,6.66,1.84,1.72)]
			s.shelves=[Rect2(-7.76,-6.93,2.31,1.26),Rect2(-9.48,.75,1.49,2.32),
				Rect2(7.64,1.87,1.22,2.14)]
		26:
			# Dog track, lure lane and camera rail. Two routes round the
			# central fence and an open passage through it for the jump.
			s.blocks=[Rect2(-12.98,-7.64,2.22,2.85),Rect2(10.82,-7.64,2.18,2.85),
				Rect2(-4.72,-7.64,9.44,1.31),Rect2(10.84,.69,2.16,5.12)]
			s.fences=[Rect2(-8.56,-2.45,6.56,.24),Rect2(2.,-2.45,6.56,.24)]
			s.shelves=[Rect2(-12.19,-1.22,1.4,3.1),Rect2(6.21,6.02,2.85,1.47)]
		27:
			# The two intersecting tables, linens and menu stands are
			# assembled by the action crew down the middle of this garden.
			s.blocks=[Rect2(-12.99,-7.66,4.17,3.39),Rect2(8.86,-7.66,4.1,3.39),
				Rect2(-3.93,-7.66,7.86,2.15),Rect2(9.72,4.08,3.24,4.28)]
			s.shelves=[Rect2(-11.84,-1.73,2.34,1.54),Rect2(-11.84,1.07,2.34,1.54),
				Rect2(9.38,-1.58,2.58,1.69),Rect2(3.14,6.08,3.52,1.42)]
		28:
			# Water bounds x -8..9 and z -5.2..4.45. Keep access to the
			# loading ramps and both shore paths clear for the ice floe.
			s.blocks=[Rect2(-12.96,-7.65,3.74,2.45),Rect2(10.68,-7.65,2.32,2.45),
				Rect2(10.68,4.54,2.32,3.8)]
			s.shelves=[Rect2(-12.29,-2.37,1.46,2.61),Rect2(11.13,-2.97,1.04,2.84),
				Rect2(4.02,6.35,2.89,1.39)]

