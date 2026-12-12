#!/usr/bin/env python3
"""MI CASA - generation de la video de presentation (Plan B, OpenMotion
incompatible Linux : voir RAPPORT / README-video.md).

Genere 8 slides HTML 1920x1080 (textes FR imposes, donnees reelles de
lib/features/search/data/demo_listings.dart + DEMO.md), les capture avec
Chromium headless, puis les monte avec ffmpeg (zoompan + fondus).
Prerequis : chromium dans le PATH, ffmpeg statique dans /tmp/opencode/ffmpeg
ou dans le PATH (voir README-video.md pour l'installer).
"""
import base64, math, os, struct, subprocess, sys, wave

ROOT = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.dirname(ROOT)
SLIDES = os.path.join(ROOT, "slides")
SEG = os.path.join(ROOT, "segments")
os.makedirs(SLIDES, exist_ok=True); os.makedirs(SEG, exist_ok=True)
ASSETS = os.path.join(PROJ, "assets", "images")
FONTS = os.path.join(PROJ, "assets", "fonts")
OUT = os.path.join(ROOT, "mi-casa-presentation.mp4")

FFMPEG = os.environ.get("FFMPEG") or ("/tmp/opencode/ffmpeg/ffmpeg" if os.path.exists("/tmp/opencode/ffmpeg/ffmpeg") else "ffmpeg")

def _b64(path):
    return "data:font/ttf;base64," + base64.b64encode(open(path,"rb").read()).decode()
