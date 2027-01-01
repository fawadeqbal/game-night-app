"""Draws the scene behind each round table and puts the table in it, as SVG in
an HTML page.

    python tools/art/coin_tables/scenes.py <folder with the tables>
"""

import pathlib
import random
import sys

R=random.Random(7)
W,H=346,410
C={'double_six':('#E0564B','#7a1620'),'snakes':('#5CBF74','#164A2A'),'carrom':('#E2AD62','#7a4212'),'kat':('#6F9BE0','#1B2C63'),'ludo':('#F9A648','#8f3413'),
 'free':('#56A57C','#1F5239'),'cafe':('#4CC27A','#1D7444'),'lantern':('#F0A04B','#9A4A12'),'marble':('#9FB0C8','#4A5873'),'emerald':('#2FD69A','#0B6B4F'),'diamond':('#7FDCFF','#1F6F99'),'emperor':('#FF9A4A','#8F1730'),
 'harbour':('#3FC1A8','#146E66'),'velvet':('#E2546F','#85173A'),'skyline':('#6F8CFF','#2F3FBD'),'sapphire':('#3FA9F5','#123E8C'),'golden':('#FFC94D','#A8620C'),'royal':('#B26CFF','#4A1D8F'),'tic_tac_toe':('#B98AF0','#43206F'),
 'rung':('#45BBA8','#0F4A48'),'call_break':('#EE6F9F','#6B1743'),'bluff':('#B9CC52','#485512')}
# The suits, in a box of 24, as in `boards.py`.
exec(next(part for part in pathlib.Path(__file__).with_name('boards.py').read_text().split('\n\n\n') if 'SIGNS = {' in part).split('CARDS =')[0])
def rect(x,y,w,h,f,o=1,r=0): return f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{r}" fill="{f}" opacity="{o}"/>'
def stars(n,ymax=150):
    return ''.join(f'<circle cx="{R.uniform(8,338):.0f}" cy="{R.uniform(8,ymax):.0f}" r="{R.uniform(.5,1.5):.1f}" fill="#fff" opacity="{R.uniform(.25,.85):.2f}"/>' for _ in range(n))
