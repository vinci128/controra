#!/usr/bin/env python3
# Monta il video di presentazione: monta.py <riprese dei luoghi> <riprese dei combattimenti> <uscita.mp4>
import subprocess,sys
L,C,O=sys.argv[1:4]; FPS=60
def pezzi(d,f): return {r.split()[1]:int(r.split()[2]) for r in open(f'{d}/{f}.txt') if r.startswith('PEZZO')}
# cartella, ripresa, pezzo, da (s dentro il pezzo), durata, effetti
T=[(L,'luoghi2','largo',0,4.2,0),(L,'luoghi','piazza',0,3.8,0),(L,'luoghi','baia',0,3.6,0),(L,'luoghi','umbra',0,3.6,0),(L,'luoghi2','sedie',0,3.2,0),
(C,'zuffe','z_piazza',.6,2,1),(C,'zuffe','z_scala',2.0,2,1),(C,'zuffe','z_uliveto',.5,2,1),
(L,'luoghi','trani',.5,2.2,0),(L,'luoghi','vieste',.5,2.2,0),(L,'luoghi2','tremiti',.5,2.2,0),(L,'luoghi','uria',.2,2.6,0),
(C,'capi1','b_dama',.6,2.3,1),(C,'capi1','b_pizzomunno',1.4,2.3,1),(C,'capi2','b_diomede',.8,2.3,1),(C,'capi2','b_tarantata',1.2,2.3,1),(C,'capi2','b_gargano',1.2,2.3,1),(C,'capi2','b_tauro',2.2,2.5,1),
(L,'cartello','cartello',0,5.5,0)]
a=[]; f=''; n=''
for i,(d,r,p,da,q,e) in enumerate(T):
	a+=['-ss',f'{pezzi(d,r)[p]/FPS+da:.3f}','-t',str(q),'-i',f'{d}/{r}.avi']
	f+=f'[{i}:v]scale=1920:1080:flags=lanczos,fps=60,setsar=1,format=yuv420p[v{i}];[{i}:a]aresample=48000,aformat=channel_layouts=stereo,volume={.8*e},apad,atrim=0:{q},afade=t=in:d=0.05,afade=t=out:st={q-.15}:d=0.15[a{i}];'; n+=f'[v{i}][a{i}]'
tot=sum(t[4] for t in T); k=len(T); svolta=sum(t[4] for t in T[:5])
for m in ['titolo','tarantata','tarantata_b']: a+=['-i',f'suoni/musica_{m}.ogg']
ms=int(svolta*1000)
f+=f'{n}concat=n={k}:v=1:a=1[v][e];[{k}:a]aresample=48000,atrim=0:{svolta+.4},afade=t=out:st={svolta-.8}:d=1.2[m1];[{k+1}:a][{k+2}:a]amix=2:normalize=0,aresample=48000,atrim=0:{tot-svolta},adelay={ms}|{ms}[m2];[e][m1][m2]amix=3:normalize=0:duration=longest,atrim=0:{tot},afade=t=out:st={tot-2.5}:d=2.5,loudnorm=I=-15:TP=-1.5[A];[v]fade=t=in:d=0.6,fade=t=out:st={tot-.8}:d=0.8[V]'
subprocess.run(['ffmpeg','-y','-v','error',*a,'-filter_complex',f,'-map','[V]','-map','[A]','-c:v','libx264','-preset','fast','-crf','20','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-ar','48000','-movflags','+faststart','-t',str(tot),O],check=True)
print('durata',tot)
