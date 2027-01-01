#!/usr/bin/env python3
# Rende le musiche del gioco (suoni/musica_*.ogg) da melodie tradizionali pugliesi, riarrangiate qui. Servono numpy e ffmpeg.
# Uso: python3 strumenti/musica.py [nome ...] (con CONTRORA_MUSICHE=<cartella> non tocca il gioco), poi strumenti/motore/godot --headless --path . --import
# Ogni brano ha due strati lunghi uguali: <nome> suona sempre, <nome>_b entra col combattimento o nella seconda fase dei boss.
# Fonti delle melodie: note/musiche.md
import numpy as np, subprocess, pathlib, sys, re, os
from multiprocessing import Pool
S=44100; Q=pathlib.Path(__file__).resolve().parent.parent/'suoni'; R=np.random.default_rng(5)

# ---------- melodie: nota, durata in ottavi dopo i due punti (t = terzina di semiminime) ----------
CARPINESE='''-:16 | -:3 E5 E5 E5 E5 E5 | D#5:3 D#5 C5:2 C5 B4:4 D5 D5 D5 E5 D5:1/3 C5:1/3 B4:1/3 | Bb4:3 A4 G4:2 F#4 G4:5 G4 B4:2 A4:2 F#4:2 F#4 B4:2 A4:2
 G4:3 G4 G4 G4 G4 B4 | A4:3 A4 G4:2 F#4 E4:9 -:8''' # 12 battute di 8, Mim Mim | Lam Si
MONTANARA=['-:5 F#5 G5 F#5:2 E5:2 F#5 F#5 F#5 G5 F#5 | E5 D5:2 B4 B4:t B4:t B4:t | B4:3 E5 E5 E5 E5 E5 | D5 B4:2 B4 A4 A4 G4 F#4 | E4:3 E4 E4 E4 F#4 F#4 | G4 B4:2 B4 B4:t B4:t C5:t | B4:12 -:12',
 'D5:3 E5:2 F#5:2 G5 | F#5 E5:2 F#5 F#5 F#5 G5 F#5 | E5 D5:2 B4 B4:t B4:t B4:t | B4:3 E5:.5 E5:.5 E5 E5 F#5 E5 | D5 B4:2 B4 B4:t B4:t B4:t | B4:3 E5:.5 E5:.5 E5 E5 F#5 E5 | D5 B4:2 B4 B4:t B4:t C5:t | B4:12 -:12',
 'D5:3 E5:2 F#5:2 G5 | F#5 E5:2 F#5 F#5 F#5 G5 F#5 | E5 D5:2 B4 B4:t B4:t B4:t | B4:3 E5 E5 E5 E5 E5 | D5 B4:2 B4 B4:t B4:t B4:t | B4:2 D5 D5 D5 D5 D5 D5 | D5:2 B4 B4 A4 A4 G4 F#4 | E4:3 E4:.5 E4:.5 E4 E4 F#4 F#4 | G4:t D5:t C5:t B4:t C5:t B4:t | B4:12 -:12'] # Sol Si7 | Mim Do Re
