<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcracl="http://www.mycore.de/xslt/acl"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:saverestricted="http://www.gbv.de/reposis/save/xslt/saverestricted"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:include href="resource:xslt/save/functions/saverestricted.xsl" />

  <xsl:template match="mods:*[saverestricted:is-restricted(.)]">
    <xsl:if test="not(mcracl:is-current-user-guest-user())">
      <xsl:next-match />
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
