// Esporta il mondo di Controra (Three.js) dal gioco in esecuzione: geometrie, griglie di percorribilita', luci, testi.
// node esporta.mjs <app> <uscita> <porta>
import {spawn} from 'child_process';import fs from 'fs';import os from 'os';import path from 'path';
const [,,dir,out,port]=process.argv;fs.mkdirSync(out,{recursive:true});const sl=ms=>new Promise(r=>setTimeout(r,ms));
const dati=fs.mkdtempSync(path.join(os.tmpdir(),'esp-'));
const p=spawn(dir+'/controra',['--finestra','--ozone-platform=headless','--mute-audio','--remote-debugging-port='+port],{env:{...process.env,CONTRORA_DATI:dati},stdio:'ignore'});
let ws;for(let i=0;i<60&&!ws;i++){await sl(250);try{const t=(await(await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x=>x.type=='page');if(t){const w=new WebSocket(t.webSocketDebuggerUrl);await new Promise((r,j)=>{w.onopen=r;w.onerror=j});ws=w}}catch(e){}}
let id=0;const pend={};ws.onmessage=m=>{const d=JSON.parse(m.data);if(d.id)pend[d.id]?.(d)};
const cmd=(method,params={})=>new Promise(r=>{pend[++id]=r;ws.send(JSON.stringify({id,method,params}))});
const ev=async x=>{const r=(await cmd('Runtime.evaluate',{expression:x,returnByValue:true,awaitPromise:true})).result;if(r.exceptionDetails)throw Error(r.exceptionDetails.exception?.description?.slice(0,600));return r.result.value};
setTimeout(()=>{console.log('TEMPO SCADUTO');p.kill();process.exit(1)},110000);
await cmd('Runtime.enable');for(let i=0;i<40&&!await ev(`typeof loop=='function'&&!$('bNew').disabled`);i++)await sl(250);
const pagina=()=>{
 loop=()=>{};S=newSave();scene.updateMatrixWorld(true);window.__b={};
 const b64=u8=>{let s='';for(let i=0;i<u8.length;i+=32768)s+=String.fromCharCode(...u8.subarray(i,i+32768));return btoa(s)};
 const via=new Set([sky,sea,ring,pts,dust,lost,P.rg.root,...fogs,...E.map(e=>e.rg.root),...GENTE.filter(q=>q.att).map(q=>q.att.rg.root),...items.map(q=>q.m),...PAG.map(q=>q.f),...REL.filter(q=>q.g).map(q=>q.g)]);
 for(const f of focare){via.add(f.br);f.fl.forEach(m=>via.add(m))}
 const zona=z=>z<-800?'segrete':z<-200?'peschici':z<400?'terra':z<1600?'salento':'vieste';
 const G={},righe=[],luci=[],raggi=[],piani=[],tex={};const v=new V3(),bb=new THREE.Box3();
 const vai=o=>{if(via.has(o)||!o.visible&&!o.isGroup)return;for(const c of o.children)vai(c);if(o.isInstancedMesh&&o.userData.erba)return;
  const m=o.material,g=o.geometry;if(!m||m.isShaderMaterial||m.isSpriteMaterial)return;
  if(o.isPoints){if(m.vertexColors||!m.map)return;const a=g.attributes.position;for(let i=0;i<a.count;i++){v.fromBufferAttribute(a,i).applyMatrix4(o.matrixWorld);luci.push([v.x,v.y,v.z,m.size])}return}
  if(o.isLineSegments){const a=g.attributes.position;for(let i=0;i<a.count;i++){v.fromBufferAttribute(a,i).applyMatrix4(o.matrixWorld);righe.push(v.x,v.y,v.z)}return}
  if(!o.isMesh)return;const col=m.color?[m.color.r,m.color.g,m.color.b]:[1,1,1];
  if(m.map&&m.isMeshLambertMaterial){bb.setFromObject(o);const c=m.map.image,k=c.toDataURL('image/png');let n=Object.keys(tex).find(n=>tex[n]==k);if(!n){n='t'+Object.keys(tex).length;tex[n]=k}piani.push({tex:n,w:c.width,h:c.height,rep:[m.map.repeat.x,m.map.repeat.y],b:[bb.min.x,bb.min.y,bb.min.z,bb.max.x,bb.max.y,bb.max.z],tondo:g.type=='CircleGeometry',tri:g.type});return}
  if(m.map)return;if(m.transparent&&m.isMeshBasicMaterial){const k=o.matrixWorld;raggi.push({t:g.type,p:g.parameters,m:k.toArray(),c:'#'+m.color.getHexString(),o:m.opacity});return}
  const tipo=m.isMeshBasicMaterial?'luce':m.isMeshLambertMaterial&&m.vertexColors?'mondo':'tela';
  const inst=o.isInstancedMesh?o.count:1,M=new THREE.Matrix4(),ge=g.index?g.toNonIndexed():g,a=ge.attributes.position,cc=ge.attributes.color;
  for(let n=0;n<inst;n++){M.copy(o.matrixWorld);if(o.isInstancedMesh){const q=new THREE.Matrix4();o.getMatrixAt(n,q);M.multiply(q)}const gira=M.determinant()<0;
   for(let i=0;i<a.count;i+=3){const t=[];for(let k=0;k<3;k++){const j=i+(gira?[0,2,1][k]:k);v.fromBufferAttribute(a,j).applyMatrix4(M);const c=m.vertexColors&&cc?[cc.getX(j)*col[0],cc.getY(j)*col[1],cc.getZ(j)*col[2]]:col;t.push([v.x,v.y,v.z,...c])}
    const x=(t[0][0]+t[1][0]+t[2][0])/3,z=(t[0][2]+t[1][2]+t[2][2])/3,k=zona(z)+'|'+tipo+'|'+Math.floor(x/48)+'_'+Math.floor(z/48);const q=G[k]=G[k]||{p:[],c:[]};for(const w of t){q.p.push(w[0],w[1],w[2]);q.c.push(...[3,4,5].map(i=>Math.max(0,Math.min(255,Math.round(w[i]*255)))))}}}};
 vai(scene);
 const idx=[];let tot=0;for(const k in G){idx.push([k,G[k].p.length/9]);tot+=G[k].p.length/9;window.__b['g:'+k]=[b64(new Uint8Array(new Float32Array(G[k].p).buffer)),b64(new Uint8Array(G[k].c))]}
 // griglie
 const griglie={},PS=.2,Z={terra:[-14,274],peschici:[-700,-380],segrete:[-1210,-1005],salento:[996,1232],vieste:[1990,2256]};
 const tutti=v=>{for(const k in gates)gates[k]=v};
 for(const n in Z){const[z0,z1]=Z[n];tutti(true);let x0=1e9,x1=-1e9;for(let z=z0;z<=z1;z+=.5)for(let x=-150;x<=150;x+=.5)if(inWalk(x,z)){x0=Math.min(x0,x);x1=Math.max(x1,x)}
  x0=Math.floor(x0-3);x1=Math.ceil(x1+3);const W=Math.round((x1-x0)/PS)+1,H=Math.round((z1-z0)/PS)+1,d=new Uint8Array(W*H),q=new Float32Array(W*H);
  for(let j=0;j<H;j++)for(let i=0;i<W;i++){const x=x0+i*PS,z=z0+j*PS;d[j*W+i]=inWalk(x,z)?1:0;q[j*W+i]=quota(x,z)}
  Object.keys(gates).forEach((g,k)=>{gates[g]=false;for(let j=0;j<H;j++)for(let i=0;i<W;i++)if(d[j*W+i]==1&&!inWalk(x0+i*PS,z0+j*PS))d[j*W+i]=2+k;gates[g]=true});
  griglie[n]={x0,z0,w:W,h:H,passo:PS};window.__b['m:'+n]=[b64(d),b64(new Uint8Array(q.buffer))]}
 const J=o=>JSON.parse(JSON.stringify(o,(k,v)=>k=='kf'||k=='i'&&typeof v=='string'||k=='f'||k=='fl'||k=='br'||k=='g'&&v&&v.isObject3D||v instanceof HTMLElement?undefined:v));
 const pers=PAG.map(p=>({id:p.id,a:p.a,n:p.n,x:p.x,z:p.z,t:p.t,m:p.m}));
 return{idx,tot,griglie,cancelli:Object.keys(gates),cols,luci,righe,raggi,piani,tex,segLuci:SEG.luci.map(l=>[l[0],l[1],l[2],l[3].r,l[3].g,l[3].b,l[4]]),
  lum:[0,1].map(s=>({p:lum[s],c:lumC[s]})),fogs:fogs.map(f=>{const p=f.getWorldPosition(new V3());return[p.x,p.y,p.z,f.geometry.parameters.width]}),
  focare:focare.map(f=>({x:f.x,y:f.y,z:f.z,yaw:f.yaw||0,n:f.n})),spawn:SPAWN,items:ITEMS,et:J(ET),pa:J(PA),armi:WEAPONS,pag:pers,rel:REL.map(r=>({id:r.id,n:r.n,m:r.m,e:r.e,x:r.x,z:r.z,svg:r.i})),intro:INTRO,scene:SCENE,
  gente:GENTE.map(q=>({id:q.id,t:q.t,n:q.n,x:q.x,z:q.z,yaw:q.yaw})),usi:USI,cammino:CAMMINO,punti:{pes:PES.cunicolo,su:SEG.su,giu:SEG.giu,gal:SEG.gal,Y:SEG.Y,uscita:VIE.uscita,arenaS:SAL.arena},nmare:-14}};
const R=await ev(`(${pagina})()`);
for(const n in R.tex)fs.writeFileSync(`${out}/${n}.png`,Buffer.from(R.tex[n].split(',')[1],'base64'));delete R.tex;
// un file solo: [per ogni gruppo: posizioni float32, colori uint8]
const pezzi=[];let off=0;R.gruppi=[];for(const[k,n]of R.idx){const[a,b]=await ev(`__b[${JSON.stringify('g:'+k)}]`),A=Buffer.from(a,'base64'),B=Buffer.from(b,'base64');R.gruppi.push({k,n,o:off});pezzi.push(A,B);off+=A.length+B.length}delete R.idx;
fs.writeFileSync(`${out}/mondo.bin`,Buffer.concat(pezzi));
for(const n in R.griglie){const[a,b]=await ev(`__b[${JSON.stringify('m:'+n)}]`);fs.writeFileSync(`${out}/griglia_${n}.bin`,Buffer.concat([Buffer.from(a,'base64'),Buffer.from(b,'base64')]))}
fs.writeFileSync(`${out}/mondo.json`,JSON.stringify(R));console.log('triangoli',R.tot,'byte',off,'gruppi',R.gruppi.length);for(const k of['luci','raggi','piani','cols','segLuci','fogs','focare','spawn','pag','rel'])console.log(k,R[k].length);console.log(R.griglie,R.piani);
p.kill();process.exit(0);
