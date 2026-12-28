extends RefCounted
## Campaign milestones are keyed by ID. The only gate between the two lists is the real breakthrough.
const BOOK=preload("content/river.tres")
const PATH=["herbalist_home","truc_khe","outer_grove","thanh_truc","ancient_cave"]
const WEST=["","home","village","outer_exit","leave_cave"]
const EAST=["lane","forest","inner","enter_cave",""]

func done(g) -> Dictionary: return g.village.state.get("river",{})

func current(g) -> Dictionary:
	if not g.story.flags.relic: return {}
	var n:=done(g).size()
	if n==BOOK.data.split and g.pathway.realm==0: return {}
	if n>=BOOK.data.acts.size(): return {}
	return stage(n,done(g))

func stage(n:int,ledger:Dictionary) -> Dictionary:
	var part:Dictionary=BOOK.data.acts[n]
	if part.id=="load":
		part=part.duplicate()
		if ledger.get("warning")=="1":
			part.merge(BOOK.data.alternate_load,true)
		else:
			part.line="Dây đỏ đã căng. "+part.line
	return part

func valid(w:Dictionary,relic:bool,realm:int) -> bool:
	var ledger=w.get("river",{})
	if not ledger is Dictionary or ledger.size()>BOOK.data.acts.size(): return false
	if not relic and ledger.size()!=0: return false
	if realm==0 and ledger.size()>BOOK.data.split: return false
	if realm>0 and ledger.size()<BOOK.data.split: return false
	for i in ledger.size():
		var part:Dictionary=BOOK.data.acts[i]
		var result=ledger.get(part.id)
		if not w.visited.has(part.area) or not result is String: return false
		if part.has("opts"):
			if not result in ["0","1","2"] or int(result)>=part.opts.size(): return false
			if part.correct>=0 and int(result)!=part.correct: return false
		elif result!="done": return false
	if w.seen.get("exam",false)!=ledger.has("register"): return false
	var moves=w.get("strokes","")
	if not moves is String or moves.length()>4096: return false
	if not moves.is_empty():
		if not relic or ledger.size()>=BOOK.data.acts.size(): return false
		var active:Dictionary=stage(ledger.size(),ledger)
		if not active.has("solution") or not w.visited.has(active.area): return false
		if not Board.replay(active,moves): return false
	return true

func objective(g,part:Dictionary) -> Dictionary:
	var here:=PATH.find(g.village.current.region_id)
	var dest:=PATH.find(part.area)
	var place:String=g.atlas.ATLAS.data.areas[part.area].label
	var subject:String=part.site if here==dest else (WEST[here] if dest<here else EAST[here])
	var title:String=part.title if here==dest else "Tới "+place
	return {"subject":subject,"goal":title,"detail":part.arc+"\n"+part.title+"  ·  "+place+"\n"+part.detail}

func at(g,id:String) -> bool:
	var part:=current(g)
	return not part.is_empty() and part.site==id and part.area==g.village.current.region_id

func complete(g,result:="done") -> void:
	var part:=current(g)
	if part.is_empty(): return
	var w:Dictionary=g.village.state
	if not w.has("river"): w.river={}
	w.river[part.id]=result
	w.erase("strokes")
	g.story.remember(part.title+"  ·  "+part.line)
	g.story.autosave=true
	g.save_game.wait=0.
	if part.id=="register":
		g.story.start_cue(g,"exam")
		return
	g.sounds.play("resonate",1.08)
	g.say(part.line if part.get("breath",false) else "Đã xong  ·  "+part.title+"  ·  L xem bước tiếp")
	g.notice_time=4.2

func on_breath(g) -> void:
	var part:=current(g)
	if part.get("breath",false) and part.area==g.village.current.region_id:
		var marker:Vector3=g.village.current.signs[part.site].at
		if g.hero.distance_to(marker)<1.65:
			g.pathway.stand()
			complete(g)

