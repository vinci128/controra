#!/usr/bin/env python3
# Sintetizza i versi dei nemici (suoni/v_*.wav) e gli ambienti (suoni/mare.ogg, vento.ogg). Servono numpy e ffmpeg.
# Uso: python3 strumenti/suoni.py [gruppo], poi strumenti/motore/godot --headless --path . --import
import numpy as np, wave, subprocess, pathlib
S=44100; R=np.random.default_rng(7); Q=pathlib.Path(__file__).resolve().parent.parent/'suoni'
def T(d): return np.arange(int(S*d))/S
def banda(x,a,b,k=.35):  # filtro a banda morbido in frequenza
    f=np.fft.rfftfreq(len(x),1/S); f[0]=1; o=np.log2(f)
    return np.fft.irfft(np.fft.rfft(x)/(1+np.exp((np.log2(a)-o)/k*3))/(1+np.exp((o-np.log2(b))/k*3)),len(x))
def rum(d): return R.standard_normal(int(S*d))
def inv(d,a,r,c=1.5): t=T(d); return np.minimum(t/a,1)*np.clip((d-t)/r,0,1)**c
def fase(f): return 2*np.pi*np.cumsum(f)/S
def voce(d,f0,forme,tremo=0,soffio=.2):  # corde vocali a denti di sega passate per le formanti
    t=T(d); f=np.interp(t/d,np.linspace(0,1,len(f0)),f0)*(1+tremo*np.sin(2*np.pi*6.5*t)+.012*banda(rum(d),1,18)*6); p=fase(f)
    x=sum(np.sin(p*k)/k for k in range(1,28))+soffio*rum(d); return sum(g*banda(x,c*.82,c*1.22) for c,g in forme)
def colpi(d,n,a,b,dec,f=(1500,5000)):  # tanti piccoli urti
    x=np.zeros(int(S*d))
    for _ in range(n):
        i=int(R.uniform(a,b)*S); m=min(len(x)-i,int(S*dec*8)); t=np.arange(m)/S; w=R.uniform(*f); x[i:i+m]+=R.uniform(.3,1)*np.exp(-t/dec)*(np.sin(2*np.pi*w*t)+.6*np.sin(2*np.pi*w*2.76*t+1)+.35*np.sin(2*np.pi*w*5.4*t))
    return x
def u(x): return x/(np.abs(x).max()+1e-9)
def scrivi(n,x,rms=.13):
    x=x-x.mean(); at=np.abs(x)>np.abs(x).max()*.08; x=x*rms/np.sqrt((x[at]**2).mean()); x=np.tanh(x*1.1)*.92; k=int(S*.008); x[:k]*=np.linspace(0,1,k); x[-k:]*=np.linspace(1,0,k)
    with wave.open(str(Q/f'v_{n}.wav'),'wb') as w: w.setparams((1,2,S,0,'NONE','')); w.writeframes((x*32767).astype('<i2').tobytes())
    print(n,'%.2f s, picco %.2f'%(len(x)/S,np.abs(x).max()))
