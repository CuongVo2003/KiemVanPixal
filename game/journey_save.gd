extends RefCounted
var MANUAL="user://truc-khe-hand.json"
var AUTO="user://truc-khe-auto.json"
var format_version:=1
var KEY="truc_khe_restore"
const GROUPS={
	"journey":["quest","hp","qi","stamina","battle_time","dodges","retries","damage_taken","shake_enabled","feedback"],
	"path":["realm","progress","essence","opened","method","herbs","dew","stock","respawn","potion_cd","boosted","cycles"],
	"arts":["points","ranks","slots","unarmed","cd","dash_cd"],
	"chapter":["flags","owned","gear","silver","merit","inside","sequence","route","motive","donations","logbook"],
	"trial":["cleared"]
}
var confirm:=""
var wait:=0.
var failed:=false
var saved_flash:=0.

func targets(g) -> Dictionary:
	return {"journey":g,"path":g.pathway,"arts":g.arts,"chapter":g.story,"trial":g.trial}

func capture(g) -> Dictionary:
	var data={"record":g.story.record(g),"version":format_version,"at":[g.hero.x,g.hero.y,g.hero.z],"view":g.cam.selected,"music":g.sounds.music_enabled,"q_cd":g.cooldown}
	var sections:=targets(g)
	for section in GROUPS:
		data[section]={}
		for key in GROUPS[section]: data[section][key]=sections[section].get(key)
	return data

func number(value) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(value) and value>=0 and value<1000000000

func integer(value,lo: int,hi: int) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and value>=lo and value<=hi and value==floorf(value)

