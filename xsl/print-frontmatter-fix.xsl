<?xml version="1.0"?>

<!-- Custom LaTeX overrides for the MATH 4043 edition of AATA.        -->
<!--                                                                  -->
<!-- The stock PreTeXt "dedication" element is designed for a short,  -->
<!-- centered, large-font dedication ("To my parents") on its own     -->
<!-- page.  We repurpose <dedication> in frontmatter.xml to hold the  -->
<!-- "About This Edition" note, which reads better as an ordinary,    -->
<!-- left-justified paragraph immediately following the copyright     -->
<!-- page rather than as a separate, oversized, centered page.        -->

<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0">

<xsl:import href="../xsl/pretext-latex.xsl" />

<!-- Identical to the core copyright-page template, except the final -->
<!-- "\null\clearpage" is dropped so the "About This Edition" note   -->
<!-- (see the "dedication" override below) continues on the same     -->
<!-- page instead of starting a new one.                             -->
<xsl:template match="book" mode="copyright-page">
    <xsl:text>%% begin: copyright-page&#xa;</xsl:text>
    <xsl:text>\thispagestyle{empty}&#xa;</xsl:text>
    <xsl:apply-templates select="frontmatter/colophon" mode="label" />
    <xsl:if test="not(../docinfo/author-biographies/@length = 'long')">
        <xsl:apply-templates select="frontmatter/biography" mode="copyright-page" />
    </xsl:if>
    <xsl:text>\vspace*{\stretch{2}}&#xa;</xsl:text>

    <xsl:if test="$bibinfo/credit[role]">
        <xsl:text>\par\noindent&#xa;</xsl:text>
    </xsl:if>
    <xsl:for-each select="$bibinfo/credit[role]">
        <xsl:text>\textbf{</xsl:text>
        <xsl:apply-templates select="role" />
        <xsl:text>}:\ \ </xsl:text>
        <xsl:apply-templates select="entity" />
        <xsl:if test="following-sibling::credit">
            <xsl:text>\\</xsl:text>
        </xsl:if>
        <xsl:text>&#xa;</xsl:text>
    </xsl:for-each>
    <xsl:if test="$bibinfo/credit[role]">
        <xsl:text>\par\vspace*{\stretch{2}}&#xa;</xsl:text>
    </xsl:if>

    <xsl:if test="$bibinfo/edition" >
        <xsl:text>\noindent{\bfseries </xsl:text>
        <xsl:apply-templates select="$bibinfo/edition" mode="type-name"/>
        <xsl:text>}: </xsl:text>
        <xsl:apply-templates select="$bibinfo/edition" />
        <xsl:text>\par\medskip&#xa;</xsl:text>
    </xsl:if>

    <xsl:apply-templates select="$bibinfo/website"/>

    <xsl:for-each select="$bibinfo/copyright">
        <xsl:text>\noindent</xsl:text>
        <xsl:call-template name="copyright-character"/>
        <xsl:apply-templates select="year" />
        <xsl:text>\quad{}</xsl:text>
        <xsl:apply-templates select="holder" />
        <xsl:if test="shortlicense">
            <xsl:text>\\[0.5\baselineskip]&#xa;</xsl:text>
            <xsl:apply-templates select="shortlicense" />
        </xsl:if>
        <xsl:text>\par\medskip&#xa;</xsl:text>
    </xsl:for-each>

    <xsl:text>\vspace*{\stretch{1}}&#xa;</xsl:text>
    <xsl:if test="$bibinfo/support">
        <xsl:apply-templates select="$bibinfo/support" mode="copyright-page"/>
    </xsl:if>
    <xsl:text>%% end:   copyright-page&#xa;</xsl:text>
</xsl:template>

<!-- Renders the "About This Edition" note as normal, left-justified -->
<!-- paragraphs continuing the copyright page, instead of a separate -->
<!-- centered, large-font dedication page.                           -->
<xsl:template match="dedication">
    <xsl:text>%% begin: dedication-page&#xa;</xsl:text>
    <xsl:text>\bigskip&#xa;</xsl:text>
    <xsl:apply-templates select="p"/>
    <xsl:text>\clearpage&#xa;</xsl:text>
    <xsl:text>%% end:   dedication-page&#xa;</xsl:text>
    <xsl:if test="$b-latex-two-sides">
        <xsl:text>%% begin: obverse-dedication-page (empty)&#xa;</xsl:text>
        <xsl:text>\thispagestyle{empty}&#xa;</xsl:text>
        <xsl:text>\null%&#xa;</xsl:text>
        <xsl:text>\clearpage&#xa;</xsl:text>
        <xsl:text>%% end:   obverse-dedication-page (empty)&#xa;</xsl:text>
    </xsl:if>
</xsl:template>

<xsl:template match="dedication/p|dedication/p[1]" priority="1">
    <xsl:apply-templates/>
    <xsl:text>&#xa;&#xa;</xsl:text>
</xsl:template>

</xsl:stylesheet>
