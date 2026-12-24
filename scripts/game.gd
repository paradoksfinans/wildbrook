extends Node
## The state of a game: time, money, horses, goals. Everything here is saved.

signal changed
signal horses_changed
signal goal_changed
signal goal_done(text: String, reward: int)
signal day_passed

var SAVE := "user://test.save" if "--test" in OS.get_cmdline_user_args() else "user://wildbrook.save"
const GROWN := 3            # days from birth to a grown horse
const CARRY := 1            # days a mare carries her foal
const REST := 3             # days until a mare can be bred again
const BREED_COST := 150

const STABLE := [
	{"room": 4, "cost": 0, "text": "Einfacher Holzstall"},
	{"room": 6, "cost": 1200, "text": "Größere Boxen, automatische Tränke"},
	{"room": 10, "cost": 5000, "text": "Futterautomatik"},
	{"room": 16, "cost": 12000, "text": "Zweiter Stallflügel"},
	{"room": 25, "cost": 26000, "text": "Großer Zuchtstall"},
	{"room": 50, "cost": 60000, "text": "Königliches Gestüt"}]

const LEAGUES := [
	{"name": "Dorfrennen", "skill": 50.0, "prize": [350, 220, 120], "metal": "Bronze"},
	{"name": "Regionalrennen", "skill": 65.0, "prize": [1000, 600, 300], "metal": "Silber"},
	{"name": "Landesmeisterschaft", "skill": 80.0, "prize": [3500, 1800, 800], "metal": "Gold"}]

## Every race on the board. up opens the next league with a win; open is the league it takes.
const RACES := [
	{"id": "village", "name": "Dorfrennen", "note": "2 Runden, für den Anfang", "laps": 2, "skill": 50.0, "prize": [350, 220, 120], "open": 0, "icon": "trophy"},
	{"id": "sprint", "name": "Wiesensprint", "note": "1 Runde, Tempo und Antritt zählen", "laps": 1, "skill": 52.0, "prize": [260, 160, 90], "open": 0, "icon": "zap"},
	{"id": "hurdle", "name": "Kleiner Hürdenlauf", "note": "1 Runde mit Hürden, Sprungkraft zählt", "laps": 1, "skill": 50.0, "prize": [380, 240, 130], "open": 0, "icon": "chevrons-up", "hurdles": true},
	{"id": "region", "name": "Regionalrennen", "note": "2 Runden gegen starke Pferde", "laps": 2, "skill": 65.0, "prize": [1000, 600, 300], "open": 1, "icon": "trophy"},
	{"id": "marathon", "name": "Nebelmarathon", "note": "4 Runden, Ausdauer und Robustheit zählen", "laps": 4, "skill": 64.0, "prize": [1300, 750, 380], "open": 1, "icon": "heart-pulse"},
	{"id": "bighurdle", "name": "Großer Hürdenpreis", "note": "2 Runden mit Hürden", "laps": 2, "skill": 66.0, "prize": [1500, 850, 420], "open": 1, "icon": "chevrons-up", "hurdles": true},
	{"id": "state", "name": "Landesmeisterschaft", "note": "2 Runden gegen die Besten", "laps": 2, "skill": 80.0, "prize": [3500, 1800, 800], "open": 2, "icon": "crown"},
	{"id": "platin", "name": "Platinpreis", "note": "3 Runden in der Platinliga", "laps": 3, "skill": 85.0, "prize": [5200, 2600, 1200], "open": 3, "icon": "gem"},
	{"id": "diamond", "name": "Diamanthürden", "note": "2 Runden mit Hürden in der Diamantliga", "laps": 2, "skill": 89.0, "prize": [7500, 3800, 1700], "open": 4, "icon": "diamond", "hurdles": true},
	{"id": "champion", "name": "Champion-Finale", "note": "3 Runden gegen frühere Champions", "laps": 3, "skill": 92.0, "prize": [11000, 5500, 2500], "open": 5, "icon": "medal"},
	{"id": "legend", "name": "Legendenrennen", "note": "2 Runden um den Platz in der Geschichte", "laps": 2, "skill": 95.0, "prize": [20000, 9000, 4000], "open": 6, "icon": "star"},
	{"id": "cup", "name": "Wildbrook-Pokal", "note": "Sprint, Hürden und Finale, einmal je Jahreszeit", "laps": 2, "skill": 58.0, "prize": [2400, 1300, 700], "open": 0, "icon": "award"}]
const CUP: Array[String] = ["sprint", "hurdle", "village"]
const POINTS: Array[int] = [10, 7, 5, 3, 2, 1]
const RIVALS: Array[String] = ["Wirbelwind", "Kastanie", "Herbstlaub", "Nordstern", "Fuchsbau", "Morgentau", "Silbersee", "Haselnuss", "Donner", "Feldlerche", "Sommerregen", "Bernstein"]

