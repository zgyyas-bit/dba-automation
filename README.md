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

bash scripts/analyze-log.sh logs/demo.log

Antalet felmeddelande skrivs automatiskt när skriptet körs. om en loggfil saknas visas ett felmeddelande och skriptet avslutas med exit-status 1. 

ännu en gång sparas rapporten i `reports/errors.txt` och skrivs över
vid varje genomförd analys.

Publicera aldrig autentiseringsuppgifter, känslig information eller verkliga personuppgifter.

#### Automatiserad konfigurationshantering (L2)

Ändringen av backupinställningen i config/database.conf automatiseras av skriptet scripts/configure.sh med hjälp av Bash och sed.

Skriptet ska köras från projektroten:

bash scripts/configure.sh

körning med egna argument:

bash scripts/configure.sh config/database.conf false

I det första argumentet anges konfigurationsfilens sökväg och i det andra anges det önskade värdet. Standardvärdena är config/database.conf och true. 

Skriptet skapar backupkatalog om den redan inte finns. Den säkerhetskopierar konfigurationsfilen innan ändringen, samt ändrar inställningen backup_enabled till true med hjälp av sed. 
Övriga konfigurationsinställningar bevaras medan uppdaterade inställningar visas med grep.

#### Testning

Skriptet har testats genom att köras flera gånger. Inställningen förblir true och övriga inställningar påverkas inte. 

En begränsning i denna lösning är dock att säkerhetskopian skrivs över vid varje körning. En förbättring skulle vara att kontrollera om ändringar redan har genomförts innan filen modifieras. 

#### VG Fördjupning 

Skriptet har vidareutvecklats i VG uppgiften med ytterligare funktioner såsom flexibla argument och standardvärden. Validering av tillåtna värden (true och false) är en annan funktion. Skriptet kontrollerar även filens existens och dess läs- och skrivbehörigheter. Den kontrollerar även om en fil saknas eller har duplicerade inställningar. Skriptet hanterar även fel genom felmeddelanden och statuskoder. Säkerhetskopiering sker vid konfigurationsändringar. Skriptet är idempotens, alltså att ingen fil ändring sker om det önskade värdet redan är inställt.

Samtliga funktioner testades och verifierades. Idempotensen testades genom att jämföra konfigurationsfilens och säkerhetskopians ändringtider före och efter en upprepad körning. Båda ändringstiderna förblev oförändrade. 

#### Begränsingar

Säkerhetskopian sparas i backups/database-before-backup.conf. Den skrivs endast över vid en faktsik konfigurationsändring. en förbättring skulle vara att använda unika filnamn med tidsstämplar för att bevara flera tidigare versioner. 