def versi():
    e=inv(.75,.05,.55); scrivi('contadino',voce(.75,[120,138,96],[(520,1),(1050,.7),(2500,.35)],.02,.5)*e)
    t=T(.8); g=voce(.8,[95,110,80],[(380,1),(820,.6)],0,.25)*(.55+.45*np.sin(fase(14+9*np.sin(t*9)))); scrivi('pescatore',g*inv(.8,.04,.5)+.5*u(colpi(.8,16,.05,.6,.012,(300,900))))
    scrivi('fantoccio',u(banda(rum(.6),1800,8000)*np.abs(banda(rum(.6),6,30))*inv(.6,.01,.4))+.5*u(np.sin(fase(np.linspace(260,410,int(S*.6)))+3*np.sin(fase(np.full(int(S*.6),41.))))*inv(.6,.1,.3)))
    t=T(.7); scrivi('bandista',np.sin(fase(55+60*np.exp(-t*30)))*np.exp(-t*6)+.25*u(banda(rum(.7),200,1500))*np.exp(-t*35)+.35*voce(.7,[88,100,78],[(450,1),(900,.5)])*inv(.7,.15,.4))
    scrivi('galeotto',u(voce(.8,[84,105,72],[(480,1),(980,.7),(2300,.2)],0,.4)*inv(.8,.05,.5))+.6*u(colpi(.8,22,.02,.6,.02,(1700,4200))))
    scrivi('frate',voce(1.1,[110,110,98],[(330,1),(760,.45),(2300,.15)],.01,.3)*inv(1.1,.2,.6)+.7*voce(1.1,[165,165,147],[(340,1),(780,.4)],.012,.3)*inv(1.1,.3,.6))
    scrivi('schermidore',u(banda(rum(.4),1500,6000)*inv(.4,.02,.25,2.5))+.4*u(colpi(.4,1,.05,.06,.09,(2600,2700))))
    scrivi('musiva',u(colpi(.7,38,.0,.45,.007,(2200,6500)))+.35*u(voce(.7,[140,150,120],[(600,1),(1400,.5)])*inv(.7,.1,.4)))
    t=T(1.2); f=np.interp(t,[0,.2,.7,1.2],[190,330,300,170]); p=fase(f*(1+.02*np.sin(2*np.pi*23*t))); scrivi('elefante',banda(np.tanh(3*sum(np.sin(p*k)/k**.7 for k in range(1,18))),180,3200)*inv(1.2,.08,.5))
    scrivi('pietra',banda(rum(.9),90,900)*(.3+np.abs(banda(rum(.9),8,40))*9)*inv(.9,.08,.5)+.02*colpi(.9,10,.1,.7,.01,(500,1400)))
    scrivi('sirena',voce(1.1,[620,840,560],[(700,1),(1250,.7),(2900,.3)],.025,.08)*inv(1.1,.15,.6)+.4*voce(1.1,[930,1260,845],[(1200,1),(2600,.4)],.025,.05)*inv(1.1,.3,.6))
    scrivi('dama',voce(1.3,[330,415,311,294],[(560,1),(1000,.6),(2700,.3)],.03,.25)*inv(1.3,.25,.7))
    s=np.zeros(int(S*.9))
    for a in (0,.13,.26,.5): i=int(a*S); m=len(s)-i; t=np.arange(m)/S; s[i:]+=(banda(rum(m/S)[:m] if len(rum(m/S))>=m else np.resize(rum(m/S),m),4500,12000)+.02*np.sin(2*np.pi*150*t)*np.exp(-t*25)*20)*np.exp(-t*(14 if a<.5 else 6))
    scrivi('tarantata',u(s)+.6*u(voce(.9,[360,520,300],[(800,1),(1500,.7),(3100,.3)],.04,.5)*inv(.9,.05,.5)))
def giro(x,k):  # chiude l'anello: la coda sfuma sull'inizio
    n=int(k*S); a=np.sqrt(np.linspace(0,1,n)); y=x[:-n].copy(); y[:n]=y[:n]*a+x[-n:]*a[::-1]; return y
def ogg(n,x,rms=.12):
    x=x*rms/np.sqrt((x**2).mean()); x=np.tanh(x)
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(S),'-ac','2','-i','-','-c:a','libvorbis','-q:a','3',str(Q/f'{n}.ogg')],input=(x*32767).astype('<i2').tobytes(),check=True); print(n,'%.1f s'%(len(x)/S))
def ambienti():
    L=[]; d=26; t=T(d)
    for c in range(2):  # risacca: onde che montano e si ritirano, periodi diversi
        x=.25*u(banda(rum(d),40,400))
        for P,o in ((6.5,0),(8.67,2.1)): w=np.clip(np.sin(2*np.pi*(t+o+c*.25)/P),0,1)**2.2; r=np.clip(np.sin(2*np.pi*(t+o+c*.25-1.1)/P),0,1)**3; x+=.6*w*u(banda(rum(d),150,1800))+.4*r*u(banda(rum(d),1800,7000))
        L.append(giro(x,2))
    ogg('mare',np.stack(L,1)); L=[]; d=24; l=banda(rum(d),.05,.35); l/=l.std()
    for c in range(2): x=u(banda(rum(d),120,520))*(1+.45*l)+.35*u(banda(rum(d),480,760,.12))*np.clip(.5+.6*l,0,3); L.append(giro(x,2))
    ogg('vento',np.stack(L,1))
