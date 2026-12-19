#!/usr/bin/env python3
"""lang.py -- every text of the game in English, Spanish and French -> src/lang.lua.
One entry: name, room, English, Spanish, French. Room is (font, pixels) for one line or
(font, pixels, lines) for wrapped text; a text that does not fit stops the program.
Accented letters become characters 1 to 31, in the order of ACC in gen_art.py."""
import os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ACC = re.search(r'^ACC = "(.*)"', open(ROOT + "/tools/gen_art.py").read(), re.M)[1]
FW = [[0] + [int(x) for x in l.strip(" {},\n").split(",")] for l in re.search(r"fw = \{\n(.*?)\n\}", open(ROOT + "/src/atlas.lua").read(), re.S)[1].split("\n")]
def code(s, f=0):
    if f == 3: s = "".join(c.lower() if c not in ACC and c.lower() in ACC else c for c in s)   # the big font draws small letters as capitals
    for c in s: assert c in ACC or 32 <= ord(c) < 127, "no letter %r in the fonts: %s" % (c, s)
    return [ACC.index(c) + 1 if c in ACC else ord(c) for c in s]
width = lambda f, s: sum(FW[f][c] for c in code(s, f))

BODY, BIG, CAPS = 0, 2, 3
T = [
# ---- menus
("PLAY",     (BIG,190), "PLAY", "JUGAR", "JOUER"),
("TUTORIAL", (BIG,190), "TUTORIAL", "TUTORIAL", "TUTORIEL"),
("ENDLESS",  (BIG,190), "ENDLESS", "SIN FIN", "SANS FIN"),
("DUEL",     (BIG,190), "DUEL", "DUELO", "DUEL"),
("HOWTO",    (BIG,190), "HOW TO PLAY", "CÓMO JUGAR", "COMMENT JOUER"),
("OPTIONS",  (BIG,190), "OPTIONS", "OPCIONES", "OPTIONS"),
("H_LEVELS", (CAPS,300), "LEVELS", "NIVELES", "NIVEAUX"),
("H_DUEL",   (CAPS,500), "DUEL", "DUELO", "DUEL"),
("H_OPTIONS",(CAPS,500), "OPTIONS", "OPCIONES", "OPTIONS"),
("F_PLAYBACK",   (BODY,560), "A: play      B: back", "A: jugar      B: volver", "A : jouer      B : retour"),
("F_CHANGE",     (BODY,560), "left / right: change      B: back", "izquierda / derecha: cambiar      B: volver", "gauche / droite : changer      B : retour"),
("F_DUEL",       (BODY,600), "left / right: change      A: start      B: back", "izquierda / derecha: cambiar      A: empezar      B: volver", "gauche / droite : changer      A : commencer      B : retour"),
("F_PAGES",      (BODY,600), "left / right: turn the page      B: back", "izquierda / derecha: pasar página      B: volver", "gauche / droite : tourner la page      B : retour"),
("F_START",      (BODY,420), "A: start      B: level select", "A: empezar      B: elegir nivel", "A : commencer      B : choix du niveau"),
("F_NEXTLEVEL",  (BODY,420), "A: next level      B: level select", "A: nivel siguiente      B: elegir nivel", "A : niveau suivant      B : choix du niveau"),
("F_AGAIN",      (BODY,400), "A: play again      B: leave", "A: otra vez      B: salir", "A : rejouer      B : quitter"),
("F_CONT",       (BODY,360), "A: continue", "A: continuar", "A : continuer"),
("LEVELSELECT",  (BIG,380), "LEVEL SELECT", "ELEGIR NIVEL", "CHOIX DU NIVEAU"),
("TRYAGAIN",     (BIG,380), "TRY AGAIN", "OTRA VEZ", "RÉESSAYER"),
("KEEPGOING",    (BIG,380), "CONTINUE", "CONTINUAR", "CONTINUER"),
("STARTOVER",    (BIG,380), "START OVER", "EMPEZAR DE NUEVO", "RECOMMENCER"),
("LEAVE",        (BIG,380), "LEAVE", "SALIR", "QUITTER"),
("MUSICIS",      (BIG,140), "MUSIC: ", "MÚSICA: ", "MUSIQUE : "),
("MU0",(BIG,220), "AUTOMATIC", "AUTOMÁTICA", "AUTOMATIQUE"), ("MU1",(BIG,220), "COLORS", "COLORES", "COULEURS"), ("MU2",(BIG,220), "STARS", "ESTRELLAS", "ÉTOILES"), ("MU3",(BIG,220), "GLASS", "CRISTAL", "VERRE"),
("MU4",(BIG,220), "SIX COLORS", "SEIS COLORES", "SIX COULEURS"), ("MU5",(BIG,220), "INK", "TINTA", "ENCRE"), ("MU6",(BIG,220), "TITLE", "TÍTULO", "TITRE"), ("MU7",(BIG,220), "PUZZLE", "PUZLE", "PUZZLE"),
("MU8",(BIG,220), "DUEL", "DUELO", "DUEL"), ("MU9",(BIG,220), "ENDLESS", "SIN FIN", "SANS FIN"),
("SKIPLESSON",   (BIG,380), "SKIP THIS LESSON", "SALTAR ESTA LECCIÓN", "PASSER CETTE LEÇON"),
("H_PAUSED",     (CAPS,520), "PAUSED", "PAUSA", "PAUSE"),
("H_CLEARED",    (CAPS,520), "CLEARED!", "¡SUPERADO!", "RÉUSSI !"),
("H_FULL",       (CAPS,520), "THE TANK IS FULL", "TABLERO LLENO", "LE PLATEAU EST PLEIN"),
("H_LEFT",       (CAPS,520), "SOME GEMS ARE LEFT", "QUEDAN GEMAS", "IL RESTE DES GEMMES"),
("H_OVER",       (CAPS,520), "GAME OVER", "FIN DEL JUEGO", "PARTIE TERMINÉE"),
("H_RECORD",     (CAPS,520), "NEW RECORD!", "¡NUEVO RÉCORD!", "NOUVEAU RECORD !"),
("LEVELUP",      (CAPS,420), "LEVEL UP", "SUBES DE NIVEL", "NIVEAU SUIVANT"),
("WINS",         (CAPS,170), "WINS!", "¡GANA!", "GAGNÉ !"),
("PRESSSTART",   (CAPS,420), "PRESS START", "PULSA START", "APPUIE SUR START"),
# ---- beside the tank
("NEXT",     (BODY,90), "NEXT", "SIGUIENTE", "SUIVANT"),
("POINTS",   (BODY,90), "POINTS", "PUNTOS", "POINTS"),
("BESTCHAIN",(BODY,160), "Best chain", "Mejor cadena", "Meilleure chaîne"),
("GOALS",    (BODY,130), "GOALS", "OBJETIVOS", "OBJECTIFS"),
("LEVEL",    (BODY,120), "Level ", "Nivel ", "Niveau "),
("PUZZLE",   (BODY,120), "PUZZLE ", "PUZLE ", "PUZZLE "),
("EMPTYIT",  (BODY,190,2), "Leave the tank empty.", "Deja el tablero vacío.", "Vide tout le plateau."),
("BOARD",    (BODY,90), "Board ", "Tablero ", "Plateau "),
("OF3",      (BODY,60), " of 3", " de 3", " sur 3"),
("XAGAIN",   (BODY,190), "X: start this board again", "X: repetir este tablero", "X : refaire ce plateau"),
("PAIRS",    (BODY,140), "Pairs used", "Parejas usadas", "Paires utilisées"),
("M3",       (BODY,120), "Gold: up to ", "Oro: hasta ", "Or : jusqu'à "),
("M2",       (BODY,120), "Silver: up to ", "Plata: hasta ", "Argent : jusqu'à "),
("M1",       (BODY,160), "Bronze", "Bronce", "Bronze"),
("FIRSTTRY", (BODY,192,3), "Gold medal: solve all three boards without starting again.", "Medalla de oro: resuelve los tres tableros sin repetir.", "Médaille d'or : réussis les trois plateaux sans recommencer."),
("RECORD",   (BODY,100), "Record", "Récord", "Record"),
("BURSTED",  (BODY,130), "Gems burst", "Gemas estalladas", "Gemmes éclatées"),
("GLASSDUE", (BODY,120), "glass!", "¡cristal!", "du verre !"),
("USED",     (BODY,120), " pairs", " parejas", " paires"),
("ENDLESSBEST",  (BODY,134), "ENDLESS best", "Récord de SIN FIN", "Record de SANS FIN"),
("BESTSOFAR",(BODY,200), "Best so far: ", "Tu mejor marca: ", "Ton record : "),
("PERFECT",  (BODY,380), "Every gem is gone, and at the first try!", "¡Sin una sola gema, y a la primera!", "Plus une seule gemme, et du premier coup !"),
("CLEAN",    (BODY,380), "Every gem is gone.", "No queda ni una gema.", "Il ne reste plus une gemme."),
("GOLDMEDAL",  (BODY,200), "Gold medal", "Medalla de oro", "Médaille d'or"),
("SILVERMEDAL",(BODY,200), "Silver medal", "Medalla de plata", "Médaille d'argent"),
("BRONZEMEDAL",(BODY,200), "Bronze medal", "Medalla de bronce", "Médaille de bronze"),
# ---- kinds, as goals
("K1", (BODY,112), "red", "rojas", "rouges"), ("K2", (BODY,112), "yellow", "amarillas", "jaunes"), ("K3", (BODY,112), "orange", "naranjas", "orange"),
("K4", (BODY,112), "blue", "azules", "bleues"), ("K5", (BODY,112), "purple", "moradas", "violettes"), ("K6", (BODY,112), "green", "verdes", "vertes"),
("K7", (BODY,112), "stars set off", "estrellas", "étoiles"), ("K8", (BODY,112), "glass", "cristal", "verre"), ("K9", (BODY,112), "ink cleared", "tinta borrada", "encre effacée"),
("K10",(BODY,112), "gems", "gemas", "gemmes"), ("K11",(BODY,112), "chains", "cadenas", "chaînes"), ("K12",(BODY,112), "glass colored", "cristal pintado", "verre coloré"),
("CH2",(CAPS,174), "CHAIN 2", "CADENA 2", "CHAÎNE 2"), ("CH3",(CAPS,174), "CHAIN 3", "CADENA 3", "CHAÎNE 3"), ("CH4",(CAPS,174), "CHAIN 4!", "¡CADENA 4!", "CHAÎNE 4 !"),
("CH5",(CAPS,174), "CHAIN 5!", "¡CADENA 5!", "CHAÎNE 5 !"), ("CH6",(CAPS,174), "CHAIN 6!", "¡CADENA 6!", "CHAÎNE 6 !"), ("CH7",(CAPS,174), "CHAIN 7!", "¡CADENA 7!", "CHAÎNE 7 !"),
# ---- the small reminder at the left: title, text
("TIPT1",(BODY,180), "SPLASH", "SALPICADURA", "ÉCLABOUSSURE"), ("TIPX1",(BODY,194,2), "A burst colors the gems beside it.", "Al estallar, pinta las gemas de al lado.", "En éclatant, elle colore les gemmes voisines."),
("TIPT2",(BODY,180), "MAKE A STAR", "CREA UNA ESTRELLA", "CRÉER UNE ÉTOILE"), ("TIPX2",(BODY,194,2), "Red, yellow and blue in one gem make a star.", "Rojo, amarillo y azul en una gema: estrella.", "Rouge, jaune et bleu ensemble font une étoile."),
("TIPT3",(BODY,180), "USE A STAR", "USA LA ESTRELLA", "UTILISER L'ÉTOILE"), ("TIPX3",(BODY,194,2), "A burst beside it clears its row and column.", "Si algo estalla al lado, borra su fila y columna.", "Une explosion à côté vide sa ligne et sa colonne."),
("TIPT4",(BODY,180), "GLASS", "CRISTAL", "VERRE"), ("TIPX4",(BODY,194,2), "Glass takes the color of the burst beside it.", "El cristal toma el color de lo que estalla.", "Le verre prend la couleur de l'explosion."),
("TIPT5",(BODY,180), "INK", "TINTA", "ENCRE"), ("TIPX5",(BODY,194,2), "Ink takes no color. Only a star clears it.", "La tinta no se pinta. Solo la borra una estrella.", "L'encre reste noire. Seule une étoile l'efface."),
# ---- level select
("W1",(BIG,196), "COLORS", "COLORES", "COULEURS"), ("W2",(BIG,196), "STARS", "ESTRELLAS", "ÉTOILES"), ("W3",(BIG,196), "GLASS", "CRISTAL", "VERRE"), ("W4",(BIG,196), "SIX COLORS", "SEIS COLORES", "SIX COULEURS"), ("W5",(BIG,196), "INK", "TINTA", "ENCRE"),
("LOCKED",   (BODY,600), "Locked. Clear more of the levels before it.", "Bloqueado. Supera antes más niveles anteriores.", "Verrouillé. Termine d'abord d'autres niveaux."),
]
LV = [
("Burst groups of three. You need all three basic colors.", "Estalla grupos de tres. Necesitas los tres colores básicos.", "Fais éclater des groupes de trois. Il te faut les trois couleurs de base."),
("Mix your colors: burst red beside yellow for orange, yellow beside blue for green.", "Mezcla colores: estalla rojo junto a amarillo para el naranja y amarillo junto a azul para el verde.", "Mélange : rouge à côté de jaune donne orange, jaune à côté de bleu donne vert."),
("Make chains: a burst that sets off another burst.", "Haz cadenas: un estallido que provoca otro.", "Fais des chaînes : une explosion qui en provoque une autre."),
("The stars are already there. Burst something beside them.", "Las estrellas ya están ahí. Haz estallar algo a su lado.", "Les étoiles sont déjà là. Fais éclater quelque chose à côté."),
("Puzzle: use the few pairs you get to empty the tank. Take your time, nothing falls by itself.", "Puzle: vacía el tablero con las pocas parejas que tienes. Sin prisa: nada cae solo.", "Puzzle : vide le plateau avec les quelques paires données. Prends ton temps, rien ne tombe tout seul."),
("Make your own stars: color one gem red, yellow and blue.", "Crea tus estrellas: una gema con rojo, amarillo y azul.", "Crée tes étoiles : une gemme avec du rouge, du jaune et du bleu."),
("Purple is red and blue. Green is yellow and blue.", "Morado es rojo y azul. Verde es amarillo y azul.", "Violet, c'est rouge et bleu. Vert, c'est jaune et bleu."),
("Blue is rare here. Use the blue at the bottom well.", "Aquí hay poco azul. Aprovecha bien el del fondo.", "Le bleu est rare ici. Sers-toi bien de celui du fond."),
("A big level: many gems and long chains.", "Un nivel grande: muchas gemas y muchas cadenas.", "Un grand niveau : beaucoup de gemmes et de chaînes."),
("Puzzle: leave the tank empty. Stars help.", "Puzle: deja el tablero vacío. Las estrellas ayudan.", "Puzzle : vide le plateau. Les étoiles aident."),
("Glass has no color yet. It takes the color of the first burst beside it.", "El cristal aún no tiene color. Toma el del primer estallido a su lado.", "Le verre n'a pas encore de couleur. Il prend celle de la première explosion à côté."),
("More glass drops in from the top after every eight pairs.", "Cada ocho parejas cae más cristal desde arriba.", "Du verre tombe d'en haut toutes les huit paires."),
("A lot of glass. Good for long chains.", "Mucho cristal. Ideal para hacer cadenas.", "Beaucoup de verre. Parfait pour les chaînes."),
("Stars clear glass as well.", "Las estrellas también borran el cristal.", "Les étoiles effacent aussi le verre."),
("Puzzle: leave the tank empty. Color the glass first.", "Puzle: deja el tablero vacío. Primero pinta el cristal.", "Puzzle : vide le plateau. Colore d'abord le verre."),
("From now on the mixed colors fall too.", "Desde ahora también caen los colores mezclados.", "Désormais, les couleurs mélangées tombent aussi."),
("Mostly warm colors: red, yellow and orange.", "Sobre todo colores cálidos: rojo, amarillo y naranja.", "Surtout des couleurs chaudes : rouge, jaune et orange."),
("Mostly cool colors: blue, purple and green.", "Sobre todo colores fríos: azul, morado y verde.", "Surtout des couleurs froides : bleu, violet et vert."),
("All six colors, and they fall quickly.", "Los seis colores, y caen deprisa.", "Les six couleurs, et elles tombent vite."),
("Puzzle: leave the tank empty. Look for what is missing.", "Puzle: deja el tablero vacío. Busca lo que falta.", "Puzzle : vide le plateau. Cherche ce qui manque."),
("Ink takes no color and never bursts. Only the beam of a star clears it.", "La tinta no se pinta ni estalla. Solo la borra el rayo de una estrella.", "L'encre ne se colore pas et n'éclate pas. Seul le rayon d'une étoile l'efface."),
("Ink falls with the pairs. Keep a star ready.", "La tinta cae con las parejas. Ten una estrella lista.", "L'encre tombe avec les paires. Garde une étoile prête."),
("Ink, glass and a lot of stars.", "Tinta, cristal y muchas estrellas.", "De l'encre, du verre et beaucoup d'étoiles."),
("Everything at once. Good luck!", "Todo a la vez. ¡Suerte!", "Tout à la fois. Bonne chance !"),
("Puzzle: the last three boards. Leave them empty.", "Puzle: los tres últimos tableros. Déjalos vacíos.", "Puzzle : les trois derniers plateaux. Vide-les."),
]
assert len(LV) == 25
T += [("LV%d" % (i+1), (BODY,390,2)) + x for i, x in enumerate(LV)]
# ---- the tutorial: title, text, task
LS = [
(("MOVE","MOVER","DÉPLACER"),
 ("Gems fall into the tank in pairs. Left and right move the pair. Down makes it fall faster, up drops it at once. The outlines at the bottom show where it will land.",
  "Las gemas caen al tablero por parejas. Izquierda y derecha mueven la pareja. Abajo la baja más rápido y arriba la suelta de golpe. Los contornos del fondo muestran dónde caerá.",
  "Les gemmes tombent par paires. Gauche et droite déplacent la paire. Bas la fait descendre plus vite, haut la lâche d'un coup. Les contours en bas montrent où elle va se poser."),
 ("Drop three pairs where you like.", "Suelta tres parejas donde quieras.", "Pose trois paires où tu veux.")),
(("TURN","GIRAR","TOURNER"),
 ("A and B turn the pair, one to each side. A pair can lie flat or stand upright. If a gem has nothing under it when the pair lands, it falls further by itself.",
  "A y B giran la pareja, cada botón hacia un lado. Puede caer tumbada o de pie. Si al posarse una gema no tiene nada debajo, sigue cayendo sola.",
  "A et B font tourner la paire, un bouton pour chaque sens. Elle peut tomber à plat ou debout. Une gemme sans rien en dessous continue de tomber toute seule."),
 ("Drop two pairs standing upright.", "Suelta dos parejas de pie.", "Pose deux paires debout.")),
(("BURST","ESTALLAR","FAIRE ÉCLATER"),
 ("Three or more gems of one color burst when they touch: side by side or one above the other, not corner to corner. When an outline blinks white, those gems will burst.",
  "Tres o más gemas de un color estallan si se tocan: de lado o una encima de otra, no en diagonal. Cuando un contorno parpadea en blanco, esas gemas van a estallar.",
  "Trois gemmes ou plus de la même couleur éclatent quand elles se touchent : côte à côte ou l'une sur l'autre, pas en diagonale. Un contour blanc qui clignote annonce l'explosion."),
 ("Put the red pair next to the red gems.", "Pon la pareja roja junto a las gemas rojas.", "Pose la paire rouge à côté des gemmes rouges.")),
(("MIX COLORS","MEZCLAR COLORES","MÉLANGER LES COULEURS"),
 ("A burst splashes its color over the gems beside it. Red on yellow makes orange. While you aim, a small dot shows the new color a gem will get.",
  "Al estallar, un grupo salpica su color a las gemas de al lado. Rojo sobre amarillo da naranja. Mientras apuntas, un punto muestra el nuevo color de cada gema.",
  "En éclatant, un groupe éclabousse les gemmes voisines de sa couleur. Rouge sur jaune donne orange. Pendant que tu vises, un petit point montre la future couleur."),
 ("Burst red beside the yellow gems.", "Estalla el rojo junto a las gemas amarillas.", "Fais éclater le rouge à côté des gemmes jaunes.")),
(("THREE MIXES","TRES MEZCLAS","TROIS MÉLANGES"),
 ("There are three basic colors and three mixes: red and yellow make orange, yellow and blue make green, red and blue make purple. In the levels, a color wheel shows them all.",
  "Hay tres colores básicos y tres mezclas: rojo y amarillo dan naranja, amarillo y azul dan verde, rojo y azul dan morado. En los niveles, una rueda los muestra todos.",
  "Il y a trois couleurs de base et trois mélanges : rouge et jaune donnent orange, jaune et bleu donnent vert, rouge et bleu donnent violet. Dans les niveaux, une roue les montre toutes."),
 ("Make green: burst yellow beside the blue gems.", "Haz verde: estalla amarillo junto al azul.", "Fais du vert : du jaune à côté du bleu.")),
(("CHAIN REACTION","REACCIÓN EN CADENA","RÉACTION EN CHAÎNE"),
 ("Gems that change color can burst as well. Here red turns two yellow gems orange. With the orange gem beside them that makes three, so they burst too. That is a chain, and it is worth a lot more points.",
  "Las gemas que cambian de color también pueden estallar. Aquí el rojo vuelve naranjas dos amarillas. Con la naranja de al lado ya son tres y también estallan. Eso es una cadena, y vale muchos más puntos.",
  "Les gemmes qui changent de couleur peuvent éclater aussi. Ici, le rouge rend deux jaunes orange. Avec la gemme orange voisine, cela fait trois : elles éclatent aussi. C'est une chaîne, et elle rapporte bien plus."),
 ("Set off a chain with the red pair.", "Provoca una cadena con la pareja roja.", "Lance une chaîne avec la paire rouge.")),
(("MAKE A STAR","CREAR UNA ESTRELLA","CRÉER UNE ÉTOILE"),
 ("A gem that gets all three basic colors becomes a star. Orange already holds red and yellow, so only blue is missing. Any mix with the missing color works.",
  "Una gema que recibe los tres colores básicos se vuelve estrella. El naranja ya lleva rojo y amarillo: solo falta el azul. Vale cualquier mezcla con el color que falta.",
  "Une gemme qui reçoit les trois couleurs de base devient une étoile. L'orange contient déjà du rouge et du jaune : il ne manque que le bleu. Cela marche avec chaque mélange."),
 ("Burst orange beside the blue gem.", "Estalla el naranja junto a la gema azul.", "Fais éclater l'orange à côté de la gemme bleue.")),
(("USE A STAR","USAR UNA ESTRELLA","UTILISER UNE ÉTOILE"),
 ("A star waits until something bursts beside it. Then it clears its whole row and its whole column, whatever is in them. Other stars in the way go off too.",
  "La estrella espera hasta que algo estalla a su lado. Entonces borra toda su fila y toda su columna, haya lo que haya. Otras estrellas en el camino también se disparan.",
  "L'étoile attend que quelque chose éclate à côté. Alors elle vide toute sa ligne et toute sa colonne, quoi qu'il s'y trouve. Les autres étoiles touchées se déclenchent aussi."),
 ("Burst red beside the star.", "Estalla el rojo junto a la estrella.", "Fais éclater le rouge à côté de l'étoile.")),
(("GLASS","CRISTAL","VERRE"),
 ("Glass has no color of its own, so it cannot burst yet. It takes the color of the first burst beside it. Three of them in a group burst right after that.",
  "El cristal no tiene color, así que aún no puede estallar. Toma el color del primer estallido a su lado. Si son tres juntos, estallan justo después.",
  "Le verre n'a pas de couleur, il ne peut donc pas encore éclater. Il prend celle de la première explosion à côté. Trois verres ensemble éclatent juste après."),
 ("Burst blue beside the glass.", "Estalla el azul junto al cristal.", "Fais éclater le bleu à côté du verre.")),
(("INK","TINTA","ENCRE"),
 ("Ink takes no color and never bursts. It only gets in the way. The beam of a star is the one thing that clears it.",
  "La tinta no se pinta ni estalla. Solo estorba. Lo único que la borra es el rayo de una estrella.",
  "L'encre ne prend pas de couleur et n'éclate jamais. Elle ne fait que gêner. Seul le rayon d'une étoile l'efface."),
 ("Set off the star to clear the ink.", "Dispara la estrella para borrar la tinta.", "Déclenche l'étoile pour effacer l'encre.")),
]
for i, (t, x, k) in enumerate(LS, 1): T += [("LT%d" % i, (CAPS,560,"%66")) + t, ("LX%d" % i, (BODY,366,5)) + x, ("LK%d" % i, (BODY,336,2)) + k]
T += [
("LESSON",   (BODY,120), "LESSON ", "LECCIÓN ", "LEÇON "),
("TASK",     (BODY,120), "YOUR TASK", "TU TAREA", "À TOI"),
("GOODJOB",  (BIG,340), "Well done!", "¡Muy bien!", "Bravo !"),
("NOTYET",   (BIG,340), "Not quite. Once more!", "Casi. ¡Otra vez!", "Presque. Encore une fois !"),
("F_LESSON", (BODY,360), "A: next lesson", "A: lección siguiente", "A : leçon suivante"),
# ---- the tour of the screen
("TOUR1",(BODY,300,5), "The goals of the level: which gems to burst, and how many. The level is cleared when every bar is full.", "Los objetivos del nivel: qué gemas estallar y cuántas. Superas el nivel cuando se llenan todas las barras.", "Les objectifs du niveau : quelles gemmes faire éclater, et combien. Le niveau est réussi quand toutes les barres sont pleines."),
("TOUR2",(BODY,300,5), "NEXT is the pair that comes after this one. Plan ahead! Below it, your longest chain in this level.", "SIGUIENTE es la pareja que viene después. ¡Planea! Debajo, tu cadena más larga en este nivel.", "SUIVANT montre la paire d'après. Prévois ton coup ! En dessous, ta plus longue chaîne du niveau."),
("TOUR3",(BODY,300,5), "Every pair you drop is counted. The fewer you need, the better the medal: gold, silver or bronze.", "Cada pareja que sueltas cuenta. Cuantas menos uses, mejor medalla: oro, plata o bronce.", "Chaque paire posée est comptée. Moins tu en utilises, meilleure est la médaille : or, argent ou bronze."),
("TOUR4",(BODY,300,5), "The color wheel. Each mixed color sits between the two it is made of. All three together make the star in the middle.", "La rueda de colores. Cada mezcla está entre los dos colores que la forman. Los tres juntos dan la estrella del centro.", "La roue des couleurs. Chaque mélange se trouve entre ses deux couleurs. Les trois ensemble donnent l'étoile du milieu."),
("TOUR5",(BODY,300,5), "When the lights around the tank turn red, it is nearly full. If the gems reach the top, you lose the level.", "Si las luces del tablero se ponen rojas, está casi lleno. Si las gemas llegan arriba, pierdes el nivel.", "Quand les lumières du plateau deviennent rouges, il est presque plein. Si les gemmes atteignent le haut, c'est perdu."),
("H_TUTDONE",(CAPS,520), "YOU ARE READY!", "¡YA SABES JUGAR!", "TU ES PRÊT !"),
("TUTDONE",  (BODY,390,2), "That is all there is to know. You can look it up again under HOW TO PLAY.", "No hay más que saber. Puedes repasarlo en CÓMO JUGAR.", "Tu sais tout. Tu peux tout revoir dans COMMENT JOUER."),
]
# ---- how to play: title, text
HP = [
(("THE COLORS","LOS COLORES","LES COULEURS"),
 ("Red, yellow and blue are the basic colors. You cannot mix them from others, but they make all the rest. Two of them give a mixed color: orange, green or purple. The wheel shows how: each mixed color sits between the two it comes from. All three together make a star.",
  "Rojo, amarillo y azul son los colores básicos. No salen de ninguna mezcla, pero con ellos se hacen los demás. Dos de ellos dan un color mezclado: naranja, verde o morado. Mira la rueda: cada mezcla está entre los dos colores de los que sale. Los tres juntos dan una estrella.",
  "Rouge, jaune et bleu sont les couleurs de base. Aucun mélange ne les donne, mais elles donnent toutes les autres. Deux d'entre elles forment un mélange : orange, vert ou violet. Sur la roue, chaque mélange se trouve entre ses deux couleurs. Les trois ensemble donnent une étoile.")),
(("BURST","ESTALLAR","FAIRE ÉCLATER"),
 ("Pairs of gems fall into the tank. Three or more gems of one color that touch burst and disappear. The group can have any shape, but corners do not count.",
  "Las gemas caen por parejas. Tres o más gemas del mismo color que se tocan estallan y desaparecen. El grupo puede tener cualquier forma, pero las esquinas no cuentan.",
  "Les gemmes tombent par paires. Trois gemmes ou plus de la même couleur qui se touchent éclatent et disparaissent. Le groupe peut avoir n'importe quelle forme, mais les coins ne comptent pas.")),
(("SPLASH","SALPICAR","ÉCLABOUSSER"),
 ("A burst adds its color to the gems beside it, and to every gem of the same group. Red on yellow makes orange. A color is only ever added, never taken away.",
  "Un estallido suma su color a las gemas de al lado y a todo su grupo. Rojo sobre amarillo da naranja. Los colores solo se suman, nunca se quitan.",
  "Une explosion ajoute sa couleur aux gemmes voisines et à tout leur groupe. Rouge sur jaune donne orange. Une couleur s'ajoute toujours, elle ne s'enlève jamais.")),
(("CHAIN REACTION","REACCIÓN EN CADENA","RÉACTION EN CHAÎNE"),
 ("When the new colors make another group of three, it bursts as well, and so on. Every step of a chain is worth more than the one before. Look for a mixed color next to one of its two basic colors.",
  "Si los nuevos colores forman otro grupo de tres, también estalla, y así sigue. Cada paso de la cadena vale más que el anterior. Busca una mezcla al lado de uno de sus dos colores básicos.",
  "Si les nouvelles couleurs forment un autre groupe de trois, il éclate aussi, et ainsi de suite. Chaque étape vaut plus que la précédente. Cherche un mélange à côté d'une de ses deux couleurs de base.")),
(("STARS","ESTRELLAS","ÉTOILES"),
 ("Burst a mixed color beside the basic color it lacks: the gem becomes a star. Then burst anything beside the star. Its beams clear the whole row and the whole column.",
  "Estalla una mezcla junto al color básico que le falta: la gema se vuelve estrella. Después estalla algo junto a ella. Sus rayos borran toda la fila y toda la columna.",
  "Fais éclater un mélange à côté de la couleur de base qui lui manque : la gemme devient une étoile. Puis fais éclater quelque chose à côté. Ses rayons vident toute la ligne et toute la colonne.")),
(("GLASS","CRISTAL","VERRE"),
 ("Clear glass takes the color of the first burst beside it. In some levels more of it drops in after every eight pairs; small glass at the top of the tank warns you. In a duel you send it to the other player.",
  "El cristal toma el color del primer estallido a su lado. En algunos niveles cae más cada ocho parejas; unos cristales pequeños arriba te avisan. En el duelo se lo envías al rival.",
  "Le verre prend la couleur de la première explosion à côté. Dans certains niveaux, il en tombe toutes les huit paires ; de petits verres en haut te préviennent. En duel, tu l'envoies à l'adversaire.")),
(("INK","TINTA","ENCRE"),
 ("Ink takes no color and never bursts. Only the beam of a star clears it, so make a star in the same row or column.",
  "La tinta no se pinta ni estalla. Solo la borra el rayo de una estrella: crea una en la misma fila o columna.",
  "L'encre ne prend pas de couleur et n'éclate jamais. Seul le rayon d'une étoile l'efface : crée une étoile sur la même ligne ou colonne.")),
(("BUTTONS","BOTONES","BOUTONS"), ("","","")),
]
for i, (t, x) in enumerate(HP, 1): T += [("HT%d" % i, (CAPS,560,"%66")) + t] + ([("HX%d" % i, (BODY,352,8)) + x] if x[0] else [])
T += [
("B1",(BIG,190), "left / right", "izq. / der.", "gauche / droite"), ("B1X",(BODY,330), "move the pair", "mover la pareja", "déplacer la paire"),
("B2",(BIG,190), "A / B", "A / B", "A / B"),                         ("B2X",(BODY,330), "turn the pair", "girar la pareja", "tourner la paire"),
("B3",(BIG,190), "down", "abajo", "bas"),                           ("B3X",(BODY,330), "fall faster", "caer más rápido", "descendre plus vite"),
("B4",(BIG,190), "up", "arriba", "haut"),                           ("B4X",(BODY,330), "drop it at once", "soltarla de golpe", "lâcher d'un coup"),
("B5",(BIG,190), "X", "X", "X"),                                    ("B5X",(BODY,330), "in a puzzle: start the board again", "en un puzle: repetir el tablero", "dans un puzzle : refaire le plateau"),
("B6",(BIG,190), "START", "START", "START"),                        ("B6X",(BODY,330), "pause", "pausa", "pause"),
# ---- duel
("AGAINST",(BODY,200), "AGAINST", "CONTRA", "CONTRE"), ("MIX",(BODY,200), "GEMS", "GEMAS", "GEMMES"),
("C1",(BIG,300), "A FRIEND", "UN AMIGO", "UN AMI"), ("C2",(BIG,300), "COMPUTER, EASY", "ORDENADOR, FÁCIL", "ORDINATEUR, FACILE"),
("C3",(BIG,300), "COMPUTER, MEDIUM", "ORDENADOR, MEDIO", "ORDINATEUR, MOYEN"), ("C4",(BIG,300), "COMPUTER, HARD", "ORDENADOR, DIFÍCIL", "ORDINATEUR, DIFFICILE"),
("V1",(BIG,200), "THREE COLORS", "TRES COLORES", "TROIS COULEURS"), ("V2",(BIG,200), "WARM COLORS", "CÁLIDOS", "CHAUDES"), ("V3",(BIG,200), "SIX COLORS", "SEIS COLORES", "SIX COULEURS"), ("V4",(BIG,200), "WITH INK", "CON TINTA", "AVEC ENCRE"), ("V5",(BIG,200), "EVERYTHING", "TODO", "TOUT"),
("DUELX",(BODY,320,3), "Bursts, chains and stars send glass to the other tank. Best of three rounds.", "Estallidos, cadenas y estrellas envían cristal al otro tablero. Al mejor de tres.", "Explosions, chaînes et étoiles envoient du verre chez l'autre. En deux manches gagnantes."),
("DUEL2",(BODY,320), "Player 2 uses the second gamepad.", "El jugador 2 usa el segundo mando.", "Le joueur 2 prend la deuxième manette."),
# ---- options
("O1",(BIG,160), "Speed", "Velocidad", "Vitesse"), ("O2",(BIG,160), "Preview", "Previsión", "Aperçu"), ("O3",(BIG,160), "Music", "Música", "Musique"), ("O4",(BIG,160), "Effects", "Efectos", "Effets"), ("O5",(BIG,160), "Language", "Idioma", "Langue"),
("SP0",(BODY,250), "RELAXED: nothing falls by itself", "TRANQUILA: nada cae solo", "TRANQUILLE : rien ne tombe seul"), ("SP1",(BODY,250), "NORMAL", "NORMAL", "NORMALE"), ("SP2",(BODY,250), "FAST", "RÁPIDA", "RAPIDE"),
("ON",(BODY,250), "ON: shows what will burst", "SÍ: muestra lo que estallará", "OUI : montre ce qui va éclater"), ("OFF",(BODY,250), "OFF", "NO", "NON"),
("CARD0",(BODY,460), "No memory card: your progress will not be saved.", "Sin tarjeta de memoria: no se guardará tu progreso.", "Pas de carte mémoire : ta progression ne sera pas sauvegardée."),
("CARD1",(BODY,460), "Your progress is saved on the memory card.", "Tu progreso se guarda en la tarjeta de memoria.", "Ta progression est sauvegardée sur la carte mémoire."),
("CARD2",(BODY,460), "This card belongs to another game: your progress will not be saved.", "Esta tarjeta es de otro juego: no se guardará tu progreso.", "Cette carte est à un autre jeu : rien ne sera sauvegardé."),
("THEEND",(BIG,560), "You cleared every level. Congratulations!", "¡Has superado todos los niveles! ¡Enhorabuena!", "Tu as réussi tous les niveaux. Félicitations !"),
("GOLDS",(BIG,300), "Gold medals: ", "Medallas de oro: ", "Médailles d'or : "),
]

