class_name Genetics
extends RefCounted
## Genes, inheritance, looks, rarity and family ties of horses.
## A horse is a plain Dictionary, so it saves as it is.

const STATS: Array[String] = ["speed", "stamina", "jump", "accel", "mind", "agility", "tough", "nerve"]
const STAT_NAMES := {
	"speed": "Geschwindigkeit", "stamina": "Ausdauer", "jump": "Sprungkraft", "accel": "Beschleunigung",
	"mind": "Intelligenz", "agility": "Beweglichkeit", "tough": "Robustheit", "nerve": "Nervenstärke"}
const STAT_ICONS := {
	"speed": "wind", "stamina": "heart-pulse", "jump": "chevrons-up", "accel": "zap",
	"mind": "brain", "agility": "route", "tough": "shield", "nerve": "eye"}

## How often the second allele (1) of each gene occurs among horses without known parents.
const WILD := {"E": 0.6, "A": 0.5, "C": 0.16, "Z": 0.12, "T": 0.16, "L": 0.08, "F": 0.35, "G": 0.22, "S": 0.3, "P": 0.3, "R": 0.07, "X": 0.05, "M": 0.0}

## No horse is best at everything: the potentials of all eight together stay under this.
const BUDGET := 650.0

const RARITY: Array[String] = ["Gewöhnlich", "Ungewöhnlich", "Selten", "Episch", "Legendär", "Mythisch"]
const RARITY_COLOR: Array[Color] = [Color("8b8f96"), Color("4f9d4a"), Color("3f86d1"), Color("9155c9"), Color("e2862c"), Color("d8413f")]

const PERSONALITY := {
	"Anhänglich": "Vertraut dir schneller und kommt zu dir.",
	"Verspielt": "Freut sich doppelt über Beschäftigung.",
	"Ehrgeizig": "Gibt im Rennen etwas mehr.",
	"Gemütlich": "Verbraucht beim Training weniger Energie.",
	"Neugierig": "Lernt etwas schneller.",
	"Stur": "Vertraut langsam, dafür im Rennen zäh.",
	"Mutig": "Bleibt im Gedränge ruhig.",
	"Sozial": "Ist mit Artgenossen zufriedener."}

const MARE_NAMES: Array[String] = ["Luna", "Bella", "Daisy", "Aurora", "Flora", "Hazel", "Mila", "Romy", "Wanda", "Juno", "Fenja", "Tilda", "Maja", "Ronja", "Elfe", "Malve", "Nuala", "Ivy"]
const STALLION_NAMES: Array[String] = ["Shadow", "Thunder", "Apollo", "Falko", "Merlin", "Bruno", "Castor", "Odin", "Nero", "Hasko", "Tamino", "Birko", "Quentin", "Leander", "Rasmus", "Arvid", "Jaro", "Milo"]


static func roll_wild(quality: float, spread := 11.0) -> Dictionary:
	var genes := {}
	for g: String in WILD:
		genes[g] = [int(randf() < WILD[g]), int(randf() < WILD[g])]
	var q := {}
	for s in STATS:
		q[s] = [_allele(randfn(quality, spread)), _allele(randfn(quality, spread))]
	return {"genes": genes, "q": _balance(q)}


static func _allele(v: float) -> float:
	return clampf(v, 20.0, 99.0)


## What the two alleles of a stat make together: the stronger one counts more.
static func express(pair: Array) -> float:
	return maxf(pair[0], pair[1]) * 0.62 + minf(pair[0], pair[1]) * 0.38


static func potential(horse: Dictionary, stat: String) -> float:
	var v := express(horse.q[stat])
	if stat in ["tough", "nerve"]:
		v -= horse.get("inbred", 0.0) * 60.0
	return clampf(v, 15.0, 99.0)


static func _balance(q: Dictionary) -> Dictionary:
	var sum := 0.0
	for s in STATS:
		sum += express(q[s])
	if sum > BUDGET:
		# the three strongest talents stay, the others give way
		var order := STATS.duplicate()
		order.sort_custom(func(a: String, b: String) -> bool: return express(q[a]) > express(q[b]))
		var keep := 0.0
		for k in 3:
			keep += express(q[order[k]])
		var f := (BUDGET - keep) / maxf(sum - keep, 1.0)
		for k in range(3, order.size()):
			q[order[k]] = [q[order[k]][0] * f, q[order[k]][1] * f]
	return q


static func cross(sire: Dictionary, dam: Dictionary) -> Dictionary:
	var genes := {}
	for g: String in WILD:
		genes[g] = [sire.genes.get(g, [0, 0])[randi() % 2], dam.genes.get(g, [0, 0])[randi() % 2]]
		if randf() < 0.006 and g != "M":
			genes[g][randi() % 2] = 1
	var q := {}
	for s in STATS:
		q[s] = [_allele(sire.q[s][randi() % 2] + randfn(0.6, 3.0)), _allele(dam.q[s][randi() % 2] + randfn(0.6, 3.0))]
	return {"genes": genes, "q": _balance(q)}


static func _has(genes: Dictionary, g: String) -> bool:
	return genes.has(g) and genes[g][0] + genes[g][1] > 0


static func _both(genes: Dictionary, g: String) -> bool:
	return genes.has(g) and genes[g][0] + genes[g][1] == 2