# dallo spartito Carpino: il ritornello di chitarra e due strofe, girate come la montanara di sopra (Sol per primo). In fondo alle strofe c'e' l'attacco del ritornello
RITORNELLO='G4 A4 B4 C5 B4 A4 G4 F#4 | E4:2 - E4:.5 E4:.5 E4 F#4 G4 A4 | B4 C5 D5 C5 B4 A4 G4 F#4 | E4:4 -:4'
ATTACCO='B4 C5:2 A4:2'
STROFA_ROSE='-:t D5:t D5:t E5:t F#5:t G5:t | F#5:2 E5 F#5 G5:t G5:t F#5:t | E5 D5:2 C5 B4 B4 B4:2 | -:t E5:t E5:t E5 E5 E5 E5 | E5:2 D5 C5 B4 B4 B4 B4 | B4:2 - B4 C5 C5 D5 E5 | E5 F#5:2 E5 D#5 C5 B4:2 | B4:4 C5:2 A4:2'
STROFA_FONTE='D5:t D5:t E5:t F#5:t G5:t F#5:t | F#5 E5 E5 F#5 G5:t G5:t F#5:t | E5 D5:2 C5 B4 B4 B4:2 | - E5 E5 E5 E5 E5:2 E5 | F#5 E5 E5 D#5 D#5 C5:2 B4 | B4:2 - C5 C5 D5:2 E5 | F#5 E5:2 D#5:2 C5 B4:2 | B4 D5 D5 D5 D5 D5 D5 D5 | D5 C5 C5 B4 B4 A4 G4 F#4 | E4:2 - E4:.5 E4:.5 E4 F#4 G4 A4 | B4:t D5:t C5:t B4 B4 B4:2 | B4:4 C5:2 A4:2'
VITO_A='-:2 E4 E4 F4 E4 | A4:2 E4 E4 F4 E4 | G#4:2 E4 E4 F4 E4 | G#4:2 E4 E4 F4 E4 | A4:2 E4 E4 F4 E4 | A4:2 E4 E4 F4 E4 | G#4:2 E4 E4:2 F4 | E4:2 D4 C4:2 B3'
VITO_B='A3:5 E4 | E4:3 E4:3 | D4:3 B3:3 | D4:3 B3:3 | C4:3 A3:3 | C4:3 A3:3 | B3:3 D4:3 | C4:3 B3 C4 B3'
VITO_C='A3:6 | A4:3 A4:3 | A4:3 F4:3 | F4:2 F4 G4:2 F4 | F4:3 E4:3 | E4:3 E4:3 | E4:3 D4:2 D4 | C4 D4 C4 B3 C4 B3' # Lam Lam Mi Mi; C: Lam Rem Lam Mi
PAULU_A='D4:6 | A4:6 | A4:3 E4:3 | A4:3 E4:3 | F#4:3 D4:3 | F#4:3 A4:3 | G4:3 E4:3 | C#4:3 E4:3 | F#4:6 | A4:6 | A4:3 E4:3 | A4:3 E4:3 | F#4:3 D4:3 | F#4:3 A4:3 | C#5:3 B4:3 | A4:3 C#4:3'
PAULU_B='D4:5 A4 | A4:2 A4 A4:2 A4 | C#5:3 C#5:3 | C#5:2 B4 A4:3 | F#4:5 A4 | A4:2 A4 A4:2 A4 | C#5:3 C#5:3 | C#5:2 B4 A4:3 | F#4:5 F#4 | F#4:2 F#4 F#4:2 F#4 | A4:3 A4:3 | A4:2 F#4 E4:3 | D4:5 F#4 | F#4:2 F#4 F#4:2 F#4 | A4:3 A4:3 | A4:2 F#4 E4:3' # Re Re La La
_f=lambda a,b,c:f'{a} {b}:1/3 {c}:1/3 {b}:1/3 '
RUSCIU_R=(_f('D4','F4','G4')*3+'E4:1/3 F4:1/3 E4:1/3 D4:1/3 E4:1/3 D4:1/3 '+_f('C4','E4','F4')*3+'E4:1/3 F4:1/3 E4:1/3 E4:1/3 D4:1/3 C4:1/3 ')*2
RUSCIU_1='D4:3 A4 | A4 A4 A4 A4 | C5 G4:2 G4 | A4:2 Bb4:2 | A4 F4:2 A4 | A4 G4 F4 F4 | G4:3 F4 | F4:2 E4:2 | D4 D4:3 | F4 F4 F4 F4 | G4:.5 F4:.5 E4:2 E4 | F4:2 E4:2 | D4 D4:2 A4 | A4 A4 A4 A4 | C5 C5:2 G4 | G4:2 Bb4:2 | A4 A4:2 A4 | A4 G4 F4 F4 | G4:.5 F4:.5 E4:2 E4 | E4 E4 F4 E4 | D4 D4:2 F4 | F4 F4 F4 F4 | G4:.5 F4:.5 E4:2 E4 | E4 E4 F4 E4 | D4 D4:3 -:12'
RUSCIU_2='-:3 A4 | A4 A4 A4 A4 | C5 C5:2 C5 | C5:2 C5:2 | A4:2 A4 C5 | C5 C5 C5 C5 | C5:3 C5 | C5:2 C5:2 | A4:3 A4 | A4 A4 A4 A4 | G4:.5 F4:.5 E4:2 E4 | F4:2 E4:2 | D4 D4:3 -:12' # Rem Rem Do Do
FIMMENE='D5:6 | E5:4 D5:2 | B4:4 A4:2 | G4:4 G4:2 | G4:4 F#4:2 | A4:4 F#4:2 | E4:2 D4:10 | G4:6 | G4:4 A4:2 | B4:10 A4:2 | B4:4 D5:2 | E5:4 D5:2 | B4:4 A4:2 | G4:6 | G4:6 | G4:4 A4:2 | B4:10 A4:2 | B4:4 D5:2 | D5:4 C#5:6 A4:2 | G4:6'
FIMMENE_A='G C G Em Em D Bm Bm Em Em G G Em C G Em Em Em G G Em D Bm Em'.split()
# Sancte Michael archangele, quarto modo, Cantus varii 1902: ogni gruppo e' una sillaba, il punto allunga
CANTO='''fe d e eg g gh hg xh h. _ g e fg gf d c de e. _ _ ed c d ef e e. _ e ed c e g g ggh g g. _ hhj g g ghgg e e. _ _
 efgfe d d c d ef e. _ dxh h h g g gh g. _ _ g gf gh g e ef gf e d de e. _ _'''

NOMI=dict(C=0,D=2,E=4,F=5,G=7,A=9,B=11)
def alt(n): m=re.match(r'([A-G])([#b]?)(-?\d)',n); return 12*(int(m[3])+1)+NOMI[m[1]]+(m[2]=='#')-(m[2]=='b')
def durata(s): return 4/3 if s=='t' else float(s.split('/')[0])/float(s.split('/')[1]) if '/' in s else float(s)
def leggi(s,tr=0,minore=False):  # -> [(inizio, nota, durata)] in ottavi, e lunghezza
    t=0.0; L=[]
    for w in s.replace('|',' ').split():
        n,_,d=w.partition(':'); d=durata(d or '1')
        if n!='-':
            m=alt(n); m-=minore and m%12 in (6,11) # Re maggiore che diventa minore: Fa e Si calano
            L.append((t,m+tr,d))
        t+=d
    return L,round(t,3)
def acc(s): m=re.match(r'([A-G][#b]?)(m?)(7?)',s); r=NOMI[m[1][0]]+m[1].count('#')-m[1].count('b'); return r,[0,3 if m[2] else 4,7]+([10] if m[3] else [])
hz=lambda m:440*2**((m-69)/12)

# ---------- strumenti ----------
def filtro(x,f): return np.fft.irfft(np.fft.rfft(x)*f(np.fft.rfftfreq(len(x),1/S)),len(x))
def gob(f,c,l): return np.exp(-(np.log2(np.maximum(f,1)/c)/l)**2)
CORDE={}
def corda(m,d,chiaro=.5,k=0):  # corda pizzicata (Karplus e Strong), un periodo alla volta
    c=(round(m*20),round(d,1),chiaro,k%3)
    if c in CORDE: return CORDE[c]
    P=S/hz(m); s=.5*(1-chiaro); N=int(P-s); a=P-s-N; g=10**(-3*P/S/(.5+2.2*min(1,120/hz(m))+1.2*chiaro)); n=int(S*d); y=np.zeros(n+N+4)
    r=np.random.default_rng(k%3+m.__hash__()%97); e=r.uniform(-1,1,N+4); e=np.convolve(e,np.ones(5)/5,'same')*(1-chiaro)+e*chiaro; p=max(1,int(N*.17)); q=np.arange(N+4)/N; w=np.where(q<.17,q/.17,(1-q)/.83).clip(0); e=.5*(e-np.roll(e,p))+(1.6-chiaro)*(w-w.mean()); y[:N+4]=e # rumore del plettro sulla forma della corda tirata
    h=np.convolve([1-a,a],[1-s,s])*g # ritardo frazionario e smorzamento insieme
    for i in range(N+4,n,N): j=min(i+N,n); y[i:j]=h[0]*y[i-N:j-N]+h[1]*y[i-N-1:j-N-1]+h[2]*y[i-N-2:j-N-2]
    y=y[:n]; y*=np.minimum(1,(n-np.arange(n))/(S*.06)); CORDE[c]=y/(np.abs(y).max()+1e-9); return CORDE[c]
