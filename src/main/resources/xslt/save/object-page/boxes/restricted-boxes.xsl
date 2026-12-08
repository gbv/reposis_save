<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcracl="http://www.mycore.de/xslt/acl"
  xmlns:mcrproperty="http://www.mycore.de/xslt/property"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:import href="xslImport:modsmeta:save/object-page/boxes/restricted-boxes.xsl" />

  <xsl:template match="/">
    <xsl:variable name="is-admin" select="mcracl:is-current-user-in-role('admin')" />
    <xsl:variable name="is-editor" select="$is-admin or mcracl:is-current-user-in-role('editor')" />
    <xsl:variable name="hidden-boxes" select="(
      if ($is-admin) then () else tokenize(string(mcrproperty:get('SAVE.ObjectPage.AdminOnlyBoxes')), ','),
      if ($is-editor) then () else tokenize(string(mcrproperty:get('SAVE.ObjectPage.EditorOnlyBoxes')), ',')
    ) ! normalize-space()[. != '']" />
    <xsl:choose>
      <xsl:when test="empty($hidden-boxes)">
        <xsl:apply-imports />
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="boxes">
          <xsl:apply-imports />
        </xsl:variable>
        <xsl:copy-of select="$boxes/node()[not(self::div/@id = $hidden-boxes)]" />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

</xsl:stylesheet>