def campana():  # bronzo grande: i parziali di una campana accordata in minore, che battono e si spengono uno dopo l'altro; poi il mare la rimanda
    d=9; t=T(d); f0=196.; L=[]
    for c in range(2):
        x=np.zeros(len(t))
        for r,g,dec in ((.5,.55,5.2),(1,1,3.4),(1.183,.8,2.9),(1.506,.35,2.0),(2,.9,2.1),(2.51,.4,1.1),(2.66,.3,1.0),(3.01,.35,.8),(4.17,.28,.5),(5.43,.2,.32),(6.8,.14,.2)):
            b=.35+.25*r; x+=g*np.exp(-t/dec)*(np.sin(2*np.pi*f0*r*t+c*.4)+.55*np.sin(2*np.pi*(f0*r+b)*t+1.3+c*.9))
        x*=np.minimum(t/.003,1); x+=.5*u(banda(rum(d),900,6000))*np.exp(-t*55); e=banda(x,90,900)  # il battaglio, e l'eco senza gli acuti
        for a,g in ((1.15+.06*c,.2),(1.9-.07*c,.1)): i=int(a*S); x[i:]+=g*e[:-i]
        L.append(x*np.clip((d-t)/2.5,0,1))
    ogg('campana',np.stack(L,1),.1)
def leggende():
    s=np.zeros(int(S*1.1))
    for i in range(6): a=int(S*(.02+.145*i)); y=voce(.13,[560+50*(i%2)-28*i,700-30*i,520-28*i],[(900,1),(1900,.8),(3300,.4)],0,.25)*inv(.13,.012,.09); s[a:a+len(y)]+=y*(1-.09*i)
    scrivi('folletto',s)
    x=voce(.8,[430,640,700,610,400],[(850,1),(1500,.8),(3000,.35)],.02,.08); y=voce(.8,[430,640,700,610,400],[(500,1),(2300,.6)],.02,.08); m=np.clip(T(.8)/.35,0,1); scrivi('gatta',(y*(1-m)+x*m)*inv(.8,.09,.45))
def tremiti():
    b=np.zeros(int(S*1.35)) # la berta piange come un neonato: due vagiti e un singhiozzo
    for a0,d0,f0 in ((0,.5,[520,690,640,500]),(.52,.55,[560,760,700,470]),(1.1,.22,[600,520,430])): q=voce(d0,f0,[(950,1),(1700,.8),(3100,.45)],.05,.12)*inv(d0,.05,.16); i=int(a0*S); b[i:i+len(q)]+=q
    scrivi('berta',b)
def baborca(): # il gallo e l'asino della cisterna
    s=np.zeros(int(S*1.75))
    for a0,d0,f0 in ((0,.16,[620,760,700]),(.2,.2,[700,880,820]),(.44,1.2,[820,1120,1180,1120,960,560])): q=voce(d0,f0,[(1150,1),(2100,.9),(3600,.5)],.025,.15)*inv(d0,.02,d0*.35); i=int(a0*S); s[i:i+len(q)]+=q
    scrivi('gallo',s); s=np.zeros(int(S*2.5))
    for i in range(4):
        for a0,d0,f0,g in ((0,.26,[420,560,520],.55),(.29,.3,[210,190,150],1)): q=voce(d0,f0,[(620,1),(1250,.8),(2600,.4)],.05,.7 if g<1 else .35)*inv(d0,.03,.1)*g*(1-.13*i); k=int((a0+.61*i)*S); s[k:k+len(q)]+=q[:len(s)-k]
    scrivi('asino',s)
def uria(): # il muggito del lago, e l'acqua che si chiude sopra la testa
    d=2.4; t=T(d); x=voce(d,[62,92,104,98,70,52],[(260,1),(620,.7),(1150,.25)],.03,.25)*inv(d,.35,1.1); y=voce(d,[31,46,52,49,35,26],[(140,1),(300,.6)],.02,.1)*inv(d,.5,1.0); scrivi('tauro',u(x)+.6*u(y)+.15*u(banda(rum(d),60,260))*inv(d,.3,1.2))
    d=1.3; t=T(d); s=u(banda(rum(d),180,1400)*np.exp(-t*5))+.5*u(banda(rum(d),1500,5000)*np.exp(-t*14))
    for _ in range(26): a=R.uniform(.08,1.0); i=int(a*S); m=int(S*.06); q=np.arange(m)/S; f0=R.uniform(260,900); s[i:i+m]+=.35*R.uniform(.3,1)*np.sin(2*np.pi*(f0*q+f0*5*q*q))*np.exp(-q*60)
    scrivi('acqua',s*inv(d,.005,.6))
if __name__=='__main__':
    import sys
    if len(sys.argv)>1: globals()[sys.argv[1]]() # un gruppo solo: versi, ambienti, leggende, tremiti, baborca, uria, campana
    else: versi(); ambienti(); leggende(); tremiti(); baborca(); uria(); campana()

