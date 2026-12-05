# Contract: the feed and the app's update keys

## `Info.plist` keys

| Key | Value | Why |
|---|---|---|
| `SUFeedURL` | `https://github.com/kscott/viewmaster/releases/latest/download/appcast.xml` | R4 |
| `SUPublicEDKey` | `darIHBtk92tG1B/VWSRMaWFxVkpDHKjk846RLn0SnE0=` (made 2026-12-05) | FR-003, R6 |
| `SUEnableAutomaticChecks` | `true` | FR-005; no permission prompt |
| `SUScheduledCheckInterval` | `86400` | FR-005, about daily |
| `SUAllowsAutomaticUpdates` | `true` | FR-006's "install automatically" choice |

## `appcast.xml` (one item; an asset of each Release)

```xml
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Viewmaster</title>
    <item>
      <title>Viewmaster 0.2.0</title>
      <pubDate>Sat, 12 Dec 2026 17:00:00 +0000</pubDate>
      <sparkle:version>0.2.0</sparkle:version>
      <sparkle:shortVersionString>0.2.0</sparkle:shortVersionString>
      <sparkle:minimumSystemVersion>26.0</sparkle:minimumSystemVersion>
      <description><![CDATA[ …the approved notes as HTML… ]]></description>
      <enclosure url="https://github.com/kscott/viewmaster/releases/download/v0.2.0/Viewmaster-Installer-0.2.0.dmg"
                 length="12345678" type="application/octet-stream"
                 sparkle:edSignature="…base64…"/>
    </item>
  </channel>
</rss>
```

Values are XML-escaped; the description is CDATA with any `]]>` split. `verify-feed` accepts a
feed only if an item's `sparkle:version` equals V and its enclosure `url` equals U.
