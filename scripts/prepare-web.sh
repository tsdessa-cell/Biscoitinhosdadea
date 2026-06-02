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

cat > web/firebase-web.js <<'JS'
(function(){
  if (window.Android) return;

  var firebaseConfig = {
    apiKey: "AIzaSyC_oHL4r9Y-PPcl_cTDQXjFF7kZJMTvPbg",
    authDomain: "pdv-biscoito.firebaseapp.com",
    databaseURL: "https://pdv-biscoito-default-rtdb.firebaseio.com",
    projectId: "pdv-biscoito",
    storageBucket: "pdv-biscoito.firebasestorage.app",
    messagingSenderId: "326589033522"
  };

  var auth = null;
  var realtime = null;
  var currentUser = null;
  var saveTimer = 0;
  var loadingRemote = false;

  function escapeHtml(value){
    return String(value || '').replace(/[&<>"']/g, function(c){
      return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];
    });
  }

  function showToast(message){
    if (typeof toast === 'function') toast(message);
    else console.log(message);
  }

  function rootRef(){
    if (!currentUser || !realtime) return null;
    return realtime.ref('pdv_biscoito/usuarios/' + currentUser.uid);
  }

  function ensureDb(){
    if (typeof garantir === 'function') garantir();
    if (!window.db) window.db = {};
    if (!db.sync) db.sync = {};
  }

  function saveLocal(markUpload){
    ensureDb();
    if (markUpload) db.sync.lastUploadAt = new Date().toISOString();
    db.sync.user = usuarioFirebase();
    localStorage.setItem(K, JSON.stringify(db));
    if (typeof renderSyncStatus === 'function') renderSyncStatus();
  }

  function requireLogin(){
    if (currentUser) return true;
    showLoginPanel();
    showToast('Entre com email e senha para sincronizar com o Android.');
    return false;
  }

  async function uploadAll(silent){
    if (!requireLogin()) return false;
    ensureDb();
    db._syncUser = currentUser.uid;
    db._syncAt = Date.now();
    db.sync.lastUploadAt = new Date().toISOString();
    db.sync.user = usuarioFirebase();
    saveLocal(false);
    await rootRef().set(JSON.parse(JSON.stringify(db)));
    if (!silent) showToast('Backup enviado para o Firebase.');
    return true;
  }

  async function downloadAll(confirmBefore){
    if (!requireLogin()) return false;
    if (confirmBefore && !confirm('Baixar o backup do Firebase e substituir os dados deste navegador? O app criara um ponto de restauracao antes.')) return false;
    var snap = await rootRef().get();
    if (!snap.exists()) {
      showToast('Nenhum backup encontrado para este usuario.');
      return false;
    }
    loadingRemote = true;
    try {
      if (typeof receberTudoFirebase === 'function') receberTudoFirebase(snap.val());
      else {
        window.db = snap.val();
        saveLocal(false);
        if (typeof render === 'function') render();
      }
      showToast('Backup baixado do Firebase.');
    } finally {
      loadingRemote = false;
    }
    return true;
  }

  function showLoginPanel(){
    var panel = document.getElementById('firebaseWebLogin');
    if (panel) {
      panel.style.display = currentUser ? 'none' : 'flex';
      return;
    }

    panel = document.createElement('div');
    panel.id = 'firebaseWebLogin';
    panel.innerHTML = '<div class="fw-card">'
      + '<h2>Entrar no PDV</h2>'
      + '<p>Use o mesmo email e senha do app Android para sincronizar os dados.</p>'
      + '<input id="fwEmail" type="email" placeholder="Email" autocomplete="email">'
      + '<input id="fwSenha" type="password" placeholder="Senha" autocomplete="current-password">'
      + '<button id="fwEntrar">Entrar</button>'
      + '<button id="fwCriar" class="secundario">Criar acesso</button>'
      + '<small id="fwErro"></small>'
      + '</div>';
    document.body.appendChild(panel);

    var style = document.createElement('style');
    style.textContent = '#firebaseWebLogin{position:fixed;inset:0;background:rgba(32,35,43,.72);z-index:99999;display:flex;align-items:center;justify-content:center;padding:18px}'
      + '#firebaseWebLogin .fw-card{width:min(420px,100%);background:#fff;border-radius:8px;padding:22px;box-shadow:0 18px 48px rgba(0,0,0,.24);color:#344052}'
      + '#firebaseWebLogin h2{margin:0 0 8px;font-size:24px}#firebaseWebLogin p{margin:0 0 16px;color:#6b7280;font-size:14px}'
      + '#firebaseWebLogin input{width:100%;margin:7px 0;padding:12px;border:1px solid #dfe4eb;border-radius:8px;font-size:16px}'
      + '#firebaseWebLogin button{width:100%;min-height:44px;border:0;border-radius:8px;margin-top:9px;background:#35ccb0;color:#fff;font-weight:900;font-size:16px}'
      + '#firebaseWebLogin button.secundario{background:#fff;color:#344052;border:1px solid #dfe4eb}'
      + '#firebaseWebLogin small{display:block;color:#b42318;margin-top:10px;min-height:18px;font-weight:700}';
    document.head.appendChild(style);

    document.getElementById('fwEntrar').onclick = function(){ signIn(false); };
    document.getElementById('fwCriar').onclick = function(){ signIn(true); };
  }

  async function signIn(createAccount){
    var email = document.getElementById('fwEmail').value.trim();
    var password = document.getElementById('fwSenha').value;
    var error = document.getElementById('fwErro');
    error.textContent = '';
    if (!email || !password) {
      error.textContent = 'Informe email e senha.';
      return;
    }
    try {
      if (createAccount) await auth.createUserWithEmailAndPassword(email, password);
      else await auth.signInWithEmailAndPassword(email, password);
    } catch (e) {
      error.textContent = e && e.message ? e.message : 'Erro no login.';
    }
  }

  function addSyncStatusActions(){
    var target = document.getElementById('diagOnline');
    if (!target || document.getElementById('firebaseWebActions')) return;
    var box = document.createElement('div');
    box.id = 'firebaseWebActions';
    box.className = 'card';
    box.innerHTML = '<h3>Sincronizacao web</h3>'
      + '<div class="muted" id="firebaseWebUser">Firebase web</div>'
      + '<button class="green" onclick="enviarTudoFirebase()">Enviar para Android</button>'
      + '<button class="blue" onclick="baixarTudoFirebase()">Baixar do Android</button>'
      + '<button class="sec" onclick="firebaseWebSair()">Sair do Firebase</button>';
    target.parentNode.insertAdjacentElement('afterend', box);
  }

  function updateWebUserLabel(){
    var el = document.getElementById('firebaseWebUser');
    if (el) el.textContent = currentUser ? ('Usuario: ' + escapeHtml(currentUser.email || currentUser.uid)) : 'Sem login';
  }

  window.usuarioFirebase = function(){
    return currentUser ? currentUser.uid : (db && db.sync && db.sync.user) || 'web-local';
  };

  window.agendarSyncAuto = function(){
    if (loadingRemote) return;
    clearTimeout(saveTimer);
    saveTimer = setTimeout(function(){
      try {
        saveLocal(false);
        if (currentUser) uploadAll(true).catch(function(e){ showToast('Erro na sincronizacao: ' + e.message); });
      } catch (e) {
        showToast('Erro ao salvar no navegador: ' + e.message);
      }
    }, 900);
  };

  window.enviarTudoFirebase = function(){
    uploadAll(false).catch(function(e){ showToast('Erro ao enviar Firebase: ' + e.message); });
  };

  window.baixarTudoFirebase = function(){
    downloadAll(true).catch(function(e){ showToast('Erro ao baixar Firebase: ' + e.message); });
  };

  window.sairApp = function(){
    showToast('App web aberto no navegador.');
  };

  window.migrarFotosProdutos = function(){
    showToast('Migracao de fotos disponivel apenas no app Android.');
  };

  window.firebaseWebSair = function(){
    if (auth) auth.signOut();
  };

  function start(){
    if (!window.firebase) {
      showToast('Firebase Web SDK nao carregou. Verifique a conexao.');
      return;
    }
    firebase.initializeApp(firebaseConfig);
    auth = firebase.auth();
    realtime = firebase.database();
    showLoginPanel();
    addSyncStatusActions();

    auth.onAuthStateChanged(async function(user){
      currentUser = user;
      showLoginPanel();
      updateWebUserLabel();
      if (typeof renderSyncStatus === 'function') renderSyncStatus();
      if (!user) return;

      try {
        var hasLocalData = !!localStorage.getItem(K);
        if (!hasLocalData) await downloadAll(false);
        else {
          db.sync.user = usuarioFirebase();
          saveLocal(false);
          showToast('Firebase conectado. Backup automatico ativo.');
        }
      } catch (e) {
        showToast('Erro ao conectar Firebase: ' + e.message);
      }
    });
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start);
  else start();
})();
JS

python3 - <<'PY'
from pathlib import Path
path = Path('web/index.html')
text = path.read_text(encoding='utf-8', errors='replace')
scripts = """<script src="https://www.gstatic.com/firebasejs/10.12.5/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.12.5/firebase-auth-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.12.5/firebase-database-compat.js"></script>
<script src="firebase-web.js"></script>
"""
if 'firebase-web.js' not in text:
    if '</body>' not in text:
        raise SystemExit('Nao encontrei </body> no HTML.')
    text = text.replace('</body>', scripts + '</body>')
path.write_text(text, encoding='utf-8')
PY

echo "Versao web com Firebase pronta em ./web"
echo "Para publicar: firebase deploy --only hosting"
