# Vauldy · Graphit-Logo

Reduziertes weißes V auf einer Graphitkachel. Eine einzelne abgeschrägte Ecke
erinnert an eine Dokumentseite. Das Symbol wird in Finder, Dock, Seitenleiste
und Einstieg verwendet. Mit dem integrierten ImageGen-Werkzeug am 08.12.2026
erstellt; der Erstellprompt liegt in `prompt.txt`.

- `Vauldy.png`: generierte Quelle, 1254 × 1254 Pixel, RGBA mit transparentem Außenbereich.
  Die PNG-Kompression wurde verlustfrei optimiert; alle RGBA-Pixel sind unverändert.
- Die Quelle wird unverändert im App-Bundle als `Vauldy.png` für die Oberfläche mitgeliefert.
- `scripts/mcp/package.py` erzeugt beim Paketbau mit den nativen macOS-Werkzeugen
  `sips` und `iconutil` alle zehn Icon-Darstellungen von 16 bis 1024 Pixeln.
- Die erzeugte `Vauldy.icns` wird vor der Signierung in Haupt- und Status-App kopiert
  und jeweils als `CFBundleIconFile` eingetragen. Die Ableitung entsteht ausschließlich
  im temporären Paketbereich; im Repository liegt keine potenziell veraltete ICNS-Kopie.

Der Graphit-Prüfworkflow vergleicht Quell-PNG, gebündelte Bildressource und beide
ICNS-Dateien mit dem tatsächlich ausgegebenen ZIP. Farbe, Form und Transparenz
werden bei der Größenkonvertierung nicht gestalterisch verändert.
