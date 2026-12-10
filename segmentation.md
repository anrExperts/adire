# Segmentation

## Segmentation des images

La préparation de la transcription automatique du corpus nécessitait une opération préalable de segmentation. La numérisation des procès-verbaux d’expertise avait été réalisée par double pages pour accélérer la réalisation des prises de vue. Afin de faciliter le travail dans le logiciel de transcription eScriptorium, il était d’abord nécessaire de pouvoir isoler les pages de travail.
Nous avons recherché des solutions efficaces pour recadrer automatiquement chaque page de travail. Plusieurs solutions ont été identifiées pour y parvenir. Le logiciel ScanTailor (https://scantailor.org) pouvait s’avérer utile pour cette tâche. Si l’assistant de détection des images fonctionne bien, il présentait l’inconvénient de générer des images très lourdes. Le logiciel produit en effet des sorties en 600 dpi binarisé alors que l’on n’a pas nécessairement besoin de cette résolution ou d’une binarisation.

Notre travail réclamait plutôt l’utilisation d’outils de segmentation qui permettaient d’identifier automatiquement des zones à l’intérieur de l’image pour pouvoir procéder automatiquement au recadrage. Le logiciel DHSegment (https://github.com/dhlab-epfl/dhSegment) développé par l’École polytechnique fédérale de Lausanne (EPFL) est une solution de segmentation spécialement développée pour le traitement des documents historiques. Nous avons malheureusement rencontré des difficultés avec son installation. Nous avons également identifié deux autres solutions de segmentation plus génériques qui pouvaient être mobilisées : Yolo (https://arxiv.org/abs/1506.02640) ou SegmentAnything (https://segment-anything.com).

Nous ne sommes pas parvenus à faire fonctionner Yolo sur les serveurs d’Huma-Num. Après plusieurs difficultés pour faire fonctionner SegmentAnything sur les serveurs d’Huma-Num, nous avons finalement pu installer le logiciel sur Google Colab. Les essais réalisés avec SegmentAnything se sont révélés particulièrement concluants. En mode supervisé, le logiciel est capable de détecter les pages de manière particulièrement efficace. Nous sommes actuellement en train de mettre en place une solution automatique avec ce logiciel.

L’utilisation de ces outils réclament d’importantes ressources de calcul ainsi que l’accès à des cartes graphiques. Un accès à ces ressources a été obtenu par l’intermédiaire d’Huma-Num sur les serveurs de l’IN2P3 ce qui nous a permis de lancer le traitement sur l’ensemble des images du corpus.

![Figures 5 : Essais de segmentation avec SegmentAnything, sélection par point](./files/img/predictorMultipleBoxes.png)

![Figures 6 : Essais de segmentation avec SegmentAnything, boîtes multiples](./files/img/predictorBox.png)

## Segmentation pour la transcription automatique du texte

Les opérations de transcription automatique de manuscrit réclament une étape préalable de segmentation des images afin de traiter les lignes et de repérer les blocs de mise en page (texte en rubrique, séparations entre vacations, signatures). Pour y parvenir, il convient de produire des données d’entraînements avec des annotations destinées à identifier ces zones.

Les annotations ont été traitées en utilisant le schéma proposé par SegmOnto (https://github.com/SegmOnto/). 

La segmentation des fichiers a été produite dans eScriptorium. Trois projets sont disponibles sur cette plateforme :
- À dire d’experts : https://escriptorium.inria.fr/project/a-dires-dexperts/documents/
- Experts https://escriptorium.inria.fr/project/experts/documents/
- Tiers expertise https://escriptorium.inria.fr/project/tiers-expertises/documents/

Les annotations complexes avec les types de zone ont été traitées dans le projet Experts. Le projet A dire d’experts contient un corpus différent.

L’utilisation de l’ontologie SegmOnto est documentée dans  https://github.com/orgs/anrExperts/discussions/34 

<!-- @todo -->

Ce modèle a par la suite été simplifié : dates dans rubrique, suppression de administrativeMention, custom zones, fees, etc.).

