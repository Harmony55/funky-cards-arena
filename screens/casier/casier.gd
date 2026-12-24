extends AbstractScreen

const ITEMS_SAVE_FILE: String = "user://donay.data"

onready var boxOff = preload("res://screens/builder/boxEmpty.png")
onready var boxOn = preload("res://screens/builder/boxFull.png")


onready var funkyOn = preload("res://screens/casier/button/FunkyCardsActive.png")
onready var funkyOff = preload("res://screens/casier/button/FunkyCardsBase.png")

onready var orbeOn = preload("res://screens/casier/button/OrbeActive.png")
onready var orbeOff = preload("res://screens/casier/button/OrbeBase.png")

onready var skinOn = preload("res://screens/casier/button/SkinOrbeActive.png")
onready var skinOff = preload("res://screens/casier/button/SkinOrbeBase.png")

onready var arenaOn = preload("res://screens/casier/button/Arene.png")
onready var arenaOff = preload("res://screens/casier/button/AreneBase.png")

onready var collectionOn = preload("res://screens/casier/button/Collection.png")
onready var collectionOff = preload("res://screens/casier/button/CollectionBase.png")

onready var emoteOn = preload("res://screens/casier/button/Emote.png")
onready var emoteOff = preload("res://screens/casier/button/EmoteBase.png")

onready var emoteBackground = preload("res://screens/casier/backgroundEmote.png")
onready var collectionBackground = preload("res://screens/casier/backgroundCollection.png")
onready var packBackground = preload("res://screens/casier/backgroundCasier.png")
onready var arenaBackground = preload("res://screens/casier/backgroundArena.png")
onready var orbeBackground = preload("res://screens/casier/backgroundOrbe.png")
onready var skinBackground = preload("res://screens/casier/backgroundSkin.png")

onready var PreviewChaussureDrip = preload("res://screens/casier/icon/preview/OrbePreviewChaussureDrip.png")
onready var PreviewHaut = preload("res://screens/casier/icon/preview/OrbePreviewHautForme.png")
onready var PreviewNerd = preload("res://screens/casier/icon/preview/OrbePreviewNerd.png")
onready var PreviewFez = preload("res://screens/casier/icon/preview/OrbePreviewFez.png")

# Declare member variables here. Examples:
# var a = 2
var columns = 0
var row = 0

var buttonState = ""

var cardSelected


var selected = 0
onready var grid = $Control/ScrollContainer/GridContainer
var size

# Called when the node enters the scene tree for the first time.
func _ready():
	$AudioStreamPlayer.play(Global.music_timeCasier)
	
	CardEngine.clean()
	CardEngine.setup()
	var _store: CardDeck = CardDeck.new()
	var db = CardEngine.db().get_database("main")
	
	_store.populate_all(db)
	container.set_store(_store)
	
	$BuilderLayout.visible = false
	$Label.text = ""
	selected = -1
	buttonState = "Ouvrire"
	randomize()
	if not UserStores._get_items().has("orbe"):
		$OrbeButton.visible = false
	
	if not UserStores._get_items().has("orbeSkin"):
		UserStores.save_object("orbeSkin",":lovide:")
	
	if not UserStores._get_items().has("arena"):
		$ArenaButton.visible = false
		
	if not UserStores._get_items().has("emote"):
		UserStores.save_object("emote","cc")
	
	UserStores.save_item("Funky Pack 1.1", 0)
	UserStores.save_item("Funky Pack 1.1.1", 0)
	UserStores.save_item("Funky Pack", 0)
	UserStores.save_item("obamium", 0)
	
	var number = 0
	for i in range(0,UserStores._get_items()["Funky Pack"]):
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = i
		pack.name = str(i)
		pack.setUp("Funky Pack")
		grid.add_child(pack)
		number += 1
	
	for i in range(0,UserStores._get_items()["Funky Pack 1.1"]):
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = i+number
		pack.name = str(i+number)
		pack.setUp("Funky Pack 1.1")
		grid.add_child(pack)
	
	for i in range(0,UserStores._get_items()["Funky Pack 1.1.1"]):
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = i+number
		pack.name = str(i+number)
		pack.setUp("Funky Pack 1.1.1")
		grid.add_child(pack)
	
	$ObamiumNumber.text = str(UserStores._get_items()["obamium"])
	
	$Control/ScrollContainer/GridContainer
	
