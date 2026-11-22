# Configuration Supabase de SkinLove

## 1. Créer le projet

1. Créez un projet sur [supabase.com](https://supabase.com/).
2. Dans **Project Settings > API**, copiez l'URL du projet et la clé publique **publishable** (ou `anon`). Ne mettez jamais la clé `service_role` dans le site ou dans `.env.local`.
3. À la racine de ce dépôt, créez `.env.local` à partir de `.env.example`, puis renseignez ces deux valeurs.
4. Redémarrez Vite après toute modification de `.env.local` (`npm run dev`).

## 2. Créer les tables et charger le catalogue

Dans **SQL Editor**, exécutez le contenu de `supabase/schema.sql`, puis celui de `supabase/seed.sql`. Le premier script crée les tables, les accès et les règles RLS; le second ajoute les produits visibles avec leurs images du dossier `public`.

Depuis l'administration, l'image principale et les images supplémentaires se sélectionnent depuis le PC de l'administrateur : elles sont téléversées dans le bucket public `product-images` de Supabase Storage, créé par `schema.sql`. Rejouez `schema.sql` dans le SQL Editor si le bucket n'existe pas encore : sans lui, l'application enregistre temporairement l'image directement dans la base (4 Mo maximum) pour ne pas bloquer l'ajout de produits. Les images locales actuelles restent dans `public/`.

## 3. Activer les comptes vérifiés

Dans **Authentication > Providers > Email**, activez l'inscription par e-mail et la confirmation d'adresse. Dans **Authentication > URL Configuration**, ajoutez `http://localhost:5173/account/verified/` et `http://localhost:5173/account/reset/` aux **Redirect URLs**, ainsi que leurs équivalents sur le domaine de production.

Dans **Authentication > Email Templates > Confirm signup**, collez `supabase/templates/confirmation.html` ; dans **Reset password**, collez `supabase/templates/recovery.html`. Chaque e-mail contient un bouton qui ouvre la page prévue et un code à 6 chiffres (`{{ .Token }}`) à saisir dans le formulaire. Si le projet envoie 8 chiffres, réglez **Authentication → Sign In / Providers → Email → Email OTP → OTP length** sur **6** dans le Dashboard. La vérification renvoie au formulaire de connexion ; le code de réinitialisation permet de choisir un nouveau mot de passe puis de se connecter. Le bouton « Mot de passe oublié ? » du formulaire de connexion déclenche l'envoi du code.

Pour tester depuis un téléphone, `localhost` désigne le téléphone et non le PC : lancez Vite avec `npm run dev -- --host`, ouvrez `http://<IP-locale-du-PC>:5173` sur le téléphone et ajoutez cette adresse aux Redirect URLs. Le code affiché dans l'e-mail fonctionne aussi sans cliquer sur le bouton, ce qui évite les liens cassés et la consommation des jetons par les analyseurs d'e-mails.

Si aucun e-mail n'arrive, vérifiez d'abord les courriers indésirables, puis attendez environ une minute entre deux essais : le service d'envoi par défaut de Supabase renvoie `over_email_send_rate_limit` lors de tests trop rapprochés. Pour livrer les messages de façon fiable, configurez un SMTP personnalisé dans les réglages Auth avant le lancement public. La configuration d'envoi par défaut de Supabase est destinée aux essais et comporte des limites.

## 4. Créer le premier compte administrateur

1. Exécutez d'abord `supabase/schema.sql` dans le SQL Editor (la table `profiles` doit exister), puis activez la confirmation d'e-mail comme indiqué à l'étape 3.
2. Le compte `skinlove.cosmetic22@gmail.com` a été créé via l'API Auth. Confirmez son adresse avec le code reçu par e-mail, puis connectez-vous avec le mot de passe fourni hors de ce dépôt (ne l'ajoutez jamais à un fichier). Si aucun e-mail n'arrive, confirmez directement dans le SQL Editor : `update auth.users set email_confirmed_at = now() where email = 'skinlove.cosmetic22@gmail.com';`
3. Dans le SQL Editor, exécutez la requête :

```sql
update public.profiles
set role = 'admin'
where email = 'skinlove.cosmetic22@gmail.com';
```

4. Déconnectez-vous puis reconnectez-vous. Le titre « Administration SkinLove » et les sections Produits, Commandes clients et Offres confirment que le compte est administrateur.

Les comptes créés par formulaire sont toujours `customer`; seul un administrateur déjà autorisé peut changer leur rôle via le tableau de bord Supabase.

## 5. Envoyer les offres par e-mail (facultatif)

La publication d'une annonce l'affiche immédiatement dans la cloche de notifications de l'en-tête ; les clients ne peuvent pas la masquer, seul l'admin peut la modifier avec « Modifier » ou la retirer pour tout le monde avec « Retirer du site ». Si la fonction Edge n'est pas déployée, l'appel renvoie `NOT_FOUND` : l'offre reste publiée et visible, seul l'envoi d'e-mails est absent. Pour envoyer les e-mails : rejouez d'abord `schema.sql` (il crée la fonction SQL `promotion_recipients`), puis déployez `supabase/functions/notify-promotion` avec la CLI Supabase et configurez uniquement les secrets `RESEND_API_KEY` et `PROMOTION_FROM_EMAIL`. La fonction vérifie elle-même les droits admin avec le JWT de l'appelant ; aucune clé `service_role` n'est nécessaire. Resend nécessite une adresse d'expéditeur autorisée ; pour tester, utilisez `onboarding@resend.dev` vers votre propre adresse, puis configurez et vérifiez un domaine pour écrire à vos clients.

L'envoi ne cible que les comptes avec une adresse confirmée et un consentement marketing activé. L'abonnement reste facultatif et peut être retiré dans **Mes préférences**.

## 6. Commandes et avis

Un client connecté avec une adresse confirmée retrouve les commandes passées après connexion dans **Historique de mes commandes**. Les commandes invitées continuent d'être transmises par le formulaire de commande, mais ne sont pas rattachées à un compte.

Les clients connectés peuvent attribuer une note de 1 à 5 étoiles depuis l'onglet **AVIS** de chaque produit. Un client peut modifier sa note. Avant **5 évaluations**, les produits affichent une note initiale de **4 étoiles** (affichage uniquement, aucune note fictive enregistrée) ; à partir de 5 avis, la moyenne réelle remplace cette note initiale. Les étoiles apparaissent sous le nom du produit dans le catalogue et sur sa fiche.

## Fonctionnalités prêtes dans le site

- Inscription, confirmation par e-mail, connexion et déconnexion.
- Préférence facultative pour les actualités promotionnelles.
- Espace client avec historique de commandes.
- Espace administrateur pour ajouter, modifier et retirer des produits, suivre les commandes et publier des offres.
- Avis produits réservés aux comptes vérifiés et moyenne affichée au seuil de 11 avis.
