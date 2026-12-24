class_name Finds
extends RefCounted
## Everything one can discover beside the animals: insects, plants, fossils, minerals, shells, fish, treasures and
## places. Grouped in sets of the museum. What has been found is counted in Game.finds, what the museum has in Game.museum.

const CATS := {"insect": ["Insekten", "bug"], "plant": ["Pflanzen", "flower-2"], "fossil": ["Urzeit und Altertum", "bone"], "mineral": ["Mineralien", "gem"], "shell": ["Muscheln und Meer", "shell"], "fish": ["Fische", "fish"], "treasure": ["Schätze", "map"]}
const RARE: Array[String] = ["häufig", "selten", "sehr selten", "legendär"]
const ODDS: Array[float] = [1.0, 0.38, 0.13, 0.04]
const WORTH: Array[int] = [18, 55, 160, 480]
const ZONES := {"valley": "Wildbrook-Tal", "village": "Dorf", "wood": "Whisperwood", "sunny": "Sonnenfelder", "lake": "Kristallsee", "island": "Paradiesinsel", "silver": "Silberberge", "frost": "Frosttal", "arena": "Königliche Arena", "ranch": "Großes Gestüt"}

## set -> name, category, coins for a full set, finds: id -> [name, zones, seasons (0 spring to 3 winter), hours, rarity, colour, colour 2]
## Empty zones, seasons or hours mean: everywhere, always.
const SETS := {
	"meadow": {"name": "Falter der Wiesen", "cat": "insect", "coins": 700, "all": {
		"lemon": ["Zitronenfalter", ["valley", "sunny", "ranch"], [0, 1], [7, 18], 0, "f6e04a", "fff6b0"], "peacockfly": ["Tagpfauenauge", ["valley", "village", "sunny"], [0, 1, 2], [8, 18], 0, "d9502f", "4a78c8"],
		"swallow": ["Schwalbenschwanz", ["sunny", "ranch"], [1], [9, 17], 1, "f8e08a", "3a3a48"], "bluefly": ["Himmelsbläuling", ["valley", "lake"], [0, 1], [8, 18], 0, "6fa8f0", "e8f2ff"],
		"admiral": ["Admiral", ["village", "arena", "valley"], [1, 2], [8, 19], 1, "3a2f38", "e8582f"], "aurora": ["Aurorafalter", ["valley", "sunny"], [0], [6, 11], 2, "fff6ea", "ff9a3c"]}},
	"woodbugs": {"name": "Krabbler im Wald", "cat": "insect", "coins": 900, "all": {
		"stag": ["Hirschkäfer", ["wood"], [1], [17, 24], 2, "4a2f28", "7a4a34"], "ladybug": ["Marienkäfer", ["wood", "valley", "village"], [0, 1, 2], [], 0, "e0402f", "2a2428"],
		"rosebug": ["Rosenkäfer", ["wood", "arena"], [0, 1], [8, 19], 1, "3fae5a", "c8f0a0"], "glowbug": ["Glühwürmchen", ["wood", "lake"], [1], [20, 4], 1, "c8f04a", "3a4030"],
		"firebug": ["Feuerwanze", ["wood", "village"], [0, 1, 2], [], 0, "e8502f", "2a2020"], "moonmoth": ["Mondspinner", ["wood"], [], [21, 4], 3, "bfe8d8", "f6fff0"]}},
	"waterbugs": {"name": "Flieger am Wasser", "cat": "insect", "coins": 900, "all": {
		"dragon": ["Blaue Königslibelle", ["lake", "valley"], [1], [8, 19], 1, "2f7fd8", "a0e0f8"], "damsel": ["Prachtlibelle", ["lake"], [0, 1], [8, 18], 0, "2fb8a8", "c0fff0"],
		"mayfly": ["Eintagsfliege", ["lake", "valley"], [0], [16, 21], 1, "d8d0a8", "fffbe8"], "island1": ["Tropenfalter", ["island"], [], [7, 19], 1, "ff6a9a", "ffd24a"],
		"island2": ["Smaragdfalter", ["island"], [], [7, 19], 2, "1fae7a", "a8ffd0"], "island3": ["Atlasspinner", ["island"], [], [20, 5], 3, "c8703a", "ffe0a8"]}},
	"highbugs": {"name": "Hoch oben und eiskalt", "cat": "insect", "coins": 1200, "all": {
		"apollo": ["Apollofalter", ["silver"], [0, 1], [9, 17], 2, "f6f6f0", "e04a42"], "alpbug": ["Alpenbock", ["silver"], [1, 2], [], 1, "7fa8d0", "2f3a50"],
		"stonefly": ["Silberfliege", ["silver", "arena"], [], [], 0, "b8c4d0", "f0f6ff"], "snowflea": ["Schneefloh", ["frost"], [], [], 0, "4a5878", "c8d8f0"],
		"icemoth": ["Frostspanner", ["frost"], [2, 3], [16, 24], 1, "d8e8f6", "ffffff"], "polarfly": ["Polarlichtfalter", ["frost"], [], [20, 5], 3, "6fe8c0", "c890ff"]}},

	"spring": {"name": "Blüten im Frühling", "cat": "plant", "coins": 500, "all": {
		"snowdrop": ["Schneeglöckchen", ["valley", "wood"], [0, 3], [], 0, "fbfdf6", "7fae4a"], "cowslip": ["Schlüsselblume", ["valley", "sunny"], [0], [], 0, "f6d84a", "7fae4a"],
		"violet": ["Waldveilchen", ["wood"], [0], [], 0, "8a5fd0", "5f8a4a"], "lily": ["Maiglöckchen", ["wood"], [0], [], 1, "ffffff", "4f8a4a"], "checker": ["Schachblume", ["lake", "valley"], [0], [], 2, "b04a8a", "f0c0e0"]}},
	"herbs": {"name": "Kräutergarten", "cat": "plant", "coins": 700, "all": {
		"camomile": ["Kamille", ["sunny", "valley"], [0, 1, 2], [], 0, "fffdf0", "f6c945"], "mint": ["Wilde Minze", ["lake", "valley"], [], [], 0, "6fc890", "3f8a5a"],
		"sage": ["Wiesensalbei", ["sunny", "ranch"], [1], [], 0, "6f6fd0", "5f8a4a"], "thyme": ["Bergthymian", ["silver"], [1, 2], [], 1, "d08ac8", "6f8a5a"], "arnica": ["Arnika", ["silver", "ranch"], [1], [], 1, "f6a52c", "6f8a4a"], "clover4": ["Vierblättriger Klee", ["ranch", "valley", "sunny"], [], [], 3, "4fb85a", "a0e890"]}},
	"farflowers": {"name": "Blüten aus der Ferne", "cat": "plant", "coins": 1200, "all": {
		"hibiscus": ["Hibiskus", ["island"], [], [], 0, "ff4a6a", "f6c945"], "orchid": ["Inselorchidee", ["island"], [], [], 2, "f0a0e8", "ffffff"], "edelweiss": ["Edelweiß", ["silver"], [], [], 2, "f6f6ea", "d8d8a0"],
		"icerose": ["Eisrose", ["frost"], [], [], 1, "a8d8f6", "ffffff"], "frostfern": ["Frostfarn", ["frost"], [], [], 0, "8fc8d8", "e0f6ff"], "queenlily": ["Königslilie", ["arena"], [], [], 2, "f0b93e", "fff6d8"], "moonflower": ["Mondblume", ["wood", "lake"], [], [20, 5], 3, "d0e0ff", "8fa8f0"]}},

	"saurus": {"name": "Der Donnerriese der Urzeit", "cat": "fossil", "coins": 3000, "all": {
		"s_skull": ["Schädel", ["silver"], [], [], 2, "e8dcc0", "b8a880"], "s_spine": ["Rückenwirbel", ["silver", "sunny"], [], [], 1, "e8dcc0", "b8a880"], "s_rib": ["Rippenbogen", ["sunny", "ranch"], [], [], 1, "e8dcc0", "b8a880"],
		"s_leg": ["Vorderbein", ["ranch", "arena"], [], [], 1, "e8dcc0", "b8a880"], "s_tail": ["Schwanzwirbel", ["silver", "arena"], [], [], 1, "e8dcc0", "b8a880"], "s_claw": ["Riesenkralle", ["frost"], [], [], 2, "d8ccb0", "a89870"]}},
	"seafossil": {"name": "Meer der Urzeit", "cat": "fossil", "coins": 1400, "all": {
		"ammonite": ["Ammonit", ["silver", "valley"], [], [], 0, "c8a878", "8a6a48"], "trilobite": ["Trilobit", ["valley", "arena"], [], [], 1, "8a7a68", "c8b898"], "seastarf": ["Versteinerter Seestern", ["lake", "island"], [], [], 1, "d8b890", "a08058"],
		"fishf": ["Fischabdruck", ["lake", "sunny"], [], [], 0, "c8b898", "7a6a58"], "sharktooth": ["Haizahn", ["lake", "island"], [], [], 0, "e8e4d8", "a8a498"], "plesio": ["Flosse eines Meeresriesen", ["island"], [], [], 3, "d0c0a0", "8a7a60"]}},
	"iceage": {"name": "Eiszeit", "cat": "fossil", "coins": 2000, "all": {
		"tusk": ["Mammutzahn", ["frost"], [], [], 2, "f0e8d0", "c0b090"], "furprint": ["Pfotenabdruck", ["frost", "wood"], [], [], 0, "a8a090", "787060"], "amber": ["Bernstein mit Mücke", ["wood", "frost"], [], [], 2, "f0a82c", "fff0a0"], "fernf": ["Farnabdruck", ["wood", "valley"], [], [], 0, "8a9078", "586048"], "eggf": ["Versteinertes Ei", ["frost", "silver"], [], [], 3, "d8d0c0", "988870"]}},
	"oldtimes": {"name": "Alte Zeiten", "cat": "fossil", "coins": 1600, "all": {
		"coin1": ["Kupfermünze", ["village", "valley"], [], [], 0, "c07a48", "f0b888"], "coin2": ["Silbermünze", ["arena", "ranch", "village"], [], [], 1, "c0c8d0", "f6f8fa"], "shoe": ["Uraltes Hufeisen", ["ranch", "sunny"], [], [], 0, "8a7060", "b89a80"],
		"jug": ["Tonkrug", ["valley", "sunny"], [], [], 0, "c8784a", "e8a878"], "buckle": ["Rittergürtel", ["arena"], [], [], 1, "d0a840", "f6e090"], "brooch": ["Fibel mit Drachen", ["wood", "arena"], [], [], 2, "50a890", "e0c050"], "crownpiece": ["Zacken einer Krone", ["arena", "ranch"], [], [], 3, "f0c030", "fff0a0"]}},

	"stones": {"name": "Steine der Berge", "cat": "mineral", "coins": 1500, "all": {
		"quartz": ["Bergkristall", ["silver"], [], [], 0, "e8f4ff", "ffffff"], "pyrite": ["Katzengold", ["silver"], [], [], 0, "d8b850", "fff0a8"], "malachite": ["Malachit", ["silver"], [], [], 1, "2fa070", "a0e8c0"],
		"agate": ["Achat", ["silver"], [], [], 1, "d0805a", "ffe0c8"], "garnet": ["Granat", ["silver"], [], [], 1, "b02848", "ff90a8"], "opal": ["Regenbogenopal", ["silver"], [], [], 3, "f0d8ff", "a0f0e0"]}},
	"gems": {"name": "Kristallkammer", "cat": "mineral", "coins": 2500, "all": {
		"amethyst": ["Amethyst", ["silver"], [], [], 0, "9a60d8", "e0c0ff"], "citrine": ["Citrin", ["silver"], [], [], 1, "f0c030", "fff6b8"], "aqua": ["Aquamarin", ["silver"], [], [], 1, "60c8e0", "d8f8ff"],
		"emerald": ["Smaragd", ["silver"], [], [], 2, "20a060", "a0ffc8"], "ruby": ["Rubin", ["silver"], [], [], 2, "e02848", "ffa0b0"], "stardiamond": ["Sterndiamant", ["silver"], [], [], 3, "f0f8ff", "c0d8ff"]}},

	"beach": {"name": "Strandgut", "cat": "shell", "coins": 1100, "all": {
		"heartshell": ["Herzmuschel", ["lake", "island"], [], [], 0, "f8d8c0", "e8a890"], "spiral": ["Turmschnecke", ["lake", "island"], [], [], 0, "e8c898", "a87850"], "scallop": ["Jakobsmuschel", ["lake", "island"], [], [], 0, "f8a888", "fff0e0"],
		"cowrie": ["Kaurischnecke", ["island"], [], [], 1, "c89868", "fff6e8"], "urchin": ["Seeigelschale", ["lake", "island"], [], [], 1, "a880c0", "e8d8f0"], "nautilus": ["Perlboot", ["island"], [], [], 2, "f8f0e0", "d87848"], "blackpearl": ["Schwarze Perle", ["island"], [], [], 3, "38384a", "9090b8"]}},

	"pondfish": {"name": "Teich und Bach", "cat": "fish", "coins": 900, "all": {
		"roach": ["Rotauge", ["valley"], [], [], 0, "b8c0b0", "e86a4a"], "tench": ["Schleie", ["valley", "wood"], [0, 1], [], 0, "6a8040", "c8c078"], "gudgeon": ["Gründling", ["valley"], [], [], 0, "a89870", "e0d8b8"],
		"goldfish": ["Goldorfe", ["valley"], [1, 2], [8, 18], 1, "f8a030", "fff0c0"], "eel": ["Aal", ["valley", "wood"], [], [20, 5], 1, "4a5048", "a0a890"], "catfish": ["Wels", ["wood"], [], [19, 6], 2, "585868", "b0a8a8"]}},
	"lakefish": {"name": "Tiefen des Kristallsees", "cat": "fish", "coins": 1500, "all": {
		"char": ["Seesaibling", ["lake"], [2, 3, 0], [], 0, "5a8a80", "f08050"], "whitefish": ["Renke", ["lake"], [], [], 0, "c0d0d8", "f8fcff"], "zander": ["Zander", ["lake"], [], [17, 7], 1, "8a9860", "e8e8c8"],
		"salmon": ["Lachs", ["lake"], [2], [], 1, "f09078", "d8dce0"], "sturgeon": ["Stör", ["lake"], [], [], 2, "707888", "d0d4d8"], "crystalfish": ["Kristallfisch", ["lake"], [], [20, 5], 3, "a0e8ff", "f0ffff"]}},
	"seafish": {"name": "Rund um die Insel", "cat": "fish", "coins": 1500, "all": {
		"clown": ["Clownfisch", ["island"], [], [], 0, "ff8030", "ffffff"], "bluetang": ["Doktorfisch", ["island"], [], [], 0, "3060e0", "f8e040"], "puffer": ["Kugelfisch", ["island"], [], [], 1, "e8d080", "fffbe8"],
		"seahorse": ["Seepferdchen", ["island"], [], [], 1, "f0c050", "e87850"], "ray": ["Rochen", ["island"], [], [], 2, "8890a8", "e8ecf4"], "rainbowfish": ["Regenbogenfisch", ["island"], [], [6, 10], 3, "f060a0", "60e0d0"]}},

	"treasure": {"name": "Großvaters Schatzkarten", "cat": "treasure", "coins": 8000, "all": {
		"t_flute": ["Hirtenflöte", ["valley"], [], [], 2, "a87848", "f0d8a8"], "t_compass": ["Goldener Kompass", ["lake"], [], [], 2, "e8b840", "fff6d0"], "t_bell": ["Glocke der alten Mühle", ["village"], [], [], 2, "c89840", "f0d890"], "t_lantern": ["Bergmannslampe", ["silver"], [], [], 2, "808890", "ffd860"],
		"t_ring": ["Ring des Waldkönigs", ["wood"], [], [], 2, "50b070", "f0d060"], "t_idol": ["Lachende Holzfigur", ["island"], [], [], 2, "a06840", "ffb060"], "t_skate": ["Schlittschuh aus Silber", ["frost"], [], [], 2, "c0d0e0", "f8fcff"], "t_cup": ["Vergessener Pokal", ["arena"], [], [], 2, "f0c040", "fff0b0"],
		"t_spur": ["Sporn eines Boten", ["ranch"], [], [], 2, "b0b8c0", "e8a040"], "t_seed": ["Kästchen mit Sternensaat", ["sunny"], [], [], 2, "7060c0", "fff080"]}}}