def battente(m,d,v=1,k=0):  # corde doppie di metallo, plettro e cassa
    d=min(max(d,.5)+.5,2.6); return v*(.55*corda(m+.04,d,.8,k)+.5*corda(m-.05,d,.8,k+1))
def francese(m,d,v=1,k=0): return v*corda(m,min(max(d,.6)+.7,3),.35,k)
def basso(m,d,v=1,k=0): return v*1.3*corda(m,min(d+.3,2.2),.12,k)
def inv(n,a,r): t=np.arange(n)/S; return np.minimum(1,t/a)*np.minimum(1,(n/S-t)/r).clip(0)
def armoniche(m,d,amp,vib=.0,a=.03,r=.08,da=None,soffio=0):
    n=int(S*(d+r)); t=np.arange(n)/S; f=np.full(n,hz(m)*1.0)
    if da is not None: f*=2**((da-m)/12*np.exp(-t/.035))
    f*=1+vib*np.sin(2*np.pi*5.3*t+R.uniform(0,6))*np.clip((t-.18)/.3,0,1); p=2*np.pi*np.cumsum(f)/S; x=np.zeros(n)
    for i,q in enumerate(amp,1):
        if hz(m)*i<15000 and q>.001: x+=q*np.sin(p*i+i*i)
    if soffio: x+=soffio*filtro(R.standard_normal(n),lambda w:gob(w,hz(m)*2,1.0))
    return x*inv(n,a,r)
def forma(m,F,n=26,ten=.9): f=hz(m)*np.arange(1,n+1); return sum(g*gob(f,c,l) for c,l,g in F)/np.arange(1,n+1)**ten
def flauto(m,d,v=1,da=None): return v*armoniche(m,d,[1,.28,.16,.05,.03],.006,.045,.09,da,.05)
def ciaramella(m,d,v=1,da=None): return v*.5*armoniche(m,d,forma(m,[(1100,.9,1.6),(2600,.6,1.5),(500,.8,.6)],24,.5),.004,.018,.05,da)
def violino(m,d,v=1,da=None): return v*.8*armoniche(m,d,forma(m,[(480,.6,1),(1200,.9,.8),(2900,.6,.9)],28,.7),.007,.05,.09,da,.02)
def organetto(m,d,v=1,da=None): A=forma(m,[(700,1.2,1),(2200,1,.9)],22,.6); return v*.45*(armoniche(m+.06,d,A,0,.02,.05)+armoniche(m-.06,d,A,0,.02,.05))
def coro(m,d,v=1,da=None):  # voci d'uomo su una "a" chiusa
    A=forma(m,[(430,.45,1.2),(820,.4,.8),(2500,.4,.16)],30,.5); return v*.33*sum(armoniche(m+c,d,A,.005,.09,.2,da,.01) for c in (-.09,.0,.08))
def bordone(m,d,v=1): A=forma(m,[(380,1.2,1),(1300,1,.7)],30,.6); return v*.4*(armoniche(m+.03,d,A,0,.4,.6)+armoniche(m-.04,d,A,0,.4,.6))
def pelle(v=1,f=95,d=.5,giu=.5): n=int(S*d); t=np.arange(n)/S; p=2*np.pi*np.cumsum(f*(1+giu*np.exp(-t*38)))/S; return v*(np.sin(p)*np.exp(-t*7/d*.7)+.35*np.sin(p*1.59)*np.exp(-t*20)+.25*filtro(R.standard_normal(n),lambda w:gob(w,900,1.2))*np.exp(-t*90)*3)
def sonagli(v=1,d=.16):  # piattini di latta
    n=int(S*d); t=np.arange(n)/S; x=filtro(R.standard_normal(n),lambda w:gob(w,8200,.5)+.5*gob(w,5200,.2)); return v*(x/np.abs(x).max()+.12*sum(np.sin(2*np.pi*q*t) for q in (4870,6320,7710)))*np.exp(-t*5/d)*np.minimum(1,t/.004)
def castagnole(v=1): n=int(S*.05); t=np.arange(n)/S; return v*(np.sin(2*np.pi*1350*t)+.7*np.sin(2*np.pi*2150*t+1)+.4*R.standard_normal(n)*np.exp(-t*600))*np.exp(-t*130)
def campana(m,v=1,d=7): n=int(S*d); t=np.arange(n)/S; return v*sum(a*np.sin(2*np.pi*hz(m)*r*t+r)*np.exp(-t*q/d*3) for r,a,q in ((.5,.5,1),(1,.7,1.3),(1.19,.5,1.6),(1.5,.3,2),(2,.55,2.2),(2.74,.25,3.5),(3.76,.12,5)))*np.minimum(1,t/.003)

# ---------- nastro: due canali, un riverbero, e la coda che rientra all'inizio ----------
class Nastro:
    def __init__(s,sec): s.n=int(sec*S); s.x=np.zeros((2,s.n+S*9)); s.r=np.zeros((2,s.n+S*9))
    def metti(s,t,y,pan=0,ec=.2):
        i=int(t*S)%s.n; j=min(i+len(y),s.x.shape[1]); y=y[:j-i]; a=(pan+1)*np.pi/4
        for c,g in ((0,np.cos(a)),(1,np.sin(a))): s.x[c,i:j]+=y*g; s.r[c,i:j]+=y*(g*.7+.3)*ec
    def chiudi(s,coda=2.2,buio=3200):
        n=int(coda*1.6*S); t=np.arange(n)/S; N=s.x.shape[1]+n; o=np.zeros((2,N)); r=np.random.default_rng(3)
        for c in range(2):
            h=filtro(r.standard_normal(n),lambda f:1/(1+(f/buio)**2)*(f>140))*np.exp(-t*6.9/coda)*np.minimum(1,t/.02); h/=np.sqrt((h**2).sum())
            o[c]=np.fft.irfft(np.fft.rfft(s.r[c],2*N)*np.fft.rfft(h,2*N),2*N)[:N]; o[c,:s.x.shape[1]]+=s.x[c]
        y=np.zeros((2,s.n))
        for i in range(0,N,s.n): z=o[:,i:i+s.n]; y[:,:z.shape[1]]+=z
        return y

