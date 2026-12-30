# Sculpts the Shroud and writes src/shared/ShroudMesh.luau. Run: python3 tools/make_shroud.py
import math, random, os
V, F = [], []          # vertices, faces (i,j,k,colour,glow)
STONE=(150,148,138); DARK=(92,92,88); BONE=(186,180,162); VOID=(14,12,12); FANG=(232,226,204); EYE=(255,250,215)
def add(p): V.append(p); return len(V)-1
def grid(fn, nu, nv, col, wrap=True, glow=False, keep=None):
    nu, nv = max(3, round(nu*RES)), max(2, round(nv*RES))
    ids=[[add(fn(i/nu, j/nv)) for i in range(nu+(0 if wrap else 1))] for j in range(nv+1)]
    n=len(ids[0])
    for j in range(nv):
        for i in range(nu):
            a,b=ids[j][i],ids[j][(i+1)%n]; c,d=ids[j+1][(i+1)%n],ids[j+1][i]
            if keep and not keep((i+.5)/nu,(j+.5)/nv): continue
            k = col((i+.5)/nu,(j+.5)/nv) if callable(col) else col
            F.append((a,b,c,k,glow)); F.append((a,c,d,k,glow))
g=lambda d,s: math.exp(-(d/s)**2)
def sub(a,b): return (a[0]-b[0],a[1]-b[1],a[2]-b[2])
def plus(a,b): return (a[0]+b[0],a[1]+b[1],a[2]+b[2])
def mul(a,s): return (a[0]*s,a[1]*s,a[2]*s)
def cross(a,b): return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def norm(a):
    l=math.sqrt(sum(x*x for x in a)) or 1; return (a[0]/l,a[1]/l,a[2]/l)
def tube(pts, radii, col, n=14, steps=24, fold=0, folds=7, ragged=0):
    def cat(t):
        m=len(pts)-1; i=min(int(t*m),m-1); u=t*m-i
        p0,p1,p2,p3=pts[max(i-1,0)],pts[i],pts[i+1],pts[min(i+2,m)]
        return tuple(.5*(2*p1[k]+(-p0[k]+p2[k])*u+(2*p0[k]-5*p1[k]+4*p2[k]-p3[k])*u*u+(-p0[k]+3*p1[k]-3*p2[k]+p3[k])*u**3) for k in range(3))
    def rad(t):
        m=len(radii)-1; i=min(int(t*m),m-1); u=t*m-i; return radii[i]*(1-u)+radii[i+1]*u
    n, steps = max(3, round(n*RES)), max(2, round(steps*RES))
    rag=[random.random() for _ in range(n)]
    def fn(u,v):
        t=v
        if ragged and v>0.99: t=1+ragged*(rag[int(u*n)%n]-.3)
        a=cat(max(0,v-.02)); b=cat(min(1,v+.02)); d=norm(sub(b,a))
        s=norm(cross(d,(0.3,1,0.2))); w=cross(d,s)
        p=cat(min(t,1)); 
        if t>1: p=plus(p,mul(d,t-1))
        th=u*2*math.pi; r=rad(min(v,1))*(1+fold*math.sin(folds*th+v*3)*v)
        return plus(p,plus(mul(s,math.cos(th)*r),mul(w,math.sin(th)*r)))
    grid(fn,n,steps,col)
