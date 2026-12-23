# DBA Automation – DBAD26

En simulerad databasdriftmiljö för kursen Automation och skripting.
Alla data, loggar och konfigurationsvärden är fiktiva. Ingen databashanterare behövs.

## Startfiler
- `logs/demo.log`: demonstrationslogg för lärarens exempel.
- `logs/database.log`: loggfil för studentens praktiska arbete.
- `config/database.conf`: simulerad konfiguration.
- `data/`: fiktiva CSV-filer för backupövningar.

## Körinstruktioner
Komplettera denna del med instruktioner för dina egna skript och playbooks under kursen.

### Automatiserad logganalys

Skriptet `scripts/analyze-log.sh` analyserar databasens loggfil och visar endast rader med loggnivå Error med hjälp av regex.

#### Kor skriptet

```bash
bash scripts/analyze-log.sh
```

#### Resultatet

- Indata: logs/database.log
- Utdata: reports/errors.txt
- Skriptet skapar automatiskt en rapportkatalog vid behov.
- Vid varje körning skrivs rapporten över för att undvika dubbletter.

för att se rapporten kör följande på Bash:

cat reports/errors.txt

för att kontrollera antalet fel, kör:

wc -l reports/errors.txt

Det förväntade resultatet är `5 felmeddelanden`.

#### Fördjupning - VG-förberedelse

Jag har vidareutvecklat skriptet med variabler, argument, automatiskt räkning av felmeddelanden och hanteringen av fel när loggfil saknas. 

Utan argument analyserar database.log som standard:

bash scripts/analyze-log.sh

En alternativ loggfil kan anges som argument:

bash scripts/analyze-log.sh logs/demo.loh

Antalet felmeddelande skrivs automatiskt när skriptet körs. om en loggfil saknas visas ett felmeddelande och skriptet avslutas med exit-status 1. 

ännu en gång sparas rapporten i `reports/errors.txt` och skrivs över
vid varje genomförd analys.

Publicera aldrig autentiseringsuppgifter, känslig information eller verkliga personuppgifter.