## The first hour of the game, one goal after another.
const OLD_GOALS := ["start", "care", "pick", "train", "race", "buy", "breed", "birth", "region", "dynasty"]
const GOALS := [
	{"id": "start", "text": "Sprich mit Bürgermeisterin Frieda vor dem Haus", "need": 1, "reward": 0},
	{"id": "care", "text": "Füttere, tränke und bürste dein Pferd", "need": 3, "reward": 60},
	{"id": "pick", "text": "Ernte Möhren im Beet oder Äpfel am Baum", "need": 4, "reward": 40},
	{"id": "train", "text": "Trainiere eines deiner Tiere", "need": 1, "reward": 80},
	{"id": "hens", "text": "Kauf bei Tierhändlerin Greta im Dorf zwei Hühner", "need": 2, "reward": 90},
	{"id": "plant", "text": "Säe auf dem Feld westlich der Koppel etwas aus", "need": 2, "reward": 60},
	{"id": "race", "text": "Komm im Dorfrennen unter die ersten drei", "need": 1, "reward": 350},
	{"id": "gather", "text": "Sammle Eier, Milch oder Wolle deiner Tiere ein", "need": 3, "reward": 80},
	{"id": "buy", "text": "Hol dir ein weiteres Tier: bei Alma, Greta oder einem anderen Händler", "need": 1, "reward": 100},
	{"id": "breed", "text": "Wähle im Zuchtbuch am Stall ein Paar", "need": 1, "reward": 0},
	{"id": "birth", "text": "Schlaf im Haus, bis das Fohlen da ist", "need": 1, "reward": 150},
	{"id": "fish", "text": "Fang vom Steg am Teich einen Fisch", "need": 1, "reward": 80},
	{"id": "quest", "text": "Erfülle einen Auftrag vom Brett auf dem Dorfplatz", "need": 1, "reward": 120},
	{"id": "wood", "text": "Entdecke den Whisperwood hinter der Weide", "need": 1, "reward": 100},
	{"id": "sunny", "text": "Öffne das Tor zu den Sonnenfeldern im Süden", "need": 1, "reward": 150},
	{"id": "build", "text": "Stell auf deinem Hof ein Gebäude auf (Hammer oder Taste H)", "need": 1, "reward": 200},
	{"id": "young", "text": "Züchte auf der Weide ein Jungtier", "need": 1, "reward": 150},
	{"id": "craft", "text": "Stell in einem deiner Gebäude etwas her", "need": 1, "reward": 150},
	{"id": "contest", "text": "Nimm mit einem Hoftier an einem Wettbewerb teil", "need": 1, "reward": 250},
	{"id": "region", "text": "Steig in einer Disziplin deiner Wahl in die Silberliga auf", "need": 1, "reward": 500},
	{"id": "lake", "text": "Öffne das Tor zum Kristallsee im Südosten", "need": 1, "reward": 300},
	{"id": "hurdle", "text": "Tritt in drei verschiedenen Disziplinen an", "need": 1, "reward": 300},
	{"id": "cup", "text": "Gewinne den Wildbrook-Pokal oder eine Tierschau", "need": 1, "reward": 1000},
	{"id": "nature", "text": "Trag 6 wilde Tiere ins Naturbuch ein", "need": 1, "reward": 400},
	{"id": "spirit", "text": "Finde heraus, wer nachts im Steinkreis steht", "need": 1, "reward": 500},
	{"id": "silver", "text": "Öffne den Pass in die Silberberge im Norden", "need": 1, "reward": 400},
	{"id": "arena", "text": "Öffne das Tor zur Königlichen Arena im Osten", "need": 1, "reward": 400},
	{"id": "dynasty", "text": "Gewinne ab der Goldliga mit einem Tier, das bei dir geboren ist", "need": 1, "reward": 3000},
	{"id": "frost", "text": "Wandere von den Silberbergen ins Frosttal", "need": 1, "reward": 500},
	{"id": "island", "text": "Reparier das Boot am Kristallsee und setz zur Paradiesinsel über", "need": 1, "reward": 600},
	{"id": "rare", "text": "Gewinne das Vertrauen eines seltenen Wildtiers", "need": 1, "reward": 800},
	{"id": "ranch", "text": "Öffne das Tor zum Großen Gestüt", "need": 1, "reward": 800},
	{"id": "lab", "text": "Untersuche im Genlabor die Gene eines Pferdes", "need": 1, "reward": 500},
	{"id": "fest", "text": "Feiere ein Fest auf dem Dorfplatz, immer am vierten Tag der Jahreszeit", "need": 1, "reward": 500},
	{"id": "pages", "text": "Finde alle acht Tagebuchseiten deines Großvaters", "need": 1, "reward": 2000},
	{"id": "champion", "text": "Erreiche in einer Disziplin die Championliga", "need": 1, "reward": 4000},
	{"id": "legend", "text": "Steig in einer Disziplin in die Legendenliga auf", "need": 1, "reward": 6000},
	{"id": "order", "text": "Schick die erste Lieferung an eine andere Stadt (Hofbuch, Lieferungen)", "need": 1, "reward": 400},
	{"id": "finds15", "text": "Entdecke 15 verschiedene Funde: Insekten, Pflanzen, Fossilien und mehr", "need": 1, "reward": 800},
	{"id": "museum", "text": "Schenk Professorin Theodora im Dorf fünf Funde für ihr Museum", "need": 5, "reward": 800},
	{"id": "skills", "text": "Bring ein Hoftier im Training auf Schnitt 40", "need": 1, "reward": 1000},
	{"id": "fame5", "text": "Erreiche mit Lieferungen und Titeln Ansehen 5", "need": 1, "reward": 2000},
	{"id": "project", "text": "Finanziere ein Dorfprojekt", "need": 1, "reward": 1500},
	{"id": "finds40", "text": "Entdecke 40 verschiedene Funde", "need": 1, "reward": 2500},
	{"id": "national", "text": "Werde Landesmeister in einer Disziplin deiner Wahl", "need": 1, "reward": 8000},
	{"id": "finds80", "text": "Entdecke 80 verschiedene Funde", "need": 1, "reward": 6000},
	{"id": "national5", "text": "Hol Landestitel in fünf verschiedenen Disziplinen", "need": 1, "reward": 15000},
	{"id": "world", "text": "Werde Weltmeister in einer Disziplin deiner Wahl", "need": 1, "reward": 25000},
	{"id": "museum_all", "text": "Mach das Museum von Wildbrook vollständig", "need": 1, "reward": 30000},
	{"id": "grand", "text": "Werde Weltmeister in allen zehn Disziplinen", "need": 1, "reward": 100000}]

const DISCIPLINES := {"show": "Große Tierschau", "agility": "Agility", "herding": "Schafe hüten", "parkour": "Kletterparcours", "olympics": "Geflügel-Olympiade", "hop": "Hüpfturnier", "flight": "Flugwettbewerb", "trail": "Geländelauf", "rally": "Hofrallye", "race": "Pferderennen"}
const METALS: Array[String] = ["Bronze", "Silber", "Gold", "Platin", "Diamant", "Champion", "Legende"]
const METAL_COLOR: Array[Color] = [Color("c98652"), Color("9aa7b5"), Color("e3a92e"), Color("6fb7b0"), Color("58a8ee"), Color("b463dd"), Color("ee5a6a")]

## What it takes to open a region
const AREA_NEED := {
	"sunny": {"coins": 200, "wood": 10}, "lake": {"coins": 600, "wood": 15}, "silver": {"coins": 900, "nature": 4}, "frost": {"coins": 1500, "area": "silver"},
	"arena": {"coins": 500, "league": 1}, "ranch": {"coins": 2500, "foals": 2}, "island": {"coins": 2000, "wood": 40, "area": "lake"}}

## Values that came with versions 0.3 to 1.0; an older save starts with these.
const FRESH := {
	"areas": {}, "tame": {}, "tame_day": {}, "rained": false, "post": {}, "scout_day": -9, "built": [], "works": {}, "wares": {}, "greens": [], "helpers": {},
	"tiers": {}, "bests": {}, "badges": {}, "pages": {}, "fest": {}, "champions": [], "stud": [], "auction": {}, "tested": {}, "colors": {}, "stats": {}, "lead": {},
	"trade": {}, "orders": [], "fame": 0, "projects": {}, "ledger": {}, "rank": {}, "tour": {}, "titles": {}, "finals": {}, "finds": {}, "museum": {}, "sets": {}, "places": {}, "maps": {}, "stars": {}}

