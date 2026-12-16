extends RefCounted
# All tuning values are original trial settings. Slot 0 is the foremost position.
const NAMES = ["Galahad","Crassa","Tina","Caira","Eva"]
const ROLES = ["Guardian","Brawler","Weaver","Scout","Healer"]
const ROWS = ["Front","Center","Rear"]
const HOME = [0,0,1,2,2]
const MAX_HP = [1540,1120,740,800,690]
const POWER = [40,63,62,67,32]
const DEFENSE = [94,46,20,22,16]
const INTERVAL = [81,66,82,58,80]
const PETS = ["Ember","Dew","Moss","Star"]
const AURA = ["+8% attack","+10% HP","+15 defense","+8% haste"]
const CAST = ["Flare","Mend","Shelter","Nova"]
const FOES = ["Glass sentinel","Gale eye","Bell guardian"]
const ENEMY_HP = [2850,4000,9400]
const DEFAULT = [0,1,2,-1,3,4]
const ALT = [0,1,2,3,4,-1]
var party = []
var pets = []
var units = []
var wave = 0
var hp = ENEMY_HP[0]
var clock = 0
var travel = 96
var pulse = 114
var strikes = 0
var pet_cd = 300
var pet_hits = 0
var pet_damage = 0
var pet_heal = 0
var pet_flash = 0
var marks = 0
var bursts = 0
var auto = true
var result = ""
var last_ult = -1
var lock = 0
var events = []
var kind = ""
var target = -1

static func valid(a,n,cap):
	var seen = []
	for i in a:
		if i == -1: continue
		if i < 0 or i >= n or i in seen: return false
		seen.append(i)
	return seen.size() <= cap

func _init(lineup=DEFAULT,companions=[0,1,2]):
	assert(lineup.size()==6 and valid(lineup,5,5) and lineup.count(-1)<6)
	assert(companions.size()==3 and valid(companions,4,3))
	party = lineup.duplicate()
	pets = companions.duplicate()
	for s in range(6):
		var id = party[s]
		if id < 0: continue
		var match_row = HOME[id]==floori(s/2.0)
		var life = roundi(MAX_HP[id]*(1.10 if 1 in pets else 1.0))
		var atk = roundi(POWER[id]*(1.08 if 0 in pets else 1.0)*(1.15 if match_row and s>=2 else 1.0))
		var defense = DEFENSE[id]+(15 if 2 in pets else 0)+(30 if match_row and s<2 else 0)
		units.append(dict_unit(id,s,life,atk,defense))

func dict_unit(id,s,life,atk,defense):
	return {"id":id,"s":s,"maxhp":life,"hp":life,"atk":atk,"def":defense,
		"combo":0,"charge":0,"cool":195+id*25,"wait":s*5,"shield":0,
		"action":"","flash":0,"queued":false,"dmg":0,"healing":0,"taken":0,"ults":0}

func log_event(note):
	events.append("%05.1f  %s" % [clock/60.0,note])
	if events.size()>120: events.pop_front()

func alive():
	return units.filter(func(u): return u.hp>0)

func targets():
	var living = alive()
	if living.is_empty(): return []
	if wave==2 and strikes%3==2: return living
	if wave==1 and strikes%2==0: return [living.back()]
	return [living.front()]

func recover(u,value):
	var amount = mini(u.maxhp-u.hp,value)
	u.hp += amount
	return amount

func act(u):
	var damage = u.atk
	var healing = 0
	u.wait = roundi(INTERVAL[u.id]/(1.08 if 3 in pets else 1.0))
	if u.charge==100 and (auto or u.queued) and lock==0:
		u.action = "Ultimate"
		u.charge = 0
		u.queued = false
		u.ults += 1
		lock = 24
		last_ult = u.id
		damage *= 5
		if u.id==4:
			for other in alive(): healing += recover(other,220)
		if u.id==0:
			for other in alive(): other.shield = maxi(150,other.shield)
		log_event(NAMES[u.id]+" • Ultimate")
	elif u.cool==0:
		u.action = "Skill_1"
		u.cool = 480
		damage *= 2
		u.charge = mini(100,u.charge+20)
		if u.id==4:
			var weak = alive().front()
			for other in alive():
				if other.hp*weak.maxhp < weak.hp*other.maxhp: weak=other
			healing = recover(weak,300)
		if u.id==0: u.shield = maxi(u.shield,165)
	else:
		u.action = "Attack_"+str(u.combo+1)
		damage = roundi(damage*[0.9,1.0,1.25][u.combo])
		u.combo = (u.combo+1)%3
		u.charge = mini(100,u.charge+10)
	if u.id==2 and u.action!="Ultimate":
		marks += 1
		if marks==8:
			marks=0
			bursts+=1
			damage+=u.atk*3
			u.action="Skill_2"
			log_event("Tina • 8 marks")
	u.healing += healing
	u.flash = 23
	u.dmg += mini(damage,hp)
	hp = maxi(0,hp-damage)

func pet_cast():
	var lead = pets[0]
	if lead<0: return
	pet_hits+=1
	pet_flash=40
	log_event(PETS[lead]+" • "+CAST[lead])
	var strongest = 0
	for u in alive():
		strongest = maxi(strongest,u.atk)
		if lead==1: pet_heal+=recover(u,92)
		if lead==2: u.shield=maxi(95,u.shield)
		if lead==3: u.charge=mini(100,u.charge+18)
	if lead==0:
		var damage = mini(hp,2*strongest)
		hp-=damage
		pet_damage+=damage

func tick():
	if result: return
	clock+=1
	last_ult=-1
	lock=maxi(0,lock-1)
	pet_flash=maxi(0,pet_flash-1)
	for u in units: u.flash=maxi(0,u.flash-1)
	if travel>0:
		travel-=1
		return
	pet_cd-=1
	if pet_cd<=0:
		pet_cd=480
		pet_cast()
	for u in units:
		if hp<=0: break
		if u.hp==0: continue
		u.cool=maxi(0,u.cool-1)
		u.wait-=1
		if u.wait<=0: act(u)
	if hp<=0:
		if wave==2: result="Victory"
		else:
			wave+=1
			hp=ENEMY_HP[wave]
			travel=90
			marks=0
			pulse=114
			strikes=0
		return
	pulse-=1
	if pulse==0:
		var victims=targets()
		for u in victims:
			var hit = roundi(([270,335,445][wave] if victims.size()==1 else 265)*100.0/(100+u.def))
			var guard=mini(hit,u.shield)
			u.shield-=guard
			hit=mini(u.hp,hit-guard)
			u.hp-=hit
			u.taken+=hit
			log_event(NAMES[u.id]+"   −"+str(hit)+("   KO" if u.hp==0 else ""))
		strikes+=1
		pulse=114
		if alive().is_empty(): result="Defeat"