## Treasure maps: riddle and the spot to dig
const MAPS := {
	"t_flute": ["Wo die Tiere trinken lernen, zähl die Schritte vom Zaun nach Süden, bis das Gras am höchsten steht.", Vector2(-33.0, 40.0)],
	"t_bell": ["Der Brunnen singt. Geh von ihm nach Norden, bis das Pflaster endet.", Vector2(26.0, -21.0)],
	"t_ring": ["Die alten Steine halten Wache. Ihr König schläft in ihrem Rücken, wo die Sonne untergeht.", Vector2(-50.0, -121.0)],
	"t_seed": ["Weit hinter dem Tor im Süden, wo die wilden Pferde am liebsten galoppieren.", Vector2(-20.0, 128.0)],
	"t_compass": ["Am Seeufer, wo der Sand der Morgensonne am nächsten liegt.", Vector2(166.0, 96.0)],
	"t_idol": ["Auf der Insel, am südlichsten Fleck, an dem die Füße noch trocken bleiben.", Vector2(118.0, 131.0)],
	"t_lantern": ["In den Silberbergen, ganz im Osten, wo der Bergmann seine letzte Pause machte.", Vector2(164.0, -200.0)],
	"t_skate": ["Vor dem Eissee, nach Süden, wo man die Schlittschuhe anzog.", Vector2(-26.0, -188.0)],
	"t_cup": ["Hinter dem Ring der Champions, wo ihn kein Zuschauer sieht.", Vector2(232.0, -66.0)],
	"t_spur": ["Beim Großen Gestüt, im letzten Winkel im Südosten.", Vector2(272.0, 38.0)]}

