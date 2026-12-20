extends Node

var board

var need_hurt = false

var other_id

var orbe = 30

var dataBaseCosmetics = []

var onExtra = false

var music_time = 0
var music_timeCasier = 0
var sameIP

const thatTime = 0

var cardsHad = {}

var lastScreen

var play_turn = 1 #Nombre de tour que les gens on jouer
var real_turn = 1 #Tour afficher

var couleurVives = false

var orbeSelected = "Orbe Verte"
var skinSelected = ":lovide:"
var arenaSelected = "Funky Cards Arena"

var deckSelect = null

var deconnected = false
var canPlay = false

var exited_chalet = 0

puppet var puppet_real_turn

const FUNKY_LINES = [
	"Bienvenue au Chalet Slop de Santa Funky ! Faites comme chez vous.",
	"Emmanuel Macron [emanɥɛl makʁɔ̃], né le 21 décembre 1977 à Amiens, est un haut fonctionnaire, banquier d'affaires et homme d'État français. Il est président de la République française depuis le 14 mai 2017. Sorti de l'École nationale d'administration en 2004, il devient inspecteur des finances.",
	"Les enfants, sachez que les algériennes sont des vipères.",
	"Le saviez-vous ? Il fait très froid au pôle nord.",
	"Vous me donnerez des nouvelles du père fouettard? C'est un vieil ami à moi.",
	"Le saviez-vous ? J'ai 99 ans.",
	"Vous voulez savoir en quoi je me déguise à Halloween ? Oh non je vous assure, vous voulez pas savoir...",
	"Le saviez-vous ? J'ai eu mon permis de conduire à 17 ans.",
	"Les lumières de Noël embellissent les villes.",
	"Il est cozy cet endroit, vous trouvez pas ?",
	"Le saviez-vous ? Kirbo fait souvent dans sa couche.",
	"Le saviez-vous ? Texxit fait souvent dans sa couche.",
	"Le saviez-vous ? harmony fait souvent dans sa couche.",
	"Une petite anecdote : J'étais au parc en train de nourrir les pigeons, puis un vieil homme est venu me parler pour m'avertir d'un cataclysme à venir. Je n'ai pas réfléchi, je l'ai agressé violemment, il a eu juste le temps de s'échapper. Une semaine plus tard, l'invasion de Barbecue Island par Joe Biden avait commencé.",
	"Le saviez-vous ? Funky Cards Arena est sorti le 25 juin 2022",
	"La mère Noël est mon ex-femme, oui, c'était une semaine mouvementée.",
	"Santa Funky votera fièrement Rassemblement National en 2027.",
	"La première fois que j'ai joué à FNAF, je me suis fait pipi dessus !",
	"On m'a dit qu'il se passait des choses étranges dans les parages quand il fait tard...",
	"N'abandonnez jamais vos rêves les enfants ! Sauf si c'est vraiment pas facile.",
	"Je suis contre l'avortement.",
	"Goon God n'est pas accepté dans cet établissement, un peu de respect.",
	"Israel le asta shum davar ra.",
	"Ho ho ho !",
	"Pas de panique, Santa Funky est sur le coup.",
	"N'essayez pas de !peche au pôle nord, s'il vous plaît.",
	"Personne ne sait que j'ai un stock de bananes illimité dans la cave.",
	"J'ai déjà offert du charbon à des enfants, c'est pratique.",
	"Charlie Kirk est au paradis à l'heure qu'il est.",
	"Parfois, il faut rajouter une substance dans le verre d'une dame pour conclure, j'appelle ça le philtre d'amour.",
	"Ne posez pas trop de questions.",
	"J'ai fait le Vietnam, vous savez ?",
	"Le saviez-vous ? On a eu un event Santa Funky dans FCA avant Maison 2.",
	"Le saviez-vous ? Ce fond est de l'IA slop.",
	"Il fait bon vivre ici.",
	"Mon secret ? Ne jamais me laver les dents.",
	"Mon secret ? Ne jamais prendre de douche.",
	"Les lutins du père Noël sont très désagréables, j'ai toujours préféré faire travailler les bananakat.",
	"Le saviez-vous ? Ce sont des bananakat qui emballent vos cadeaux.",
	"Un conseil pour la jeunesse : Les seuls survivants d'une fusillade sont ceux qui tiennent les armes, de quel côté serez vous ?",
	"Je fais plus peur que Kuikui Cochon.",
	"Cube Inc. devraient m'engager, mes cadeaux sont déjà cubiques.",
	"Le vent du nord arrive.",
	"Je vous ai déjà parlé de la fois où j'ai accidentellement déclenché l'invasion de Barbecue Island par les USA ?",
	"Ho ho ho ! Joyeux Noël les enfants !",
	"J'ai mal au dos.",
	"Je suis recherché dans une dizaine de pays pour divers crimes dont blanchiment d'argent et kidnapping.",
	"Au moins au pôle nord, il y a moins d'immigrés noirs et arabes, ça fait du bien.",
	"Qui êtes-vous ? Sortez de chez moi ! Ah, c'est juste vous.",
	"Manger de la neige c'est meilleur que ce qu'on peut penser.",
	"Le saviez-vous ? Un océan terrestre sépare le monde arabe de l'Afrique.",
	"La vague 26 de Funky Cards est cachée dans ma cave.",
	"J'ai pimpé mon traîneau avec de jolis motifs banane.",
	"En décembre, ne te découvre pas d'un fil.",
	"Si je 1v1 le Grinch je le mets à terre en une claque facile.",
	"Heureux de vous revoir, bonnet de Noël obligatoire.",
	"Le chalet slop de Santa Funky vous plaît ? Laissez une bonne note sur Funkyboxd !",
	"Je me rappelle d'une soirée où j'ai accidentellement tué une vingtaine de bananakat avec un cocktail Molotov, c'était la bonne époque.",
	"Je bois pour oublier.",
	"J'ai investi dans la cryptomonnaie récemment, j'espère que je vais devenir riche.",
	"Le saviez-vous ? Il peut arriver que certains cadeaux soient piégés.",
	"De l'eau froide tomba du ciel.",
	"Allez voir notre belle galerie d'arènes de Noël au magasin !",
	"Allez voir nos nouvelles orbes de Noël au magasin !",
	"C'est l'évènement Noël, allez voir nos décorations de Noël pour orbes au magasin !",
	"C'est l'évènement Noël ! Profitez, buvez un chocolat chaud et enfilez vos gants !",
	"Joyeux Noël les enfants !",
	"Les bananakat qui ne sont pas suffisamment festifs sont enfermés à double tour dans le cachot.",
	"Non, il n'y aura pas de cuck chair offerte cette année, désolé.",
	"Non, il n'y aura pas de V-Bucks offerts cette année, désolé.",
	"Les enfants pas sages recevront un châtiment tel qu'ils ne voudront plus jamais désobéir à leurs parents de toute leur vie.",
	"C'est la première fois que j'ai un event rien qu'à moi sur FCA, je suis nerveux !",
	"J'ai peur du noir.",
	"Les gens parlent de \"réchauffement climatique\" alors que perso je dois allumer ma cheminée pour chauffer le chalet.",
	"Le drame de l'existence n'est pas tant ce que l'homme perd, mais le fait qu'il n'en ait presque jamais conscience.",
	"Naruto m'a appris beaucoup de choses durant mon enfance.",
	"Le saviez-vous ? Les ours polaires méritent amplement ce qu'ils subissent.",
	"Le saviez-vous ? J'ai été commandant en chef dans l'armée de terre iranienne entre 2021 et 2022.",
	"Beaucoup ont essayé d'imiter Santa Funky mais aucun n'a réussi.",
	"Pierre qui roule n'amasse pas mousse.",
	"On n'apprend pas au vieux singe à faire la grimace.",
	"Mes boules de Noël me grattent...",
	"Le saviez-vous ? Je suis ENTJ.",
	"Le saviez-vous ? Ma carte est de rareté Divin. Oui, je sais, une seule à la fois les filles.",
	"Le saviez-vous ? La théorie du charme a été publiée un 10 janvier 2022 par Dekeskui.",
	"Le chalet entre-deux... il y a un chalet entre-deux.",
]

