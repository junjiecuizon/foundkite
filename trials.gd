extends SceneTree
const B=preload("res://battle.gd")
func _init():
	var results=[]
	for line in [B.DEFAULT,B.ALT,[4,3,2,-1,1,0],[1,0,2,-1,3,4],[0,-1,1,2,3,4]]:
		var row=[]
		for p in [[0,1,2],[1,0,2],[2,0,1],[3,0,1],[-1,-1,-1]]:
			var b=B.new(line,p)
			for i in range(12000):
				b.tick()
				if b.result: break
			row.append({"order":line,"pets":p,"time":b.clock/60.0,"result":b.result,"party":b.units,"casts":b.pet_hits,"petDamage":b.pet_damage,"petHealing":b.pet_heal,"events":b.events,"burst":b.bursts})
		results.append(row)
	var f=FileAccess.open("res://trials.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(results))
	f.close()
	quit()