func updateInput():
	if UserStores._get_items()["Funky Pack"] == 0 and UserStores._get_items()["Funky Pack 1.1"] == 0 and UserStores._get_items()["Funky Pack 1.1.1"] == 0 and buttonState == "Ouvrire":
		return
	if buttonState == "Acheter":
		return
	size = grid.get_child_count()
	for i in grid.get_children():
		i.selected = false
		#if i.valider == false:
	if selected >= size:
		selected = 0
	elif selected < 0:
		grid.get_children()[size-1].selected = true
	else:
		grid.get_children()[selected].selected = true
	if selected < 0:
		selected = size-1
	else:
		grid.get_children()[selected].selected = true
	$Title.text = str(grid.get_child(selected).nom)
	$Label.text = str(grid.get_child(selected).desc)
	if str(grid.get_child(selected).nom) == "Chaussures drip":
		$Sprite2.texture = PreviewChaussureDrip
	if str(grid.get_child(selected).nom) == "Haut de forme":
		$Sprite2.texture = PreviewHaut
	if str(grid.get_child(selected).nom) == "Nerd":
		$Sprite2.texture = PreviewNerd
	if str(grid.get_child(selected).nom) == "Fez":
		$Sprite2.texture = PreviewFez

func _input(event):
	if event is InputEventKey and event.pressed:
		if event.scancode == KEY_RIGHT :
			$Control/Selector.rect_position.x += 185
			selected += 1
			row += 1
		if event.scancode == KEY_LEFT :
			$Control/Selector.rect_position.x -= 185
			selected -= 1
			row -= 1
		if event.scancode == KEY_UP :
			$Control/Selector.rect_position.y -= 185
			selected -= 4
			columns += 1
		if event.scancode == KEY_DOWN :
			$Control/Selector.rect_position.y += 185
			selected += 4
			columns -= 1
		updateInput()


func _on_ScrollContainer_scroll_started():
	$Control/Selector.rect_position.y -= $Control/ScrollContainer.scroll_vertical

func boosterClosed():
	$AudioStreamPlayer.stream_paused = false
	$MusicOpening.stop()

func _on_Button_pressed():
	$click.play()
	yield($click, "finished")

#	emit_signal("next_screen", "opening")
	if buttonState == "Emote":
		$EmoteSound.stream = load("res://audio/Effect/"+$Title.text+".wav")
		$EmoteSound.play()

	if buttonState == "Acheter":
		if dateSelected.get_text("name") == "OsJuan":
			$Ban.visible = true
			$Ciao.play()
			$AudioStreamPlayer.stop()
			var options = ["jusqu'à après-demain","34 minutes","jusqu'à la 1.2","jusqu'à Kirbo 6","pour 9 vies","jusqu'au couvre mimir","13 anos","jusqu'à la pire saison","27 jours","35 secondes","une demi-heure","60 jours","2 ans et demi","5 années fiscales","à la mort du charme","le temps c'est de l'argent","ciao"]
			$Ban/BanText.text = options[randi() % options.size()]
			print(options.size())
			
			return
		if dateSelected.get_category("rarity") == "commun":
			if UserStores._get_items()["obamium"] > 300-1:
				UserStores.save_item("obamium",300*-1)
				UserStores.save_card(dateSelected.id)
				
		if dateSelected.get_category("rarity") == "atypique":
			if UserStores._get_items()["obamium"] > 750-1:
				UserStores.save_item("obamium",750*-1)
				UserStores.save_card(dateSelected.id)
				
		if dateSelected.get_category("rarity") == "rare":
			if UserStores._get_items()["obamium"] > 1750-1:
				UserStores.save_item("obamium",1750*-1)
				UserStores.save_card(dateSelected.id)
				
		if dateSelected.get_category("rarity") == "ultra_rare":
			if UserStores._get_items()["obamium"] > 4000-1:
				UserStores.save_item("obamium",4000*-1)
				UserStores.save_card(dateSelected.id)
		
		$ObamiumNumber.text = str(UserStores._get_items()["obamium"])
		
		
	if buttonState == "Ouvrire":
		if UserStores._get_items()["Funky Pack"] == 0 and UserStores._get_items()["Funky Pack 1.1"] == 0 and UserStores._get_items()["Funky Pack 1.1.1"] == 0:
			return
	if grid.get_child(selected) != null:
		if grid.get_child(selected).nom == "Funky Pack":
			if UserStores._get_items()["Funky Pack"] > 0:
				grid.get_child(0).queue_free()
				UserStores.save_item("Funky Pack",-1)
				var opening = load("res://screens/opening/opening.tscn").instance()
				add_child(opening)
				_on_FunkyPackButton_pressed()
				$AudioStreamPlayer.stream_paused = true
				$MusicOpening.play()
		elif grid.get_child(selected).nom == "Funky Pack 1.1":
			if UserStores._get_items()["Funky Pack 1.1"] > 0:
				grid.get_child(0).queue_free()
				UserStores.save_item("Funky Pack 1.1",-1)
				var opening = load("res://screens/opening/opening.tscn").instance()
				opening.nom = "Funky Pack 1.1"
				add_child(opening)
				_on_FunkyPackButton_pressed()
				$AudioStreamPlayer.stream_paused = true
				$MusicOpening.play()
		elif grid.get_child(selected).nom == "Funky Pack 1.1.1":
			if UserStores._get_items()["Funky Pack 1.1.1"] > 0:
				grid.get_child(0).queue_free()
				UserStores.save_item("Funky Pack 1.1.1",-1)
				var opening = load("res://screens/opening/opening.tscn").instance()
				opening.nom = "Funky Pack 1.1.1"
				add_child(opening)
				_on_FunkyPackButton_pressed()
				$AudioStreamPlayer.stream_paused = true
				$MusicOpening.play()
		elif grid.get_child(selected).type == "Orbe" or grid.get_child(selected).type == "Arène" or grid.get_child(selected).type == "Skin d'orbe":
			for i in grid.get_children():
				i.unvalid()
			grid.get_child(selected).valid()


