"""Gera os layouts SVG (importáveis no Figma). Uso: python3 gerar_svgs.py <pasta_dos_renders>"""
import base64, io, json, os, sys
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=sys.argv[1]
G,P,C,V,O,T,S="#151720","#222530","#3CE6FF","#965AFF","#DEB869","#F5FAFF","#969CB2"
def rect(x,y,w,h,fill=P,r=10,stroke=None,extra=""):
    st=f' stroke="{stroke}" stroke-width="2"' if stroke else ""
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"{st} {extra}/>'
def text(x,y,s,size=16,fill=T,weight=400,anchor="start",sp=0):
    return f'<text x="{x}" y="{y}" font-family="Montserrat, sans-serif" font-size="{size}" font-weight="{weight}" fill="{fill}" text-anchor="{anchor}" letter-spacing="{sp}">{s}</text>'
def group(name,*c): return f'<g id="{name}">'+"".join(c)+"</g>"
def img(path,x,y,w,h):
    b=io.BytesIO(); Image.open(path).convert("RGB").save(b,"JPEG",quality=82)
    return f'<image x="{x}" y="{y}" width="{w}" height="{h}" preserveAspectRatio="xMidYMid slice" href="data:image/jpeg;base64,{base64.b64encode(b.getvalue()).decode()}"/>'
def icon(kind,cx,cy,k=1):
    c=lambda r,col,f="none": f'<circle cx="{cx}" cy="{cy}" r="{r*k}" fill="{f}" stroke="{col}" stroke-width="{3*k}"/>'
    if kind=="Pulse": return group("icone-pulso",c(6,T,T),c(14,C),c(22,V))
    if kind=="Charge": return group("icone-carga",f'<g transform="rotate(45 {cx} {cy})">'+rect(cx-16*k,cy-16*k,32*k,32*k,"none",2,C)+rect(cx-7*k,cy-7*k,14*k,14*k,O,1)+"</g>")
    return group("icone-nova",*[f'<rect x="{cx-25*k}" y="{cy-3*k}" width="{50*k}" height="{6*k}" rx="{3*k}" fill="{V if i%2==0 else C}" transform="rotate({i*45} {cx} {cy})"/>' for i in range(4)],c(8,T,T))
AB=[("Pulse","Pulso","Q",8,0.55,"Sequência de três pulsos."),("Charge","Carga Astral","E",28,3,"Segure para concentrar, solte para liberar."),("Special","Nova Interior","R",65,14,"Manifestação especial cinematográfica.")]
def slot(a,x,y,state="pronto"):
    k,name,key,cost,cd,_=a
    o=[rect(x,y,100,88,P,8,C if state=="pronto" else P),icon(k,x+50,y+38),text(x+9,y+18,key,13,O,900),text(x+50,y+80,name,11,T,700,"middle")]
    if state=="recarga": o+=[rect(x,y+30,100,58,"#000",8,extra='opacity="0.5"'),text(x+50,y+50,"2",24,T,900,"middle")]
    return group(f"slot/{name}/{state}",*o)
def hud(x,y,k=1):
    return group("hud/painel",f'<g transform="translate({x} {y}) scale({k})">',rect(0,0,360,150,G,10,V),text(16,26,"PULSO ASTRAL",18,O,900),text(344,26,"72 / 100",14,C,700,"end"),
        rect(16,34,328,8,P,4),rect(16,34,236,8,"url(#energia)",4),slot(AB[0],16,52),slot(AB[1],130,52,"recarga"),slot(AB[2],244,52),"</g>")
def doc(name,w,h,*c):
    d=(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs><linearGradient id="energia"><stop stop-color="{V}"/><stop offset="1" stop-color="{C}"/></linearGradient></defs>'
       +rect(0,0,w,h,"#0E0F17",0)+"".join(c)+"</svg>")
    open(os.path.join(HERE,name),"w").write(d)
def button(x,y,w,h,label,fill=V,size=20): return group("botao/"+label,rect(x,y,w,h,fill,8),text(x+w/2,y+h/2+size*0.36,label,size,T,700,"middle"))