CSS = """
@font-face{font-family:Inter;src:url("%INTERB64%");}
@font-face{font-family:Playfair;src:url("%PLAYFAIRB64%");}
*{margin:0;padding:0;box-sizing:border-box;}
body{width:1920px;height:1080px;overflow:hidden;font-family:Inter,DejaVu Sans,sans-serif;
 background:linear-gradient(135deg,#0B271E 0%,#1F4E3D 55%,#2A6B52 100%);color:#fff;}
.gold{color:#C9A227;} .soft{color:#BBEDD6;}
.wrap{display:flex;height:1080px;padding:90px 110px;gap:80px;align-items:center;}
.left{width:880px;}
.kicker{font-size:26px;letter-spacing:6px;color:#C9A227;font-weight:700;text-transform:uppercase;margin-bottom:30px;}
h1{font-family:Playfair,serif;font-size:88px;line-height:1.08;font-weight:700;margin-bottom:36px;}
.sub{font-size:34px;line-height:1.45;color:#DFF5E9;margin-bottom:44px;}
ul{list-style:none;} li{font-size:30px;line-height:1.5;margin-bottom:20px;padding-left:44px;position:relative;color:#EAF7F0;}
li:before{content:"";position:absolute;left:0;top:14px;width:22px;height:22px;border-radius:50%;background:#C9A227;}
.progress{margin-top:64px;display:flex;gap:10px;} .progress i{width:64px;height:8px;border-radius:4px;background:rgba(255,255,255,.25);display:block;}
.progress i.on{background:#C9A227;} .progress i.done{background:#BBEDD6;}
/* phone */
.phone{width:450px;height:900px;background:#101613;border-radius:56px;padding:16px;box-shadow:0 40px 90px rgba(0,0,0,.5);flex:none;}
.screen{background:#FCFDF9;border-radius:44px;height:100%;overflow:hidden;color:#1A1C1B;display:flex;flex-direction:column;}
.ph{padding:30px 30px 14px;} .ph .app{font-weight:800;color:#1F4E3D;font-size:28px;}
.ph .hello{font-size:24px;color:#414944;margin-top:4px;}
.search{margin:14px 30px;background:#EEF3EE;border-radius:18px;padding:20px 22px;font-size:23px;color:#717974;display:flex;justify-content:space-between;}
.chips{display:flex;gap:10px;padding:6px 30px 18px;flex-wrap:nowrap;overflow:hidden;}
.chip{border:2px solid #1F4E3D;color:#1F4E3D;border-radius:999px;padding:10px 20px;font-size:21px;font-weight:700;}
.chip.on{background:#1F4E3D;color:#fff;}
.cards{padding:0 30px;display:flex;flex-direction:column;gap:16px;}
.card{border-radius:22px;overflow:hidden;background:#fff;box-shadow:0 6px 20px rgba(31,78,61,.12);}
.card img{width:100%;height:190px;object-fit:cover;display:block;}
.card .t{padding:16px 20px;} .card .t b{font-size:24px;color:#1F4E3D;} .card .t span{display:block;font-size:20px;color:#717974;margin-top:4px;}
.cityrow{display:flex;gap:16px;padding:0 30px;margin-top:16px;}
.city{flex:1;border-radius:22px;overflow:hidden;position:relative;height:150px;}
.city img{width:100%;height:100%;object-fit:cover;display:block;}
.city span{position:absolute;left:0;right:0;bottom:0;padding:26px 16px 12px;background:linear-gradient(transparent,rgba(11,39,30,.85));color:#fff;font-weight:800;font-size:23px;}
.nav{margin-top:auto;border-top:1px solid #DCE5DE;display:flex;justify-content:space-around;padding:18px 8px 22px;font-size:17px;color:#717974;font-weight:700;}
.nav .on{color:#1F4E3D;}
.btn{background:#1F4E3D;color:#fff;border-radius:18px;text-align:center;padding:20px;font-size:24px;font-weight:800;margin:18px 30px 0;}
.btn.goldbtn{background:#C9A227;color:#1A1C1B;}
.row{display:flex;justify-content:space-between;align-items:center;background:#fff;border-radius:18px;padding:20px 22px;box-shadow:0 4px 14px rgba(31,78,61,.08);}
.pill{font-size:18px;font-weight:800;border-radius:999px;padding:8px 16px;background:#BBEDD6;color:#1F4E3D;}
.pill.red{background:#F9DEDC;color:#BA1A1A;} .pill.grey{background:#EEF3EE;color:#414944;}
.bubble{max-width:80%;padding:12px 18px;border-radius:20px;font-size:20px;line-height:1.35;margin-bottom:10px;}
.bubble.in{background:#EEF3EE;border-bottom-left-radius:6px;} .bubble.out{background:#1F4E3D;color:#fff;border-bottom-right-radius:6px;margin-left:auto;}
.status{font-size:17px;color:#BBEDD6;margin-top:6px;} .bubble .status{color:#A0D1BB;}
.center{text-align:center;flex-direction:column;justify-content:center;width:100%;}
.logoimg{width:270px;height:270px;border-radius:64px;margin:0 auto 44px;box-shadow:0 30px 70px rgba(0,0,0,.45);}
""".replace("%INTERB64%", _b64(os.path.join(FONTS,"Inter.ttf"))).replace("%PLAYFAIRB64%", _b64(os.path.join(FONTS,"PlayfairDisplay.ttf")))

def page(body): return f"<!DOCTYPE html><html lang='fr'><head><meta charset='utf-8'><style>{CSS}</style></head><body>{body}</body></html>"
def dots(n):
    p = "".join(f'<i class="{"on" if i==n else ("done" if i<n else "")}"></i>' for i in range(8))
    return f'<div class="progress">{p}</div>'
def img(n): return f"file://{ASSETS}/{n}"
def nav(active="Accueil"):
    items = ["Accueil","Recherche","Favoris","Messages","Profil"]
    return '<div class="nav">' + "".join(f'<span class="{"on" if x==active else ""}">{x}</span>' for x in items) + '</div>'

SCENES = {}

SCENES[1] = page(f"""
<div class="wrap" style="justify-content:center;"><div class="center">
<img class="logoimg" src="{img('app_icon.png')}">
<div style="font-family:Playfair,serif;font-size:150px;font-weight:700;letter-spacing:4px;">MI <span class="gold">CASA</span></div>
<div style="font-size:52px;margin:26px 0 20px;">L'immobilier au Gabon, en toute confiance</div>
<div class="soft" style="font-size:30px;">Acheter &middot; Louer &middot; Publier &mdash; des biens v&eacute;rifi&eacute;s, partout au Gabon</div>
</div></div>""")