func _on_BackBtn_pressed():
	$click.play()
	yield($click, "finished")
	Global.music_timeCasier = $AudioStreamPlayer.get_playback_position()
	emit_signal("next_screen", "menu")


func _on_OrbeButton_pressed():
	$Button.texture_normal = load("res://screens/casier/button/SelectBase.png")
	$Button.texture_hover = load("res://screens/casier/button/SelectHover.png")
	$Button.texture_pressed = load("res://screens/casier/button/SelectClicked.png")
	
	$EmoteButton.texture_normal = emoteOff
	$ColorRect3.texture = orbeBackground
	$CollectionButton.texture_normal = collectionOff
	$ArenaButton.texture_normal = arenaOff
	$SkinOrbeButton.texture_normal = skinOff
	$OrbeButton.texture_normal = orbeOn
	$FunkyPackButton.texture_normal = funkyOff
	$BuilderLayout.visible = false
	$RareButton.visible = false
	$RareLabel.visible = false
	buttonState = "Sélectionner"
	$Label.text = ""
	grid.columns = 4
#	grid.add_constant_override("hseparation", 166)
	selected = -1
	for i in grid.get_children():
		i.queue_free()
	var indicator = 0
	for i in UserStores._get_items()["orbe"]:
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = indicator
		pack.name = str(indicator)
		indicator += 1
		pack.setUp(i)
		grid.add_child(pack)
	yield(get_tree().create_timer(0.1), "timeout")
	new_select(0)

func new_select(number):
	print("New select"+str(number))
	selected = number
	updateInput()

func _on_FunkyPackButton_pressed():
	$Button.texture_normal = load("res://screens/casier/button/OuvrirBase.png")
	$Button.texture_hover = load("res://screens/casier/button/OuvrirHover.png")
	$Button.texture_pressed = load("res://screens/casier/button/OuvrirClicked.png")
	
	$Title.text = ""
	
	$EmoteButton.texture_normal = emoteOff
	$ColorRect3.texture = packBackground
	$CollectionButton.texture_normal = collectionOff
	$ArenaButton.texture_normal = arenaOff
	$SkinOrbeButton.texture_normal = skinOff
	$OrbeButton.texture_normal = orbeOff
	$FunkyPackButton.texture_normal = funkyOn
	$BuilderLayout.visible = false
	$RareButton.visible = false
	$RareLabel.visible = false
	buttonState = "Ouvrire"
	$Label.text = ""
	grid.columns = 4
#	grid.add_constant_override("hseparation", 166)
	selected = -1
	for i in grid.get_children():
		i.queue_free()
	var number = 0
	
	for i in range(0,UserStores._get_items()["Funky Pack"]):
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = i
		pack.name = str(i)
		pack.setUp("Funky Pack")
		grid.add_child(pack)
		number += 1
		
	for i in range(0,UserStores._get_items()["Funky Pack 1.1"]):
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = i+number
		pack.name = str(i+number)
		pack.setUp("Funky Pack 1.1")
		grid.add_child(pack)
		
	for i in range(0,UserStores._get_items()["Funky Pack 1.1.1"]):
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = i+number
		pack.name = str(i+number)
		pack.setUp("Funky Pack 1.1.1")
		grid.add_child(pack)
	yield(get_tree().create_timer(0.1), "timeout")
	new_select(0)


