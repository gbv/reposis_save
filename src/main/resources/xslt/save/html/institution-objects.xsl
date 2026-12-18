<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcracl="http://www.mycore.de/xslt/acl"
  xmlns:mcri18n="http://www.mycore.de/xslt/i18n"
  xmlns:mcrproperty="http://www.mycore.de/xslt/property"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:import href="xslImport:badges" />

  <xsl:template match="save-institution-objects">
    <xsl:variable name="institution" select="normalize-space(@institution)" />
    <xsl:variable name="rows" select="if (@rows castable as xs:integer) then xs:integer(@rows) else 6" />
    <xsl:variable name="institution-query" select="concat('category.top:&quot;mir_institutes:', $institution, '&quot;')" />
    <xsl:variable name="owner" select="if (mcracl:is-current-user-guest-user()) then '-*:*' else '*:*'" />
    <xsl:variable name="docs" select="
      if ($institution = '') then () else document(concat(
        'solr:requestHandler:find:condQuery=*',
        '&amp;fq=', encode-for-uri($institution-query),
        '&amp;owner=', encode-for-uri($owner),
        '&amp;rows=', $rows,
        '&amp;sort=', encode-for-uri('derCount desc,created desc')
      ))/response/result/doc
    " />

    <xsl:if test="$docs">
      <div class="mir-break-free mir-break-free--silver save-institution-objects">
        <div class="container">
          <h2 class="save-institution-objects__title">
            <xsl:value-of select="mcri18n:translate('save.institutionObjects.title')" />
          </h2>
          <div class="save-institution-objects__list">
            <xsl:apply-templates select="$docs" mode="save-institution-object" />
          </div>
          <div class="save-institution-objects__more">
            <a
              class="btn btn-outline-primary"
              href="{$ServletsBaseURL}solr/find?condQuery=*&amp;fq={encode-for-uri($institution-query)}">
              <xsl:value-of select="mcri18n:translate('save.institutionObjects.more')" />
            </a>
          </div>
        </div>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template match="doc" mode="save-institution-object">
    <xsl:variable name="id" select="string(str[@name = 'id'])" />
    <xsl:variable name="href" select="concat($WebApplicationBaseURL, 'receive/', $id)" />
    <xsl:variable name="title" select="
      (str[@name = 'search_result_link_text'], str[@name = 'mods.title.main'], $id)[normalize-space()][1]
    " />
    <xsl:variable name="abstract" select="
      (arr[@name = concat('mods.abstract.result.', $CurrentLang)]/str, str[@name = 'mods.abstract.result'])[1]
    " />

    <div class="save-institution-objects__item">
      <a class="save-institution-objects__thumbnail" href="{$href}" tabindex="-1" aria-hidden="true">
        <xsl:variable name="placeholder-src"
          select="concat($WebApplicationBaseURL, 'images/icons/icon_common_disabled.png')" />
        <xsl:variable name="thumbnail-src" select="concat($WebApplicationBaseURL, 'api/iiif/image/v2/thumbnail/', $id,
          '/full/', mcrproperty:get('MIR.Thumbnail.IIIF.Resolution'), '/0/default.jpg')" />
        <xsl:choose>
          <xsl:when test="xs:integer((int[@name = 'derCount'], 0)[1]) = 0">
            <img alt="" src="{$placeholder-src}" />
          </xsl:when>
          <xsl:when test="mcracl:is-current-user-guest-user()">
            <img alt="" loading="lazy" src="{$thumbnail-src}" data-placeholder="{$placeholder-src}" />
          </xsl:when>
          <xsl:otherwise>
            <img alt="" src="{$placeholder-src}" data-iiif-jwt="{$thumbnail-src}" />
          </xsl:otherwise>
        </xsl:choose>
      </a>
      <div class="save-institution-objects__body">
        <div class="mir-badge-container">
          <xsl:variable name="date" select="(str[@name = 'mods.dateCreated'], str[@name = 'mods.dateCreated.host'])[1]" />
          <xsl:if test="$date">
            <xsl:call-template name="output-date-badge">
              <xsl:with-param name="date" select="$date" />
            </xsl:call-template>
          </xsl:if>
          <xsl:call-template name="output-classification-badge">
            <xsl:with-param name="classification" select="'mir_genres'" />
            <xsl:with-param name="class" select="'mir-badge-genre'" />
            <xsl:with-param name="tooltip-key" select="'component.mods.genre'" />
          </xsl:call-template>
        </div>
        <h3 class="save-institution-objects__item-title">
          <a href="{$href}">
            <xsl:value-of select="$title" />
          </a>
        </h3>
        <xsl:if test="normalize-space($abstract)">
          <p class="save-institution-objects__abstract">
            <xsl:value-of select="$abstract" />
          </p>
        </xsl:if>
      </div>
    </div>
  </xsl:template>

</xsl:stylesheet>