def wrap(s, w):
    n, x = 1, 0
    for k in s.split(" "):
        l = width(0, k); sp = FW[0][32]
        if x and x + sp + l > w: n += 1; x = l
        else: x += (sp if x else 0) + l
    return n
bad = 0; names = [t[0] for t in T]; assert len(set(names)) == len(names), [n for n in names if names.count(n) > 1]
for name, room, *tx in T:
    assert len(tx) == 3, name
    for l, s in zip("en es fr".split(), tx):
        if len(room) == 3 and isinstance(room[2], int):
            n = wrap(s, room[1]); ok = n <= room[2]; have = "%d lines" % n
        else:
            z = 0.66 if len(room) == 3 else 1; have = width(room[0], s)*z; ok = have <= room[1]
        if name[:2] == "CH" and name[2:].isdigit(): ok = width(3, s)*.85 <= 178
        if not ok: print("does not fit: %s %s: %s of %s: %s" % (name, l, have, room[1:], s)); bad = 1
if bad and "-f" not in sys.argv: sys.exit(1)
def q(s, f): return '"' + "".join("\\%03d" % c if c < 32 else chr(c) if c not in (34, 92) else "\\" + chr(c) for c in code(s, f)) + '"'
with open(ROOT + "/src/lang.lua", "w") as o:
    o.write("-- lang.lua: written by tools/lang.py, do not edit. L[S_NAME] is a text in the chosen language.\n-- Characters 1 to 31 are the accented letters: " + ACC + "\n")
    for i, n in enumerate(names, 1): o.write("S_%s = %d\n" % (n, i))
    o.write("LANG = {\n")
    for k in range(3): o.write("  {\n" + "".join("    %s,\n" % q(t[2+k], t[1][0]) for t in T) + "  },\n")
    o.write("}\nL = LANG[1]\n")
print(len(T), "texts in 3 languages, all fit" if not bad else "texts")
