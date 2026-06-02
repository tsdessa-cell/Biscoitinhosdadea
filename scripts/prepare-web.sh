#!/usr/bin/env bash
set -euo pipefail

ZIP_FILE="AndroidStudioProjects.zip"
HTML_IN_ZIP="AndroidStudioProjects/PDVBiscoito3/app/src/main/assets/pdv_biscoito_etapa1.html"
LOGO_IN_ZIP="AndroidStudioProjects/PDVBiscoito3/app/src/main/assets/logo_biscoitinhos_dea.jpg"

if [ ! -f "$ZIP_FILE" ]; then
  echo "Nao encontrei $ZIP_FILE na raiz do repositorio."
  exit 1
fi

command -v unzip >/dev/null 2>&1 || {
  echo "O comando unzip nao esta instalado."
  exit 1
}

mkdir -p web
unzip -p "$ZIP_FILE" "$HTML_IN_ZIP" > web/index.html
unzip -p "$ZIP_FILE" "$LOGO_IN_ZIP" > web/logo_biscoitinhos_dea.jpg

python3 - <<'PY'
from pathlib import Path
path = Path('web/index.html')
text = path.read_text(encoding='utf-8', errors='replace')
marker = "document.addEventListener('DOMContentLoaded',function(){render();if(window.Android&&Android.carregarTudo&&!LOCAL_INICIAL)Android.carregarTudo();});"
web_mode = """if(!window.Android){
usuarioFirebase=function(){return db?.sync?.user||'web-local'};
agendarSyncAuto=function(){clearTimeout(syncAutoTimer);syncAutoTimer=setTimeout(()=>{try{garantir();db.sync.lastUploadAt=new Date().toISOString();db.sync.user=usuarioFirebase();localStorage.setItem(K,JSON.stringify(db));renderSyncStatus()}catch(e){toast('Erro ao salvar no navegador: '+e.message)}},600)};
enviarTudoFirebase=function(){garantir();db.sync.lastUploadAt=new Date().toISOString();db.sync.user=usuarioFirebase();S(false);toast('Dados salvos no navegador. Use Exportar backup para guardar uma copia.')};
baixarTudoFirebase=function(){toast('No app web, restaure usando Importar backup JSON em Diagnostico.')};
sairApp=function(){toast('App web aberto no navegador.')};
migrarFotosProdutos=function(){toast('Migracao de fotos disponivel apenas no app Android.')};
}
"""
if web_mode not in text:
    if marker not in text:
        raise SystemExit('Nao encontrei o ponto de ajuste do modo web no HTML.')
    text = text.replace(marker, web_mode + marker)
path.write_text(text, encoding='utf-8')
PY

echo "Versao web pronta em ./web"
echo "Para publicar: firebase deploy --only hosting"
