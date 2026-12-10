<?xml version="1.0" encoding="UTF-8"?>
<!-- saxonee -config:package-config.xml -xsl:src/main.xsl -it -->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"  
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:file="http://expath.org/ns/file"
  xmlns:xi="http://www.w3.org/2001/XInclude"
  xpath-default-namespace="http://www.tei-c.org/ns/1.0"
  exclude-result-prefixes="#all"
  version="3.0">
  
  <xsl:output method="xml" encoding="UTF-8" indent="yes" />
  <xsl:strip-space elements="*" />
  
  <!-- Permet le passage du chemin template en ligne de commande avec -template=... -->
  <xsl:param name="fct:config" select="doc('../config.xml')/fct:*" />
  
  
  <xsl:variable name="fct:tree"
    select="fct:parse($fct:path, $fct:config)" />
  
  <!--<xsl:template
  name="xsl:initial-template">
    <xsl:variable name="f:tree" select="fct:parse($fct:path, $fct:config)"/>
    <xsl:result-document>
      <xsl:sequence select="$f:tree"/>
    </xsl:result-document>
  </xsl:template>-->
  <xd:doc scope="template" name="xsl:initial-template">
    <xd:desc>
      <xd:head>Initial template</xd:head>
      <xd:p>Entry point for the build: iterates all routes, generates and writes index.html for each route using dynamic XSLT.</xd:p>
    </xd:desc>
  </xd:doc>
  <xsl:template name="xsl:initial-template">
    <xsl:variable name="build-path" select="normalize-space($fct:config//fct:buildPath)" />
    <xsl:variable name="base-path" select="if ($build-path) then $build-path else 'build'" />
    <xsl:variable name="routes" select="fct:all-routes($fct:tree/fct:routes/fct:route)" />
    <xsl:for-each select="$routes[self::fct:route][@path]">
      <xsl:message>
        Traitement de la route : <xsl:value-of select="name()"/> @path=<xsl:value-of select="@path"/>
      </xsl:message>
      <xsl:variable name="output-file" select="fct:route-output-file(., $base-path)" />
      <xsl:variable name="xslt" select="fct:route-xslt($fct:tree, @path)" />
      <xsl:result-document href="{$output-file}">
        <xsl:sequence select="transform(map{ 'stylesheet-node': $xslt, 'source-node': . })?output" />
      </xsl:result-document>
    </xsl:for-each>
  </xsl:template>
  
</xsl:stylesheet>