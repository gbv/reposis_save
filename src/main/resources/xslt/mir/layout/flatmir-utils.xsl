<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcri18n="http://www.mycore.de/xslt/i18n"
  xmlns:mcrversion="http://www.mycore.de/xslt/mcrversion"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:mcracl="http://www.mycore.de/xslt/acl"
  exclude-result-prefixes="#all">

  <xsl:import href="resource:xslt/mir/layout/common.xsl" />

  <xsl:template name="mir.navigation">

    <div class="header container-lg">

      <div class="header__logo">
        <a
          href="https://landschaftsverband.org/"
          class="text-decoration-none">
          <img src="{$WebApplicationBaseURL}/images/lvs-logo.svg" />
        </a>
      </div>

      <div class="header__project">
        <a
          href="{concat($WebApplicationBaseURL,substring($loaded_navigation_xml/@hrefStartingPage,2))}"
          class="text-decoration-none">
          SAVe
        </a>
      </div>

      <div class="header__login">
        <nav class="navbar navbar-light navbar-expand">
          <ul class="navbar-nav" title="{mcri18n:translate('save.login')}">
            <xsl:call-template name="mir.loginMenu" />
          </ul>
        </nav>
      </div>

      <div class="header__menu mir-main-nav">
        <nav class="navbar navbar-expand-xl navbar-light bg-white">
          <button
            class="navbar-toggler"
            type="button"
            data-bs-toggle="collapse"
            data-bs-target=".mir-main-nav__entries--mobile"
            aria-controls="mir-main-nav__entries--mobile"
            aria-expanded="false"
            aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
          </button>
          <div
            class="collapse navbar-collapse mir-main-nav__entries justify-content-between">
            <ul class="navbar-nav ms-auto me-auto mt-2 mt-lg-0">
              <xsl:call-template name="mir.generate_single_menu_entry">
                <xsl:with-param name="menuID" select="'main'"/>
              </xsl:call-template>
              <xsl:for-each select="$loaded_navigation_xml/menu">
                <xsl:choose>
                  <xsl:when test="@id='main'"/>
                  <xsl:when test="@id='brand'"/>
                  <xsl:when test="@id='below'"/>
                  <xsl:when test="@id='user'"/>
                  <xsl:when test="@id='search'">
                    <xsl:call-template name="mir.generate_single_menu_entry">
                      <xsl:with-param name="menuID" select="'search'"/>
                    </xsl:call-template>
                  </xsl:when>
                  <xsl:when test="@id='about'"/>
                  <xsl:otherwise>
                    <xsl:apply-templates select="."/>
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:for-each>
              <xsl:call-template name="mir.generate_single_menu_entry">
                <xsl:with-param name="menuID" select="'about'"/>
              </xsl:call-template>
            </ul>
          </div>
        </nav>
      </div>

      <div class="header__menu header__menu--sub mir-sub-nav">
        <nav class="navbar navbar-light bg-white navbar-expand">
          <ul class="navbar-nav">
            <xsl:call-template name="mir.basketMenu" />
          </ul>
        </nav>
        <div class="search-button search-toggler js-search-toggler">
          <i class="fas fa-search search-button__icon"></i>
          <i class="fa-regular fa-circle-xmark search-button__close"></i>
        </div>
      </div>

      <div class="search-bar">
        <div class="container p-0">
          <div class="search-bar__form">
            <form
              action="{$WebApplicationBaseURL}servlets/solr/find"
              class=""
              role="search">

              <xsl:variable name="initialCondQuery" select="/response/lst[@name='responseHeader']/lst[@name='params']/str[@name='initialCondQuery']" />

              <div class="js-searchbar search-bar__input">
                <input
                  id="searchbar"
                  name="condQuery"
                  placeholder="{mcri18n:translate('mir.navsearch.placeholder')}"
                  class="form-control search-query"
                  type="text"
                  aria-label="Search" />

                <input type="hidden" id="initialCondQueryMirFlatmirLayout" name="initialCondQuery">
                  <xsl:attribute name="value">
                    <xsl:choose>
                      <xsl:when test="$initialCondQuery">
                        <xsl:value-of select="$initialCondQuery"/>
                      </xsl:when>
                      <xsl:otherwise>
                        <xsl:value-of select="'*'"/>
                      </xsl:otherwise>
                    </xsl:choose>
                  </xsl:attribute>
                </input>
                <xsl:choose>
                  <xsl:when test="contains($isSearchAllowedForCurrentUser, 'true')">
                    <input name="owner" type="hidden" value="createdby:*" />
                  </xsl:when>
                   <xsl:when test="not(mcracl:is-current-user-guest-user())">
                    <input name="owner" type="hidden" value="createdby:{$CurrentUser}" />
                  </xsl:when>
                </xsl:choose>
                <button type="submit" class="btn text-white">
                  <i class="fas fa-search search-button__icon"></i>
                </button>
              </div>
            </form>
          </div>
        </div>
      </div>

    </div>

    <div class="collapse mir-main-nav__entries--mobile">
      <button
        class="mir-main-nav__entries--mobile-close btn"
        type="button"
        data-bs-toggle="collapse"
        data-bs-target=".mir-main-nav__entries--mobile"
        aria-controls="mir-main-nav__entries--mobile"
        aria-expanded="false"
        aria-label="Toggle navigation">
        <i class="far fa-times-circle "></i>
      </button>

      <ul class="navbar-nav">
        <xsl:call-template name="mir.generate_single_menu_entry">
          <xsl:with-param name="menuID" select="'main'"/>
        </xsl:call-template>
        <xsl:for-each select="$loaded_navigation_xml/menu">
          <xsl:choose>
            <xsl:when test="@id='main'"/>
            <xsl:when test="@id='brand'"/>
            <xsl:when test="@id='below'"/>
            <xsl:when test="@id='user'"/>
            <xsl:when test="@id='search'">
              <xsl:call-template name="mir.generate_single_menu_entry">
                <xsl:with-param name="menuID" select="'search'"/>
              </xsl:call-template>
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="."/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:for-each>
      </ul>
    </div>
  </xsl:template>

  <xsl:template name="mir.jumbotwo">
    <!-- show only on startpage -->
    <xsl:if test="//div/@class='jumbotwo'">
      <div class="intro-tiles"></div>
      <div class="container">
        <div class="intro-headline">
          <div class="intro-headline__title">
            <h1>
              <a
                href="{concat($WebApplicationBaseURL,substring($loaded_navigation_xml/@hrefStartingPage,2))}"
                class="text-decoration-none">SAVe</a>
            </h1>
          </div>
          <div class="intro-headline__slogan">
            <h2>Sammlungen und Archive im Verbund erschließen</h2>
          </div>
        </div>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="mir.footer">
    <div class="container footer-menu">

      <div class="row">
        <div class="col project-copyright">© 2026</div>
        <div class="col project-footer">
          <ul class="internal_links">
            <xsl:apply-templates select="$loaded_navigation_xml/menu[@id='below']/*" />
          </ul>
        </div>
      </div>
    </div>
  </xsl:template>

  <xsl:template name="mir.powered_by">
    <div class="footer-mycore">
      <xsl:variable name="version" select="concat('MyCoRe ', mcrversion:complete-version())" />
      <div id="powered_by">
        <a href="https://www.mycore.de">
          <img
            src="{$WebApplicationBaseURL}mir-layout/images/logo-mycore-white.svg"
            title="{$version}"
            alt="powered by MyCoRe" />
        </a>
      </div>
    </div>
  </xsl:template>

</xsl:stylesheet>
