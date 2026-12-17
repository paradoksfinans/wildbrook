class_name Craft
extends RefCounted
## What can be built on the farm, and what its workshops make.

## Where the player may build
const YARD := Rect2(-71.0, -56.0, 63.0, 106.0)

## name, kind (work, deco, animal), coins, wood, width, depth, text
const BUILDS := {
	"pmill": ["Mühle", "work", 450, 20, 4.6, 4.6, "Mahlt Weizen zu Mehl."],
	"kitchen": ["Landküche", "work", 600, 25, 4.9, 4.3, "Kuchen, Marmelade, Saft, Suppe und Torte."],
	"dairy": ["Käserei", "work", 800, 30, 4.9, 4.3, "Käse, Butter und Joghurt aus Milch."],
	"weaver": ["Webstube", "work", 900, 30, 4.9, 4.3, "Stoff, Schals, Teppiche und Kissen."],
	"workshop": ["Werkstatt", "work", 1000, 40, 4.9, 4.3, "Möbel, Werkzeug, Schmuck und Helfer für den Hof."],
	"greenhouse": ["Gewächshaus", "work", 1400, 30, 4.9, 4.3, "Sechs Beete, die auch im Winter wachsen und sich selbst gießen."],
	"farmshop": ["Hofladen", "work", 1200, 35, 4.9, 4.3, "Verkauft deine Waren jeden Morgen, ein Viertel teurer als bei Bruno."],
	"lab": ["Genlabor", "work", 3000, 40, 4.9, 4.3, "Zeigt verborgene Gene und schlägt Zuchtpaare vor."],
	"trophy": ["Trophäenhalle", "work", 2000, 50, 4.9, 4.3, "Champions, Rekorde und Erfolge deines Hofs."],
	"beehive": ["Bienenstock", "animal", 260, 8, 1.0, 1.0, "Gibt jeden Morgen Honig, außer im Winter."],
	"perch": ["Taubenschlag", "animal", 300, 15, 1.4, 1.4, "Brieftauben tragen zwei Sendungen am Tag statt einer."],
	"jump": ["Trainingshürde", "animal", 350, 12, 2.3, 0.8, "Training bringt 10 % mehr. Wirkt bis zu dreimal."],
	"flowerbed": ["Blumenbeet", "deco", 45, 2, 2.0, 1.0, ""], "flowerpot": ["Blumentopf", "deco", 20, 0, 0.7, 0.7, ""], "tulips": ["Tulpen", "deco", 15, 0, 0.0, 0.0, ""], "lavender": ["Lavendel", "deco", 15, 0, 0.0, 0.0, ""],
	"sunflower": ["Sonnenblume", "deco", 15, 0, 0.0, 0.0, ""], "rosearch": ["Rosenbogen", "deco", 120, 6, 0.0, 0.0, ""], "hedge": ["Hecke", "deco", 30, 0, 2.2, 0.8, ""], "pen": ["Weißer Zaun", "deco", 18, 1, 3.0, 0.25, ""],
	"lantern": ["Laterne", "deco", 60, 1, 0.5, 0.5, ""], "bench": ["Bank", "deco", 50, 5, 1.7, 0.6, ""], "picnic": ["Picknicktisch", "deco", 90, 8, 1.9, 1.8, ""], "swing": ["Schaukel", "deco", 140, 10, 3.0, 0.5, ""],
	"minifountain": ["Springbrunnen", "deco", 480, 0, 2.5, 2.5, ""], "gnome": ["Gartenzwerg", "deco", 35, 0, 0.5, 0.5, ""], "windspin": ["Windrad", "deco", 40, 2, 0.3, 0.3, ""], "scarecrow": ["Vogelscheuche", "deco", 45, 4, 0.5, 0.5, ""],
	"parasol": ["Sonnenschirm", "deco", 80, 2, 0.5, 0.5, ""], "flag": ["Fahne", "deco", 40, 3, 0.3, 0.3, ""], "bunting": ["Wimpelkette", "deco", 55, 2, 0.0, 0.0, ""], "statue": ["Pferdestatue", "deco", 900, 0, 1.4, 1.8, ""],
	"tent": ["Buntes Zelt", "deco", 320, 12, 4.2, 4.2, ""], "pavilion": ["Pavillon", "deco", 1500, 40, 6.2, 6.2, ""], "palm": ["Palme", "deco", 110, 0, 0.7, 0.7, ""], "xmastree": ["Lichterbaum", "deco", 260, 5, 2.4, 2.4, ""]}

## building -> recipes: product, what it takes, hours
const RECIPES := {
	"pmill": [["flour", {"wheat": 3}, 3.0]],
	"kitchen": [["juice", {"apple": 4}, 2.0], ["jam", {"strawberry": 3}, 3.0], ["soup", {"mushroom": 3}, 2.0], ["cake", {"flour": 1, "egg": 2, "apple": 2}, 4.0], ["pie", {"pumpkin": 1, "flour": 1, "egg": 1}, 5.0]],
	"dairy": [["goat_cheese", {"goat_milk": 2}, 6.0], ["butter", {"milk": 1}, 4.0], ["yogurt", {"milk": 1, "strawberry": 2}, 5.0], ["cheese", {"milk": 2}, 8.0]],
	"weaver": [["scarf", {"angora": 2}, 4.0], ["pillow", {"down": 2}, 4.0], ["cloth", {"wool": 2}, 6.0], ["carpet", {"alpaca_wool": 2}, 9.0]],
	"workshop": [["furniture", {"wood": 8}, 4.0], ["tool", {"ore": 2, "wood": 2}, 5.0], ["jewel", {"crystal": 2, "ore": 1}, 8.0]]}

## Helpers the workshop makes: name, text, icon, coins, goods
const HELPERS := {
	"feeder": ["Futterautomat", "Füttert jeden Morgen alle Weidetiere, solange Vorrat da ist.", "wheat", 1200, {"tool": 3}],
	"sprinkler": ["Feldsprenger", "Gießt jeden Morgen alle Beete auf dem Feld.", "droplets", 900, {"tool": 2}],
	"collector": ["Sammelwagen", "Sammelt jeden Morgen Eier, Milch, Wolle und mehr ein.", "shopping-cart", 2400, {"tool": 5, "furniture": 2}],
	"comb": ["Bürstenpfosten", "Deine Pferde halten sich selbst sauber.", "brush", 1600, {"tool": 4}],
	"pick": ["Silberhacke", "Bringt beim Abbauen doppelt so viel Erz und Kristall.", "pickaxe", 800, {"tool": 2, "crystal": 2}]}


static func title(id: String) -> String:
	return BUILDS[id][0]


static func takes(needs: Dictionary) -> String:
	var words: Array[String] = []
	for id: String in needs:
		words.append("%d %s" % [needs[id], Critters.item_name(id)])
	return ", ".join(words)


static func can(needs: Dictionary, times := 1) -> bool:
	for id: String in needs:
		if Game.count(id) < needs[id] * times:
			return false
	return true


static func use(needs: Dictionary, times := 1) -> void:
	for id: String in needs:
		Game.add_item(id, -needs[id] * times)


static func recipe(work: String, product: String) -> Array:
	for r: Array in RECIPES.get(work, []):
		if r[0] == product:
			return r
	return []