SCENES[2] = page(f"""
<div class="wrap"><div class="left">
<div class="kicker">Accueil</div><h1>Des biens v&eacute;rifi&eacute;s,<br>partout au Gabon</h1>
<div class="sub">Location, vente, terrain, bureau, commerce&nbsp;: trouvez le bien qui vous ressemble, pr&egrave;s de chez vous.</div>
<ul><li>Chips <b>Location / Vente</b> pour orienter votre recherche</li>
<li><b>Libreville, Port-Gentil, Franceville, Owendo</b>&hellip; et au-del&agrave;</li>
<li>Des annonces photographi&eacute;es et d&eacute;crites en fran&ccedil;ais</li></ul>{dots(1)}
</div><div class="phone"><div class="screen">
<div class="ph"><div class="app">MI CASA</div><div class="hello">Bonjour &mdash; o&ugrave; cherchez-vous&nbsp;?</div></div>
<div class="search"><span>Quartier, type de bien&hellip;</span><span><b>Filtres</b></span></div>
<div class="chips"><span class="chip on">Location</span><span class="chip">Vente</span><span class="chip">Terrain</span><span class="chip">Bureau</span><span class="chip">Commerce</span></div>
<div class="cards"><div class="card"><img src="{img('property_villa.webp')}"><div class="t"><b>Villa La Sabli&egrave;re</b><span>Libreville &middot; 1 450 000 FCFA / mois</span></div></div></div>
<div class="cityrow"><div class="city"><img src="{img('city_libreville.webp')}"><span>Libreville</span></div><div class="city"><img src="{img('city_port_gentil.webp')}"><span>Port-Gentil</span></div></div>
{nav("Accueil")}</div></div></div>""")

SCENES[3] = page(f"""
<div class="wrap"><div class="left">
<div class="kicker">Recherche &amp; filtres</div><h1>Des r&eacute;sultats<br>que l'on peut compter</h1>
<div class="sub">Le compteur est recalcul&eacute; sur les annonces r&eacute;ellement pr&eacute;sentes&nbsp;: fini les chiffres de maquette.</div>
<ul><li><b>10 biens</b> dans le jeu de d&eacute;monstration</li>
<li>Filtre <b>&laquo;&nbsp;Meubl&eacute; uniquement&nbsp;&raquo;</b> &rarr; <b>5 biens</b></li>
<li>Le bouton affiche le nouveau total avant m&ecirc;me d'appliquer</li></ul>{dots(2)}
</div><div class="phone"><div class="screen">
<div class="ph"><div class="app">Recherche</div><div class="hello">10 biens trouv&eacute;s</div></div>
<div class="search"><span>Quartier, type de bien&hellip;</span><span><b>Filtres</b></span></div>
<div class="cards">
<div class="row"><div><b style="font-size:23px;color:#1F4E3D;">Meubl&eacute; uniquement</b><div style="font-size:19px;color:#717974;">Biens &eacute;quip&eacute;s et pr&ecirc;ts &agrave; habiter</div></div><span class="pill">Activ&eacute;</span></div>
<div class="card"><img src="{img('property_apartment.webp')}"><div class="t"><b>Appartement vue mer</b><span>Batterie IV &middot; 680 000 FCFA / mois</span></div></div>
</div><div class="btn">Voir les 5 biens</div>{nav("Recherche")}</div></div></div>""")