## Places worth a look: name, where, how near one must come
const PLACES := {
	"p_farm": ["Großvaters Hof", Vector2(-33, 3), 6.0], "p_pond": ["Steg am Hofteich", Vector2(-62, -0.6), 4.0], "p_bridge": ["Alte Bachbrücke", Vector2(0, 0), 7.0], "p_well": ["Brunnen von Wildbrook", Vector2(26, 0), 6.0], "p_track": ["Rennbahn", Vector2(60, -58), 16.0],
	"p_stones": ["Steinkreis", Vector2(-40, -119), 6.0], "p_mere": ["Waldweiher", Vector2(-50, -99), 6.0], "p_deep": ["Tiefster Whisperwood", Vector2(-62, -128), 9.0],
	"p_south": ["Ende der Sonnenfelder", Vector2(-10, 150), 12.0], "p_sunwest": ["Westwiese der Wildpferde", Vector2(-60, 90), 11.0], "p_ford": ["Südbrücke", Vector2(0, 104), 9.0],
	"p_shore": ["Goldstrand", Vector2(150, 88), 9.0], "p_reeds": ["Schilfufer", Vector2(72, 146), 10.0], "p_isle": ["Herz der Paradiesinsel", Vector2(118, 118), 6.0],
	"p_peak": ["Nordgrat", Vector2(92, -232), 12.0], "p_mine": ["Alte Mine", Vector2(108, -190), 9.0], "p_eastrock": ["Ostfels", Vector2(166, -168), 12.0], "p_ice": ["Eissee", Vector2(-26, -192), 8.0], "p_icewest": ["Windecke im Frosttal", Vector2(-62, -232), 11.0],
	"p_ring": ["Königlicher Ring", Vector2(212, -92), 10.0], "p_arenanorth": ["Königsgarten", Vector2(256, -130), 12.0], "p_manor": ["Herrenhaus", Vector2(222, 2), 9.0], "p_ranchend": ["Obstwiese des Gestüts", Vector2(270, 30), 12.0]}