var started := false
var day := 1
var hour := 8.0
var coins := 300
var items := {"hay": 6, "carrot": 2, "apple": 2}
var critters := {}           # farm animals by id
var pasture := 0             # size of the pasture, index into PASTURE
var plots: Array = []        # 12 beds: {"crop", "grown" (days), "wet"}
var quests: Array = []       # {"who", "item", "n", "reward", "done"}
var friends := {}            # person -> hearts
var nature := {}             # wild animals seen -> day
var fish_book := {}          # fish -> longest in cm
var spirit_visits := 0
var spirit_day := -1
var weather := "clear"
var greta: Dictionary = {}   # kind -> [offer, offer]
var greta_day := -9
var outfit := {}             # what the player wears, see Person.dress
var records := {}            # race id -> best time
var cup_season := -1         # season count of the last cup
var cups := 0
var horses := {}             # every horse ever known, by id: also sold ones, for the family tree
var next_id := 1
var stable := 0
var league := 0
var goal := 0
var goal_count := 0
var care_seen := {}
var picked := {}             # plant name -> day it was picked
var offers: Array = []
var offers_day := -9
var medals := {"Gold": 0, "Silber": 0, "Bronze": 0}
var foals_born := 0
var bloodline := "Wildbrook"
var areas := {}              # regions that are open
var tame := {}               # rare animal -> visits it liked
var tame_day := {}           # rare animal -> day of the last visit
var rained := false          # did it rain yesterday?
var post := {}               # pigeon post: {"day", "n"}
var scout_day := -9
var built: Array = []        # {"id", "x", "z", "turn"}
var works := {}              # building -> {"what", "n", "ready" in hours since day 0}
var wares := {}              # goods on the shelves of the farm shop
var greens: Array = []       # beds of the greenhouse: {"crop", "grown"}
var helpers := {}
var tiers := {}              # discipline -> league, 0 to 6
var bests := {}              # discipline -> best score
var badges := {}             # achievement -> day
var pages := {}              # diary pages found
var fest := {}               # season count -> what was done at its festival
var champions: Array = []    # {"name", "what", "day", "look", "note"}
var stud: Array = []         # ids of stallions that serve other farms
var auction := {}
var tested := {}             # horses whose genes are known
var colors := {}             # kind -> {colour index: true}
var stats := {}              # counters for achievements
var lead := {}               # breeding records
var trade := {}              # prices: {"glut": item -> 0 to 1, "hot", "cold"}, see Trade
var orders: Array = []       # deliveries to other towns
var fame := 0                # the good name of the farm
var projects := {}           # village project -> stage
var ledger := {}             # income and spending: {"now", "days"}
var rank := {}               # discipline -> league points
var tour := {}               # discipline -> {venue: best place}
var titles := {}             # "nat" or "int" -> {discipline: how often}
var finals := {}             # championship -> season count of the last start
var finds := {}              # find -> {"n", "day"}, see Finds
var museum := {}             # find -> day it was given
var sets := {}               # full sets of the museum
var places := {}             # places seen
var maps := {}               # treasure maps: false until dug up
var stars := {}              # favourite animals by id


func _ready() -> void:
	randomize()


func has_save() -> bool:
	return FileAccess.file_exists(SAVE)


func new_game() -> void:
	started = true
	day = 1
	hour = 8.0
	coins = 300
	items = {"hay": 6, "carrot": 2, "apple": 2, "grain": 4, "seed_turnip": 3}
	critters = {}
	pasture = 0
	plots = []
	for i in 12:
		plots.append({"crop": "", "grown": 0.0, "wet": false})
	quests = []
	friends = {}
	nature = {}
	fish_book = {}
	spirit_visits = 0
	spirit_day = -1
	weather = "clear"
	greta = {}
	greta_day = -9
	records = {}
	outfit = {"skin": "e8b48c", "shirt": "5a93ad", "vest": "8a5a36", "pants": "55607a", "hair": "6b4128", "hat": "e0ba70", "band": "e8734f", "style": "Long", "wear": "hat", "on": ["VestPart", "Scarf"]}
	cup_season = -1
	cups = 0
	horses = {}
	next_id = 1
	stable = 0
	league = 0
	goal = 0
	goal_count = 0
	care_seen = {}
	picked = {}
	offers = []
	offers_day = -9
	medals = {"Gold": 0, "Silber": 0, "Bronze": 0}
	foals_born = 0
	_fresh()
	new_quests()
	Trade.new_orders()


func _fresh() -> void:
	for k: String in FRESH:
		set(k, FRESH[k].duplicate(true) if FRESH[k] is Dictionary or FRESH[k] is Array else FRESH[k])


const KEPT: Array[String] = ["day", "hour", "coins", "items", "horses", "next_id", "stable", "league", "goal",
	"goal_count", "care_seen", "picked", "offers", "offers_day", "medals", "foals_born", "bloodline",
	"critters", "pasture", "plots", "quests", "friends", "nature", "fish_book", "spirit_visits", "spirit_day", "weather", "greta", "greta_day", "outfit", "records", "cup_season", "cups"]


func save() -> void:
	if not started:
		return
	var data := {"version": 4, "goal_id": GOALS[goal].id if goal < GOALS.size() else "end"}
	for k in KEPT:
		data[k] = get(k)
	for k: String in FRESH:
		data[k] = get(k)
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f != null:
		f.store_var(data)


func load_game() -> bool:
	var f := FileAccess.open(SAVE, FileAccess.READ)
	if f == null:
		return false
	var data: Variant = f.get_var()
	if not data is Dictionary:
		return false
	_fresh()
	for k: String in KEPT + FRESH.keys():
		if data.has(k):
			set(k, data[k])
	# a save from version 0.1 knows fewer goals and no animals
	var at: String = data.get("goal_id", OLD_GOALS[goal] if goal < OLD_GOALS.size() else "end")
	if at == "end" and data.get("version", 1) < 3:
		at = "frost"
	elif at == "end" and data.get("version", 1) < 4:
		at = "order"
	goal = GOALS.size()
	for i in GOALS.size():
		if GOALS[i].id == at:
			goal = i
	if outfit.is_empty():
		outfit = {"skin": "e8b48c", "shirt": "5a93ad", "vest": "8a5a36", "pants": "55607a", "hair": "6b4128", "hat": "e0ba70", "band": "e8734f", "style": "Long", "wear": "hat", "on": ["VestPart", "Scarf"]}
	while plots.size() < 12:
		plots.append({"crop": "", "grown": 0.0, "wet": false})
	if quests.is_empty():
		new_quests()
	for id: int in critters:
		learn_color(critters[id])
	if orders.is_empty():
		Trade.new_orders()
	started = true
	return true


# --- regions ------------------------------------------------------------------

func area_open(id: String) -> bool:
	return id in ["valley", "village"] or areas.has(id)


## What is still missing to open a region, each as [text, done].
func area_steps(id: String) -> Array:
	var n: Dictionary = AREA_NEED[id]
	var out: Array = [["%d Münzen" % n.coins, coins >= n.coins]]
	if n.has("wood"): out.append(["%d Holz" % n.wood, count("wood") >= n.wood])
	if n.has("nature"): out.append(["%d Tiere im Naturbuch" % n.nature, nature_seen() >= n.nature])
	if n.has("league"): out.append(["Silberliga in einer Disziplin", top_tier() >= n.league])
	if n.has("foals"): out.append(["%d Jungtiere auf dem Hof geboren" % n.foals, foals_born + stats.get("young", 0) >= n.foals])
	if n.has("area"): out.append(["%s erreicht" % Land.AREAS[n.area].name, area_open(n.area)])
	return out


