<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcracl="http://www.mycore.de/xslt/acl"
  xmlns:mcrclassification="http://www.mycore.de/xslt/classification"
  xmlns:mcrmods="http://www.mycore.de/xslt/mods"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:include href="resource:xslt/default-parameters.xsl" />
  <xsl:include href="xslInclude:functions" />

  <xsl:output method="text" encoding="UTF-8" media-type="text/csv" />

  <xsl:template match="/">
    <xsl:variable name="show-inventory-number" select="not(mcracl:is-current-user-guest-user())" />
    <xsl:text>&#xFEFF;</xsl:text>
    <xsl:value-of select="string-join((
      'Objekttitel',
      if ($show-inventory-number) then 'Inventarnummer' else (),
      'Einrichtung',
      'Link'
    ), ';')" />
    <xsl:text>&#xA;</xsl:text>
    <xsl:for-each select="//mods:mods">
      <xsl:variable name="institution" select="(
        for $element in (
          mods:location/mods:physicalLocation[@type = 'current'],
          mods:recordInfo/mods:recordContentSource
        )
        return mcrmods:to-mycoreclass($element, 'single')[@ID = 'mir_institutes']/categories/category
      )[1]" />
      <xsl:variable name="values" as="xs:string*" select="(
        string((mods:titleInfo[not(@type)]/mods:title, mods:titleInfo/mods:title)[1]),
        if ($show-inventory-number)
        then string-join(mods:location/mods:shelfLocator ! normalize-space(), ', ')
        else (),
        if (exists($institution)) then mcrclassification:current-label-text($institution) else '',
        if (@ID) then concat($WebApplicationBaseURL, 'receive/', @ID) else ''
      )" />
      <xsl:value-of select="string-join(
        $values ! concat('&quot;', replace(normalize-space(.), '&quot;', '&quot;&quot;'), '&quot;'),
        ';'
      )" />
      <xsl:text>&#xA;</xsl:text>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