class Brano:
    def __init__(s,ott,batt,giro,giri,tr=0,coda=2.2,buio=3200):  # ott: secondi per ottavo; giro: accordi di mezza battuta o meno, [(accordo, ottavi)]
        s.o=ott; s.b=batt; s.tr=tr; s.acc=[]; t=0
        for _ in range(giri):
            for a,d in giro: s.acc.append((t,a,d)); t+=d
        s.len=t; s.A=Nastro(t*ott); s.B=Nastro(t*ott); s.c=(coda,buio)
    def voce(s,str_,L,da=0,ott=0,v=1,pan=0,ec=.35,N=None,orna=.25,lega=.96):
        N=N or s.A; pr=None
        for i,(t,m,d) in enumerate(L):
            m+=s.tr+ott; q=t+da+R.normal(0,.018); w=v*R.uniform(.88,1.05)*(1.08 if t%s.b==0 else 1); sc=None
            if d>=1.9 and orna>R.random() and str_ not in (battente,francese): N.metti((q-.22)*s.o,str_(m+2,.16*s.o+.03,w*.55),pan,ec)
            elif pr is not None and pr!=m and abs(pr-m)<4 and d>=1: sc=pr
            if str_ in (battente,francese): N.metti(q*s.o,str_(m,d*s.o,w,i),pan,ec)
            else: N.metti(q*s.o,str_(m,max(.07,d*s.o*lega-.03),w,sc),pan,ec)
            pr=m
    def tremolo(s,str_,L,da=0,ott=0,v=1,pan=0,N=None,passo=.5):
        for t,m,d in L:
            for k in range(int(d/passo)): (N or s.B).metti((t+da+k*passo+R.normal(0,.01))*s.o,str_(m+s.tr+ott,passo*s.o,v*(1 if k==0 else .7),k),pan,.3)
    def plettro(s,disegno,v=.3,pan=-.35,str_=battente,N=None,base=50,da=0,fino=1e9):  # rasgueado: 'G' giu', 'S' su, '.' tace, minuscolo piano; un segno per ottavo, da capo a ogni battuta
        N=N or s.A
        for t,a,d in s.acc:
            r,iv=acc(a); r=(r+s.tr)%12; L=sorted({base+(r+i-base)%12+12*z for i in iv for z in (0,1)})[:5]
            for k in range(int(d)):
                g=disegno[int(t+k)%s.b%len(disegno)]
                if g=='.' or not da<=t+k<fino: continue
                w=v*(1 if g.isupper() else .55)*R.uniform(.85,1.08); c=L if g in 'Gg' else L[::-1][:4]
                for i,m in enumerate(c): N.metti((t+k+R.normal(0,.012))*s.o+i*(.011 if g in 'Gg' else .007),str_(m,1.6*s.o,w*(1-.09*i),i),pan+i*.05,.2)
    def arpeggio(s,v=.4,pan=-.3,str_=francese,ordine=(0,2,1,3),passo=1,base=52,N=None,da=0,fino=1e9):
        for t,a,d in s.acc:
            r,iv=acc(a); r=(r+s.tr)%12; L=sorted(base+(r+i-base)%12+12*z for i in iv for z in (0,1)); k=0
            while k*passo<d-.01:
                if da<=t+k*passo<fino: (N or s.A).metti((t+k*passo+R.normal(0,.015))*s.o,str_(L[ordine[k%len(ordine)]],2.5*s.o,v*(1.1 if k==0 else .8)*R.uniform(.85,1.1),k),pan,.3)
                k+=1
    def bassi(s,quando=(0,),v=.5,str_=basso,N=None,base=36,quinta=False):
        for t,a,d in s.acc:
            r,iv=acc(a); m=base+(r+s.tr-base)%12
            for i,k in enumerate(quando):
                if k<d: (N or s.A).metti((t+k)*s.o,str_(m+(7 if quinta and i%2 else 0)-(12 if quinta and i%2 and m>43 else 0),min(3,d-k)*s.o,v),0,.12)
    def tamb(s,disegno,v=.5,N=None,f=95,pan=.25,passo=1,da=0,fino=1e9):  # D pollice, d piano, c piattini, C piattini forti, X tutti e due, k castagnole
        N=N or s.B; n=int(s.len/passo+.01)
        for i in range(n):
            g=disegno[i%len(disegno)]; t=(i*passo+R.normal(0,.012))*s.o; w=v*R.uniform(.85,1.1)
            if not da<=i*passo<fino: continue
            if g in 'DdX': N.metti(t,pelle(w*(1 if g!='d' else .5),f),pan*.4,.22)
            if g in 'DXC': N.metti(t,sonagli(w*.42,.2),pan,.2)
            if g in 'cd': N.metti(t,sonagli(w*.2,.09),pan,.15)
            if g=='k': N.metti(t,castagnole(w*.4),-pan-.2,.3)
    def tieni(s,note,v=.12,N=None,pan=0,str_=bordone): # note ferme per tutto il brano, a respiri che si accavallano
        d=s.len*s.o; k=max(1,round(d/9)); p=d/k
        for i in range(k):
            for j,m in enumerate(note): (N or s.A).metti(i*p+j*.7,str_(m+s.tr,p+.4,v),pan+(-.3,.3,0)[j%3],.4)
    def fine(s): return s.A.chiudi(*s.c),s.B.chiudi(*s.c)
unisci=lambda L,da:[(t+da,m,d) for t,m,d in L]
def g_mont(): return [('G',4),('B7',4),('Em',4),('C',2),('D',2)]
def g_carp(): return [('Em',8),('Am',4),('B',4)]
def g_vito(c): return [(a,6) for a in c.split()]

def monta(b,parti):  # una parte dopo l'altra: (melodia, voci), voce = (strumento, ottava, forza, posto, eco, abbellimenti). Dove la strofa finisce in pausa si aggiunge l'attacco del ritornello
    t=0
    for s,voci in parti:
        L,n=leggi(s)
        for st,ott,v,pan,ec,orna in voci:
            b.voce(st,L,t,ott,v,pan,ec,orna=orna)
            if s==RITORNELLO and t and prima in MONTANARA: b.voce(st,leggi(ATTACCO)[0],t-5,ott,v*.85,pan,ec,orna=0)
        t+=n; prima=s
    assert abs(t-b.len)<.01,(t,b.len)

