# Twitch Mini Viewer

![image d'exemple du viewer](apercu.png)

Lecteur statique utilisant l’intégration officielle Twitch. Le nom de chaîne peut être saisi dans la page ou fourni dans l’URL :

```text
https://votre-site.pages.dev/?channel=bejito
```

Le paramètre Twitch `parent` est construit automatiquement à partir du domaine qui héberge la page. Le même code fonctionne donc sur `*.pages.dev` et sur un domaine personnalisé.

## Déployer avec l’intégration Git Cloudflare Pages

1. Envoyer ce dossier dans un dépôt GitHub ou GitLab.
2. Dans Cloudflare : **Workers & Pages > Create application > Pages > Connect to Git**.
3. Sélectionner le dépôt.
4. Utiliser : framework `None`, commande de build vide, dossier de sortie `.`.
5. Lancer le déploiement.

Cloudflare fournit ensuite une URL HTTPS de la forme `https://twitch-mini-viewer.pages.dev`.

### Réglages de déploiement Cloudflare

Si l’écran de configuration affiche un champ **Deploy command**, utiliser :

```text
npm run deploy:cloudflare-pages
```

Ne pas utiliser `npx wrangler deploy` : cette commande déploie un Worker et cherche
un fichier JavaScript `main`. Pour un projet Pages, la commande doit contenir
explicitement `wrangler pages deploy`.

Configuration complète :

- Build command : vide, ou `npm install`
- Deploy command : `npm run deploy:cloudflare-pages`
- Build output directory : `.`
- Root directory : `/`

## Déployer directement avec Wrangler

Node.js et npm doivent être installés :

```powershell
npm install
npx wrangler login
npm run deploy
```

Au premier déploiement, Wrangler peut demander de créer le projet Pages. Si le nom `twitch-mini-viewer` est déjà pris dans votre compte, modifier `name` dans `wrangler.jsonc` et `--project-name` dans `package.json`.

## Test local

```powershell
.\start-viewer.ps1
```

Le lecteur Twitch intégré exige HTTPS. En HTTP local, l’application affiche un bouton vers Twitch. Le lecteur intégré est activé automatiquement sur Cloudflare Pages.
