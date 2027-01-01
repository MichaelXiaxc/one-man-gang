extends RefCounted
const Sim=preload("res://sim.gd")
static func keys(s,line):
    var held=[]
    for part in line.split(" ",false):
        var chunk=part.split(":")
        var now=chunk[0].split("+")
        var d=Vector2(int("D" in now)-int("A" in now),int("S" in now)-int("W" in now))
        for j in int(chunk[1]) if chunk.size()>1 else 2:
            var use="E" in now and not "E" in held
            var toss="F" in now and not "F" in held
            var push="Space" in now and not "Space" in held
            s.step(Sim.command(d,"Shift" in now,use,"E" in now,toss,push))
            held=now
    return s
static func run(n,line,prior=[]):
    return keys(Sim.new(n,prior),line)
