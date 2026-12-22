extends Control

signal next_screen(screen_name)

const SECONDS_PER_DAY = 86400
const SECONDS_PER_HOUR = 3600
const horraire_cadeau = 18

const CADEAUX = {
	1: {"label": "624 obamiums !", "type": "item", "key": "obamium", "value": 624, "icon": "res://screens/casier/obamium/frame_11_delay-0.03s.png"},
	2: {"label": "Emote Jingle Bell !", "type": "object", "key": "emote", "value": "Jingle Bell", "icon": "res://screens/board/Emote/emote/emote_jinglebell.png"},
	3: {"label": "Arene neige !", "type": "object", "key": "arena", "value": "Neige", "icon": "res://screens/casier/icon/arena/arene_neige.png"},
	4: {"label": "Orbe flocon !", "type": "object", "key": "orbe", "value": "Flocon", "icon": "res://screens/board/orbe_flocon.png"},
	5: {"label": "Orbe ICE-E !", "type": "object", "key": "orbe", "value": "ICE-E", "icon": "res://screens/board/orbe_icee.png"},
	6: {"label": "Skin d'orbe bois !", "type": "object", "key": "orbeSkin", "value": "Bois", "icon": "res://screens/casier/icon/skin/skin_bois.png"},
	7: {"label": "2 Funky Packs !", "type": "item", "key": "Funky Pack", "value": 2, "icon": "res://screens/magasin/FunkyPackIcon.png"},
	8: {"label": "1225 obamiums !", "type": "item", "key": "obamium", "value": 1225, "icon": "res://screens/casier/obamium/frame_11_delay-0.03s.png"},
	9: {"label": "Skin d'orbe bonnet !", "type": "object", "key": "orbeSkin", "value": "Bonnet de noel", "icon": "res://screens/casier/icon/skin/skin_bonet.png"},
	10: {"label": "Emote Ho Ho Ho !", "type": "object", "key": "emote", "value": "Ho Ho Ho", "icon": "res://screens/board/Emote/emote/emote_hohoho.png"},
	11: {"label": "Orbe sapin !", "type": "object", "key": "orbe", "value": "Sapin", "icon": "res://screens/board/orbe_sapin.png"},
	12: {"label": "Arene\nfeu de camp animé !", "type": "object", "key": "arena", "value": "Feu de camp", "icon": "res://screens/casier/icon/arena/arene_feudecamp.png"},
}

export var test_day = 0
export var test_reset = false

var day_index = 0
var time_ready = false
var start_unix = 0
var server_unix_at_sync = 0
var kralsei = 0
var last_hours_shown = -1
var pause_point = 0.125
var bubble_full_text = "" 
var bubble_typed = 0

var rng := RandomNumberGenerator.new()

const file = "res://screens/magasin/calendrier/FunkyWinter2026/sounds/"
var effect_sounds = [
	{"son": file + "snow_steps.wav",                         "poids": 1.0, "volume": 0.0},
	{"son": file + "QuiFrappeALaPorte.wav",                  "poids": 1.0, "volume": 0.0},
	{"son": file + "DoorOpening.wav",                        "poids": 1.0, "volume": 0.0},
	{"son": file + "animal1.wav",                            "poids": 1.0, "volume": 8.0},
	{"son": file + "animal2.wav",                            "poids": 1.0, "volume": 8.0},
	{"son": file + "animal3.wav",                            "poids": 1.0, "volume": 8.0},
	{"son": file + "animal4.wav",                            "poids": 1.0, "volume": 5.0},
	{"son": file + "Ringworld Muffled Indoor Ambience.wav",  "poids": 0.2, "volume": -5.0},
	{"son": file + "creepyspeech1.wav",                      "poids": 0.1, "volume": -10.0},
	{"son": file + "creepyspeech2.wav",                      "poids": 0.1, "volume": -10.0},
	{"son": file + "creepyspeech3.wav",                      "poids": 0.1, "volume": -10.0},
	{"son": file + "creepyspeech4.wav",                      "poids": 0.1, "volume": -10.0},
]

