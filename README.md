# Aide et installation

## Sommaire
- [Aide et installation](#aide-et-installation)
  - [Sommaire](#sommaire)
  - [Description du projet](#description-du-projet)
    - [Technologies et procédés](#technologies-et-procédés)
  - [Lancement du projet](#lancement-du-projet)
    - [Installation du projet](#installation-du-projet)
    - [Build de l'image](#build-de-limage)
    - [Lancement du container en arrière plan sur le prot 8080 (sans utiliser de volume)](#lancement-du-container-en-arrière-plan-sur-le-prot-8080-sans-utiliser-de-volume)
    - [Si vous souhaitez utiliser un volume pour les images](#si-vous-souhaitez-utiliser-un-volume-pour-les-images)
  - [Intégration et Déploiement Continu avec AutoDevOps lié à un environnement de staging](#intégration-et-déploiement-continu-avec-autodevops-lié-à-un-environnement-de-staging)
    - [Prérequis](#prérequis)
    - [Ajout de template autoDevOps](#ajout-de-template-autodevops)
    - [Personnalisation du pipeline](#personnalisation-du-pipeline)
      - [Build et tests](#build-et-tests)
      - [Staging](#staging)
  - [Déploiement en Staging et Production](#déploiement-en-staging-et-production)
    - [Ajout d'un job de déploiement en production](#ajout-dun-job-de-déploiement-en-production)
  - [Vulnérabilités ?](#vulnérabilités-)
    - [Ajout de nouvelles variables dans la pipeline](#ajout-de-nouvelles-variables-dans-la-pipeline)
    - [Job de scan de vulnérabilités](#job-de-scan-de-vulnérabilités)
    - [Job de check des vulnérabilités](#job-de-check-des-vulnérabilités)

## Description du projet

<p>Le projet est un site web qui permet de visualiser des images de pélicans. <br> Les images sont stockées dans un dossier images à la racine du projet. <br> Le site est développé en ReactJS et est déployé dans un container docker.</p>

### Technologies et procédés

Il est nécessaire d'installer les technologies suivantes pour pouvoir lancer le projet :
- Docker
- Git

## Lancement du projet

### Installation du projet

``` 
git clone git@gitlab.com:anthony-mathieu/projet_cicd.git 
```

<p>Cette commande permet de cloner le projet dans le dossier courant.</p>

### Build de l'image

``` 
docker build -t pellican_image . 
```

<p>Cette commande permet de construire l'image du container docker.</p>

### Lancement du container en arrière plan sur le prot 8080 (sans utiliser de volume)

``` 
docker run -d -p 8080:80 pellican_image 
```

<p>Cette commande permet de lancer le container en arrière plan sur le port 8080.</p>

<b>Pensez à vous placer à la racine de votre projet</b>

### Si vous souhaitez utiliser un volume pour les images

<p> il faut ajouter le paramètre -v, il permet de modifier les images du projet sans reconstruire l'image du container</p>

```
docker run -d -p 8080:80 -v C:\Users\antho\Downloads\images_projets:/usr/share/nginx/html/img_volume pellican_image 
```

<p>PS: il est important que l'image dans votre dossier soit nommé avec le nom suivant : about-img.png.</p>

##  Intégration et Déploiement Continu avec AutoDevOps lié à un environnement de staging

### Prérequis

<p>Pour avoir un CI plus propre et respectueuse de bonnes pratiques, il faut spécifier des règles supplémentaires sur les branches git.<br> J'ai alors crée une branche en plus : staging, qui correspondra à l'environnement et au job de staging.</p>
<b>Pour cela il faut se rendre dans Settings > Repository</b>
<br>
<p>On ajoute ensuite une règle qui permet de protéger la branche master. Cette règle permet de ne pas pouvoir push directement sur la branche master, il faut passer par une merge request. </p>
<p>On ajoute ensuite une règle qui permet de protéger la branche staging, cette règle permet de ne pas pouvoir push directement sur la branche staging, il faut passer par une merge request (sauf pour ceux ayant le bon rôle). Ainsi qu'une protection qui empêche la suppression de la branche.</p>

![image des branches p](img_markdown/protected_branch.png)

### Ajout de template autoDevOps

<p>AutoDevOps est un outil qui permet de mettre en place un pipeline d'intégration et de déploiement continu. </p>
<br>
<p>Tout d'abord, on se dirige vers Settings > CI/CD > Auto Devops et on active avec l'option suivante "Continuous deployment to production"</p>

![autoDevops](img_markdown/autoDevops.png)

<p>On se dirige ensuite dans Build > Pipeline Editor, il y a déjà un pipeline (.yml) de rédigé. On ajout ensuite la ligne suivante tout en haut. </p>

```yaml
include:
  - template: Auto-DevOps.gitlab-ci.yml
```
<p>Cette include au début permet d'ajouter le template AutoDevOps et de lancer une série de jobs qui permettent de tester le projet et de le déployer.</p>
<br>

### Personnalisation du pipeline

#### Build et tests

<p>Il nous faut ensuite personnaliser les jobs de build et de test. Ici nous n'avons pas besoin du stage deploy (nous ajouterons ensuite les stages staging et production).</p>

```yaml
build:
  stage: build
  image: node:latest
  script:
    - npm install
    - npm run build
  artifacts:
    paths:
      - build
      
unit_test:
  stage: test
  image: node:latest
  script:
    - npm install
    - npm test
    
container_scanning:
  script:
    - gtcs scan --include-path public/

```

<p>Le job build permet de construire le projet et de créer un dossier build qui contient le projet compilé. Le job unit_test permet de lancer les tests unitaires du projet. Le job container_scanning permet de scanner le container docker pour trouver des vulnérabilités, je lui indique ici de se concentrer sur l'analyse de sécurité des conteneurs présents dans le répertoire public/ .</p>

#### Staging

<p>On ajoute ensuite le stage staging qui permet de déployer le projet sur un environnement de staging. </p>
<b>Gitlab page ne permet d'avoir qu'un seul environnement.</b>
<p>Dans mon cas, j'ai préféré utiliser un service externe comme Netlify dans la branche de staging afin de bénéficier d'un environnement en ligne plutôt qu'en local. Cette approche simplifie le partage et la collaboration tout en offrant une visualisation rapide des changements effectués avant le déploiement final.</p>

```yaml
deploy_staging:
  stage: staging
  image: node:latest
  script:
    - echo "Deploying to staging..."
    - npm install netlify-cli -g
    - netlify deploy --prod --site $NETLIFY_ID --auth $NETLIFY_TOKEN --dir=./public

  artifacts:
    paths:
      - public
  environment:
    name: staging
    url: "https://sprightly-duckanoo-82ac9e.netlify.app"
  only:
    - staging
```

1. **`deploy_staging:`** : Définit le nom du travail, dans ce cas, "deploy_staging".

2. **`stage: staging`** : Spécifie la phase du pipeline à laquelle ce travail appartient. Dans ce cas, il s'agit de la phase "staging", indiquant que ce travail est destiné à être exécuté dans l'environnement de pré-production.

3. **`image: node:latest`** : Utilise l'image Docker de Node.js avec la version la plus récente ("latest") comme base pour exécuter les commandes suivantes.

4. **`script:`** : La section où les commandes à exécuter pendant ce travail sont définies. Dans cet exemple :
   - `echo "Deploying to staging..."` : Affiche un message indiquant le début du déploiement vers l'environnement de staging.
   - `npm install netlify-cli -g` : Installe le client de ligne de commande Netlify de manière globale via npm.
   - `netlify deploy --prod --site $NETLIFY_ID --auth $NETLIFY_TOKEN --dir=./public` : Utilise le client Netlify pour déployer l'application sur le site Netlify spécifié par l'identifiant ($NETLIFY_ID) en utilisant le jeton d'authentification ($NETLIFY_TOKEN). L'option `--prod` indique que c'est un déploiement de production, et `--dir=./public` spécifie le répertoire à déployer.

5. **`artifacts:`** : Cette section spécifie les artefacts générés par ce travail qui doivent être conservés pour les étapes suivantes du pipeline. Dans ce cas, le répertoire "public" est défini comme artefact.

6. **`environment:`** : Définit des informations sur l'environnement, comme le nom de l'environnement de staging et l'URL associée.

7. **`only: - staging`** : Indique que ce travail ne sera exécuté que lorsque le pipeline est déclenché pour la branche ou le tag "staging". Cela permet de limiter l'exécution de ce travail aux mises à jour de la branche de staging.

<p>Les variables d'environnement sont disponibles sur Settings > CI/CD > Variables.</p>

![variables](img_markdown/variables.png)

##  Déploiement en Staging et Production

### Ajout d'un job de déploiement en production

<p>On ajoute ensuite le stage production qui permet de déployer le projet sur un environnement de production. </p>

```yaml

pages:
  stage: production
  image: node:latest
  script:
    - echo "Deploying to production..."
    - rm -r public/*
    - mv build/* public/

  artifacts:
    paths:
      - public
  environment:
    name: production
  only:
    - main

```

1. **`pages:`** : Définit le nom du travail, dans ce cas, "pages".
2. **`stage: production`** : Spécifie la phase du pipeline à laquelle ce travail appartient. Dans ce cas, il s'agit de la phase "production", indiquant que ce travail est destiné à être exécuté dans l'environnement de production.
3. **`image: node:latest`** : Utilise l'image Docker de Node.js avec la version la plus récente ("latest") comme base pour exécuter les commandes suivantes.
4. **`script:`** : La section où les commandes à exécuter pendant ce travail sont définies. Dans cet exemple :
   - `echo "Deploying to production..."` : Affiche un message indiquant le début du déploiement vers l'environnement de production.
   - `rm -r public/*` : Supprime tous les fichiers du répertoire "public".
   - `mv build/* public/` : Déplace tous les fichiers du répertoire "build" vers le répertoire "public".
5. **`artifacts:`** : Cette section spécifie les artefacts générés par ce travail qui doivent être conservés pour les étapes suivantes du pipeline. Dans ce cas, le répertoire "public" est défini comme artefact.
6. **`environment:`** : Définit des informations sur l'environnement, comme le nom de l'environnement de production.
7. **`only: - main`** : Indique que ce travail ne sera exécuté que lorsque le pipeline est déclenché pour la branche ou le tag "main". Cela permet de limiter l'exécution de ce travail aux mises à jour de la branche principale.

<b>"Pages" est obligatoire ici pour spécifier que l'on va utiliser Gitlab Pages.</b>
<p>Les environnements sont disponibles sur Operate > Environnement</p>

![Alt text](img_markdown/environnements.png)

##  Vulnérabilités ?

### Ajout de nouvelles variables dans la pipeline

```yaml
  ZAP_DOCKER_IMAGE: "owasp/zap2docker-stable"
  ZAP_REPORT_FILENAME: "zap_report.html"
```
<p>Comme ces deux éléments seront souvent utilisés tout le long de la pipeline, j'ai crée ces deux variables.</p>

### Job de scan de vulnérabilités

<p>On ajoute ensuite un job qui permet de scanner le projet pour trouver des vulnérabilités.</p>

```yaml
scan_vulnerabilities:
  stage: test
  image: docker:latest
  services:
    - docker:dind
  script:
    - echo "ZAP Docker Image:" $ZAP_DOCKER_IMAGE
    - docker pull $ZAP_DOCKER_IMAGE
    - docker run -v $(pwd):/zap/wrk/:rw -t $ZAP_DOCKER_IMAGE zap-baseline.py -t 'https://sprightly-duckanoo-82ac9e.netlify.app' -g gen.conf -r $ZAP_REPORT_FILENAME || true
    - if [ -e $ZAP_REPORT_FILENAME ]; then echo "Scan file found"; else exit 1; fi

  artifacts:
    paths:
      - $ZAP_REPORT_FILENAME
```
1. **`scan_vulnerabilities:`** : Définit le nom du travail, dans ce cas, "scan_vulnerabilities".
2. **`stage: test`** : Spécifie la phase du pipeline à laquelle ce travail appartient. Dans ce cas, il s'agit de la phase "test", indiquant que ce travail est destiné à être exécuté dans l'environnement de test.
3. **`image: docker:latest`** : Utilise l'image Docker de la dernière version de Docker comme base pour exécuter les commandes suivantes.
4. **`services: - docker:dind`** : Définit le service Docker en tant que service Docker in Docker (DinD) pour ce travail.
5. **`script:`** : La section où les commandes à exécuter pendant ce travail sont définies. Dans cet exemple :
   - `echo "ZAP Docker Image:" $ZAP_DOCKER_IMAGE` : Affiche le nom de l'image Docker ZAP utilisée pour le scan.
   - `docker pull $ZAP_DOCKER_IMAGE` : Télécharge l'image Docker ZAP spécifiée.
   - `docker run -v $(pwd):/zap/wrk/:rw -t $ZAP_DOCKER_IMAGE zap-baseline.py -t 'https://sprightly-duckanoo-82ac9e.netlify.app' -g gen.conf -r $ZAP_REPORT_FILENAME || true` : Exécute le scan de vulnérabilités ZAP sur l'application déployée sur l'environnement de staging. Les résultats du scan sont enregistrés dans le fichier spécifié par la variable $ZAP_REPORT_FILENAME. L'option `|| true` permet de continuer l'exécution du pipeline même si le scan échoue.
   - `if [ -e $ZAP_REPORT_FILENAME ]; then echo "Scan file found"; else exit 1; fi` : Vérifie si le fichier de rapport de scan existe. Si le fichier existe, un message est affiché. Sinon, le pipeline est arrêté.
6. **`artifacts:`** : Cette section spécifie les artefacts générés par ce travail qui doivent être conservés pour les étapes suivantes du pipeline. Dans ce cas, le fichier de rapport de scan est défini comme artefact.

### Job de check des vulnérabilités

<p>On ajoute ensuite un job qui permet de vérifier si le projet contient des vulnérabilités grave, et par rapport à la réponse il décide de couper ou non la CI.</p>

```yaml
check_vulnerabilities:
  stage: review
  image: python:latest
  script:
    - chmod +x check_vulnerabilities.py
    - python check_vulnerabilities.py
  artifacts:
    paths:
      - $ZAP_REPORT_FILENAME
```

1. **`check_vulnerabilities:`** : Définit le nom du travail, dans ce cas, "check_vulnerabilities".
2. **`stage: review`** : Spécifie la phase du pipeline à laquelle ce travail appartient. Dans ce cas, il s'agit de la phase "review", indiquant que ce travail est destiné à être exécuté dans l'environnement de review, avant celui de déploiement sur l'environnement.
3. **`image: python:latest`** : Utilise l'image Docker de la dernière version de Python comme base pour exécuter les commandes suivantes.
4. **`script:`** : La section où les commandes à exécuter pendant ce travail sont définies. Dans cet exemple :
   - `chmod +x check_vulnerabilities.py` : Rend le script "check_vulnerabilities.py" exécutable.
   - `python check_vulnerabilities.py` : Exécute le script "check_vulnerabilities.py".

<p>Ici, on remarque l'utilisation d'un script python. Ce script lit le fichier de report des vulnérabilutés et va regarder le nombre de vulnérabilté grave.</p>

```python
import sys
import re

ZAP_REPORT_FILENAME = "zap_report.html"

def check_vulnerabilities():
    print("Checking for vulnerabilities")
    try:
        with open(ZAP_REPORT_FILENAME, "r") as report_file:
            report_content = report_file.read()
            high_risk_count = extract_high_risk_count(report_content)
            print(f"High Risk Alerts Count: {high_risk_count}")

            if high_risk_count > 0:
                print("High risk vulnerabilities found.")
                sys.exit(1)
            else:
                print("No high risk vulnerabilities found.")
    except FileNotFoundError:
        print("ZAP report not found")
        sys.exit(1)

def extract_high_risk_count(report_content):
    match = re.search(r'<td class="risk-3">.*?<div>\s*(\d+)\s*</div>', report_content, re.DOTALL)
    if match:
        return int(match.group(1))
    else:
        return 0
```