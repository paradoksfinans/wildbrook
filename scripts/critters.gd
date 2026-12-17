class_name Critters
extends RefCounted
## Every animal that is not a horse: what it costs, gives and looks like, and how its colours are inherited.
## An animal is a plain Dictionary, so it saves as it is.
##
## Colour genes: each animal carries two colours. The lower number is dominant, so a rare colour (high number)
## shows only when both parents hand it down. Patches (pat) show when both alleles are 1.

## name, names of ewe / ram / young, price, home, product, days between products, food, sound, walking speed,
## unit (1.5 m / height, for the coat pattern), days a mother carries, young at once, colours [name, coat, coat2, odds]
const KINDS := {
	"chicken": {"name": "Huhn", "w": "Henne", "m": "Hahn", "young": "Küken", "price": 60, "home": "pasture", "gives": "egg", "every": 1, "eats": "grain", "speed": 0.8, "unit": 3.4, "carry": 1, "litter": 3, "icon": "egg",
		"colors": [["Rostbraun", "c97a45", "f4ead8", 0.45], ["Weiß", "f7f1e4", "fffaf0", 0.28], ["Schwarz", "433b3c", "7a3f35", 0.17], ["Silber", "b9c0c8", "f5f6f8", 0.08], ["Goldfeder", "f0b83e", "fff0c0", 0.02]]},
	"duck": {"name": "Ente", "w": "Ente", "m": "Erpel", "young": "Entenküken", "price": 90, "home": "pond", "gives": "duck_egg", "every": 1, "eats": "grain", "speed": 0.6, "unit": 3.9, "carry": 1, "litter": 3, "icon": "feather",
		"colors": [["Weiß", "fbf6ea", "ffffff", 0.45], ["Braun", "a67c52", "f1e6d2", 0.28], ["Grau", "8d97a0", "eef0f2", 0.17], ["Smaragd", "4f8f6d", "f6f2e6", 0.08], ["Mandarin", "e0803c", "5a6fb0", 0.02]]},
	"rabbit": {"name": "Kaninchen", "w": "Häsin", "m": "Rammler", "young": "Junges", "price": 120, "home": "pasture", "gives": "angora", "every": 2, "eats": "carrot", "speed": 1.3, "unit": 3.2, "carry": 1, "litter": 3, "icon": "rabbit",
		"colors": [["Braun", "a9805a", "f2e8d8", 0.42], ["Grau", "8f9499", "f0f0ee", 0.28], ["Weiß", "f8f4ea", "ffffff", 0.18], ["Zimt", "d98e55", "fbeedb", 0.09], ["Mitternacht", "3c4256", "c9d3e6", 0.03]]},
	"sheep": {"name": "Schaf", "w": "Aue", "m": "Widder", "young": "Lamm", "price": 260, "home": "pasture", "gives": "wool", "every": 2, "eats": "hay", "speed": 0.8, "unit": 1.45, "carry": 1, "litter": 1, "icon": "cloud",
		"colors": [["Weiß", "fbf5e6", "f2dfc8", 0.46], ["Schwarznase", "f6efe0", "3f3733", 0.26], ["Schokolade", "7a5844", "e8d3bc", 0.17], ["Silbergrau", "a7adb4", "4b4a50", 0.08], ["Rosenwolke", "f3b9c0", "fff0ea", 0.03]]},
	"goat": {"name": "Ziege", "w": "Ziege", "m": "Bock", "young": "Zicklein", "price": 320, "home": "pasture", "gives": "goat_milk", "every": 1, "eats": "hay", "speed": 1.1, "unit": 1.35, "carry": 1, "litter": 2, "icon": "mountain",
		"colors": [["Rehbraun", "b9875a", "f4e8d4", 0.44], ["Weiß", "f6f1e6", "e8dccb", 0.28], ["Rauchgrau", "8a8681", "efebe4", 0.18], ["Kastanie", "7d4630", "f4e3cf", 0.07], ["Mondziege", "c6d4e6", "ffffff", 0.03]]},
	"pig": {"name": "Schwein", "w": "Sau", "m": "Eber", "young": "Ferkel", "price": 360, "home": "pasture", "gives": "truffle", "every": 2, "eats": "carrot", "speed": 0.8, "unit": 1.9, "carry": 1, "litter": 3, "icon": "piggy-bank",
		"colors": [["Rosa", "f2b6a8", "f2b6a8", 0.48], ["Rotbraun", "b5694a", "b5694a", 0.26], ["Schwarz", "4b4243", "4b4243", 0.16], ["Sandfarben", "e2c08c", "e2c08c", 0.08], ["Goldschwein", "f2c14e", "f2c14e", 0.02]]},
	"alpaca": {"name": "Alpaka", "w": "Stute", "m": "Hengst", "young": "Fohlen", "price": 650, "home": "pasture", "gives": "alpaca_wool", "every": 2, "eats": "hay", "speed": 0.9, "unit": 0.95, "carry": 2, "litter": 1, "icon": "cloud-sun",
		"colors": [["Creme", "f4e4c6", "fdf6e8", 0.44], ["Karamell", "c88d55", "f2dfc4", 0.28], ["Schokolade", "6f4a39", "c9a88e", 0.17], ["Silber", "a3a8b0", "e8eaee", 0.08], ["Abendrot", "ea9a78", "fff0e2", 0.03]]},
	"cow": {"name": "Kuh", "w": "Kuh", "m": "Bulle", "young": "Kalb", "price": 900, "home": "pasture", "gives": "milk", "every": 1, "eats": "hay", "speed": 0.7, "unit": 1.0, "carry": 2, "litter": 1, "icon": "milk",
		"colors": [["Schwarz", "3f3939", "f5efe4", 0.42], ["Rotbunt", "a9583a", "f7ead9", 0.30], ["Hellbraun", "cf9f6c", "fbf1e0", 0.18], ["Blaugrau", "7d8ea3", "eef2f6", 0.07], ["Erdbeerkuh", "ef9aa2", "fff4ee", 0.03]]},
	"donkey": {"name": "Esel", "w": "Stute", "m": "Hengst", "young": "Fohlen", "price": 750, "home": "pasture", "gives": "", "every": 1, "eats": "hay", "speed": 0.9, "unit": 0.95, "carry": 2, "litter": 1, "icon": "shield",
		"colors": [["Grau", "94908d", "eee8dd", 0.48], ["Braun", "8a674c", "ecdcc6", 0.28], ["Schwarz", "48413f", "d8ccbe", 0.15], ["Weiß", "f3ede0", "ffffff", 0.07], ["Nebelblau", "8fa6b8", "f0f5f8", 0.02]]},
	"dog": {"name": "Hund", "w": "Hündin", "m": "Rüde", "young": "Welpe", "price": 480, "home": "yard", "gives": "", "every": 1, "eats": "treat", "speed": 2.0, "unit": 1.75, "carry": 1, "litter": 2, "icon": "dog",
		"colors": [["Karamell", "cc8f55", "fbf1e0", 0.40], ["Schwarzweiß", "3e3a3a", "f8f4ea", 0.28], ["Weiß", "f6f0e4", "ffffff", 0.18], ["Grau", "8c939a", "eff1f3", 0.10], ["Rotgold", "d9662f", "fff0da", 0.04]]},
	"cat": {"name": "Katze", "w": "Katze", "m": "Kater", "young": "Kätzchen", "price": 300, "home": "yard", "gives": "", "every": 1, "eats": "fish", "speed": 1.4, "unit": 2.4, "carry": 1, "litter": 2, "icon": "cat",
		"colors": [["Rot", "df9450", "fff3e2", 0.36], ["Grau", "8f949c", "f4f5f6", 0.28], ["Schwarz", "383436", "f4efe6", 0.20], ["Creme", "f0d9b4", "fffaf0", 0.12], ["Sternenkatze", "4a4f7d", "e6e0ff", 0.04]]},
	"pigeon": {"name": "Brieftaube", "w": "Taube", "m": "Täuberich", "young": "Küken", "price": 220, "home": "yard", "gives": "", "every": 1, "eats": "grain", "speed": 0.6, "unit": 4.5, "carry": 1, "litter": 2, "icon": "mail",
		"colors": [["Blaugrau", "bccada", "5f9c8f", 0.44], ["Weiß", "fbfaf4", "e8eef2", 0.28], ["Rotbraun", "b5694a", "e7c9a8", 0.17], ["Flieder", "a992cf", "e6dcf5", 0.08], ["Goldtaube", "f2c14e", "fff3c9", 0.03]]},
	"goose": {"name": "Gans", "w": "Gans", "m": "Ganter", "young": "Gössel", "price": 280, "home": "pond", "gives": "down", "every": 2, "eats": "grain", "speed": 0.7, "unit": 1.9, "carry": 1, "litter": 3, "icon": "feather",
		"colors": [["Weiß", "fdfaf2", "ffffff", 0.46], ["Graugans", "a39a8f", "eee8de", 0.28], ["Schecke", "8a7768", "fffaf0", 0.16], ["Himmelblau", "a9cbe4", "ffffff", 0.07], ["Goldgans", "f4c443", "fff0bb", 0.03]]},
	"falcon": {"name": "Falke", "w": "Falkin", "m": "Terzel", "young": "Küken", "price": 1400, "home": "yard", "gives": "", "every": 1, "eats": "fish", "speed": 0.6, "unit": 3.5, "carry": 2, "litter": 1, "icon": "bird", "at": "silver",
		"colors": [["Wanderfalke", "43536b", "f5ead6", 0.44], ["Rostbraun", "b5703f", "f7e6cb", 0.28], ["Schneefalke", "f4f3ee", "ffffff", 0.17], ["Nachtfalke", "3c4157", "c6cfe6", 0.08], ["Goldfalke", "f0b22e", "fff1c0", 0.03]]},
	"peacock": {"name": "Pfau", "w": "Henne", "m": "Hahn", "young": "Küken", "price": 1800, "home": "pasture", "gives": "plume", "every": 2, "eats": "grain", "speed": 0.6, "unit": 2.0, "carry": 1, "litter": 2, "icon": "feather", "at": "ranch",
		"colors": [["Königsblau", "2f6fd0", "3fa85c", 0.46], ["Smaragd", "1f9a7a", "5fc46a", 0.28], ["Violett", "8a4fc4", "c078d8", 0.16], ["Weiß", "fbfaf5", "e9eef5", 0.07], ["Regenbogen", "e84f8a", "3fb8d8", 0.03]]},
	"flamingo": {"name": "Flamingo", "w": "Henne", "m": "Hahn", "young": "Küken", "price": 1300, "home": "pasture", "gives": "plume", "every": 3, "eats": "fish", "speed": 0.6, "unit": 1.2, "carry": 1, "litter": 1, "icon": "feather", "at": "island",
		"colors": [["Rosa", "ff9db8", "ffd3de", 0.48], ["Koralle", "ff7f66", "ffc9b0", 0.28], ["Weiß", "fff6f2", "ffffff", 0.14], ["Flieder", "c79af0", "ecdcff", 0.07], ["Abendrot", "ff5a6e", "ffc457", 0.03]]},
	"parrot": {"name": "Papagei", "w": "Henne", "m": "Hahn", "young": "Küken", "price": 1100, "home": "yard", "gives": "mango", "every": 2, "eats": "carrot", "speed": 0.5, "unit": 4.0, "carry": 1, "litter": 2, "icon": "bird", "at": "island",
		"colors": [["Grün", "1fc46a", "ff5a3c", 0.40], ["Rot", "e8402f", "3f7fe0", 0.28], ["Blau", "2f86e0", "ffd23c", 0.20], ["Sonnengelb", "ffcf2e", "ff8a3c", 0.09], ["Regenbogen", "b04fd8", "3fd0c0", 0.03]]},
	"turtle": {"name": "Schildkröte", "w": "Weibchen", "m": "Männchen", "young": "Jungtier", "price": 950, "home": "pasture", "gives": "pearl", "every": 4, "eats": "carrot", "speed": 0.25, "unit": 3.0, "carry": 2, "litter": 2, "icon": "turtle", "at": "island",
		"colors": [["Moosgrün", "7fb04f", "d9e0a0", 0.46], ["Sandfarben", "d8b56f", "f5e6bd", 0.28], ["Türkis", "45b8a8", "c9f0e2", 0.16], ["Kirschblüte", "f09ab0", "ffe3e8", 0.07], ["Sternenpanzer", "5a66b8", "dfe4ff", 0.03]]},
	"capybara": {"name": "Capybara", "w": "Weibchen", "m": "Männchen", "young": "Jungtier", "price": 1500, "home": "pasture", "gives": "", "every": 1, "eats": "carrot", "speed": 0.6, "unit": 1.8, "carry": 2, "litter": 2, "icon": "bath", "at": "island",
		"colors": [["Haselnuss", "b07a4c", "e8cfae", 0.46], ["Zimt", "cf8449", "f5dcba", 0.28], ["Schokolade", "7a5038", "d5b596", 0.16], ["Honig", "eebd5f", "fff0cf", 0.07], ["Rosenholz", "e0929a", "ffe6e4", 0.03]]},
	"kangaroo": {"name": "Känguru", "w": "Weibchen", "m": "Männchen", "young": "Joey", "price": 1900, "home": "pasture", "gives": "", "every": 1, "eats": "hay", "speed": 1.4, "unit": 1.2, "carry": 2, "litter": 1, "icon": "chevrons-up", "at": "island",
		"colors": [["Rotbraun", "d9703a", "f3ddc0", 0.46], ["Grau", "9a9a9c", "eeeae2", 0.28], ["Sand", "e3bf86", "fff2da", 0.16], ["Schnee", "f7f3ea", "ffffff", 0.07], ["Abendglut", "ee6f4a", "ffe0a8", 0.03]]},
	"redpanda": {"name": "Roter Panda", "w": "Weibchen", "m": "Männchen", "young": "Jungtier", "price": 2400, "home": "pasture", "gives": "", "every": 1, "eats": "carrot", "speed": 0.9, "unit": 2.2, "carry": 2, "litter": 2, "icon": "paw-print", "at": "island",
		"colors": [["Feuerrot", "d9622c", "fff1dc", 0.50], ["Kastanie", "a24a2c", "f7e0c6", 0.28], ["Honig", "eda33f", "fff4dc", 0.14], ["Silber", "a8b0bc", "ffffff", 0.06], ["Kirschblüte", "f08aa4", "fff0f2", 0.02]]},
	"penguin": {"name": "Pinguin", "w": "Weibchen", "m": "Männchen", "young": "Küken", "price": 1200, "home": "pond", "gives": "trout", "every": 2, "eats": "fish", "speed": 0.5, "unit": 2.4, "carry": 1, "litter": 1, "icon": "snowflake", "at": "frost",
		"colors": [["Schwarz", "34384a", "fdfbf4", 0.46], ["Blau", "3f78c4", "f4fbff", 0.28], ["Braun", "7a5a48", "fff3e2", 0.16], ["Eisblau", "8fd0ee", "ffffff", 0.07], ["Kaisergold", "e8a828", "fff8dc", 0.03]]},
	"reindeer": {"name": "Rentier", "w": "Kuh", "m": "Bulle", "young": "Kalb", "price": 2200, "home": "pasture", "gives": "milk", "every": 2, "eats": "hay", "speed": 0.9, "unit": 1.0, "carry": 2, "litter": 1, "icon": "gift", "at": "frost",
		"colors": [["Nussbraun", "9a6f4c", "f3e6d0", 0.46], ["Grau", "9c9a98", "f7f4ee", 0.28], ["Weiß", "f6f2e8", "ffffff", 0.16], ["Polarlicht", "7fb8b0", "e2fff6", 0.07], ["Sternschnuppe", "6f78c8", "fff2b8", 0.03]]},
	"fox": {"name": "Silberfuchs", "w": "Fähe", "m": "Rüde", "young": "Welpe", "price": 3000, "home": "yard", "gives": "", "every": 1, "eats": "fish", "speed": 1.2, "unit": 1.8, "carry": 2, "litter": 2, "icon": "paw-print", "at": "wild",
		"colors": [["Rotfuchs", "d9702f", "fff4e4", 0.5], ["Sandfuchs", "e0b070", "fff6e2", 0.3], ["Schneefuchs", "f6f4ee", "ffffff", 0.15], ["Nachtfuchs", "3f4560", "cdd6ee", 0.04], ["Silberfuchs", "a8b4c6", "ffffff", 0.01]]}}