# ---------- Gargano ----------
def titolo():  # la montanara da sola sulla battente, con la campana ferma sotto
    b=Brano(.34,8,g_mont(),7,-2,3.4,2600); b.arpeggio(.34,-.3,battente,(0,2,3,1),1,50)
    monta(b,[(MONTANARA[0],[(battente,0,1.25,.15,.5,0)]),(RITORNELLO,[(battente,0,.8,.15,.6,0)])]); b.bassi((0,),.4); b.tieni((40,47),.07); b.A.metti(0,campana(50,.35,8),0,.6); b.A.metti(56*.34*1.0,campana(50,.22,8),.2,.6); return b
def peschici():  # la Carpinese come una serenata di primo pomeriggio
    L,n=leggi(CARPINESE); b=Brano(.33,8,g_carp(),12,-2,2.6); b.arpeggio(.36,-.35,francese,(0,1,2,4,1,2,4,2),1,52); b.bassi((0,),.42)
    b.voce(battente,L,0,0,.62,.3,.4); b.voce(flauto,L,96,0,.2,.15,.6,orna=.5); b.plettro('G..g.gS.',.12,.4,battente,None,50,96)
    b.tamb('Dc.dDcc.',.55); b.tamb('..k.k.kk',.5); b.bassi((0,3,6),.42,N=b.B); return b
def segrete():  # la stessa melodia, sotto terra: bassa, rada, su un bordone
    L,n=leggi(CARPINESE); b=Brano(.43,8,g_carp(),6,-7,4.5,1500); b.tieni((40,47,52),.13); b.voce(coro,L,0,-12,.38,-.1,.9,orna=0); b.arpeggio(.2,.4,battente,(0,3),4,46)
    b.tamb('D.......d...d...',.8,None,58); b.bassi((0,4,6),.4,N=b.B); return b
def vieste():  # la montanara in riva al mare: flauto, chitarra, passo di barca
    b=Brano(.30,8,g_mont(),21,0,2.8); b.arpeggio(.36,-.35,francese,(0,2,3,1),1,50); b.bassi((0,3),.4); rit=(RITORNELLO,[(battente,0,.5,.3,.4,0),(flauto,12,.1,-.2,.6,0)])
    monta(b,[rit,(MONTANARA[0],[(flauto,0,.2,.2,.55,.45)]),rit,(STROFA_ROSE,[(organetto,0,.13,.2,.55,.3)]),rit,(STROFA_FONTE,[(flauto,0,.2,.2,.55,.35)])])
    b.plettro('G.gSg.gS',.13,.4,battente,None,52,80); b.tamb('DccdcDcc',.5); b.tamb('k..k..k.',.45); b.bassi((0,2,3),.36,N=b.B); return b
def monte():  # la montanara a passo di pellegrini: zampogna, tamburo, voci
    b=Brano(.36,8,g_mont(),11,-4,3.2,2600); b.tieni((40,47),.13); L,n=leggi(MONTANARA[0]); M,n=leggi(STROFA_ROSE); M+=unisci(leggi(RITORNELLO)[0],n); b.voce(ciaramella,L,0,0,.15,.15,.55,orna=.5); b.voce(coro,M,80,-12,.34,-.1,.7,orna=.1); b.voce(ciaramella,M,80,0,.07,.3,.6,orna=.4)
    b.plettro('G...g...',.2,-.35,battente,None,48); b.tamb('D.......d.......',.6,b.A,62); b.A.metti(0,campana(52-4,.2,7),.3,.7); b.tamb('D..dD.dd',.75,None,72); b.tamb('c.cc.cc.',.4); b.bassi((0,3),.42,N=b.B); return b
def grotta():  # Sancte Michael archangele, voci sole su un bordone
    PZ=dict(c=60,d=62,e=64,f=65,g=67,h=69,x=70,i=71,j=72); L=[]; t=2.0
    for w in CANTO.split():
        if w=='_': t+=1.1; continue
        for c in w.rstrip('.'): d=1.0 if len(w.rstrip('.'))==1 else .82; d*=2.4 if w[-1]=='.' else 1; L.append((t,PZ[c],d)); t+=d
    n=round(t+4); b=Brano(.46,8,[('Em',n)],1,-7,6.0,1700); b.voce(coro,L,0,0,.33,-.15,1.1,orna=0,lega=1.05); b.voce(coro,L,0,-12,.24,.2,1.1,orna=0,lega=1.05); b.tieni((40,52),.09)
    b.tamb('D......d',.9,None,52); b.tieni((47,53),.07,b.B,str_=coro); return b
SALVE='C4 E4 G4 A4 G4:3 | A4 C5 B4 A4 G4 A4 G4 G4:3' # Salve Regina, tono semplice (Liber usualis): soltanto il primo verso
def salve(da,passo): L,n=leggi(SALVE); return [(da+t*passo,m,d*passo*.97) for t,m,d in L]
def uria(): # la Carpinese sentita da sotto il lago di Carpino: gocce di carillon, una voce sola che canta la Salve Regina, le campane in fondo
    L,n=leggi(CARPINESE); b=Brano(.42,8,g_carp(),12,-5,5.6,1500); b.tieni((40,47,52),.12); b.arpeggio(.13,.3,carillon,(0,2,4,1),2,64); b.voce(flauto,L,0,0,.13,.3,1.0,orna=.4); b.voce(organetto,L,96,-12,.13,-.2,1.0,orna=.2); b.voce(coro,salve(8,2.5)+salve(104,2.5),0,-5,.34,.05,1.1,orna=0,lega=1.03)
    for i in range(4): b.A.metti(i*24*.42*2,campana([40,35,43,35][i],.2,8),[-.4,.3,.5,-.2][i],.9)
    b.tamb('D...d...D..d.d..',.75,None,50); b.bassi((0,3),.42,N=b.B); b.voce(violino,L,96,0,.13,-.3,.8,b.B,.3); b.tamb('..k...k.',.3); return b
