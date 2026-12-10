<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcrclassification="http://www.mycore.de/xslt/classification"
  xmlns:mcri18n="http://www.mycore.de/xslt/i18n"
  xmlns:mcrmods="http://www.mycore.de/xslt/mods"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:xlink="http://www.w3.org/1999/xlink"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:import href="xslImport:modsmeta:save/object-page/boxes/institution.xsl" />

  <xsl:param name="CurrentLang" />
  <xsl:param name="ServletsBaseURL" />
  <xsl:param name="WebApplicationBaseURL" />

  <xsl:template match="/">
    <xsl:variable name="institution" select="(
      for $location in mycoreobject/metadata/def.modsContainer/modsContainer/mods:mods/mods:location
        /mods:physicalLocation[@type = 'current']
      return mcrmods:to-mycoreclass($location, 'single')[@ID = 'mir_institutes']/categories/category
    )[1]" />
    <xsl:if test="exists($institution)">
      <xsl:variable name="institution-id" select="string($institution/@ID)" />
      <xsl:variable name="objects-url" select="concat($ServletsBaseURL, 'solr/find?condQuery=*&amp;fq=category.top:%22',
        encode-for-uri(concat('mir_institutes:', $institution-id)), '%22')" />
      <xsl:variable name="page-path" select="concat('content/institutions/', $institution-id, '.xml')" />
      <xsl:variable name="page" select="
        if (doc-available(concat('webapp:', $page-path))) then doc(concat('webapp:', $page-path)) else ()
      " />
      <xsl:variable name="isil" select="normalize-space($institution/label[@xml:lang = 'x-isil']/@text)" />
      <xsl:variable name="summary" select="$page/MyCoReWebPage/section[@xml:lang = 'x-summary'][1]" />
      <div id="save-institution">
        <h4 class="h5">
          <xsl:value-of select="mcrclassification:current-label-text($institution)" />
        </h4>
        <xsl:choose>
          <xsl:when test="normalize-space(translate($summary, '&#160;', '')) or exists($summary//img)">
            <div class="save-institution-summary">
              <xsl:apply-templates select="$summary/node()" mode="institution-summary">
                <xsl:with-param name="page-url" select="concat($WebApplicationBaseURL, $page-path)" tunnel="yes" />
              </xsl:apply-templates>
            </div>
          </xsl:when>
          <xsl:otherwise>
            <p class="text-muted">
              <xsl:value-of select="mcri18n:translate('save.objectPage.institution.placeholder')" />
            </p>
          </xsl:otherwise>
        </xsl:choose>
        <ul class="list-unstyled mb-0">
          <li>
            <a href="{$WebApplicationBaseURL}{$page-path}">
              <xsl:value-of select="mcri18n:translate('save.objectPage.institution.page')" />
            </a>
          </li>
          <li>
            <a href="{$objects-url}">
              <xsl:value-of select="mcri18n:translate('save.objectPage.institution.objects')" />
            </a>
          </li>
          <xsl:if test="$isil">
            <li>
              <a href="https://kulturerbe.niedersachsen.de/kultureinrichtung/isil_{encode-for-uri($isil)}/">
                <xsl:value-of select="mcri18n:translate('save.objectPage.institution.kulturerbe')" />
              </a>
            </li>
          </xsl:if>
          <xsl:if test="$institution/url/@xlink:href">
            <li>
              <a href="{$institution/url/@xlink:href}">
                <xsl:value-of select="mcri18n:translate('save.objectPage.institution.website')" />
              </a>
            </li>
          </xsl:if>
        </ul>
      </div>
    </xsl:if>
    <xsl:apply-imports />
  </xsl:template>

  <xsl:template match="node() | @*" mode="institution-summary">
    <xsl:copy>
      <xsl:apply-templates select="@* | node()" mode="institution-summary" />
    </xsl:copy>
  </xsl:template>

  <xsl:template match="@href | @src" mode="institution-summary">
    <xsl:param name="page-url" as="xs:string" tunnel="yes" />
    <xsl:attribute name="{local-name()}">
      <xsl:try select="resolve-uri(., $page-url)">
        <xsl:catch select="string(.)" />
      </xsl:try>
    </xsl:attribute>
  </xsl:template>

</xsl:stylesheet>
