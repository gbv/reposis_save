<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcracl="http://www.mycore.de/xslt/acl"
  xmlns:mcrderivate="http://www.mycore.de/xslt/derivate"
  xmlns:mcri18n="http://www.mycore.de/xslt/i18n"
  xmlns:mcriview2="http://www.mycore.de/xslt/iview2"
  xmlns:mcrproperty="http://www.mycore.de/xslt/property"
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
      <xsl:variable name="supported-types" select="
        tokenize(string(mcrproperty:get('MCR.Module-iview2.SupportedContentTypes')), ',') ! normalize-space()
      " />
      <xsl:variable name="files" select="distinct-values((
        $main-file,
        document(concat('ifs:', $derivate-id, '/'))/mcr_directory/children/child[@type = 'file']
          [normalize-space(contentType) = $supported-types]/concat('/', name)
      ))" />
      <xsl:variable name="images" select="
        for $file in $files
        return let $path := string-join(tokenize($file, '/') ! encode-for-uri(.), '/')
        return map {
          'src': concat($WebApplicationBaseURL, 'servlets/MCRTileCombineServlet/MIN/', $derivate-id, $path),
          'href': concat($WebApplicationBaseURL, 'rsc/viewer/', $derivate-id, $path)
        }
      " />
      <xsl:variable name="title" select="
        string((mycoreobject/metadata/def.modsContainer/modsContainer/mods:mods/mods:titleInfo/mods:title)[1])
      " />
      <div id="save-image">
        <div
          class="save-image-gallery"
          data-images="{serialize(array { $images }, map { 'method': 'json' })}">
          <a
            href="{$images[1]?href}"
            title="{mcri18n:translate('save.objectPage.image.openViewer')}">
            <img
              src="{$images[1]?src}"
              alt="{$title}"
              class="img-fluid d-block mx-auto" />
          </a>
          <xsl:if test="count($images) gt 1">
            <div class="save-image-pager d-flex justify-content-between align-items-center mt-2">
              <button
                type="button"
                class="btn btn-sm btn-outline-secondary save-image-previous"
                aria-label="{mcri18n:translate('save.objectPage.image.previous')}">
                <xsl:text>&lt;</xsl:text>
              </button>
              <span class="save-image-count" aria-live="polite">
                <xsl:value-of select="concat('1 / ', count($images))" />
              </span>
              <button
                type="button"
                class="btn btn-sm btn-outline-secondary save-image-next"
                aria-label="{mcri18n:translate('save.objectPage.image.next')}">
                <xsl:text>&gt;</xsl:text>
              </button>
            </div>
          </xsl:if>
        </div>
      </div>
    </xsl:if>
    <xsl:apply-imports />
  </xsl:template>

</xsl:stylesheet>
