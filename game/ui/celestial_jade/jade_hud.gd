extends Control
const Vitals = preload("vitals.gd")
const Context = preload("context.gd")
const Enemy = preload("enemy.gd")
const Skills = preload("skill_bar.gd")
const Pause = preload("pause.gd")
var vitals = Vitals.new()
var context = Context.new()
var enemy = Enemy.new()
var skills = Skills.new()
var menu = Pause.new()
var g
var linger := 0.

func _ready() -> void:
	var host := get_parent()
	g = host.game
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for part in [vitals,context,enemy,skills,menu]:
		part.bind(host)
		add_child(part)
	skills.position=Vector2(692,890)
	skills.size=Vector2(536,150)
	menu.hide()
	_process(0.)

func _process(dt: float) -> void:
	var play: bool = g.mode=="play" and not g.pathway.sitting
	var duel: bool = g.wolf_hp>0. and (g.trial.active or g.combat.locked or g.ai not in ["idle","return","dead"])
	if play:
		linger = maxf(0.,linger-dt)
		if duel or g.move!="" or g.cooldown>0 or g.arts.cd.max()>0: linger=1.45
	vitals.visible=play
	enemy.visible=play and duel
	context.visible=play
	skills.visible=play and not g.crossing.active and linger>0.
	if not skills.visible: skills.hover=-1
	context.update_context(dt,duel)
	menu.sync(dt)
	for item in [vitals,enemy,skills]:
		if item.visible: item.queue_redraw()
