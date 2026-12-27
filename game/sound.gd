extends Node
# Short, non-musical foley. Build once and reuse on overlapping channels.
var samples={}
var pool=[]
var cursor=0

func _ready():
	if DisplayServer.get_name()=="headless": return
	var rng=RandomNumberGenerator.new()
	rng.seed=89
	for key in ["swing","hit","menu","skill","growl","step"]:
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		var seconds={"swing":.25,"hit":.32,"menu":.28,"skill":.87,"growl":.57,"step":.12}[key]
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
				"swing": sample=low*sin(PI*sqrt(p))*sin(a*(760-650*p))*.63
				"hit": sample=(.42*sin(a*(147.-90.*p))+.39*noise+.16*sin(a*1650))*exp(-p*8.)
				"menu": sample=(.09*sin(a*1180)+.07*sin(a*1799))*exp(-p*6.)
				"step": sample=(.12*low+.036*sin(a*98))*exp(-p*4.)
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

func distance_to_water(dist):
	if brook.is_inside_tree():
		brook.volume_db=-18.-minf(15.,dist*1.74)

func _exit_tree():
	if not brook.is_inside_tree() and brook.get_parent()==null: brook.free()