const TITLES := [[0, "Neugieriger Blick"], [15, "Spurensucher"], [35, "Entdecker"], [60, "Naturforscher"], [85, "Kurator"], [110, "Legende der Sammler"]]

static var _index := {}


static func info(id: String) -> Array:
	if _index.is_empty():
		for s: String in SETS:
			for f: String in SETS[s].all:
				_index[f] = [s, SETS[s].all[f]]
	return _index.get(id, [])[1]


static func set_of(id: String) -> String:
	info(id)
	return _index[id][0]


static func total() -> int:
	info("lemon")
	return _index.size()


static func cat(id: String) -> String:
	return SETS[set_of(id)].cat


static func icon(id: String) -> String:
	return CATS[cat(id)][1]


static func worth(id: String) -> int:
	return roundi(WORTH[info(id)[4]] * (1.0 + 0.2 * Trade.stage("museum")) * (2.0 if cat(id) in ["fossil", "treasure"] else 1.0) / 5.0) * 5


static func in_time(hours: Array, hour: float) -> bool:
	if hours.is_empty():
		return true
	return hour >= hours[0] and hour < hours[1] if hours[0] < hours[1] else hour >= hours[0] or hour < hours[1]


## What one could find here and now, of a category
static func near(category: String, zone: String, hour: float) -> Array:
	var out: Array = []
	for s: String in SETS:
		if SETS[s].cat != category:
			continue
		for id: String in SETS[s].all:
			var f: Array = SETS[s].all[id]
			if (f[1].is_empty() or zone in f[1]) and (f[2].is_empty() or Game.season() in f[2]) and in_time(f[3], hour):
				out.append(id)
	return out