func _on_ArenaButton_pressed():
	$Button.texture_normal = load("res://screens/casier/button/SelectBase.png")
	$Button.texture_hover = load("res://screens/casier/button/SelectHover.png")
	$Button.texture_pressed = load("res://screens/casier/button/SelectClicked.png")
	
	$EmoteButton.texture_normal = emoteOff
	$CollectionButton.texture_normal = collectionOff
	$ArenaButton.texture_normal = arenaOn
	$SkinOrbeButton.texture_normal = skinOff
	$FunkyPackButton.texture_normal = funkyOff
	$OrbeButton.texture_normal = orbeOff
	$ColorRect3.texture = arenaBackground
	$BuilderLayout.visible = false
#	$RareButton.visible = true
#	$RareLabel.visible = true
	if Global.couleurVives == false:
		$RareButton.texture_normal = boxOff
	else:
		$RareButton.texture_normal = boxOn
	buttonState = "Sélectionner"
	$Label.text = ""
	grid.columns = 2
#	grid.add_constant_override("hseparation", 300)
	selected = -1
	for i in grid.get_children():
		i.queue_free()
	var indicator = 0
	print("arenes :")
	for i in UserStores._get_items()["arena"]:
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = indicator
		pack.name = str(indicator)
		indicator += 1
		pack.setUp(i)
		grid.add_child(pack)
		print(i)
		print(str(indicator))
		print()

	if UserStores._get_items()["arena"].size() == 7:
		for i in range(0,2):
			var pack = load("res://screens/casier/FunkyPack.tscn").instance()
			pack.setUp("blank")
			grid.add_child(pack)
	yield(get_tree().create_timer(0.1), "timeout")
	new_select(0)

func _on_RareButton_pressed():
	$click.play()
	if Global.couleurVives == false:
		$RareButton.texture_normal = boxOn
		Global.couleurVives = true
	else:
		$RareButton.texture_normal = boxOff
		Global.couleurVives = false


func _on_SkinOrbeButton_pressed():
	$Button.texture_normal = load("res://screens/casier/button/SelectBase.png")
	$Button.texture_hover = load("res://screens/casier/button/SelectHover.png")
	$Button.texture_pressed = load("res://screens/casier/button/SelectClicked.png")
	
	$EmoteButton.texture_normal = emoteOff
	$ColorRect3.texture = skinBackground
	$CollectionButton.texture_normal = collectionOff
	$ArenaButton.texture_normal = arenaOff
	$SkinOrbeButton.texture_normal = skinOn
	$FunkyPackButton.texture_normal = funkyOff
	$OrbeButton.texture_normal = orbeOff
	$BuilderLayout.visible = false
	$RareButton.visible = false
	$RareLabel.visible = false
	buttonState = "Sélectionner"
	$Label.text = ""
	grid.columns = 4
#	grid.add_constant_override("hseparation", 166)
	selected = -1
	for i in grid.get_children():
		i.queue_free()
	var indicator = 0
	print("skin d'orbes :")
	for i in UserStores._get_items()["orbeSkin"]:
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = indicator
		pack.name = str(indicator)
		indicator += 1
		pack.setUp(i)
		grid.add_child(pack)
		print(i)
		print(str(indicator))
		print()
	yield(get_tree().create_timer(0.1), "timeout")
	new_select(0)

onready var container = $BuilderLayout/LibraryBg/LibraryScroll/LibraryContainer

func _on_CollectionButton_pressed():
	$ColorRect3.texture = collectionBackground
	$CollectionButton.texture_normal = collectionOn
	$EmoteButton.texture_normal = emoteOff
	$ArenaButton.texture_normal = arenaOff
	$SkinOrbeButton.texture_normal = skinOff
	$BuilderLayout.visible = true
	$FunkyPackButton.texture_normal = funkyOff
	
	$Button.texture_normal = load("res://screens/magasin/AcheterBase.png")
	$Button.texture_hover = load("res://screens/magasin/AcheterHover.png")
	$Button.texture_pressed = load("res://screens/magasin/AcheterPress.png")
	$Button.texture_disabled = load("res://screens/magasin/AcheterDisabled.png")
	
	$OrbeButton.texture_normal = orbeOff
	
	$RareButton.visible = false
	$RareLabel.visible = false
	buttonState = "Acheter"
	$Label.text = ""
	grid.columns = 4
#	grid.add_constant_override("hseparation", 166)
	selected = -1
	for i in grid.get_children():
		i.queue_free()
	var indicator = 0

var dateSelected

