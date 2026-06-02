# Biscoitinhos da Dea

Este repositorio contem o projeto Android compactado em `AndroidStudioProjects.zip` e uma configuracao para publicar uma versao web no Firebase Hosting.

## Publicar o app web

No Codespace ou Cloud Shell, rode na raiz do repositorio:

```bash
npm run deploy
```

Esse comando faz tres coisas:

1. Extrai o app web de `AndroidStudioProjects.zip` para a pasta `web/`.
2. Injeta Firebase Auth + Realtime Database na versao web.
3. Publica a pasta `web/` no Firebase Hosting do projeto `pdv-biscoito`.

Se quiser apenas gerar a pasta `web/` sem publicar:

```bash
npm run prepare:web
```

Depois, para publicar manualmente:

```bash
firebase deploy --only hosting
```

## Integracao web + Android

O app Android salva os dados no Realtime Database neste caminho:

```text
pdv_biscoito/usuarios/{uid_do_usuario}
```

A versao web usa o mesmo caminho. Para sincronizar os dois, entre no app web com o mesmo email/senha usado no Android.

Na primeira entrada, se o navegador ainda nao tiver dados locais, a web baixa o backup do Firebase automaticamente. Depois disso, alteracoes feitas na web fazem backup automatico no Firebase.

Dentro do app web, em Diagnostico, tambem existem acoes para:

- Enviar para Android
- Baixar do Android
- Sair do Firebase

## Regras recomendadas do Realtime Database

No Firebase Console, em Realtime Database > Rules, use regras como estas:

```json
{
  "rules": {
    "pdv_biscoito": {
      "usuarios": {
        "$uid": {
          ".read": "auth != null && auth.uid == $uid",
          ".write": "auth != null && auth.uid == $uid"
        }
      }
    }
  }
}
```

## Autenticacao

No Firebase Console, habilite Authentication > Sign-in method > Email/senha.
