extends SceneTree
const B=preload("res://battle.gd")
func _init():
	call_deferred("check")
func check():
	assert(not B.valid([0,0],5,5))
	assert(not B.valid([0,1,2,3,4,5],6,5))
	var b=B.new()
	assert(b.targets()[0].id==0)
	b.units[0].hp=0
	assert(b.targets()[0].id==1)
	b.wave=1
	assert(b.targets()[0].id==4)
	b.wave=2
	b.strikes=2
	assert(b.targets().size()==4)
	var a=B.new()
	var c=B.new(B.DEFAULT,[1,0,2])
	assert(a.units==c.units)
	a.pet_cast()
	c.pet_cast()
	assert(a.pet_damage>0 and c.pet_damage==0)
	var d=B.new(B.DEFAULT,[-1,1,2])
	d.pet_cast()
	assert(d.pet_hits==0 and d.units[0].maxhp==a.units[0].maxhp)
	var t=a.units[2]
	for k in range(8):
		a.act(t)
		if k<3: assert(t.action=="Attack_"+str(k+1))
	assert(a.marks==0 and a.bursts==1)
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	for i in range(8): await process_frame
	print("Idle status ",scene.clips.status)
	scene.tap(Vector2(970,360))
	scene.tap(Vector2(120,659))
	assert(scene.party==[1,0,2,-1,3,4])
	scene.tap(Vector2(210,569))
	scene.tap(Vector2(389,659))
	assert(scene.pets==[1,0,2])
	await process_frame
	scene.tap(Vector2(710,46))
	scene.tap(Vector2(991,46))
	assert(scene.sim.result=="Victory")
	var ticks=scene.sim.clock
	await process_frame
	scene.tap(Vector2(1070,45))
	scene.set_physics_process(false)
	scene.speed=2
	for i in range(2500):
		scene._physics_process(1.0/60)
		if i%100==0: await process_frame
		if scene.cut: scene.tap(Vector2(500,500))
		if scene.sim.result: break
	assert(scene.sim.clock==ticks)
	scene.tap(Vector2(1200,45))
	assert(scene.sim==null)
	print("PASS formation, passives, lead pet, targeting, combo, marks, instant vs 2x, UI and return")
	quit()
