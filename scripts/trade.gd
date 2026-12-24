class_name Trade
extends RefCounted
## The economy: prices that follow supply, demand and season, big orders from other towns, the good name of the farm,
## running costs, projects of the village and the book of income and spending. All state lives in Game.

## What Bruno also sells never gets dearer than his own price, or one could buy and sell in a circle.
const STAPLES: Array[String] = ["hay", "grain", "carrot"]
## Goods that sell better in spring, summer, autumn, winter
const IN_SEASON := [
	["egg", "duck_egg", "wool", "honey", "cheese", "cloth", "plume", "turnip"],
	["strawberry", "jam", "juice", "yogurt", "mango", "shell", "trout", "sunflower"],
	["pumpkin", "pie", "corn", "mushroom", "soup", "truffle", "wheat", "flour", "apple"],
	["scarf", "pillow", "carpet", "cake", "furniture", "butter", "angora", "down", "alpaca_wool"]]
const RANKS: Array[String] = ["Kleiner Hof", "Bekannter Hof", "Markenhof", "Landesmarke", "Weltmarke"]
const TOP := 20
const TOWNS: Array[String] = ["Küstenhafen", "Moorheide", "Burgstadt", "Waldau", "Seenland", "Hochalm", "Rosental", "Kronstadt"]
const BUYERS: Array[String] = ["Hotel Seeblick", "Markthalle", "Schneiderei Faden", "Gasthof zur Linde", "Kinderheim Sonnenhof", "Kaufhaus Morgenstern", "Wanderzirkus", "Schloss Rosenstein"]
const DAYS := 4                  # how long an order stays open

## Village projects: name, icon, what each stage brings, goods of the three stages
const PROJECTS := {
	"market": {"name": "Markthalle", "icon": "store", "perk": "Bruno nimmt je Stufe 40 % mehr Ware ab, bevor der Preis sinkt", "goods": [{"wood": 60}, {"wood": 120, "furniture": 6}, {"furniture": 15, "cloth": 8}]},
	"port": {"name": "Handelshafen", "icon": "ship", "perk": "Je Stufe eine weitere Lieferung gleichzeitig", "goods": [{"wood": 90}, {"wood": 180, "tool": 6}, {"tool": 14, "crystal": 12}]},
	"road": {"name": "Landstraße", "icon": "truck", "perk": "Reisen zu Wettbewerben kosten je Stufe 15 % weniger", "goods": [{"ore": 20}, {"ore": 50, "tool": 5}, {"ore": 90, "tool": 14}]},
	"school": {"name": "Tierschule", "icon": "school", "perk": "Alle Tiere lernen im Training je Stufe 8 % mehr", "goods": [{"wood": 70, "hay": 30}, {"wood": 120, "carpet": 3}, {"furniture": 12, "carpet": 7}]},
	"clinic": {"name": "Tierklinik", "icon": "hospital", "perk": "Alle Tiere werden je Stufe 10 % langsamer hungrig", "goods": [{"wood": 60, "honey": 6}, {"cloth": 8, "honey": 15}, {"cloth": 16, "pillow": 14}]},
	"stadium": {"name": "Festwiese", "icon": "trophy", "perk": "Je Stufe 10 % mehr Preisgeld in allen Wettbewerben", "goods": [{"wood": 90}, {"wood": 200, "cloth": 6}, {"furniture": 14, "jewel": 6}]},
	"museum": {"name": "Museumsflügel", "icon": "landmark", "perk": "Funde bringen im Museum je Stufe 20 % mehr", "goods": [{"wood": 80}, {"wood": 150, "crystal": 8}, {"furniture": 12, "pearl": 6}]},
	"park": {"name": "Naturpark", "icon": "trees", "perk": "Je Stufe erscheinen in jedem Gebiet mehr Fundstellen", "goods": [{"wood": 50, "sunflower": 10}, {"honey": 15, "sunflower": 25}, {"plume": 8, "honey": 30}]}}
const PRICE: Array[int] = [3500, 14000, 42000]


# --- prices -------------------------------------------------------------------------

static func glut(id: String) -> float:
	return (Game.trade.get("glut", {}) as Dictionary).get(id, 0.0)


