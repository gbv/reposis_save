<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcrclassification="http://www.mycore.de/xslt/classification"
  xmlns:mcri18n="http://www.mycore.de/xslt/i18n"
  xmlns:mcrmods="http://www.mycore.de/xslt/mods"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:xlink="http://www.w3.org/1999/xlink"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:import href="xslImport:modsmeta:save/object-page/boxes/rights.xsl" />

  <xsl:template match="/">
    <xsl:variable name="mods" select="mycoreobject/metadata/def.modsContainer/modsContainer/mods:mods" />
    <xsl:variable name="institution" select="(
      for $location in $mods/mods:location/mods:physicalLocation[@type = 'current']
      return mcrmods:to-mycoreclass($location, 'single')[@ID = 'mir_institutes']/categories/category
    )[1]" />
    <xsl:variable name="licenses" as="element(license)*">
      <license key="save.objectPage.rights.metadata">
        <xsl:sequence select="normalize-space($institution/label[@xml:lang = 'x-metadata-license']/@text)" />
      </license>
      <license key="save.objectPage.rights.content">
        <xsl:sequence select="
          substring-after(normalize-space($mods/mods:accessCondition[@type = 'use and reproduction'][1]/@xlink:href), '#')
        " />
      </license>
    </xsl:variable>
    <xsl:variable name="boxes">
      <xsl:apply-imports />
    </xsl:variable>
    <xsl:copy-of select="$boxes/node()[not(self::div/@id = 'mir-access-rights')]" />
    <xsl:variable name="rows" as="element(p)*">
      <xsl:for-each select="$licenses[. != ''][mcrclassification:is-category-id('mir_licenses', string(.))]">
        <xsl:variable name="category" select="mcrclassification:category('mir_licenses', string(.))" />
        <xsl:variable name="label" select="mcrclassification:current-label-text($category)" />
        <xsl:variable name="is-last" select="position() = last()" />
        <p class="{string-join(('text-start', 'mb-0'[$is-last]), ' ')}">
          <xsl:value-of select="concat(mcri18n:translate(@key), ' ')" />
          <xsl:choose>
            <xsl:when test="$category/url/@xlink:href">
              <a href="{$category/url/@xlink:href}">
                <xsl:value-of select="$label" />
              </a>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="$label" />
            </xsl:otherwise>
          </xsl:choose>
        </p>
      </xsl:for-each>
    </xsl:variable>
    <xsl:if test="exists($rows)">
      <div id="mir-access-rights">
        <xsl:sequence select="$rows" />
      </div>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