def sculpt(pose, res):
    global V, F, AWAKE, RES
    AWAKE, RES = pose == "awake", res
    V, F = [], []
    random.seed(4)
    # robe: long, flowing, deep folds that pool at the floor
    def robe(u,v):
        th=u*2*math.pi; y=1.35-v*4.75
        keys=[(0,.42),(.08,.98),(.18,.72),(.30,.55),(.45,.72),(.70,.98),(.90,1.3),(1,2.0)]
        for (a,ra),(b,rb) in zip(keys,keys[1:]):
            if a<=v<=b: r=ra+(rb-ra)*(v-a)/(b-a)
        depth=max(0,v-.22)
        fold=(math.sin(13*th+2.2*math.sin(y*1.3))*.11+math.sin(23*th+y*2.1)*.05+math.sin(5*th-y)*.06)*(depth*1.5+.05)
        r*=1+fold
        if v>.97: r*=1+.12*math.sin(7*th+1)
        return (math.cos(th)*r, y, math.sin(th)*r*.72 + .06*y*-1)
    grid(robe,48,22,STONE)
    grid(lambda u,v:(math.cos(u*6.283)*(.55+.45*v),1.5-.55*v+.05*math.sin(u*44),math.sin(u*6.283)*(.4+.3*v)-.05),24,3,DARK)
    # head: gaunt face, sunken eyes, screaming mouth
    HC=(0,2.3,-.32)
    def face(x,y):   # displacement toward the viewer on the front of the head
        d=0
        for ex in (-.23,.23): d-=.24*g(math.hypot((x-ex)/1.15,y-.13),.13)
        d+=.13*g(y-.29-.35*abs(x),.065)*g(x,.42)                    # angry brow
        d+=.17*g(x,.055)*g(y+.01,.17)+.07*g(math.hypot(x,y+.09),.07)  # nose
        for cx in (-.34,.34): d+=.09*g(math.hypot(x-cx,y+.08),.13); d-=.11*g(math.hypot(x-cx*.82,y+.34),.15)
        m=math.hypot(x/.23,(y+.43)/.27)
        if m<1 and AWAKE: d-=.42*min(1,(1-m)*3.2)
        d+=.07*g(m-1.12,.16)*AWAKE
        for k in (-1,0,1): d+=.018*g(y-.45-k*.07-.02*math.sin(14*x),.018)*g(x,.3)  # creases
        return d
    def head(u,v):
        th=u*2*math.pi; ph=v*math.pi
        x=math.sin(ph)*math.sin(th); y=math.cos(ph); z=-math.sin(ph)*math.cos(th)
        px,py=x*.56,y*.74
        if y<-.35: px*=1-(-y-.35)*.45
        d=face(px,py) if z<0 else 0
        d*=min(1,-z*2.2) if z<0 else 0
        return (HC[0]+px, HC[1]+py, HC[2]+z*.55-d)
    def headcol(u,v):
        p=head(u,v); x=p[0]; y=p[1]-HC[1]
        if p[2]<HC[2] and math.hypot(x/.2,(y+.43)/.24)<1 and AWAKE: return VOID
        if p[2]<HC[2] and any(math.hypot((x-e)/1.2,y-.13)<.085 for e in (-.23,.23)): return VOID
        return BONE
    grid(head,48,40,headcol)
    def fz(x,y): # front surface of the face at (x,y)
        s=max(0,1-(x/.56)**2-(y/.74)**2)**.5
        return HC[2]-s*.55-face(x,y)
    for up in ((1,-1) if AWAKE else ()):
        for i,x in enumerate((-.15,-.09,-.03,.03,.09,.15)):
            h=.27*math.sqrt(max(0,1-(x/.23)**2)); y0=-.43+up*h
            L=.2 if abs(x) in (.09,) else .09
            z=HC[2]-.47
            tube([(x,HC[1]+y0,z),(x*.95,HC[1]+y0-up*L,z-.04)],[.032,.002],FANG,n=5,steps=2)
    for e in ((-.23,.23) if AWAKE else ()):
        c=(e,HC[1]+.13,HC[2]-.33)
        grid(lambda u,v:(c[0]+.048*math.sin(v*3.14)*math.cos(u*6.28),c[1]+.036*math.cos(v*3.14),c[2]+.05*math.sin(v*3.14)*math.sin(u*6.28)),10,6,EYE,glow=True)
    # cracks across the face
    def crack(pts):
        out=[(x,HC[1]+y,fz(x,y)-.008) for x,y in pts]
        tube(out,[.012,.016,.012,.003],VOID,n=4,steps=12)
    crack([(.05,.66),(.12,.48),(.08,.34),(.2,.25),(.3,.05),(.27,-.12),(.36,-.3)])
    crack([(-.42,-.02),(-.33,-.16),(-.36,-.3),(-.27,-.42)])
    # hood: deep, pointed, ragged, falling over the shoulders
    def hood(u,v):
        a=.9+u*(2*math.pi-1.8)           # open toward the front
        y=3.55-v*2.55
        keys=[(0,.02),(.08,.42),(.25,.78),(.5,.82),(.68,.78),(.82,1.08),(1,1.35)]
        for (p,ra),(q,rb) in zip(keys,keys[1:]):
            if p<=v<=q: r=ra+(rb-ra)*(v-p)/(q-p)
        r*=1+.07*math.sin(11*a+y*3)*v
        edge=min(u,1-u)
        peak=.42*g(v,.2)*g(edge,.25)
        return (math.sin(a)*r*.98, y+(.09*math.sin(a*19)*(v>.98)), -math.cos(a)*r*.86-.05-peak)
    grid(hood,32,18,lambda u,v: VOID if min(u,1-u)<.012 else DARK,wrap=False)
    # arms: reaching with hooked claws when awake, hands folded low when resting
    for s,lift in ((-1,.25),(1,-.05)):
        sh=(s*.82,1.05,-.05)
        if AWAKE:
            el=(s*1.28,.55+lift*.4,-1.0); wr=(s*.92,1.05+lift,-2.35); cuff=(s*1.1,.8+lift*.7,-1.6)
            palm=(wr[0]-s*.03,wr[1]+.02,wr[2]-.2)
        else:
            el=(s*1.12,-.05,-.4); wr=(s*.34,-.3,-1.12); cuff=(s*.75,-.2,-.82)
            palm=(wr[0]-s*.14,wr[1]-.06,wr[2]-.04)
        tube([sh,el,cuff],[.3,.24,.34],STONE,n=12,steps=10,fold=.16,ragged=.3)
        tube([sh,el,wr],[.19,.17,.095],BONE,n=8,steps=11)
        tube([wr,palm,plus(palm,(0,0,-.16) if AWAKE else (-s*.08,-.14,0))],[.1,.2,.13],BONE,n=8,steps=4)
        for k in range(4):
            dx=(k-1.5)*.13; spread=(k-1.5)*.2
            if AWAKE:
                base=plus(palm,(dx,.02,-.1))
                pts=[base,plus(base,(spread*.5,.2-abs(dx)*.5,-.36)),plus(base,(spread*.8,.08-abs(dx),-.64)),plus(base,(spread*.85,-.3-abs(dx),-.72))]
            else:
                base=plus(palm,(dx*.6,-.08,-.04))
                pts=[base,plus(base,(-s*.02,-.3,-.04)),plus(base,(-s*.04,-.58,-.02)),plus(base,(-s*.05,-.82,.02))]
            tube(pts,[.07,.06,.045,.004],BONE,n=6,steps=7)
        if AWAKE:
            tb=plus(palm,(-s*.16,-.05,.05))
            tube([tb,plus(tb,(-s*.2,-.14,-.26)),plus(tb,(-s*.12,-.36,-.44))],[.085,.055,.004],BONE,n=6,steps=6)
    # hunch forward, weather the stone
    def lean(p): 
        t=max(0,p[1]+.3); return (p[0],p[1],p[2]-.05*t*t)
    V=[lean(p) for p in V]

    return V, F

