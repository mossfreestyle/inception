# Inception (42)

## Principe du projet

**Inception** consiste à construire une petite infrastructure web **conteneurisée** avec **Docker** et **docker-compose**, sans dépendre d’images “prêtes à l’emploi” (hors base Debian).  
Le but est de déployer une stack type **LEMP** :

- **NGINX** : point d’entrée unique en HTTPS (TLS)
- **WordPress** : application PHP servie via **php-fpm**
- **MariaDB** : base de données persistante pour WordPress

Le tout est orchestré par [`srcs/docker-compose.yml`](srcs/docker-compose.yml) : chaque service tourne dans son **propre conteneur**, communique via un **réseau Docker dédié**, et conserve ses données grâce à des **volumes persistants**.

---

## Ce qu’on y apprend

### 1) Comprendre l’isolation par conteneurs
- Un service = un conteneur (responsabilités claires, maintenance facilitée)
- Construction d’images via Dockerfile (ex: [`srcs/requirements/nginx/Dockerfile`](srcs/requirements/nginx/Dockerfile))

### 2) Orchestration avec docker-compose
- Définir des services, dépendances, réseaux, volumes (voir [`srcs/docker-compose.yml`](srcs/docker-compose.yml))
- Gérer l’ordre de démarrage avec `depends_on` (WordPress dépend de MariaDB, NGINX dépend de WordPress)

### 3) Réseaux Docker et communication inter-services
- Communication interne par nom DNS de service sur le réseau `inception`
- Exemple : NGINX envoie les requêtes PHP à php-fpm via `fastcgi_pass wordpress:9000;` dans [`srcs/requirements/nginx/conf/default.conf`](srcs/requirements/nginx/conf/default.conf)

### 4) Persistance des données (volumes)
- Les données ne disparaissent pas quand on recrée les conteneurs
- Bind mounts vers la VM/hôte (ex: `/home/${LOGIN}/data/...`) configurés dans [`srcs/docker-compose.yml`](srcs/docker-compose.yml)

### 5) Configuration par variables d’environnement
- Paramétrage centralisé dans [`.env`](srcs/.env)
- Injection des secrets/configs dans les conteneurs (DB, URL, comptes WP, etc.)

### 6) TLS / HTTPS avec NGINX
- Génération d’un certificat auto-signé via [`srcs/requirements/nginx/tools/generate_ssl.sh`](srcs/requirements/nginx/tools/generate_ssl.sh)
- Configuration SSL dans [`srcs/requirements/nginx/conf/default.conf`](srcs/requirements/nginx/conf/default.conf)

### 7) Initialisation automatisée (entrypoints/scripts)
- Initialiser MariaDB (création DB/user) via [`srcs/requirements/mariadb/tools/mariadb-setup.sh`](srcs/requirements/mariadb/tools/mariadb-setup.sh)
- Installer/configurer WordPress via [`srcs/requirements/wordpress/tools/wordpress-setup.sh`](srcs/requirements/wordpress/tools/wordpress-setup.sh)
- Objectif implicite : scripts **idempotents** (re-lançables sans casser l’état)

---

## Architecture (résumé)

- Orchestration : [`srcs/docker-compose.yml`](srcs/docker-compose.yml)
- Variables d’environnement : [`srcs/.env`](srcs/.env)
- NGINX :
  - Dockerfile : [`srcs/requirements/nginx/Dockerfile`](srcs/requirements/nginx/Dockerfile)
  - Conf vhost : [`srcs/requirements/nginx/conf/default.conf`](srcs/requirements/nginx/conf/default.conf)
  - SSL : [`srcs/requirements/nginx/tools/generate_ssl.sh`](srcs/requirements/nginx/tools/generate_ssl.sh)
- MariaDB :
  - Dockerfile : [`srcs/requirements/mariadb/Dockerfile`](srcs/requirements/mariadb/Dockerfile)
  - Config : [`srcs/requirements/mariadb/conf/50-server.cnf`](srcs/requirements/mariadb/conf/50-server.cnf)
  - Setup : [`srcs/requirements/mariadb/tools/mariadb-setup.sh`](srcs/requirements/mariadb/tools/mariadb-setup.sh)
- WordPress :
  - Dockerfile : [`srcs/requirements/wordpress/Dockerfile`](srcs/requirements/wordpress/Dockerfile)
  - PHP-FPM conf : [`srcs/requirements/wordpress/conf/www.conf`](srcs/requirements/wordpress/conf/www.conf)
  - Setup : [`srcs/requirements/wordpress/tools/wordpress-setup.sh`](srcs/requirements/wordpress/tools/wordpress-setup.sh)

---

## Utilisation (Makefile)

Les commandes sont centralisées dans [`Makefile`](Makefile). Exemples typiques :

```bash
make            # build + up
make down       # stop les conteneurs
make fclean     # cleanup complet (selon vos règles Makefile)
make status     # état des services
```

---

## Notes importantes

- HTTPS est exposé sur le port `443` (mapping dans [`srcs/docker-compose.yml`](srcs/docker-compose.yml)).
- Le domaine (`DOMAIN_NAME`) est défini dans [`.env`](srcs/.env) et doit pointer vers votre machine (souvent via `/etc/hosts` en local).
- Les volumes bindés utilisent `LOGIN` (voir [`.env`](srcs/.env)) : assurez-vous que les dossiers `/home/${LOGIN}/data/mariadb` et `/home/${LOGIN}/data/wordpress` existent et ont les bons droits.
