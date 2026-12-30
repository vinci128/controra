#!/bin/bash
# Prepara Controra per Windows e Linux in dist/. Servono i modelli di esportazione in strumenti/motore/modelli
set -e
cd "$(dirname "$0")/.."; V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot); G=strumenti/motore/godot
mkdir -p dist/windows dist/linux; touch dist/.gdignore
$G --headless --path . --import >/dev/null 2>&1
$G --headless --path . --export-release Windows dist/windows/Controra.exe
$G --headless --path . --export-release Linux dist/linux/Controra.x86_64
for d in windows linux; do
	cp LICENSE dist/$d/LICENZA-Controra.txt; mkdir -p dist/$d/licenze; cp font/*.OFL modelli/LICENZA-Quaternius.txt dist/$d/licenze/
	$G --headless --path . -s strumenti/licenze.gd -- "$PWD/dist/$d/licenze/Godot.txt" >/dev/null
done
cp strumenti/leggimi-windows.txt dist/windows/LEGGIMI.txt; sed -i 's/$/\r/' dist/windows/LEGGIMI.txt; cp strumenti/leggimi-linux.txt dist/linux/LEGGIMI.txt
python3 -I - "$V" <<'P'
import sys,zipfile,tarfile,pathlib
v=sys.argv[1]; b=pathlib.Path('dist')
with zipfile.ZipFile(b/f'Controra-{v}-windows-x64.zip','w',zipfile.ZIP_DEFLATED) as z:
    for f in sorted((b/'windows').rglob('*')):
        if f.is_file(): z.write(f,'Controra/'+str(f.relative_to(b/'windows')))
with tarfile.open(b/f'Controra-{v}-linux-x86_64.tar.gz','w:gz') as t:
    def anon(i): i.uid=i.gid=0; i.uname=i.gname=''; return i
    t.add(b/'linux','Controra',filter=anon)
P
ls -la dist
