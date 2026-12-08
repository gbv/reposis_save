<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:saverestricted="http://www.gbv.de/reposis/save/xslt/saverestricted"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:include href="resource:xslt/save/functions/saverestricted.xsl" />

  <xsl:mode on-no-match="shallow-copy" />

  <xsl:template match="mods:*[saverestricted:is-restricted(.)]" />

</xsl:stylesheet>
