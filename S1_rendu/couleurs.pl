couleur(rouge).
couleur(bleu).
couleur(vert).
couleur(jaune).
couleur(cyan).
couleur(magenta).

aime(enzo, cyan).
aime(guillaume, jaune).
aime(enzo, carottes). 

joli(bleu).
joli(violet).

joli(C) :- couleur(C), aime(P, carottes), aime(P, C).
