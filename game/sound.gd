extends Node
# Short, non-musical foley. Build once and reuse on overlapping channels.
var samples={}
var pool=[]
var cursor=0
var music_enabled:=true
var music:=AudioStreamPlayer.new()

func _process(d: float) -> void:
	if not music.is_inside_tree(): return
	var g=get_parent()
	var db: float=-19. if g.mode in ["play","title"] else -24.
	if not music_enabled: db=-80.
	music.volume_db=move_toward(music.volume_db,db,32.*d)
	if not music.playing and music_enabled: music.play()
	elif not music_enabled and music.volume_db<=-80.: music.stop()

func _ready():
	if DisplayServer.get_name()=="headless": return
	var rng=RandomNumberGenerator.new()
	rng.seed=89
	for key in ["swing","hit","menu","skill","growl","step","wood","parry","invoke","roar","rupture","breath","resonate","ascend","brew"]:
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		var seconds={"swing":.25,"hit":.32,"menu":.28,"skill":.87,"growl":.57,"step":.12,"wood":.18,"parry":.3,"invoke":.43,"roar":.79,"rupture":.49,"breath":1.35,"resonate":.46,"ascend":1.42,"brew":.66}[key]
		var pcm=PackedByteArray()
		var count=int(seconds*wav.mix_rate)
		pcm.resize(count*2)
		var low=0.
		for i in count:
			var t=float(i)/wav.mix_rate
			var p=t/seconds
			var noise=rng.randf_range(-1,1)
			low=lerpf(low,noise,.15)
			var a=TAU*t
			var sample=0.
			match key:
				"breath": sample=low*.34*sin(PI*p)*sin(PI*p)
				"resonate": sample=(sin(a*1320.)*.155+sin(a*2083.)*.065+noise*.03)*exp(-5.*p)
				"ascend": sample=(low*.62+sin(a*(216.+83.*p))*.065+sin(a*1421.)*.11)*sin(PI*sqrt(p))
				"brew": sample=(low*.38+sin(a*(310.+1160.*p))*.12)*pow(maxf(0.,sin(p*PI*5.)),3.)
				"parry": sample=(.12*sin(a*2081)+.14*sin(a*3317)+.32*noise*exp(-42.*p))*exp(-4.*p)
				"invoke": sample=(low*.66+sin(a*(480.+p*570.))*.09)*sin(PI*sqrt(p))
				"roar": sample=(low*.75+.16*sin(a*(92.-42.*p)+sin(113.*t)))*sin(PI*sqrt(p))
				"rupture": sample=(low*.9+noise*.18+.27*sin(a*(118.-59.*p)))*exp(-4.7*p)
				"swing": sample=low*sin(PI*sqrt(p))*sin(a*(760-650*p))*.63
				"hit": sample=(.42*sin(a*(147.-90.*p))+.39*noise+.16*sin(a*1650))*exp(-p*8.)
				"menu": sample=(.09*sin(a*1180)+.07*sin(a*1799))*exp(-p*6.)
				"step": sample=(.12*low+.036*sin(a*98))*exp(-p*4.)
				"wood": sample=(.13*sin(a*173)+.09*sin(a*321)+.15*low)*exp(-p*6.)
				"growl": sample=(.22*sin(a*(77.-22.*p)+sin(a*22))*sin(a*43)+low*.34)*sin(p*PI)
				"skill": sample=(sin(a*1261)+sin(a*1921.1)+sin(a*2525.1)+low*7.)*.135*exp(-p*4.)
			pcm.encode_s16(2*i,int(clampf(sample,-1.,1.)*32766*minf(t*400.,1.)*(1.-p)))
		wav.data=pcm
		samples[key]=wav
	for i in 8:
		var out=AudioStreamPlayer.new()
		add_child(out)
		pool.append(out)
	ambience(rng)
	var theme: AudioStreamOggVorbis=preload("res://art/TrucKhe90.ogg")
	theme.loop=true
	music.stream=theme
	music.volume_db=-42.
	add_child(music)
	music.play()

func play(key,pitch=1.):
	if pool.is_empty(): return
	var out=pool[cursor]
	cursor=(cursor+1)%pool.size()
	out.stream=samples[key]
	out.pitch_scale=pitch
	out.play()


# Flowing water with random drips and leaf noise. Seamless noise loop.
var brook=AudioStreamPlayer.new()
func ambience(rng):
	var wav=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=22050
	var count=4*wav.mix_rate
	var pcm=PackedByteArray()
	pcm.resize(count*2)
	var bass=0.
	var mid=0.
	var slow=0.
	var bubble=0.
	var hz=0.
	var phase=0.
	for i in count:
		var noise=rng.randf_range(-1.,1.)
		bass=lerpf(bass,noise,.029)
		mid=lerpf(mid,noise,.34)
		slow=lerpf(slow,noise,.0003)
		if rng.randf()<.0011:
			bubble=rng.randf_range(.016,.063)
			hz=rng.randf_range(420.,1660.)
		phase+=TAU*hz/wav.mix_rate
		bubble*=.997
		hz*=1.00012
		var stream=(bass*1.22+mid*.42+noise*.061)*(1.+slow*9.)+bubble*sin(phase)
		pcm.encode_s16(2*i,int(29000*clampf(stream,-1.,1.)))
	wav.data=pcm
	wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wav.loop_end=count
	brook.stream=wav
	brook.volume_db=-29
	add_child(brook)
	brook.play()

func distance_to_water(pos: Vector3):
	if brook.is_inside_tree():
		var spray=1.-smoothstep(1.,8.,pos.distance_to(Vector3(4.4,1.,-14.)))
		brook.volume_db=-18.-minf(15.,absf(pos.x-4.2)*1.74)+spray*7.
		brook.pitch_scale=.97-.27*spray

func _exit_tree():
	if not music.is_inside_tree() and music.get_parent()==null: music.free()
	if not brook.is_inside_tree() and brook.get_parent()==null: brook.free()