func open_area(id: String) -> bool:
	for s: Array in area_steps(id):
		if not s[1]:
			return false
	var n: Dictionary = AREA_NEED[id]
	pay(n.coins)
	add_item("wood", -int(n.get("wood", 0)))
	areas[id] = day
	tick_goal(id)
	save()
	return true


func nature_seen() -> int:
	var seen := 0
	for k: String in nature:
		seen += int(Critters.WILD.has(k))
	return seen


func stat(id: String, n := 1) -> void:
	stats[id] = stats.get(id, 0) + n


func now_hours() -> float:
	return day * 24.0 + hour


func has_built(id: String) -> bool:
	return built.any(func(b: Dictionary) -> bool: return b.id == id)


func built_count(id: String) -> int:
	return built.filter(func(b: Dictionary) -> bool: return b.id == id).size()


func learn_color(d: Dictionary) -> void:
	if not colors.has(d.kind):
		colors[d.kind] = {}
	colors[d.kind][mini(d.genes.color[0], d.genes.color[1])] = true


func tier(discipline: String) -> int:
	return league if discipline == "race" else tiers.get(discipline, 0)


func top_tier() -> int:
	var t := 0
	for d: String in DISCIPLINES:
		t = maxi(t, tier(d))
	return t


## Different disciplines the player has taken part in
func tried() -> int:
	var n := int(horses.values().any(func(h: Dictionary) -> bool: return h.races > 0))
	for d: String in DISCIPLINES:
		n += int(d != "race" and bests.has(d))
	return n


# --- money and things ---------------------------------------------------------

func earn(amount: int, why := "Sonstige Einnahmen") -> void:
	coins += amount
	Trade.note(why, amount)
	changed.emit()


func pay(amount: int, why := "Einkäufe") -> bool:
	if coins < amount:
		return false
	coins -= amount
	Trade.note(why, -amount)
	changed.emit()
	return true


func add_item(id: String, n: int) -> void:
	items[id] = maxi(items.get(id, 0) + n, 0)
	if n > 0:
		stats["item_" + id] = stats.get("item_" + id, 0) + n
	changed.emit()


# --- horses -------------------------------------------------------------------

func make_horse(blood: Dictionary, sex: String, owner: String, age := 5) -> Dictionary:
	var names := Genetics.MARE_NAMES if sex == "w" else Genetics.STALLION_NAMES
	var h := {
		"id": next_id, "name": names.pick_random(), "sex": sex, "gen": 1, "born": day - age, "sire": -1, "dam": -1,
		"genes": blood.genes, "q": blood.q, "cur": {}, "inbred": 0.0,
		"needs": {"food": 75.0, "water": 75.0, "clean": 65.0, "energy": 90.0, "mood": 70.0},
		"trust": 20.0, "character": Genetics.PERSONALITY.keys().pick_random(), "owner": owner,
		"wins": 0, "races": 0, "preg": {}, "rest_until": 0, "seed": randf() * 100.0}
	for s in Genetics.STATS:
		h.cur[s] = Genetics.potential(h, s) * randf_range(0.66, 0.76)
	next_id += 1
	horses[h.id] = h
	return h


func mine() -> Array:
	var list: Array = []
	for id: int in horses:
		if horses[id].owner == "me":
			list.append(horses[id])
	return list


func age(h: Dictionary) -> int:
	return day - h.born


func grown(h: Dictionary) -> bool:
	return age(h) >= GROWN


func room_left() -> int:
	var unborn := 0
	for h: Dictionary in mine():
		if not h.preg.is_empty():
			unborn += 1
	return STABLE[stable].room - mine().size() - unborn


## 0.9 for a neglected horse up to 1.04 for one that has all it needs and trusts its rider.
func form(h: Dictionary) -> float:
	var n: Dictionary = h.needs
	var care: float = (n.food + n.water + n.clean + n.energy + n.mood) / 500.0
	return 0.9 + 0.1 * care + 0.04 * h.trust / 100.0


func price(h: Dictionary) -> int:
	var v := Genetics.breeding_value(h)
	var sum := 0.0
	for s in Genetics.STATS:
		sum += h.cur[s]
	var p := 80.0 + pow(maxf(v - 45.0, 0.0), 1.75) * 1.9 + sum * 0.2
	p *= 1.0 + 0.16 * Genetics.look_of(h.genes).points
	p += h.wins * 120.0
	if not grown(h):
		p *= 0.75
	return roundi(p / 10.0) * 10


func starters() -> Array:
	var list: Array = []
	var builds := [
		["speed", "accel", "Schnell und feurig: ein Sprinter."],
		["stamina", "tough", "Zäh und ausdauernd: ein Langstreckler."],
		["agility", "nerve", "Wendig und ruhig: sicher in jeder Kurve."]]
	var sexes := ["m", "w", "w"]
	for i in 3:
		var blood := Genetics.roll_wild(64.0, 5.0)
		for k in 2:
			blood.q[builds[i][k]] = [randf_range(80, 87), randf_range(72, 80)]
		# one everyday coat each, with something rare hidden inside
		blood.genes = {"E": [[1, 0], [0, 0], [1, 0]][i], "A": [[0, 0], [0, 1], [1, 0]][i], "C": [0, int(i == 1)], "Z": [0, 0],
			"T": [0, int(i == 2)], "L": [0, 0], "F": [1, 0], "G": [1, 0], "S": [0, 1], "P": [1, 0]}
		var h := make_horse(blood, sexes[i], "offer")
		h["pitch"] = builds[i][2]
		list.append(h)
	return list


func choose_starter(h: Dictionary, others: Array) -> void:
	h.owner = "me"
	h.trust = 35.0
	for o: Dictionary in others:
		if o.id != h.id:
			horses.erase(o.id)
	horses_changed.emit()


## Alma's horses for sale; new ones every three days.
func market() -> Array:
	if day - offers_day >= 3 or offers.is_empty():
		for id: int in offers:
			if horses.has(id) and horses[id].owner == "offer":
				horses.erase(id)
		var first := offers_day < 0
		offers = []
		offers_day = day
		# the cheapest one always fits the player's first horse
		var own := mine()
		var fit: String = "w" if own.is_empty() or own[0].sex == "m" else "m"
		var sexes := [fit, "w" if fit == "m" else "m", "w" if randf() < 0.5 else "m"]
		for i in 3:
			var blood := Genetics.roll_wild([58.0, 64.0, 70.0][i] + league * 4.0, 9.0)
			if first:
				blood.genes.G = [1, 0]      # so that golden eyes can show in the first foal
			var h := make_horse(blood, sexes[i], "offer")
			offers.append(h.id)
	var list: Array = []
	for id: int in offers:
		if horses.has(id) and horses[id].owner == "offer":
			list.append(horses[id])
	return list


func buy(h: Dictionary) -> bool:
	if room_left() <= 0 or not pay(price(h), "Tiere"):
		return false
	h.owner = "me"
	offers.erase(h.id)
	horses_changed.emit()
	tick_goal("buy")
	return true