const TELLS := {"chicken": "Legt jeden Tag Eier.", "duck": "Schwimmt auf deinem Teich und legt Enteneier.", "rabbit": "Gibt alle zwei Tage weiche Angorawolle und hüpft gern um die Wette.", "sheep": "Gibt alle zwei Tage Wolle.",
	"goat": "Gibt jeden Tag Ziegenmilch und ist immer neugierig.", "pig": "Findet alle zwei Tage Trüffel.", "alpaca": "Gibt alle zwei Tage kostbare Alpakawolle.", "cow": "Gibt jeden Tag Milch.",
	"donkey": "Passt auf alle auf. Mit Esel ist die ganze Weide besser gelaunt.", "dog": "Begleitet dich überallhin, findet nachts Schätze und läuft Agility.", "cat": "Schläft am Haus, klettert wie ein Weltmeister und bringt dir manchmal einen Fisch.",
	"pigeon": "Trägt jeden Tag eine Sendung ins Land und bringt Geschenke zurück.", "goose": "Schwimmt auf deinem Teich und gibt alle zwei Tage Daunen.", "falcon": "Kundschaftet seltene Wildtiere aus und fliegt im Flugwettbewerb.",
	"peacock": "Schlägt ein Rad und schenkt dir alle zwei Tage eine Prachtfeder.", "flamingo": "Steht am liebsten auf einem Bein und schenkt dir Federn.", "parrot": "Plappert am Haus und bringt dir Mangos.",
	"turtle": "Langsam, uralt und freundlich. Findet alle vier Tage eine Perle.", "capybara": "Alle Tiere mögen es. Ein Capybara macht die ganze Weide gelassener.", "kangaroo": "Hüpft in großen Sätzen über die Weide.",
	"redpanda": "Putzt sich, schläft und sieht dabei wunderbar aus.", "penguin": "Watschelt um deinen Teich und fängt dir Forellen.", "reindeer": "Trägt ein prächtiges Geweih und gibt kräftige Milch.", "fox": "Ein wilder Freund, der freiwillig geblieben ist."}

