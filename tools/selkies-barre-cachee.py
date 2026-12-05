"""Barre du haut de Selkies cachée au chargement de la page (repris de SteamBox ca4b044).

Usage (build.sh, avec le Python du venv) : selkies-barre-cachee.py <dossier selkies_web>

Disposition « wish » : Ctrl+Maj+M fait glisser la barre. Aucun réglage de
Selkies ne la cache au départ : SELKIES_UI_SHOW_SIDEBAR=false la supprime,
SELKIES_UI_LAYOUT change de disposition. Son état caché, celui qui sort la
barre de l'écran (top:<état>?-(…):0), démarre à false dans le bundle minifié ;
on le passe à true. Les noms changent avec la version de Selkies : aucune ou
plusieurs correspondances = échec (le build s'arrête).
"""
import glob
import re
import sys

fichier, = glob.glob(sys.argv[1] + "/assets/index-*.js")
s = open(fichier).read()
m = re.search(r"top:([A-Za-z_$][\w$]*)\?-\(", s)
assert m, "état caché de la barre introuvable"
debut = s.rfind("function ", 0, m.start())
corps = s[debut:m.start()]
decl = list(re.finditer(r"\[" + re.escape(m.group(1)) + r",[A-Za-z_$][\w$]*\]=[A-Za-z_$][\w$]*\.useState\(!1\)", corps))
assert len(decl) == 1, f"{len(decl)} déclarations de l'état caché"
d = decl[0]
corps = corps[:d.start()] + d.group(0).replace("useState(!1)", "useState(!0)") + corps[d.end():]
open(fichier, "w").write(s[:debut] + corps + s[m.start():])
print(f"Selkies : barre du haut cachée au chargement ({fichier})")
