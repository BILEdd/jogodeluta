#!/usr/bin/env python3
"""Telas do menu (roblox-ui-maker, preset stud fosco). Uso: python3 build.py
ÍCONES: tracejados = vaga para o pacote de ícones licenciado do grupo. Não desenhar ícones."""
import html, os
HERE=os.path.dirname(os.path.abspath(__file__))
def T(t,size,cls='s',name=None):
    e=html.escape(t,quote=True); n=f" data-n='{name}'" if name else ''
    return f"<span class='ot {cls}' data-t='{e}'{n} style='font-size:{size}px'>{e}</span>"
def at(x,y,w,h,inner='',cls='',name=None,center=True,style=''):
    n=f" data-n='{name}'" if name else ''
    c='display:flex;align-items:center;justify-content:center;' if center else ''
    return f"<div class='abs {cls}'{n} style='left:{x}px;top:{y}px;width:{w}px;height:{h}px;{c}{style}'>{inner}</div>"
def plate(x,y,w,h,cor,label='',name=None,extra=''):
    n=f" data-n='{name}'" if name else ''
    return f"<div class='plate c-{cor}'{n} style='left:{x}px;top:{y}px;width:{w}px;height:{h}px;{extra}'><div class='lbl'>{label}</div></div>"
def ico(x,y,s): return f"<div class='ico' style='left:{x}px;top:{y}px;width:{s}px;height:{s}px'>ícone</div>"
def slot(x,y,s,key,nome=None,cd=None):
    if nome is None:
        return f"<div class='vazio' style='left:{x}px;top:{y}px;width:{s}px;height:{s}px'></div>"+at(x+8,y+6,40,34,T(key,28))+at(x,y+s/2-20,s,40,T('em breve',24,'xs'))
    o=plate(x,y,s,s,'slot',name='Slot'+key)+ico(x+s/2-34,y+28,68)+at(x+8,y+6,40,34,T(key,28))+at(x,y+s-44,s,36,T(nome,24,'xs'))
    if cd: o+=at(x+6,y+6,s-12,s-12,T(cd,54,'l'),style='background:rgba(0,0,0,.6);border-radius:16px')
    return o
def hotbar(x,y,k=1.0,cd=None):
    o="<div class='glass' style='left:0;top:0;width:700px;height:234px'></div>"
    o+=at(22,12,300,36,T('PULSO ASTRAL',30),center=False)+at(478,12,200,36,T('100 / 100',24,'xs'),style='justify-content:flex-end')
    o+=f"<div class='bar' data-n='Energia' style='left:22px;top:54px;width:656px;height:16px'><i data-n='F' style='width:78%;background:var(--gold)'></i></div>"
    for i,(key,nome) in enumerate((('E','Punho Eco'),('R','Rajada'),('V',None),('B',None))):
        o+=slot(22+i*168,82,144,key,nome,cd if key=='R' else None)
    return f"<div class='abs' data-g='Hotbar' data-a='B' style='left:{x}px;top:{y}px;width:700px;height:234px;transform:scale({k});transform-origin:0 0'>{o}</div>"
def dicas(y,size=26):
    o=''
    for i,(key,txt,w) in enumerate((('CLIQUE','Combo',116),('Q','Investida',52),('F','Defesa',52))):
        x=960-390+i*280
        o+=plate(x,y,w,48,'areia',T(key,22,'xs'))+at(x+w+10,y,170,48,T(txt,size,'xs',name=key),center=False,style='display:flex;align-items:center')
    return o
def menu():
    o=''
    for i,t in enumerate(('Controles  H','Demonstração  C','Despertar','Qualidade: Alta','Guardar  G')):
        o+=plate(1590,300+i*88,306,72,'tijolo' if i==4 else 'slot',T(t,28))
    return o
def hud(cd=None): return "<div class='world'></div>"+hotbar(610,770,cd=cd)+dicas(1016)+menu()
def hud_phone():
    o="<div class='world'></div>"+hotbar(470,830,k=1.0)
    for i,t in enumerate(('Combo','Investida','Defesa')):
        o+=plate(1650-i*20,560-i*140,210,116,'areia' if i==0 else 'slot',T(t,36),name=t)
    return o+plate(24,300,260,100,'slot',T('Menu',40))