## Animals whose coat can show patches
const SPOTTED: Array[String] = ["rabbit", "goat", "pig", "donkey", "cow", "dog", "cat", "capybara", "kangaroo", "reindeer"]
const FLYERS: Array[String] = ["bird", "pigeon", "falcon", "parrot"]
## Height in meters, for pictures and bubbles
const TALL := {"chicken": 0.46, "duck": 0.40, "rabbit": 0.48, "sheep": 1.05, "goat": 1.2, "pig": 0.95, "alpaca": 1.7, "cow": 1.75, "donkey": 1.65, "dog": 0.92, "cat": 0.66, "hare": 0.48, "squirrel": 0.36, "frog": 0.17, "bird": 0.20,
	"butterfly": 0.15, "hedgehog": 0.30, "fox": 0.85, "deer": 1.7, "owl": 0.38, "fish": 0.24, "pigeon": 0.34, "falcon": 0.46, "goose": 0.82, "peacock": 1.25, "flamingo": 1.5, "parrot": 0.46, "turtle": 0.55, "capybara": 0.85, "kangaroo": 1.45, "redpanda": 0.75, "penguin": 0.62, "reindeer": 1.9}

## What can be carried, sold and asked for: name, plural-ready name, icon, price, tint
const ITEMS := {
	"hay": ["Heu", "wheat", 4, "d9a520"], "grain": ["Körner", "bean", 2, "c99a4a"], "carrot": ["Möhren", "carrot", 6, "e87f2f"], "apple": ["Äpfel", "apple", 8, "d8402f"],
	"egg": ["Eier", "egg", 14, "e8c79a"], "gold_egg": ["Goldene Eier", "egg", 160, "e0a52c"], "duck_egg": ["Enteneier", "egg", 22, "a9c4b0"], "wool": ["Wolle", "cloud", 62, "b9b09c"],
	"angora": ["Angorawolle", "feather", 40, "a58fb5"], "goat_milk": ["Ziegenmilch", "milk", 48, "8fa27a"], "milk": ["Milch", "milk", 95, "5f93c0"], "truffle": ["Trüffel", "nut", 90, "7a5540"],
	"alpaca_wool": ["Alpakawolle", "cloud-sun", 135, "c88d55"], "wood": ["Holz", "tree-deciduous", 7, "8a5f3f"],
	"turnip": ["Rüben", "leaf", 17, "d66fa0"], "cabbage": ["Kohlköpfe", "clover", 30, "7fae4a"], "strawberry": ["Erdbeeren", "cherry", 16, "e04a42"], "corn": ["Maiskolben", "wheat", 34, "dfb02e"],
	"pumpkin": ["Kürbisse", "sun", 78, "ee8a2c"], "sunflower": ["Sonnenblumen", "flower", 52, "e3a823"],
	"mushroom": ["Waldpilze", "umbrella", 20, "c9553f"], "glowshroom": ["Leuchtpilze", "sparkles", 65, "3fa8a0"],
	"perch": ["Barsche", "fish", 22, "8aa05a"], "trout": ["Forellen", "fish", 38, "b08a6a"], "wheat": ["Weizen", "wheat", 15, "e6b93a"], "flour": ["Mehl", "shopping-bag", 70, "d9c7a0"], "cheese": ["Käselaibe", "pizza", 285, "eab52e"], "goat_cheese": ["Ziegenkäse", "pizza", 150, "cfc59a"], "butter": ["Butter", "square", 145, "f0cf4e"], "yogurt": ["Erdbeerjoghurt", "cup-soda", 195, "ef7fa0"],
	"cloth": ["Stoffballen", "scroll", 195, "6f9fd0"], "scarf": ["Angoraschals", "venetian-mask", 130, "b078c8"], "carpet": ["Alpakateppiche", "layers", 410, "c9584a"], "pillow": ["Daunenkissen", "cloud", 180, "8fb8dc"], "cake": ["Apfelkuchen", "cake", 185, "d9824a"], "jam": ["Erdbeermarmelade", "cherry", 84, "d8354a"],
	"juice": ["Apfelsaft", "cup-soda", 52, "e0a030"], "soup": ["Pilzsuppe", "soup", 95, "b8704a"], "pie": ["Kürbistorte", "cake", 255, "ee8a2c"], "furniture": ["Möbel", "sofa", 110, "a86f3f"], "tool": ["Werkzeug", "wrench", 155, "7f8ea0"], "jewel": ["Schmuck", "gem", 390, "4fb8d8"], "honey": ["Honig", "hexagon", 48, "eda528"],
	"ore": ["Erz", "anvil", 42, "d08a3c"], "crystal": ["Kristalle", "gem", 95, "7a9ae8"], "plume": ["Prachtfedern", "feather", 170, "3f8fd0"], "down": ["Daunen", "feather", 58, "9ab8d0"], "pearl": ["Perlen", "circle-dot", 260, "c8a8e0"], "mango": ["Mangos", "cherry", 60, "ff9a3c"], "shell": ["Muscheln", "shell", 26, "f08aa0"],
	"carp": ["Karpfen", "fish", 55, "a07a3a"], "pike": ["Hechte", "fish", 85, "6a8a5a"], "moonfish": ["Mondfische", "fish", 240, "5f7fc0"]}

