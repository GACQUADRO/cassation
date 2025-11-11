# Solution au Test Technique - Miroir GitHub vers GitLab

**Candidat :** Grégoire ACQUADRO

Ce projet déploie un système qui synchronise automatiquement les dépôts d'une organisation GitHub vers une instance GitLab privée.

---

## Lancement via Docker (pour un test local)

### Prérequis
*   Docker et Docker Compose

### Étapes

1.  **Lancer GitLab pour générer un token :**
    *   Pour pouvoir créer une clé d'accès (token), on lance juste GitLab :
      ```bash
      docker compose up -d web
      ```
    *   Attendez 5-10 minutes, puis allez sur `http://gitlab.test.com` et configurez le compte **`root`** mdp : **`User1234`**.

2.  **Créer et ajouter le token :**
    *   Dans GitLab, allez dans **Profil > Preferences > Access Tokens** et créez un token avec les droits **`api`**. Copiez-le.
    *   Ouvrez le fichier `mirror-scripts/sync_mirrors.sh` et collez votre token à la place de `<VOTRE_GITLAB_PERSONAL_ACCESS_TOKEN>`.

3.  **Lancer la solution complète :**
    ```bash
    docker compose up -d
    ```
    Le système est démarré. Les dépôts vont être créés et synchronisés automatiquement, en se basant directement sur le'organisation Cour de Cassation (et donc gérer les 37 projets, avec un rafraichissement déclencher toutes les minutes [cf docker-compose ligne 18])

**N.B.**

Un problème survient occasionnellement dans la configuration du gitlab : parfois, malgré son indiquation dans le docker compose (gitlab_rails['import_sources'] = ['github', 'git']), l'import source ne s'ajoute pas. Il faut donc aller l'activer dans Préférences/Général/Import_sources.

---

## Déploiement via Ansible (méthode de production)

### Prérequis
*   Ansible
*   Un serveur cible avec accès SSH

### Étapes

1.  **Configurer le serveur cible :**
    *   Modifiez le fichier `ansible/inventory` avec l'adresse IP de votre serveur.

2.  **Lancer le déploiement :**
    *   Le playbook installe Docker, copie le projet et lance l'application.
      ```bash
      # Depuis le dossier ansible/
      ansible-playbook deploy.yml
      ```

**Note importante sur le token :** Pour un vrai déploiement, le token ne serait pas écrit en clair dans le script. On utiliserait **Ansible Vault** pour le gérer de manière sécurisée.```


**N.B.**

Un problème survient occasionnellement dans la configuration du gitlab : parfois, malgré son indiquation dans le docker compose (gitlab_rails['import_sources'] = ['github', 'git']), l'import source ne s'ajoute pas. Il faut donc aller l'activer dans Préférences/Général/Import_sources.

Ma solution n'est pas fonctionnelle à 100% (manque de temps) mais repond en grande partie aux attendus.
