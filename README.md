# 📡 LiveInvader-ESX

Ein Anzeigen-System (Schwarzes Brett) für **FiveM ESX Legacy**, inspiriert von LiveInvader aus GTA V Online.

Spieler können Anzeigen aufgeben, die dann auf der linken Bildschirmseite im Intervall für alle Spieler angezeigt werden.

## ✨ Features

- **Anzeigen aufgeben** – Spieler können Anzeigen mit Titel, Nachricht, Kategorie und Telefonnummer erstellen
- **Automatische Anzeige** – Anzeigen werden auf der linken Bildschirmseite im Intervall rotierend eingeblendet
- **Kategorien** – Verkauf, Suche, Jobangebot, Immobilien, Fahrzeuge, Dienstleistung, Event, Sonstiges
- **Kostensystem** – Verschiedene Laufzeiten (15 Min – 12 Std) mit unterschiedlichen Preisen
- **ESX Integration** – Bezahlung über Bargeld oder Bankkonto
- **NPC-Interaktion** – Optionaler NPC mit Blip auf der Karte
- **Eigene Anzeigen verwalten** – Übersicht und Löschfunktion für eigene Anzeigen
- **Automatische Bereinigung** – Abgelaufene Anzeigen werden automatisch deaktiviert
- **Schönes UI** – Modernes Design in Rot/Grau-Optik

## 📋 Voraussetzungen

- [ESX Legacy](https://github.com/esx-framework/esx_core)
- [oxmysql](https://github.com/overextended/oxmysql)

## 🚀 Installation

1. **Resource herunterladen** und in den `resources`-Ordner kopieren
2. **SQL-Datei importieren** – Führe `sql/install.sql` in deiner Datenbank aus
3. **Resource starten** – Füge folgendes in deine `server.cfg` ein:
   ```
   ensure liveInvader-esx
   ```
4. **Server neustarten**

## ⚙️ Konfiguration

Die Konfiguration findest du in `config.lua`:

| Einstellung | Beschreibung | Standard |
|---|---|---|
| `Config.OpenCommand` | Befehl zum Öffnen | `liveinvader` |
| `Config.OpenKey` | Taste zum Öffnen | `F7` |
| `Config.UseNPC` | NPC aktivieren | `true` |
| `Config.NPCCoords` | NPC-Position | LiveInvader-Gebäude |
| `Config.DisplayInterval` | Intervall zwischen Anzeigen (ms) | `15000` |
| `Config.DisplayDuration` | Anzeigedauer pro Anzeige (ms) | `8000` |
| `Config.MaxAdsPerPlayer` | Max. aktive Anzeigen pro Spieler | `3` |
| `Config.Prices` | Preisliste für Laufzeiten | Siehe config.lua |

## 🎮 Nutzung

- **F7** drücken oder `/liveinvader` eingeben, um das Menü zu öffnen
- Alternativ zum **NPC** gehen und **E** drücken
- Kategorie, Titel, Nachricht und Laufzeit wählen
- Anzeige aufgeben – Kosten werden automatisch abgezogen

## 📸 UI-Vorschau

Das UI ist in einer modernen Rot/Grau-Optik gehalten mit:
- Übersichtlichem Anzeigen-Formular mit Kategorie-Grid
- Preisauswahl mit Kostenübersicht
- Anzeigen-Overlay auf der linken Bildschirmseite
- Benachrichtigungen bei Erfolg/Fehler

## 📁 Dateistruktur

```
liveInvader-esx/
├── fxmanifest.lua          # Resource-Manifest
├── config.lua              # Konfiguration
├── client/
│   └── main.lua            # Client-seitiges Script
├── server/
│   └── main.lua            # Server-seitiges Script
├── html/
│   ├── index.html          # NUI-HTML
│   ├── css/
│   │   └── style.css       # Stylesheet (Rot/Grau-Optik)
│   └── js/
│       └── app.js          # NUI-JavaScript
└── sql/
    └── install.sql          # Datenbank-Tabelle
```

## 📜 Lizenz

Dieses Projekt steht unter der MIT-Lizenz.
