# Redlight

Een launcher voor macOS in [Blood](https://github.com/anomalyco/blood): apps en bestanden zoeken, rekenen, eenheden, valuta en datums omrekenen, klembordgeschiedenis, schermafbeeldingen, vensterbeheer en vragen aan Claude.

```bash
./build.sh --install
```

Dit bouwt `dist/Redlight.app`, zet hem in `/Applications` en start hem.

## Taal

Redlight volgt de taalvoorkeur van macOS: Nederlands of Engels, en Engels als geen van beide in je lijst staat. Zoeken en omrekenen verstaan altijd beide talen. Getallen en datums staan in de Nederlandse notatie (1.234,5 en 25-12-2026).

## Toestemmingen

Ze staan onder Systeeminstellingen › Privacy en beveiliging:

- **Toegankelijkheid**: voor vensterbeheer en direct plakken.
- **Volledige schijftoegang**: zonder laat macOS bestanden uit onder meer Downloads, Documenten en iCloud Drive weg uit de zoekresultaten.
- **Schermopname**: om schermafbeeldingen te maken en tekst van het scherm te kopiëren.

## Sneltoetsen

⌃⌥Spatie opent Redlight, ⌃⌥V de klembordgeschiedenis en ⌃⌥A een gesprek met Claude. De vensteracties staan in het paneel met hun toets erachter. Wijzigen kan bij Instellingen (⌘, in het paneel).

## Zoeken

Bij het openen staan de laatste vijf apps, bestanden en opdrachten onder Recent. Tijdens het zoeken komt bovenaan wat je vaak en kort geleden opende, als de naam bij je zoektekst past; alleen een naam die precies klopt gaat daar nog voor. Bij een typfout ("chroem") zoekt Redlight naar apps en opdrachten die erop lijken; bestanden komen uit Spotlight en moeten wel kloppen. De apps van macOS zijn ook te vinden op andere namen, zoals "notities", "taakbeheer" of "keychain"; de lijst staat in `src/core/synonyms.blood`.

## Rekenen

Naast sommen werken ook `72 f in c`, `100 usd in eur`, `over 3 weken` en `dagen tot kerst`. Alleen als je met valuta rekent, haalt Redlight de dagkoersen op bij de Europese Centrale Bank, hooguit twee keer per dag.

## Vensters

Bij Instellingen › Vensters stel je in hoeveel ruimte er rond en tussen vensters blijft, van geen tot 32 punten. Die geldt voor helften, hoeken, derden en schermvullend; centreren en bewaarde indelingen houden hun eigen maat.

Het paneel zelf veert bij openen en bij groter of kleiner worden; hoe sterk staat in `src/core/spring.blood`.

Een venster glijdt naar zijn nieuwe plek, behalve als Animaties uit staat of macOS "Verminder beweging" gebruikt. Tekent een app te traag, dan springt het venster meteen naar het einde.

## Vensterindelingen

"Vensterindeling bewaren" onthoudt waar alle vensters staan, onder een naam. Die naam is daarna een opdracht en kan bij Instellingen een sneltoets krijgen. Apps die niet open zijn, worden overgeslagen. Er passen er tien.

## Klembord

De laatste 200 teksten en afbeeldingen (tot 20 MB per stuk) staan onversleuteld in `~/Library/Application Support/Redlight`, alleen leesbaar voor jou. Met ⌘P zet je een item vast; dat telt niet mee en blijft staan als je de geschiedenis wist. Wat een wachtwoordmanager als geheim markeert, wordt niet bewaard.

## Schermafbeeldingen

⌃⌥S toont je recente schermafbeeldingen met een voorbeeld; ↩ plakt de gekozen afbeelding. ⌃⌥4 maakt een nieuwe op het klembord. ⌃⌥R kopieert de tekst uit een deel van het scherm, en ⌘T die uit de gekozen afbeelding. Dat lezen gebeurt op je Mac zelf.

## Claude

⌃⌥A opent een gesprek; in het zoekveld stuurt ⇥ je zoektekst meteen als vraag. ↩ zonder tekst plakt het antwoord, ⌘↩ kopieert het, ⌘N begint opnieuw en esc stopt. Voor gekopieerde tekst zijn er de opdrachten samenvatten, vertalen, herschrijven en uitleggen.

Dit werkt via [Claude Code](https://claude.com/claude-code) op je Mac, met de login die daar al staat, en telt mee voor je gebruik. Er gaat alleen iets naar Anthropic als je zelf een vraag stelt of zo'n opdracht kiest: de vraag, het gesprek tot dan toe en bij een opdracht de gekopieerde tekst. Claude heeft daarbij geen toegang tot je bestanden. Het gesprek staat alleen in het geheugen. Het model kies je bij Instellingen.

## Icoon

`icon/icon.swift` tekent de lagen, `icon/Redlight.icon` voegt ze samen (ook te openen in Icon Composer). Na een wijziging maakt `./icon/build.sh` het icoon opnieuw; daarvoor is Xcode nodig, voor de app zelf niet.

## Ontwikkelen

De code staat in `src/` en bestaat uit twee delen:

- `core/` is de kern: paneel, zoeken naar apps en bestanden, sneltoetsen, instellingen en voorbeeld. De kern kent geen enkele plugin bij naam.
- `plugins/` heeft een map per plugin: `clipboard`, `calculator`, `shots`, `windows` en `claude`. Elke plugin is bij Instellingen › Plugins uit te zetten; zijn opdrachten, sneltoetsen en instellingen verdwijnen dan mee.

Een plugin beschrijft wat er moet staan (regels, een kaart, een voorbeeld, knoppen, instellingen) met de typen uit `core/contract.blood`; de kern tekent en bedient het. Een nieuwe plugin krijgt een eigen map en een regel in `plugins/plugins.blood`. Plugins worden meegebouwd en zijn niet los te installeren.

Het voorbeeld tekent plaatjes op een manier die alleen op Apple-chips klopt (zie `Cg.draw` in `src/core/mac.blood`). `./run.sh` bouwt de app en opent meteen het paneel, `blood test` draait de tests, `blood check` controleert de typen.