## How the price of today compares with the usual one.
static func factor(id: String) -> float:
	var f := 1.0 - 0.5 * glut(id)
	if id in Game.trade.get("hot", []):
		f *= 1.4
	if id in Game.trade.get("cold", []):
		f *= 0.75
	if id in IN_SEASON[Game.season()]:
		f *= 1.15
	return minf(f, 1.0) if id in STAPLES else f


static func value(id: String) -> int:
	return maxi(roundi(Critters.ITEMS[id][2] * factor(id)), 1)


static func trend(id: String) -> String:
	if glut(id) > 0.3:
		return "Bruno hat davon schon viel"
	if id in Game.trade.get("hot", []):
		return "Heute sehr gefragt"
	if id in Game.trade.get("cold", []):
		return "Heute kaum gefragt"
	if id in IN_SEASON[Game.season()]:
		return "Beliebt in dieser Jahreszeit"
	return ""


## Coins worth of one good that Bruno takes before its price has halved
static func appetite() -> float:
	return (2200.0 + 250.0 * level()) * (1.0 + 0.4 * stage("market"))


## Sells n pieces, each a little cheaper than the one before; returns the coins.
static func sell(id: String, n: int) -> int:
	n = mini(n, Game.count(id))
	if n <= 0:
		return 0
	var sum := 0
	if not Game.trade.has("glut"):
		Game.trade["glut"] = {}
	for i in n:
		sum += value(id)
		Game.trade.glut[id] = minf(glut(id) + Critters.ITEMS[id][2] / appetite(), 1.0)
	Game.add_item(id, -n)
	Game.earn(sum, "Verkauf bei Bruno")
	Game.stat("traded", sum)
	return sum


## What n pieces would bring now.
static func offer(id: String, n: int) -> int:
	var keep := glut(id)
	var sum := 0.0
	var f := factor(id) / maxf(1.0 - 0.5 * keep, 0.01)
	for i in n:
		sum += maxf(roundf(Critters.ITEMS[id][2] * minf(f * (1.0 - 0.5 * keep), 1.0 if id in STAPLES else 9.0)), 1.0)
		keep = minf(keep + Critters.ITEMS[id][2] / appetite(), 1.0)
	return roundi(sum)


static func _known() -> Array:
	return Critters.ITEMS.keys().filter(func(id: String) -> bool: return Game.stats.has("item_" + id) and not id in STAPLES and id != "wood")


# --- the good name of the farm ---------------------------------------------------------

static func need(l: int) -> int:
	return roundi(30.0 * pow(l, 1.7))


static func level() -> int:
	var l := 0
	while l < TOP and Game.fame >= need(l + 1):
		l += 1
	return l


static func rank() -> String:
	return RANKS[mini(level() / 4, 4)]


static func praise(n: int) -> void:
	var before := level()
	Game.fame += n
	if level() > before:
		Sfx.play("magic", -4.0)
		WasdUi.toast("Ansehen %d: %s" % [level(), rank()], {"icon": "badge-check", "tone": "good", "seconds": 5.0})
	Game.tick_goal("fame5", int(level() >= 5))


# --- orders of other towns -----------------------------------------------------------------

static func slots() -> int:
	return 3 + stage("port")


static func _order() -> Dictionary:
	var l := level()
	var pool: Array = _known()
	for id: String in ["egg", "turnip", "apple", "perch"]:
		if not id in pool:
			pool.append(id)
	pool.shuffle()
	var kinds := clampi(2 + int(randf() < 0.25 + 0.04 * l) + int(l > 8 and randf() < 0.4), 2, mini(4, pool.size()))
	var worth := (240.0 + 170.0 * pow(l, 1.2)) * randf_range(0.8, 1.35)
	var lines: Array = []
	var sum := 0
	for i in kinds:
		var id: String = pool[i]
		var price: int = Critters.ITEMS[id][2]
		var n := clampi(roundi(worth / kinds / price), 1, 24)
		sum += n * price
		lines.append({"item": id, "n": n, "have": 0})
	return {"who": BUYERS.pick_random(), "town": TOWNS.pick_random(), "lines": lines, "until": Game.day + DAYS,
		"reward": roundi(sum * randf_range(1.45, 1.75) / 10.0) * 10 + 60, "fame": 10 + roundi(sum / 110.0), "done": false}


