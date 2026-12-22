extends Control

signal next_screen(screen_name)

const BUBBLE_MAX_TEXT_WIDTH = 500   # au-delà, le texte passe à la ligne (px)
const TYPE_PUNCTUATION_PAUSE = 0.125 # pause en plus après . ! ? (la moitié après , ; :)

onready var bubble = $SpeechBubble
onready var bubble_body = $SpeechBubble/Body
onready var bubble_label = $SpeechBubble/Body/Padding/Text
onready var type_timer = $SpeechBubble/TypeTimer
onready var type_delay = type_timer.wait_time

var bubble_full_text = ""   # texte complet, déjà découpé en lignes
var bubble_typed = 0        # nombre de lettres affichées

func _ready():
	_show_message("(Il se trouve derrière l'arbre.)")

func show_bubble(text: String) -> void:
	# On découpe les lignes à l'avance : pendant l'écriture, un mot ne saute
	# donc jamais d'une ligne à l'autre, et la bulle ne fait que grandir.
	bubble_full_text = _wrap_text(text, bubble_label.get_font("font"), BUBBLE_MAX_TEXT_WIDTH)
	bubble_typed = 0
	bubble_label.autowrap = false
	bubble_label.rect_min_size.x = 0
	bubble_label.text = ""
	bubble.visible = true

	# Godot agrandit tout seul le conteneur mais ne le rétrécit jamais :
	# on lui fait recalculer sa taille pour repartir de la bulle vide.
	bubble_body.call_deferred("set_margin", MARGIN_TOP, 0.0)

	type_timer.wait_time = type_delay
	type_timer.start()

var can_speak_again = false

# Affiche la lettre suivante : le Label s'allonge, et la bulle grandit avec lui.
func _on_TypeTimer_timeout() -> void:
	bubble_typed += 1
	bubble_label.text = bubble_full_text.left(bubble_typed)
	if bubble_typed >= bubble_full_text.length():
		type_timer.stop()
		can_speak_again = true
		return
	var c = bubble_full_text[bubble_typed - 1]
	var pause = 0.0
	if c in [".", "!", "?"]:
		pause = TYPE_PUNCTUATION_PAUSE
	elif c in [",", ";", ":"]:
		pause = TYPE_PUNCTUATION_PAUSE * 0.5
	type_timer.wait_time = type_delay + pause


# Affiche tout le texte d'un coup (ex : si le joueur clique pendant l'écriture).
func skip_typing() -> void:
	if type_timer.is_stopped():
		return
	bubble_typed = bubble_full_text.length() - 1
	_on_TypeTimer_timeout()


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

func _show_message(text: String) -> void:
	show_bubble(text)

var dialogues = ["(Hey bien, il y a un kong ici.)", "(Il t'offre quelque chose.)", "(Tu reçois un Oeuf.)", "(Eh bien, il n'y a pas un Kong ici.)"]
var dialogue_nombre = 0

func _on_arbre_pressed():
	if dialogue_nombre == 3:
		UserStores.save_object("emote","oeuf")
	if dialogue_nombre == 4:
		return
	if can_speak_again:
		can_speak_again = false
		_show_message(dialogues[dialogue_nombre])
		dialogue_nombre += 1
	


func _on_Quitter_pressed():
	emit_signal("next_screen", "menu")
