# Aide et installation

## Sommaire
- [Aide et installation](#aide-et-installation)
  - [Sommaire](#sommaire)
  - [Exercice 0](#exercice-0)
    - [Installation](#installation)
      - [Installation du projet git et mise à jour du projet react](#installation-du-projet-git-et-mise-à-jour-du-projet-react)
      - [Build de l'image](#build-de-limage)
    - [Lancement du container en arrière plan sur le prot 8080 (sans utiliser de volume)](#lancement-du-container-en-arrière-plan-sur-le-prot-8080-sans-utiliser-de-volume)
    - [Si vous souhaitez utiliser un volume pour les images](#si-vous-souhaitez-utiliser-un-volume-pour-les-images)

## Exercice 0

### Installation

#### Installation du projet git et mise à jour du projet react

``` git clone git@gitlab.com:anthony-mathieu/projet_cicd.git ```

#### Build de l'image

``` docker build -t pellican_image . ```

### Lancement du container en arrière plan sur le prot 8080 (sans utiliser de volume)

``` docker run -d -p 8080:80 pellican_image ```

<b>Pensez à vous placer à la racine de votre projet</b>

### Si vous souhaitez utiliser un volume pour les images

<p> il faut ajouter le paramètre -v, il permet de modifier les images du projet sans reconstruire l'image du container</p>

``` docker run -d -p 8080:80 -v C:\Users\antho\Downloads\images_projets:/usr/share/nginx/html/images pellican_image ```

<p>PS: il est important que les images de votre dossier soit nommées le nom suivant : pelicans"index". <br> "index" étant un chiffre.</p>