SCENES[4] = page(f"""
<div class="wrap"><div class="left">
<div class="kicker">Fiche bien</div><h1>Un prix clair,<br>un contact direct</h1>
<div class="sub">Prix en FCFA, photos, caract&eacute;ristiques&nbsp;: tout ce qu'il faut pour d&eacute;cider, sans quitter l'application.</div>
<ul><li><b>Favori</b> en un tap sur le c&oelig;ur</li>
<li><b>Partage</b> : copiez le lien de l'annonce</li>
<li><b>Contacter l'agent</b> par messagerie int&eacute;gr&eacute;e</li></ul>{dots(3)}
</div><div class="phone"><div class="screen">
<div class="card" style="border-radius:0;box-shadow:none;"><img style="height:340px;" src="{img('property_villa.webp')}"></div>
<div class="ph" style="padding-top:20px;"><div style="font-size:19px;color:#C9A227;font-weight:800;">PREMIUM &middot; SABLI&Egrave;RE, LIBREVILLE</div>
<div style="font-size:32px;font-weight:800;color:#1F4E3D;margin:8px 0;">Villa contemporaine avec piscine</div>
<div style="font-size:28px;font-weight:800;">1 450 000 FCFA <span style="font-size:20px;color:#717974;">/ mois</span></div>
<div style="font-size:21px;color:#414944;margin-top:8px;">4 chambres &middot; 3 salles d'eau &middot; 320 m&sup2;</div></div>
<div class="ph" style="padding-top:6px;"><div class="row"><div><b style="font-size:22px;">Nadia Obiang</b><div style="font-size:19px;color:#717974;">Estuaire Immobilier</div></div><span class="pill">Agent</span></div></div>
<div style="display:flex;gap:12px;padding:0 30px;"><div class="btn" style="flex:1;margin:18px 0 0;">Contacter</div><div class="btn goldbtn" style="flex:1;margin:18px 0 0;">Favori &#9829;</div></div>
<div class="btn" style="background:#EEF3EE;color:#1F4E3D;">Partager l'annonce</div>
</div></div></div>""")

SCENES[5] = page(f"""
<div class="wrap"><div class="left">
<div class="kicker">Messagerie int&eacute;gr&eacute;e</div><h1>&Eacute;changez sans<br>quitter MI CASA</h1>
<div class="sub">De la fiche d'un bien &agrave; la conversation&nbsp;: annonce, agent et statuts de lecture au m&ecirc;me endroit.</div>
<ul><li>Conversation li&eacute;e &agrave; l'annonce consult&eacute;e</li>
<li>Statuts <b>envoy&eacute;</b> / <b>lu</b> visibles en direct</li>
<li>R&eacute;ponse de l'agent annonc&eacute;e par &laquo;&nbsp;En train d'&eacute;crire&hellip;&nbsp;&raquo;</li></ul>{dots(4)}
</div><div class="phone"><div class="screen">
<div class="ph"><div class="app" style="font-size:26px;">Nadia Obiang</div><div class="hello">Estuaire Immobilier &middot; Villa La Sabli&egrave;re</div></div>
<div class="cards" style="padding-top:10px;">
<div class="bubble in">Bonjour ! La villa vous int&eacute;resse-t-elle&nbsp;?</div>
<div class="bubble out">Bonjour Nadia, la villa &agrave; La Sabli&egrave;re est-elle disponible samedi pour une visite&nbsp;?<div class="status">Lu &#10003;&#10003;</div></div>
<div class="bubble in">Bonjour ! Oui, samedi &agrave; 10 h vous conviendrait&nbsp;?</div>
<div class="bubble out">Merci, je vous confirme demain matin.<div class="status">Envoy&eacute; &#10003;</div></div>
<div style="font-size:19px;color:#717974;font-style:italic;">Nadia est en train d'&eacute;crire&hellip;</div>
</div><div class="search" style="margin-top:auto;"><span>&Eacute;crire un message&hellip;</span><span class="pill">Envoyer</span></div>
{nav("Messages")}</div></div></div>""")

