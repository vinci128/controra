#!/usr/bin/env python3
# Mette le casse in dati/gioco.json: posto, luogo del taccuino e contenuto. Il verso (di spalle al muro) viene dalla griglia
import gzip,json,math,numpy as np
F='dati/gioco.json'; d=json.load(open(F))
C=[
('scoglio','Peschici',36.6,-589.8,dict(veste='coppola')),('corte','Castello e segrete',-9.0,-393.4,dict(ferro=1,lacrime=250)),
('catene','Castello e segrete',-7.2,-1172.0,dict(veste='catene')),('cripta','Calena',9.2,-1021.2,dict(veste='saio')),
('chianca','Vieste',70.6,2106.6,dict(veste='marinaio')),('spiaggia','Vieste',-9.8,2245.2,dict(ferro=1,uso='sale',n=2)),
('torre','Monte Sant\'Angelo',64.4,2649.0,dict(veste='elmo')),('gradinata','Monte Sant\'Angelo',17.4,2656.8,dict(veste='nero')),('armento','Monte Sant\'Angelo',15.6,2792.0,dict(ferro=1,uso='pietra',n=2)),
('masseria','Uliveto e trulli',37.2,-27.8,dict(veste='fazzoletto')),('frantoio','Uliveto e trulli',36.2,-11.6,dict(ferro=1,uso='frisella',n=2)),('specchia','Uliveto e trulli',-36.0,3.6,dict(veste='pastore')),
('sentiero','Cattedrale e scogliera',-7.0,210.0,dict(veste='ferro_c')),
('bastione','Otranto e Leuca',37.0,973.2,dict(ferro=1,lacrime=700)),('cavarossa','Otranto e Leuca',13.8,1105.0,dict(veste='carlino')),('cascata','Otranto e Leuca',34.0,1185.0,dict(veste='vela')),
('cisterna','Castello e segrete',-19.6,-1136.2,dict(ferro=1,lacrime=220)),
('molo','Peschici',61.6,-514.2,dict(ferro=1,lacrime=220)),('ripe','Peschici',-23.4,-442.6,dict(uso='pepe',n=2,lacrime=160)),('faro','Vieste',183.6,2059.0,dict(ferro=1,lacrime=280)),
('frati','Calena',-26.4,3640.6,dict(veste='conchi')),('altare','Calena',25.2,3641.0,dict(ferro=1,uso='sale',n=2)),('elia','Calena',28.0,3748.6,dict(veste='rocco')),
('pontile','Foresta Umbra',6.4,4284,dict(veste='nodo')),('covo','Foresta Umbra',43.6,4259.4,dict(ferro=2,lacrime=300)),('jazzo','Foresta Umbra',-44.6,4340.0,dict(veste='pelle')),('belvedere','Foresta Umbra',37.6,4350.6,dict(ferro=1,uso='pepe',n=2)),
('falesia','Isole Tremiti',-32.4,3134.8,dict(veste='penne')),('scoglietto','Isole Tremiti',-31.6,3101.8,dict(veste='seppia')),('riva','Isole Tremiti',-27.6,3180.2,dict(ferro=2)),
('terme','Uria',-42.6,5491.4,dict(ferro=2,lacrime=300)),('canna','Uria',43.4,5498.4,dict(ferro=1,uso='pietra',n=2)),('foro','Uria',7.6,5533.4,dict(ferro=1,lacrime=420)),
('fossato','Otranto e Leuca',-12.4,936.6,dict(ferro=2,lacrime=500)),('viaduomo','Vieste',42.0,2045.0,dict(ferro=1,uso='pepe',n=2)),
]
ZO=[(-800,'segrete'),(-200,'peschici'),(400,'terra'),(1600,'salento'),(2500,'vieste'),(2950,'monte'),(3500,'tremiti'),(4100,'calena'),(5000,'umbra'),(5300,'sogno'),(1e9,'uria')]
G={}
def griglia(z):
    if z not in G: g=d['griglie'][z]; G[z]=np.frombuffer(gzip.open(f'dati/griglia_{z}.bin').read(),dtype=np.dtype([('d','i1'),('c','u1'),('h','<i2')])).reshape(g['h'],g['w'])['d']*.0625
    return G[z],d['griglie'][z]
R=[]
for i,a,x,z,dono in C:
    D,g=griglia(next(n for m,n in ZO if z<m)); I=round((z-g['z0'])/.2); J=round((x-g['x0'])/.2); n=6; w=D[I-n:I+n+1,J-n:J+n+1]; assert D[I,J]>.6,(i,D[I,J])
    gz=(w[n+1:].sum()-w[:n].sum()); gx=(w[:,n+1:].sum()-w[:,:n].sum()); R.append(dict(id=i,a=a,x=x,z=z,y=round(math.atan2(gx,gz)/(math.pi/4))*(math.pi/4),d=dono))
assert len({r['id'] for r in R})==len(R); d['casse']=R; open(F,'w').write(json.dumps(d,ensure_ascii=False,separators=(',',':')))
V={v['id'] for v in d['vesti']}; T=[r['d']['veste'] for r in R if 'veste' in r['d']]; assert set(T)<=V and len(T)==len(set(T)); print(len(R),'casse')