onready var audio_player = $SoundEffect
onready var timer = $EffectTimer
onready var bubble = $SpeechBubble
onready var bubble_body = $SpeechBubble/Body
onready var bubble_label = $SpeechBubble/Body/Padding/Text
onready var type_timer = $SpeechBubble/TypeTimer
onready var type_delay = type_timer.wait_time
onready var cadeaux = [$Cadeau1, $Cadeau2, $Cadeau3, $Cadeau4, $Cadeau5, $Cadeau6, $Cadeau7, $Cadeau8, $Cadeau9, $Cadeau10, $Cadeau11, $Cadeau12]

var base_volume = 0.0

func _ready():
	rng.randomize()
	base_volume = audio_player.volume_db
	bubble.visible = false
	
	var timeDict = OS.get_time();
	var hour = timeDict.hour;
	
	if hour == Global.thatTime or hour == 3:
		$Quitter.modulate = Color(0.27, 0.27, 0.4)
		$Background.texture = load("res://screens/magasin/calendrier/FunkyWinter2026/background_minuit.png")
		$prochainCadeau.visible = false
		$Musique.stream = load("res://audio/ChaletMinuit.ogg")
		randomize()
		
		for cadeau in cadeaux:
			cadeau.visible = false
		$FunkyKongHitBox.visible = false
		
		timer.one_shot = true
		start_random_timer()
	else:
		#show_message("Le jour de Noël que m'auras-tu donné, m'amie ? Une seule perdrix. Le deuxième ajet que m'auras-tu donné m'amie ? Deux tourtereaux et une seule perdrix. Le troisième ajet que m'auras-tu donné, m'amie ? Trois beaux rameaux, deux tourtereaux et une seule perdrix. Le quatrième ajet que m'auras-tu donné, m'amie ? Quatre canards volants, trois beaux rameaux, deux tourtereaux et une seule perdrix.")
		show_next_playlist_message()
		$HoHoHo.play()
	
		var bitmap = BitMap.new()
		var texture = load("res://screens/magasin/calendrier/FunkyWinter2026/button/clickmap.png")
		var image = texture.get_data()
		

		bitmap.create_from_image_alpha(image, 0.1)
		$FunkyHolding/ouvrir.texture_click_mask = bitmap
		
		for cadeau in cadeaux:
			bitmap = BitMap.new()
			image = cadeau.texture_normal.get_data()
			bitmap.create_from_image_alpha(image, 0.1)
			cadeau.texture_click_mask = bitmap
		
		#bitmap = BitMap.new()
		#image = cadeau.texture_normal.get_data()
		#bitmap.create_from_image_alpha(image, 0.1)
		#cadeau.texture_click_mask = bitmap
	$Musique.play()
	
	
	set_process(false)

	if not UserStores._get_items().has("dayClaimed"):
		UserStores.save_item("dayClaimed", 0)

	start_unix = OS.get_unix_time_from_datetime({"year": 2026, "month": 12, "day": 13, "hour": horraire_cadeau, "minute": 0, "second": 0})

	$TextureButton.visible = false
	$prochainCadeau.visible = false
	
	$Loading.visible = false
	
	if hour == Global.thatTime or hour == 3:
		return
	
	
	if test_reset:
		UserStores.remove_item(save_key("noel2026_ouverts"))
		UserStores.remove_item(save_key("noel2026_cadeaux"))
	hideopened_gifts()
	
	# test de cadeaux
	if test_day > 0:
		on_time_synced(start_unix + (test_day - 1) * SECONDS_PER_DAY + 18 * SECONDS_PER_HOUR)
		return

	if not $HTTPRequest.is_connected("request_completed", self, "_on_HTTPRequest_request_completed"):
		$HTTPRequest.connect("request_completed", self, "_on_HTTPRequest_request_completed")
	$HTTPRequest.request("https://time.now/developer/api/timezone/Europe/Andorra")



func save_key(key: String) -> String:
	return "test_" + key if test_day > 0 else key