SCENES[6] = page(f"""
<div class="wrap"><div class="left">
<div class="kicker">Espace vendeur</div><h1>Vendez, pilotez,<br>suivez vos annonces</h1>
<div class="sub">Une bascule acheteur / vendeur en un seul tap sur le profil.</div>
<ul><li><b>Publier</b> une annonce en quelques &eacute;tapes</li>
<li><b>Marquer vendu</b> depuis la fiche : la liste se met &agrave; jour imm&eacute;diatement</li>
<li><b>Statistiques</b> : vues, contacts, favoris par annonce</li></ul>{dots(5)}
</div><div class="phone"><div class="screen">
<div class="ph" style="background:#1F4E3D;margin:0;padding:34px 30px 26px;"><div style="color:#fff;font-size:28px;font-weight:800;">Mode vendeur actif</div><div style="color:#BBEDD6;font-size:21px;margin-top:6px;">G&eacute;rez vos annonces, vos boosts et vos revenus</div></div>
<div class="cards" style="padding-top:18px;">
<div class="row"><div><b style="font-size:22px;">Villa contemporaine</b><div style="font-size:19px;color:#717974;">La Sabli&egrave;re &middot; vues &middot; contacts</div></div><span class="pill">Publi&eacute;e</span></div>
<div class="row"><div><b style="font-size:22px;">Appartement vue mer</b><div style="font-size:19px;color:#717974;">Batterie IV &middot; vues &middot; contacts</div></div><span class="pill">Publi&eacute;e</span></div>
<div class="row"><div><b style="font-size:22px;">Studio Louis</b><div style="font-size:19px;color:#717974;">Motif de refus visible</div></div><span class="pill red">Refus&eacute;e</span></div>
<div class="row"><div><b style="font-size:22px;">Terrain Port d'Owendo</b><div style="font-size:19px;color:#717974;">48 000 000 FCFA</div></div><span class="pill grey">Vendue</span></div>
</div><div class="btn goldbtn">Marquer vendu</div><div class="btn" style="background:#EEF3EE;color:#1F4E3D;">Publier une annonce</div>
{nav("Profil")}</div></div></div>""")

SCENES[7] = page(f"""
<div class="wrap"><div class="left">
<div class="kicker">Boost &amp; paiement</div><h1>Boostez votre annonce,<br>payez en Mobile Money</h1>
<div class="sub">Airtel Money ou Moov Money&nbsp;: un parcours court, un re&ccedil;u imm&eacute;diat.</div>
<ul><li>Formule <b>&laquo;&nbsp;&Agrave; la une&nbsp;&raquo;</b> : 15 000 FCFA</li>
<li>Code USSD de l'op&eacute;rateur compos&eacute; pour vous (<b>*126#</b> Airtel, <b>*555#</b> Moov)</li>
<li>Re&ccedil;u de transaction avec r&eacute;f&eacute;rence partageable</li></ul>{dots(6)}
</div><div class="phone"><div class="screen">
<div class="ph"><div class="app">Booster mon annonce</div><div class="hello">Votre annonce passe &agrave; la une</div></div>
<div class="cards">
<div class="row"><div><b style="font-size:23px;color:#1F4E3D;">Boost &Agrave; la une</b><div style="font-size:19px;color:#717974;">Plus de visibilit&eacute; aupr&egrave;s des acheteurs</div></div><b style="font-size:23px;">15 000 FCFA</b></div>
<div class="row"><div><b style="font-size:22px;">Airtel Money</b><div style="font-size:19px;color:#717974;">077 45 12 89 &middot; *126#</div></div><span class="pill">Choisi</span></div>
<div class="row"><div><b style="font-size:22px;">Moov Money</b><div style="font-size:19px;color:#717974;">*555#</div></div><span class="pill grey">Autre op&eacute;rateur</span></div>
</div><div class="btn">Payer 15 000 FCFA</div>
<div class="cards" style="padding-top:18px;"><div class="row" style="background:#EAF7EF;"><div><b style="font-size:22px;color:#1F4E3D;">Re&ccedil;u de transaction &#10003;</b><div style="font-size:19px;color:#414944;">R&eacute;ussi &middot; R&eacute;f. MC-2026-8492<br>Airtel Money &middot; 077 45 12 89</div></div><span class="pill">R&eacute;ussi</span></div></div>
</div></div></div>""")

