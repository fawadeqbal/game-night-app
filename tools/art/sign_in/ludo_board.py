"""The Ludo board of the sign-in page, seen straight from above, as an SVG:
`python3 ludo_board.py out.svg`."""

import math
import sys

Y,B,G,R='#E9A91C','#1F5FAE','#1E8A47','#C4262E'
dk={Y:'#8f5f06',B:'#0c2c5c',G:'#0a4a22',R:'#650d12'}; lt={Y:'#ffdc7a',B:'#7db4f2',G:'#74d694',R:'#ff8a86'}
INK='#3a2a1c';PAPER='#F4E8CF'
o=[]
a=o.append
a('''<svg xmlns="http://www.w3.org/2000/svg" viewBox="-1.1 -1.1 17.2 17.2" width="1376" height="1376"><defs>
<filter id="wood" x="0" y="0" width="1" height="1"><feTurbulence type="fractalNoise" baseFrequency=".22 7" numOctaves="4" seed="8"/><feColorMatrix values="0 0 0 0 .16  0 0 0 0 .07  0 0 0 0 .02  1.9 0 0 0 -.62"/></filter>
<filter id="woodv" x="0" y="0" width="1" height="1"><feTurbulence type="fractalNoise" baseFrequency="7 .22" numOctaves="4" seed="5"/><feColorMatrix values="0 0 0 0 .16  0 0 0 0 .07  0 0 0 0 .02  1.9 0 0 0 -.62"/></filter>
<filter id="grain" x="0" y="0" width="1" height="1"><feTurbulence type="fractalNoise" baseFrequency=".3 8" numOctaves="3" seed="3"/><feColorMatrix values="0 0 0 0 .22  0 0 0 0 .12  0 0 0 0 .04  .95 0 0 0 -.36"/></filter>
<filter id="wear" x="0" y="0" width="1" height="1"><feTurbulence type="fractalNoise" baseFrequency="14" numOctaves="2" seed="4"/><feColorMatrix values="0 0 0 0 1  0 0 0 0 .95  0 0 0 0 .85  .7 0 0 0 -.33"/></filter>
<filter id="b1" x="-.5" y="-.5" width="2" height="2"><feGaussianBlur stdDeviation=".12"/></filter><filter id="b2" x="-.2" y="-.2" width="1.4" height="1.4"><feGaussianBlur stdDeviation=".3"/></filter>
<linearGradient id="fr" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#9a6236"/><stop offset=".5" stop-color="#7a4822"/><stop offset="1" stop-color="#56300f"/></linearGradient>
<radialGradient id="lamp" cx=".35" cy=".22" r=".95"><stop offset="0" stop-color="#fff3d6" stop-opacity=".26"/><stop offset=".5" stop-color="#fff3d6" stop-opacity="0"/><stop offset="1" stop-color="#160800" stop-opacity=".34"/></radialGradient>
<clipPath id="fc"><rect x="-1.1" y="-1.1" width="17.2" height="17.2" rx=".75"/></clipPath>''')
for i,c in enumerate([Y,B,G,R]):
  a(f'<radialGradient id="p{i}" cx=".36" cy=".3" r=".8"><stop offset="0" stop-color="{lt[c]}"/><stop offset=".42" stop-color="{c}"/><stop offset="1" stop-color="{dk[c]}"/></radialGradient>')
a('</defs><g clip-path="url(#fc)"><rect x="-1.1" y="-1.1" width="17.2" height="17.2" fill="url(#fr)"/>')
a('<rect x="-1.1" y="-1.1" width="17.2" height="17.2" filter="url(#wood)"/>')
for s in ('M-1.1-1.1L0 0V15L-1.1 16.1z','M16.1-1.1L15 0V15L16.1 16.1z'):
  i='L' if s[1:5]=='-1.1' else 'Q'
  a(f'<clipPath id="s{i}"><path d="{s}"/></clipPath><g clip-path="url(#s{i})"><rect x="-1.1" y="-1.1" width="17.2" height="17.2" fill="url(#fr)"/><rect x="-1.1" y="-1.1" width="17.2" height="17.2" filter="url(#woodv)"/></g>')