func saved_list(key: String) -> Array:
	var value = UserStores._get_items().get(save_key(key), [])
	return value if typeof(value) == TYPE_ARRAY else []


func opened_gifts() -> Array:
	return saved_list("noel2026_ouverts")


# nombre de cadeaux ouvrables
func gifts_left_today() -> int:
	if not time_ready:
		return 0
	var allowed = int(clamp(day_index, 0, 12))
	return int(max(0, allowed - opened_gifts().size()))


func why_cant_open(gift_number: int) -> String:
	if not time_ready:
		return "Chargement de la date..."
#	if kratience < 1:
#		return "Un peu de patience ! Le premier cadeau s'ouvre à " + str(horraire_cadeau) + "h"
	if gift_number == 12 and opened_gifts().size() < 12 - 1:
		return "ouvrez tous les autres cadeaux d'abord"
	if gifts_left_today() <= 0:
		return "Un peu de patience ! Le prochain cadeau s'ouvre à " + str(horraire_cadeau) + "h !"
	return ""


func hideopened_gifts() -> void:
	for n in opened_gifts():
		cadeaux[int(n) - 1].visible = false


func pick_reward(gift_number: int) -> int:
	if gift_number == 12:
		return 12
	var given = saved_list("noel2026_cadeaux")
	var available = []
	for key in CADEAUX.keys():
		if key != 12 and not given.has(key):
			available.append(key)
	return available[rng.randi_range(0, available.size() - 1)]


func refresh_gifts_counter() -> void:
	var available = gifts_left_today() > 0
	$cadeauxDisponibles.visible = available
	if available:
		$prochainCadeau.visible = false
		$cadeauxDisponibles/cadeauxLeft.text = str(gifts_left_today())
		

func _process(_delta):
	var now = _current_unix()

	var new_day = _day_for(now)
	if new_day != day_index:
		day_index = new_day
		refresh_reward()

	refresh_hours_left(now)


func _on_HTTPRequest_request_completed(result, response_code, _headers, body):
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		$Loading.text = "Erreur, vérifiez votre co \net essayez de nouveau"
		return

	var json = JSON.parse(body.get_string_from_utf8())
	if json.error != OK or typeof(json.result) != TYPE_DICTIONARY or not json.result.has("datetime"):
		$Loading.text = "Erreur, vérifiez votre co \net essayez de nouveau"
		return

	var server_unix = parse_datetime(str(json.result["datetime"]))
	if server_unix < 0:
		$Loading.text = "Erreur, vérifiez votre co \net essayez de nouveau"
		return

	on_time_synced(server_unix)


func on_time_synced(server_unix: int) -> void:
	server_unix_at_sync = server_unix
	kralsei = OS.get_ticks_msec()
	time_ready = true

	day_index = _day_for(server_unix)
	refresh_reward()
	refresh_hours_left(server_unix)
	set_process(true)


func parse_datetime(dt: String) -> int:
	if dt.length() < 19:
		return -1
	return OS.get_unix_time_from_datetime({
		"year": int(dt.substr(0, 4)),
		"month": int(dt.substr(5, 2)),
		"day": int(dt.substr(8, 2)),
		"hour": int(dt.substr(11, 2)),
		"minute": int(dt.substr(14, 2)),
		"second": int(dt.substr(17, 2)),
	})


func _current_unix() -> int:
	return server_unix_at_sync + (OS.get_ticks_msec() - kralsei) / 1000


func _day_for(unix_time: int) -> int:
	return int(floor(float(unix_time - start_unix) / SECONDS_PER_DAY)) + 1


func show_bubble(text: String) -> void:
	bubble_full_text = _wrap_text(text, bubble_label.get_font("font"), 500)
	bubble_typed = 0
	bubble_label.autowrap = false
	bubble_label.rect_min_size.x = 0
	bubble_label.text = ""
	bubble.visible = true

	bubble_body.call_deferred("set_margin", MARGIN_TOP, 0.0)

	type_timer.wait_time = type_delay
	type_timer.start()

var can_speak_again = false