const CROPS := {
	"turnip": {"days": 2.0, "seed": 8, "yield": 2, "again": false, "size": 1.25}, "cabbage": {"days": 3.0, "seed": 14, "yield": 2, "again": false, "size": 1.35},
	"strawberry": {"days": 3.0, "seed": 28, "yield": 3, "again": true, "size": 1.25}, "sunflower": {"days": 3.0, "seed": 20, "yield": 2, "again": false, "size": 1.0},
	"wheat": {"days": 2.0, "seed": 10, "yield": 3, "again": false, "size": 1.15}, "corn": {"days": 4.0, "seed": 24, "yield": 4, "again": false, "size": 1.0}, "pumpkin": {"days": 5.0, "seed": 40, "yield": 3, "again": false, "size": 1.35}}

const FISH := {"perch": [0.46, 18, 38, "8aa05a", "e8e6c8"], "trout": [0.27, 25, 55, "b08a6a", "f2d9c4"], "carp": [0.15, 35, 80, "b88a3c", "f0dca8"], "pike": [0.09, 50, 115, "6a8a5a", "dfe6c4"], "moonfish": [0.03, 60, 130, "6f8fd6", "eaf2ff"]}

## Wild animals of the nature book: name, hint, coat, coat2
const WILD := {
	"butterfly": ["Schmetterling", "Flattert tagsüber über die Wiesen.", "f2a63c", "fff3d0"], "bird": ["Rotkehlchen", "Pickt auf Wegen. Geh langsam heran.", "8d7358", "e5733e"],
	"squirrel": ["Eichhörnchen", "Sammelt Nüsse unter großen Bäumen.", "c2693a", "fbeedb"], "hare": ["Feldhase", "Sitzt morgens und abends im hohen Gras.", "a58560", "f2e8d8"],
	"frog": ["Laubfrosch", "Quakt am Ufer des Teichs.", "6fae3e", "e6efb0"], "hedgehog": ["Igel", "Kommt erst in der Dämmerung heraus.", "7d6350", "e9d7bd"],
	"deer": ["Reh", "Lebt im Whisperwood und ist sehr scheu.", "b97a48", "fbeedb"], "fox": ["Fuchs", "Streift in der Dämmerung am Waldrand entlang.", "d9702f", "fff4e4"],
	"owl": ["Eule", "Wacht nachts im Whisperwood auf alten Baumstümpfen.", "9a7a58", "f1e4cc"], "wildhorse": ["Wildpferd", "Zieht in kleinen Herden durch die Sonnenfelder.", "c98a55", "f3e2c4", "horse"], "wildgoose": ["Wildgans", "Rastet am Ufer des Kristallsees.", "a39a8f", "eee8de", "goose"], "flamingo": ["Flamingo", "Steht auf einem Bein am Strand der Paradiesinsel.", "ff9db8", "ffd3de"],
	"parrot": ["Papagei", "Krächzt unter den Palmen der Paradiesinsel.", "e8402f", "3f7fe0"], "turtle": ["Meeresschildkröte", "Sonnt sich auf der Paradiesinsel.", "45b8a8", "c9f0e2"], "ibex": ["Steinbock", "Klettert zwischen den Felsen der Silberberge.", "9a7a58", "f0e2cc", "goat"], "eagle": ["Wanderfalke", "Ruht tagsüber auf den Höhen der Silberberge.", "6d7f95", "f5ead6", "falcon"],
	"penguin": ["Pinguin", "Watschelt am Eissee im Frosttal.", "34384a", "fdfbf4"], "reindeer": ["Rentier", "Zieht durch den Schnee im Frosttal.", "9a6f4c", "f3e6d0"],
	"whitehorse": ["Weißer Wildhengst", "Erscheint nur bei Nebel am Morgen in den Sonnenfeldern.", "fbfaf6", "ffffff", "horse"], "pinto": ["Geflecktes Wildpferd", "Kommt nur im Frühling auf die Sonnenfelder.", "b4623a", "f2dcaa", "horse"], "blackcat": ["Schwarze Waldkatze", "Schleicht nachts durch den Whisperwood.", "2e2c38", "6a6480", "cat"],
	"silverfox": ["Silberfuchs", "Läuft in der Dämmerung durch das verschneite Frosttal.", "a8b4c6", "ffffff", "fox"], "goldfalcon": ["Goldener Falke", "Sitzt bei Sonnenaufgang auf einem Gipfel der Silberberge.", "f0b22e", "fff1c0", "falcon"], "rainrabbit": ["Regenbogenkaninchen", "Hoppelt nach einem Regentag über die Wiese am Dorf.", "8fb8f0", "ffd9ec", "rabbit"],
	"spirit": ["Mondpferd", "Man erzählt, es steht nachts zwischen den alten Steinen.", "b9cdf0", "ffffff"]}

