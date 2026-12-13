@echo off
rem Goi XeLaTeX cua MSYS2 voi cac duong dan TeX day du (dung cho VS Code)
set "PATH=C:\msys64\ucrt64\bin;%PATH%"
set "TEXMFROOT=C:/msys64/ucrt64/share"
set "TEXMFLOCAL=C:/msys64/ucrt64/local/share/texmf"
set "TEXMFSYSVAR=C:/msys64/ucrt64/var/lib/texmf"
set "TEXMFSYSCONFIG=C:/msys64/ucrt64/etc/texmf"
set "OSFONTDIR=C:/Windows/Fonts;C:/msys64/ucrt64/share/fonts;C:/msys64/ucrt64/share/texmf-dist/fonts/opentype;C:/msys64/ucrt64/share/texmf-dist/fonts/truetype"
"C:\msys64\ucrt64\bin\xelatex.exe" %*
