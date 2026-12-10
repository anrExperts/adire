<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xpath-default-namespace="http://www.tei-c.org/ns/1.0"
  version="3.0">

  <!-- Réutilise les gabarits de conversion TEI -> texte (paragraphes, sauts de ligne, facsimile).
       xsl:import (et non xsl:include) pour pouvoir surcharger le gabarit de <p> ci-dessous. -->
  <xsl:import href="tei2txt.xsl"/>

  <!-- Dossier transcriptions/, contenant un sous-dossier par greffier (Berville, Piquenon, Quirot, Villain...). -->
  <xsl:param name="transcriptions-dir" as="xs:string"
    select="resolve-uri('../../transcriptions/', static-base-uri())"/>

  <!-- Les sources écrivent elles-mêmes leurs espaces (convention : une espace avant un saut
       entre deux mots, un saut collé coupe un mot). Deux règles de tei2txt.xsl sont donc
       remplacées ici (la feuille qui importe l'emporte) :
       - les blancs entre deux éléments sont gardés dans le texte (tei2txt.xsl les supprime
         partout avec xsl:strip-space, ce qui recollait « <unclear>plairait</unclear>
         <unclear>nommer</unclear> ») ; ils restent supprimés entre les éléments de structure,
         où ils ne sont que l'indentation du fichier ;
       - un saut de ligne ou de page n'ajoute rien (tei2txt.xsl écrit une espace pour <lb/>,
         ce qui coupait les mots coupés en fin de ligne : « menui serie »). -->
  <xsl:preserve-space elements="*"/>
  <xsl:strip-space elements="TEI teiHeader text front body back group div facsimile surface zone"/>
  <xsl:template match="lb | pb"/>

  <!-- Métadonnées TEI (titre générique, identifiants Transkribus...) : pas du texte de transcription. -->
  <xsl:template match="teiHeader"/>

  <!-- Un paragraphe : contenu mis à plat puis les blancs (espaces/retours liés à l'indentation
       source, notamment dans les fichiers issus de Transkribus) réduits à une seule espace. -->
  <xsl:template match="p">
    <xsl:variable name="content"><xsl:apply-templates/></xsl:variable>
    <xsl:text>&#xa;</xsl:text>
    <xsl:value-of select="normalize-space($content)"/>
    <xsl:text>&#xa;</xsl:text>
  </xsl:template>

  <!-- Les signatures (<signed>) placées entre les paragraphes forment chacune une ligne : sans
       ce gabarit, les blancs de structure qui les séparent étant supprimés, les noms se
       recollaient (« DelespineJoubertVillain »). -->
  <xsl:template match="signed">
    <xsl:variable name="content"><xsl:apply-templates/></xsl:variable>
    <xsl:text>&#xa;</xsl:text>
    <xsl:value-of select="normalize-space($content)"/>
    <xsl:text>&#xa;</xsl:text>
  </xsl:template>

  <!-- Les fichiers issus de Transkribus regroupent le texte courant dans <ab> plutôt que <p>. -->
  <xsl:template match="ab">
    <xsl:variable name="content"><xsl:apply-templates/></xsl:variable>
    <xsl:text>&#xa;</xsl:text>
    <xsl:value-of select="normalize-space($content)"/>
    <xsl:text>&#xa;</xsl:text>
  </xsl:template>

  <!-- Gabarit initial : convertit tous les fichiers *-reg.xml de transcriptions/ (récursif)
       en fichiers texte, nommés "<dossier-parent>-<nom-original>.txt" et écrits dans le
       dossier du greffier, à côté de leur source (Berville/Berville-z1j662d011-reg.txt).
       Invocation : saxon -xsl:reg2txt.xsl -it:main
       (paramètre optionnel : transcriptions-dir=file:///chemin/vers/transcriptions/) -->
  <xsl:template name="main">
    <xsl:for-each select="collection($transcriptions-dir || '?select=*-reg.xml;recurse=yes')">
      <xsl:variable name="source" select="."/>
      <xsl:variable name="segments" select="tokenize(base-uri($source), '/')"/>
      <xsl:variable name="parent-dir" select="$segments[last() - 1]"/>
      <xsl:variable name="stem" select="replace($segments[last()], '\.xml$', '')"/>
      <xsl:variable name="out-uri" select="resolve-uri($parent-dir || '/' || $parent-dir || '-' || $stem || '.txt', $transcriptions-dir)"/>
      <xsl:message>-&gt; <xsl:value-of select="$out-uri"/></xsl:message>
      <xsl:result-document href="{$out-uri}" method="text" encoding="UTF-8">
        <xsl:apply-templates select="$source"/>
      </xsl:result-document>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
