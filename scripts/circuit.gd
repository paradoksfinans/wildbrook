class_name Circuit
extends RefCounted
## The career in contests, the same for every discipline: seven leagues at home, a national tour with its championship,
## an international tour with the world championship. Also what a farm animal can learn.

## League points for places 1 to 3, and how many lift one into the next league
const POINTS: Array[int] = [3, 2, 1]
const NEED: Array[int] = [3, 6, 9, 12, 16, 20]

## place, name of the event, strength, what is special there, colours of the crowd
const NATION := {
	"kueste": ["Küstenhafen", "Hafenpreis", 4.0, {"wind": true}, ["3fa7c9", "f3f0e2"]], "moor": ["Moorheide", "Heidecup", 4.2, {"wet": true}, ["9a6fb8", "7fae4a"]],
	"burg": ["Burgstadt", "Ritterturnier", 4.5, {}, ["c4523d", "e0b04a"]], "wald": ["Waldau", "Försterpokal", 4.7, {"hour": 17.4}, ["4f8a4a", "8a5a36"]],
	"seen": ["Seenland", "Seenmeeting", 5.0, {"wet": true}, ["4a9fd0", "8fd0ee"]], "alm": ["Hochalm", "Almabtrieb-Preis", 5.3, {"long": 1}, ["f3e6d4", "c4523d"]],
	"rosen": ["Rosental", "Rosenpokal", 5.5, {}, ["e0517f", "f6d3de"]], "krone": ["Kronstadt", "Preis der Hauptstadt", 5.9, {"hour": 19.0, "long": 1}, ["8f3fa8", "f0b93e"]]}
const WORLD := {
	"at": ["Österreich", "Alpenpreis", 6.4, {"long": 1}, ["d8353f", "fbf6ea"]], "nl": ["Niederlande", "Tulpenpokal", 6.6, {"wind": true}, ["f08a2c", "3f6fc0"]],
	"fr": ["Frankreich", "Grand Prix der Provence", 6.9, {}, ["3f5fc0", "e04a42"]], "it": ["Italien", "Palio dei Fiori", 7.1, {"heat": true}, ["2f9a5a", "e04a42"]],
	"se": ["Schweden", "Mittsommerlauf", 7.3, {"hour": 19.0}, ["3f7fc8", "f6c945"]], "sc": ["Schottland", "Highland Games", 7.6, {"wet": true, "wind": true}, ["2f5f9f", "fbf6ea"]],
	"ca": ["Kanada", "Ahorncup", 7.9, {"long": 1}, ["e04a42", "fbf6ea"]], "ke": ["Kenia", "Savannenpreis", 8.2, {"heat": true, "hour": 17.4}, ["3a3a44", "c4523d"]],
	"jp": ["Japan", "Kirschblütenpokal", 8.5, {}, ["f08aa4", "fbf6ea"]], "au": ["Australien", "Outback Masters", 8.8, {"heat": true, "long": 1}, ["2f9a6a", "f6c945"]]}
const SPECIAL := {"wind": "böiger Wind", "wet": "nasser Boden", "long": "längere Strecke", "heat": "Hitze: Fehler wiegen schwerer", "hour": "am Abend"}
const PODIUMS := {"nat": 5, "int": 7}

const SKILLS := {"tempo": ["Tempo", "gauge", "läuft und fliegt schneller"], "skill": ["Geschick", "target", "trifft leichter den richtigen Moment"], "focus": ["Ruhe", "brain", "verliert bei Fehlern weniger Zeit"]}
const DRILLS := 3                # lessons an animal takes each day


# --- leagues ---------------------------------------------------------------------------

## Points for a place in a league contest: {"up", "got", "have", "need"}
static func score(d: String, place: int) -> Dictionary:
	var t := Game.tier(d)
	if t >= 6:
		return {"up": false, "got": 0, "have": 0, "need": 0}
	var got := POINTS[place - 1] if place <= 3 else 0
	var have: int = Game.rank.get(d, 0) + got
	var need := NEED[t]
	var up := have >= need
	if up:
		Game.rank[d] = 0
		if d == "race":
			Game.league = t + 1
		else:
			Game.tiers[d] = t + 1
		Game.tick_goal("region")
		if t + 1 >= 5:
			Game.tick_goal("champion")
		if t + 1 >= 6:
			Game.tick_goal("legend")
	else:
		Game.rank[d] = have
	return {"up": up, "got": got, "have": have, "need": need}


static func points_text(d: String) -> String:
	var t := Game.tier(d)
	return "höchste Liga" if t >= 6 else "Punkte %d/%d" % [Game.rank.get(d, 0), NEED[t]]


# --- tours --------------------------------------------------------------------------------

static func venues(level: String) -> Dictionary:
	return NATION if level == "nat" else WORLD


## Why a tour is still closed, or "".
static func closed(d: String, level: String) -> String:
	if level == "nat":
		return "" if Game.tier(d) >= 3 else "Ab der Platinliga in dieser Disziplin"
	if Game.tier(d) < 5:
		return "Ab der Championliga in dieser Disziplin"
	return "" if titles(d, "nat") > 0 else "Erst einmal Landesmeister werden"


static func best(d: String, id: String) -> int:
	return (Game.tour.get(d, {}) as Dictionary).get(id, 0)


static func podiums(d: String, level: String) -> int:
	var n := 0
	for id: String in venues(level):
		n += int(best(d, id) in [1, 2, 3])
	return n


static func titles(d: String, level: String) -> int:
	return (Game.titles.get(level, {}) as Dictionary).get(d, 0)


static func all_titles(level: String) -> int:
	return (Game.titles.get(level, {}) as Dictionary).size()