def controles():
    o="<div class='world'></div><div class='panel' data-n='Panel' style='left:560px;top:170px;width:800px;height:720px'></div>"
    o+=plate(553,163,800,104,'areia',T('CONTROLES',54,'l'))+plate(1286,178,74,74,'tijolo',T('X',44),name='CloseButton')
    for i,(k,n,d) in enumerate((('CLIQUE','Combo','Segure para encadear 4 golpes'),('Q','Investida','Avança na direção em que você anda'),('F','Defesa','Segure: reduz o dano pela frente'),('E','Punho Eco','Segure e solte'),('R','Rajada','Sequência de socos'),('V / B','Em breve','Novas habilidades'))):
        y=290+i*96
        o+=f"<div class='abs' style='left:590px;top:{y}px;width:740px;height:84px;background:rgba(0,0,0,.35);border-radius:16px'></div>"
        o+=plate(604,y+12,150,60,'slot',T(k,26))+at(774,y+8,540,40,T(n,32),center=False)+at(774,y+48,540,30,T(d,26,'xs'),center=False)
    return o
def selecao():
    o="<div class='world'></div><div class='panel' data-n='Panel' style='left:360px;top:190px;width:1200px;height:700px'></div>"
    o+=plate(353,183,1200,104,'areia',T('ESCOLHA SEU ESTILO',50,'l'))+plate(1486,198,74,74,'tijolo',T('X',44),name='CloseButton')
    o+=at(400,320,520,530,T('modelo 3D da luva (ViewportFrame)',26,'xs'),style='background:rgba(0,0,0,.4);border-radius:22px')
    o+=at(970,330,540,90,T('PULSO ASTRAL',62,'l'),center=False)
    for i,l in enumerate(('Manoplas de combate que','convertem vontade em impacto.')): o+=at(970,440+i*44,560,40,T(l,30,'xs'),center=False)
    o+=at(970,570,560,40,T('Clique: combo  •  Q  •  F  •  E  •  R',28,'xs'),center=False)
    return o+plate(970,720,540,120,'tijolo',T('EQUIPAR',56,'l'),name='EquipButton')
def estados():
    o="<div class='world'></div>"
    for i,(lbl,args) in enumerate((('Pronta',('E','Punho Eco')),('Em recarga',('R','Rajada','9')),('Vaga livre',('V',None)))):
        x=480+i*360; o+=slot(x,330,240,*args)+at(x,600,240,50,T(lbl,34))
    return o
JS="<script>function f(){var s=Math.min(innerWidth/1920,innerHeight/1080);document.getElementById('wrap').style.transform='scale('+s+')'}f();onresize=f</script>"
PAGES=[('hud','HUD no PC',lambda:hud()),('hud_recarga','HUD em recarga',lambda:hud('9')),('hud_phone','Celular',hud_phone),('controles','Controles',controles),('selecao','Seleção de estilo',selecao),('states','Estados das vagas',estados)]
for n,title,fn in PAGES:
    open(f'{HERE}/{n}.html','w').write(f"<!doctype html><html><head><meta charset='utf-8'><title>{title}</title><link href='https://fonts.googleapis.com/css2?family=Montserrat:wght@700;800&family=Source+Sans+3:wght@700&display=block' rel='stylesheet'><link rel='stylesheet' href='kit.css'><link rel='stylesheet' href='styles/stud.css'><link rel='stylesheet' href='style.css'></head><body><div id='wrap'><div id='stage'>{fn()}</div></div>{JS}</body></html>")
open(f'{HERE}/index.html','w').write("<meta charset='utf-8'><body style='background:#1a1917;color:#eee;font-family:sans-serif'><h2>Telas do menu</h2>"+''.join(f"<p><a style='color:#d8c295;font-size:22px' href='{n}.html'>{t}</a></p>" for n,t,_ in PAGES))
