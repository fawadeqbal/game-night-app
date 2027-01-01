"""Renders the round table of one coin table or game, without its scene, as a PNG.

    python tools/art/coin_tables/table.py <name> <samples> <width> <folder>

`render.sh` does all of them and puts them in their scenes. Needs
`pip install bpy`.
"""

import math
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "../ludo"))
import bpy
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
import games
from materials import N, gloss, lin, marble, metal, wood
name, samples, W, OUT = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
T = {
 'double_six': ('#E0564B','#8a1a22','dark',None,None),
 'snakes': ('#5CBF74','#1f6a3a','dark',None,None),
 'carrom': ('#c2542f','#6e1f14','dark',None,None),
 'kat': ('#6F9BE0','#27418f','dark',None,None),
 'ludo': ('#F08A3C','#a03c12','dark',None,None),  # felt light and dark, rim, how high the piles are, gems
 'tic_tac_toe': ('#9A6FE0','#4a2391','dark',None,None),
 'rung': ('#2f9c8c','#0d4a46','dark',None,None),
 'call_break': ('#d8568a','#701845','dark',None,None),
 'bluff': ('#98ab3a','#48570f','dark',None,None),
 'free': ('#56A57C','#1f6a48','wood',None,None),
 'cafe': ('#4CC27A','#1d8a50','wood',(1,1,1),None),
 'lantern': ('#F0803A','#a8400f','dark',(3,3,2),None),
 'marble': ('#8fa3c4','#44587f','marble',(3,4,2),None),
 'emerald': ('#2FD69A','#0b7a58','gold',(9,11,7),'#1fe08a'),
 'diamond': ('#7FDCFF','#1f7fb5','silver',(12,14,10),'#d5f3ff'),
 'emperor': ('#e8482f','#8f0f2a','gold',(14,17,12),'#2ff0a0'),
 'harbour': ('#3FC1A8','#0f7f74','wood',(2,3,1),None),
 'velvet': ('#E2546F','#a81e48','dark',(4,5,3),None),
 'skyline': ('#6F8CFF','#2f45d0','dark',(6,8,4),None),
 'sapphire': ('#3FA9F5','#1450b0','silver',(8,10,6),'#2a8cff'),
 'golden': ('#d4471f','#7d1410','gold',(11,13,9),'#ff3b3b'),
 'royal': ('#B26CFF','#5a22b0','gold',(13,16,11),'#c04dff'),
}
light, dark, rimkind, piles, gem = T[name]
S = bpy.context.scene
S.render.engine='CYCLES'; S.cycles.samples=samples; S.cycles.use_denoising=True
S.render.film_transparent=True; S.view_settings.view_transform='Khronos PBR Neutral'
S.view_settings.exposure=.1
S.cycles.max_bounces=6
w=bpy.data.worlds.new('w'); S.world=w; w.use_nodes=True
nt=w.node_tree; bg=nt.nodes['Background'] if 'Background' in nt.nodes else nt.nodes.new('ShaderNodeBackground')
g=nt.nodes.new('ShaderNodeTexGradient'); mp=nt.nodes.new('ShaderNodeMapping'); tc=nt.nodes.new('ShaderNodeTexCoord')
mp.inputs['Rotation'].default_value=(0,math.pi/2,0)
nt.links.new(tc.outputs['Generated'],mp.inputs[0]); nt.links.new(mp.outputs[0],g.inputs[0])
nt.links.new(g.outputs[0],bg.inputs[0]); bg.inputs[1].default_value=.55
def area(loc,size,e,c):
    l=bpy.data.lights.new('l','AREA'); l.energy,l.size,l.color=e,size,c
    o=bpy.data.objects.new('l',l); S.collection.objects.link(o); o.location=loc
    o.rotation_euler=(-Vector(loc)).to_track_quat('-Z','Y').to_euler()
area((-4,3,8),3,620,(1,.94,.84)); area((5,2,5),2,260,(1,.97,.95)); area((0,-7,5),4,220,(.9,.93,1)); area((0,8,3),3,300,(1,.9,.75)); area((0,-11,.6),6,420,(1,.93,.85))
def mesh(n,verts,faces,mat,smooth=True):
    m=bpy.data.meshes.new(n); m.from_pydata(verts,[],faces); m.materials.append(mat); m.update()
    if smooth:
        for p in m.polygons: p.use_smooth=True
    return m
def lathe(n,prof,mat,seg=128):
    v=[(r*math.cos(a),r*math.sin(a),z) for r,z in prof for a in [2*math.pi*i/seg for i in range(seg)]]
    f=[(j*seg+i,j*seg+(i+1)%seg,(j+1)*seg+(i+1)%seg,(j+1)*seg+i) for j in range(len(prof)-1) for i in range(seg)]
    return mesh(n,v,f,mat)
def put(m,loc=(0,0,0),rot=(0,0,0),sc=1):
    o=bpy.data.objects.new('o',m); S.collection.objects.link(o); o.location=loc; o.rotation_euler=rot; o.scale=(sc,)*3; return o
goldm=metal('gold','#ffbe3c',.2); goldd=metal('goldd','#c9801a',.3); silver=metal('silver','#cfd9ea',.2)
rim={'wood':lambda:wood('w',('#7a4520','#a8683a','#c98a52'),coat=.9,rough=.3),
 'dark':lambda:wood('w',('#3d140c','#6b2716','#8f3c22'),coat=1,rough=.25),
 'marble':lambda:marble('m','#eef0f4','#c9d0dc',[('#7f8aa0',1.2,.03)]),
 'silver':lambda:silver,'gold':lambda:goldm}[rimkind]()