const NAMES: Array[String] = ["Pünktchen", "Flocke", "Krümel", "Lotte", "Emil", "Frieda", "Mogli", "Wolke", "Keks", "Paula", "Hugo", "Nelly", "Socke", "Rosi", "Anton", "Molly", "Fritz", "Elsa", "Muffin", "Greta", "Kalle", "Susi", "Balu", "Tilly", "Pippa", "Oskar", "Zora", "Knut", "Minze", "Honig", "Toffee", "Lilli", "Bruno", "Karlchen", "Mimi", "Pauline"]


static func item_name(id: String) -> String:
	return ITEMS[id][0]


static func tint(id: String) -> Color:
	return Color(ITEMS[id][3])


static func _roll_color(kind: String) -> int:
	var r := randf()
	var list: Array = KINDS[kind].colors
	for i in list.size():
		r -= list[i][3]
		if r <= 0.0:
			return i
	return 0


static func roll(kind: String, quality := 45.0) -> Dictionary:
	return {"color": [_roll_color(kind), _roll_color(kind)], "pat": [int(randf() < 0.35), int(randf() < 0.35)],
		"give": [clampf(randfn(quality, 14.0), 5.0, 95.0), clampf(randfn(quality, 14.0), 5.0, 95.0)], "big": [int(randf() < 0.3), int(randf() < 0.3)]}


