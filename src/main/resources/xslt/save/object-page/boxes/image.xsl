<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcracl="http://www.mycore.de/xslt/acl"
  xmlns:mcrderivate="http://www.mycore.de/xslt/derivate"
  xmlns:mcri18n="http://www.mycore.de/xslt/i18n"
  xmlns:mcriview2="http://www.mycore.de/xslt/iview2"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:xlink="http://www.w3.org/1999/xlink"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:import href="xslImport:modsmeta:save/object-page/boxes/image.xsl" />

  <xsl:param name="WebApplicationBaseURL" />

  <xsl:template match="/">
    <xsl:variable name="derivate" select="(mycoreobject/structure/derobjects/derobject[
      mcracl:check-permission(@xlink:href, 'read')
      and mcrderivate:is-display-enabled(@xlink:href, 'show-file-viewer')
      and mcriview2:is-completely-tiled(@xlink:href)
    ])[1]" />
    <xsl:if test="exists($derivate)">
      <xsl:variable name="derivate-id" select="string($derivate/@xlink:href)" />
      <xsl:variable name="main-file" select="concat('/', replace(string($derivate/maindoc), '^/', ''))" />
      <xsl:variable name="title" select="
        string((mycoreobject/metadata/def.modsContainer/modsContainer/mods:mods/mods:titleInfo/mods:title)[1])
      " />
      <div id="save-image">
        <a
          href="{$WebApplicationBaseURL}rsc/viewer/{$derivate-id}{iri-to-uri($main-file)}"
          title="{mcri18n:translate('save.objectPage.image.openViewer')}">
          <img
            src="{$WebApplicationBaseURL}servlets/MCRTileCombineServlet/MIN/{$derivate-id}{iri-to-uri($main-file)}"
            alt="{$title}"
            class="img-fluid d-block mx-auto" />
        </a>
      </div>
    </xsl:if>
    <xsl:apply-imports />
  </xsl:template>

</xsl:stylesheet>