def tauro(): # la stessa, pesante come un passo di bue: bordoni, tamburi bassi, e il coro che canta la Salve per farlo smettere
    L,n=leggi(CARPINESE); b=Brano(.215,8,g_carp(),18,-5,2.6,2400); b.tieni((28,40,47),.13); b.voce(ciaramella,L,0,-12,.26,-.2,.5,orna=.2); b.voce(organetto,L,96,-12,.17,.25,.5); b.voce(ciaramella,L,192,-12,.24,-.2,.5,orna=.3); b.plettro('G..gG..g',.28,-.35,battente,None,45); b.bassi((0,3,6),.6); b.tamb('D..D..D.',1.0,b.A,50); b.tamb('..c...cc',.4,b.A)
    b.tamb('D.dDD.dD',.9,None,62); b.voce(coro,salve(16,3.5)+salve(112,3.5)+salve(208,3.5),0,-5,.5,0,.9,b.B,0); b.tremolo(violino,L,0,0,.12,.4); b.tremolo(violino,L,192,0,.12,.4); b.plettro('GsgSgsGs',.18,.45); return b
def calena():  # la Carpinese come un vespro: voci basse, organetto in fondo alla navata, una campana ogni giro
    L,n=leggi(CARPINESE); b=Brano(.4,8,g_carp(),12,-3,4.4,2200); b.tieni((40,47,52),.1); b.voce(coro,L,0,-12,.4,-.15,.95,orna=.1); b.voce(organetto,L,96,0,.13,.25,.85,orna=.3); b.arpeggio(.26,-.35,battente,(0,2,4,2),2,48); b.A.metti(0,campana(47,.26,8),.2,.7); b.A.metti(96*.4,campana(47,.22,8),-.2,.7)
    b.tamb('D...d...D..d.d..',.7,None,56); b.bassi((0,4),.4,N=b.B); b.voce(violino,L,96,12,.1,.35,.6,b.B,.3); return b
def umbra():  # la montanara dentro il bosco: ciaramella lontana, flauto che risponde, passo lento
    b=Brano(.37,8,g_mont(),16,-6,4.6,1900); b.tieni((40,47),.12)
    monta(b,[(MONTANARA[0],[(ciaramella,0,.11,.4,.95,.4)]),(RITORNELLO,[(flauto,12,.13,-.4,.95,.1)]),(STROFA_FONTE,[(ciaramella,0,.11,.4,.95,.3)]),(RITORNELLO,[(flauto,12,.13,-.4,.95,.1)]),('-:16',[])])
    b.arpeggio(.24,.1,francese,(0,2,1,3),2,46); b.tamb('D.....d.D..d....',.8,None,54); b.tamb('..k...k.',.4); b.bassi((0,3),.4,N=b.B); b.plettro('G...g.G.',.16,-.35,battente,None,44); return b
def tremiti():  # la Carpinese portata al largo: l'arpeggio sale e scende come la risacca, il flauto risponde da lontano
    L,n=leggi(CARPINESE); b=Brano(.39,8,g_carp(),12,3,4.2,2400); b.arpeggio(.3,-.35,francese,(0,1,2,3,4,3,2,1),1,50); b.tieni((40,47),.1); b.voce(flauto,L,0,12,.17,.25,.9,orna=.5); b.voce(violino,L,96,0,.17,-.15,.8,orna=.3); b.voce(flauto,L,96,12,.07,.4,1.0)
    b.tamb('D..d..d.',.7,None,56); b.bassi((0,3),.42,N=b.B); b.voce(coro,L,96,-12,.22,0,.9,b.B,0); return b
def pizzomunno():  # la montanara diventa lamento, e poi mareggiata
    b=Brano(.205,8,g_mont(),19,2,1.8); rit=(RITORNELLO,[(battente,0,.55,-.3,.4,0),(violino,0,.15,.3,.4,0)]); P_=[(MONTANARA[1],[(violino,0,.24,.15,.4,.3)]),rit,(STROFA_FONTE,[(violino,0,.23,.15,.4,.2),(organetto,0,.09,-.2,.4,.2)]),rit,(STROFA_ROSE,[(violino,12,.17,.15,.45,.3)])]; monta(b,P_); t=0
    for m,_ in P_: L,n=leggi(m); b.tremolo(battente,L,t,12,.16,.45); t+=n
    b.plettro('G.gSg.GS',.24); b.bassi((0,3),.5); b.tamb('DccdcDcc',.6,b.A); b.tamb('D..D..D.',.85,None,60); b.plettro('GsgSgsGs',.2,.45); return b
def dama():  # la Carpinese che balla da sola nel castello
    L,n=leggi(CARPINESE); b=Brano(.19,8,g_carp(),18,1,2.6); b.arpeggio(.4,-.3,battente,(0,3,2,4,1,3,2,4),1,54); b.bassi((0,4),.5); b.voce(violino,L,0,0,.24,.15,.5,orna=.5); b.voce(violino,L,96,12,.13,.3,.6,orna=.3); b.voce(flauto,L,96,0,.16,-.2,.5); b.voce(violino,L,192,0,.24,.1,.5)
    b.tamb('D.cdDcc.',.55,b.A); b.tamb('DccDccDc',.75,None,78); b.tremolo(violino,L,0,12,.12,.4); b.tremolo(violino,L,192,12,.12,.4); b.bassi((0,2,4,6),.4,N=b.B); return b
def diomede():  # la Carpinese in marcia di guerra: due ciaramelle come un aulo doppio, e il coro dei compagni
    L,n=leggi(CARPINESE); b=Brano(.2,8,g_carp(),18,-2,2.2); b.tieni((40,47),.1); b.voce(ciaramella,L,0,0,.2,-.25,.4,orna=.3); b.voce(ciaramella,L,96,0,.17,-.3,.4); b.voce(ciaramella,L,96,12,.09,.35,.5); b.voce(coro,L,192,-12,.55,.1,.6,orna=0); b.voce(violino,L,192,12,.12,.3,.5,orna=.2)
    b.plettro('G..gG.gg',.26,-.35,battente,None,45); b.bassi((0,3,6),.5); b.tamb('D..D..DD',.85,b.A,64); b.tamb('D.dDd.DD',.85,None,76); b.tremolo(battente,L,0,12,.12,.4); b.tremolo(violino,L,192,12,.1,.4); b.plettro('GsgSgsGs',.18,.45); return b