func encounter(g,part:Dictionary) -> void:
	var s=g.story
	if part.get("breath",false):
		g.say("Đứng gần dấu ngọc và nhấn N. Ngồi yên hết một nhịp.")
		return
	if part.has("solution"):
		g.board.open_trial(part)
		return
	g.mode="talk"
	g.motor.stop_running()
	g.arts.guarding=false
	g.npc=g.village.SPEAKERS.find(part.site)
	if g.npc<0: g.npc=3 if part.id=="register" else 4
	else: g.village.state.npcs[part.site].met=true
	s.speaker=part.site if g.npc<3 else ("clerk" if g.npc==3 else "self")
	s.line=part.line
	s.happy=false
	s.history_index=-1
	s.choice=0
	s.rows.clear()
	var old:=done(g)
	if part.id=="news" and old.fever=="0":
		s.line="Ta đã giữ kín chuyện mảnh vỡ. "+part.line
	if part.id=="invite":
		s.line=("Dây đỏ đã được tháo. " if old.warning=="0" else "Đò thuốc đã trở về. ")+part.line
	if part.id=="parting" and s.receipts.has("basket_home"):
		s.line="Cái quai con buộc vẫn chắc đấy. "+part.line
	if part.has("opts"):
		for i in part.opts.size(): s.option(part.opts[i][0],"river."+str(i))
	else: s.option("Tiếp tục","river.done")
	if g.npc<3: s.option("Nói chuyện khác.","river.local")

func respond(g,key:String) -> void:
	var s=g.story
	var part:=current(g)
	if part.is_empty(): return
	if key=="river.local":
		s.greet(g)
		return
	var result:=key.trim_prefix("river.")
	if result=="done":
		g.mode="play"
		complete(g)
		return
	var i:=int(result)
	var response:String=part.opts[i][1]
	s.remember("Lâm Vân  ·  "+part.opts[i][0])
	s.remember(response)
	if part.correct>=0 and i!=part.correct:
		if part.id=="register":
			g.mode="play"
			g.say(response)
		else: s.line=response+" "+part.line
		return
	complete(g,result)
	if g.mode=="talk": s.answer(response)

class Board:
	const KEYS=[KEY_W,KEY_D,KEY_S,KEY_A]
	const DIR=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
	var part:Dictionary
	var player:Vector2i
	var stones:Array[Vector2i]=[]
	var goals:Array[Vector2i]=[]
	var volume:Array=[]
	var source:=-1
	func _init(entry:Dictionary) -> void:
		part=entry
		if part.has("cap"):
			volume=[part.cap[0],0,0]
			return
		for y in part.grid.size():
			for x in part.grid[y].length():
				var p:=Vector2i(x,y)
				match part.grid[y][x]:
					"@": player=p
					"$": stones.append(p)
					".": goals.append(p)

	func move(index:int) -> bool:
		if index<0: return false
		if not volume.is_empty():
			if index>2: return false
			if source<0:
				if volume[index]<=0: return false
				source=index
			else:
				if source==index: return false
				var n:=mini(volume[source],part.cap[index]-volume[index])
				if n<=0: return false
				volume[source]-=n
				volume[index]+=n
				source=-1
			return true
		if index>3: return false
		var next:Vector2i=player+DIR[index]
		if part.grid[next.y][next.x]=="#": return false
		var k:=stones.find(next)
		if k>=0:
			var to:Vector2i=next+DIR[index]
			if stones.has(to) or part.grid[to.y][to.x]=="#": return false
			stones[k]=to
		player=next
		return true

	func won() -> bool:
		if not volume.is_empty(): return volume==part.target
		for p in goals:
			if not stones.has(p): return false
		return true

	static func replay(entry:Dictionary,moves:String):
		var board=Board.new(entry)
		for m in moves:
			if not m in ["0","1","2","3"] or not board.move(int(m)) or board.won(): return null
		return board