static func cross(a: Dictionary, b: Dictionary) -> Dictionary:
	var g := {}
	for k: String in ["color", "pat", "big"]:
		g[k] = [a[k][randi() % 2], b[k][randi() % 2]]
	# the gift to give grows a little from parents to young
	g["give"] = [clampf(a.give[randi() % 2] + randfn(3.5, 5.0), 5.0, 100.0), clampf(b.give[randi() % 2] + randfn(3.5, 5.0), 5.0, 100.0)]
	return g


## Returns color, coat2, title, patches, rarity (0 to 5), size, gift (0 to 100)
static func look_of(kind: String, genes: Dictionary) -> Dictionary:
	var i: int = mini(genes.color[0], genes.color[1])
	var c: Array = KINDS[kind].colors[i]
	var pat: bool = genes.pat[0] + genes.pat[1] == 2 and kind in SPOTTED
	if kind == "cow":
		pat = genes.pat[0] + genes.pat[1] < 2        # most cows are pied
	var big: bool = genes.big[0] + genes.big[1] == 2
	var points: int = [0, 1, 2, 3, 5][i] + int(pat and kind != "cow") + int(big)
	var title: String = c[0]
	if pat:
		title += " gefleckt"
	return {"coat": Color(c[1]), "coat2": Color(c[2]), "title": title, "patches": pat, "rarity": [0, 1, 2, 3, 3, 4, 4, 5][mini(points, 7)], "size": 1.14 if big else 1.0, "big": big,
		"gift": roundi(maxf(genes.give[0], genes.give[1]) * 0.6 + minf(genes.give[0], genes.give[1]) * 0.4)}