func sell(h: Dictionary) -> void:
	earn(roundi(price(h) * 0.7), "Tiere")
	h.owner = "sold"
	horses_changed.emit()


# --- care and training --------------------------------------------------------

func care(h: Dictionary, what: String) -> String:
	var n: Dictionary = h.needs
	var bond := 1.5 if h.character == "Anhänglich" else (0.6 if h.character == "Stur" else 1.0)
	match what:
		"hay":
			if items.hay <= 0: return "Kein Heu mehr. Bruno im Dorf verkauft welches."
			if n.food > 96: return h.name + " ist satt."
			add_item("hay", -1)
			n.food = minf(n.food + 45.0, 100.0)
			h.trust = minf(h.trust + 1.0 * bond, 100.0)
		"treat":
			var id := "carrot" if items.carrot > 0 else "apple"
			if items[id] <= 0: return "Keine Möhren oder Äpfel mehr. Du kannst welche ernten."
			add_item(id, -1)
			n.food = minf(n.food + 12.0, 100.0)
			n.mood = minf(n.mood + 14.0, 100.0)
			h.trust = minf(h.trust + 4.0 * bond, 100.0)
		"water":
			if n.water > 96: return h.name + " hat keinen Durst."
			n.water = 100.0
			h.trust = minf(h.trust + 0.5 * bond, 100.0)
		"brush":
			if n.clean > 96: return h.name + " glänzt schon."
			n.clean = minf(n.clean + 50.0, 100.0)
			n.mood = minf(n.mood + 6.0, 100.0)
			h.trust = minf(h.trust + 2.0 * bond, 100.0)
		"pet":
			var play := 2.0 if h.character == "Verspielt" else 1.0
			if h.get("pet_hour", -9.0) > day * 24.0 + hour - 1.0:
				return h.name + " hat gerade genug gekuschelt."
			h["pet_hour"] = day * 24.0 + hour
			n.mood = minf(n.mood + 10.0 * play, 100.0)
			h.trust = minf(h.trust + 2.5 * bond, 100.0)
	if goal < GOALS.size() and GOALS[goal].id == "care" and what in ["hay", "treat", "water", "brush"]:
		var key := "food" if what in ["hay", "treat"] else what
		if not care_seen.has(key):
			care_seen[key] = true
			tick_goal("care")
	changed.emit()
	return ""


## Raises a stat toward its genetic limit. `quality` is 0 to 1.
func train(h: Dictionary, stat: String, quality: float) -> float:
	var limit := Genetics.potential(h, stat)
	var wit: float = 0.7 + 0.6 * h.cur.mind / 100.0
	if h.character == "Neugierig":
		wit *= 1.2
	var gap := maxf(limit - h.cur[stat], 0.0)
	wit *= 1.0 + 0.1 * mini(built_count("jump"), 3)
	var gain := minf((0.6 + gap * 0.14) * quality * wit * Trade.learning(), gap)
	h.cur[stat] += gain
	return gain


func tire(h: Dictionary, amount: float) -> void:
	if h.character == "Gemütlich":
		amount *= 0.75
	h.needs.energy = maxf(h.needs.energy - amount, 0.0)


## Time passes for all horses. Nobody falls ill or dies; needs only sink to a floor.
func pass_hours(hours: float, asleep := false) -> void:
	var list := mine()
	var k := (0.5 if asleep else 1.0) * (1.0 - 0.1 * Trade.stage("clinic"))
	for h: Dictionary in list:
		var n: Dictionary = h.needs
		n.food = maxf(n.food - 3.2 * hours * k, 12.0)
		n.water = maxf(n.water - 3.8 * hours * k, 12.0)
		n.clean = maxf(n.clean - 1.6 * hours * k, 12.0)
		if stable >= 1: n.water = maxf(n.water, 70.0)
		if stable >= 2: n.food = maxf(n.food, 70.0)
		if helpers.has("comb"): n.clean = maxf(n.clean, 75.0)
		n.energy = minf(n.energy + (11.0 if asleep else 4.0) * hours, 100.0)
		var want: float = (n.food + n.water + n.clean) / 3.0
		if h.character == "Sozial" and list.size() > 1: want += 12.0
		n.mood = clampf(move_toward(n.mood, want, 1.6 * hours), 10.0, 100.0)
	var guard := false
	for id: int in critters:
		guard = guard or critters[id].kind in ["donkey", "capybara"]
	for id: int in critters:
		var c: Dictionary = critters[id]
		c.food = maxf(c.food - 2.6 * hours * k, 8.0)
		c.mood = clampf(move_toward(c.mood, 40.0 + c.food * 0.5 + (12.0 if guard else 0.0), 1.2 * hours), 10.0, 100.0)


## Ends the day and returns the foals born in the night.
func next_day(asleep: bool) -> Array:
	day += 1
	var born: Array = []
	for h: Dictionary in mine():
		if not h.preg.is_empty() and day >= h.preg.due:
			born.append(_birth(h))
	_morning()
	if asleep:
		hour = 7.0
	save()
	day_passed.emit()
	changed.emit()
	if not born.is_empty():
		horses_changed.emit()
	return born


# --- breeding -----------------------------------------------------------------

func can_breed(h: Dictionary) -> String:
	if not grown(h):
		return "noch zu jung"
	if h.sex == "w" and not h.preg.is_empty():
		return "tragend"
	if h.sex == "w" and day < h.rest_until:
		return "ruht sich aus"
	return ""


func breed(sire: Dictionary, dam: Dictionary) -> bool:
	if room_left() <= 0 or not pay(BREED_COST, "Zucht"):
		return false
	dam.preg = {"sire": sire.id, "due": day + CARRY}
	tick_goal("breed")
	save()
	return true


func _birth(dam: Dictionary) -> Dictionary:
	var sire: Dictionary = horses[dam.preg.sire]
	var blood := Genetics.cross(sire, dam)
	if foals_born == 0:
		# the first foal shows what breeding can bring, as far as its parents carry it
		var best := -1
		for i in 60:
			var t := Genetics.cross(sire, dam)
			var p: int = Genetics.look_of(t.genes).points
			if p > best:
				best = p
				blood = t
			if p >= 2:
				break
	var f := make_horse(blood, "w" if randf() < 0.5 else "m", "me", 0)
	f.sire = sire.id
	f.dam = dam.id
	f.gen = maxi(sire.gen, dam.gen) + 1
	f.inbred = Genetics.kinship(sire.id, dam.id, horses)
	f.trust = 30.0
	if randf() < 0.6:
		f.character = [sire, dam].pick_random().character
	for s in Genetics.STATS:
		f.cur[s] = Genetics.potential(f, s) * 0.58
	dam.preg = {}
	dam.rest_until = day + REST
	foals_born += 1
	var worth := Genetics.breeding_value(f)
	if worth > lead.get("value", {}).get("n", 0):
		lead["value"] = {"n": worth, "name": f.name, "id": f.id, "day": day}
	if f.gen > lead.get("gen", {}).get("n", 1):
		lead["gen"] = {"n": f.gen, "name": f.name, "id": f.id, "day": day}
	return f