def scene(n,l,d):
    s=''
    def tree(x,y,k,c): return f'<rect x="{x-3*k}" y="{y-20*k}" width="{6*k}" height="{24*k}" fill="#5a3518"/><circle cx="{x}" cy="{y-44*k}" r="{26*k}" fill="{c}"/><circle cx="{x-16*k}" cy="{y-30*k}" r="{18*k}" fill="{c}"/><circle cx="{x+17*k}" cy="{y-31*k}" r="{17*k}" fill="{c}"/><circle cx="{x-7*k}" cy="{y-52*k}" r="{10*k}" fill="#fff" opacity=".13"/>'
    if n=='double_six':
        for i in range(-6,7): s+=f'<path d="M173 190L{173+i*66-16} -60H{173+i*66+16}Z" fill="#ffd9a0" opacity=".13"/>'
        def d(x,y,a,t,v):
            q=a*.27; ps={2:[(-q,-q),(q,q)],3:[(-q,-q),(0,0),(q,q)],4:[(-q,-q),(q,q),(-q,q),(q,-q)],5:[(-q,-q),(q,q),(-q,q),(q,-q),(0,0)]}[v]
            return f'<g transform="translate({x} {y}) rotate({t})" opacity=".9"><rect x="{-a/2}" y="{-a/2}" width="{a}" height="{a}" rx="{a*.2}" fill="#b3262e" stroke="#f08a78" stroke-width="1.500"/>'+''.join(f'<circle cx="{u}" cy="{w}" r="{a*.085}" fill="#ffd9a0"/>' for u,w in ps)+'</g>'
        s+=d(36,112,50,-18,5)+d(312,108,54,16,3)+d(96,98,26,24,2)+d(252,92,24,-20,4)+d(14,176,34,12,3)+d(336,180,36,-14,5)
    elif n=='snakes':
        s+='<circle cx="173" cy="112" r="46" fill="#f3f7b0" opacity=".85"/><circle cx="173" cy="112" r="70" fill="#f3f7b0" opacity=".16"/><path d="M0 160Q60 120 130 158T260 150T346 160V240H0Z" fill="#2b7d48"/>'
        def palm(x,y,k,t):
            g=f'<g transform="translate({x} {y}) scale({t*k} {k})"><path d="M-5 0Q4 -50 16 -96L22 -94Q12 -48 6 0Z" fill="#6b3f1c"/>'
            for a in(-160,-125,-80,-35,5,40): g+=f'<path transform="translate(19 -96) rotate({a})" d="M0 0Q26 -20 58 6Q28 6 0 0Z" fill="#15603a"/><path transform="translate(19 -96) rotate({a})" d="M0 0Q28 -12 58 6Q28 -2 0 0Z" fill="#2a9259"/>'
            return g+'</g>'
        s+=palm(22,212,1.1,1)+palm(326,212,1.1,-1)+palm(78,206,.7,-1)+palm(276,206,.7,1)
        for x in range(-6,350,22): s+=f'<path d="M{x} 212q-12 -26 -18 -30q14 4 20 22q2 -22 10 -34q0 20 -4 36q8 -14 20 -20q-12 14 -16 26z" fill="#0f5230"/>'
    elif n=='carrom':
        s+=rect(0,0,346,206,'#b06a2a')
        for x in range(3):
            c=29+x*144; arch=f'M{c-42} 210V114Q{c-42} 86 {c} 67Q{c+42} 86 {c+42} 114V210Z'
            s+=f'<path d="M{c-50} 210V112Q{c-50} 78 {c} 56Q{c+50} 78 {c+50} 112V210Z" fill="#6a3510"/><path d="{arch}" fill="#ffe2a0"/><clipPath id="a{x}"><path d="{arch}"/></clipPath><g clip-path="url(#a{x})">'
            for i in range(-6,14): s+=f'<path d="M{c-80+i*14} 50l160 160M{c+80-i*14} 50l-160 160" stroke="#8a4a18" stroke-width="2.500"/>'
            s+='</g>'
    elif n=='kat':
        s+=stars(30,120)+'<circle cx="276" cy="94" r="20" fill="#fff3c4"/><path d="M0 168L52 112L98 158L150 104L214 164L268 124L346 176V230H0Z" fill="#2c4690"/><path d="M52 112L68 128L56 126L46 132L38 127ZM150 104L170 123L156 121L146 130L134 121ZM268 124L284 135L270 134L258 139L254 134Z" fill="#dfe8ff"/>'
        for x,w,h in((24,62,46),(80,48,34),(262,48,36),(320,66,48)):
            s+=rect(x-w/2,208-h,w,h,'#d8b98c')+rect(x+w*.1,208-h,w*.4,h,'#b08d60')+rect(x-w/2-3,205-h,w+6,6,'#8a6a42',1,2)+f'<path d="M{x-7} 208v-16a7 8 0 0 1 14 0v16z" fill="#ffcf6b"/>'
    elif n=='ludo':
        c4=('#2fa84f','#f5c22b','#2f7be8','#e2343f')
        for i in range(-6,7): s+=f'<path d="M173 200L{173+i*66-16} -50H{173+i*66+16}Z" fill="#fff" opacity=".1"/>'
        for x,y,k,i in((30,112,1.1,0),(66,86,.8,3),(12,164,.8,2),(318,110,1.1,2),(282,84,.8,1),(336,166,.8,3),(108,92,.55,1),(238,92,.55,0)):
            s+=f'<g transform="translate({x} {y}) scale({k})"><path d="M0 28q-8 30 2 70" fill="none" stroke="#fff" stroke-opacity=".6" stroke-width="1.500"/><path d="M0 28C-26 10 -24 -26 0 -26S26 10 0 28Z" fill="{c4[i]}"/><path d="M-4 33L0 27L4 33Z" fill="{c4[i]}"/><ellipse cx="-8" cy="-12" rx="4" ry="8" fill="#fff" opacity=".45" transform="rotate(20 -8 -12)"/></g>'
    elif n=='tic_tac_toe':
        for i in range(-6,7): s+=f'<path d="M173 190L{173+i*66-16} -60H{173+i*66+16}Z" fill="#e9d4ff" opacity=".1"/>'
        for x,y,k,t,o in((34,118,1.05,-14,0),(312,112,1.1,16,1),(92,92,.58,20,1),(254,90,.58,-18,0),(14,182,.7,12,1),(334,184,.72,-12,0),(173,76,.42,8,0)):
            s+=f'<g transform="translate({x} {y}) rotate({t}) scale({k})" fill="none" stroke-width="13" stroke-linecap="round" opacity=".92">'+('<circle r="23" stroke="#2b79b8"/><circle r="23" stroke="#6fd0f5" cy="-3"/>' if o else '<path d="M-20 -17L20 23M20 -17L-20 23" stroke="#b8452a"/><path d="M-20 -20L20 20M20 -20L-20 20" stroke="#ff8f6b"/>')+'</g>'
    elif n=='rung':
        s+=stars(24,110)+'<circle cx="173" cy="44" r="18" fill="#fff3c4"/><circle cx="173" cy="44" r="32" fill="#fff3c4" opacity=".18"/>'
        for x,w,h in((34,92,104),(312,92,104)):
            y=208-h; s+=rect(x-w/2,y,w,h,'#12605a')+rect(x-w/2-4,y-7,w+8,8,'#1c8379',1,2)
            for i in range(5): s+=f'<path d="M{x-w/2+2+i*18.4} {y-7}v-7a7 7 0 0 1 14 0v7z" fill="#1c8379"/>'
            for yy in(y+14,y+58):
                for xx in(x-23,x+23): s+=f'<path d="M{xx-13} {yy+34}V{yy+14}Q{xx-13} {yy+2} {xx} {yy-4}Q{xx+13} {yy+2} {xx+13} {yy+14}V{yy+34}Z" fill="#ffd98a" opacity=".92"/><path d="M{xx} {yy-4}V{yy+34}M{xx-13} {yy+16}H{xx+13}" stroke="#12605a" stroke-width="2"/>'
        s+='<path d="M70 78Q173 112 276 78" fill="none" stroke="#fff" stroke-opacity=".5" stroke-width="1.5"/>'
        for i,k in enumerate('SHCD'):
            x=101+i*48; y=(94,103,103,94)[i]; s+=f'<circle cx="{x}" cy="{y}" r="22" fill="#ffe7a8" opacity=".25"/><g transform="translate({x-14} {y-12}) scale(1.17)"><path d="{SIGNS[k]}" fill="{("#0b2b2b","#e2343f")[k in "HD"]}" stroke="#ffe7b0" stroke-width="1.6"/></g>'
    elif n=='call_break':
        for i in range(-6,7): s+=f'<path d="M173 190L{173+i*66-16} -60H{173+i*66+16}Z" fill="#ffd9ea" opacity=".11"/>'
        for x,y,k,t in((36,112,3.1,-16),(310,112,3.1,16),(98,88,1.5,14),(250,88,1.5,-14),(12,184,1.9,10),(336,184,1.9,-10),(173,84,1.7,0)):
            s+=f'<g transform="translate({x} {y}) rotate({t}) scale({k}) translate(-12 -12)"><path d="{SIGNS["S"]}" fill="#2d0a20" transform="translate(0 1.4)"/><path d="{SIGNS["S"]}" fill="#4a1233" stroke="#ffb3cf" stroke-width="{2.2/k:.2f}"/></g>'
    elif n=='bluff':
        for i in range(-6,7): s+=f'<path d="M173 190L{173+i*66-16} -60H{173+i*66+16}Z" fill="#f6ffc4" opacity=".1"/>'
        for x,y,k,t in((40,122,1.15,-14),(308,120,1.15,12),(104,94,.62,16),(244,92,.62,-18)):
            s+=f'<g transform="translate({x} {y}) rotate({t}) scale({k})"><rect x="-25" y="-35" width="50" height="70" rx="6" fill="#fdf4df"/><rect x="-21" y="-31" width="42" height="62" rx="4" fill="#14566b"/><rect x="-17.5" y="-27.500" width="35" height="55" rx="2" fill="none" stroke="#e9c272" stroke-width="1.5"/><path d="M-8 -8a8 8 0 1 1 12 7q-4 2.500 -4 7" fill="none" stroke="#ffd34d" stroke-width="5" stroke-linecap="round"/><circle cy="15" r="3.4" fill="#ffd34d"/></g>'
        for x,y,k,f in((173,92,.95,1),(12,186,.7,1),(336,186,.7,-1)):
            s+=f'<g transform="translate({x} {y}) scale({k*f} {k})"><path d="M-30 -20H30a8 8 0 0 1 8 8V6a8 8 0 0 1 -8 8H0L-14 27V14H-30a8 8 0 0 1 -8 -8V-12a8 8 0 0 1 8 -8Z" fill="#fff8e2"/><circle cx="-15" cy="-3" r="4" fill="#5d6d17"/><circle cy="-3" r="4" fill="#5d6d17"/><circle cx="15" cy="-3" r="4" fill="#5d6d17"/></g>'
    elif n=='free':
        s+='<circle cx="292" cy="96" r="22" fill="#fff3c4"/><circle cx="292" cy="96" r="38" fill="#fff3c4" opacity=".2"/><path d="M0 170Q80 120 170 165T346 150V240H0Z" fill="#2c7a54"/>'
        for x,k in((26,1),(70,.7),(300,.9),(334,1.1)): s+=tree(x,206,k,'#1f6b45')
        s+='<path d="M-5 74Q90 118 173 80Q256 118 351 74" fill="none" stroke="#fff" stroke-opacity=".6" stroke-width="1.500"/>'
        for i in range(12):
            x=14+i*29; y=78+18*abs(__import__('math').sin((x)/173*3.1416)); s+=f'<path d="M{x-8} {y:.1f}h16l-8 17z" fill="{("#ffc94d","#ff7a6b","#7fdcff","#fff")[i%4]}"/>'
    elif n=='cafe':
        for x,k in((20,1.25),(326,1.25)): s+=tree(x,212,k,'#166b3c')
        s+=rect(58,92,230,120,'#f3e2c0')+rect(58,92,230,8,'#d9bf8e')
        for x in(72,222): s+=rect(x,130,52,50,'#1c5a48',1,4)+rect(x+4,134,20,42,'#ffe3a0',.95,2)+rect(x+28,134,20,42,'#ffe3a0',.95,2)
        for i in range(12): s+=f'<path d="M{47+i*21} 88h21v26a10.500 9 0 0 1 -21 0z" fill="{("#fff8ea","#e4574f")[i%2]}"/>'
        s+=rect(47,84,252,6,'#b93f38',1,3)
    elif n=='lantern':
        for x in range(-10,350,45): s+=rect(x,60,3,150,'#5e2808',.7)
        s+=rect(0,176,346,4,'#5e2808',.7)+rect(0,118,346,3,'#5e2808',.5)
        for x,y,k in((36,96,1),(98,84,.75),(173,76,.6),(248,84,.75),(310,96,1)):
            s+=f'<g transform="translate({x} {y}) scale({k})"><path d="M0 -110V-22" stroke="#3a1804" stroke-width="2"/><circle r="52" fill="#ffd27a" opacity=".2"/><ellipse rx="27" ry="22" fill="#e2392b"/><ellipse rx="17" ry="22" fill="#f56a3c"/><ellipse rx="7" ry="22" fill="#ffd27a"/><rect x="-12" y="-26" width="24" height="7" rx="2" fill="#ffc94d"/><rect x="-12" y="19" width="24" height="7" rx="2" fill="#ffc94d"/><path d="M-5 26v16M0 26v20M5 26v16" stroke="#ffc94d" stroke-width="2"/></g>'
    elif n=='marble':
        s+='<path d="M20 118L173 74L326 118Z" fill="#eef2f8"/><path d="M62 112L173 82L284 112Z" fill="#b9c5d8"/>'+rect(14,117,318,11,'#f8fafd')+rect(14,128,318,4,'#a9b6cb')
        for x in(24,70,116,206,252,298):
            s+=rect(x,132,26,74,'#e3e9f2')+rect(x+15,132,11,74,'#b4c0d3')+''.join(rect(x+3+j*6,138,1.6,64,'#93a1b8',.8) for j in range(4))+rect(x-3,130,32,6,'#fff',1,2)
        s+=rect(8,200,330,8,'#dfe5ef')
    elif n=='emerald':
        s+=stars(22,120)
        for x,w,h in((30,44,92),(316,44,92),(92,40,72),(254,40,72),(173,84,100)):
            y=208-h; s+=rect(x-w/2,y,w,h,'#0d8a66')+rect(x+w*.12,y,w*.38,h,'#08694d')+f'<path d="M{x-w*.6} {y}L{x} {y-w*.95}L{x+w*.6} {y}Z" fill="#ffd36a"/><path d="M{x} {y-w*.95}L{x+w*.6} {y}H{x}Z" fill="#c78a22"/><path d="M{x} {y-w*.95}v-14" stroke="#ffe9b0" stroke-width="2"/><path d="M{x+1} {y-w*.95-14}l13 5l-13 5z" fill="#ff7a6b"/>'
            for yy in range(int(y)+10,200,20): s+=rect(x-w*.28,yy,6,10,'#ffe9a0',.9,3)+rect(x+w*.14,yy,6,10,'#ffe9a0',.9,3)
    elif n=='diamond':
        for i in range(-6,7): s+=f'<path d="M173 150L{173+i*62-13} -40H{173+i*62+13}Z" fill="#fff" opacity=".1"/>'
        def dia(x,y,k): return f'<g transform="translate({x} {y}) scale({k})"><path d="M-30 -20H30L50 2L0 56L-50 2Z" fill="#c9f1ff"/><path d="M-30 -20L-18 2H-50Z" fill="#eafaff"/><path d="M30 -20L18 2H50Z" fill="#8fd6f5"/><path d="M-30 -20H30L18 2H-18Z" fill="#fff"/><path d="M-18 2H18L0 56Z" fill="#a8e4fb"/><path d="M18 2H50L0 56Z" fill="#5fb6e0"/></g>'
        s+=dia(46,128,.95)+dia(300,128,.95)+dia(108,104,.5)+dia(238,104,.5)+dia(14,188,.5)+dia(332,188,.5)
        for x,y,k in((78,92,1),(268,90,1.2),(150,88,.7),(205,92,.8),(20,90,.9)): s+=f'<path transform="translate({x} {y}) scale({k})" d="M0 -9L2 -2L9 0L2 2L0 9L-2 2L-9 0L-2 -2Z" fill="#fff"/>'
    elif n=='emperor':
        s+='<circle cx="173" cy="128" r="62" fill="#ffd27a"/><circle cx="173" cy="128" r="84" fill="#ffd27a" opacity=".2"/>'
        def roof(x,y,w): return f'<path d="M{x-w/2-12} {y+4}Q{x-w/2+6} {y} {x-w*.26} {y-20}H{x+w*.26}Q{x+w/2-6} {y} {x+w/2+12} {y+4}Q{x+w/2-4} {y+11} {x} {y+9}Q{x-w/2+4} {y+11} {x-w/2-12} {y+4}Z" fill="#5a0d1f"/><path d="M{x-w/2-12} {y+4}Q{x-w/2+4} {y+11} {x} {y+9}Q{x+w/2-4} {y+11} {x+w/2+12} {y+4}" fill="none" stroke="#ffc94d" stroke-width="2.500"/>'
        for x,k in((46,1),(300,1)):
            for y,w in((112,44),(144,60),(178,78)): s+=rect(x-w*.36,y+6,w*.72,30,'#a51f34')+rect(x-4,y+13,8,14,'#ffd98a',1,2)+roof(x,y,w)
            s+=f'<path d="M{x} 92V74" stroke="#ffc94d" stroke-width="3"/><circle cx="{x}" cy="74" r="4" fill="#ffe08a"/>'
        for x,y,k in((110,176,1),(240,186,.9),(173,100,.7)): s+=f'<path transform="translate({x} {y}) scale({k})" d="M-34 8a9 9 0 0 1 4 -17a14 14 0 0 1 26 -5a12 12 0 0 1 22 5a9 9 0 0 1 14 17z" fill="#fff1dc" opacity=".8"/>'
    elif n=='skyline':
        s+=stars(26,110)+'<circle cx="288" cy="86" r="20" fill="#ffe9b8"/><circle cx="288" cy="86" r="34" fill="#ffe9b8" opacity=".18"/>'
        for lay,(col,lo,hi,op) in enumerate((('#7f97ff',70,120,.45),('#16206e',45,100,.95))):
            x=-8
            while x<350:
                w=R.uniform(22,38); h=R.uniform(lo,hi); y=205-h; s+=rect(x,y,w,h+60,col,op,2)
                if lay:
                    if R.random()<.35: s+=rect(x+w/2-1,y-14,2,14,col)
                    for yy in range(int(y)+7,205,9):
                        for xx in range(int(x)+5,int(x+w)-5,7):
                            if R.random()<.5: s+=rect(xx,yy,3,4,'#ffd98a',R.choice((.9,.6,.35)))
                x+=w+R.uniform(1,4)
    elif n=='harbour':
        s+='<circle cx="80" cy="104" r="24" fill="#fff3c4"/><circle cx="80" cy="104" r="42" fill="#fff3c4" opacity=".2"/>'
        s+='<path d="M0 170Q60 130 120 160T250 145T346 165V240H0Z" fill="#0d5c57" opacity=".55"/>'
        s+='<path d="M0 182H346V260H0Z" fill="#0b4d52"/>'
        for i in range(16): s+=rect(R.uniform(0,320),R.uniform(188,225),R.uniform(14,40),1.6,'#bff5ea',.35,1)
        s+='<path d="M272 182L278 98H296L302 182Z" fill="#fff6e6"/><path d="M275.500 140H298.500L300 158H274Z" fill="#e4574f"/><path d="M277.500 104H296.500L297.500 118H276.500Z" fill="#e4574f"/>'+rect(276,84,22,14,'#ffd76a')+'<path d="M273 84L287 72L301 84Z" fill="#123b3f"/><path d="M298 86L346 66V110L298 96Z" fill="#ffe9a0" opacity=".35"/><path d="M276 86L160 60V116L276 96Z" fill="#ffe9a0" opacity=".22"/>'
        for x,k in((150,1),(205,.7),(32,.75)): s+=f'<g transform="translate({x} 186) scale({k})"><path d="M-20 0H22L14 9H-13Z" fill="#7a3a1c"/><path d="M0 -4V-52L24 -6Z" fill="#fff"/><path d="M-3 -4V-42L-19 -6Z" fill="#ffe0b0"/></g>'
    elif n=='velvet':
        for i in range(13):
            x=i*28-9; s+=f'<path d="M{x} 0H{x+28}V260H{x}Z" fill="url(#fold)"/>'
        for i in range(4):
            x=i*92-11; s+=f'<path d="M{x} 88H{x+92}Q{x+46} 158 {x} 88Z" fill="#a31c42" stroke="#ffc94d" stroke-width="3"/><path d="M{x+12} 92Q{x+46} 134 {x+80} 92" fill="none" stroke="#e8647f" stroke-width="2" opacity=".5"/>'
            s+=f'<path d="M{x} 86v26" stroke="#ffc94d" stroke-width="5" stroke-linecap="round"/><circle cx="{x}" cy="88" r="6" fill="#ffdf8a"/>'
    elif n=='sapphire':
        s+=stars(22,120)
        for x,h,w,t in((14,130,30,-12),(52,96,26,-5),(92,70,20,4),(258,72,20,-4),(296,104,28,6),(336,136,32,12)):
            s+=f'<g transform="translate({x} 225) rotate({t})"><path d="M{-w} 0V{-h}L0 {-h-w}V0Z" fill="#9fdcff" opacity=".85"/><path d="M0 0V{-h-w}L{w} {-h}V0Z" fill="#2f86e0" opacity=".95"/><path d="M{-w*.35} 0V{-h*.95}L0 {-h-w}L{w*.35} {-h*.95}V0Z" fill="#5db8ff" opacity=".9"/><path d="M{-w*.75} {-h*.2}V{-h*.9}" stroke="#fff" stroke-width="2" opacity=".7"/></g>'
    elif n=='golden':
        for x,t in((60,18),(130,8),(216,-8),(286,-18)): s+=f'<path d="M{x-5} 20L{x-46} 240H{x+46}L{x+5} 20Z" transform="rotate({t} {x} 20)" fill="#fff0b0" opacity=".16"/>'
        s+='<path d="M0 205V128Q173 62 346 128V205Z" fill="#7a3f06"/><path d="M0 128Q173 62 346 128V138Q173 72 0 138Z" fill="#ffd977"/>'
        for i in range(12):
            x=12+i*29; y=128-28*(1-((x-173)/173)**2)+16; s+=f'<path d="M{x-9} 215V{y+12}a9 10 0 0 1 18 0V215Z" fill="#3a1a03"/><path d="M{x-9} 215V{y+12}a9 10 0 0 1 18 0V215" fill="none" stroke="#e8a63a" stroke-width="2"/>'
        for x in(40,173,306): 
            y=128-32*(1-((x-173)/173)**2); s+=f'<path d="M{x} {y+4}V{y-26}" stroke="#ffe9b0" stroke-width="2"/><path d="M{x+1} {y-26}q10 -5 20 0v13q-10 -5 -20 0z" fill="#d8322f"/>'
    else:
        s+=stars(30,130)
        def dome(x,y,w,h,c):
            return rect(x-w*.42,y,w*.84,120,c)+f'<path d="M{x-w/2} {y}C{x-w*.72} {y-h*.5} {x-w*.12} {y-h*.72} {x} {y-h}C{x+w*.12} {y-h*.72} {x+w*.72} {y-h*.5} {x+w/2} {y}Z" fill="url(#dome)"/><path d="M{x} {y-h}v-12" stroke="#ffe08a" stroke-width="2.500"/><circle cx="{x}" cy="{y-h-13}" r="3" fill="#ffe08a"/>'+rect(x-w*.5,y-2,w,5,'#ffd36a')+f'<path d="M{x-w*.16} {y+60}V{y+28}a{w*.16} {w*.18} 0 0 1 {w*.32} 0V{y+60}Z" fill="#ffd98a" opacity=".85"/>'
        for a in((36,142,44,46),(310,142,44,46),(104,130,50,52),(242,130,50,52)): s+=dome(*a,'#5a2a9e')
        s+=dome(173,126,80,58,'#6b35b5')
    return s