SCENES[8] = page(f"""
<div class="wrap" style="justify-content:center;"><div class="center">
<img class="logoimg" src="{img('app_icon.png')}">
<div style="font-family:Playfair,serif;font-size:120px;font-weight:700;">MI <span class="gold">CASA</span></div>
<div style="font-size:54px;margin:30px 0 18px;">Acheter, louer, publier au Gabon</div>
<div class="soft" style="font-size:30px;">L'immobilier au Gabon, en toute confiance &mdash; merci !</div>
</div></div>""")

for i, html in SCENES.items():
    p = os.path.join(SLIDES, f"scene{i}.html")
    open(p, "w").write(html)
    print("slide", p)

# Captures Chromium via CDP (attente reelle des polices ; le mode CLI
# --screenshot capture avant le chargement des polices et perd les textes)
NODE = os.environ.get("NODE") or ("/tmp/opencode/node22dl/node-v22.20.0-linux-x64/bin/node" if os.path.exists("/tmp/opencode/node22dl/node-v22.20.0-linux-x64/bin/node") else "node")
subprocess.run([NODE, os.path.join(ROOT, "capture_slides.mjs")], check=True, timeout=600)
for i in SCENES:
    dst = os.path.join(SLIDES, f"scene{i}.png")
    print("captured", dst, os.path.getsize(dst))

# Segments video (7,5 s chacun = 60 s)
segs = []
for i in SCENES:
    seg = os.path.join(SEG, f"seg{i}.mp4"); segs.append(seg)
    vf = ("zoompan=z='1+0.10*on/224':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=225:s=1920x1080:fps=30,"
          "fade=t=in:st=0:d=0.6,fade=t=out:st=6.9:d=0.6,format=yuv420p")
    subprocess.run([FFMPEG,"-y","-i",os.path.join(SLIDES,f"scene{i}.png"),"-vf",vf,
                    "-t","7.5","-c:v","libx264","-preset","medium","-crf","19","-r","30",seg],
                   check=True, capture_output=True, timeout=600)
    print("segment", seg)

# Musique : nappe douce generee (accords Am F C G x2), stdlib uniquement
def make_music(path="/tmp/opencode/mi-casa-music.wav", dur=60, sr=22050):
    chords = [[110,130.81,164.81,196.0],[87.31,110.0,130.81,164.81],
              [130.81,164.81,196.0,261.63],[98.0,130.81,164.81,246.94]]
    seq = (chords*2)[:8]; seg_dur = dur/len(seq); frames = []
    for ci, ch in enumerate(seq):
        n = int(seg_dur*sr)
        for k in range(n):
            t = k/sr; env = min(1.0, t/1.5) * min(1.0, (seg_dur-t)/1.5)
            v = sum(math.sin(2*math.pi*f*t)*(0.55+0.45*math.sin(2*math.pi*0.07*t+idx)) for idx,f in enumerate(ch))/len(ch)
            v = v*0.16*max(env,0.0)
            # leger arpège aigu
            v += 0.03*math.sin(2*math.pi*ch[0]*4*t)*env
            frames.append(v)
    with wave.open(path,"wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
        w.writeframes(b"".join(struct.pack("<h", max(-32767,min(32767,int(f*32767)))) for f in frames))
    return path
music = make_music()
# fondu global audio
music2 = "/tmp/opencode/mi-casa-music-fade.wav"
subprocess.run([FFMPEG,"-y","-i",music,"-af","afade=t=in:st=0:d=2,afade=t=out:st=57:d=3",music2],check=True,capture_output=True)
lst = os.path.join(SEG,"concat.txt"); open(lst,"w").write("".join(f"file '{s}'\n" for s in segs))
subprocess.run([FFMPEG,"-y","-f","concat","-safe","0","-i",lst,"-i",music2,
                "-map","0:v","-map","1:a","-c:v","libx264","-preset","medium","-crf","21",
                "-pix_fmt","yuv420p","-r","30","-c:a","aac","-b:a","96k","-shortest",OUT],
               check=True, capture_output=True, timeout=900)
print("OK", OUT, os.path.getsize(OUT))
