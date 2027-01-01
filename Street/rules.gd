extends RefCounted
## Per-set materials and physics. Rules have no memory of their own. Mutable
## state belongs to the world (and therefore to its rewind photographs).
func begin(_s):pass
func before(_s,_a,_c):return false
func use(_s,_a,_c):return false
func handle(_s,_a):return ""
func can_catch(_s,_a,_o):return true
func ready(_s):return true
func pickup(_s,_a,_key):return true
func can_shove(_s,_a):return false
func shove(_s,_a):return false
func speed(_s,_a,v):return v
func thrown(_s,_a,_key,_forced):pass
func lands(_s,_key,_o):return false
func move(_s,_orders):pass
func badge(_s):return false
func note(_s):return ""
func floor_at(_s,_p,_r):return true
func cart_motion(_s,_c):return false
func vehicle(_s,_orders):return false
func selectable(_s,_a,_id):return true
func seat(_s,_a):return null
func receive(_s,_o):return false