def gargano():  # tutte e due le melodie del monte, coi tamburi bassi; alla fine risponde il canto della grotta
    b=Brano(.185,8,g_mont(),26,-5,2.4,2600); b.tieni((40,47),.11); rit=(RITORNELLO,[(ciaramella,0,.2,.25,.35,0),(battente,-12,.55,-.3,.3,0)])
    monta(b,[(MONTANARA[0],[(ciaramella,0,.25,.1,.4,.3)]),rit,(MONTANARA[2],[(coro,-12,.6,.1,.4,.1)]),rit,(STROFA_FONTE,[(ciaramella,0,.23,.1,.4,.2)]),(MONTANARA[1],[(ciaramella,0,.2,.2,.4,.25),(coro,-12,.5,-.2,.5,.1)])])
    b.plettro('G.gGg.GS',.26,-.35,battente,None,45); b.bassi((0,3),.55); b.tamb('D..D..d.',.95,b.A,60); b.tamb('c.cc.cCc',.45,b.A)
    b.tamb('DddDddDd',.8,None,74); b.plettro('GsgSgsGs',.2,.45); C=[(i*8,m,7.6) for i,m in enumerate(([64,67,69,67,64,62,64,64]*7)[:52])]; b.voce(coro,C,0,-12,.4,0,.9,b.B,0); return b

# ---------- dagli ulivi al Capo ----------
def _vito(o,tr,giri,**k): return Brano(o,6,g_vito('Am Am E E Am Am E E '*3+'Am Am Dm Dm Am Am E E '*2),giri,tr,**k)
def vito_note():
    L=[]; t=0
    for s in (VITO_A,VITO_B,VITO_B,VITO_C,VITO_C): M,n=leggi(s); L+=unisci(M,t); t+=n
    return L
def terra():  # la pizzica di San Vito rallentata fino a diventare una ninna nanna
    L=vito_note(); b=_vito(.29,0,1,coda=3.0,buio=2600); b.arpeggio(.34,-.3,francese,(0,2,3,1,3,2),1,52); b.bassi((0,),.42); b.voce(organetto,[q for q in L if q[0]<144],0,0,.13,.2,.6,orna=.3); b.voce(violino,[q for q in L if q[0]>=144],0,0,.16,.1,.6,orna=.4)
    b.tamb('DccDcc',.55); b.bassi((0,3),.4,N=b.B); b.plettro('G.sg.s',.16,.4,N=b.B); return b
def cavaliere():  # Fimmene fimmene, il canto del tabacco, in marcia
    L,n=leggi(FIMMENE); b=Brano(.2,6,[(a,6) for a in FIMMENE_A],2,-2,2.4,2600); b.voce(ciaramella,L,0,0,.16,.1,.45,orna=.4); b.voce(coro,L,0,-12,.3,-.2,.6,orna=0); b.voce(violino,L,n,0,.24,.15,.45,orna=.4); b.voce(coro,L,n,-12,.34,-.2,.6,orna=0)
    b.plettro('G.gG.S',.26,-.35,battente,None,45); b.bassi((0,3),.55); b.tamb('D..d.d',.95,b.A,58); b.tamb('c.cC.c',.45,b.A)
    b.tamb('DddDdd',.8,None,76); b.tremolo(battente,L,0,12,.17,.4); b.tremolo(battente,L,n,12,.17,.4); b.plettro('GsgSgs',.2,.45,N=b.B); return b
def _paulu(minore):
    L=[]; t=0
    for s in (PAULU_A,PAULU_B): M,n=leggi(s,0,minore); L+=unisci(M,t); t+=n
    r='Dm' if minore else 'D'; return L,t,[(r,12),('A7',12)]
def tarantata():  # Santu Paulu, il santo dei morsi, girato in minore
    L,n,g=_paulu(True); b=Brano(.133,6,g,16,0,1.8); b.voce(violino,L,0,0,.26,.15,.35,orna=.35); b.voce(violino,L,n,12,.15,.25,.35,orna=.3); b.voce(organetto,L,n,0,.13,-.2,.35)
    b.plettro('G.sG.s',.26); b.bassi((0,6),.55); b.tamb('DccDcc',.7,b.A); b.tamb('XcCXcC',.75,None,80); b.tremolo(violino,L,0,12,.12,.4,None,1); return b
def tarantata2():  # la pizzica di San Vito di corsa, col violino che trema
    L=vito_note(); b=_vito(.113,0,2,coda=1.6); b.voce(violino,L,0,12,.3,.15,.3,orna=.3); b.voce(organetto,L,240,0,.22,-.2,.3); b.voce(violino,L,240,12,.27,.15,.3); b.tremolo(violino,[q for q in L if q[0]>=144],240,12,.12,.35,b.A,1)
    b.plettro('GssGss',.24); b.bassi((0,3),.55); b.tamb('XccDcc',.65,b.A); b.tamb('D..D.D',.45,b.A,62); b.tamb('XcCXcC',.7,None,86); b.tremolo(battente,L,0,12,.14,-.45,None,1); b.tremolo(battente,L,240,12,.14,-.45,None,1); return b
def _rusciu():
    L=[]; t=0
    for s in (RUSCIU_R,RUSCIU_1,RUSCIU_2): M,n=leggi(s); L+=unisci(M,t); t+=n
    return L,t
def salento():  # Lu rusciu de lu mare
    L,n=_rusciu(); b=Brano(.36,4,[('Dm',8),('C',8)],round(n/16),0,3.2,2600); b.arpeggio(.32,-.3,francese,(0,2,3,1),1,50); b.bassi((0,),.42); b.voce(battente,[q for q in L if q[0]<32],0,0,.42,.3,.45); b.voce(flauto,[q for q in L if 32<=q[0]<144],0,0,.21,.1,.6,orna=.4); b.voce(violino,[q for q in L if q[0]>=144],0,0,.17,.1,.6,orna=.4)
    b.tamb('Dc.dDc.c',.5); b.bassi((0,3,4),.38,N=b.B); b.plettro('G.gs',.14,.4,N=b.B); return b