## The visible side of the genes: colors, pattern, name of the coat, rarity points.
static func look_of(genes: Dictionary) -> Dictionary:
	var black := _has(genes, "E")
	var bay := black and _has(genes, "A")
	var cream: int = genes.C[0] + genes.C[1]
	var silver := _has(genes, "Z") and black
	var flaxen := _both(genes, "F") and not black
	var coat: Color
	var mane: Color
	var leg: Color
	var title: String
	var points := 0
	var marks: Array[String] = []
	if not black:
		coat = Color("b4623a"); mane = Color("8f4527"); title = "Fuchs"
		if flaxen:
			mane = Color("f2dcaa"); marks.append("Helle Mähne"); points += 1
		leg = coat
	elif bay:
		coat = Color("8d5330"); mane = Color("2b211d"); leg = Color("33261f"); title = "Brauner"
	else:
		coat = Color("3a3432"); mane = Color("231f1f"); leg = Color("2c2726"); title = "Rappe"
	if cream == 1:
		points += 1
		if not black:
			coat = Color("e0ac5c"); mane = Color("f8ecd2"); leg = coat; title = "Palomino"
		elif bay:
			coat = Color("d6ae74"); leg = Color("4a382c"); title = "Falbe"
		else:
			coat = Color("584a42"); title = "Rauchrappe"
	elif cream == 2:
		points += 3
		coat = Color("f4e7d0"); mane = Color("fdf8ec"); leg = coat; title = "Cremello"
	if silver and cream < 2:
		points += 2
		mane = Color("dfe1e4")
		marks.append("Silberne Mähne")
		if not bay and cream == 0:
			coat = Color("66554d"); leg = Color("4d413b"); title = "Silberrappe"
	var patches := _has(genes, "T")
	var spots := _has(genes, "L")
	if patches:
		points += 1
		title += "-Schecke"
	if spots:
		points += 2
		title += " mit Tupfen" if patches else "-Tigerschecke"
	var roan := _has(genes, "R")
	if roan:
		points += 1
		title = "Stichelhaar-" + title if title.length() < 12 else title
		marks.append("Stichelhaar")
	var stars := _both(genes, "X")
	if stars:
		points += 3
		marks.append("Sternenfell")
	var moon := _both(genes, "M")
	if moon:
		points += 5
		coat = Color("b4c8ee"); mane = Color("f4faff"); leg = Color("8fa6d6"); title = "Mondpferd"
		marks.append("Mondglanz")
	elif _has(genes, "M"):
		marks.append("Ein Hauch von Mondlicht")
	var gold := _both(genes, "G")
	if gold:
		points += 2
		marks.append("Goldene Augen")
	var big := _both(genes, "S")
	if big:
		points += 1
		marks.append("Stattliche Statur")
	var rarity := 0
	if points >= 7: rarity = 5
	elif points >= 5: rarity = 4
	elif points >= 3: rarity = 3
	elif points == 2: rarity = 2
	elif points == 1: rarity = 1
	return {"coat": coat, "mane": mane, "leg": leg, "title": title, "patches": patches, "spots": spots,
		"eye": Color("d99a1f") if gold else Color("241713"), "gold": gold, "scale": 1.07 if big else 1.0, "roan": roan, "stars": stars, "moon": moon,
		"rarity": rarity, "points": points, "marks": marks}


static func has_sprint(horse: Dictionary) -> bool:
	return _both(horse.genes, "P")


## Kinship of two horses, 0 for strangers, 0.25 for full siblings or parent and child.
static func kinship(a: int, b: int, book: Dictionary, depth := 0) -> float:
	if a < 0 or b < 0 or depth > 12 or not book.has(a) or not book.has(b):
		return 0.0
	if a == b:
		return 0.5
	if a < b:
		var t := a
		a = b
		b = t
	var h: Dictionary = book[a]   # the younger one
	return 0.5 * (kinship(h.sire, b, book, depth + 1) + kinship(h.dam, b, book, depth + 1))


## Tries many foals on paper: the range of each stat and the odds of each coat.
static func forecast(sire: Dictionary, dam: Dictionary, inbred: float) -> Dictionary:
	var low := {}
	var high := {}
	var coats := {}
	var rarity := [0, 0, 0, 0, 0, 0]
	var values := {}
	for s in STATS:
		values[s] = []
	const N := 240
	for i in N:
		var f := cross(sire, dam)
		f["inbred"] = inbred
		for s in STATS:
			values[s].append(potential(f, s))
		var l := look_of(f.genes)
		coats[l.title] = coats.get(l.title, 0) + 1
		rarity[l.rarity] += 1
	for s in STATS:
		values[s].sort()
		low[s] = values[s][int(N * 0.05)]
		high[s] = values[s][int(N * 0.95)]
	var names := coats.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return coats[a] > coats[b])
	var list: Array = []
	for n: String in names.slice(0, 4):
		list.append([n, roundi(100.0 * coats[n] / N)])
	for r in 6:
		rarity[r] = roundi(100.0 * rarity[r] / N)
	return {"low": low, "high": high, "coats": list, "rarity": rarity}


static func breeding_value(horse: Dictionary) -> int:
	var v: Array[float] = []
	for s in STATS:
		v.append(potential(horse, s))
	v.sort()
	return clampi(roundi((v[7] + v[6] + v[5]) / 3.0 * 0.6 + (v[4] + v[3] + v[2] + v[1] + v[0]) / 5.0 * 0.4), 1, 100)


static func kind_of(horse: Dictionary) -> String:
	var sprint := potential(horse, "speed") + potential(horse, "accel")
	var distance := potential(horse, "stamina") + potential(horse, "tough")
	var jumper := potential(horse, "jump") + potential(horse, "agility")
	var best := maxf(sprint, maxf(distance, jumper))
	if best - minf(sprint, minf(distance, jumper)) < 10.0:
		return "Allrounder"
	if best == sprint:
		return "Sprinter"
	return "Langstreckler" if best == distance else "Springtalent"