# écrire
func _on_TypeTimer_timeout() -> void:
	bubble_typed += 1
	bubble_label.text = bubble_full_text.left(bubble_typed)
	if bubble_typed >= bubble_full_text.length():
		type_timer.stop()
		$SpeakAgain.start()
		return
	var c = bubble_full_text[bubble_typed - 1]
	var pause = 0.0
	if c in [".", "!", "?"]:
		pause = pause_point
	elif c in [",", ";", ":"]:
		pause = pause_point * 0.5
	type_timer.wait_time = type_delay + pause


func _wrap_text(text: String, font: Font, max_w: float) -> String:
	var lines = []
	for paragraph in text.split("\n"):
		var line = ""
		for word in paragraph.split(" ", false):
			var candidate = word if line == "" else line + " " + word
			if line != "" and font.get_string_size(candidate).x > max_w:
				lines.append(line)
				line = word
			else:
				line = candidate
		lines.append(line)
	return PoolStringArray(lines).join("\n")


func hide_bubble() -> void:
	type_timer.stop()
	bubble.visible = false

func refresh_hours_left(now: int) -> void:
	refresh_gifts_counter()
	if $cadeauxDisponibles.visible:
		return
	if day_index >= 12:
		$prochainCadeau.visible = false
		return
	
	var next_day = int(max(1, day_index + 1))
	var next_gift_unix = start_unix + (next_day - 1) * SECONDS_PER_DAY
	var seconds_left = max(0, next_gift_unix - now)
	var hours_left = int(ceil(seconds_left / float(SECONDS_PER_HOUR)))

	$prochainCadeau.visible = true
	if hours_left != last_hours_shown:
		last_hours_shown = hours_left
		$prochainCadeau/HoursLeft.text = str(hours_left)+"h"

func show_next_playlist_message() -> void:
	var msg := Global.get_next_message()
	if msg != "":
		show_message(msg)

func refresh_reward() -> void:
	$TextureButton.visible = false
	refresh_gifts_counter()


func show_message(text: String) -> void:
	$TextureButton.visible = false
	show_bubble(text)



func _on_TextureButton_pressed():
	if not CADEAUX.has(day_index) or int(UserStores._get_items().get("dayClaimed", 0)) >= day_index:
		$TextureButton.disabled = true
		return

	var reward = CADEAUX[day_index]
	if reward["type"] == "item":
		UserStores.save_item(reward["key"], reward["value"])
	elif reward["type"] == "object":
		UserStores.save_object(reward["key"], reward["value"])

	UserStores.set_item("dayClaimed", day_index)
	$TextureButton.disabled = true


func _on_ClickOutside_pressed():
	queue_free()


func _on_Quitter_pressed():
	Global.exited_chalet += 1
	if Global.exited_chalet > 2:
		var random_float = randf()
		if random_float < 0.05 and not UserStores._get_items()["emote"].has("oeuf"):
			emit_signal("next_screen", "tree")
			return
	emit_signal("next_screen", "menu")


func start_random_timer():
	var wait_time = rand_range(5.0, 15.0)
	timer.start(wait_time)

var played = 0

func _on_EffectTimer_timeout():
	play_random_sound()
#	match played:
#		0:
#			$SoundEffect.stream = load("res://screens/magasin/calendrier/FunkyWinter2026/sounds/snow_steps.wav")
#		1:
#			$SoundEffect.stream = load("res://screens/magasin/calendrier/FunkyWinter2026/sounds/animal2.wav")
#		2:
#			$SoundEffect.stream = load("res://screens/magasin/calendrier/FunkyWinter2026/sounds/QuiFrappeALaPorte.wav")
#		3:
#			$SoundEffect.stream = load("res://screens/magasin/calendrier/FunkyWinter2026/sounds/DoorOpening.wav")
#		4:
#			$SoundEffect.stream = load("res://screens/magasin/calendrier/FunkyWinter2026/sounds/animal4.wav")
#	audio_player.pitch_scale = rand_range(0.9, 1.1)
#	audio_player.play()
#	played += 1
	# Le délai suivant ne démarre qu'une fois le bruitage terminé
	if audio_player.playing:
		yield(audio_player, "finished")
	start_random_timer()
	