## Venues won, over all disciplines
static func trophies() -> int:
	var n := 0
	for d: String in Game.tour:
		for id: String in Game.tour[d]:
			n += int(Game.tour[d][id] == 1)
	return n


static func season_count() -> int:
	return (Game.day - 1) / Game.SEASON_DAYS


static func final_note(d: String, level: String) -> String:
	var have := podiums(d, level)
	if have < PODIUMS[level]:
		return "Noch %d Podestplätze auf der Tour" % (PODIUMS[level] - have)
	if Game.finals.get(level + "_" + d, -1) == season_count():
		return "In der nächsten Jahreszeit wieder"
	return ""


static func fee(level: String, final := false) -> int:
	var n: float = {"nat": 250.0, "int": 1200.0}[level] * (2.5 if final else 1.0)
	return roundi(n * (1.0 - 0.15 * Trade.stage("road")) / 10.0) * 10


static func prizes(level: String, strength: float, final := false) -> Array:
	var top: float = (900.0 + 260.0 * (strength - 4.0)) if level == "nat" else (2800.0 + 900.0 * (strength - 6.4))
	if final:
		top = 7000.0 if level == "nat" else 25000.0
	return [Trade.prize(top), Trade.prize(top * 0.55), Trade.prize(top * 0.3)]


## One event: where, how strong, what it pays.
static func event(d: String, level: String, id: String) -> Dictionary:
	if id == "final":
		var held := titles(d, level)
		return {"id": id, "level": level, "name": "Landesmeisterschaft" if level == "nat" else "Weltmeisterschaft", "place": "Kronstadt" if level == "nat" else "Weltfinale", "runs": 3,
			"strength": minf((6.2 if level == "nat" else 9.2) + 0.15 * held, 7.4 if level == "nat" else 10.4), "mods": {"long": 1}, "tones": ["f0b93e", "8f3fa8"], "prize": prizes(level, 0.0, true), "fee": fee(level, true)}
	var v: Array = venues(level)[id]
	return {"id": id, "level": level, "name": v[1], "place": v[0], "runs": 1, "strength": v[2], "mods": v[3], "tones": v[4], "prize": prizes(level, v[2]), "fee": fee(level)}


static func mods_text(m: Dictionary) -> String:
	var out: Array[String] = []
	for k: String in m:
		out.append(SPECIAL[k])
	return ", ".join(out)


## Keeps the result; returns a line about it.
static func record(d: String, e: Dictionary, place: int) -> String:
	if e.id == "final":
		Game.finals[e.level + "_" + d] = season_count()
		if place != 1:
			return "Der Titel bleibt dieses Mal woanders."
		if not Game.titles.has(e.level):
			Game.titles[e.level] = {}
		var n := titles(d, e.level) + 1
		Game.titles[e.level][d] = n
		Trade.praise(60 if e.level == "nat" else 200)
		Game.tick_goal("national" if e.level == "nat" else "world")
		if all_titles("nat") >= 5:
			Game.tick_goal("national5")
		if all_titles("int") >= Game.DISCIPLINES.size():
			Game.tick_goal("grand")
		return ("Landesmeister!" if e.level == "nat" else "Weltmeister!") if n == 1 else "Titel Nummer %d in dieser Disziplin!" % n
	if not Game.tour.has(d):
		Game.tour[d] = {}
	var old := best(d, e.id)
	if old == 0 or place < old:
		Game.tour[d][e.id] = place
	if place == 1:
		Trade.praise(8 if e.level == "nat" else 25)
	if place <= 3 and (old == 0 or old > 3):
		return "Podest! %d von %d für das Finale." % [podiums(d, e.level), PODIUMS[e.level]]
	return "Neuer Pokal für deine Sammlung!" if place == 1 and old != 1 else ""


# --- what farm animals learn -----------------------------------------------------------------

static func skills(d: Dictionary) -> Dictionary:
	if not d.has("train"):
		d["train"] = {"tempo": 15.0, "skill": 15.0, "focus": 15.0}
	return d.train


static func mean(d: Dictionary) -> float:
	var s := skills(d)
	return (s.tempo + s.skill + s.focus) / 3.0


## The best this animal can reach: good genes, rare looks and a long line of ancestors help.
static func limit(d: Dictionary) -> float:
	var look := Critters.look_of(d.kind, d.genes)
	return clampf(38.0 + look.gift * 0.5 + look.rarity * 2.0 + minf((d.gen - 1) * 1.5, 12.0), 40.0, 100.0)


static func lessons_left(d: Dictionary) -> int:
	var did: Array = d.get("drill", [-1, 0])
	return DRILLS - (did[1] if did[0] == Game.day else 0)


static func train(d: Dictionary, what: String, quality: float) -> float:
	var s := skills(d)
	var gap := maxf(limit(d) - s[what], 0.0)
	var gain := minf((1.2 + gap * 0.10) * quality * Trade.learning() * (0.85 + 0.3 * d.mood / 100.0), gap)
	s[what] += gain
	d["drill"] = [Game.day, DRILLS - lessons_left(d) + 1]
	d.trust = minf(d.trust + 1.5, 100.0)
	d.food = maxf(d.food - 6.0, 10.0)
	Game.stat("lessons")
	Game.tick_goal("train")
	Game.tick_goal("skills", int(mean(d) >= 40.0))
	return gain


## Has the animal already travelled today?
static func travelled(d: Dictionary) -> bool:
	return d.get("tour_day", -1) == Game.day


## How strong the field is in training, for a level of 0 to about 10
static func rival_skill(level: float) -> float:
	return clampf(8.0 + level * 9.0, 0.0, 100.0)
