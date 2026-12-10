<?xml version="1.0" encoding="UTF-8"?>
<!--
  Normalisation des espaces dans les transcriptions XML-TEI (transcriptions/, versions
  régularisées et diplomatiques).

  Convention (sans attribut @break) :
    - un saut de ligne ou de page (<lb/>, <pb/>) entre deux mots est précédé d'une espace :
      « juin <lb/>Visite » ;
    - un saut qui coupe un mot reste collé, sans blanc : « menui<lb/>serie » ;
    - un ajout (<add>) est séparé d'un mot voisin par une espace, sauf s'il complète ce mot :
      « la <add>re</add>construction ».

  Règle générale : un <lb/> ou un <pb/> collé (sans blanc ni avant ni après) reçoit une espace
  avant lui, sauf s'il suit un trait d'union. Les cas particuliers viennent d'une table validée
  (adire-analyses/data/espaces.tsv, produite par scripts/00_espaces.jl), qui donne pour un
  élément d'un fichier, repéré par son rang dans l'ordre du document, la décision :
    espace : ajouter une espace (avant le saut ; entre l'ajout et le mot collé) ;
    rien   : laisser en l'état ;
    coller : retirer le blanc autour du saut (il coupe un mot).
  Une décision vide ou absente laisse l'élément de la table en l'état.

  Le reste du document est recopié à l'identique (transformation identité).

  Invocation, depuis adire/xsl/ :
    saxon -xsl:espaces.xsl -it:main out-dir=file:///chemin/vers/sortie/
  Paramètres :
    transcriptions-dir  dossier des transcriptions (défaut : ../../transcriptions/)
    table               table des décisions (défaut : ../../adire-analyses/data/espaces.tsv)
    out-dir             dossier où écrire les fichiers corrigés, un sous-dossier par greffier
                        (obligatoire : Saxon n'écrit pas un fichier qu'il vient de lire)
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:local="local"
  xpath-default-namespace="http://www.tei-c.org/ns/1.0"
  exclude-result-prefixes="#all"
  version="3.0">

  <xsl:param name="transcriptions-dir" as="xs:string"
    select="resolve-uri('../../transcriptions/', static-base-uri())"/>
  <xsl:param name="table" as="xs:string"
    select="resolve-uri('../../adire-analyses/data/espaces.tsv', static-base-uri())"/>
  <xsl:param name="out-dir" as="xs:string" required="yes"/>

  <xsl:output method="xml" encoding="UTF-8" indent="no"/>

  <!-- Décisions : "fichier|élément|rang" => décision (colonnes decision, fichier, element, rang). -->
  <xsl:variable name="decisions" as="map(xs:string, xs:string)">
    <xsl:variable name="lines" select="unparsed-text-lines($table)"/>
    <xsl:variable name="header" select="tokenize($lines[1], '\t')"/>
    <xsl:variable name="col" select="function($name) { index-of($header, $name)[1] }"/>
    <xsl:map>
      <xsl:for-each select="tail($lines)[normalize-space()]">
        <xsl:variable name="f" select="tokenize(., '\t')"/>
        <xsl:variable name="d" select="normalize-space($f[$col('decision')])"/>
        <xsl:if test="$d != ''">
          <xsl:map-entry key="string-join(($f[$col('fichier')], $f[$col('element')], $f[$col('rang')]), '|')"
            select="$d"/>
        </xsl:if>
      </xsl:for-each>
    </xsl:map>
  </xsl:variable>

  <!-- Fichier courant, « Greffier/nom.xml », tel que la table le nomme. -->
  <xsl:function name="local:file" as="xs:string">
    <xsl:param name="node" as="node()"/>
    <xsl:variable name="parts" select="tokenize(base-uri(root($node)), '/')"/>
    <xsl:sequence select="$parts[last() - 1] || '/' || $parts[last()]"/>
  </xsl:function>

  <!-- Décision de la table pour un élément ('' s'il n'y en a pas). -->
  <xsl:function name="local:decision" as="xs:string">
    <xsl:param name="el" as="element()"/>
    <xsl:param name="kind" as="xs:string"/>
    <xsl:variable name="name" select="local-name($el)"/>
    <xsl:variable name="rank" select="count($el/preceding::*[local-name() = $name])
                                      + count($el/ancestor::*[local-name() = $name]) + 1"/>
    <xsl:sequence select="($decisions(local:file($el) || '|' || $kind || '|' || $rank), '')[1]"/>
  </xsl:function>

  <!-- Un saut collé : ni le texte qui le précède ne finit par un blanc, ni celui qui le suit
       ne commence par un blanc. -->
  <xsl:function name="local:glued" as="xs:boolean">
    <xsl:param name="el" as="element()"/>
    <xsl:variable name="before" select="string(($el/preceding::text())[last()])"/>
    <xsl:variable name="after" select="string(($el/following::text())[1])"/>
    <xsl:sequence select="matches($before, '\S$') and matches($after, '^\S')"/>
  </xsl:function>

  <!-- Point d'entrée : tous les fichiers XML des sous-dossiers des greffiers. -->
  <xsl:template name="main">
    <xsl:for-each select="collection($transcriptions-dir || '?select=*.xml;recurse=yes')">
      <xsl:variable name="file" select="local:file(.)"/>
      <xsl:if test="contains($file, '/') and not(starts-with($file, 'transcriptions/'))">
        <xsl:message>-&gt; <xsl:value-of select="$file"/></xsl:message>
        <!-- Les blancs hors de l'élément racine (entre la déclaration, les instructions
             xml-model et <TEI>) ne sont pas dans l'arbre : ils sont rétablis tels que le
             fichier source les écrit (retour à la ligne ou non après la déclaration et à
             la fin du fichier), un retour à la ligne entre les nœuds du prologue. -->
        <xsl:variable name="raw" select="unparsed-text(base-uri(.))"/>
        <xsl:result-document href="{resolve-uri($file, $out-dir)}">
          <xsl:if test="matches($raw, '^&lt;\?xml[^?]*\?&gt;\r?\n')"><xsl:text>&#xa;</xsl:text></xsl:if>
          <xsl:for-each select="node()">
            <xsl:apply-templates select="." mode="espaces"/>
            <xsl:if test="position() != last() or matches($raw, '\n$')"><xsl:text>&#xa;</xsl:text></xsl:if>
          </xsl:for-each>
        </xsl:result-document>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>

  <!-- Identité. -->
  <xsl:mode name="espaces" on-no-match="shallow-copy"/>

  <!-- Sauts de ligne et de page. -->
  <xsl:template match="lb | pb" mode="espaces">
    <xsl:variable name="d" select="local:decision(., local-name())"/>
    <xsl:choose>
      <xsl:when test="$d = 'espace'"><xsl:text> </xsl:text></xsl:when>
      <xsl:when test="$d = ('rien', 'coller')"/>
      <!-- règle générale : saut collé, hors trait d'union -->
      <xsl:when test="local:glued(.) and not(ends-with(string((preceding::text())[last()]), '-'))">
        <xsl:text> </xsl:text>
      </xsl:when>
    </xsl:choose>
    <xsl:next-match/>
  </xsl:template>

  <!-- coller : le blanc qui touche le saut est retiré du texte voisin. -->
  <xsl:template match="text()[following-sibling::node()[1][self::lb or self::pb]
                              [local:decision(., local-name()) = 'coller']]" mode="espaces" priority="2">
    <xsl:value-of select="replace(., '\s+$', '')"/>
  </xsl:template>
  <xsl:template match="text()[preceding-sibling::node()[1][self::lb or self::pb]
                              [local:decision(., local-name()) = 'coller']]" mode="espaces" priority="1">
    <xsl:value-of select="replace(., '^\s+', '')"/>
  </xsl:template>

  <!-- Ajouts : une espace avant et (ou) après, selon la table. -->
  <xsl:template match="add" mode="espaces">
    <xsl:if test="local:decision(., 'add-gauche') = 'espace'"><xsl:text> </xsl:text></xsl:if>
    <xsl:next-match/>
    <xsl:if test="local:decision(., 'add-droite') = 'espace'"><xsl:text> </xsl:text></xsl:if>
  </xsl:template>

</xsl:stylesheet>