var first_line: String = ""
var remaining_lines: Array = []
var playlist: Array = []
var first_shown: bool = false
var initialized: bool = false

func instance_node_at_location(node: Object, parent: Object, location: Vector2):
	var node_instance = instance_node(node, parent)
	node_instance.global_position = location
	return node_instance

func instance_node(node: Object, parent: Object) -> Object:
	var node_instance = node.instance()
	parent.add_child(node_instance)
	return node_instance


func _ready() -> void:
	randomize()
	load_messages()


func load_messages() -> void:
	first_line = ""
	remaining_lines.clear()
	playlist.clear()
	first_shown = false
	initialized = false

	var lines := []
	for line in FUNKY_LINES:
		if line.strip_edges() != "":
			lines.append(line)

	if lines.empty():
		return

	first_line = lines[0]
	for i in range(1, lines.size()):
		remaining_lines.append(lines[i])

	refillplaylist()
	initialized = true


func refillplaylist() -> void:
	playlist = remaining_lines.duplicate()
	playlist.shuffle()


func get_next_message() -> String:
	if not initialized:
		load_messages()
	if not initialized:
		return ""

	if not first_shown:
		first_shown = true
		return first_line

	if remaining_lines.empty():
		return first_line

	if playlist.empty():
		refillplaylist()

	return playlist.pop_back()


func resetplaylist() -> void:
	first_shown = false
	refillplaylist()