def card(n):
    l,d=C[n]
    return f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><defs>
<linearGradient id="bg" x2="0" y2="1"><stop stop-color="{d}"/><stop offset=".42" stop-color="{l}"/><stop offset=".62" stop-color="{d}"/><stop offset="1" stop-color="{d}"/></linearGradient>
<linearGradient id="top" x2="0" y2="1"><stop stop-color="#0a0714" stop-opacity=".6"/><stop offset=".2" stop-color="#0a0714" stop-opacity=".2"/><stop offset=".3" stop-color="#0a0714" stop-opacity="0"/><stop offset=".62" stop-color="#0a0714" stop-opacity=".12"/><stop offset="1" stop-color="#0a0714" stop-opacity=".62"/></linearGradient>
<radialGradient id="floor" cx=".5" cy="0" r="1"><stop stop-color="{l}"/><stop offset="1" stop-color="{d}"/></radialGradient>
<linearGradient id="fold"><stop stop-color="#6d0f2e"/><stop offset=".45" stop-color="#c93559"/><stop offset="1" stop-color="#5a0a25"/></linearGradient>
<linearGradient id="dome" x2="1"><stop stop-color="#ffe9a8"/><stop offset=".5" stop-color="#e9a92f"/><stop offset="1" stop-color="#8f5b12"/></linearGradient>
<filter id="b"><feGaussianBlur stdDeviation="9"/></filter></defs>
<rect width="{W}" height="{H}" fill="url(#bg)"/>{scene(n,l,d)}
<path d="M0 205H{W}V{H}H0Z" fill="url(#floor)"/><path d="M0 205H{W}" stroke="#fff" stroke-opacity=".25" stroke-width="1.500"/>
<rect width="{W}" height="{H}" fill="url(#top)"/>
<ellipse cx="173" cy="348" rx="140" ry="26" fill="#000" opacity=".55" filter="url(#b)"/>
<image href="{n}.png" x="16" y="100" width="314" height="{314*.88:.0f}"/></svg>'''
OUT = pathlib.Path(sys.argv[1])
for n in C: (OUT / f'{n}.html').write_text(f'<body style="margin:0">{card(n)}')
