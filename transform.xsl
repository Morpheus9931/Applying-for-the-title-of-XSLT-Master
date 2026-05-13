<?xml version="1.0" encoding="UTF-8"?>

<xsl:stylesheet version="1.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

    <xsl:output method="html" encoding="UTF-8" indent="yes"/>

    <!-- Ключ для группировки по городам -->
    <xsl:key name="cityKey" match="item" use="@city"/>

    <!-- Ключ для группировки компаний внутри города.
         Здесь используется city + org, чтобы ООО Светлана в Москве
         и ООО Светлана в Петербурге считались разными компаниями. -->
    <xsl:key name="companyKey" match="item" use="concat(@city, '|', @org)"/>

    <xsl:template match="/orgs">
        <html>
            <head>
                <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
                <title>Города</title>
            </head>

            <body>
                <h1>Города и компании</h1>

                <ul>
                    <!-- Уникальные города -->
                    <xsl:for-each select="item[generate-id() = generate-id(key('cityKey', @city)[1])]">
                        <xsl:variable name="currentCity" select="@city"/>

                        <li>
                            <h3>
                                <xsl:value-of select="$currentCity"/>
                            </h3>

                            <p>
                                <xsl:text>Всего товаров: </xsl:text>
                                <xsl:value-of select="count(key('cityKey', $currentCity))"/>
                            </p>

                            <!-- Уникальные компании внутри текущего города -->
                            <xsl:for-each select="/orgs/item[@city = $currentCity]
                                [generate-id() = generate-id(key('companyKey', concat(@city, '|', @org))[1])]">

                                <xsl:variable name="currentOrg" select="@org"/>

                                <ul>
                                    <li>
                                        <h4>
                                            <xsl:value-of select="$currentOrg"/>
                                        </h4>

                                        <p>
                                            <xsl:text>Всего товаров: </xsl:text>
                                            <xsl:value-of select="count(key('companyKey', concat($currentCity, '|', $currentOrg)))"/>
                                        </p>

                                        <ul>
                                            <xsl:for-each select="key('companyKey', concat($currentCity, '|', $currentOrg))">
                                                <xsl:sort select="@title"/>
                                                <li>
                                                    <xsl:value-of select="@title"/>
                                                </li>
                                            </xsl:for-each>
                                        </ul>
                                    </li>
                                </ul>

                            </xsl:for-each>
                        </li>
                    </xsl:for-each>
                </ul>
            </body>
        </html>
    </xsl:template>

</xsl:stylesheet>