const cards_descriptions = {
	"1 - Bernadette": "shurkan lak allah ealaa manhia",
	"2 - TeXXit": "On raconte qu'il a rien foutu durant le développement du jeu",
	"3 - Kirbo": "Voici les coordonnées pour un skin d'orbe exclusif : 35.861135, 51.026661",
	"4 - Funky Kong": "Le seul et unique roi du monde",
	"5 - Dodo": "Bonne nuit",
	"STOP": "Arrêtez tout de suite de vous amuser",
	"6 - Mapendoboy": "Paix à son âme",
	"7 - Cyprien": "Après avoir fait le buzz sur la toile avec sa vidéo : 'LES RÉUNIONNAIS', Cyprien a rejoins le casting de FCA pour pouvoir continuer de faire le buzz dans la meta",
	"8 - Bananakat": "Le bananakat inspire la terreur depuis des génération. Certains se demandent si il sera nerf un jour.",
	"9 - Arab": "Il est juif",
	"10 - Maes Yves Oscar II": "Il est tellement malin qu'il a résolu l'équation 2x2",
	"11 - Armand le balayeur de daronnes": "Laissez pas trainer votre mère au sol sinon il va la balayer",
	"12 - Marselo": "Si si soy un poco español",
	"Slugterra Air Elemental Ghoul": "La merde la plus drole du monde",
	"Gilet Jaune": " Macron Protection!!",
	"13 - Kuikui Caillou": "Salut c'est Dekeskui",
	"14 - Kuikui Caillou Obèse": "Il est tellement gros qu'il y a un décalage horaire entre ses deux fesses",
	"15 - Kuikui Yéti": "La Switch aurait vraiment besoin d'être asser puissante...",
	"16 - Dekeskui Cowboy": "Il dégaine plus vite que son ombre mais moins vite que Lucky Luke quand même",
	"17 - Kuikui Vert": "Le Cetelem, la pastèque, le buisson, le grand le tout puissant et le plus connu de tous",
	"18 - Kuikui cochon": "Simplement la meilleure carte du jeu",
	"19 - Kuikui china": "Hāi zhè shì dé kè sī kuí",
	"20 - Sparkle": "Elle connaît votre passé, votre présent et votre futur, dans votre futur vous n'avez toujours pas de petite amie",
	"21 - Xi Jinping": "Gloire au tout puissant (pitié n'interdisez pas FCA dans votre pays monsieur Jinping)",
	"22 - Truite": "Le fishe",
	"23 - Daurade": "Les crimes qu'elle a commis sont facilement comparables à ceux de Chob",
	"24 - Espadon": "mdrrr il a trop l'air d'un con avec son pif tout pointu la",
	"nouvelle intro": "elle est classe ma nouvelle intro hein? hein???",
	"25 - Carpe Lame": "En gros elle meurt et ta des muscles qui poussent",
	"26 - Requin Lutin": "par pitié que quelqu'un le bute serieux",
	"27 - Bar": "Sa passion pour le sang et le meurtre l'a ammenée à participer à Funky Cards Arena",
	"28 - Vivaneau": "5 tués, 0 retrouvés",
	"29 - tropical_fish": "Il est trop chelou ce gars j'ai juré",
	"30 - Poisson Globe": "Gloire à Allah et à Mohammet",
	"31 - Requin Cerbère": "Trois fois plus de fun !",
	"32 - Juan": "Top 10 des évènements les plus tragiques du monde",
	"33 - Dora": "Aide-moi à lancer le molotov à la fenêtre de Babouche",
	"34 - Chippeur": "Le fréro tu lui dis de pas voler il arrête il est trop débile",
	"35 - Bouliste": "BOOOULIIIISTE",
	"OsJuan": "J'ai la larme à l'oeil là",
	"!peche": "Un objet du passé qui permet de se procurer des énormes requins dangereux et des poissons de 8cm",
	"Coffre au Trésor": "Y'a quoi dedans? bah jsp mdrrr",
	"36 - Garfield": "Les négateurs de Garfield quand leur lasagne a miraculeusement disparue: ça a dû être le vent",
	"37 - Lego Batman": "Le meilleur super-héros du monde mais en plus il est en lego",
	"38 - Poulet": "On dirait pas comme ça mais il est responsable d'un crime très très grave",
	"39 - Megamind": "LA PRÉSENTATION",
	"40 - Cludine": "Longtemps redoutée mais maintenant ça va",
	"41 - Zig": "Pour qu'il rejoigne FCA on a dû lui faire croire que Marina y était aussi, il a vu flou quand il s'est retrouvé en face de Sharko",
	"42 - Sharko": "Lui on lui a jamais demandé de venir dans FCA mais si on refusait on se ferait casser la gueule",
	"43 - Naruto": "J'adore One Piece",
	"44 - Kratos": "Y'a pas une seule carte qui est plus serious buisness que lui",
	"45 - Ryu": "Tu fais quoi si il parle à ta copine??",
	"46 - Marshmello": "Il réunit des marshmilliards de spectateurs à tous ses concerts !",
	"47 - Master Chief": "En fait personne connaît Halo donc on sait pas vraiment quoi mettre en description",
	"48 - Le Mandalorien": "le frero il est dans star wars et il a meme pas la force genre trop la honte",
	"49 - B.R.U.T.E.": "la gran ejaculation momenta",
	"50 - Neymar": "Il fait très mal ses passes",
	"51 - Boshi": "Non sérieux il est vraiment trop cool",
	"52 - Slippy Toad": "Crapaud qui dort",
	"53 - Meta Knight": "C'est la musique du trailer !",
	"54 - Korbo": "Pour sortire de la masse, il pris la décision de prendre de la masse, et mtn il a de gros bibi",
	"55 - Kiibo": "Pour sortire du nombre, il pris la décision d'apprendre a compter, maintenant il est expert en économie",
	"56 - Kirb": "Pour sortire de l'ordinaire, il pris la décision de manger 5 fruits et légume par jour, et d'arrêter la drogue. ça a pas fonctionner, mais au moins il est en bonne santé",
	"57 - Sans": "C'est le squelette rigolo !! c'est lui regardez !!",
	"58 - Harmony55": "Il préfèrera mourir que de payer ses impôts",
	"59 - AO": "JoJo et Pokémon sont les seules choses qui le matiennent en vie",
	"60 - Zeko'Chu": "Le plus grand fan de Sonic du monde",
	"61 - BleachFox": "Average renard enjoyer",
	"62 - Chob": "Connu pour ses crimes de guerres, traffic de drogue et d'organes, meurtres et affaires de mafia qu'il camoufle en \"parties de golf\"",
	"63 - Herokin": "Certains sont morts de vieillesse en lisant son passif",
	"64 - Fredender": "Ça fait longtemps que sa bite est coincée en prison...",
	"65 - Future Rosalina": "Elle est super classe dommage que je sois misogyne",
	"66 - Future Geno": "Alors comme ça on est pas dans smash??? trop la honte le mec",
	"67 - Speedrunner Mario": "Yahoo",
	"68 - Nouri Al-Maliki": "Sexi",
	"69 - Maliki": "Le président de l'Iran\n\n\n\n\n\n\nNote du développeur : Al-Maliki n'était pas président de l'Iran, mais ancien premier ministre de l'Irak :nerd:",
	"70 - Ours Polaire": "Si il veut il t'arrache le crâne",
	"71 - Eddy-Malou": "Imposer la force vers le vallium",
	"72 - Arthuro": "Comment ça il est pas frais mon poisson???",
	"73 - Patrik Kvikant": "Un simple travailleur qui a rien demandé mais il est dans le jeu\n\n\n\n\nNote du développeur : enft Patrik Kvikant est associé directeur du bureau d'Helsinki d'Odgers Berndtson, où il se spécialise dans les secteurs de l'industrie et de la technologie. Il possède une vaste expérience dans le conseil en leadership et la recherche de cadres, ayant réalisé plus de deux cents missions de haut niveau. Avant de rejoindre Odgers Berndtson, il était associé au bureau d'Helsinki de Heidrick Struggles. Ayant rejoint l'industrie de la recherche en 1998, il a pu combiner son grand intérêt pour le comportement organisationnel avec sa connaissance du secteur finlandais de la haute technologie. Patrik a terminé ses études en obtenant un doctorat, après quoi il a cofondé une entreprise de solutions de diffusion numérique :nerd:",
	"74 - Ariana Grande": "Quand on y pense FCA c'est tellement un crossover de dingue genre",
	"75 - Winnie l'ourson": "Il aime beaucoup le miel et faire régner l'ordre en Chine",
	"Pizza Time": "Ça ravigore immédiatement n'importe qui une pizza",
	"Coffre": "Pas d'armes à feu ou autres armes blanches là-dedans, seulement des cartes hautement plus dangereuses",
	"Coffre Cosmique": "Pareil que le coffre sauf que là c'est stylé",
	"Passe de Combat": "Je viens de me prouter dans mon cul",
	"Météorite de Fortnite": "#BringBackTiltedTowers...",
	"Poyo Pals": "Ils ont l'air si heureux :)",
	"Cucui Ganon": "Suavemente bésame que quiero sentir tus labios besándome otra vez suavemente",
	"FISC": "L'entité la plus malfaisante qu'il soit",
	"Hérisson rouge": "Référence directe à Zektor",
	"Eau de Javel": "Avec un peu de grenadine ça passe tout seul !",
	"Retraçage d'IP": "Fun Fact: Cette carte permet réellement à l'utilisateur de connaître ton ip",
	"Attaque DDOS": "Étonemment ce sort fait beaucoup crash je me demande pourquoi",
	"Prison": "Un endroit pour les criminels, malfrats, vilains, énergumènes et ceux qui aiment pas Cars 2",
	"Vaccin": "On est littéralement en 1984",
	"Jaxi": "Peut vous emmener n'importe où au pays des sables !",
	"77 - Papa Cerdito": "Très gentil mais très gros.",
	"78 - Homero Simpson": "Il a trouvé une technique pour être bourré même en jeu",
	"79 - Bebe George": "DINOSAURE",
	"80 - Marge Simpson": "mdr la coupe de con",
	"81 - Peppa Pig": "Mmmmhhh jambon miam",
	"82 - Lisa Simpson": "Retourne à l'école toi",
	"83 - Mama Cerdita": "Insérer une blague sur ta mère (c'est vraiment plus ce que c'était les descriptions fca)",
	"84 - Dracaufeu": "Nous avons décidé de rendre commun un des Pokémon les plus appréciés du monde",
	"85 - Brouhabam": "Baisse le son stp",
	"86 - Krabby": "C'est genre juste un crabe mais dans FCA, et dans Pokémon aussi",
	"87 - Gardevoir": "Cette description est bloquée dans 50+ pays.",
	"88 - Raichu": "C'est comme Pikachu mais genre en plus gros et plus orange",
	"89 - Félinferno": "Ouais le perso de smash bros là",
	"90 - Voltorbe": "C'est pour les trucs comme ça qu'on vérifie bien les sacs avant d'entrer à l'aéroport",
	"91 - Mewtwo": "C'est comme Mew mais deux fois",
	"92 - Moumouton": "Je balance c'est Kirbo qui voulait absolument qu'il soit dans le jeu",
	"93 - Munja": "Deo Toons serait fier de nous",
	"94 - Rattata": "\"Ok vous avez trouvé quoi comme idée pour la prochaine vague?\" \"un rat\"",
	"95 - Tartard": "Ah oui comme la sauce",
	"96 - Chinchidou": "Trop chou votre animal, sortez de chez moi maintenant",
	"97 - Tyranocif": "Tout ça pour être B Tier",
	"98 - Amphinobi": "On a retrouvé l'assassin de Charlie Kirk",
	"99 - Fulguris": "J'ai un kink pour le tonnerre mais personne le saura personne joue cette carte",
	"CT 92 - Distorsion": "Allez tiens je te distords la gueule",
	"Pokéball": "Quel est ce Pokémon? C'est... offre d'emploi !",
	"Objet Choix": "Accentue les moments de hype au détriment de l'aura",
	"101 - Monsieur Salé": "Il voudrait qu'on ajoute Pomni au jeu",
	"102 - Sonic Lefilm": "on a eu Sonic du film Sonic dans FCA avant Maison 2",
	"103 - Philippe Poutou": "Lutte ouvrière pour les droits des bananakat !",
	"104 - Roi Klonk": "Clairement le boss le PLUS mémorable de Super Mario 3D World",
	"105 - Crabe royal": "\"Ok, imaginez : un crabe, mais royal\"",
	"106 - Porygon Z": "[Erreur 404, impossible de charger le texte]",
	"Le Squelette Apparait": "BOUH !",
	"107 - Golem": "Ahi le golem d'argile qui prend la double dose",
	"108 - Ganondorf": "TeXXit a oublier de faire cette description dcp j'en profite pour faire de la pub a Subnautica c un super jeu\nah oui en sois je peut faire la description moi même aussi après j'y connais rien a zelda eee bah genre eee\nmewa lo dekeskoui maléfique ahi voila merci pour tout\n\n\n\n\n\n\ndésolée :dechire: je suis DESOLEE d'avoir ruiner cette description mais que voulez vous :dechire: il fallais publier la version et TeXXit était pas la :dechire: de toute manière c'est pas comme si quelqu'un allais sérieusement lire la description de sum 'ganon' qui lit les descriptions des funky cards de toute manière hein, on les écrits, on a fait tout un nouveau système en backend pour optimiser leur affichage ett, ça ajoute du lore, du charme ect mais bon les gens viennent sur FCA pour gagner hein c'est ça :dechire: ils veulent gagner le tournois pas vrais :dechire: le gagner et rien d'autre :dechire:",
	"109 - Le Petit Robot d'AO": "Trop cute le petit robot en lego qu'AO avait construit en 2022",
	"110 - Mipha": "Nous avons décidé d'ajouter la goat à FCA pour des raisons de pure masterclass",
	"111 - Carpe Armo": "Si vous avez besoin de résister à une attaque de bananakat, c'est LA carte qu'il vous faut",
	"112 - Rogar Casseroc": "Who is bro",
	"Bob Omb": "Faudrait être débile pour jouer cette carte... à moins que...",
	"121 - Goku": "C'est au-delà de 9000 !!!",
	"122 - Freddy Fazbear": "Har har har",
	"123 - Tour de l'Enfer": "Elle est d'enfer cet tour !",
	"Faibloball": "Trop mignon une Pokéball mais pour les bottom"
}

