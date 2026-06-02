# Biscoitinhos da Dea

Este repositorio contem o projeto Android compactado em `AndroidStudioProjects.zip` e uma configuracao para publicar uma versao web estatica no Firebase Hosting.

## Publicar o app web

No Codespace ou Cloud Shell, rode na raiz do repositorio:

```bash
npm run deploy
```

Esse comando faz duas coisas:

1. Extrai o app web de `AndroidStudioProjects.zip` para a pasta `web/`.
2. Publica a pasta `web/` no Firebase Hosting do projeto `pdv-biscoito`.

Se quiser apenas gerar a pasta `web/` sem publicar:

```bash
npm run prepare:web
```

Depois, para publicar manualmente:

```bash
firebase deploy --only hosting
```

## Observacao sobre dados

A versao web salva os dados no navegador. Para guardar uma copia, use a opcao de exportar backup JSON dentro do app.