## The odds of each colour for the young of two animals, [[name, percent], …]
static func forecast(kind: String, a: Dictionary, b: Dictionary) -> Array:
	var odds := {}
	for x: int in a.color:
		for y: int in b.color:
			var n: String = KINDS[kind].colors[mini(x, y)][0]
			odds[n] = odds.get(n, 0) + 25
	var list: Array = []
	for n: String in odds:
		list.append([n, odds[n]])
	list.sort_custom(func(p: Array, q: Array) -> bool: return p[1] > q[1])
	return list

## Rare wild animals: the place they show up, what they like, what they become when they trust you.
const RARE := {
	"whitehorse": {"at": [-36.0, 118.0], "likes": ["apple", "carrot"], "becomes": "horse"}, "pinto": {"at": [30.0, 120.0], "likes": ["apple", "carrot"], "becomes": "horse"},
	"blackcat": {"at": [-44.0, -90.0], "likes": ["perch", "trout", "carp"], "becomes": "cat"}, "silverfox": {"at": [-48.0, -186.0], "likes": ["perch", "trout", "egg"], "becomes": "fox"},
	"goldfalcon": {"at": [92.0, -218.0], "likes": ["trout", "perch", "carp"], "becomes": "falcon"}, "rainrabbit": {"at": [60.0, 30.0], "likes": ["carrot", "cabbage", "turnip"], "becomes": "rabbit"}}


static func model(id: String) -> String:
	if WILD.has(id) and WILD[id].size() > 4:
		return WILD[id][4]
	return id


## Is the rare animal out right now?
static func rare_out(id: String, hour: float) -> bool:
	if Game.tame.get(id, 0) >= 3:
		return false
	match id:
		"whitehorse": return Game.weather == "fog" and hour > 5.0 and hour < 10.5
		"pinto": return Game.season() == 0 and hour > 7.0 and hour < 19.0
		"blackcat": return hour > 20.5 or hour < 4.5
		"silverfox": return hour > 16.5 or hour < 8.5
		"goldfalcon": return hour > 5.0 and hour < 8.5
		"rainrabbit": return (Game.rained or Game.weather in ["rain", "drizzle"]) and hour > 6.0 and hour < 20.0
	return false