func _on_LibraryContainer_card_clicked(card):
	var title = card._name.text
	
	cardSelected = title
	
	$Title.text = card._name.text

	$Label.text = ""
	
	$Label.text += "Rareté : "
	$Prix.visible = true
	$Button.disabled = false
	if card.don.get_category("rarity") == "ultra_rare":
		$Label.text += "très rare"
		$Prix/Prix.text = "4000"
	else:
		$Label.text += card.don.get_category("rarity")

		if card.don.get_category("rarity") == "commun":
			$Prix/Prix.text = "300"
				
		if card.don.get_category("rarity") == "atypique":
			$Prix/Prix.text = "750"
				
		if card.don.get_category("rarity") == "rare":
			$Prix/Prix.text = "1750"
			
		if card.don.get_category("rarity") == "divin":
			$Prix.visible = false
			$Button.disabled = true

	dateSelected = card.don
	print(dateSelected.id)
	if UserStores._get_cards().has(card.don.id):
		$Label.text += "\nQuantité : "+str(UserStores._get_cards()[card.don.id])
	else:
		return
		
	$Label.text += "\n\n"
	$Label.text += cards_descriptions.get(title, "")


	
	


func _on_EmoteButton_pressed():
	if not UserStores._get_items().has("emote"):
		return
	$Button.texture_normal = load("res://screens/magasin/EcouterBase.png")
	$Button.texture_hover = load("res://screens/magasin/EcouterHover.png")
	$Button.texture_pressed = load("res://screens/magasin/EcouterPress.png")
	
	
	$EmoteButton.texture_normal = emoteOn
	$ColorRect3.texture = load("res://screens/casier/backgroundEmote.png")
	$CollectionButton.texture_normal = collectionOff
	$ArenaButton.texture_normal = arenaOff
	$SkinOrbeButton.texture_normal = skinOff
	$FunkyPackButton.texture_normal = funkyOff
	$OrbeButton.texture_normal = orbeOff
	$BuilderLayout.visible = false
	$RareButton.visible = false
	$RareLabel.visible = false
	buttonState = "Emote"
	$Label.text = ""
	grid.columns = 4
