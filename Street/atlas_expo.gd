extends RefCounted
## Built architecture shared by the physical simulation and the model shop.
static func layout(s,n:int):
    s.blocks=[]
    s.shelves=[]
    s.fences=[]
    match n:
        17:
            # A puck can rebound off the perimeter boards. Two gaps in front.
            s.blocks=[Rect2(-8.86,-5.22,17.72,.28),Rect2(-8.86,-4.94,.28,10.16),
                Rect2(8.58,-4.94,.28,10.16),Rect2(-8.58,4.94,2.13,.28),
                Rect2(-3.58,4.94,9.79,.28),Rect2(-3.64,-.69,7.28,.72)]
            s.shelves=[Rect2(-12.18,-2.4,2.26,3.94),Rect2(9.94,-3.84,2.15,3.82),
                Rect2(-6.62,-7.19,5.89,1.06),Rect2(.67,-7.19,5.89,1.06)]
        18:
            # Throw across the lip of the ring. A board sits on the sawdust.
            s.blocks=[Rect2(-12.99,-1.12,8.68,.48),Rect2(3.87,-1.12,9.13,.48),
                Rect2(-12.98,-7.57,4.36,3.72),Rect2(8.19,-7.57,4.81,3.72),
                Rect2(-12.9,.18,3.48,3.29),Rect2(9.72,3.02,3.28,5.33)]
            s.fences=[Rect2(-4.31,-1.12,8.18,.48)]
            s.shelves=[Rect2(-6.72,-4.35,2.52,1.32),Rect2(.91,-6.65,3.42,1.19),
                Rect2(-8.16,.72,2.96,1.37),Rect2(5.78,4.57,2.62,1.59)]
        19:
            # Chimneys and clothes lines. Leave the east-west crosswind open.
            s.blocks=[Rect2(-13.,-7.61,4.69,2.93),Rect2(6.65,-7.64,6.4,2.27),
                Rect2(-13.,-1.62,5.66,.6),Rect2(-4.,-1.62,6.46,.6),
                Rect2(6.14,-1.62,6.89,.6),Rect2(1.87,2.31,1.88,6.14)]
            s.shelves=[Rect2(-5.28,-6.26,3.11,.94),Rect2(8.28,.45,3.68,1.31),Rect2(-11.83,.76,3.28,1.61)]
        20:
            # Kiln to the east. Workbenches on the staggered service aisles.
            s.blocks=[Rect2(8.99,-7.52,3.96,2.44),Rect2(4.53,-7.62,.55,4.11),
                Rect2(4.53,.31,.55,8.1),Rect2(-3.33,-7.68,.55,8.18),
                Rect2(-3.33,4.15,.55,4.26),Rect2(-12.91,-7.56,6.56,4.34)]
            s.fences=[Rect2(4.53,-3.51,.55,3.82),Rect2(-3.33,.50,.55,3.65)]
            s.shelves=[Rect2(-11.29,.58,3.94,1.25),Rect2(-1.15,-3.71,2.25,1.31),
                Rect2(1.29,4.61,2.12,1.37),Rect2(7.05,2.41,3.77,1.18)]
        21:
            # Left return lane, open playfield for the bumpers and paddles.
            s.blocks=[Rect2(-13.,-7.74,2.27,11.27),Rect2(10.75,-7.74,2.3,16.14),
                Rect2(-10.73,-7.6,21.48,1.23),Rect2(-7.04,-4.49,.47,8.7),
                Rect2(-2.02,4.92,7.75,.48)]
            s.shelves=[Rect2(7.33,4.62,2.05,2.65)]
        22:
            # First two footprints are open voids flanking the balance bridge.
            s.blocks=[Rect2(-5.,-7.68,10.,4.48),Rect2(-5.,.4,10.,7.98),
                Rect2(-13.,-7.65,3.01,3.56),Rect2(10.04,-7.65,3.01,3.56)]
            s.shelves=[Rect2(-8.37,-5.96,2.18,1.41),Rect2(-10.85,1.51,2.64,1.38),
                Rect2(6.43,2.32,1.34,3.73),Rect2(9.84,5.2,2.08,1.46)]
