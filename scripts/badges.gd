class_name Badges
extends RefCounted
## Achievements: what they ask for, how far one is, what they pay.

## name, text, icon, how many, coins
const LIST := {
	"foal1": ["Ein neues Leben", "Dein erstes Fohlen kommt zur Welt", "heart", 1, 100], "foal10": ["Züchterhand", "10 Fohlen geboren", "heart-pulse", 10, 600], "foal30": ["Gestüt mit Geschichte", "30 Fohlen geboren", "crown", 30, 3000],
	"value80": ["Gutes Blut", "Ein eigenes Fohlen mit Zuchtwert 80", "dna", 80, 800], "value92": ["Ausnahmepferd", "Ein eigenes Fohlen mit Zuchtwert 92", "gem", 92, 4000], "gen5": ["Fünf Generationen", "Ein Pferd der fünften Generation", "users-round", 5, 800], "gen10": ["Dynastie", "Ein Pferd der zehnten Generation", "crown", 10, 3000],
	"epic": ["Farbenzauber", "Ein episches Pferd im Stall", "sparkles", 1, 500], "mythic": ["Aus einer Sage", "Ein mythisches Pferd im Stall", "star", 1, 4000],
	"races10": ["Im Sattel zu Hause", "10 Rennen geritten", "flag", 10, 300], "gold10": ["Goldsammlung", "10 Goldmedaillen", "medal", 10, 1500], "league3": ["Goldreiter", "Die Goldliga im Pferderennen erreicht", "trophy", 2, 800], "cup": ["Pokalregal", "Den Wildbrook-Pokal gewonnen", "award", 1, 500],
	"contest6": ["Vielseitig", "In neun Tierwettbewerben angetreten", "dog", 9, 800], "contest20": ["Publikumsliebling", "20 Tierwettbewerbe bestritten", "megaphone", 20, 1200], "champion": ["Champion", "In einer Disziplin die Championliga erreicht", "medal", 1, 3000], "legend": ["Legende von Wildbrook", "In einer Disziplin die Legendenliga erreicht", "star", 1, 8000],
	"kinds10": ["Bunter Hof", "10 verschiedene Tierarten auf dem Hof", "paw-print", 10, 600], "kinds20": ["Arche Wildbrook", "20 verschiedene Tierarten auf dem Hof", "paw-print", 20, 3000], "young20": ["Kinderstube", "20 Jungtiere auf der Weide geboren", "baby", 20, 800],
	"colors30": ["Farbenkunde", "30 Fellfarben im Lexikon", "layers", 30, 1200], "colors80": ["Meister der Farben", "80 Fellfarben im Lexikon", "layers", 80, 5000],
	"nature12": ["Naturfreund", "12 wilde Tiere im Naturbuch", "leaf", 12, 500], "nature25": ["Hüter des Tals", "Alle Tiere des Naturbuchs gesehen", "clover", 25, 4000], "tamed3": ["Wilde Freunde", "3 seltene Wildtiere sind geblieben", "hand-heart", 3, 2000],
	"fish5": ["Anglerglück", "Alle fünf Fischarten gefangen", "fish", 5, 600], "wood100": ["Holzfäller", "100 Holz gesammelt", "tree-deciduous", 100, 300], "mine50": ["Bergleute", "50 Erz und Kristalle abgebaut", "pickaxe", 50, 600],
	"built10": ["Baumeister", "10 Dinge auf dem Hof aufgestellt", "hammer", 10, 400], "built40": ["Ein Hof wie im Traum", "40 Dinge auf dem Hof aufgestellt", "house", 40, 1500], "works": ["Alles selbst gemacht", "In fünf Werkstätten etwas hergestellt", "package", 5, 1000], "craft50": ["Manufaktur", "50 Waren hergestellt", "store", 50, 1500], "helpers": ["Feierabend", "Alle fünf Helfer arbeiten für dich", "wrench", 5, 2000],
	"areas7": ["Das ganze Tal", "Alle Gebiete geöffnet", "map-pin", 7, 2500], "pages": ["Großvaters Geschichte", "Alle acht Tagebuchseiten gefunden", "scroll", 8, 1000], "fest4": ["Ein Jahr voller Feste", "Alle vier Feste gefeiert", "party-popper", 4, 2500], "friends": ["Gute Nachbarn", "20 Aufträge für das Dorf erfüllt", "handshake", 20, 1000], "rich": ["Goldene Zeiten", "50.000 Münzen gespart", "coins", 50000, 2500],
	"orders10": ["Zuverlässig", "10 Lieferungen verschickt", "truck", 10, 800], "orders50": ["Großhändler", "50 Lieferungen verschickt", "package", 50, 5000], "works7": ["Wohltäter", "Zehn Stufen von Dorfprojekten bezahlt", "building", 10, 5000],
	"finds50": ["Forschergeist", "50 verschiedene Funde", "bug", 50, 2500], "finds100": ["Kennt jeden Stein", "100 verschiedene Funde", "gem", 100, 10000], "places": ["Überall gewesen", "Alle besonderen Orte entdeckt", "map", 23, 3000],
	"maps": ["Schatzsuche", "Fünf Schatzkarten gelöst", "map-pin", 5, 4000], "sets5": ["Vitrinen voll", "Fünf Sammlungen im Museum vollständig", "landmark", 5, 4000],
	"nat1": ["Landesmeister", "Einen Landestitel geholt", "crown", 1, 3000], "nat10": ["Herrscher des Landes", "Landestitel in allen Disziplinen", "crown", 10, 25000], "int1": ["Weltmeister", "Einen Weltmeistertitel geholt", "globe", 1, 10000], "int10": ["Unvergessen", "Weltmeister in allen Disziplinen", "globe", 10, 100000], "tour30": ["Pokalschrank", "30 Tourstationen gewonnen", "trophy", 30, 12000]}


