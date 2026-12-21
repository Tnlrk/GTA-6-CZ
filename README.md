# GTA 6 CZ

Neoficiální komunitní AI čeština pro Grand Theft Auto VI (Xbox Series build 1.0.2.1). Jde o raný testovací build.

## Aktuální verze: v0.04

Přeloženo je 100 % hry (558 738 změněných klíčů v 2 338 souborech z celkových 566 942 záznamů napříč 2 344 tabulkami v `data.rpf`, `shared_minigame000.rpf` a `story000.rpf`; zbylé položky zůstávají shodné s angličtinou, například vlastní jména nebo názvy skladeb). Zahrnuje UI, menu, předměty, knihy, noviny, weby, SMSky, Snapmatic, minihry a všechny příběhové i ambientní dialogy.

Kontrola oproti oficiální polštině a technický audit (566 942 záznamů):
- pokrytí korekturou `EN + PL -> CZ`: 100,0 % (všech 555 797 unikátních jednotek)
- shoda mluvnického rodu s oficiální polštinou: 99,4 %
- chyby v herních tazích (`~n~`, `~sl:~` apod.): 0
- polská písmena, cizí abecedy, nekomponovaná diakritika a neviditelné znaky: 0
- ověření všech tří upravených RPF archivů přes `vicerpf`: 0 chyb, 0 varování

## Jak překlad vznikal

Překlad nevznikal jedním hromadným promptem z angličtiny. Prošel několika samostatnými fázemi, při kterých každá část hry dostala jiný kontext a jinou kontrolu:

1. **Základní překlad a ochrana herních tagů:** Všech 566 942 záznamů se deduplikovalo na 555 797 unikátních jednotek a přeložilo přes `openai/gpt-5.6-luna`. Všechny herní tagy (`~n~`, `~sl:~`, tlačítka, ikony, barvy a proměnné) byly před překladem uzamčeny do zástupných tokenů a po každé úpravě automaticky validovány, aby hra nikde nepadala ani neukazovala rozbitý kód.
2. **Korektura proti oficiální polštině Rockstaru (`EN + PL -> CZ`):** Z originálních herních archivů jsem vyextrahoval oficiální polskou lokalizaci (`polish_final.rpf`, `polish_minigame000.rpf`, `polish_story000.rpf`, shoda na 99,89 % klíčů). Polština řeší věci, které z angličtiny nepoznáš: mluvnický rod mluvčího i oslovovaného, tykání vs. vykání, jednotné vs. množné číslo, slovesa pohybu (jít vs. jet) a dvojznačné výrazy (například *under canopy* jako na padáku místo pod přístřeškem). Touto korekturou s uvažováním (`reasoning`) prošlo 100 % celé hry bez jediné výjimky.
3. **Kontext příběhu a postav:** Pro 481 příběhových a vedlejších misí vznikly nejdřív poznámky k ději a vztahům postav, se kterými model korigoval příběhové dialogy a cutscény. Samostatnou kontrolou prošly hlavní postavy (Jason, Lucia, Kenton, Cal, Brian Heder, Drequan, Vicki, Mattia, Nicole, Baelux, Raul, Boobie Ike), včetně SMSek a Kentonova pouličního slangu.
4. **Knihy, noviny, weby a Snapmatic:** Všech 1 038 delších textů nad 350 znaků (knižní pasáže, novinové články, parodické reklamy, weby a e-maily) prošlo samostatným redakčním průchodem zaměřeným na čtivost, český slovosled a satiru. Celý Snapmatic a video komentáře prošly úpravou pro přirozený internetový slang i bezpečné zabalení pod 1 MiB limit `snapmatic.zldbmt`.
5. **Čitelnost titulků a délka UI:** Časované titulky (`~sl:...~`) prošly kontrolou rychlosti čtení (znaky za sekundu), takže se přetažené repliky zkrátily tak, aby se daly stihnout číst i při řízení nebo přestřelce. Stejně tak se zkrátily příliš dlouhé UI popisky a názvy tlačítek.
6. **Sjednocení terminologie a čištění chyb:** Sjednotily se herní značky, lokace a mechaniky (`Vice City`, `Leonida`, `Mount Kalaga`, `Snapmatic`, `Peekhole`, `MyWays`, `Ammu-Nation`, schopnost `Focus` jako `Soustředění`, `Stash Bag` jako `taška na kořist`, hráčova akce `Defuse` u NPC jako `Uklidnit`, mimo akci podle kontextu) i cizojazyčné štítky (`Španělsky:`, `Kreolsky:` apod.). Závěrečné automatické audity odstranily zachycené polonismy, polské hashtagy a polské lokální adaptace jmen, cizí abecedy, nekomponovanou diakritiku (sjednoceno na Unicode NFC) i neviditelné řídicí znaky.

