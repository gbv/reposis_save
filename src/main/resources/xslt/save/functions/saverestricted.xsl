<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:saverestricted="http://www.gbv.de/reposis/save/xslt/saverestricted"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:function name="saverestricted:is-restricted" as="xs:boolean">
    <xsl:param name="element" as="element()" />
    <xsl:sequence select="exists($element[
      self::mods:note[@type = 'ownership']
      | self::mods:physicalLocation[@type = 'discovery'][parent::mods:location]
      | self::mods:shelfLocator[parent::mods:location]
      | self::mods:identifier[@type = 'kuni']
    ])" />
  </xsl:function>

</xsl:stylesheet>