doc("01_selecao_1920x1080.svg",1920,1080,
    group("cartao",rect(280,180,1360,720,G,20,V),rect(312,212,620,656,P,14),img(os.path.join(SRC,"luva.png"),312,230,620,620),
    text(990,270,"ESTILO 01",24,C,700,sp=6),text(984,370,"PULSO",96,T,900),text(984,466,"ASTRAL",96,T,900),
    text(990,540,"Uma luva-foco que converte vontade",28,S),text(990,578,"em pulsos de energia expressiva.",28,S),
    *[icon(a[0],1030+i*200,660,1.4)+text(1030+i*200,730,f"{a[2]} · {a[1]}",20,O,700,"middle") for i,a in enumerate(AB)],
    button(990,770,600,80,"EQUIPAR",V,32)))
rows=[group("linha/"+a[1],rect(510,270+i*190,900,160,P,14),icon(a[0],600,350+i*190,1.8),text(690,326+i*190,f"{a[1]}  [{a[2]}]",32,C,700),
      text(690,370+i*190,a[5],24,S),text(690,408+i*190,f"Custo {a[3]}  •  Recarga {a[4]}s",22,O,700)) for i,a in enumerate(AB)]
doc("02_habilidades_1920x1080.svg",1920,1080,rect(470,150,980,730,G,20,C),text(960,226,"HABILIDADES",44,O,900,"middle",4),*rows)
menu=["Habilidades [H]","Demonstração [C]","Rever despertar","Qualidade: Alta","Guardar luva [G]"]
doc("03_hud_1920x1080.svg",1920,1080,hud(690,840,1.5),*[button(1650,330+i*66,250,52,m,P,18) for i,m in enumerate(menu)],
    group("feedback",text(960,810,"Nova Interior em recarga",26,O,700,"middle")))
doc("03_hud_mobile_844x390.svg",844,390,hud(303,295,0.66),*[button(712,70+i*34,124,28,m,P,10) for i,m in enumerate(menu)])
shots=json.load(open(os.path.join(SRC,"shots.json")))
c=[text(60,70,"STORYBOARD — PULSO ASTRAL",40,O,900)]; y=120
for key,title in (("Despertar","1 · Despertar"),("Demonstracao","2 · Demonstração"),("Especial","3 · Nova Interior")):
    ss=[s for s in shots if s["scene"]==key]
    c.append(text(60,y,f'{title}  —  {sum(s["time"] for s in ss):.1f}s + 0,45s de retorno',28,C,700))
    for i,s in enumerate(ss):
        x=60+i*408; tr="Corte seco" if s["cut"] else ("Fusão da câmera do jogador" if i==0 else "Movimento contínuo")
        c.append(group(f'quadro/{key}/{i+1}',rect(x-4,y+16,392,224,V,6),img(os.path.join(SRC,s["file"]),x,y+20,384,216),
            text(x,y+264,f'{i+1}. {s["time"]}s · alvo: {dict(hand="luva",head="rosto",body="corpo")[s["look"]]}',18,T,700),
            text(x,y+290,tr,16,S),text(x,y+314,s["text"],16,O,700)))
    y+=390
doc("04_storyboard.svg",2160,1300,*c)
doc("00_tokens.svg",1200,620,text(60,80,"TOKENS",40,O,900),
    *[rect(60+i*180,120,160,120,col,12,S)+text(60+i*180,270,n,18,T,700)+text(60+i*180,296,col,16,S) for i,(n,col) in enumerate([("Grafite",G),("Painel",P),("Ciano",C),("Violeta",V),("Ouro",O),("Texto",T)])],
    text(60,370,"Título 44 · Montserrat Black",44,T,900),text(60,420,"Destaque 20 · Montserrat Bold",20,C,700),text(60,456,"Corpo 15 · Montserrat Regular",15,S),
    text(60,510,"Espaçamentos: 6 · 12 · 16 · 24 · 32   |   Raios: 8 (botão) · 10 (painel)",18,T),button(60,540,240,52,"EQUIPAR"),button(320,540,240,52,"Secundário",P))