def leucasia():  # lo stesso mare, che si alza
    L,n=_rusciu(); b=Brano(.2,4,[('Dm',8),('C',8)],round(n/16),4,3.0); b.voce(violino,L,0,0,.24,.15,.5,orna=.4); b.voce(coro,[q for q in L if q[0]>=32],0,0,.16,-.2,.9,orna=0); b.plettro('GsgS',.22); b.bassi((0,3,4),.5); b.tamb('DccdcDcc',.6,b.A); b.tieni((38,45),.08)
    b.tamb('D..D..D.',.85,None,58); b.tremolo(violino,L,0,12,.12,.4); b.voce(coro,[(i*8,m,7.7) for i,m in enumerate([81,79]*(n and round(n/16)))],0,-12,.22,0,1,b.B,0); return b
def finale():  # Santu Paulu in maggiore: il morso e' passato
    L,n,g=_paulu(False); b=Brano(.165,6,g,16,0,2.2); b.voce(organetto,L,0,0,.17,.2,.4,orna=.35); b.voce(violino,L,n,0,.2,.1,.4,orna=.35); b.voce(flauto,L,n,12,.12,-.2,.5); b.plettro('G.sG.s',.26); b.bassi((0,6),.5); b.tamb('DccDcc',.6,b.A,95,.25,1,96); b.A.metti(0,campana(62,.25,7),0,.6); b.A.metti(192*.165,campana(62,.2,7),0,.6); b.tamb('c..c..',.2); return b

# ---------- il sogno: la tarantella del Gargano come la sente un bambino ----------
def carillon(m,d,v=1,k=0): # lamelle di un giocattolo a molla, un poco stonate
    n=int(S*min(2.6,d+1.6)); t=np.arange(n)/S; f=hz(m+.05*np.sin(m*7)); return v*.5*(np.sin(2*np.pi*f*t)*np.exp(-t*3.2)+.42*np.sin(2*np.pi*f*2.76*t)*np.exp(-t*7)+.2*np.sin(2*np.pi*f*5.4*t)*np.exp(-t*16))*np.minimum(1,t*900)
def sogno():  # ninna nanna: il carillon da solo, poi uno che la fischia da lontano
    b=Brano(.4,8,g_mont(),16,-3,4.8,2600); b.tieni((40,47,59),.08)
    monta(b,[(MONTANARA[0],[(carillon,12,.3,.1,.9,0)]),(RITORNELLO,[(carillon,12,.26,.1,.9,0),(flauto,12,.07,-.5,1,.1)]),(STROFA_FONTE,[(carillon,12,.3,.1,.9,0),(coro,-12,.1,-.1,1,0)]),(RITORNELLO,[(flauto,12,.11,-.3,1,.1)]),('-:16',[])])
    b.arpeggio(.13,-.3,carillon,(0,2,4,2),2,64); b.tamb('D.......d.......',.8,None,52); b.bassi((0,),.35,N=b.B); b.tamb('....k...',.25); return b
def scazzamurill():  # la stessa, di corsa: prima per gioco, poi coi tamburi di chi e' diventato grande
    b=Brano(.178,8,g_mont(),16,-3,2.6)
    monta(b,[(MONTANARA[0],[(carillon,12,.34,.2,.5,0),(organetto,0,.12,-.2,.4,.3)]),(RITORNELLO,[(ciaramella,0,.17,.2,.5,.4),(carillon,12,.28,-.3,.5,0)]),(STROFA_FONTE,[(carillon,12,.34,.2,.5,0),(violino,0,.16,-.25,.4,.4)]),(RITORNELLO,[(ciaramella,0,.17,.2,.5,.4),(violino,0,.13,-.3,.4,.3)]),('-:16',[])])
    b.plettro('G.gSg.gS',.24); b.bassi((0,3,6),.5); b.tamb('Dc.dDckc',.5,b.A); b.tieni((40,47),.07)
    L,n=leggi(MONTANARA[0]); b.tamb('D..D..D.',.95,None,56); b.tremolo(violino,L,0,12,.11,.35); b.tremolo(violino,leggi(STROFA_FONTE)[0],112 if n<112 else n,12,.11,.35); b.tamb('k.kkk.kk',.3); b.voce(coro,[(i*16+q,m,3.6) for i in range(16) for q,m in ((0,67),(4,71),(8,64),(12,66))],0,-12,.16,0,.9,b.B,0); return b

BRANI=dict(uria=uria,tauro=tauro,titolo=titolo,peschici=peschici,segrete=segrete,vieste=vieste,monte=monte,grotta=grotta,calena=calena,umbra=umbra,terra=terra,salento=salento,dama=dama,pizzomunno=pizzomunno,gargano=gargano,tremiti=tremiti,diomede=diomede,cavaliere=cavaliere,tarantata=tarantata,tarantata2=tarantata2,leucasia=leucasia,finale=finale,sogno=sogno,scazzamurill=scazzamurill)
SOLI=('titolo','finale') # senza secondo strato
def ogg(p,y,q): subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(S),'-ac','2','-i','-','-c:a','libvorbis','-q:a',q,str(p)],input=(y.T.clip(-1,1)*32767).astype('<i2').tobytes(),check=True)
def rendi(n,dove=pathlib.Path(os.environ.get('CONTRORA_MUSICHE') or Q)):
    global R; R=np.random.default_rng(sum(map(ord,n))); a,b=BRANI[n]().fine(); g=.105/np.sqrt((a**2).mean()); a*=g; b=b*g if n not in SOLI else b*0
    r=np.sqrt((b**2).mean()); b*=.085/r if r>.085 else 1
    k=.92/max(.92,np.abs(a+b).max()); a,b=(np.tanh(x*1.05)*.95 if k<1 else x for x in (a,b)) # solo i picchi si piegano
    ogg(dove/f'musica_{n}.ogg',a,'3'); s=f'{n}: {a.shape[1]/S:.1f} s, picco {np.abs(a).max():.2f}, insieme {np.abs(a+b).max():.2f}'
    if n not in SOLI: ogg(dove/f'musica_{n}_b.ogg',b,'2'); s+=f', secondo strato {np.sqrt((b**2).mean())/np.sqrt((a**2).mean()):.2f}'
    return s
if __name__=='__main__':
    with Pool(3) as p:
        for s in p.imap_unordered(rendi,sys.argv[1:] or BRANI): print(s,flush=True)