## Picks one of a list by rarity; what is still unknown comes a little more often.
static func draw(list: Array, luck := 0.0) -> String:
	var sum := 0.0
	var w: Array[float] = []
	for id: String in list:
		var odds: float = ODDS[info(id)[4]] * (1.0 + luck * info(id)[4]) * (1.6 if not Game.finds.has(id) else 1.0)
		w.append(odds)
		sum += odds
	var r := randf() * sum
	for i in list.size():
		r -= w[i]
		if r <= 0.0:
			return list[i]
	return list[-1] if not list.is_empty() else ""


static func known() -> int:
	return Game.finds.size()


static func held(id: String) -> int:
	return (Game.finds.get(id, {}) as Dictionary).get("n", 0)


## Takes it home; true when it is new.
static func take(id: String) -> bool:
	var fresh: bool = not Game.finds.has(id)
	if fresh:
		Game.finds[id] = {"n": 0, "day": Game.day}
		for n in [15, 40, 80]:
			if known() >= n:
				Game.tick_goal("finds%d" % n)
	Game.finds[id].n += 1
	Game.stat("found")
	return fresh


static func donate(id: String) -> bool:
	if held(id) <= 0 or Game.museum.has(id):
		return false
	Game.finds[id].n -= 1
	Game.museum[id] = Game.day
	Game.earn(worth(id), "Museum")
	Trade.praise(1 + info(id)[4] * 2)
	Game.tick_goal("museum")
	var s := set_of(id)
	if not Game.sets.has(s) and set_have(s) == SETS[s].all.size():
		Game.sets[s] = Game.day
		Game.earn(SETS[s].coins, "Museum")
		Trade.praise(25)
		Sfx.play("cheer")
		WasdUi.banner(SETS[s].name, "Sammlung vollständig · +%d Münzen" % SETS[s].coins)
	if Game.museum.size() >= total():
		Game.tick_goal("museum_all")
	return true