func valid(g,data) -> bool:
	if not data is Dictionary or data.get("version")!=format_version: return false
	if not integer(data.get("view"),0,3) or not data.get("music") is bool or not number(data.get("q_cd")): return false
	if not data.get("at") is Array or data.at.size()!=3: return false
	for coord in data.at:
		if typeof(coord) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(coord): return false
	var groups:=targets(g)
	for section in GROUPS:
		if not data.get(section) is Dictionary: return false
		for key in GROUPS[section]:
			var v=data[section].get(key)
			var model=groups[section].get(key)
			if key in ["route","motive"]:
				if not integer(v,-1,3 if key=="route" else 2): return false
				continue
			if key=="logbook":
				if not v is Array or v.size()>36: return false
				for msg in v:
					if not msg is String or msg.length()>1024: return false
				continue
			match typeof(model):
				TYPE_ARRAY:
					if not v is Array or v.size()!=model.size(): return false
					for i in v.size():
						if model[i] is bool:
							if not v[i] is bool: return false
						elif key=="gear":
							if not integer(v[i],-1,5): return false
						elif key=="respawn":
							if typeof(v[i]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(v[i]) or v[i]< -1. or v[i]>45.: return false
						elif not number(v[i]): return false
				TYPE_DICTIONARY:
					if not v is Dictionary: return false
					for name in model:
						if not v.get(name) is bool: return false
				TYPE_BOOL:
					if not v is bool: return false
				TYPE_INT,TYPE_FLOAT:
					if not number(v): return false
	var a=data.arts
	var p=data.path
	var c=data.chapter
	var j=data.journey
	if not integer(j.quest,0,2) or j.hp<=0 or j.hp>120 or j.qi>100 or j.stamina>100: return false
	if not integer(p.realm,0,2) or not integer(p.method,0,mini(p.realm,1)) or p.progress>g.pathway.LIMITS[int(p.realm)]: return false
	if not integer(c.sequence,0,3): return false
	for i in 3:
		if c.gear[i]==-1 and i==2: continue
		if not integer(c.gear[i],2*i,2*i+1) or not c.owned[int(c.gear[i])]: return false
	for rank in a.ranks:
		if not integer(rank,0,3): return false
	for slot in a.slots:
		if not integer(slot,0,6) or a.ranks[int(slot)]==0 or a.slots.count(slot)!=1: return false
	if c.flags.report and j.quest!=2: return false
	if c.flags.ending!=(p.realm==2): return false
	if p.realm>0 and not c.flags.relic: return false
	if c.flags.ending and (not c.flags.member or c.motive<0 or c.route<0): return false
	return true

func read_data(g,file: String) -> Dictionary:
	if not FileAccess.file_exists(file): return {}
	var input:=FileAccess.open(file,FileAccess.READ)
	if not input or input.get_length()>131072: return {}
	var data=JSON.parse_string(input.get_as_text())
	input.close()
	if valid(g,data): return data
	return {}

func safe(g) -> bool:
	return not g.trial.active and g.ai in ["idle","dead"] and not g.crossing.active and g.move=="" and g.hp>0 and g.motor.is_on_floor() and not g.pathway.breaking and g.dying<=0.

func store_game(g,file: String) -> bool:
	if FileAccess.file_exists(file):
		var existing:=FileAccess.open(file,FileAccess.READ)
		if not existing: return false
		if existing.get_length()>131072: return false
		var previous=JSON.parse_string(existing.get_as_text())
		existing.close()
		if previous is Dictionary and number(previous.get("version")) and previous.version>format_version: return false
	var temp:=file+".tmp"
	var backup:=file+".bak"
	var out:=FileAccess.open(temp,FileAccess.WRITE)
	if not out: return false
	out.store_string(JSON.stringify(capture(g)))
	out.flush()
	var ok:=out.get_error()==OK
	out.close()
	if not ok or read_data(g,temp).is_empty(): return false
	if FileAccess.file_exists(file) and not read_data(g,file).is_empty():
		if DirAccess.rename_absolute(file,backup)!=OK: return false
	if DirAccess.rename_absolute(temp,file)!=OK:
		if not FileAccess.file_exists(file) and FileAccess.file_exists(backup): DirAccess.rename_absolute(backup,file)
		return false
	return true

func tick(g,d: float) -> void:
	saved_flash=maxf(0.,saved_flash-d)
	wait=maxf(0.,wait-d)
	if not g.story.autosave or (wait>0. and (g.mode!="victory" or failed)) or not safe(g): return
	failed=not store_game(g,AUTO)
	if not failed: saved_flash=1.55
	wait=10. if failed else 1.25
	g.story.autosave=failed
	if failed: g.say("Không thể tự lưu   ·   Hãy thử F5")

func manual(g) -> void:
	if not safe(g):
		g.say("Chỉ lưu khi đứng vững ngoài giao đấu")
		return
	g.say("Đã lưu hành trình" if store_game(g,MANUAL) else "Không ghi được bản lưu")

func load_slot(g,file: String) -> void:
	var data:=read_data(g,file)
	var backup:=data.is_empty()
	if backup: data=read_data(g,file+".bak")
	if data.is_empty():
		confirm="Không có bản lưu hợp lệ"
		return
	g.get_tree().set_meta(KEY,[data,backup])
	g.get_tree().reload_current_scene()

func restore(g) -> void:
	var tree=g.get_tree()
	if not tree.has_meta(KEY): return
	var load_info=tree.get_meta(KEY)
	tree.remove_meta(KEY)
	var data=load_info[0]
	apply_sections(g,data)
	restore_location(g,data)
	g.mode="victory" if g.story.flags.ending else "play"
	g.say("Đã khôi phục từ bản dự phòng" if load_info[1] else "Đã tải hành trình")

func apply_sections(g,data: Dictionary) -> void:
	var groups:=targets(g)
	for section in GROUPS:
		for key in GROUPS[section]:
			var obj=groups[section]
			var model=obj.get(key)
			var v=data[section][key]
			if key=="logbook": model.assign(v)
			elif model is Array:
				for i in model.size():
					if model[i] is int: model[i]=int(v[i])
					else: model[i]=v[i]
			elif model is int: obj.set(key,int(v))
			else: obj.set(key,v)
	g.cam.select_view(int(data.view),true)
	g.sounds.music_enabled=data.music
	g.cooldown=data.q_cd

func restore_location(g,data: Dictionary) -> void:
	if g.quest==2:
		g.wolf_hp=0.
		g.ai="dead"
	var pos:=Vector3(data.at[0],data.at[1],data.at[2])
	if g.story.inside:
		if absf(pos.x)>5.84 or absf(pos.z+65.)>4.3: pos=g.story.SECRET+Vector3.BACK
	elif pos.y< -2.4 or pos.y>2.1 or pos.z< -13. or pos.z>5.7 or pos.x< -12.8 or pos.x>15.9:
		pos=Vector3(-2.92,0,.44)
	g.hero=pos
	g.focus=pos