## Instalace

1. V záložce [Releases](https://github.com/Tnlrk/GTA-6-CZ/releases/latest) stáhni `GTA6_CZ_v0.04_instalator.zip` a rozbal ho kamkoli na disk.
2. Zavři hru a spusť `INSTALOVAT_CESTINU.bat` (pokud Windows zobrazí upozornění SmartScreen, klikni na Další informace a Přesto spustit).
3. Instalátor tě nechá vybrat složku se hrou (kde je `game_scarlett_master.exe`) a složku `mods` tvého portu (VODKA, LARP, VIctory nebo darner). Cesty si uloží do `install_config.json`, takže příště se už neptá.
4. Pokud ve složce `mods` chybí `vicerpf_mods.dll`, instalátor ho stáhne sám přes přibalený `vicerpf`.
5. Jazyk hry nech anglicky. Pokud používáš [VODKA Launcher](https://github.com/skuza-oss/vodka), otevři v něm záložku Mods, klikni na Refresh a zkontroluj, že je `vicerpf_mods.dll` zapnutý.

Při prvním spuštění si `vicerpf` jednorázově projde soubory hry (cca 2 až 4 minuty, okno nezavírej). Další aktualizace pak trvají okolo 10 sekund.

## Aktualizace a odinstalace

- Aktualizace: stačí spustit `AKTUALIZOVAT_Z_GITHUBU.bat`, sám si stáhne nejnovější balíček z [Releases](https://github.com/Tnlrk/GTA-6-CZ/releases/latest) a nainstaluje ho (funguje i bez nainstalovaného Gitu).
- Ruční aktualizace ze ZIPu: stáhni nový `GTA6_CZ_v*_instalator.zip` z Releases, rozbal ho přes původní složku (`install_config.json` zůstane) a spusť `INSTALOVAT_CESTINU.bat`.
- Odinstalace: spusť `ODINSTALOVAT_CESTINU.bat`.
- Změna složek: smaž `install_config.json`.

## Známá omezení

- Překlad funguje jen s porty, které podporují `vicerpf_mods.dll` (testováno na VODKA Launcheru; LARP, VIctory a darner přes výběr jejich složky `mods`).
- Některá speciální písma v grafice hry nemusí podporovat plnou českou diakritiku.

## Pro překladatele

V [Releases](https://github.com/Tnlrk/GTA-6-CZ/releases/latest) je přiložený i samostatný balík `GTA6_CZ_v0.04_zdrojove_texty.zip` pro další úpravy a korektury. Obsahuje:
- všech 2 344 editovatelných UTF-8 `.zldbmt.json` tabulek (včetně rozbalených `global.zldbmt.json` a `snapmatic.zldbmt.json`, které jsou v instalačním balíčku kvůli velikosti binární),
- jeden kompletní soubor `gta6_cz_v0.04.po` (566 942 klíčů, `msgid` angličtina, `msgstr` čeština) pro Poedit, Weblate nebo Crowdin.

Pokud chceš texty nebo jejich část použít ve vlastní češtině, klidně můžeš. Jen mi prosím dej vědět (třeba přes [Issues](https://github.com/Tnlrk/GTA-6-CZ/issues)) a uveď odkaz na tento projekt. Stejně tak pokud uděláš korektury a budeš je chtít vrátit zpět sem, pošli je přes Issues.

## Hlášení chyb

Jde o ranou testovací verzi `v0.04`, takže se chyby nebo překlepy ještě najdou. Pokud na něco narazíš, napiš to do [Issues](https://github.com/Tnlrk/GTA-6-CZ/issues) se screenshotem nebo citací věty.

## Použité nástroje a zdroje

- [VODKA](https://github.com/skuza-oss/vodka) (samostatný Windows D3D12 launcher, na kterém je čeština testovaná)
- [vicerpf](https://github.com/0x000NULL/vicerpf) (MIT) pro extrakci, ověřování, balení a instalaci RPF9 textových tabulek
- [vicerpf-modloader](https://github.com/0x000NULL/vicerpf-modloader) (`vicerpf_mods.dll`) pro načítání upravených archivů bez zásahu do souborů hry
- [D3ATHLY/gta6-text-en](https://github.com/D3ATHLY/gta6-text-en) jako výchozí extrakt anglických textů

## Právní upozornění

Jde o neoficiální fanouškovský překlad určený pro testovací účely. Veškeré ochranné známky, názvy a autorská práva ke hře Grand Theft Auto VI patří společnostem Rockstar Games a Take-Two Interactive. Projekt s těmito společnostmi nijak nesouvisí a nebyl jimi schválen.

Repozitář neobsahuje žádné původní soubory ani spustitelný kód hry a instalace originální soubory hry nemění. Použití překladu je na vlastní odpovědnost, jde o testovací build.