static func sell(id: String) -> int:
	var n := held(id) - int(not Game.museum.has(id))
	if n <= 0:
		return 0
	Game.finds[id].n -= n
	var sum := n * roundi(worth(id) * 0.6)
	Game.earn(sum, "Museum")
	return sum


static func set_have(s: String) -> int:
	var n := 0
	for id: String in SETS[s].all:
		n += int(Game.museum.has(id))
	return n


static func title() -> String:
	var t: String = TITLES[0][1]
	for a: Array in TITLES:
		if Game.museum.size() >= a[0]:
			t = a[1]
	return t


static func tint(id: String) -> Color:
	return Color(info(id)[5])


## Where and when, in words. Only the place for the rarest ones.
static func hint(id: String) -> String:
	var f := info(id)
	if cat(id) == "treasure":
		return "Folge einer Schatzkarte."
	var out: Array[String] = []
	if not f[1].is_empty():
		out.append(", ".join(f[1].map(func(z: String) -> String: return ZONES[z])))
	if not f[2].is_empty():
		out.append(", ".join(f[2].map(func(s: int) -> String: return Game.SEASONS[s])))
	if not f[3].is_empty():
		out.append("%d bis %d Uhr" % [f[3][0], f[3][1]])
	if cat(id) == "mineral":
		out.append("in Erz und Kristallen")
	return " · ".join(out)