#	grid.add_constant_override("hseparation", 166)
	selected = -1
	for i in grid.get_children():
		i.queue_free()
	var indicator = 0

	for i in UserStores._get_items()["emote"]:
		var pack = load("res://screens/casier/FunkyPack.tscn").instance()
		pack.number = indicator
		pack.name = str(indicator)
		indicator += 1
		pack.setUp(i)
		grid.add_child(pack)
	yield(get_tree().create_timer(0.1), "timeout")
	new_select(0)


func _on_button_pressed(extra_arg_0):
	if extra_arg_0 == 5 and not UserStores._get_items().has("emote"):
		return
	if extra_arg_0 == 4:
		$Control/ScrollContainer/GridContainer.columns = 2
	else:
		$Control/ScrollContainer/GridContainer.columns = 4
	if extra_arg_0 == 6:
		$Title.text = ""
		$Label.text = ""
		$Obamium.visible = true
		$ObamiumContainer.visible = true
		$ObamiumNumber.visible = true
		$Prix.visible = true
	else:
		$Button.disabled = false
		$Prix.visible = false
		$Obamium.visible = false
		$ObamiumContainer.visible = false
		$ObamiumNumber.visible = false


func _on_ObamiumContainer_pressed():
	pass


func _on_BanBtn_pressed():
	get_tree().quit()


func _on_Button_mouse_entered():
	$Button/Enlarlge.play("Enlarge")


func _on_Button_mouse_exited():
	$Button/Enlarlge.play_backwards("Enlarge")