a('<path d="M-1.1-1.1L0 0M16.1-1.1L15 0M-1.1 16.1L0 15M16.1 16.1L15 15" stroke="#2a1405" stroke-width=".05" opacity=".8"/>')
a('<rect x="-1.03" y="-1.03" width="17.06" height="17.06" rx=".7" fill="none" stroke="#e0a873" stroke-width=".07" opacity=".55"/>')
a('<rect x="-.14" y="-.14" width="15.28" height="15.28" rx=".1" fill="#1d0e04"/>')
a(f'</g><clipPath id="k"><rect width="15" height="15"/></clipPath><g clip-path="url(#k)"><rect width="15" height="15" fill="{PAPER}"/>')
col={}
for i in range(1,6): col[(7,i)]=B;col[(14-i,7)]=R;col[(7,14-i)]=G;col[(i,7)]=Y
st={(1,6):Y,(8,1):B,(13,8):R,(6,13):G};col|=st
for c in range(15):
  for r in range(15):
    if (6<=c<=8)!=(6<=r<=8): a(f'<rect x="{c}" y="{r}" width="1" height="1" fill="{col.get((c,r),PAPER)}" stroke="{INK}" stroke-width=".045"/>')
def star(c,r,f,line):
  p=' '.join(f'{c+.5+q*math.sin(i*math.pi/5):.3f},{r+.53-q*math.cos(i*math.pi/5):.3f}' for i in range(10) for q in [.36 if i%2==0 else .15])
  a(f'<polygon points="{p}" fill="{f}" stroke="{line}" stroke-width=".04" stroke-linejoin="round"/>')
for (c,r) in st: star(c,r,PAPER,INK)
for (c,r) in [(6,2),(12,6),(8,12),(2,8)]: star(c,r,'none',INK)
H=[(0,0,Y,(1,2,3)),(9,0,B,(0,1,3)),(0,9,G,(0,1,3)),(9,9,R,(0,1))]
for x,y,f,n in H:
  a(f'<rect x="{x}" y="{y}" width="6" height="6" fill="{f}" stroke="{INK}" stroke-width=".07"/><rect x="{x+.28}" y="{y+.28}" width="5.44" height="5.44" fill="none" stroke="{PAPER}" stroke-width=".06" opacity=".8"/>')
  a(f'<circle cx="{x+3}" cy="{y+3}" r="2.3" fill="{PAPER}" stroke="{INK}" stroke-width=".06"/><circle cx="{x+3}" cy="{y+3}" r="2.12" fill="none" stroke="{f}" stroke-width=".08"/>')
  for i in range(4): a(f'<circle cx="{x+2.15+1.7*(i%2)}" cy="{y+2.15+1.7*(i//2)}" r=".6" fill="{f}" stroke="{INK}" stroke-width=".05"/>')
for pts,f in [('6,6 9,6',B),('9,6 9,9',R),('9,9 6,9',G),('6,9 6,6',Y)]: a(f'<polygon points="{pts} 7.5,7.5" fill="{f}" stroke="{INK}" stroke-width=".06" stroke-linejoin="round"/>')
a('<rect width="15" height="15" filter="url(#grain)"/><rect width="15" height="15" filter="url(#wear)" opacity=".5"/>')
a('<path d="M-1-1H16V16H-1zM.12.16V15.1H15.1V.16z" fill="#120600" fill-rule="evenodd" filter="url(#b2)" opacity=".75"/>')
def pawn(x,y,f,s=1):
  i=[Y,B,G,R].index(f)
  a(f'<ellipse cx="{x+.16*s}" cy="{y+.24*s}" rx="{.66*s}" ry="{.64*s}" fill="#100500" opacity=".6" filter="url(#b1)"/><circle cx="{x}" cy="{y}" r="{.62*s}" fill="{dk[f]}"/><circle cx="{x}" cy="{y-.03*s}" r="{.59*s}" fill="url(#p{i})"/><circle cx="{x}" cy="{y}" r="{.42*s}" fill="{dk[f]}" opacity=".55"/><circle cx="{x+.05*s}" cy="{y+.07*s}" r="{.35*s}" fill="#100500" opacity=".5" filter="url(#b1)"/><circle cx="{x}" cy="{y-.03*s}" r="{.34*s}" fill="url(#p{i})"/><ellipse cx="{x-.11*s}" cy="{y-.16*s}" rx="{.1*s}" ry="{.07*s}" fill="#fff" opacity=".85" transform="rotate(-35 {x-.11*s} {y-.16*s})"/>')
for x,y,f,n in H:
  for i in n: pawn(x+2.15+1.7*(i%2),y+2.15+1.7*(i//2),f)
for c,r,f in [(4,6,Y),(8,3,B),(6,10,G),(10,8,R),(11,7,R)]: pawn(c+.5,r+.5,f,.74)
a('</g><rect x="-1.1" y="-1.1" width="17.2" height="17.2" rx=".75" fill="url(#lamp)"/></svg>')
open(sys.argv[1], 'w').write(''.join(o))
