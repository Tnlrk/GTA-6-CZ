# GTA 6 CZ

Neoficiální komunitní AI čeština pro Grand Theft Auto VI (Xbox Series build 1.0.2.1). Jde o raný testovací build.

## Aktuální verze: v0.03

Přeloženo je 100 % hry (558 688 změněných klíčů v 2 338 souborech z celkových 566 942 záznamů napříč 2 344 tabulkami v `data.rpf`, `shared_minigame000.rpf` a `story000.rpf`; zbylé položky zůstávají shodné s angličtinou, například vlastní jména nebo názvy skladeb). Zahrnuje UI, menu, předměty, knihy, SMSky, Snapmatic, minihry a všechny příběhové i ambientní dialogy.

Základní překlad běžel z angličtiny přes `openai/gpt-5.6-luna`. Přes 329 tisíc záznamů (kompletní UI, předměty, knihy, SMSky, celý Snapmatic, minihry, všechny hlavní mise, vedlejší cutscény, repliky hlavních postav i náhodná setkání v otevřeném světě) prošlo hloubkovou korekturou s uvažováním (`reasoning: medium`) oproti oficiální polštině přímo z herních archivů (`EN + PL -> CZ`) a u příběhových misí navíc s kontextovými poznámkami k ději. Ve verzi `v0.03` přibyly kompletní korektury zbývajících hlavních postav (Jason, Lucia, Kenton, Cal, Brian Heder, Drequan, Vicki, Mattia, Nicole, Baelux, Raul, Boobie Ike), celého Snapmaticu a všech náhodných setkání, vyčištění neviditelných řídicích znaků Unicode a finální odstranění polonismů i polských hashtagů.

Kontrola oproti oficiální polštině (566 942 záznamů):
- shoda mluvnického rodu: 99,4 %
- shoda tykání a vykání: 99,8 %
- chyby v herních tazích (`~n~`, `~sl:~` apod.): 0
- polská písmena a neviditelné řídicí znaky v textu: 0

## Instalace

1. V záložce [Releases](https://github.com/Tnlrk/GTA-6-CZ/releases/latest) stáhni `GTA6_CZ_v0.03_instalator.zip` a rozbal ho kamkoli na disk.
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

V [Releases](https://github.com/Tnlrk/GTA-6-CZ/releases/latest) je přiložený i samostatný balík `GTA6_CZ_v0.03_zdrojove_texty.zip` pro další úpravy a korektury. Obsahuje:
- všech 2 344 editovatelných UTF-8 `.zldbmt.json` tabulek (včetně rozbalených `global.zldbmt.json` a `snapmatic.zldbmt.json`, které jsou v instalačním balíčku kvůli velikosti binární),
- jeden kompletní soubor `gta6_cz_v0.03.po` (566 942 klíčů, `msgid` angličtina, `msgstr` čeština) pro Poedit, Weblate nebo Crowdin.

Pokud chceš texty nebo jejich část použít ve vlastní češtině, klidně můžeš. Jen mi prosím dej vědět (třeba přes [Issues](https://github.com/Tnlrk/GTA-6-CZ/issues)) a uveď odkaz na tento projekt. Stejně tak pokud uděláš korektury a budeš je chtít vrátit zpět sem, pošli je přes Issues.

## Hlášení chyb

Jde o ranou testovací verzi `v0.03`, takže se chyby nebo překlepy ještě najdou. Pokud na něco narazíš, napiš to do [Issues](https://github.com/Tnlrk/GTA-6-CZ/issues) se screenshotem nebo citací věty.

## Použité nástroje a zdroje

- [VODKA](https://github.com/skuza-oss/vodka) (samostatný Windows D3D12 launcher, na kterém je čeština testovaná)
- [vicerpf](https://github.com/0x000NULL/vicerpf) (MIT) pro extrakci, ověřování, balení a instalaci RPF9 textových tabulek
- [vicerpf-modloader](https://github.com/0x000NULL/vicerpf-modloader) (`vicerpf_mods.dll`) pro načítání upravených archivů bez zásahu do souborů hry
- [D3ATHLY/gta6-text-en](https://github.com/D3ATHLY/gta6-text-en) jako výchozí extrakt anglických textů

## Právní upozornění

Jde o neoficiální fanouškovský překlad určený pro testovací účely. Veškeré ochranné známky, názvy a autorská práva ke hře Grand Theft Auto VI patří společnostem Rockstar Games a Take-Two Interactive. Projekt s těmito společnostmi nijak nesouvisí a nebyl jimi schválen.

Repozitář neobsahuje žádné původní soubory ani spustitelný kód hry a instalace originální soubory hry nemění. Použití překladu je na vlastní odpovědnost, jde o testovací build.
