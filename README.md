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

Jag har vidareutvecklat skriptet för att göra det mer flexibelt, tillförlitlig och bättre på att hantera fel. Utöver variabler, argument och standardvärden kontrollerar skriptet nu även om loggfilen finns och om användarna har läsbehörighet till den.
Jag har använt mktemp för att skapa en temporär tillfällig rapportfil där resultatet från logganalysen sparas. Den befintliga rapporten ersätts först när analysen och räkningen av felmeddelanden har lyckats. På så sätt undviker jag att tidigare analysresultat går förlorade om ett tekniskt fel uppstår. 

Skriptet kontrollerar även olika statuskoder från grep. Om inga felmeddelanden hittas skapas en tom rapport och skriptet avslutas med exit-status 0. Om ett tekniskt fel uppstår tas den temporära filen bort, ett felmeddelande visas och skriptet avslutas med exit-status 1. 

Testning

Jag har gjort nio olika tester för att kontrollera att skriptet fungerar som förväntat. Jag hag bland annat testat standardkörning, alternativa loggfiler, upprepade körningar, loggfiler utan felmeddelanden samt saknade loggfiler och loggfiler utan läsbehörigheter. 

jag har även simulerat tekniska fel i kommandona grep och mv genom att tillfälligt ändra PATH. Detta gjorde det möjligt att testa felhanteringen utan att ändra systemets ordinarie kommandon.

Med hjälp av sha256sum har jag kontrollerat att den tidigare rapportens innehåll förblir oförändrat om körning misslyckats och att upprepade analyser av samma loggfil inte skapar dubletter. 

Begränsningar

Rapportfilen skrivs över vid varje lyckad analys, även om innehållet är detsamma. Även om samtliga planerade tester lyckades, betyder det inte att alla möjliga tekniska fel har testats.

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