# --- goals --------------------------------------------------------------------

func tick_goal(id: String, n := 1) -> void:
	if goal >= GOALS.size() or GOALS[goal].id != id:
		return
	goal_count += n
	if goal_count >= GOALS[goal].need:
		var done: Dictionary = GOALS[goal]
		goal += 1
		goal_count = 0
		if done.reward > 0:
			earn(done.reward, "Ziele und Erfolge")
		goal_done.emit(done.text, done.reward)
		# a step the player already took does not block the way
		if goal < GOALS.size():
			var next: String = GOALS[goal].id
			if _already(next):
				tick_goal(next, GOALS[goal].need)
	goal_changed.emit()


## Goals whose deed is already done when their turn comes.
func _already(id: String) -> bool:
	if AREA_NEED.has(id):
		return areas.has(id)
	match id:
		"buy": return mine().size() + critters.size() > 1
		"hens": return critters.size() > 2
		"nature": return nature_seen() >= 6
		"cup": return cups > 0 or tier("show") > 0
		"hurdle": return tried() >= 3
		"order": return stats.get("orders", 0) > 0
		"finds15": return finds.size() >= 15
		"finds40": return finds.size() >= 40
		"finds80": return finds.size() >= 80
		"museum": return museum.size() >= 5
		"museum_all": return museum.size() >= Finds.total()
		"skills": return critters.values().any(func(c: Dictionary) -> bool: return Circuit.mean(c) >= 40.0)
		"fame5": return Trade.level() >= 5
		"project": return Trade.stages() > 0
		"national": return Circuit.all_titles("nat") > 0
		"national5": return Circuit.all_titles("nat") >= 5
		"world": return Circuit.all_titles("int") > 0
		"grand": return Circuit.all_titles("int") >= DISCIPLINES.size()
		"wood": return nature.has("woods")
		"birth": return foals_born > 0
		"region": return top_tier() >= 1
		"spirit": return spirit_visits >= 3
		"build": return not built.is_empty()
		"craft": return stats.get("crafted", 0) > 0
		"contest": return stats.get("contests", 0) > 0
		"rare": return tame.values().any(func(n: int) -> bool: return n >= 3)
		"lab": return not tested.is_empty()
		"fest": return not fest.is_empty()
		"pages": return pages.size() >= 8
		"champion": return top_tier() >= 5
		"legend": return top_tier() >= 6 or stats.get("legend", 0) > 0
	return false



# --- animals of the farm -------------------------------------------------------

const PASTURE := [{"room": 8, "cost": 0, "wood": 0}, {"room": 16, "cost": 900, "wood": 20}, {"room": 28, "cost": 3200, "wood": 60}, {"room": 44, "cost": 8000, "wood": 120}, {"room": 64, "cost": 18000, "wood": 200}]
const YOUNG := 2             # days until a young animal is grown

signal critters_changed
signal morning_news(lines: Array)


func count(id: String) -> int:
	return items.get(id, 0)


func make_critter(kind: String, sex: String, genes: Dictionary, age_days := 6) -> Dictionary:
	var d := {"id": next_id, "kind": kind, "name": Critters.NAMES.pick_random(), "sex": sex, "genes": genes, "born": day - age_days, "gen": 1,
		"food": 70.0, "mood": 65.0, "trust": 15.0, "last": day, "preg": {}, "rest_until": 0, "seed": randf() * 90.0, "sire": "", "dam": ""}
	next_id += 1
	return d


func critter_grown(d: Dictionary) -> bool:
	return day - d.born >= YOUNG


## Dogs and cats live at the house and need no room in the pasture.
func pasture_used() -> int:
	var n := 0
	for id: int in critters:
		var c: Dictionary = critters[id]
		if Critters.KINDS[c.kind].home != "yard":
			n += 1
	return n


func pasture_room() -> int:
	return PASTURE[pasture].room - pasture_used()


func room_for(kind: String) -> bool:
	if Critters.KINDS[kind].home == "yard":
		var pets := 0
		for id: int in critters:
			pets += int(Critters.KINDS[critters[id].kind].home == "yard")
		return pets < 12
	return pasture_room() > 0


func critter_price(d: Dictionary) -> int:
	var look := Critters.look_of(d.kind, d.genes)
	var p: float = Critters.KINDS[d.kind].price * [1.0, 1.25, 1.7, 2.6, 4.5, 8.0][look.rarity] * (0.75 + look.gift / 180.0)
	if not critter_grown(d):
		p *= 0.8
	return roundi(p / 5.0) * 5


## Greta's animals: a female and a male of every kind, new ones every two days.
func greta_offers(kind: String) -> Array:
	if day - greta_day >= 2 or greta.is_empty():
		greta = {}
		greta_day = day
		for k: String in Critters.KINDS:
			greta[k] = [make_critter(k, "w", Critters.roll(k)), make_critter(k, "m", Critters.roll(k))]
	if not greta.has(kind):
		greta[kind] = [make_critter(kind, "w", Critters.roll(kind)), make_critter(kind, "m", Critters.roll(kind))]
	return greta[kind]


func buy_critter(d: Dictionary) -> bool:
	if not room_for(d.kind) or not pay(critter_price(d), "Tiere"):
		return false
	greta[d.kind].erase(d)
	critters[d.id] = d
	learn_color(d)
	d.last = day - Critters.KINDS[d.kind].every + 1
	critters_changed.emit()
	tick_goal("buy")
	if d.kind == "chicken":
		tick_goal("hens")
	return true


func sell_critter(d: Dictionary) -> void:
	earn(roundi(critter_price(d) * 0.6), "Tiere")
	critters.erase(d.id)
	stars.erase(d.id)
	critters_changed.emit()


func ready_to_give(d: Dictionary) -> bool:
	var k: Dictionary = Critters.KINDS[d.kind]
	if k.gives == "" or not critter_grown(d) or d.food < 20.0:
		return false
	if d.sex == "m" and k.gives in ["egg", "duck_egg", "milk", "goat_milk"]:
		return false
	return day - d.last >= k.every


## Takes what the animal gives: [item, amount]
func collect(d: Dictionary) -> Array:
	var look := Critters.look_of(d.kind, d.genes)
	var item: String = Critters.KINDS[d.kind].gives
	var n: int = 1 + int(look.gift > 62) + int(d.mood > 75.0 and randf() < 0.6)
	if item == "egg" and randf() < (0.35 if look.title == "Goldfeder" else (0.07 if look.gift > 80 else 0.01)):
		item = "gold_egg"
		n = 1
	d.last = day
	d.trust = minf(d.trust + 2.0, 100.0)
	add_item(item, n)
	tick_goal("gather", n)
	return [item, n]


