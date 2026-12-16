extends Node2D
const B=preload("res://battle.gd")
const SKY=preload("res://assets/bridge.png")
const INK=Color("102137f5")
const SLATE=Color("25405b")
const GOLD=Color("ffda87")
const AQUA=Color("7df3d4")
const TINT=[Color("ffa180"),Color("8ecafa"),Color("89e3bd"),Color("cda5ff")]
var clips=preload("res://idles.gd").new()
var party=B.DEFAULT.duplicate()
var pets=[0,1,2]
var slot=0
var pet_tab=false
var sim=null
var previous=""
var paused=false
var speed=1
var elapsed=0.0
var importing=0
var notice=""
var cut=0.0
var seen=false

func _process(dt):
	if importing<5:
		clips.load_clip(importing)
		importing+=1
	elif not paused:
		elapsed+=dt
	queue_redraw()

func _physics_process(dt):
	if sim==null or paused or sim.result: return
	if cut>0:
		cut=maxf(0,cut-dt)
		return
	for i in range(speed):
		sim.tick()
		if sim.last_ult>=0 and not seen:
			cut=1.1
			seen=true
			break

func start(quick=false):
	if party.count(-1)==6:
		notice="Choose a hero first."
		return
	sim=B.new(party,pets)
	paused=false
	seen=false
	cut=0
	if quick:
		for i in range(18000):
			sim.tick()
			if sim.result: break

func edit():
	if sim.result:
		previous="Last   %s   %.1fs   •   %d alive" % [sim.result,sim.clock/60.0,sim.alive().size()]
	sim=null
	notice=""

func assign(id):
	var a=pets if pet_tab else party
	var from=a.find(id)
	if from==slot and id>=0:
		a[slot]=-1
	elif from>=0 and id>=0:
		a[from]=a[slot]
		a[slot]=id
	else:
		a[slot]=id
	slot=(slot+1)%a.size()

func _input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		tap(get_local_mouse_position())

func tap(p):
	var x=p.x
	var y=p.y
	if importing<5: return
	if sim!=null:
		if cut>0:
			cut=0
			return
		if y<90:
			if x>=1130: edit()
			elif x>=1010: start()
			elif not sim.result:
				if x>=900: paused=not paused
				elif x>=810: speed=3-speed
				elif x>=685: sim.auto=not sim.auto
		elif y>=602 and not sim.result:
			var i=floori((x-20)/249)
			if i>=0 and i<sim.units.size() and sim.units[i].charge==100:
				sim.units[i].queued=true
		return
	notice=""
	if y<90:
		if x>=1120: start()
		elif x>=953: start(true)
		elif x>=824: party=B.ALT.duplicate()
		elif x>=690: party=B.DEFAULT.duplicate()
	elif y>=540 and y<600:
		if x<340:
			pet_tab=x>176
			slot=0
		elif x>1080:
			(pets if pet_tab else party)[slot]=-1
	elif y>=600:
		var id=floori((x-20)/(310 if pet_tab else 248))
		if id>=0 and id<(4 if pet_tab else 5): assign(id)
	elif y>155:
		for s in range(3 if pet_tab else 6):
			if abs(x-(960-320*s if pet_tab else 1140-184*s))< (155 if pet_tab else 90):
				slot=s

func panel(x,y,w,h,c=INK):
	var style=StyleBoxFlat.new()
	style.bg_color=c
	style.set_corner_radius_all(10)
	draw_style_box(style,Rect2(x,y,w,h))