R=3.0
def rounded(ro,ri,z0,z1,b=.12,k=8):
    p=[(ro,z0),(ro,z1-b)]
    p+=[(ro-b+b*math.cos(t),z1-b+b*math.sin(t)) for t in [math.pi/2*i/k for i in range(1,k+1)]]
    p+=[(ri+b-b*math.sin(t),z1-b+b*math.cos(t)) for t in [math.pi/2*i/k for i in range(1,k+1)]]
    return p+[(ri,z0)]
put(lathe('rim',rounded(R,R-.42,-.75,.22,.17),rim))
trim=goldm if rimkind!='wood' else metal('br','#c98f3a',.28)
put(lathe('t1',rounded(R-.40,R-.50,-.1,.17,.045),trim))
put(lathe('t2',rounded(R+.05,R-.05,-.62,-.44,.05),trim))
# studs round the rim
if rimkind!='wood':
    st=[(.085*math.cos(t),.085*math.sin(t)) for t in [math.pi/2*i/6 for i in range(7)]]
    sm=lathe('stud',st,trim if rimkind!='gold' else gloss('sg',dark,.05),20)
    for i in range(36):
        a=2*math.pi*i/36; put(sm,((R-.21)*math.cos(a),(R-.21)*math.sin(a),.2))
def mixc(a,b,t):
    a,b=lin(a),lin(b); return tuple(x*(1-t)+y*t for x,y in zip(a,b))
# felt
f=N('felt'); geo=f.coord((1,1,1),False)
ln=f.n('VectorMath',_operation='LENGTH'); f.l(geo,ln.inputs[0])
mr=f.n('MapRange'); mr.inputs[2].default_value=R-.45; f.l(ln.outputs['Value'],mr.inputs[0])
col=f.ramp(mr.outputs[0],[(0,mixc(light,dark,.45)),(.6,dark),(1,mixc(dark,'#000000',.45))])
nz=f.n('TexNoise',Scale=90,Detail=2); f.l(geo,nz.inputs['Vector'])
f.l(col,f.b.inputs['Base Color']); f.bump(nz.outputs[0],.25,.01); f.set(Roughness=.85,Sheen__Weight=.35)
put(lathe('felt',[(R-.44,0),(R*.5,0),(.001,0)],f.m))
put(lathe('ring',[(R-.72,.004),(R-.70,.012),(R-.68,.004)],trim))
# coin
r=.36
prof=[(.001,.045),(r*.74,.045),(r*.78,.075),(r*.94,.08),(r*.99,.065),(r,.05),(r,-.05),(r*.96,-.07),(.001,-.07)]
cm=lathe('coin',prof,goldm,56)
star=[]
for i in range(10):
    q=r*(.52 if i%2==0 else .24); a=math.pi/2+i*math.pi/5; star.append((q*math.cos(a),q*math.sin(a)))
sv=[(x,y,.05) for x,y in star]+[(0,0,.105)]
stm=mesh('star',sv,[(i,(i+1)%10,10) for i in range(10)],goldd,False)
def coin(x,y,z,rx=0,ry=0,rz=0):
    o=put(cm,(x,y,z),(rx,ry,rz)); s=put(stm,(x,y,z),(rx,ry,rz))
rnd=random.Random(4)
def pile(x,y,n,z0=.07):
    for i in range(n):
        coin(x+rnd.uniform(-.03,.03),y+rnd.uniform(-.03,.03),z0+i*.145,rz=rnd.uniform(0,6))
# two banks of coins at the front left and right, the middle stays free
for s in (-1,1) if piles else ():
    a,b,c=piles
    for (x,y,n) in ((1.95,-.95,a),(1.38,-1.62,b if s<0 else c),(2.02,-.12,c//2+1),(.72,-2.02,max(1,c//2))):
        pile(s*x,y,max(1,round(n*(.62)))) 
if gem:
    gm=N('gem'); gm.set(Base__Color=lin(gem),Roughness=.02,Transmission__Weight=.55,IOR=1.7,Coat__Weight=1,Emission__Color=lin(gem),Emission__Strength=.25)
    k=8; tv=[(.16*math.cos(2*math.pi*i/k),.16*math.sin(2*math.pi*i/k),.13) for i in range(k)]
    mv=[(.27*math.cos(2*math.pi*(i+.5)/k),.27*math.sin(2*math.pi*(i+.5)/k),.03) for i in range(k)]
    vs=tv+mv+[(0,0,-.22)]
    fs=[tuple(range(k))]+[(i,k+i,(i+1)%k) for i in range(k)]+[(k+i,k+(i+1)%k,(i+1)%k) for i in range(k)]+[(k+i,2*k,k+(i+1)%k) for i in range(k)]
    gme=mesh('gem',vs,fs,gm.m,False)
    for x,y,s,rx in ((-.2,-2.02,1.05,.5),(.24,-1.86,.8,-.4),(-.72,-1.36,.8,.3),(.8,-1.32,.95,.4)):
        put(gme,(x,y,.2*s),(rx,.35,x),s)
if name in games.NAMES: games.lay(name, OUT, mesh, lathe, put)
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); S.collection.objects.link(cam); S.camera=cam
el=math.radians(57); d=15.6
cam.location=(0,-d*math.cos(el),d*math.sin(el)); cam.data.lens=85
cam.rotation_euler=(Vector((0,-.02,-.34))-cam.location).to_track_quat('-Z','Y').to_euler()
S.render.resolution_x=W; S.render.resolution_y=int(W*.88); S.render.filepath=os.path.join(OUT, f'{name}.png')
bpy.ops.render.render(write_still=True)