func feed_critter(d: Dictionary) -> String:
	if d.food > 94.0:
		return d.name + " ist satt."
	var eats: String = Critters.KINDS[d.kind].eats
	var from: Array = {"hay": ["hay"], "grain": ["grain", "wheat", "corn"], "fish": ["perch", "trout", "carp", "pike"], "carrot": ["carrot", "turnip", "apple", "cabbage"]}.get(eats, [])
	if not from.is_empty():
		var found := ""
		for id: String in from:
			if found == "" and count(id) > 0:
				found = id
		if found == "":
			return {"hay": "Kein Heu mehr. Bruno im Dorf verkauft welches.", "grain": "Keine Körner mehr. Bruno im Dorf verkauft welche.", "carrot": "Dafür brauchst du Möhren, Rüben oder Äpfel.", "fish": "Dafür brauchst du einen Fisch. Am Teich beißen sie gut."}[eats]
		add_item(found, -1)
	d.food = minf(d.food + 55.0, 100.0)
	d.trust = minf(d.trust + 4.0, 100.0)
	changed.emit()
	return ""


func feed_all() -> int:
	var n := 0
	for id: int in critters:
		if critters[id].food < 75.0 and Critters.KINDS[critters[id].kind].eats != "fish" and feed_critter(critters[id]) == "":
			n += 1
	return n


func pet_critter(d: Dictionary) -> String:
	var now := day * 24.0 + hour
	if d.get("pet_hour", -9.0) > now - 1.0:
		return d.name + " hat gerade genug gekuschelt."
	d["pet_hour"] = now
	d.mood = minf(d.mood + 14.0, 100.0)
	d.trust = minf(d.trust + 6.0, 100.0)
	changed.emit()
	return ""


func critter_can_breed(d: Dictionary) -> String:
	if not critter_grown(d): return "noch zu jung"
	if d.sex == "w" and not d.preg.is_empty(): return "brütet schon" if Critters.KINDS[d.kind].home == "pond" or d.kind == "chicken" else "trägt schon"
	if d.sex == "w" and day < d.rest_until: return "ruht sich aus"
	return ""


func breed_critters(sire: Dictionary, dam: Dictionary) -> bool:
	if not room_for(dam.kind) or not pay(critter_breed_cost(dam.kind), "Zucht"):
		return false
	dam.preg = {"genes": sire.genes.duplicate(true), "sire": sire.name, "gen": sire.gen, "due": day + Critters.KINDS[dam.kind].carry}
	save()
	return true


func critter_breed_cost(kind: String) -> int:
	return maxi(roundi(Critters.KINDS[kind].price * 0.12 / 5.0) * 5, 10)


## What the night brought: young animals, crops, finds of dog and cat, new notes on the board.
func _morning() -> void:
	var news: Array = []
	for id: int in critters.keys():
		var c: Dictionary = critters[id]
		if not c.preg.is_empty() and day >= c.preg.due:
			var k: Dictionary = Critters.KINDS[c.kind]
			var n := randi_range(1, k.litter)
			var made := 0
			for i in n:
				if not room_for(c.kind):
					break
				var y := make_critter(c.kind, "w" if randf() < 0.55 else "m", Critters.cross(c.preg.genes, c.genes), 0)
				y.gen = maxi(c.gen, c.preg.gen) + 1
				y.sire = c.preg.sire
				y.dam = c.name
				y.trust = 35.0
				critters[y.id] = y
				learn_color(y)
				stat("young")
				made += 1
				news.append({"young": y})
			c.preg = {}
			c.rest_until = day + 2
			if made > 0:
				tick_goal("young")
		if c.trust > 40.0 and critter_grown(c):
			if c.kind == "dog" and randf() < 0.7:
				var find: String = ["wood", "wood", "mushroom", "truffle", "glowshroom", "apple"].pick_random()
				add_item(find, 1)
				news.append({"text": "%s hat etwas gefunden: %s" % [c.name, Critters.item_name(find)], "icon": Critters.ITEMS[find][1]})
			elif c.kind == "cat" and randf() < 0.6:
				add_item("perch", 1)
				news.append({"text": "%s legt dir stolz einen Fisch vor die Tür." % c.name, "icon": "fish"})
	var rain := weather in ["rain", "drizzle", "storm"]
	var ripe := 0
	for p: Dictionary in plots:
		if p.crop != "":
			p.grown += (1.0 if p.wet or rain else 0.5) * (0.5 if season() == 3 else 1.0)
			ripe += int(p.grown >= Critters.CROPS[p.crop].days)
		p.wet = false
	if ripe > 0:
		news.append({"text": "%d %s reif für die Ernte." % [ripe, "Beet ist" if ripe == 1 else "Beete sind"], "icon": "sprout"})
	if day == 3 and not critters.values().any(func(c: Dictionary) -> bool: return c.kind == "cat"):
		var cat := make_critter("cat", "w", Critters.roll("cat"))
		cat.trust = 45.0
		critters[cat.id] = cat
		news.append({"text": "Eine kleine Katze sitzt vor deiner Tür. Sie möchte bleiben! Sie heißt %s." % cat.name, "icon": "cat"})
	rained = rain
	_farm_morning(news)
	weather = _roll_weather()
	if (day - 1) % SEASON_DAYS == 3:
		weather = "snow" if season() == 3 else "clear"      # nobody dances in the rain
	new_quests()
	critters_changed.emit()
	if not news.is_empty():
		morning_news.emit(news)


## What the helpers, the shop, the hives and the stallions did before sunrise.
func _farm_morning(news: Array) -> void:
	if helpers.has("feeder"):
		feed_all()
	if helpers.has("sprinkler"):
		for p: Dictionary in plots:
			p.wet = p.crop != ""
	if helpers.has("collector"):
		var n := 0
		for id: int in critters:
			if ready_to_give(critters[id]):
				n += collect(critters[id])[1]
		if n > 0:
			news.append({"text": "Der Sammelwagen hat %d Sachen eingesammelt." % n, "icon": "shopping-cart"})
	for g: Dictionary in greens:
		if g.crop != "":
			g.grown += 1.0
	if season() != 3 and built_count("beehive") > 0:
		var honey := built_count("beehive")
		add_item("honey", honey)
		news.append({"text": "Die Bienen schenken dir %d %s." % [honey, "Glas Honig" if honey == 1 else "Gläser Honig"], "icon": "hexagon"})
	var sold := 0
	var income := 0
	for id: String in wares.keys():
		while wares[id] > 0 and sold < shop_sales():
			wares[id] -= 1
			sold += 1
			income += shop_price(id)
		if wares[id] <= 0:
			wares.erase(id)
	if sold > 0:
		earn(income, "Hofladen")
		stat("sold", sold)
		news.append({"text": "Hofladen: %d Sachen verkauft, +%d Münzen" % [sold, income], "icon": "store"})
	var fees := 0
	for id: int in stud.duplicate():
		if not horses.has(id) or horses[id].owner != "me":
			stud.erase(id)
		else:
			fees += stud_fee(horses[id])
	if fees > 0:
		earn(fees, "Zucht")
		news.append({"text": "Deckgeld für deine Hengste: +%d Münzen" % fees, "icon": "hand-coins"})

	Trade.morning(news)


## A good name brings more guests to the farm shop.
func shop_sales() -> int:
	return 10 + Trade.level() / 2