## Morning: old orders leave, new ones come.
static func new_orders() -> void:
	Game.orders = Game.orders.filter(func(o: Dictionary) -> bool: return not o.done and o.until >= Game.day)
	while Game.orders.size() < slots():
		Game.orders.append(_order())


static func ready(o: Dictionary) -> bool:
	return o.lines.all(func(l: Dictionary) -> bool: return l.have >= l.n)


## Puts everything into the crates that fits; returns true when the order leaves.
static func load_up(o: Dictionary) -> bool:
	for l: Dictionary in o.lines:
		var n := mini(Game.count(l.item), l.n - l.have)
		if n > 0:
			Game.add_item(l.item, -n)
			l.have += n
	if not ready(o) or o.done:
		return false
	o.done = true
	Game.earn(o.reward, "Lieferungen")
	Game.stat("orders")
	praise(o.fame)
	Game.tick_goal("order")
	return true


# --- village projects -------------------------------------------------------------------------

static func stage(id: String) -> int:
	return Game.projects.get(id, 0)


static func stages() -> int:
	var n := 0
	for id: String in Game.projects:
		n += Game.projects[id]
	return n


static func can_build(id: String) -> bool:
	var s := stage(id)
	if s >= 3 or Game.coins < PRICE[s]:
		return false
	var goods: Dictionary = PROJECTS[id].goods[s]
	return goods.keys().all(func(g: String) -> bool: return Game.count(g) >= goods[g])


static func build(id: String) -> bool:
	if not can_build(id):
		return false
	var s := stage(id)
	Game.pay(PRICE[s], "Dorfprojekte")
	for g: String in PROJECTS[id].goods[s]:
		Game.add_item(g, -PROJECTS[id].goods[s][g])
	Game.projects[id] = s + 1
	praise(20 + 40 * s)
	Game.tick_goal("project")
	Game.save()
	return true


## Prize money and learning grow with the village.
static func prize(n: float) -> int:
	return roundi(n * (1.0 + 0.1 * stage("stadium")) / 10.0) * 10


static func learning() -> float:
	return 1.0 + 0.08 * stage("school")


# --- each day --------------------------------------------------------------------------------------

## Vet, wages and repairs. A small farm pays nothing, and nobody falls into debt.
static func upkeep() -> int:
	var n := Game.critters.size() * 3 + Game.mine().size() * 8 + Game.helpers.size() * 25
	for b: Dictionary in Game.built:
		n += 6 if Craft.BUILDS.has(b.id) and Craft.BUILDS[b.id][1] == "work" else 0
	return maxi(n - 60, 0)


static func morning(news: Array) -> void:
	close_day()
	var g: Dictionary = Game.trade.get("glut", {})
	for id: String in g.keys():
		g[id] = g[id] - 0.22
		if g[id] <= 0.0:
			g.erase(id)
	var pool := _known()
	pool.shuffle()
	Game.trade = {"glut": g, "hot": pool.slice(0, mini(3, pool.size() / 2)), "cold": pool.slice(3, 5) if pool.size() > 8 else []}
	new_orders()
	var cost := mini(upkeep(), Game.coins)
	if cost > 0:
		Game.pay(cost, "Laufende Kosten")
		news.append({"text": "Tierarzt, Löhne und Reparaturen: %d Münzen" % cost, "icon": "wrench"})
	if not Game.trade.hot.is_empty():
		news.append({"text": "Heute gefragt: " + ", ".join(Game.trade.hot.map(func(id: String) -> String: return Critters.item_name(id))), "icon": "trending-up"})


static func note(why: String, n: int) -> void:
	if not Game.ledger.has("now"):
		Game.ledger = {"now": {}, "days": []}
	Game.ledger.now[why] = Game.ledger.now.get(why, 0) + n


static func close_day() -> void:
	if not Game.ledger.has("now"):
		return
	Game.ledger.days.append({"day": Game.day - 1, "sums": Game.ledger.now})
	Game.ledger.now = {}
	while Game.ledger.days.size() > 12:
		Game.ledger.days.pop_front()