SHADES = [STONE, BONE, DARK, FANG, EYE, VOID] # numbered 1 to 6 in the game
def area(a, b, c):
    n = cross(sub(b, a), sub(c, a)); return math.sqrt(sum(x*x for x in n)) / 2

# One module for each, because Roblox limits how long a script can be (200,000 characters).
def write(name, mesh):
    verts, faces = mesh
    faces = [f for f in faces if area(verts[f[0]], verts[f[1]], verts[f[2]]) > 3e-4]
    used = sorted({i for f in faces for i in f[:3]})
    number = {old: new + 1 for new, old in enumerate(used)}
    v = " ".join(str(round(x * 100)) for i in used for x in verts[i])
    t = " ".join(f"{number[a]} {number[b]} {number[c]} {SHADES.index(col) + 1}" for a, b, c, col, _ in faces)
    out = ("-- Written by tools/make_shroud.py. Do not edit by hand.\n"
           "-- v: x y z of each corner, in hundredths of a stud. f: three corners and a shade per triangle.\n"
           f'return {{\n\tv = "{v}",\n\tf = "{t}",\n}}\n')
    assert len(out) < 195000, (name, len(out))
    open(os.path.join(os.path.dirname(__file__), "..", "src", "shared", name + ".luau"), "w").write(out)
    print(name, len(used), "vertices", len(faces), "triangles", len(out), "characters")

write("ShroudRest", sculpt("rest", 0.82))
write("ShroudAwake", sculpt("awake", 0.82))
write("ShroudStill", sculpt("rest", 0.65)) # light copies, shown when a scan lights one
write("ShroudLobby", sculpt("awake", 0.65)) # fewer triangles: the lobby one is built from real parts