func play_random_sound():
	var entry = pick_sound()
	if entry == null:
		return
	#print(entry["son"])
	audio_player.stream = load(entry["son"])
	audio_player.volume_db = base_volume + float(entry.get("volume", 0.0))
	audio_player.pitch_scale = rand_range(0.9, 1.1)
	audio_player.play()

func pick_sound():
	var total = 0.0
	for entry in effect_sounds:
		total += max(float(entry.get("poids", 0.0)), 0.0)
	if total <= 0.0:
		return null
	var r = rng.randf() * total
	var last = null
	for entry in effect_sounds:
		#print(entry)
		var w = max(float(entry.get("poids", 0.0)), 0.0)
		if w <= 0.0:
			continue
		last = entry
		r -= w
		if r < 0.0:
			return entry
	#print("kidz fucked up")
	return last


func _on_FunkyKongHitBox_pressed():
	if can_speak_again:
		can_speak_again = false
		$FunkyKongHitBox.mouse_default_cursor_shape = Control.CURSOR_BUSY
		show_next_playlist_message()
		$HoHoHo.play()

var selected_gift = null

func _on_SpeakAgain_timeout():
	can_speak_again = true
	$FunkyKongHitBox.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	print("smile again")

func cadeau_pressed(cadeau):
	var gift = cadeaux[cadeau-1]
	var reason = why_cant_open(cadeau)
	$FunkyHolding/ouvrir.visible = reason == ""
	$FunkyHolding/warning.visible = reason != ""
	$FunkyHolding/warning.text = reason
	if gift.in_place:
		gift.go_back()

		$FunkyHolding/ouvrir.disabled = true
		selected_gift = null
		$FunkyHolding/AnimationPlayer.play_backwards("FadingIn")
	else:
		if selected_gift:   # un autre cadeau était déjà sorti : on le range
			selected_gift.go_back()
		else:
			$FunkyHolding/AnimationPlayer.play("FadingIn")
		gift.go_to_spot($GiftSpot)
		selected_gift = gift

		$FunkyHolding/ouvrir.disabled = false


func _on_ouvrir_mouse_entered():
	$FunkyHolding/ouvrir/AnimationPlayer.play("hover")


func _on_ouvrir_mouse_exited():
	$FunkyHolding/ouvrir/AnimationPlayer.play_backwards("hover")


func _on_ouvrir_pressed():
	var gift_number = cadeaux.find(selected_gift) + 1
	if why_cant_open(gift_number) != "":
		return
	$FunkyHolding/AnimationPlayer.play("whiteout")
	$FunkyHolding/ouvrir.disabled = true
	$SoundEffect.stream = null

	var chosen_key = pick_reward(gift_number)
	var chosen_gift = CADEAUX[chosen_key]

	# Donner le cadeau
	var opened = opened_gifts()
	opened.append(gift_number)
	UserStores.save_item_array(save_key("noel2026_ouverts"), opened)
	var given = saved_list("noel2026_cadeaux")
	given.append(chosen_key)
	UserStores.save_item_array(save_key("noel2026_cadeaux"), given)
	if chosen_gift["type"] == "item":
		UserStores.save_item(chosen_gift["key"], chosen_gift["value"])
	elif chosen_gift["type"] == "object":
		UserStores.save_object(chosen_gift["key"], chosen_gift["value"])
	refresh_hours_left(_current_unix())

	$FunkyHolding/cadeauRandom.texture = load(chosen_gift["icon"])
	$FunkyHolding/Label.text = chosen_gift["label"]
	if chosen_gift["key"] == "emote":
		$SoundEffect.stream = load("res://audio/Effect/"+chosen_gift["value"]+".wav")

func play_sound():
	$SoundEffect.play()

func hide_gift():
	selected_gift.visible = false


func _on_AnimationPlayer_animation_finished(anim_name):
	if anim_name == "whiteout":
		$FunkyHolding/AnimationPlayer.play("RESET")
		selected_gift = null