static func now(id: String) -> int:
	var s := Game.stats
	match id:
		"foal1", "foal10", "foal30": return Game.foals_born
		"value80", "value92": return int(Game.lead.get("value", {}).get("n", 0))
		"gen5", "gen10": return int(Game.lead.get("gen", {}).get("n", 1))
		"epic": return int(Game.mine().any(func(h: Dictionary) -> bool: return Genetics.look_of(h.genes).rarity >= 3))
		"mythic": return int(Game.mine().any(func(h: Dictionary) -> bool: return Genetics.look_of(h.genes).rarity >= 5))
		"races10":
			var n := 0
			for h: Dictionary in Game.horses.values():
				n += h.races
			return n
		"gold10": return Game.medals.Gold
		"league3": return Game.league
		"cup": return Game.cups
		"contest6": return Game.bests.size()
		"contest20": return s.get("contests", 0)
		"champion": return int(Game.DISCIPLINES.keys().any(func(d: String) -> bool: return Game.tier(d) >= 5))
		"legend": return maxi(s.get("legend", 0), int(Game.top_tier() >= 6))
		"orders10", "orders50": return s.get("orders", 0)
		"works7": return Trade.stages()
		"finds50", "finds100": return Game.finds.size()
		"places": return Game.places.size()
		"maps": return Game.maps.values().count(true)
		"sets5": return Game.sets.size()
		"nat1", "nat10": return Circuit.all_titles("nat")
		"int1", "int10": return Circuit.all_titles("int")
		"tour30": return Circuit.trophies()
		"kinds10", "kinds20":
			var k := {}
			for c: Dictionary in Game.critters.values():
				k[c.kind] = true
			return k.size()
		"young20": return s.get("young", 0)
		"colors30", "colors80":
			var n := 0
			for k: String in Game.colors:
				n += Game.colors[k].size()
			return n
		"nature12", "nature25": return Game.nature_seen()
		"tamed3": return s.get("tamed", 0)
		"fish5": return Game.fish_book.size()
		"wood100": return s.get("item_wood", 0)
		"mine50": return s.get("mined", 0)
		"built10", "built40": return Game.built.size()
		"works": return Craft.RECIPES.keys().filter(func(w: String) -> bool: return s.has("made_" + w)).size()
		"craft50": return s.get("crafted", 0)
		"helpers": return Game.helpers.size()
		"areas7": return Game.areas.size()
		"pages": return Game.pages.size()
		"fest4":
			var f := {}
			for k: int in Game.fest:
				f[k % 4] = true
			return f.size()
		"friends":
			var n := 0
			for w: String in Game.friends:
				n += Game.friends[w]
			return n
		"rich": return Game.coins
	return 0


static func need(id: String) -> int:
	return Critters.WILD.size() if id == "nature25" else LIST[id][3]


## Hands out what has been reached since the last look.
static func check() -> void:
	for id: String in LIST:
		if not Game.badges.has(id) and now(id) >= need(id):
			Game.badges[id] = Game.day
			Game.earn(LIST[id][4], "Ziele und Erfolge")
			Sfx.play("magic", -4.0)
			WasdUi.toast("Erfolg: %s · +%d Münzen" % [LIST[id][0], LIST[id][4]], {"icon": LIST[id][2], "tone": "good", "seconds": 5.0})
			return