func shop_price(id: String) -> int:
	return roundi(Critters.ITEMS[id][2] * maxf(1.25 * minf(Trade.factor(id), 1.2), 1.1))


## What other farms pay each day for a stallion of fame.
func stud_fee(h: Dictionary) -> int:
	return roundi((maxf(Genetics.breeding_value(h) - 55.0, 0.0) * 2.2 + h.wins * 6.0 + Genetics.look_of(h.genes).points * 10.0) / 5.0) * 5


# --- seasons and weather --------------------------------------------------------

const SEASONS: Array[String] = ["Frühling", "Sommer", "Herbst", "Winter"]
const SEASON_DAYS := 6


func season() -> int:
	return ((day - 1) / SEASON_DAYS) % 4


func _roll_weather() -> String:
	var odds: Dictionary = [{"clear": 5, "cloudy": 1, "drizzle": 2, "rain": 1, "fog": 2}, {"clear": 7, "cloudy": 1, "rain": 1, "storm": 1}, {"clear": 3, "cloudy": 2, "fog": 2, "rain": 2, "storm": 1}, {"clear": 3, "cloudy": 1, "snow": 4}][season()]
	var all: Array = []
	for w: String in odds:
		for i in odds[w]:
			all.append(w)
	return all.pick_random()


# --- field, quests, forest -------------------------------------------------------

func plant(i: int, crop: String) -> bool:
	if count("seed_" + crop) <= 0:
		return false
	add_item("seed_" + crop, -1)
	plots[i] = {"crop": crop, "grown": 0.0, "wet": false}
	tick_goal("plant")
	return true


func harvest(i: int) -> int:
	var p: Dictionary = plots[i]
	var c: Dictionary = Critters.CROPS[p.crop]
	var n: int = c.yield + int(randf() < 0.35)
	add_item(p.crop, n)
	if c.again:
		p.grown = c.days - 2.0
	else:
		plots[i] = {"crop": "", "grown": 0.0, "wet": false}
	return n


const ASKERS := {
	"Lotte": ["%s fehlen mir noch zum Backen.", "Die Kinder wünschen sich %s!"], "Karl": ["Früher hatte ich selbst %s. Bringst du mir welche?", "Mein alter Rücken! Holst du mir %s?"],
	"Timmi": ["Ich brauche %s für ein Geheimprojekt!", "Meine Mama sagt, ich soll nach %s fragen."], "Bruno": ["Im Laden sind %s ausverkauft.", "Meine Kunden fragen nach %s."],
	"Frieda": ["Für das Dorffest brauchen wir %s.", "Der Gemeinderat isst gern %s."], "Finn": ["Ich tausche Angelgeschichten gegen %s.", "%s wären jetzt genau richtig."], "Greta": ["Meine Tiere lieben %s.", "Hast du %s übrig?"]}


## Keeps three notes on the board; done ones make room for new ones overnight.
func new_quests() -> void:
	quests = quests.filter(func(q: Dictionary) -> bool: return not q.done and day - q.get("day", day) < 4)
	var pool: Array = ["carrot", "apple", "turnip", "egg", "perch", "wood"]
	if day > 3: pool += ["cabbage", "strawberry", "mushroom", "sunflower"]
	if day > 6: pool += ["trout", "corn", "pumpkin", "wool", "goat_milk"]
	if day > 10: pool += ["milk", "truffle", "carp", "glowshroom", "alpaca_wool", "angora"]
	while quests.size() < 3:
		var who: String = ASKERS.keys().pick_random()
		var item: String = pool.pick_random()
		if quests.any(func(q: Dictionary) -> bool: return q.who == who or q.item == item):
			continue
		var price: int = Critters.ITEMS[item][2]
		var n := clampi(roundi(randf_range(60.0, 130.0) / price), 1, 8)
		quests.append({"who": who, "item": item, "n": n, "reward": roundi((price * n * 1.6 + 25.0) / 5.0) * 5, "done": false, "day": day,
			"text": (ASKERS[who] as Array).pick_random() % Critters.item_name(item)})


func fill_quest(q: Dictionary) -> bool:
	if q.done or count(q.item) < q.n:
		return false
	add_item(q.item, -q.n)
	q.done = true
	friends[q.who] = friends.get(q.who, 0) + 1
	earn(q.reward, "Aufträge im Dorf")
	Trade.praise(3)
	tick_goal("quest")
	save()
	return true


## Throws the line: [fish, length in cm, record]. `quality` is 0 to 1.
func catch_fish(quality: float, deep := false) -> Array:
	var night := hour > 20.0 or hour < 5.0
	var weights := {}
	var sum := 0.0
	for f: String in Critters.FISH:
		var w: float = Critters.FISH[f][0]
		if f in ["carp", "pike"]: w *= 0.5 + quality * 1.4
		if f == "moonfish": w = 0.0 if not night else w * (1.0 + quality * 4.0) * (3.0 if deep else 1.0)
		if f == "perch": w *= 1.4 - quality * 0.8
		if deep and f in ["trout", "pike"]: w *= 1.6
		weights[f] = w
		sum += w
	var r := randf() * sum
	var got := "perch"
	for f: String in weights:
		r -= weights[f]
		if r <= 0.0:
			got = f
			break
	var d: Array = Critters.FISH[got]
	var cm := roundi(lerpf(d[1], d[2], clampf(randf() * 0.65 + quality * 0.35, 0.0, 1.0)))
	var record: bool = cm > fish_book.get(got, 0)
	if record:
		fish_book[got] = cm
	add_item(got, 1)
	tick_goal("fish")
	return [got, cm, record]


func see(id: String) -> bool:
	if nature.has(id):
		return false
	nature[id] = day
	if nature_seen() >= 6:
		tick_goal("nature")
	earn(40)
	return true


func race(id: String) -> Dictionary:
	for r: Dictionary in RACES:
		if r.id == id:
			return r
	return RACES[0]


## Five rivals: one clear favourite, one outsider, the rest between them.
func rivals() -> Array:
	var names := RIVALS.duplicate()
	names.shuffle()
	var out: Array = []
	for k in 5:
		out.append([names[k], Genetics.roll_wild(60.0).genes, randf() * 90.0, [4.0, 1.0, -1.0, -4.0, -8.0][k]])
	return out


func cup_open() -> bool:
	return cup_season != (day - 1) / SEASON_DAYS


func make_spirit() -> Dictionary:
	var blood := Genetics.roll_wild(76.0, 6.0)
	blood.genes["M"] = [1, 1]
	blood.genes["X"] = [1, 0]
	var h := make_horse(blood, "w" if randf() < 0.5 else "m", "me")
	h.name = "Nebelglanz"
	h.trust = 60.0
	horses_changed.emit()
	tick_goal("spirit")
	save()
	return h

## The outfit with real colours, for Person.dress.
func clothes() -> Dictionary:
	var c := outfit.duplicate(true)
	for k: String in c:
		if c[k] is String and not k in ["style", "wear", "sex"]:
			c[k] = Color(c[k])
	return c