func label(x,y,s,size=18,c=Color.WHITE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func button(x,y,w,s,active=false):
	panel(x,y,w,50,GOLD if active else SLATE)
	draw_string(ThemeDB.fallback_font,Vector2(x,y+32),s,HORIZONTAL_ALIGNMENT_CENTER,w,17,INK if active else Color.WHITE)

func bar(x,y,w,v,c):
	panel(x,y,w,7,Color("43607a"))
	if v>0: panel(x,y,w*v,7,c)

func actor(i,x,y,w,h):
	var list=clips.frames[i]
	if list.is_empty():
		var r=minf(w,h)*0.32
		draw_circle(Vector2(x,y-h*0.46),r,INK)
		draw_circle(Vector2(x,y-h*0.46),r,GOLD,false,2,true)
		label(x-r*0.36,y-h*0.46+r*0.35,B.NAMES[i][0],int(r),GOLD)
	else:
		var tex=list[int(elapsed*15)%list.size()]
		var k=minf(w/tex.get_width(),h/tex.get_height())
		var size=tex.get_size()*k
		draw_texture_rect(tex,Rect2(Vector2(x-size.x/2,y-size.y),size),false)

func orb(i,x,y,r):
	if i<0: return
	draw_circle(Vector2(x,y),r+4,INK)
	draw_circle(Vector2(x,y),r,TINT[i])
	draw_arc(Vector2(x,y),r+11,elapsed,elapsed+4.6,50,GOLD,2,true)
	for d in [-1,1]: draw_circle(Vector2(x+d*r*0.33,y),r*0.11,INK)

func _draw():
	draw_texture_rect(SKY,Rect2(-45 if sim==null else -sim.wave*30-30+sim.travel*0.31,-39,1370,771),false)
	panel(16,16,1248,68)
	if sim==null: formation()
	else: battle()

func formation():
	label(38,43,"ADVENTURE    /    01     •     BELLGLASS CAUSEWAY",14,GOLD)
	label(38,70,"Party formation",22)
	label(320,62,"%d / 5 heroes     %d / 3 pets"%[6-party.count(-1),3-pets.count(-1)],17,AQUA)
	button(695,25,117,"2 · 1 · 2")
	button(825,25,117,"2 · 2 · 1")
	button(955,25,151,"Quick test")
	button(1120,25,132,"Battle",true)
	panel(24,104,1232,48)
	label(44,135,"Select a position, then tap a card to place or swap.   •   Tap its own card to remove.",17)
	label(949,135,previous,15,AQUA)
	if pet_tab:
		for s in range(3):
			var x=960-320*s
			var id=pets[s]
			panel(x-132,210,264,289,GOLD if slot==s else INK)
			panel(x-129,213,258,283,INK)
			label(x-98,252,["FRONT    /    MAIN","CENTER","REAR"][s],17,GOLD)
			if id>=0:
				orb(id,x,331+5*sin(elapsed*2),46)
				label(x-98,427,B.PETS[id]+"    "+B.AURA[id],17)
				label(x-98,462,B.CAST[id]+"   •   Auto" if s==0 else "Passive only",16,AQUA)
			else: label(x-26,341,"Empty")
	else:
		for s in range(6):
			var x=1140-184*s
			var y=463+31*(s%2)
			var id=party[s]
			var row=floori(s/2.0)
			panel(x-88,y-272,176,309,GOLD if slot==s else INK)
			panel(x-85,y-269,170,303,Color("183049"))
			label(x-70,y-240,B.ROWS[row].to_upper()+"    0"+str(s+1),16,TINT[row])
			if id>=0:
				actor(id,x,y-8,166,213)
				label(x-70,y+21,B.NAMES[id],18)
				label(x+22,y+20,("DEF+" if row==0 else "ATK+") if B.HOME[id]==row else "",14,AQUA)
			else: label(x-34,y-90,"Empty",20)
	panel(0,540,1280,180)
	button(20,547,149,"Heroes",not pet_tab)
	button(181,547,148,"Pets",pet_tab)
	label(350,579,("Loading local clips   %d / 5"%importing) if importing<5 else notice if notice else ("Only the front pet casts. All equipped bonuses apply." if pet_tab else "Front matches gain 30 DEF. Center and rear matches gain 15% ATK."),16,AQUA)
	button(1086,547,164,"Clear slot")
	for i in range(4 if pet_tab else 5):
		var w=310 if pet_tab else 248
		var x=20+w*i
		var pos=(pets if pet_tab else party).find(i)
		panel(x,607,w-10,101,SLATE)
		if pet_tab:
			orb(i,x+48,656,24)
			label(x+96,636,B.PETS[i]+"   "+B.CAST[i],17)
			label(x+96,662,B.AURA[i],16,AQUA)
			label(x+96,689,B.ROWS[pos] if pos>=0 else "Available",15,GOLD)
		else:
			actor(i,x+42,700,76,86)
			label(x+88,635,B.NAMES[i]+("   #"+str(pos+1) if pos>=0 else ""),17,GOLD)
			label(x+88,661,B.ROWS[B.HOME[i]]+" / "+B.ROLES[i],14)
			label(x+88,687,clips.status[i],14,AQUA)

func battle():
	label(35,44,"WAVE  %d / 3    •    %s    /    %.1fs"%[sim.wave+1,B.FOES[sim.wave],sim.clock/60.0],18,GOLD)
	bar(35,60,490,sim.hp/float(B.ENEMY_HP[sim.wave]),TINT[0])
	label(548,63,str(sim.hp)+" HP",16)
	button(685,25,116,"Auto ult",sim.auto)
	button(812,25,77,str(speed)+"×")
	button(900,25,99,"Play" if paused else "Pause")
	button(1010,25,110,"Restart")
	button(1131,25,120,"Formation")
	if sim.result:
		report()
		return
	var origin=Vector2(1025+sim.travel*4,414+6*sin(elapsed*2))
	var r=50+sim.wave*17
	for i in range(sim.wave+1):
		draw_arc(origin,r+12*i,elapsed+i*2,elapsed+i*2+4.9,64,INK,8,true)
		draw_arc(origin,r+12*i,elapsed+i*2,elapsed+i*2+4.9,64,GOLD,3,true)
	draw_colored_polygon(PackedVector2Array([origin+Vector2.UP*r,origin+Vector2.RIGHT*r*0.62,origin+Vector2.DOWN*r,origin+Vector2.LEFT*r*0.62]),INK)
	draw_circle(origin,22,TINT[sim.wave])
	draw_circle(origin,9,Color.WHITE)
	if pets[0]>=0:
		orb(pets[0],100,284+6*sin(elapsed*3),24)
		panel(25,194,174,42)
		label(40,221,B.PETS[pets[0]]+"   "+(B.CAST[pets[0]] if sim.pet_flash else "%.1fs"%(sim.pet_cd/60.0)),17,GOLD)
	panel(810,102,442,158)
	for n in range(mini(4,sim.events.size())): label(834,240-29*n,sim.events[-1-n],16)
	label(834,130,"BATTLE LOG     /     Marks   %d of 8"%sim.marks,15,AQUA)
	var targets=sim.targets()
	for i in range(sim.units.size()):
		var u=sim.units[i]
		var x=735-u.s*119
		var y=527+u.s%2*30
		if u.hp>0:
			actor(u.id,x,y,130,186)
			if u.flash>0:
				draw_line(Vector2(x+35,y-100),origin,Color(GOLD,u.flash/29.0),3,true)
				panel(x-52,y-248,105,32)
				label(x-43,y-226,u.action,15,GOLD)
			panel(x-54,y-5,108,32,INK)
			label(x-46,y+17,B.NAMES[u.id],16,TINT[0] if u in targets else Color.WHITE)
		var bx=20+249*i
		panel(bx,603,239,105)
		label(bx+15,632,B.NAMES[u.id]+"    "+(str(u.hp)+" HP" if u.hp else "KO"),17)
		bar(bx+15,643,209,u.hp/float(u.maxhp),AQUA)
		label(bx+15,677,"Queued" if u.queued else "Ultimate   %d%%"%u.charge,16,GOLD)
		bar(bx+15,689,209,u.charge/100.0,GOLD)
	if cut>0:
		panel(0,172,1280,347)
		actor(sim.last_ult,404,510,400,320)
		label(658,313,B.NAMES[sim.last_ult],52,GOLD)
		label(658,371,"U L T I M A T E",24)
		label(658,430,"Tap to skip",16,AQUA)

func report():
	panel(132,118,1016,539)
	label(174,180,sim.result+"    /    %.1f s"%(sim.clock/60.0),33,GOLD)
	label(174,219,previous if previous else "Return to Formation to compare your next run.",17,AQUA)
	for i in range(6):
		label(174+i*156,270,["Hero","Damage","Healing","Taken","HP left","Ultimates"][i],16,GOLD)
	for i in range(sim.units.size()):
		var u=sim.units[i]
		for j in range(6):
			label(174+j*156,311+i*44,[B.NAMES[u.id],u.dmg,u.healing,u.taken,u.hp,u.ults][j],18)
	label(174,557,"Lead pet    %s      •      %d casts      /      %d damage      /      %d healing"%[B.PETS[pets[0]] if pets[0]>=0 else "None",sim.pet_hits,sim.pet_damage,sim.pet_heal],18,AQUA)
	label(174,611,"%d survivors     /     %d mark bursts"%[sim.alive().size(),sim.bursts],18)
