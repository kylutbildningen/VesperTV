import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:intl/intl.dart' show DateFormat;

/// Swedish dates as people write them: "16 dec", not CLDR's "16 dec.".
/// Flutter's own date data is loaded first, or it would replace these later.
Future<void> applySwedishDates() async {
  await GlobalMaterialLocalizations.delegate.load(const Locale('sv'));
  final s = DateFormat('d', 'sv').dateSymbols;
  const months = [
    'jan', 'feb', 'mars', 'apr', 'maj', 'juni', //
    'juli', 'aug', 'sep', 'okt', 'nov', 'dec'
  ];
  s.SHORTMONTHS = months;
  s.STANDALONESHORTMONTHS = months;
}

/// Swedish UI strings, keyed by the English text in the code (see l10n.dart).
///
/// Informal "du". Machine-authored from one glossary, sample-checked.
/// The `{s}` English plural ending is left out: Swedish texts are worded
/// without it. The built-in voice commands stay English in the examples,
/// because VesperCommands does not read Swedish.
const Map<String, String> kSv = {
  'Channel link': 'Kanallänk',
  'Copy link': 'Kopiera länk',
  'Link copied': 'Länken kopierades',
  'Channel not found for this link': 'Kanalen hittades inte för den här länken',
  'Opening this link on an Android device with VesperTV plays this channel. Use it in a remote or automation app.':
      'Om du öppnar den här länken på en Android-enhet med VesperTV spelas kanalen. Använd den i en fjärrkontroll- eller automationsapp.',
  'New episodes': 'Nya avsnitt',
  'Notify me': 'Meddela mig',
  'NEW': 'NY',
  'Airs today': 'Sänds i dag',
  'Airs tomorrow': 'Sänds i morgon',
  'Airs in {count} days': 'Sänds om {count} dagar',
  '{code} is available': '{code} finns',
  '{count} new episodes - {code} is available':
      '{count} nya avsnitt: {code} finns',
  'You\'ll be told when a new episode is out':
      'Du får veta när ett nytt avsnitt kommer',
  'New episode alerts off for this show':
      'Aviseringar om nya avsnitt är av för den här serien',
  'This show\'s Media Hub source was removed.':
      'Den här seriens Media Hub-källa har tagits bort.',
  'Discord': 'Discord',
  'Direct support through Discord': 'Direkt support via Discord',
  'Questions, help with setup, feature ideas and release news: join the VesperTV community on Discord.':
      'Frågor, hjälp med installationen, idéer och nyheter om nya versioner: gå med i VesperTV-communityt på Discord.',
  'VesperTV is free, with no ads. See how you can help keep it running.':
      'VesperTV är gratis och utan reklam. Se hur du kan hjälpa till att hålla det igång.',
  'Show a test popup': 'Visa en testruta',
  'A sample goal alert for 8 seconds.': 'Ett exempel på målnotis i 8 sekunder.',
  'Guide': 'Tablå',
  'Live TV guide layout, full-screen video, compact rows':
      'Layout för live-tv-tablån, helskärmsvideo, kompakta rader',
  '{n} titles': '{n} titlar',
  'No game at this time': 'Ingen match just nu',
  'Wide cards': 'Breda kort',
  'Movies and TV Shows rows show bigger 16:9 cards with the backdrop. A title without one shows its poster until the provider sends it.':
      'Rader med filmer och serier visar större 16:9-kort med bakgrundsbilden. En titel utan bakgrundsbild visar sin affisch tills leverantören skickar den.',
  'Open groups as expanded catalog': 'Öppna grupper som utökad katalog',
  'Movies and TV Shows groups open the full poster grid instead of the rows.':
      'Grupper med filmer och serier öppnas som hela affischrutnätet i stället för rader.',
  'Compact guide': 'Kompakt tablå',
  'Shorter Timeline rows so more channels fit in the same space.':
      'Lägre rader i tidslinjen så att fler kanaler får plats.',
  'Preview on highlight': 'Förhandsvisa vid markering',
  'The channel you stop on plays in the preview and in Home\'s mini player, without pressing OK. OK again opens it full screen.':
      'Kanalen du stannar på spelas i förhandsvisningen och i minispelaren på Hem, utan att du trycker på OK. OK igen öppnar den i helskärm.',
  'Transparent popups': 'Genomskinliga notiser',
  'Reminders and goal alerts lose their background and outline, keeping only the logo and text.':
      'Påminnelser och målnotiser förlorar bakgrund och ram och behåller bara logotypen och texten.',
  'Use with playlist': 'Använd med spellista',
  'Save EPG URL': 'Spara EPG-länk',
  'Custom EPG URL saved.': 'Egen EPG-länk sparad.',
  'Custom EPG URL cleared.': 'Egen EPG-länk borttagen.',
  'Pick a playlist, then paste a third-party XMLTV link. Leave it blank to use the guide of that playlist. A channel is only filled in when the ids in the feed match the playlist.':
      'Välj en spellista och klistra sedan in en XMLTV-länk från tredje part. Lämna tomt för att använda spellistans egen tablå. En kanal fylls bara i när id:n i flödet matchar spellistan.',
  'Prefer higher-quality channels among game matches':
      'Föredra kanaler med högre kvalitet bland matchträffar',
  'On by default. Your saved channel choices still come first. Turn this off to keep the usual match order. Saved for this viewer.':
      'På som standard. Dina sparade kanalval gäller fortfarande först. Stäng av för att behålla den vanliga matchordningen. Sparas för den här profilen.',
  'Lock touch controls': 'Lås pekkontroller',
  'Unlock touch controls': 'Lås upp pekkontroller',
  'Touch controls locked': 'Pekkontroller låsta',
  'Add {imdb_id} or {tmdb_id} where the title goes.':
      'Lägg till {imdb_id} eller {tmdb_id} där titeln ska stå.',
  'Custom posters': 'Egna affischer',
  'Custom posters off: Media Hub shows the sources\' posters.':
      'Egna affischer av: Media Hub visar källornas affischer.',
  'Example: {url}': 'Exempel: {url}',
  'Media Hub posters from a poster service':
      'Media Hub-affischer från en affischtjänst',
  'Poster address': 'Affischadress',
  'Saved. Media Hub posters now come from this address.':
      'Sparat. Media Hub-affischerna kommer nu från den här adressen.',
  'Show Media Hub posters from a poster service of your choice, for example one that adds ratings. Paste its poster address with {imdb_id} (or {tmdb_id}) where the title goes; include your own key if the service needs one.':
      'Visa Media Hub-affischer från en affischtjänst som du väljer, till exempel en som lägger till betyg. Klistra in tjänstens affischadress med {imdb_id} (eller {tmdb_id}) där titeln ska stå. Ta med din egen nyckel om tjänsten kräver en.',
  'Turn off': 'Stäng av',
  'When a title has no matching ID, its normal poster is shown. Leave empty to turn it off.':
      'När en titel saknar matchande id visas dess vanliga affisch. Lämna tomt för att stänga av.',
  'Add your TMDB key for collections and cast credits':
      'Lägg till din TMDB-nyckel för samlingar och rollista',
  'Airs {date}': 'Sänds {date}',
  'All sources': 'Alla källor',
  'Any source': 'Valfri källa',
  'Auto-play preferred stream': 'Spela automatiskt föredragen ström',
  'Cast and credits': 'Rollista och medverkande',
  'Collection': 'Samling',
  'Continue series': 'Fortsätt serien',
  'Could not load credits.': 'Det gick inte att ladda medverkande.',
  'Could not load this title. Try again.':
      'Det gick inte att ladda den här titeln. Försök igen.',
  'Customize': 'Anpassa',
  'Customize Media Hub': 'Anpassa Media Hub',
  'Customize rows': 'Anpassa rader',
  'Explore more': 'Utforska mer',
  'Explore this genre': 'Utforska den här genren',
  'Hide a row without disabling its playback source.':
      'Dölj en rad utan att stänga av dess uppspelningskälla.',
  'Hide row': 'Dölj rad',
  'If no stream matches, choose one manually. Format and language information comes from your sources.':
      'Om ingen ström matchar väljer du en manuellt. Information om format och språk kommer från dina källor.',
  'Leave empty to reset': 'Lämna tomt för att återställa',
  'Loading': 'Laddar',
  'Loading recommendations…': 'Laddar rekommendationer…',
  'Looking for streams…': 'Söker efter strömmar…',
  'Maximum quality': 'Högsta kvalitet',
  'Any language': 'Valfritt språk',
  'Any quality': 'Valfri kvalitet',
  'Media Hub audio language': 'Ljudspråk i Media Hub',
  'More like this': 'Fler som den här',
  'No compatible source for this title. Add a playback source in Media Hub settings.':
      'Ingen kompatibel källa för den här titeln. Lägg till en uppspelningskälla i Media Hub-inställningarna.',
  'No credits found.': 'Inga medverkande hittades.',
  'No results': 'Inga resultat',
  'No streams': 'Inga strömmar',
  'Pin row': 'Fäst rad',
  'Playback preferences': 'Uppspelningsinställningar',
  'Prefer SDR': 'Föredra SDR',
  'Preferred source': 'Föredragen källa',
  'Rename row': 'Byt namn på rad',
  'Results': 'Resultat',
  'Retry recommendations': 'Försök hämta rekommendationer igen',
  'Search sources': 'Sök bland källor',
  'Show row': 'Visa rad',
  'Sources': 'Källor',
  'Servers': 'Servrar',
  'Sources · searching…': 'Källor · söker…',
  'Unavailable': 'Otillgänglig',
  'subtitles': 'undertext',
  'Key stats': 'Nyckeltal',
  'Latest goal': 'Senaste mål',
  'Last play': 'Senaste spelet',
  'Game situation': 'Matchläge',
  'OK: watch here  ·  Hold: pick the channel':
      'OK: titta här  ·  Håll in: välj kanal',
  'Click: watch here  ·  Hold: pick the channel':
      'Klicka: titta här  ·  Håll in: välj kanal',
  'Open full Live TV': 'Öppna hela Live-tv',
  'Launch with profiles selector': 'Starta med profilval',
  'Also behind "Who is watching?"': 'Finns även under "Vem tittar?"',
  'Shows while your profile is highlighted. Needs Launch with profiles selector (Settings > Profiles & startup).':
      'Visas när din profil är markerad. Kräver Starta med profilval (Inställningar > Profiler och start).',
  'Choose a profile after the splash, before the app opens. Applies from the next start.':
      'Välj profil efter startskärmen, innan appen öppnas. Gäller från nästa start.',
  'Lock': 'Lås',
  'Lock with PIN': 'Lås med kod',
  'Opening this profile asks for the parental PIN. After VesperTV starts or was left for a while, it shows "Who is watching?" instead.':
      'Att öppna den här profilen kräver föräldrakoden. Efter att VesperTV har startat eller lämnats ett tag visas i stället "Vem tittar?".',
  'Lock profiles again': 'Lås profiler igen',
  'For profiles with Lock with PIN on: how long VesperTV can be left before it shows "Who is watching?" again.':
      'För profiler med Lås med kod på: hur länge VesperTV kan lämnas innan "Vem tittar?" visas igen.',
  'Every time VesperTV is left': 'Varje gång VesperTV lämnas',
  'After 1 minute': 'Efter 1 minut',
  'After {n} minutes': 'Efter {n} minuter',
  'After 1 hour': 'Efter 1 timme',
  'Who is watching?': 'Vem tittar?',
  'Choose your profile to get started.': 'Välj din profil för att komma igång.',
  'Welcome, {name}': 'Välkommen, {name}',
  'Could not switch profile. Please try again.':
      'Det gick inte att byta profil. Försök igen.',
  'Sports Mode': 'Sportläge',
  'Make Sports Trak your home, with your top five leagues at the side.':
      'Gör Sports Trak till ditt hem, med dina fem främsta ligor i sidan.',
  'Could not change Sports Mode. Try again.':
      'Det gick inte att ändra Sportläge. Försök igen.',
  'Enabled': 'Aktiverad',
  'Media server': 'Mediaserver',
  'Tracker lists': 'Spårningslistor',
  'Catalogs only': 'Bara kataloger',
  'Streams only': 'Bara strömmar',
  'Catalogs + streams': 'Kataloger + strömmar',
  'Provides video playback': 'Tillhandahåller videouppspelning',
  'Refresh Media Hub after changing Other.':
      'Uppdatera Media Hub efter att du ändrat Övrigt.',
  'Playback sources': 'Uppspelningskällor',
  'These sources provide the video when you press Play.':
      'De här källorna tillhandahåller videon när du trycker på Spela.',
  'No playback sources yet.': 'Inga uppspelningskällor än.',
  'Catalogs & lists': 'Kataloger och listor',
  'Discover titles here; playback comes from your sources above.':
      'Upptäck titlar här. Uppspelningen kommer från dina källor ovan.',
  'Popular · New · Featured': 'Populärt · Nytt · Utvalt',
  'Catalogs for stream-only sources':
      'Kataloger för källor som bara har strömmar',
  'Hold OK on Enabled to remove a source.':
      'Håll in OK på Aktiverad för att ta bort en källa.',
  'Show under Other keeps a source behind the Other genre filter in Movies and TV Shows.':
      'Visa under Övrigt behåller en källa bakom genrefiltret Övrigt i filmer och serier.',
  'Remove from history': 'Ta bort från historiken',
  'Automatically play the largest file': 'Spela automatiskt den största filen',
  'Use the largest known file size when starting a title. Resume keeps your selected stream.':
      'Använd den största kända filstorleken när en titel startas. Fortsätt behåller din valda ström.',
  'IPTV copies in Sources': 'IPTV-kopior i Källor',
  'Faster downloads for big files': 'Snabbare nedladdning av stora filer',
  'Big movie files (4K remuxes) download over up to 3 connections at once when one connection is slower than the movie needs, so a slow server doesn\'t freeze the picture.':
      'Stora filmfiler (4K-remuxar) laddas ned över upp till 3 anslutningar samtidigt när en anslutning är långsammare än filmen kräver, så att en långsam server inte fryser bilden.',
  'When you start a Media Hub movie or episode, its Sources list also offers the same title from your IPTV playlists (matched by name and year, or TMDB id). Off by default.':
      'När du startar en film eller ett avsnitt i Media Hub erbjuder listan Källor även samma titel från dina IPTV-spellistor (matchad på namn och år, eller TMDB-id). Av som standard.',
  'Prefer highest quality': 'Föredra högsta kvalitet',
  'Remind me for every game: {team}': 'Påminn mig om varje match: {team}',
  'Stop team reminders: {team}': 'Sluta påminna om laget: {team}',
  'Remind me': 'Påminn mig',
  'Cancel reminder': 'Avbryt påminnelse',
  '15 minutes before and at game time (while VesperTV is open)':
      '15 minuter före och vid matchstart (medan VesperTV är öppet)',
  'Reminder set': 'Påminnelse inställd',
  'Reminder cancelled': 'Påminnelse avbruten',
  'Could not save reminder.': 'Det gick inte att spara påminnelsen.',
  'This game has already started.': 'Matchen har redan startat.',
  'Your team: {home} vs {away}': 'Ditt lag: {home} mot {away}',
  'Starts in 15 minutes': 'Startar om 15 minuter',
  'Is about to start': 'Startar snart',
  'Display': 'Skärm',
  'Match the TV to the video\'s frame rate and resolution':
      'Anpassa tv:n till videons bildfrekvens och upplösning',
  'Match frame rate': 'Anpassa bildfrekvens',
  'Switches the TV to the video\'s frame rate a few seconds after it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. The screen goes black for a second or two while the TV switches; channels with the same rate don\'t switch again. Leaving the app gives the TV its own setting back.':
      'Växlar tv:n till videons bildfrekvens några sekunder efter start (50 Hz för brittiska och europeiska kanaler, 24 Hz för film) för jämn rörelse. Skärmen blir svart en sekund eller två medan tv:n växlar. Kanaler med samma frekvens växlar inte igen. När du lämnar appen får tv:n tillbaka sin egen inställning.',
  'Only switch between 50 and 60 Hz': 'Växla bara mellan 50 och 60 Hz',
  'Films at 24 frames per second keep the current rate, so fewer switches.':
      'Film med 24 bilder per sekund behåller nuvarande frekvens, så det blir färre växlingar.',
  'Match resolution': 'Anpassa upplösning',
  'Switches the TV to the video\'s resolution (1080p, 4K…) so the TV does the upscaling. Off: this device scales every video to its current resolution.':
      'Växlar tv:n till videons upplösning (1080p, 4K…) så att tv:n gör uppskalningen. Av: den här enheten skalar varje video till sin nuvarande upplösning.',
  'Stream HDR': 'Strömma HDR',
  'No (SDR)': 'Nej (SDR)',
  'Home': 'Hem',
  'Today\'s games': 'Dagens matcher',
  'Recent channels': 'Senaste kanaler',
  'Recent recordings': 'Senaste inspelningar',
  'Your latest recordings in a row on Home. OK plays one, hold OK to play or delete it. Just for this profile.':
      'Dina senaste inspelningar i en rad på Hem. OK spelar upp en, håll in OK för att spela eller ta bort den. Bara för den här profilen.',
  'Favourite channels': 'Favoritkanaler',
  'New movies': 'Nya filmer',
  'New TV shows': 'Nya serier',
  'Series': 'Serier',
  'Series{tab}': 'Serier{tab}',
  'Open by default': 'Öppna som standard',
  'Move': 'Flytta',
  'Move to More': 'Flytta till Mer',
  'Move to tabs': 'Flytta till flikar',
  'Open by default…': 'Öppna som standard…',
  'Reset tab order': 'Återställ flikordning',
  'Tab order': 'Flikordning',
  'Tab order (left column)': 'Flikordning (vänster kolumn)',
  'On Demand': 'På begäran',
  'On Demand opens on': 'På begäran öppnas på',
  'Movie': 'Film',
  'Move row up': 'Flytta raden upp',
  'Move row down': 'Flytta raden ned',
  'Hide this row': 'Dölj den här raden',
  'Edit Home rows…': 'Redigera Hem-rader…',
  'Home rows': 'Hem-rader',
  'Nothing here yet. Watch a channel, a movie or a show and it shows up on Home.':
      'Inget här än. Titta på en kanal, en film eller en serie så dyker den upp på Hem.',
  'Native video surface (beta)': 'Inbyggd videoyta (beta)',
  'Plays the picture the way native TV apps do, for HDR that looks washed out or green flashes under the guide (Fire TV Cube, NVIDIA Shield). Restart the app after changing it. If the picture is missing, in the wrong place or menus look wrong, turn it off and send us a log.':
      'Spelar upp bilden som inbyggda tv-appar gör, för HDR som ser urblekt ut eller gröna blixtar under tablån (Fire TV Cube, NVIDIA Shield). Starta om appen efter ändringen. Om bilden saknas, hamnar fel eller menyerna ser konstiga ut: stäng av och skicka en logg till oss.',
  'Close the app completely and open it again to apply this change.':
      'Stäng appen helt och öppna den igen för att använda ändringen.',
  'Green flicker fix (test)': 'Fix för grön flimmer (test)',
  'For green flashes on the picture while the guide or a menu is over it (NVIDIA Shield). Unlike Compatibility video it keeps HDR. Applies from the next channel. If the guide or menus disappear behind the video, turn it off.':
      'För gröna blixtar i bilden när tablån eller en meny ligger över den (NVIDIA Shield). Till skillnad från Kompatibilitetsvideo behåller den HDR. Gäller från nästa kanal. Om tablån eller menyerna försvinner bakom videon, stäng av den.',
  'Automatic: on for this device.': 'Automatiskt: på för den här enheten.',
  '1 hour': '1 timme',
  '{h} hours': '{h} timmar',
  'Sort groups': 'Sortera grupper',
  'Provider order': 'Leverantörens ordning',
  'Name A–Z': 'Namn A-Ö',
  'Name Z–A': 'Namn Ö-A',
  'Starting...': 'Startar...',
  'Content updated': 'Innehållet uppdaterat',
  'Startup failed:\n{bootstrapError}':
      'Starten misslyckades:\n{bootstrapError}',
  'Retry': 'Försök igen',
  'Your catalog has never been fully synced.':
      'Din katalog har aldrig synkats helt.',
  'Your catalog was last fully synced earlier today.':
      'Din katalog synkades senast helt tidigare i dag.',
  'Your catalog was last fully synced {days} day{s} ago.':
      'Din katalog synkades senast helt för {days} dygn sedan.',
  'Update content now?': 'Uppdatera innehållet nu?',
  'This can take a few minutes on a large catalog. Skipping opens the app with what\'s already cached.':
      'Det kan ta några minuter med en stor katalog. Om du hoppar över öppnas appen med det som redan finns i cachen.',
  'Skip for now': 'Hoppa över just nu',
  'Update': 'Uppdatera',
  'Loading movies & TV shows...': 'Laddar filmer och serier...',
  'Connecting to server...': 'Ansluter till servern...',
  'Updating Content': 'Uppdaterar innehåll',
  '{done} / {total} categories': '{done} / {total} kategorier',
  'This happens every few days to keep your catalog current — everyday launches open straight in.':
      'Det här sker med några dagars mellanrum för att hålla katalogen aktuell. Vanliga starter öppnar direkt.',
  'Re-checks every visible category for new content. This can take a few minutes on a large catalog.':
      'Kontrollerar alla synliga kategorier efter nytt innehåll igen. Det kan ta några minuter med en stor katalog.',
  'Cancel': 'Avbryt',
  'Multiview': 'Multivy',
  'Layout': 'Layout',
  '2 channels': '2 kanaler',
  '4 channels': '4 kanaler',
  '= audio — click a channel to switch':
      '= ljud: klicka på en kanal för att byta',
  'Reload': 'Ladda om',
  'Change channel': 'Byt kanal',
  'Remove': 'Ta bort',
  'Search channels...': 'Sök kanaler...',
  'Before you start': 'Innan du börjar',
  'Every screen in Multiview is its own connection to your provider. Your playlist must allow at least as many connections as screens you open (see Max connections in Playlist Manager).\n\nIf two screens share an account that allows only one connection, they keep kicking each other off and will freeze or buffer. Tip: use channels from different playlists, one per account.\n\nA screen that freezes restarts on its own. If it doesn\'t, press OK on it and choose Reload.':
      'Varje ruta i Multivy är en egen anslutning till din leverantör. Din spellista måste tillåta minst lika många anslutningar som antalet rutor du öppnar (se Max antal anslutningar i Spellistehanteraren).\n\nOm två rutor delar ett konto som bara tillåter en anslutning kastar de ut varandra hela tiden och bilden fryser eller buffrar. Tips: använd kanaler från olika spellistor, en per konto.\n\nEn ruta som fryser startar om av sig själv. Om den inte gör det trycker du på OK på den och väljer Ladda om.',
  'Don\'t show this again': 'Visa inte detta igen',
  'OK': 'OK',
  'Couldn\'t start that channel': 'Det gick inte att starta kanalen',
  'This box can\'t decode this many full-HD screens at once. Close a screen, or pick an HD or SD version of a channel.':
      'Den här boxen kan inte avkoda så många full-HD-rutor samtidigt. Stäng en ruta eller välj en HD- eller SD-version av en kanal.',
  'For 3 or 4 screens, 720p channels play smoothest.':
      'För 3 eller 4 rutor spelar 720p-kanaler jämnast.',
  'Screen {n} now plays a 720p copy: {name}':
      'Ruta {n} spelar nu en 720p-kopia: {name}',
  'Multiview frame saver': 'Spara bildrutor i Multivy',
  'Silent Multiview screens skip every other frame (a 50 fps channel plays at 25), so the box can decode more screens at once. The screen with the sound always plays every frame. Auto: only when the box can\'t keep up.':
      'Tysta Multivy-rutor hoppar över varannan bild (en kanal med 50 bilder/s spelas i 25) så att boxen klarar fler rutor samtidigt. Rutan med ljud spelar alltid alla bilder. Auto: bara när boxen inte hänger med.',
  'Always': 'Alltid',
  'Auto (on)': 'Auto (på)',
  'Frame saver': 'Bildsparläge',
  'Frame saver on: silent screens skip every other frame so this box can keep up.':
      'Bildsparläge på: tysta rutor hoppar över varannan bild så att boxen hänger med.',
  'Full screen': 'Helskärm',
  'Windowed': 'Fönster',
  '4 screens': '4 rutor',
  '1 + 3 screens': '1 + 3 rutor',
  'Move to the big screen': 'Flytta till stora rutan',
  'Swap mode': 'Bytesläge',
  'SWAP': 'BYTE',
  'Arrows swap · OK or Back to finish':
      'Piltangenter byter · OK eller Bakåt för att avsluta',
  '2 screens': '2 rutor',
  '= audio — Select to switch, hold Select for options':
      '= ljud: OK för att byta, håll in OK för alternativ',
  'Pick a channel': 'Välj en kanal',
  'No channels found': 'Inga kanaler hittades',
  'Open in Multiview': 'Öppna i Multivy',
  'Recall — recently watched': 'Tillbaka: nyligen sedda',
  'No other live channels watched yet this session.':
      'Inga andra live-kanaler har setts under den här sessionen.',
  'Recall — go back to a recent channel': 'Tillbaka till en nyligen sedd kanal',
  'Remove from favorites': 'Ta bort från favoriter',
  'Add to favorites': 'Lägg till i favoriter',
  'Reload channel': 'Ladda om kanalen',
  'Previous episode': 'Föregående avsnitt',
  'Next episode': 'Nästa avsnitt',
  'Ending now': 'Slutar nu',
  '{minutes} min left': '{minutes} min kvar',
  'Back': 'Bakåt',
  'Fit to screen': 'Anpassa till skärmen',
  'Fill screen': 'Fyll skärmen',
  'Closed captions (CC) — if the channel broadcasts them':
      'Dold textning (CC), om kanalen sänder den',
  'Up Next': 'Nästa',
  'Playing in {countdown}s': 'Spelas om {countdown} s',
  'Playing now...': 'Spelas nu...',
  'Play now': 'Spela nu',
  'Dismiss': 'Stäng',
  'Select a channel to start watching': 'Välj en kanal för att börja titta',
  'Switch to {p}: {name}': 'Byt till {p}: {name}',
  'Switch to {playlistName}: {name}': 'Byt till {playlistName}: {name}',
  'Technical details': 'Tekniska detaljer',
  'This is a Dolby Vision video, and this device can\'t play this kind of Dolby Vision. Pick a version without DV (HDR10 or SDR) if your source has one.':
      'Det här är en Dolby Vision-video och den här enheten kan inte spela den här sortens Dolby Vision. Välj en version utan DV (HDR10 eller SDR) om din källa har en.',
  'This channel is protected (DRM) and couldn\'t be unlocked. The keys in your playlist may be out of date, or this device can\'t play this kind of protection.':
      'Den här kanalen är skyddad (DRM) och kunde inte låsas upp. Nycklarna i din spellista kan vara föråldrade, eller så kan den här enheten inte spela den här sortens skydd.',
  'The server sent an empty answer instead of the video. This channel may only play in its own country.':
      'Servern skickade ett tomt svar i stället för videon. Den här kanalen kanske bara spelas i sitt eget land.',
  'This stream kept dropping and restarting, so playback was stopped. Try the channel again in a moment, or pick another one.':
      'Strömmen föll bort och startade om hela tiden, så uppspelningen stoppades. Försök med kanalen igen om en stund eller välj en annan.',
  'This device\'s video decoder couldn\'t play this stream — likely 4K HDR (HEVC 10-bit). If your provider offers an HD (non-4K) version of this channel or title, try that. If another app plays this stream on this device, please report it with a photo of the technical details below.':
      'Den här enhetens videoavkodare kunde inte spela strömmen, troligen 4K HDR (HEVC 10-bit). Om din leverantör har en HD-version (inte 4K) av kanalen eller titeln, prova den. Om en annan app kan spela strömmen på den här enheten, rapportera det gärna med ett foto av de tekniska detaljerna nedan.',
  'Playback error:\n{raw}': 'Uppspelningsfel:\n{raw}',
  'Server error {code}': 'Serverfel {code}',
  'The provider\'s server had a problem. Try again in a moment.':
      'Leverantörens server hade ett problem. Försök igen om en stund.',
  'The provider refused the stream: check that your account is active and not already in use on another device.':
      'Leverantören nekade strömmen: kontrollera att ditt konto är aktivt och inte redan används på en annan enhet.',
  'The provider has no stream at this address: the channel or title may have been removed.':
      'Leverantören har ingen ström på den här adressen: kanalen eller titeln kan ha tagits bort.',
  'The provider rejected the request.': 'Leverantören avvisade begäran.',
  'Couldn\'t reach the provider\'s server. Check your internet connection, or the server may be down.':
      'Det gick inte att nå leverantörens server. Kontrollera din internetanslutning, eller så är servern nere.',
  'Couldn\'t find the provider\'s server address. Check your internet connection or DNS settings, or try again later.':
      'Det gick inte att hitta leverantörens serveradress. Kontrollera din internetanslutning eller DNS-inställningar, eller försök igen senare.',
  'Subtitles': 'Undertext',
  '1 game': '1 match',
  '{live} live': '{live} live',
  'Leagues with games': 'Ligor med matcher',
  'All leagues': 'Alla ligor',
  '{n} games': '{n} matcher',
  '{n} games · {live} live': '{n} matcher · {live} live',
  'No games': 'Inga matcher',
  'Favourite networks': 'Favoritnätverk',
  'Favourite this network': 'Gör nätverket till favorit',
  'Remove from favourite networks': 'Ta bort från favoritnätverk',
  'Networks': 'Nätverk',
  'Other sports channels': 'Andra sportkanaler',
  'On now': 'Sänds nu',
  'Programmes': 'Program',
  'No channel matches these filters.': 'Ingen kanal matchar de här filtren.',
  'No sports channels found in your playlists.':
      'Inga sportkanaler hittades i dina spellistor.',
  'Empty list: hold OK on any channel card to add it here.':
      'Tom lista: håll in OK på ett kanalkort för att lägga till det här.',
  'OK · Full screen   Hold OK · Pick a channel   Back · Stop':
      'OK · Helskärm   Håll in OK · Välj kanal   Bakåt · Stoppa',
  'OK · Preview   Hold OK · Pick a channel or add to a list':
      'OK · Förhandsvisning   Håll in OK · Välj kanal eller lägg till i lista',
  'See all': 'Visa alla',
  'Update automatically': 'Uppdatera automatiskt',
  'Live stream format: HLS': 'Format för live-ström: HLS',
  'Off: MPEG-TS (default, fastest start). On: HLS, like the HLS option in TiviMate. Plays about 10 seconds further behind live, but hides servers that send live TV in bursts. Applies from the next channel.':
      'Av: MPEG-TS (standard, snabbast start). På: HLS, som HLS-alternativet i TiviMate. Spelar ungefär 10 sekunder längre efter live, men döljer servrar som skickar live-tv i skurar. Gäller från nästa kanal.',
  'On: when an update is due, it runs at launch without asking. Off: the app asks "Update content now?" first.':
      'På: när en uppdatering behövs körs den vid start utan att fråga. Av: appen frågar "Uppdatera innehållet nu?" först.',
  'Open on': 'Öppna på',
  '{section}. Where the app opens after starting. With "Resume last channel in full screen" on, the channel then plays in the background instead.':
      '{section}. Där appen öppnas efter start. Med "Återuppta senaste kanalen i helskärm" på spelas kanalen i stället i bakgrunden.',
  'Subtitle size': 'Undertextstorlek',
  'Enter a name first': 'Ange ett namn först',
  'Dolby Vision (profile {p}, no HDR10 fallback)':
      'Dolby Vision (profil {p}, ingen HDR10-reserv)',
  'Dolby Vision (profile {p}, HDR10 compatible)':
      'Dolby Vision (profil {p}, HDR10-kompatibel)',
  'Dolby Vision (profile {p}, HLG compatible)':
      'Dolby Vision (profil {p}, HLG-kompatibel)',
  'Dolby Vision (profile {p})': 'Dolby Vision (profil {p})',
  'Extra small': 'Extra liten',
  'Small': 'Liten',
  'Normal': 'Normal',
  'Large': 'Stor',
  'Extra large': 'Extra stor',
  'Off': 'Av',
  'Forced': 'Tvingade',
  'Online': 'Online',
  'Search online subtitles': 'Sök undertext online',
  'From your add-ons (Settings > Playlists & sources > Online subtitles)':
      'Från dina tillägg (Inställningar > Spellistor och källor > Undertext online)',
  'Online subtitles': 'Undertext online',
  'No subtitles found for this title.':
      'Ingen undertext hittades för den här titeln.',
  'Couldn\'t download that subtitle. Try another.':
      'Det gick inte att ladda ned undertexten. Prova en annan.',
  'Add-ons': 'Tillägg',
  'Online subtitles in more languages': 'Undertext online på fler språk',
  'Remove {name}?': 'Ta bort {name}?',
  'That link isn\'t a subtitle add-on (only subtitle add-ons are supported).':
      'Länken är inget undertexttillägg (bara undertexttillägg stöds).',
  'That add-on is already in the list.': 'Tillägget finns redan i listan.',
  '{name} added.': '{name} har lagts till.',
  'Add-ons find subtitles online for movies and episodes, in many languages. They are free community services, separate from your provider — VesperTV only uses them for subtitles. Turn one on, then pick "Search online subtitles" in the player\'s Subtitles button.':
      'Tillägg hittar undertext online till filmer och avsnitt, på många språk. De är gratis communitytjänster, skilda från din leverantör, och VesperTV använder dem bara för undertext. Slå på ett och välj sedan "Sök undertext online" under Undertext-knappen i spelaren.',
  'Subtitle add-ons': 'Undertexttillägg',
  'Subtitles in 60+ languages from OpenSubtitles.org':
      'Undertext på över 60 språk från OpenSubtitles.org',
  'Hold OK to remove': 'Håll in OK för att ta bort',
  'Add an add-on': 'Lägg till ett tillägg',
  'Add-on link (ends with manifest.json)':
      'Tilläggslänk (slutar med manifest.json)',
  'Only subtitle add-ons work here. When one is on, the title and episode you are watching are sent to it to find subtitles; nothing else is shared.':
      'Bara undertexttillägg fungerar här. När ett är på skickas titeln och avsnittet du tittar på till det för att hitta undertext. Inget annat delas.',
  'Looking for {language} subtitles…': 'Söker efter undertext på {language}…',
  'No {language} subtitles for this title.':
      'Ingen undertext på {language} för den här titeln.',
  'No {language} subtitles online for this title.':
      'Ingen undertext på {language} online för den här titeln.',
  'Track {id}': 'Spår {id}',
  'Audio {n}': 'Ljud {n}',
  'Audio Track': 'Ljudspår',
  'Audio track': 'Ljudspår',
  'Sort': 'Sortera',
  'Default': 'Standard',
  'A to Z': 'A till Ö',
  'Z to A': 'Ö till A',
  'Rating (high to low)': 'Betyg (högt till lågt)',
  'Date added/updated': 'Datum tillagd/uppdaterad',
  'Fetching TMDB release dates... {done}/{total}':
      'Hämtar TMDB-utgivningsdatum... {done}/{total}',
  'Added to Favorites': 'Tillagd i Favoriter',
  'Removed from Favorites': 'Borttagen från Favoriter',
  'No items in this group.': 'Inga objekt i den här gruppen.',
  'Re-checks your M3U playlist URL(s) for new content.':
      'Kontrollerar din M3U-spellistas webbadress(er) efter nytt innehåll igen.',
  'Set your playlist source in Settings first.':
      'Ange först din spellistekälla i Inställningar.',
  'Continue Watching': 'Fortsätt titta',
  'Search': 'Sök',
  'Update content': 'Uppdatera innehåll',
  'Update EPG now': 'Uppdatera EPG nu',
  'Settings': 'Inställningar',
  'No TV shows found. Pick a category on the left.':
      'Inga serier hittades. Välj en kategori till vänster.',
  'No channels found.': 'Inga kanaler hittades.',
  'Loading playlist...': 'Laddar spellistan...',
  'Failed to load playlist.': 'Det gick inte att ladda spellistan.',
  'Open Settings': 'Öppna Inställningar',
  '{p}% watched': '{p} % sedd',
  'Resume': 'Fortsätt',
  'Play': 'Spela',
  'Restart': 'Börja om',
  'Failed to load episodes.': 'Det gick inte att ladda avsnitten.',
  'Your provider has no episodes for this show. If it is also in Movies, play it from there.':
      'Din leverantör har inga avsnitt för den här serien. Om den också finns under Filmer, spela den därifrån.',
  'No episodes found.': 'Inga avsnitt hittades.',
  'Season {season}': 'Säsong {season}',
  'Expand catalog': 'Utöka katalogen',
  'Expand collection': 'Utöka samlingen',
  'Draw the menus inside the app window': 'Rita menyerna inuti appfönstret',
  'On by default. Off gives the menus their own layer, which some boxes draw more smoothly, but others then show half-drawn frames (a black lower part with a jagged edge) while a channel plays in the guide or on Home. Restart the app after changing it.':
      'På som standard. Av ger menyerna ett eget lager, som vissa boxar ritar mjukare, men andra visar då halvritade bilder (en svart nedre del med ojämn kant) medan en kanal spelas i tablån eller på Hem. Starta om appen efter ändringen.',
  'Keep groups open': 'Behåll grupperna öppna',
  'The TV tab\'s groups stay open beside the channels after you pick one.':
      'TV-flikens grupper förblir öppna bredvid kanalerna när du har valt en.',
  'Show channels while moving through groups':
      'Visa kanaler medan du flyttar bland grupper',
  'The channels of the group you move onto show right away, without pressing OK.':
      'Kanalerna i gruppen du flyttar till visas direkt, utan att du trycker på OK.',
  'Quality on the preview': 'Kvalitet i förhandsvisningen',
  'HD, FHD or 4K and the frame rate in a corner of the guide\'s preview.':
      'HD, FHD eller 4K och bildfrekvensen i ett hörn av tablåns förhandsvisning.',
  'Keep the side panel open': 'Behåll sidopanelen öppen',
  'Left in the full-screen player opens the side panel (Last channels, My Teams, Live now). On: it stays open after you pick a channel. Back closes it.':
      'Vänster i helskärmsspelaren öppnar sidopanelen (Senaste kanaler, Mina lag, Live nu). På: den förblir öppen när du har valt en kanal. Bakåt stänger den.',
  'Switch channels while moving in the side panel':
      'Byt kanal medan du flyttar i sidopanelen',
  'The channel changes when the highlight stops on it, without pressing OK. The side panel stays open.':
      'Kanalen byts när markeringen stannar på den, utan att du trycker på OK. Sidopanelen förblir öppen.',
  'NFL RedZone button': 'Knapp för NFL RedZone',
  'The RedZone button beside Standings, shown when a playlist has an NFL RedZone channel. Saved for this viewer.':
      'RedZone-knappen bredvid Tabell, som visas när en spellista har en NFL RedZone-kanal. Sparas för den här profilen.',
  'Hide this button': 'Dölj den här knappen',
  'Settings > {tab} brings it back.': 'Inställningar > {tab} tar tillbaka den.',
  'Enter a full http(s):// link to an XMLTV file.':
      'Ange en fullständig http(s)://-länk till en XMLTV-fil.',
  'This guide is already in the list.': 'Tablån finns redan i listan.',
  'Five extra guides at most.': 'Högst fem extra tablåer.',
  'Guide added. Updating the guide…': 'Tablå tillagd. Uppdaterar tablån…',
  'Guide removed.': 'Tablå borttagen.',
  'More guides for this playlist': 'Fler tablåer för den här spellistan',
  'They load after the guide of the playlist, in this order. A channel an earlier guide already fills keeps it, so these only fill the gaps. A channel is filled when the ids in the feed match it, or once you assign it a guide channel.':
      'De laddas efter spellistans tablå, i den här ordningen. En kanal som en tidigare tablå redan fyller behåller den, så de här fyller bara luckorna. En kanal fylls när id:n i flödet matchar den, eller när du tilldelar den en tablåkanal.',
  'Another guide (XMLTV) URL': 'Webbadress till en annan tablå (XMLTV)',
  'Add guide': 'Lägg till tablå',
  'Oldest': 'Äldst',
  'Most popular': 'Mest populära',
  'Filter': 'Filter',
  'Catalog': 'Katalog',
  'Decade': 'Årtionde',
  'Clear filters': 'Rensa filter',
  'Loading every title…': 'Laddar alla titlar…',
  'These titles carry nothing to filter by.':
      'De här titlarna har inget att filtrera på.',
  'Finding years…': 'Hittar år…',
  'No titles match these filters.': 'Inga titlar matchar de här filtren.',
  '{n}s': '{n}-talet',
  'Year': 'År',
  'All years': 'Alla år',
  'Browse': 'Bläddra',
  'Playlist': 'Spellista',
  'Previous': 'Föregående',
  'Next': 'Nästa',
  'Loading...': 'Laddar...',
  'Loading…': 'Laddar…',
  'No recently added movies yet': 'Inga nyligen tillagda filmer än',
  'Loading movie categories...': 'Laddar filmkategorier...',
  'No recently added shows yet': 'Inga nyligen tillagda serier än',
  'Loading TV show categories...': 'Laddar serikategorier...',
  'What\'s New': 'Nytt',
  'Switch Profile': 'Byt profil',
  'Restricted': 'Begränsad',
  'Search everything...': 'Sök i allt...',
  'Search everything... (press OK to type)':
      'Sök i allt... (tryck på OK för att skriva)',
  'Still loading the full catalog in the background ({warmCatalogDone}/{warmCatalogTotal} categories) — some results may not show up yet.':
      'Hela katalogen laddas fortfarande i bakgrunden ({warmCatalogDone}/{warmCatalogTotal} kategorier), så vissa resultat kanske inte syns än.',
  'Search Live TV, Movies & TV Shows': 'Sök i Live-tv, filmer och serier',
  'Recent searches': 'Senaste sökningar',
  'Clear': 'Rensa',
  'Live TV': 'Live-tv',
  'Movies': 'Filmer',
  'TV Shows': 'Serier',
  'Nothing found': 'Inget hittades',
  'Sports': 'Sport',
  'this team': 'det här laget',
  'My Teams': 'Mina lag',
  'Last channels': 'Senaste kanaler',
  'No other source found for this game.':
      'Ingen annan källa hittades för den här matchen.',
  '◀ ▶ tabs  ·  OK to watch  ·  Back to close':
      '◀ ▶ flikar  ·  OK för att titta  ·  Bakåt för att stänga',
  'None of your teams play today.': 'Inget av dina lag spelar i dag.',
  'Follow teams from {tab} > Standings to see them here.':
      'Följ lag från {tab} > Tabell för att se dem här.',
  'No games from your leagues are live right now.':
      'Inga matcher från dina ligor pågår just nu.',
  'Hold OK on a team to unfollow · on a game to pick the channel':
      'Håll in OK på ett lag för att sluta följa · på en match för att välja kanal',
  'Add team': 'Lägg till lag',
  'Follow one from Standings': 'Följ ett från Tabell',
  'Could not load': 'Det gick inte att ladda',
  'Follow your teams to see them here': 'Följ dina lag för att se dem här',
  'Follow another team': 'Följ ett lag till',
  'Add team opens Standings: hold OK on a team to follow it.':
      'Lägg till lag öppnar Tabell: håll in OK på ett lag för att följa det.',
  'This team could not be loaded. Check the connection.':
      'Laget kunde inte laddas. Kontrollera anslutningen.',
  'Next 2 weeks': 'Kommande 2 veckor',
  'No games in the next two weeks.': 'Inga matcher de kommande två veckorna.',
  'vs': 'mot',
  'at': 'borta mot',
  'Today {time}': 'I dag {time}',
  'Tomorrow {time}': 'I morgon {time}',
  'Last game: {opponent} · Final': 'Senaste match: {opponent} · Slut',
  'Last game: {result} {mine}-{other} {opponent}':
      'Senaste match: {result} {mine}-{other} {opponent}',
  'LIVE': 'LIVE',
  'Looking…': 'Söker…',
  'TEAM': 'LAG',
  'Later today': 'Senare i dag',
  'Tomorrow': 'I morgon',
  'Not played': 'Ej spelad',
  'Scheduled': 'Planerad',
  'Live now': 'Live nu',
  'Final': 'Slut',
  'All': 'Alla',
  'Edit leagues': 'Ändra ligor',
  'Scores hidden': 'Ställning dold',
  'Scores shown': 'Ställning visas',
  'Yesterday': 'I går',
  'Today': 'I dag',
  'Day': 'Dag',
  'OK: watch  ·  OK again: full screen  ·  Hold OK: stats  ·  ▼ all games':
      'OK: titta  ·  OK igen: helskärm  ·  Håll in OK: statistik  ·  ▼ alla matcher',
  'OK again on a game: full screen  ·  ▶❚❚: stop':
      'OK igen på en match: helskärm  ·  ▶❚❚: stoppa',
  'Standings': 'Tabell',
  '{name} standings': 'Tabell för {name}',
  '{name} championship': 'Mästerskapet {name}',
  'No games on this day for your leagues':
      'Inga matcher den här dagen för dina ligor',
  'Try another day, or add leagues with Edit leagues.':
      'Prova en annan dag eller lägg till ligor med Ändra ligor.',
  'Live now  {count}': 'Live nu  {count}',
  'Live': 'Live',
  'Starts in {p}{p2}m': 'Startar om {p}{p2} min',
  'Looking for the channel…': 'Söker efter kanalen…',
  'No channel found — OK to pick one':
      'Ingen kanal hittades: OK för att välja en',
  'Hold OK to pick or swap the channel':
      'Håll in OK för att välja eller byta kanal',
  'Hold OK: pick the channel  ·  ▶❚❚: watch here':
      'Håll in OK: välj kanal  ·  ▶❚❚: titta här',
  'Tap the game again: full screen  ·  Back: stop':
      'Tryck på matchen igen: helskärm  ·  Bakåt: stoppa',
  'Tap: watch here  ·  Hold: pick the channel':
      'Tryck: titta här  ·  Håll in: välj kanal',
  'Play here': 'Spela här',
  '{channel} · plays at the top of {tab}': '{channel} · spelas överst i {tab}',
  '▶❚❚: watch this game  ·  Back: playing game':
      '▶❚❚: titta på den här matchen  ·  Bakåt: pågående match',
  'OK: full screen  ·  ▶❚❚ or Back: stop':
      'OK: helskärm  ·  ▶❚❚ eller Bakåt: stoppa',
  'Still looking for channels…': 'Söker fortfarande efter kanaler…',
  'No channel found for this game': 'Ingen kanal hittades för den här matchen',
  'On {matches} channel{s}': 'Kanaler: {matches}',
  'Pick the channel': 'Välj kanal',
  'Choose a different channel': 'Välj en annan kanal',
  'Search your channels — it can be remembered for this game or team':
      'Sök bland dina kanaler. Valet kan sparas för den här matchen eller det här laget',
  'Forget my pick': 'Glöm mitt val',
  'Go back to the automatic match':
      'Gå tillbaka till den automatiska matchningen',
  'Remember this channel?': 'Komma ihåg den här kanalen?',
  'Just this game': 'Bara den här matchen',
  'Best for channels named after one game':
      'Bäst för kanaler som är uppkallade efter en match',
  'Always for the {shortName}': 'Alltid för {shortName}',
  'Best for a regular channel, like a regional network':
      'Bäst för en vanlig kanal, som ett regionalt nätverk',
  'Leagues': 'Ligor',
  'Save': 'Spara',
  'Pick the channel for {title}': 'Välj kanal för {title}',
  'Search channels': 'Sök kanaler',
  'No channels match "{query}"': 'Inga kanaler matchar "{query}"',
  '{results}{p} channels': '{results}{p} kanaler',
  '{group} · Now: {now}': '{group} · Nu: {now}',
  'Preseason': 'Försäsong',
  'Pick a league above, then hold OK on a team to follow it. Back returns to My Teams.':
      'Välj en liga ovan och håll sedan in OK på ett lag för att följa det. Bakåt återgår till Mina lag.',
  'Standings could not be loaded. Check the connection.':
      'Tabellen kunde inte laddas. Kontrollera anslutningen.',
  'switch conference': 'byt konferens',
  'switch table': 'byt tabell',
  'Hold OK on a team to follow it (My Teams)':
      'Håll in OK på ett lag för att följa det (Mina lag)',
  'Your pick': 'Ditt val',
  'Found by its name': 'Hittad på namnet',
  'Found in the guide': 'Hittad i tablån',
  'Team\'s channel, no guide listing': 'Lagets kanal, ingen tablåpost',
  'Broadcaster, no guide listing': 'Sändare, ingen tablåpost',
  'Only on a hidden channel': 'Finns bara på en dold kanal',
  'Not in your guide yet': 'Inte i din tablå än',
  'On a hidden channel — OK to pick one':
      'På en dold kanal: OK för att välja en',
  'Not in your guide yet — OK to pick one':
      'Inte i din tablå än: OK för att välja en',
  'Only found on {channel}, which is hidden in your lists.':
      'Hittades bara på {channel}, som är dold i dina listor.',
  'Your guide doesn\'t cover this game\'s time yet. Update the guide closer to the game.':
      'Din tablå täcker inte matchens tid än. Uppdatera tablån närmare matchen.',
  'No channel name or guide listing names this game.':
      'Inget kanalnamn eller tablåpost nämner den här matchen.',
  'Some scores could not be loaded. Check the connection.':
      'Vissa resultat kunde inte laddas. Kontrollera anslutningen.',
  'Unfollow': 'Sluta följa',
  'Follow': 'Följ',
  'Remove from My Teams': 'Ta bort från Mina lag',
  'Add to My Teams — their games show first in {tab}':
      'Lägg till i Mina lag: deras matcher visas först i {tab}',
  'W': 'V',
  'L': 'F',
  'D': 'O',
  'T': 'O',
  'GP': 'SP',
  'GD': 'MS',
  'PTS': 'P',
  'OTL': 'OTF',
  'DIFF': 'DIFF',
  'STRK': 'SVIT',
  'L10': 'S10',
  'REC': 'REK',
  'PF': 'PG',
  'PA': 'PI',
  'HOME': 'HEMMA',
  'AWAY': 'BORTA',
  'PCT': 'PROC',
  'GB': 'BAK',
  'TV': 'TV',
  'Favorites': 'Favoriter',
  'Favourites': 'Favoriter',
  'Remove from Favourites': 'Ta bort från Favoriter',
  'Add to Favourites': 'Lägg till i Favoriter',
  'Cancel Hide': 'Avbryt döljande',
  'Hide Group': 'Dölj grupp',
  'Move Up / Down': 'Flytta upp / ned',
  'Show': 'Visa',
  'Hide': 'Dölj',
  'Hidden here · {n} groups': 'Dolda här · {n} grupper',
  'At least one playlist stays shown.': 'Minst en spellista förblir synlig.',
  '{name} hidden in {tab}': '{name} dold i {tab}',
  '{name} shown in {tab}': '{name} visas i {tab}',
  'Playlists': 'Spellistor',
  'Jump to playlist': 'Hoppa till spellista',
  '{n} groups': '{n} grupper',
  'Background video': 'Bakgrundsvideo',
  'Mute': 'Ljud av',
  'Unmute': 'Ljud på',
  'Show under Other': 'Visa under Övrigt',
  'On: this source only appears behind the Other genre filter (Movies and TV Shows). Off: in the main rows. Press Refresh in Media Hub after changing this.':
      'På: den här källan visas bara bakom genrefiltret Övrigt (filmer och serier). Av: i huvudraderna. Tryck på Uppdatera i Media Hub efter ändringen.',
  'Use the Other filter in Media Hub > Movies / TV Shows > Genre to see this source.':
      'Använd filtret Övrigt i Media Hub > Filmer / Serier > Genre för att se den här källan.',
  'Back to main': 'Tillbaka till huvudmenyn',
  'Compatibility video': 'Kompatibilitetsvideo',
  'Turn this on if the picture shows twice, in the wrong size or as coloured stripes (older Fire TV sticks). Applies from the next channel. On by default on Android 7 and older.':
      'Slå på om bilden visas dubbelt, i fel storlek eller som färgade ränder (äldre Fire TV-stickor). Gäller från nästa kanal. På som standard på Android 7 och äldre.',
  'Hide the live picture behind other pages':
      'Dölj livebilden bakom andra sidor',
  'A live channel keeps playing behind {tab}, Settings and Search. Some Fire TV sticks keep showing its picture on top of those pages. Turn this on if that happens: the sound keeps going, only the picture is hidden until you go back. Updating the device\'s software (Fire TV: Settings > My Fire TV > About > Check for Updates) may fix it too.':
      'En live-kanal fortsätter spela bakom {tab}, Inställningar och Sök. Vissa Fire TV-stickor visar fortfarande dess bild ovanpå de sidorna. Slå på om det händer: ljudet fortsätter, bara bilden döljs tills du går tillbaka. Att uppdatera enhetens programvara (Fire TV: Inställningar > Min Fire TV > Om > Sök efter uppdateringar) kan också hjälpa.',
  'Go to row': 'Gå till rad',
  'Typing a server address and password with a remote is painful. Scan this code with your phone camera and sign in there — the details appear here for you to check and connect.':
      'Att skriva en serveradress och ett lösenord med fjärrkontrollen är jobbigt. Skanna koden med mobilkameran och logga in där. Uppgifterna visas här så att du kan kontrollera dem och ansluta.',
  'Check the details here, then press Connect.':
      'Kontrollera uppgifterna här och tryck sedan på Anslut.',
  '{n} other catalogs': '{n} andra kataloger',
  'Use the Other filter in Media Hub > Movies > Genre to see this content.':
      'Använd filtret Övrigt i Media Hub > Filmer > Genre för att se det här innehållet.',
  'Backup & restore': 'Säkerhetskopiera och återställ',
  'Save everything to a file on this device':
      'Spara allt i en fil på den här enheten',
  'Back up now': 'Säkerhetskopiera nu',
  'Playlists, favourites, profiles, progress and settings, saved to {path}':
      'Spellistor, favoriter, profiler, framsteg och inställningar, sparade i {path}',
  'Automatic backup': 'Automatisk säkerhetskopia',
  'When VesperTV starts. Keeps the last {n}.':
      'När VesperTV startar. Behåller de senaste {n}.',
  'How often': 'Hur ofta',
  'Every day': 'Varje dag',
  'Every 3 days': 'Var 3:e dag',
  'Every week': 'Varje vecka',
  'Every 2 weeks': 'Varannan vecka',
  'Every month': 'Varje månad',
  'Restore from a file': 'Återställ från en fil',
  'Pick a backup file, e.g. after reinstalling VesperTV':
      'Välj en säkerhetskopia, till exempel efter att du installerat om VesperTV',
  'Backups': 'Säkerhetskopior',
  'No backups yet.': 'Inga säkerhetskopior än.',
  'Backups include your playlist logins. Keep the files private.':
      'Säkerhetskopior innehåller dina spellistors inloggningar. Håll filerna privata.',
  'Manual': 'Manuell',
  'Restore this backup': 'Återställ den här säkerhetskopian',
  'Restore': 'Återställ',
  'Restore backup?': 'Återställa säkerhetskopian?',
  'Everything on this device (playlists, favourites, profiles, settings) is replaced by the backup from {from}. Your current setup is saved as an automatic backup first. VesperTV closes afterwards.':
      'Allt på den här enheten (spellistor, favoriter, profiler, inställningar) ersätts av säkerhetskopian från {from}. Din nuvarande konfiguration sparas först som en automatisk säkerhetskopia. VesperTV stängs därefter.',
  'the chosen file': 'den valda filen',
  'Backup restored': 'Säkerhetskopian återställd',
  'Backup saved to {path}': 'Säkerhetskopian sparad i {path}',
  'Backup failed: {error}': 'Säkerhetskopieringen misslyckades: {error}',
  'VesperTV needs storage access to save backups.':
      'VesperTV behöver åtkomst till lagringen för att spara säkerhetskopior.',
  'Couldn\'t read the backup folder: {error}':
      'Det gick inte att läsa säkerhetskopieringsmappen: {error}',
  'Couldn\'t read this backup: {error}':
      'Det gick inte att läsa säkerhetskopian: {error}',
  'Couldn\'t delete this backup.': 'Det gick inte att ta bort säkerhetskopian.',
  'This device has no file picker. Copy the backup into {path} on this device instead.':
      'Den här enheten har ingen filväljare. Kopiera i stället säkerhetskopian till {path} på enheten.',
  'This file is not a VesperTV backup.':
      'Filen är ingen VesperTV-säkerhetskopia.',
  'Up / Down moves {name}. OK when done.':
      'Upp / Ned flyttar {name}. OK när du är klar.',
  'Mix playlists in Favourites': 'Blanda spellistor i Favoriter',
  'Mix playlists in groups': 'Blanda spellistor i grupper',
  'The TV tab\'s groups from every playlist in one list you can order freely (Move Up / Down, Sort groups), instead of one block per playlist. Each profile has its own.':
      'TV-flikens grupper från alla spellistor i en lista som du kan ordna fritt (Flytta upp / ned, Sortera grupper) i stället för ett block per spellista. Varje profil har sin egen.',
  'All playlists': 'Alla spellistor',
  'TV, Movies and TV Shows favourites from every playlist in one A-Z list, instead of one list per playlist.':
      'Favoriter bland TV, filmer och serier från alla spellistor i en A-Ö-lista i stället för en lista per spellista.',
  'Move to Top': 'Flytta överst',
  'Unhide this channel': 'Visa kanalen igen',
  'Hide this channel': 'Dölj kanalen',
  'Double': 'Dubbel',
  'for groups': 'för grupper',
  'Exit': 'Avsluta',
  'Exit {appName}?': 'Avsluta {appName}?',
  'Are you sure you want to exit {appName}?':
      'Vill du verkligen avsluta {appName}?',
  'Stay': 'Stanna',
  'History': 'Historik',
  'No channels watched yet.': 'Inga kanaler har setts än.',
  'Update Content': 'Uppdatera innehåll',
  'Minimize': 'Minimera',
  'Close': 'Stäng',
  'Exit {appName}': 'Avsluta {appName}',
  'Long-press a group elsewhere to favorite the whole thing.':
      'Håll in på en grupp någon annanstans för att göra hela gruppen till favorit.',
  'Nothing playing': 'Inget spelas',
  'Click to resume': 'Klicka för att fortsätta',
  'Filter channels in this group...': 'Filtrera kanaler i den här gruppen...',
  'Close filter': 'Stäng filtret',
  'Hidden — find it again in Settings > Playlist Manager > Hidden Channels':
      'Dold: hitta den igen i Inställningar > Spellistehanteraren > Dolda kanaler',
  'Unhidden': 'Inte längre dold',
  'No favorited movies or TV shows yet.\nHold Select on a poster to add one.':
      'Inga favoritfilmer eller favoritserier än.\nHåll in OK på en affisch för att lägga till en.',
  'No favorited movies yet.': 'Inga favoritfilmer än.',
  'No favorited TV shows yet.': 'Inga favoritserier än.',
  'No favorite channels yet — press Down while watching one to add it.':
      'Inga favoritkanaler än: tryck Ned medan du tittar på en för att lägga till den.',
  'Updating…': 'Uppdaterar…',
  'No program data': 'Ingen programdata',
  'No program data available': 'Ingen programdata tillgänglig',
  'Next: {title} ({p})': 'Nästa: {title} ({p})',
  'Focus a program to see details': 'Markera ett program för att se detaljer',
  'Space': 'Mellanslag',
  'Loading EPG…': 'Laddar EPG…',
  'Hey beautiful Human,': 'Hej fina människa,',
  'Hey beautiful Human': 'Hej fina människa',
  'Welcome to VesperTV': 'Välkommen till VesperTV',
  'Add your first playlist?': 'Lägga till din första spellista?',
  'Add a playlist to kick things off, or skip for now if you just want to browse and discover the app without content.':
      'Lägg till en spellista för att komma igång, eller hoppa över just nu om du bara vill bläddra och upptäcka appen utan innehåll.',
  'Add Playlist': 'Lägg till spellista',
  'Paste some text first.': 'Klistra in lite text först.',
  'Couldn\'t find anything usable in that text.':
      'Det gick inte att hitta något användbart i texten.',
  'Received from your phone — check the details, then press Add Playlist.':
      'Mottaget från din telefon: kontrollera uppgifterna och tryck sedan på Lägg till spellista.',
  'Scan the code with your phone and send the form first.':
      'Skanna koden med telefonen och skicka formuläret först.',
  'Playlist name is required.': 'Spellistans namn krävs.',
  'Server, username, and password are all required.':
      'Server, användarnamn och lösenord krävs alla.',
  'M3U playlist URL is required.': 'M3U-spellistans webbadress krävs.',
  'Playlist updated.': 'Spellistan uppdaterad.',
  'Playlist added.': 'Spellistan tillagd.',
  'Download content': 'Ladda ned innehåll',
  'This provider has a large catalog. Download everything in the background, or choose which groups to include first?':
      'Den här leverantören har en stor katalog. Ladda ned allt i bakgrunden, eller välj först vilka grupper som ska ingå?',
  'Choose Groups First': 'Välj grupper först',
  'Download All': 'Ladda ned allt',
  'Edit Playlist': 'Ändra spellista',
  'Playlist source': 'Spellistekälla',
  'M3U URL': 'M3U-adress',
  'Xtream Codes': 'Xtream Codes',
  'Smart Add': 'Smart tillägg',
  'From phone': 'Från telefon',
  'Playlist name': 'Spellistans namn',
  'Name': 'Namn',
  'e.g. My Provider, or 8kStrong': 't.ex. Min leverantör eller 8kStrong',
  'M3U Playlist URL': 'M3U-spellistans webbadress',
  'EPG (XMLTV) URL': 'EPG-adress (XMLTV)',
  'Paste the message your provider sent you — we\'ll pull out the server, username, and password.':
      'Klistra in meddelandet du fick från din leverantör, så plockar vi ut server, användarnamn och lösenord.',
  'Paste provider message': 'Klistra in leverantörens meddelande',
  'Parse': 'Tolka',
  'Confirm the server': 'Bekräfta servern',
  'No server URL found in that text — enter it below.':
      'Ingen serveradress hittades i texten: ange den nedan.',
  'Server URL (e.g. http://host:port)': 'Serveradress (t.ex. http://host:port)',
  'Username': 'Användarnamn',
  'Password': 'Lösenord',
  'Custom EPG (XMLTV) URL — optional': 'Egen EPG-adress (XMLTV), valfritt',
  'Leave blank to use the panel\'s own xmltv.php. Set this if your provider\'s EPG is empty or unreliable (e.g. a third-party feed like EPGgenius) — it only fills in a channel if that feed\'s ids match this panel\'s.':
      'Lämna tomt för att använda panelens egen xmltv.php. Ställ in den här om leverantörens EPG är tom eller opålitlig (t.ex. ett flöde från tredje part som EPGgenius). Den fyller bara i en kanal om flödets id:n matchar den här panelens.',
  'Paste different text': 'Klistra in annan text',
  'Status': 'Status',
  'Failed to add playlist: {p}': 'Det gick inte att lägga till spellistan: {p}',
  'Save Changes': 'Spara ändringar',
  'Fill in the form on the left, then press {p} above.':
      'Fyll i formuläret till vänster och tryck sedan på {p} ovan.',
  'Unexpected Xtream API response': 'Oväntat svar från Xtream-API:t',
  'Invalid Xtream username/password':
      'Ogiltigt Xtream-användarnamn eller lösenord',
  'Xtream account is not active (status: {status})':
      'Xtream-kontot är inte aktivt (status: {status})',
  'Code expired': 'Koden har gått ut',
  'Add from your phone': 'Lägg till från din telefon',
  'Typing a long password with a remote is painful. Scan this code with your phone camera and fill in the form there — it appears here for you to check and add.':
      'Att skriva ett långt lösenord med fjärrkontrollen är jobbigt. Skanna koden med mobilkameran och fyll i formuläret där. Det visas här så att du kan kontrollera och lägga till det.',
  'Scan with your phone (mobile data is fine).':
      'Skanna med telefonen (mobildata går bra).',
  'Connect your phone to the same Wi-Fi as this TV, then scan.':
      'Anslut telefonen till samma wifi som den här tv:n och skanna sedan.',
  'Fill in the form and tap Send to TV.':
      'Fyll i formuläret och tryck på Skicka till tv.',
  'Check the details here, then press Add Playlist.':
      'Kontrollera uppgifterna här och tryck sedan på Lägg till spellista.',
  'Waiting for your phone…': 'Väntar på din telefon…',
  'Or open on the phone:': 'Eller öppna på telefonen:',
  'Your details are encrypted on the phone; the relay only passes along scrambled data and deletes it.':
      'Dina uppgifter krypteras på telefonen. Reläet för bara vidare förvrängd data och raderar den.',
  'New code': 'Ny kod',
  'Phone on this Wi-Fi? Use the Wi-Fi code':
      'Är telefonen på det här wifi-nätet? Använd wifi-koden',
  'Phone not on this Wi-Fi? Use the other code':
      'Är telefonen inte på det här wifi-nätet? Använd den andra koden',
  'Add and enable a second playlist first — a link connects a channel on one playlist to its equivalent on another.':
      'Lägg först till och aktivera en andra spellista. En länk kopplar en kanal på en spellista till motsvarande kanal på en annan.',
  'Auto-Pair Channels': 'Para ihop kanaler automatiskt',
  'Unpair Channels': 'Ta bort ihopparning',
  'Reviewing {reviewFilter} auto-paired channel{s} — type to search all instead':
      'Granskar automatiska ihopparningar: {reviewFilter}. Skriv för att söka bland alla i stället',
  'Search your channels': 'Sök bland dina kanaler',
  'Not linked': 'Inte länkad',
  'Linked channel no longer available': 'Den länkade kanalen finns inte längre',
  'Linked to {p}: {name}': 'Länkad till {p}: {name}',
  'Clear link': 'Ta bort länk',
  'Link "{name}"': 'Länka "{name}"',
  'Search other playlists\' channels': 'Sök bland andra spellistors kanaler',
  'No matches.': 'Inga träffar.',
  'No EPG feed has been loaded yet this session — run "Update EPG Now" first so there\'s a channel directory to match against.':
      'Inget EPG-flöde har laddats under den här sessionen. Kör "Uppdatera EPG nu" först så att det finns en kanalkatalog att matcha mot.',
  'No EPG feed has been loaded yet this session — run "Update EPG Now" above first so there\'s a channel directory to search.':
      'Inget EPG-flöde har laddats under den här sessionen. Kör "Uppdatera EPG nu" ovan först så att det finns en kanalkatalog att söka i.',
  'Assigned: {p}': 'Tilldelad: {p}',
  'Matched automatically': 'Matchad automatiskt',
  'Clear assignment': 'Ta bort tilldelning',
  'Assign "{channelName}"': 'Tilldela "{channelName}"',
  'Search the EPG feed\'s channels': 'Sök bland EPG-flödets kanaler',
  'No EPG feed has been loaded yet this app session — go back and run "Update EPG Now" first.':
      'Inget EPG-flöde har laddats under den här appsessionen. Gå tillbaka och kör "Uppdatera EPG nu" först.',
  'Now: {title}': 'Nu: {title}',
  'No current program data': 'Ingen aktuell programdata',
  'Channels are pairing, please wait…': 'Kanaler paras ihop, vänta…',
  'No new matches found — anything still unmatched needs a manual pick.':
      'Inga nya träffar hittades. Allt som fortfarande saknar match måste väljas manuellt.',
  'Paired {paired} channel{s} automatically.':
      'Automatiskt ihopparade kanaler: {paired}.',
  'Review': 'Granska',
  'Continue': 'Fortsätt',
  'Nothing was auto-paired — there\'s nothing to undo.':
      'Inget parades ihop automatiskt, så det finns inget att ångra.',
  'Undo {autoPairedCount} automatic pairing{s}? Anything you\'ve set by hand is kept.':
      'Ångra {autoPairedCount} automatiska ihopparningar? Allt du har ställt in för hand behålls.',
  'Unpair': 'Ta bort ihopparning',
  'Couldn\'t open the download link.':
      'Det gick inte att öppna nedladdningslänken.',
  'Allow installing updates': 'Tillåt installation av uppdateringar',
  'Android needs one-time permission for VesperTV to install an update it downloaded. The next screen is Android\'s own settings — turn the toggle on, then come back here and press Install again.':
      'Android behöver ett engångstillstånd för att VesperTV ska få installera en uppdatering som laddats ned. Nästa skärm är Androids egna inställningar: slå på reglaget, kom sedan tillbaka hit och tryck på Installera igen.',
  'Check for Updates': 'Sök efter uppdateringar',
  'Current version: —': 'Nuvarande version: -',
  'Current version: {currentVersion}': 'Nuvarande version: {currentVersion}',
  'Checking...': 'Kontrollerar...',
  'You\'re on the latest version.': 'Du har den senaste versionen.',
  'Check Again': 'Kontrollera igen',
  'Version {version} is available': 'Version {version} finns',
  'Open Download Page': 'Öppna nedladdningssidan',
  'Opens in your browser — unzip the download and run VesperTV.exe to update, replacing the old folder.':
      'Öppnas i webbläsaren. Packa upp nedladdningen och kör VesperTV.exe för att uppdatera, och ersätt den gamla mappen.',
  'Opens in your browser — open the downloaded file and drag VesperTV into Applications, replacing the old one.':
      'Öppnas i webbläsaren. Öppna den nedladdade filen och dra VesperTV till Program, så ersätts den gamla.',
  'Download & Install': 'Ladda ned och installera',
  'Downloading update... {p}%': 'Laddar ned uppdatering... {p} %',
  'Download complete.': 'Nedladdningen är klar.',
  'Install': 'Installera',
  'Android will ask you to confirm the install — that\'s normal, not every app can skip it.':
      'Android ber dig bekräfta installationen. Det är normalt, alla appar kan inte hoppa över det.',
  'Something went wrong: {p}': 'Något gick fel: {p}',
  'unknown error': 'okänt fel',
  'Try Again': 'Försök igen',
  'GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minute.':
      'GitHub begränsar tillfälligt uppdateringskontroller från det här nätverket. Försök igen om ungefär {n} minut.',
  'GitHub is temporarily rate-limiting update checks from this network — try again in about {n} minutes.':
      'GitHub begränsar tillfälligt uppdateringskontroller från det här nätverket. Försök igen om ungefär {n} minuter.',
  'GitHub is temporarily rate-limiting update checks from this network — try again shortly.':
      'GitHub begränsar tillfälligt uppdateringskontroller från det här nätverket. Försök igen om en stund.',
  'No EPG URL set yet — add a playlist first.':
      'Ingen EPG-adress angiven än. Lägg först till en spellista.',
  'Cache cleared.': 'Cachen har rensats.',
  'EPG': 'EPG',
  'General': 'Allmänt',
  'EPG Matching': 'EPG-matchning',
  'Channel Pairing': 'Kanalparning',
  'Auto-refresh interval': 'Intervall för automatisk uppdatering',
  '{p} hours': '{p} timmar',
  'EPG never updated': 'EPG har aldrig uppdaterats',
  'EPG last updated: {p}': 'EPG senast uppdaterad: {p}',
  'Update EPG Now': 'Uppdatera EPG nu',
  'Clear Cache': 'Rensa cache',
  'Clears the cached EPG and catalog data — playlist source, favorites, and group visibility are kept.':
      'Rensar den cachade EPG- och katalogdatan. Spellistekälla, favoriter och gruppernas synlighet behålls.',
  'Fixes a channel with no program data by manually assigning it to an entry in the loaded EPG feed — useful when a provider\'s own id doesn\'t match a third-party source.':
      'Åtgärdar en kanal utan programdata genom att manuellt tilldela den en post i det laddade EPG-flödet. Användbart när leverantörens eget id inte matchar en tredjepartskälla.',
  'Links a channel on one playlist to its equivalent on another. If a live channel fails to load, or you switch to it yourself from the player, playback can fall back to the paired channel on the other playlist instead.':
      'Länkar en kanal på en spellista till motsvarande kanal på en annan. Om en live-kanal inte laddas, eller om du byter till den själv från spelaren, kan uppspelningen i stället falla tillbaka på den ihopparade kanalen på den andra spellistan.',
  'Clear search & channel history?': 'Rensa sök- och kanalhistorik?',
  'Removes your recent searches and the History list of live channels.':
      'Tar bort dina senaste sökningar och historiklistan över live-kanaler.',
  'Search and channel history cleared.': 'Sök- och kanalhistoriken rensad.',
  'Clear Movies & TV Shows history?': 'Rensa historiken för filmer och serier?',
  'Removes Continue Watching and the saved progress of every movie and episode.':
      'Tar bort Fortsätt titta och de sparade framstegen för varje film och avsnitt.',
  'Movies & TV Shows history cleared.':
      'Historiken för filmer och serier rensad.',
  'Language': 'Språk',
  'Follows the device language': 'Följer enhetens språk',
  'Automatic': 'Automatiskt',
  'Fallback': 'Reserv',
  'Startup': 'Start',
  'Resume last channel in full screen': 'Återuppta senaste kanalen i helskärm',
  'Opens the last live channel full screen after the splash.':
      'Öppnar den senaste live-kanalen i helskärm efter startskärmen.',
  'Resume last channel with the guide open':
      'Återuppta senaste kanalen med tablån öppen',
  'Plays the last live channel in the small preview, with the channel list.':
      'Spelar den senaste live-kanalen i den lilla förhandsvisningen, med kanallistan.',
  'Both off: nothing plays at startup (a "Hold > to resume" reminder instead).':
      'Båda av: inget spelas vid start (i stället en påminnelse "Håll in > för att fortsätta").',
  'Tabs': 'Flikar',
  'Hide Movies and TV Shows': 'Dölj filmer och serier',
  'Removes both tabs and their search results, e.g. if you watch movies and shows elsewhere.':
      'Tar bort båda flikarna och deras sökresultat, till exempel om du tittar på filmer och serier någon annanstans.',
  'Favorite channels are in the TV tab, under Favourites.':
      'Favoritkanaler finns i TV-fliken, under Favoriter.',
  'Show the Multiview tip': 'Visa Multivy-tipset',
  'The connections reminder shown when opening Multiview.':
      'Påminnelsen om anslutningar som visas när Multivy öppnas.',
  'Resume reminder': 'Påminnelse om att fortsätta',
  'Show the "Hold > to resume" reminder':
      'Visa påminnelsen "Håll in > för att fortsätta"',
  'The pill at the bottom while a channel plays in the background. Off: hidden.':
      'Pillret längst ned medan en kanal spelas i bakgrunden. Av: dolt.',
  'The pill at the bottom while a channel plays in the background. Off: hidden — holding Right still resumes.':
      'Pillret längst ned medan en kanal spelas i bakgrunden. Av: dolt, och att hålla in Höger fortsätter ändå.',
  'Clear search & channel history': 'Rensa sök- och kanalhistorik',
  'Recent searches and the live channel History':
      'Senaste sökningar och historiken över live-kanaler',
  'Clear Movies & TV Shows history': 'Rensa historiken för filmer och serier',
  'Continue Watching and saved progress': 'Fortsätt titta och sparade framsteg',
  'Leave group selection?': 'Lämna gruppvalet?',
  'Your show/hide choices are saved, and anything still visible will start downloading — same as pressing Done.':
      'Dina val om att visa eller dölja sparas och allt som fortfarande är synligt börjar laddas ned, precis som när du trycker på Klar.',
  'Leave': 'Lämna',
  'Save playlist?': 'Spara spellistan?',
  'Your playlist will be saved with the selected groups. You can always add or remove groups later in Settings > Group Management.':
      'Spellistan sparas med de valda grupperna. Du kan alltid lägga till eller ta bort grupper senare i Inställningar > Grupphantering.',
  'Confirm': 'Bekräfta',
  'Group Management': 'Grupphantering',
  'Done': 'Klar',
  'If you are done selecting your groups, press Confirm below.\n\nIf you are not done yet, press Left to go back to your categories.':
      'Om du är klar med att välja grupper trycker du på Bekräfta nedan.\n\nOm du inte är klar än trycker du på Vänster för att gå tillbaka till kategorierna.',
  'No categories yet — load a playlist first.':
      'Inga kategorier än. Ladda först en spellista.',
  'Search groups': 'Sök grupper',
  'Countries': 'Länder',
  'Countries and prefixes': 'Länder och prefix',
  '{count} hidden': '{count} dolda',
  'Shown groups': 'Visade grupper',
  'Hidden groups': 'Dolda grupper',
  'No groups here.': 'Inga grupper här.',
  'Hide every group': 'Dölj alla grupper',
  'Then select the countries to keep.': 'Välj sedan de länder du vill behålla.',
  'All hidden. Select the countries to keep.':
      'Alla dolda. Välj de länder du vill behålla.',
  'Found at the start of the group names. Select one to show or hide all its groups at once.':
      'Finns i början av gruppnamnen. Välj ett för att visa eller dölja alla dess grupper på en gång.',
  '1 group': '1 grupp',
  '{count} groups': '{count} grupper',
  '{shown} of {total} shown': '{shown} av {total} visas',
  'Groups without a country': 'Grupper utan land',
  '{shown} of {total} groups': '{shown} av {total} grupper',
  'Show results': 'Visa resultaten',
  'Hide results': 'Dölj resultaten',
  'No groups start with "{query}".': 'Inga grupper börjar med "{query}".',
  'Show All': 'Visa alla',
  'Hide All': 'Dölj alla',
  'Hidden channels': 'Dolda kanaler',
  'No channels are individually hidden. Hide one from its row in the Live TV list.':
      'Inga kanaler är dolda en och en. Dölj en från dess rad i Live-tv-listan.',
  'Unhide': 'Visa igen',
  'Show group': 'Visa grupp',
  'Hide group': 'Dölj grupp',
  'Playlist Manager': 'Spellistehanteraren',
  'Playlist Priority': 'Spellistornas prioritet',
  'Which playlist\'s groups show first, per tab':
      'Vilken spellistas grupper som visas först, per flik',
  'No playlists yet — tap "Add Playlist" above to get started.':
      'Inga spellistor än. Tryck på "Lägg till spellista" ovan för att komma igång.',
  'Delete playlist?': 'Ta bort spellistan?',
  'This removes "{name}"\'s login and cached catalog from this device. Its favorited channels/movies stay in your shared Favorites list, but will no longer play unless you add this playlist back.':
      'Det här tar bort inloggningen och den cachade katalogen för "{name}" från enheten. Dess favoritkanaler och favoritfilmer finns kvar i din gemensamma Favoriter-lista, men spelas inte längre om du inte lägger till spellistan igen.',
  'Delete': 'Ta bort',
  'Add backup server': 'Lägg till reservserver',
  'The full address, exactly like the main one — for example http://backup.example.com:8080':
      'Hela adressen, precis som den för huvudservern, till exempel http://backup.example.com:8080',
  'Server address': 'Serveradress',
  'Add': 'Lägg till',
  'Edit login': 'Ändra inloggning',
  'Delete playlist': 'Ta bort spellista',
  'This Playlist': 'Den här spellistan',
  'Playlist enabled': 'Spellista aktiverad',
  'Frees up this account\'s stream slot for another device — stops playback here immediately, keeps everything else intact.':
      'Frigör kontots strömplats för en annan enhet. Uppspelningen stoppas här direkt och allt annat lämnas orört.',
  'Login Details': 'Inloggningsuppgifter',
  'Server': 'Server',
  'Expires': 'Går ut',
  'Max connections': 'Max antal anslutningar',
  'Backup Servers': 'Reservservrar',
  'None yet. If your provider gave you more than one server address for this same account, add them here and this playlist will try them in order whenever the main one can\'t be reached.':
      'Inga än. Om leverantören gav dig fler än en serveradress för samma konto, lägg till dem här så provar den här spellistan dem i ordning när huvudservern inte kan nås.',
  'Same username and password as above — only the address differs. Tried in order, a few seconds apart, and whichever answers is used first next time.':
      'Samma användarnamn och lösenord som ovan, bara adressen skiljer sig. De provas i ordning, med några sekunders mellanrum, och den som svarar används först nästa gång.',
  'Content Overview': 'Innehållsöversikt',
  'Not loaded yet.': 'Inte laddad än.',
  '{p} live channels · {p2} movie categories · {p3} TV show categories':
      '{p} live-kanaler · {p2} filmkategorier · {p3} serikategorier',
  '{p} live · {p2} movies · {p3} TV shows':
      '{p} live · {p2} filmer · {p3} serier',
  'Last updated: {p}': 'Senast uppdaterad: {p}',
  'Added: {p}': 'Tillagd: {p}',
  'Hidden Channels': 'Dolda kanaler',
  'Hide a group here and it\'s excluded from the background download too, not just the browse tabs.':
      'Dölj en grupp här så utesluts den även från bakgrundsnedladdningen, inte bara från bläddringsflikarna.',
  'Full Catalog Sync': 'Full katalogsynk',
  'Update content every': 'Uppdatera innehåll var',
  '1 day': '1 dag',
  '{d} days': '{d} dagar',
  'A stale sync prompts "Update content now?" on launch instead of running automatically.':
      'En gammal synk ger frågan "Uppdatera innehållet nu?" vid start i stället för att köras automatiskt.',
  'in use': 'används',
  'Remove {server}': 'Ta bort {server}',
  'Which playlist\'s groups show first — set independently for each tab below.':
      'Vilken spellistas grupper som visas först, ställs in separat för varje flik nedan.',
  'Add another enabled playlist to set a priority between them.':
      'Lägg till ytterligare en aktiverad spellista för att ange prioritet mellan dem.',
  'Live TV order': 'Ordning i Live-tv',
  'Movies order': 'Ordning i Filmer',
  'TV Shows order': 'Ordning i Serier',
  'Move up': 'Flytta upp',
  'Move down': 'Flytta ned',
  'Move left': 'Flytta åt vänster',
  'Move right': 'Flytta åt höger',
  'Playlist added': 'Spellistan tillagd',
  'This playlist is disabled on this device — enable it in Settings > Playlist Manager to watch.':
      'Den här spellistan är inaktiverad på den här enheten. Aktivera den i Inställningar > Spellistehanteraren för att titta.',
  'Profiles': 'Profiler',
  'Add Profile': 'Lägg till profil',
  'Rename profile': 'Byt namn på profilen',
  'Delete "{name}"?': 'Ta bort "{name}"?',
  'Their favorites, hidden groups, and watch history are deleted too. This can\'t be undone.':
      'Profilens favoriter, dolda grupper och tittarhistorik tas också bort. Det går inte att ångra.',
  'Switch to another profile before deleting this one':
      'Byt till en annan profil innan du tar bort den här',
  'Delete profile': 'Ta bort profil',
  'This is the active profile': 'Det här är den aktiva profilen',
  'Switch to this profile': 'Byt till den här profilen',
  'Rename': 'Byt namn',
  'What this profile can see': 'Vad den här profilen kan se',
  'Groups — {name}': 'Grupper: {name}',
  'Hidden channels — {name}': 'Dolda kanaler: {name}',
  'For a child — hides every group, including adult content, by default. A parent unhides specific categories per playlist afterward in Group Management. A PIN is required to switch away from this profile or to open Settings while it\'s active.':
      'För ett barn: döljer alla grupper som standard, även vuxeninnehåll. En förälder visar sedan vissa kategorier per spellista i Grupphantering. En kod krävs för att byta från den här profilen eller öppna Inställningar medan den är aktiv.',
  'Create': 'Skapa',
  'Incorrect PIN': 'Fel kod',
  'PINs didn\'t match — try again': 'Koderna stämde inte överens. Försök igen',
  'Enter PIN': 'Ange kod',
  'Confirm PIN': 'Bekräfta koden',
  'Set a PIN': 'Ange en kod',
  'Too many attempts — try again in {p}s':
      'För många försök. Försök igen om {p} s',
  'M3U URL or Xtream Codes login': 'M3U-adress eller Xtream Codes-inloggning',
  'Every playlist: login, groups, enable/disable':
      'Alla spellistor: inloggning, grupper, aktivera/inaktivera',
  'Separate favorites, history & hidden groups per viewer':
      'Separata favoriter, historik och dolda grupper per tittare',
  'Language and history': 'Språk och historik',
  'Language, startup, Multiview and history':
      'Språk, start, Multivy och historik',
  'Theme': 'Tema',
  'Clock, accent color, layout': 'Klocka, accentfärg, layout',
  'Auto-refresh, channel matching & pairing, clear cache':
      'Automatisk uppdatering, kanalmatchning och ihopparning, rensa cache',
  'TMDB (Release Dates)': 'TMDB (utgivningsdatum)',
  'Optional key for sorting by real release date':
      'Valfri nyckel för sortering efter verkligt utgivningsdatum',
  'Download and install the latest release':
      'Ladda ned och installera den senaste versionen',
  'Version —': 'Version -',
  'Version {version}': 'Version {version}',
  'Report any bugs or glitches to noxqcx@gmail.com':
      'Rapportera buggar eller fel till noxqcx@gmail.com',
  'Show clock': 'Visa klocka',
  'Displays the current time in the top bar':
      'Visar aktuell tid i översta raden',
  'Clock in full screen': 'Klocka i helskärm',
  'A small clock in the top-right corner of the full-screen player':
      'En liten klocka i övre högra hörnet av helskärmsspelaren',
  'Theme color': 'Temafärg',
  'Auto picks phone vs TV layout by screen size — force one if your box isn\'t detected correctly.':
      'Auto väljer telefon- eller tv-layout efter skärmstorlek. Tvinga en om din box inte identifieras rätt.',
  'Live TV guide': 'Live-tv-tablå',
  'Timeline shows every channel at once, on a scrollable schedule grid, instead of one channel\'s now/next at a time.':
      'Tidslinjen visar alla kanaler på en gång, i ett rullningsbart schemarutnät, i stället för en kanals nu/nästa åt gången.',
  'Full-screen video behind the guide': 'Helskärmsvideo bakom tablån',
  'The live channel fills the screen behind a see-through guide showing 3 rows':
      'Live-kanalen fyller skärmen bakom en genomskinlig tablå med 3 rader',
  'Auto': 'Auto',
  'Phone': 'Mobil',
  'Timeline': 'Tidslinje',
  'Platinum': 'Platina',
  'Rosé': 'Rosé',
  'Neon Purple': 'Neonlila',
  'Neon Green': 'Neongrön',
  'Aqua': 'Aqua',
  'Red': 'Röd',
  'Blue': 'Blå',
  'Dark / Gold': 'Mörk / Guld',
  'Graphite': 'Grafit',
  'Focus style': 'Markeringsstil',
  'Standard': 'Standard',
  'Quiet': 'Dämpad',
  'How the selected item shows. Quiet: a slight lift with a thin outline and a light tint, no glow or gold ring, and no Refined finish. Just for this profile.':
      'Hur det valda objektet visas. Dämpad: en lätt lyftning med tunn kontur och svag ton, utan sken eller guldring och utan Förfinat utseende. Gäller bara den här profilen.',
  'Cleared — TMDB sorting is now off': 'Rensat. TMDB-sortering är nu av',
  'Saved — key verified with TMDB ✓':
      'Sparat. Nyckeln är verifierad mot TMDB ✓',
  'Saved, but TMDB rejected this key — double-check it\'s correct':
      'Sparat, men TMDB avvisade nyckeln. Kontrollera att den är rätt',
  'What\'s New refreshed from TMDB': 'Nytt har uppdaterats från TMDB',
  'TMDB (The Movie Database) is a free, independent movie and TV database — not your IPTV provider. Adding your own free TMDB key lets VesperTV look up a title\'s actual real-world release date, which powers two things: a "TMDB" sort option on any group\'s "Expand catalog" screen, and a more accurate "What\'s New" row (ordered by real release date instead of just when your provider added the title).':
      'TMDB (The Movie Database) är en gratis, oberoende film- och tv-databas, inte din IPTV-leverantör. Med din egen gratis TMDB-nyckel kan VesperTV slå upp en titels verkliga premiärdatum. Det används till två saker: ett TMDB-alternativ för sortering på en grupps skärm "Utöka katalog" och en mer exakt rad för Nytt (sorterad efter verkligt premiärdatum i stället för när din leverantör lade till titeln).',
  'This is completely optional and free — VesperTV works 100% without it. Without a key, sorting just falls back to whenever your provider added or updated each title, which is still available and works fine on its own.':
      'Det här är helt valfritt och gratis. VesperTV fungerar fullt ut utan det. Utan nyckel sorteras det i stället efter när din leverantör lade till eller uppdaterade varje titel, vilket fortfarande finns och fungerar bra.',
  'To get one: create a free account at themoviedb.org, then generate an API key under Settings > API (choose "Personal use" when asked) and paste it below. VesperTV never collects or shares it — it\'s stored only on this device.':
      'Så här skaffar du en: skapa ett gratis konto på themoviedb.org, skapa sedan en API-nyckel under Settings > API (välj "Personal use" när du får frågan) och klistra in den nedan. VesperTV samlar aldrig in eller delar den. Den sparas bara på den här enheten.',
  'TMDB API Key': 'TMDB API-nyckel',
  'What\'s New only re-checks TMDB about once a week on its own. Use this to force it right now instead of waiting — useful right after saving a key for the first time.':
      'Nytt kontrollerar TMDB bara ungefär en gång i veckan på egen hand. Använd det här för att tvinga fram det direkt i stället för att vänta, bra precis efter att du sparat en nyckel första gången.',
  'Refresh What\'s New Now': 'Uppdatera Nytt nu',
  'This product uses the TMDB API but is not endorsed or certified by TMDB.':
      'Den här produkten använder TMDB:s API men är inte godkänd eller certifierad av TMDB.',
  'No Title': 'Ingen titel',
  'Reconnecting...': 'Återansluter...',
  'Trying another copy: {name}': 'Provar en annan kopia: {name}',
  'Trying to reconnect on backup servers ({p}/{candidates})...':
      'Försöker återansluta via reservservrar ({p}/{candidates})...',
  'Finding live channels... ({p} found)': 'Söker live-kanaler... ({p} hittade)',
  'Finding movies... ({p} found)': 'Söker filmer... ({p} hittade)',
  'Finding TV shows... ({p} found)': 'Söker serier... ({p} hittade)',
  'Connecting to {label} ({p}/{candidates})...':
      'Ansluter till {label} ({p}/{candidates})...',
  'Connected to {label}': 'Ansluten till {label}',
  'Connecting to {label} ({p}/{candidates})... failed':
      'Ansluter till {label} ({p}/{candidates})... misslyckades',
  'Finding live channels...': 'Söker live-kanaler...',
  'Finding live channels... ({loadedLive} found)':
      'Söker live-kanaler... ({loadedLive} hittade)',
  'Finding movie categories...': 'Söker filmkategorier...',
  'Finding movies... ({vodCategories} categories found)':
      'Söker filmer... ({vodCategories} kategorier hittade)',
  'Finding TV show categories...': 'Söker seriekategorier...',
  'Finding TV shows... ({seriesCategories} categories found)':
      'Söker serier... ({seriesCategories} kategorier hittade)',
  'Loading full catalog in the background — {p}':
      'Laddar hela katalogen i bakgrunden: {p}',
  'Ready': 'Klar',
  '{done}/{total} categories': '{done}/{total} kategorier',
  'Failed to load EPG (HTTP {code})':
      'Det gick inte att ladda EPG (HTTP {code})',
  'Failed to load playlist from {host} (HTTP {code})':
      'Det gick inte att ladda spellistan från {host} (HTTP {code})',
  'Xtream request to {server} failed: {action} (HTTP {code})':
      'Xtream-förfrågan till {server} misslyckades: {action} (HTTP {code})',
  'Main': 'Huvud',
  '{h}h ': '{h} tim ',
  'Unpin': 'Lossa',
  'Pin as favorite': 'Fäst som favorit',
  'Next: {p}': 'Nästa: {p}',
  'NOW: {title} ({p}-{p2})': 'NU: {title} ({p}-{p2})',
  'NEXT: {title} ({p})': 'NÄSTA: {title} ({p})',
  'Hold ': 'Håll in ',
  ' to resume': ' för att fortsätta',
  'Expand sidebar': 'Visa sidomeny',
  'Collapse sidebar': 'Dölj sidomeny',
  'Pinned channels': 'Fästa kanaler',
  'League manager': 'Ligahantering',
  'Your leagues': 'Dina ligor',
  'League bank': 'Ligabank',
  'Every league is added.': 'Alla ligor är tillagda.',
  'Added · hold to send back': 'Tillagd · håll in för att skicka tillbaka',
  '{name} is back in the league bank': '{name} ligger tillbaka i ligabanken',
  'England': 'England',
  'Spain': 'Spanien',
  'Germany': 'Tyskland',
  'Italy': 'Italien',
  'France': 'Frankrike',
  'Europe': 'Europa',
  'Cups': 'Cuper',
  'Americas': 'Amerika',
  'World': 'Världen',
  'Women': 'Damer',
  'Basketball': 'Basket',
  'Hockey': 'Hockey',
  'Baseball': 'Baseboll',
  'Other': 'Övrigt',
  'Golf': 'Golf',
  'Tennis': 'Tennis',
  'Rugby': 'Rugby',
  'Cricket': 'Cricket',
  'Darts': 'Dart',
  'Fighting': 'Kampsport',
  'Motorsport': 'Motorsport',
  'Always for {name}': 'Alltid för {name}',
  'Best for a channel that carries the whole series':
      'Bäst för en kanal som sänder hela serien',
  'Next game: {date}': 'Nästa match: {date}',
  'No upcoming games listed yet for this league.':
      'Inga kommande matcher är listade för den här ligan ännu.',
  'Transfer to another device': 'Överför till en annan enhet',
  'Copy all of your data to another device':
      'Kopiera alla dina data till en annan enhet',
  'Copies your playlists, favorites, hidden groups, profiles, watch progress, {tab} (leagues, favourite league, My Teams) and settings to another device. On the same Wi-Fi it goes straight across; anywhere else it goes through an encrypted upload only the code can open. Channels, movies and the guide download again on the new device.':
      'Kopierar dina spellistor, favoriter, dolda grupper, profiler, tittarframsteg, {tab} (ligor, favoritliga, Mina lag) och inställningar till en annan enhet. På samma Wi-Fi går det direkt. Annars går det via en krypterad uppladdning som bara koden kan öppna. Kanaler, filmer och tablån laddas ned igen på den nya enheten.',
  'This setup is too big to upload. Use the same-Wi-Fi transfer instead.':
      'Den här inställningen är för stor för att laddas upp. Använd överföring över samma Wi-Fi i stället.',
  'Couldn\'t reach the VesperTV transfer server. Check this device\'s internet connection and try again.':
      'Det gick inte att nå VesperTV:s överföringsserver. Kontrollera enhetens internetanslutning och försök igen.',
  '{n} hour': '{n} timme',
  '{n} hours': '{n} timmar',
  '{n} day': '{n} dag',
  '{n} days': '{n} dagar',
  'Your setup is encrypted on this device and uploaded. Any device that enters the code can copy it until it expires — even with this device turned off. How long should it stay available?':
      'Din inställning krypteras på den här enheten och laddas upp. Alla enheter som anger koden kan kopiera den tills den löper ut, även om den här enheten är avstängd. Hur länge ska den vara tillgänglig?',
  'Encrypting and uploading…': 'Krypterar och laddar upp…',
  'Works on any network until {time}': 'Fungerar i alla nätverk till {time}',
  'Anyone with this code can copy your setup, playlist logins included. Changes made after this upload aren\'t in it — upload again to update it.':
      'Alla som har den här koden kan kopiera din inställning, inklusive inloggningar till spellistor. Ändringar som görs efter den här uppladdningen finns inte med. Ladda upp igen för att uppdatera.',
  'Upload again': 'Ladda upp igen',
  'Delete now': 'Ta bort nu',
  'Nothing was found for that code. Check it — the upload may also have expired or been deleted.':
      'Inget hittades för den koden. Kontrollera den. Uppladdningen kan också ha gått ut eller tagits bort.',
  '9 digits on the same Wi-Fi, 16 digits over the internet':
      '9 siffror på samma Wi-Fi, 16 siffror över internet',
  '24-hour clock': '24-timmarsklocka',
  'Times show as 21:30': 'Tiden visas som 21:30',
  'Times show as 9:30 PM': 'Tiden visas som 9:30 PM',
  'Welcome back, legend': 'Välkommen tillbaka, legend',
  'No favourites yet. Hold Select on a poster or a group to add one.':
      'Inga favoriter ännu. Håll in OK på en affisch eller en grupp för att lägga till en.',
  'Rotate': 'Rotera',
  'You have great taste': 'Du har bra smak',
  'Looking sharp today': 'Du ser fräsch ut i dag',
  'You make this place better': 'Du gör det här stället bättre',
  'Hey superstar': 'Hej superstjärna',
  'You deserve this break': 'Du förtjänar den här pausen',
  'You\'re doing amazing': 'Du gör det fantastiskt',
  'Hello, wonderful you': 'Hej, underbara du',
  'Smart choice, as always': 'Smart val, som alltid',
  'You light up the room': 'Du lyser upp rummet',
  'Keep shining, you\'ve got this': 'Fortsätt skina, du fixar det',
  'You earned some fun today': 'Du har förtjänat lite skoj i dag',
  'The world is better with you in it': 'Världen är bättre med dig i den',
  'Hey champ, welcome in': 'Hej mästaren, välkommen in',
  'Send from this device': 'Skicka från den här enheten',
  'Shows a code to enter on the other device':
      'Visar en kod att ange på den andra enheten',
  'Both devices on the same Wi-Fi?': 'Är båda enheterna på samma Wi-Fi?',
  'Send directly, without uploading': 'Skicka direkt, utan uppladdning',
  'Receive on this device': 'Ta emot på den här enheten',
  'Replaces this device\'s setup with the other one\'s':
      'Ersätter den här enhetens inställning med den andra enhetens',
  'This device isn\'t on a Wi-Fi or wired home network.':
      'Den här enheten är inte ansluten till ett Wi-Fi eller ett trådbundet hemnätverk.',
  'Sent! Finish on the other device.': 'Skickat! Slutför på den andra enheten.',
  'This code has expired. Go back and start again.':
      'Koden har gått ut. Gå tillbaka och börja om.',
  'On the other device, open Settings > Backup & devices > Transfer to another device > Receive, and enter:':
      'Öppna Inställningar > Kopiering och enheter > Överför till en annan enhet > Ta emot på den andra enheten och ange:',
  'This device: {address} · the code works once, for 10 minutes':
      'Den här enheten: {address} · koden fungerar en gång, i 10 minuter',
  'Couldn\'t find the other device. Check the code, and that both devices are on the same Wi-Fi with the code still showing.':
      'Det gick inte att hitta den andra enheten. Kontrollera koden och att båda enheterna är på samma Wi-Fi och att koden fortfarande visas.',
  'That code isn\'t right. Check it on the other device.':
      'Koden stämmer inte. Kontrollera den på den andra enheten.',
  'That code has expired or was already used. Start again on the other device.':
      'Koden har gått ut eller redan använts. Börja om på den andra enheten.',
  'The transfer didn\'t go through. Try again.':
      'Överföringen gick inte igenom. Försök igen.',
  'Transfer complete': 'Överföringen är klar',
  '{app} will close now. Open it again to load your playlists.':
      '{app} stängs nu. Öppna den igen för att ladda dina spellistor.',
  'Enter the code shown on the other device':
      'Ange koden som visas på den andra enheten',
  'Ready to copy': 'Redo att kopiera',
  '{playlists} playlists · {profiles} profiles · {favorites} favorites':
      '{playlists} spellistor · {profiles} profiler · {favorites} favoriter',
  'This replaces the playlists, favorites and settings on this device.':
      'Detta ersätter spellistor, favoriter och inställningar på den här enheten.',
  'Replace my data': 'Ersätt mina data',
  'Enter the address shown under the code on the other device (This device: …)':
      'Ange adressen som visas under koden på den andra enheten (Den här enheten: …)',
  'Code: {code}': 'Kod: {code}',
  'Type the address instead': 'Skriv adressen i stället',
  '{n} playlist': '{n} spellista',
  '{n} playlists': '{n} spellistor',
  '{n} profile': '{n} profil',
  '{n} profiles': '{n} profiler',
  '{n} favorite': '{n} favorit',
  '{n} favorites': '{n} favoriter',
  'Clear favourites?': 'Rensa favoriter?',
  'Removes every starred item and favourite group from this tab\'s Favourites.':
      'Tar bort alla stjärnmärkta objekt och favoritgrupper från den här flikens Favoriter.',
  'Favourites cleared.': 'Favoriterna är rensade.',
  'Delete watched history?': 'Ta bort sedd historik?',
  'Removes the History list of live channels.':
      'Tar bort historiklistan över live-kanaler.',
  'Watched history deleted.': 'Sedd historik har tagits bort.',
  'NFL RedZone channel': 'NFL RedZone-kanal',
  'Resume {code}': 'Fortsätt {code}',
  'Play {code}': 'Spela {code}',
  '{n} seasons': '{n} säsonger',
  '{n} episodes': '{n} avsnitt',
  '1 episode': '1 avsnitt',
  '{m} min': '{m} min',
  '{h} h {m} min': '{h} tim {m} min',
  'Episode {n}': 'Avsnitt {n}',
  'Watched': 'Sedd',
  'More': 'Mer',
  'Watching': 'Tittar',
  'Marked as watched': 'Markerad som sedd',
  'Marked as unwatched': 'Markerad som osedd',
  'Hold to mark as watched': 'Håll in för att markera som sedd',
  'Hold to mark as unwatched': 'Håll in för att markera som osedd',
  'Cast: {names}': 'Skådespelare: {names}',
  'Director: {names}': 'Regi: {names}',
  'Specials': 'Specialavsnitt',
  'Movie and TV artwork and data may come from TMDB (The Movie Database).':
      'Bilder och data för film och tv kan komma från TMDB (The Movie Database).',
  '{appName} {version} is available': '{appName} {version} finns',
  'What\'s new:': 'Nyheter:',
  'A new version is ready to install.':
      'En ny version är redo att installeras.',
  'Skip this version': 'Hoppa över den här versionen',
  'Later': 'Senare',
  'See all · stats': 'Visa alla · statistik',
  'Live games': 'Pågående matcher',
  'Click a game for its stats': 'Välj en match för dess statistik',
  'No games are live right now': 'Inga matcher pågår just nu',
  'RED ZONE': 'RED ZONE',
  'No channel': 'Ingen kanal',
  'Watch on {channel}': 'Titta på {channel}',
  'No channel found. Hold OK on the game in {tab} to pick one.':
      'Ingen kanal hittades. Håll in OK på matchen i {tab} för att välja en.',
  '▲▼ scroll · Back closes': '▲▼ bläddra · Bakåt stänger',
  'Passing': 'Pass',
  'Rushing': 'Löpningar',
  'Receiving': 'Mottagningar',
  'Defense': 'Försvar',
  'Kicking': 'Sparkar',
  'Forwards': 'Anfallare',
  'Defensemen': 'Backar',
  'Goalies': 'Målvakter',
  'Batting': 'Slag',
  'Pitching': 'Kast',
  'Players': 'Spelare',
  'No stats for this game yet.': 'Ingen statistik för den här matchen ännu.',
  'No stats for tennis matches.': 'Ingen statistik för tennismatcher.',
  'Top performers': 'Bästa spelare',
  'Injuries': 'Skador',
  'Goals': 'Mål',
  'pen.': 'utv.',
  'Team stats': 'Lagstatistik',
  'OK = stats · hold OK = channels · ▶❚❚ = watch':
      'OK = statistik · håll in OK = kanaler · ▶❚❚ = titta',
  '{channel} · full screen': '{channel} · helskärm',
  'Add a source': 'Lägg till en källa',
  'Couldn\'t load the catalog: {error}':
      'Det gick inte att ladda katalogen: {error}',
  'Couldn\'t reach that link.': 'Det gick inte att nå den länken.',
  'This link failed at the provider. Choose another stream.':
      'Länken misslyckades hos leverantören. Välj en annan ström.',
  'Menu': 'Meny',
  'No playable stream for this title.':
      'Ingen spelbar ström för den här titeln.',
  'No sources yet.': 'Inga källor ännu.',
  'None of your sources has TV shows.': 'Ingen av dina källor har serier.',
  'None of your sources has movies.': 'Ingen av dina källor har filmer.',
  'Nothing here yet.': 'Inget här ännu.',
  'Refresh': 'Uppdatera',
  'Source link (ends with manifest.json)': 'Källänk (slutar med manifest.json)',
  'That source is already in the list.': 'Den källan finns redan i listan.',
  'This source lists no episodes for this show.':
      'Den här källan listar inga avsnitt för den här serien.',
  'VesperTV ships no sources. The titles you open are requested from the source you added; nothing else is shared.':
      'VesperTV levereras utan källor. Titlarna du öppnar hämtas från källan du lade till. Inget annat delas.',
  'Your sources': 'Dina källor',
  '{n} TV show catalogs': '{n} serie-kataloger',
  '{n} movie catalogs': '{n} film-kataloger',
  'Check the link here, then press Add.':
      'Kontrollera länken här och tryck sedan på Lägg till.',
  'Hide Movies': 'Dölj filmer',
  'Hide TV Shows': 'Dölj serier',
  'Hide What\'s New': 'Dölj Nytt',
  'Hide Recordings': 'Dölj inspelningar',
  'Typing a key with a remote is painful. Scan this code with your phone camera and paste the key there — it appears here for you to check and save.':
      'Det är jobbigt att skriva en nyckel med fjärren. Skanna koden med mobilkameran och klistra in nyckeln där. Den visas sedan här så att du kan kontrollera och spara den.',
  'Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and save.':
      'Det är jobbigt att skriva en lång länk med fjärren. Skanna koden med mobilkameran och klistra in länken där. Den visas sedan här så att du kan kontrollera och spara den.',
  'Paste the key and tap Send to TV.':
      'Klistra in nyckeln och tryck på Skicka till tv.',
  'Check it here, then press Save.':
      'Kontrollera här och tryck sedan på Spara.',
  'Paste the link and tap Send to TV.':
      'Klistra in länken och tryck på Skicka till tv.',
  'Removes the Movies tab and movie search results.':
      'Tar bort fliken Filmer och filmer i sökresultaten.',
  'Removes the TV Shows tab and show search results.':
      'Tar bort fliken Serier och serier i sökresultaten.',
  'Removes What\'s New from Movies and TV Shows: they open on All.':
      'Tar bort Nytt från Filmer och Serier, som då öppnas på Alla.',
  'Removes the Recordings tab.': 'Tar bort fliken Inspelningar.',
  'Typing a long link with a remote is painful. Scan this code with your phone camera and paste the link there — it appears here for you to check and add.':
      'Det är jobbigt att skriva en lång länk med fjärren. Skanna koden med mobilkameran och klistra in länken där. Den visas sedan här så att du kan kontrollera och lägga till den.',
  'Popular': 'Populärt',
  'New': 'Nytt',
  'Featured': 'Utvalt',
  'Search movies': 'Sök filmer',
  'Search TV shows': 'Sök serier',
  'Title': 'Titel',
  'Searching…': 'Söker…',
  'Clear search': 'Rensa sökning',
  'Results for "{query}"': 'Resultat för "{query}"',
  'No results for "{query}"': 'Inga resultat för "{query}"',
  'Choose a stream': 'Välj en ström',
  'Couldn\'t replay the stream you picked. Choose one to resume.':
      'Det gick inte att spela upp strömmen du valde igen. Välj en för att fortsätta.',
  'Stream {n}': 'Ström {n}',
  'Watch tracking powered by Trakt and Simkl; VesperTV is not affiliated with or endorsed by either.':
      'Tittarspårning drivs av Trakt och Simkl. VesperTV har ingen koppling till någon av dem och stöds inte av dem.',
  'Sports scores, schedules and standings come from ESPN\'s and TheSportsDB\'s public data; VesperTV is not affiliated with or endorsed by either.':
      'Sportresultat, scheman och tabeller kommer från ESPN:s och TheSportsDB:s öppna data. VesperTV har ingen koppling till någon av dem och stöds inte av dem.',
  'Powered by Trakt (trakt.tv) and Simkl (simkl.com).':
      'Drivs av Trakt (trakt.tv) och Simkl (simkl.com).',
  'VesperTV is not affiliated with or endorsed by Trakt or Simkl.':
      'VesperTV har ingen koppling till Trakt eller Simkl och stöds inte av dem.',
  'Sports data from ESPN and TheSportsDB, skip intro timings from IntroDB. VesperTV is not affiliated with or endorsed by them, or by any league or team shown.':
      'Sportdata från ESPN och TheSportsDB, tider för hoppa över intro från IntroDB. VesperTV har ingen koppling till dem, eller till någon liga eller något lag som visas, och stöds inte av dem.',
  'The scores provider asked us to slow down. Scores will be back in a few minutes.':
      'Resultatleverantören bad oss ta det lugnare. Resultaten är tillbaka om några minuter.',
  'ESPN refused this connection. VPNs are often blocked: try another VPN server or turn the VPN off.':
      'ESPN nekade den här anslutningen. VPN blockeras ofta: prova en annan VPN-server eller stäng av VPN.',
  'ESPN refused the Sports helper too: in your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).':
      'ESPN nekade även Sporthjälpen: lämna VesperTV Sports helper utanför VPN i din VPN-app (split tunneling).',
  'ESPN refused this connection. VPNs are often blocked: try another VPN server, turn the VPN off, or add the Sports helper (Settings > Sports Trak) and leave it out of the VPN.':
      'ESPN nekade den här anslutningen. VPN blockeras ofta: prova en annan VPN-server, stäng av VPN eller lägg till Sporthjälpen (Inställningar > Sports Trak) och lämna den utanför VPN.',
  'Scores with a VPN': 'Resultat med VPN',
  'Sports helper installed': 'Sporthjälpen är installerad',
  'Add the Sports helper': 'Lägg till Sporthjälpen',
  'ESPN, where Sports Trak gets its scores, refuses most VPN servers. The free Sports helper is a small separate app: leave it out of your VPN (split tunneling) and Sports Trak\'s score requests skip the VPN, while VesperTV and your channels stay in it. It only fetches scores, only for VesperTV.':
      'ESPN, där Sports Trak hämtar sina resultat, nekar de flesta VPN-servrar. Den kostnadsfria Sporthjälpen är en liten separat app: lämna den utanför ditt VPN (split tunneling) så går Sports Traks resultatförfrågningar förbi VPN, medan VesperTV och dina kanaler stannar kvar i det. Den hämtar bara resultat, och bara åt VesperTV.',
  'Leave it out of your VPN': 'Lämna den utanför ditt VPN',
  'The Sports helper is installed. In your VPN app, leave VesperTV Sports helper out of the VPN (split tunneling).':
      'Sporthjälpen är installerad. Lämna VesperTV Sports helper utanför VPN i din VPN-app (split tunneling).',
  'Trakt & Simkl': 'Trakt och Simkl',
  'Track what you watch, lists in the Media Hub':
      'Spåra vad du tittar på, listor i Media Hub',
  'Connected as {name} — press OK to disconnect':
      'Ansluten som {name}. Tryck på OK för att koppla från',
  'Not available in this build yet': 'Finns inte i den här versionen ännu',
  'Connect a watch tracker: what you watch in the Media Hub is marked as watched on your account, and your lists show up as Media Hub rows. Nothing is sent unless you connect an account.':
      'Anslut en tittarspårare: det du tittar på i Media Hub markeras som sett på ditt konto, och dina listor visas som rader i Media Hub. Inget skickas om du inte ansluter ett konto.',
  'Watchlist and trending rows, scrobbling':
      'Tittalista, trendande rader och scrobbling',
  'Watching and plan-to-watch rows, scrobbling':
      'Rader för pågående och planerade titlar samt scrobbling',
  'Titles from your lists play through your stream add-ons (Media Hub sources), by IMDb id. Only titles with an IMDb id are reported.':
      'Titlar från dina listor spelas via dina ström-tillägg (Media Hub-källor), med IMDb-id. Bara titlar med IMDb-id rapporteras.',
  '{name} connected.': '{name} är ansluten.',
  'Disconnect {name}?': 'Koppla från {name}?',
  'Its rows leave the Media Hub and plays are no longer reported. Your account itself is untouched.':
      'Dess rader försvinner från Media Hub och uppspelningar rapporteras inte längre. Själva kontot påverkas inte.',
  'Disconnect': 'Koppla från',
  'Couldn\'t reach {name}. Check the connection.':
      'Det gick inte att nå {name}. Kontrollera anslutningen.',
  'The code expired. Try again.': 'Koden har gått ut. Försök igen.',
  'Sign-in was not completed. Try again.':
      'Inloggningen slutfördes inte. Försök igen.',
  'Connect {name}': 'Anslut {name}',
  'On your phone or computer, open': 'Öppna på mobilen eller datorn',
  'and enter this code:': 'och ange den här koden:',
  'Waiting for you to approve…': 'Väntar på att du godkänner…',
  'Try again': 'Försök igen',
  'Trakt watchlist': 'Trakt-tittalista',
  'Trending on Trakt': 'Trendar på Trakt',
  'Watching on Simkl': 'Tittar på Simkl',
  'Simkl plan to watch': 'Simkl vill titta',
  '{n} channels': '{n} kanaler',
  'No live games on your channels right now':
      'Inga pågående matcher på dina kanaler just nu',
  'Connect Jellyfin / Emby': 'Anslut Jellyfin / Emby',
  'User name': 'Användarnamn',
  'Connect': 'Anslut',
  'Enter the server address and your user name.':
      'Ange serveradressen och ditt användarnamn.',
  'Wrong user name or password.': 'Fel användarnamn eller lösenord.',
  'This account has no movie or TV library.':
      'Det här kontot har inget film- eller tv-bibliotek.',
  'Couldn\'t find a Jellyfin or Emby server at that address.':
      'Det gick inte att hitta någon Jellyfin- eller Emby-server på den adressen.',
  'Sign in to your own Jellyfin or Emby server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server (no transcoding).':
      'Logga in på din egen Jellyfin- eller Emby-server: dess film- och tv-bibliotek visas i Media Hub. Filerna spelas som de är lagrade på servern (ingen omkodning).',
  'Your password is only sent to your server. VesperTV keeps the sign-in token the server gives back, not the password.':
      'Ditt lösenord skickas bara till din server. VesperTV sparar inloggningstoken som servern ger tillbaka, inte lösenordet.',
  'Media Hub': 'Media Hub',
  'Media Hub sources': 'Media Hub-källor',
  'Add-on sources for the Media Hub tab': 'Tilläggskällor för fliken Media Hub',
  'Clear Media Hub?': 'Rensa Media Hub?',
  'Clear Media Hub': 'Rensa Media Hub',
  'Media Hub cleared.': 'Media Hub är rensat.',
  'Include Media Hub tab data': 'Ta med data för fliken Media Hub',
  'Media Hub sources and their watch progress are sent too':
      'Media Hub-källor och deras tittarframsteg skickas också',
  'The other device keeps its own Media Hub sources':
      'Den andra enheten behåller sina egna Media Hub-källor',
  'Add a source to browse films and series. Any source that follows the catalog/stream add-on format works.':
      'Lägg till en källa för att bläddra bland filmer och serier. Alla källor som följer tilläggsformatet katalog/ström fungerar.',
  'That link isn\'t a Media Hub source (it needs movie or series streams).':
      'Den länken är ingen Media Hub-källa (den måste ha film- eller serieströmmar).',
  'Removes every Media Hub source and its saved catalog from this device.':
      'Tar bort alla Media Hub-källor och deras sparade kataloger från den här enheten.',
  'Hide Media Hub': 'Dölj Media Hub',
  'Removes the Media Hub tab.': 'Tar bort fliken Media Hub.',
  'Hide Multiview': 'Dölj multivy',
  'Removes the Multiview row and the player\'s Open in Multiview button.':
      'Tar bort raden Multivy och knappen Öppna i multivy i spelaren.',
  'Genre': 'Genre',
  'All genres': 'Alla genrer',
  'genre.Action': 'Action',
  'genre.Adventure': 'Äventyr',
  'genre.Animation': 'Animation',
  'genre.Biography': 'Biografi',
  'genre.Comedy': 'Komedi',
  'genre.Crime': 'Kriminal',
  'genre.Documentary': 'Dokumentär',
  'genre.Drama': 'Drama',
  'genre.Family': 'Familj',
  'genre.Fantasy': 'Fantasy',
  'genre.History': 'Historia',
  'genre.Horror': 'Skräck',
  'genre.Mystery': 'Mysterium',
  'genre.Romance': 'Romantik',
  'genre.Sci-Fi': 'Science fiction',
  'genre.Sport': 'Sport',
  'genre.Thriller': 'Thriller',
  'genre.War': 'Krig',
  'genre.Western': 'Western',
  'genre.Reality-TV': 'Reality',
  'genre.Talk-Show': 'Pratshow',
  'genre.Game-Show': 'Tävlingsprogram',
  'OK: show/hide or add · Hold OK: favourite league, or send an added league back to the bank':
      'OK: visa/dölj eller lägg till · Håll in OK: favoritliga, eller skicka tillbaka en tillagd liga till banken',
  'Make favourite league': 'Gör till favoritliga',
  'Remove from favourite': 'Ta bort som favorit',
  '{tab} opens on it and its games come first in Live now':
      '{tab} öppnas på den och dess matcher kommer först i Pågår nu',
  'Send back to the league bank': 'Skicka tillbaka till ligabanken',
  'Favourite league': 'Favoritliga',
  '◀ ▶ tabs  ·  OK to watch  ·  Hold OK for stats  ·  Back to close':
      '◀ ▶ flikar  ·  OK för att titta  ·  Håll in OK för statistik  ·  Bakåt för att stänga',
  'Click the game again or Enter: full screen  ·  Esc: stop':
      'Klicka på matchen igen eller tryck Enter: helskärm  ·  Esc: stoppa',
  'Click again: watch here  ·  Hold: pick the channel':
      'Klicka igen: titta här  ·  Håll in: välj kanal',
  'Movie genres': 'Filmgenrer',
  'TV show genres': 'Seriegenrer',
  'Recently watched': 'Nyligen sett',
  'Clear recent searches': 'Rensa senaste sökningar',
  'Data pool': 'Datapool',
  'Data pool display': 'Visning av datapool',
  'Press OK while a live channel plays to open a second card under the channel info with the stream\'s details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.':
      'Tryck på OK medan en live-kanal spelas för att öppna ett andra kort under kanalinfon med strömmens detaljer: upplösning, bildfrekvens, kodekar, bithastighet, kvalitetsvarianter, ljudspår, buffert och HDR. Av: OK visar bara kanalinfon.',
  'Reading the stream…': 'Läser strömmen…',
  'Video': 'Video',
  'Video bitrate': 'Videobitrate',
  'Picture': 'Bild',
  'Quality variants': 'Kvalitetsvarianter',
  'One (not adaptive)': 'En (inte adaptiv)',
  'Audio': 'Ljud',
  'Audio tracks': 'Ljudspår',
  'Stream': 'Ström',
  'Buffered': 'Buffrat',
  '{seconds} s': '{seconds} s',
  'State': 'Status',
  'Buffering…': 'Buffrar…',
  'Playing for {time}': 'Spelat i {time}',
  'Paused': 'Pausad',
  'Device HDR': 'Enhetens HDR',
  'Not reported by the stream': 'Anges inte av strömmen',
  'Mono': 'Mono',
  'Stereo': 'Stereo',
  'Direct stream': 'Direktström',
  'Yes': 'Ja',
  'No': 'Nej',
  'Stream bitrate': 'Strömmens bithastighet',
  'Declared bitrate': 'Angiven bithastighet',
  'Dropped frames': 'Tappade bildrutor',
  '(measured)': '(uppmätt)',
  'Measuring…': 'Mäter…',
  'Playlists & guide': 'Spellistor och tablå',
  'Your playlists and their logins, the TV guide (EPG) and the viewer profiles.':
      'Dina spellistor och inloggningar, tv-tablån (EPG) och tittarprofilerna.',
  'Everything the Media Hub uses: its add-on sources, online subtitles, Trakt & Simkl watch tracking and the optional TMDB key.':
      'Allt som Media Hub använder: tilläggskällor, undertext online, tittarspårning med Trakt och Simkl och den valfria TMDB-nyckeln.',
  'Interface': 'Gränssnitt',
  'How the app looks and what it shows: theme, tabs, matching the TV\'s frame rate, the player\'s extras and reminders.':
      'Hur appen ser ut och vad den visar: tema, flikar, anpassning till tv:ns bildfrekvens, spelarens extrafunktioner och påminnelser.',
  'Hide Movies, TV Shows, Media Hub, Recordings or Multiview':
      'Dölj Filmer, Serier, Media Hub, Inspelningar eller Multivy',
  'Fixes for the picture on some Fire TV sticks':
      'Korrigeringar för bilden på vissa Fire TV-stickor',
  'Dolby Atmos to your soundbar or receiver':
      'Dolby Atmos till din soundbar eller receiver',
  'Surround passthrough (Dolby Atmos)':
      'Skicka surroundljud vidare (Dolby Atmos)',
  'Sends Dolby Digital, Dolby Atmos and DTS sound to your soundbar or receiver untouched (HDMI passthrough), so it can play Atmos. Off: this device turns that sound into plain stereo/5.1 first, so Atmos is lost. While on, the volume of that sound is set on your TV or receiver only, and if you hear nothing on a channel, turn this off. Multiview always uses plain sound (passthrough there kept muted screens playing). Applies from the next channel.':
      'Skickar Dolby Digital-, Dolby Atmos- och DTS-ljud orört till din soundbar eller receiver (HDMI-passthrough) så att den kan spela Atmos. Av: den här enheten gör först om ljudet till vanlig stereo/5.1, så Atmos går förlorat. När det är på ställs volymen för det ljudet bara in på tv:n eller receivern, och om du inte hör något på en kanal, stäng av det här. Multivy använder alltid vanligt ljud (med passthrough där blev tysta skärmar kvar). Gäller från nästa kanal.',
  'Stream details when you press OK on a channel':
      'Strömdetaljer när du trycker på OK på en kanal',
  'One list for every playlist, or one per playlist':
      'En lista för alla spellistor, eller en per spellista',
  'The connections tip when opening Multiview':
      'Anslutningstipset när du öppnar Multivy',
  'The "Hold > to resume" pill': 'Pillret "Håll in > för att fortsätta"',
  'Language and clock, what plays when the app starts, Fast startup, and clearing your history.':
      'Språk och klocka, vad som spelas när appen startar, Snabbstart och rensning av historiken.',
  'App language and 24-hour clock': 'Appspråk och 24-timmarsklocka',
  'Resume the last channel, Fast startup':
      'Återuppta senaste kanalen, Snabbstart',
  'Clear searches, channels, Continue Watching':
      'Rensa sökningar, kanaler, Fortsätt titta',
  'Device & data': 'Enhet och data',
  'Move your whole setup to another device, keep a backup of it, and update VesperTV.':
      'Flytta hela din inställning till en annan enhet, ta en säkerhetskopia av den och uppdatera VesperTV.',
  'Move to group…': 'Flytta till grupp…',
  'Move {name} to': 'Flytta {name} till',
  'New group…': 'Ny grupp…',
  'Back to {group}': 'Tillbaka till {group}',
  'New group': 'Ny grupp',
  'Group name': 'Gruppnamn',
  '{name} is now in {group}': '{name} finns nu i {group}',
  'Delete this group': 'Ta bort den här gruppen',
  '{group} deleted. Its channels are back in their groups.':
      '{group} har tagits bort. Dess kanaler finns tillbaka i sina grupper.',
  'Press Back to use the app now. Movies and TV Shows keep updating behind it.':
      'Tryck på Bakåt för att använda appen nu. Filmer och Serier fortsätter uppdateras i bakgrunden.',
  'Update while VesperTV is closed': 'Uppdatera medan VesperTV är stängd',
  'The guide and your playlists update on their usual schedule even when the app is closed, so they are ready when you open it. Some boxes pause this in standby. Also while VesperTV stays on screen with nobody using it: never while something plays, records or V-Musik plays, or for 30 minutes after the remote.':
      'Tablån och dina spellistor uppdateras enligt vanligt schema även när appen är stängd, så de är klara när du öppnar den. Vissa boxar pausar detta i viloläge. Det sker också medan VesperTV står på skärmen utan att någon använder den: aldrig medan något spelas eller spelas in, eller medan V-Musik spelas, och inte under 30 minuter efter senaste fjärrtryck.',
  'Update in the background': 'Uppdatera i bakgrunden',
  'When a content update is due, open on Live TV right away and update Movies and TV Shows behind it. They fill in over the next few minutes, and the remote can feel slower until it finishes. Applies from the next start.':
      'När en innehållsuppdatering är på gång öppnas Live-tv direkt och Filmer och Serier uppdateras i bakgrunden. De fylls på under de närmaste minuterna, och fjärren kan kännas långsammare tills det är klart. Gäller från nästa start.',
  'Fast startup': 'Snabbstart',
  'Ask before exiting': 'Fråga innan appen stängs',
  'Back on the first screen asks before leaving, so one Back too many doesn\'t close the app.':
      'Bakåt på första skärmen frågar innan du lämnar, så att ett Bakåt för mycket inte stänger appen.',
  'Menu on the first screen shows a hint, and a second Menu goes to the Apple TV Home screen, so one Menu too many doesn\'t close the app.':
      'Meny på första skärmen visar ett tips, och en andra Meny går till Apple TV:s startskärm, så att ett Meny för mycket inte stänger appen.',
  'Opens the app without waiting for Movies and TV Shows to load; they fill in a few seconds later. For fast devices — leave it off on an older box if the app closes by itself right after starting. Applies from the next start.':
      'Öppnar appen utan att vänta på att Filmer och Serier ska laddas. De fylls på några sekunder senare. För snabba enheter: låt det vara av på en äldre box om appen stängs av sig själv direkt efter start. Gäller från nästa start.',
  '{group} created. Hold OK on a channel > Move to group… to add channels.':
      '{group} har skapats. Håll in OK på en kanal > Flytta till grupp… för att lägga till kanaler.',
  'Remove from {group}': 'Ta bort från {group}',
  'Send log': 'Skicka logg',
  'Send the app\'s log to the developer': 'Skicka appens logg till utvecklaren',
  'Sending...': 'Skickar...',
  'Send again': 'Skicka igen',
  'Log sent. Your code:': 'Loggen är skickad. Din kod:',
  'Mention this code on Reddit or Discord with what happened, so the developer can find your log.':
      'Ange den här koden på Reddit eller Discord tillsammans med vad som hände, så att utvecklaren kan hitta din logg.',
  'Something not working? Send the app\'s log to the VesperTV developer. It holds what the app did recently (this session and the last one) and your device model, nothing else.':
      'Fungerar något inte? Skicka appens logg till VesperTV:s utvecklare. Den innehåller vad appen gjort nyligen (den här sessionen och den förra) och din enhetsmodell, inget annat.',
  'Server addresses, user names, passwords and other private details are removed before sending.':
      'Serveradresser, användarnamn, lösenord och andra privata uppgifter tas bort innan den skickas.',
  'Too many logs sent from here. Try again in an hour.':
      'För många loggar har skickats härifrån. Försök igen om en timme.',
  'Couldn\'t send the log. Check the internet connection and try again.':
      'Det gick inte att skicka loggen. Kontrollera internetanslutningen och försök igen.',
  'Watch live': 'Titta live',
  'Play from the start': 'Spela från början',
  'What has been recorded so far': 'Det som spelats in hittills',
  'Stop recording': 'Stoppa inspelningen',
  'Keeps what has been recorded': 'Behåller det som spelats in',
  'Cancel recording': 'Avbryt inspelningen',
  'Delete recording': 'Ta bort inspelningen',
  'Frees {size}': 'Frigör {size}',
  'Removes it from the list': 'Tar bort den från listan',
  'Recordings': 'Inspelningar',
  'Recording every {team} game': 'Spelar in varje match med {team}',
  'Nothing recorded yet. Hold OK on a game in {tab} and pick Record, or hold OK on a live channel.':
      'Inget inspelat ännu. Håll in OK på en match i {tab} och välj Spela in, eller håll in OK på en live-kanal.',
  'Recording now': 'Spelar in nu',
  'Recorded': 'Inspelad',
  '{used} of {cap} GB used': '{used} av {cap} GB används',
  '{size} in the network folder': '{size} i nätverksmappen',
  'Copy to this device': 'Kopiera till den här enheten',
  '{size}, to watch without the network': '{size}, för att titta utan nätverk',
  'Play from the network folder': 'Spela från nätverksmappen',
  'Copying to this device. It shows under Downloading.':
      'Kopierar till den här enheten. Den visas under Laddar ned.',
  'On the network folder': 'I nätverksmappen',
  'Looking in the network folder…': 'Letar i nätverksmappen…',
  'The network folder can\'t be reached: {reason}':
      'Det går inte att nå nätverksmappen: {reason}',
  'Nothing new there. Downloads and recordings that another device saves there show up here.':
      'Inget nytt där. Nedladdningar och inspelningar som en annan enhet sparar där visas här.',
  'Save only': 'Bara spara',
  'Saved. Its files show in Recordings; this device keeps saving to itself.':
      'Sparat. Filerna visas i Inspelningar. Den här enheten fortsätter spara till sig själv.',
  'Taking a tablet on a trip? Set up the same folder on it with Save only, then copy what the TV saved there: Recordings > On the network folder.':
      'Ska du ta med en surfplatta på resa? Ställ in samma mapp på den med Bara spara och kopiera sedan det tv:n sparade där: Inspelningar > I nätverksmappen.',
  'The file is no longer in the network folder':
      'Filen finns inte längre i nätverksmappen',
  'REC · {size}': 'REC · {size}',
  'Waiting for a channel': 'Väntar på en kanal',
  'Interrupted · {size}': 'Avbruten · {size}',
  'Missed': 'Missad',
  'Failed': 'Misslyckades',
  'Live channel': 'Live-kanal',
  'Start early: {min} min': 'Börja tidigare: {min} min',
  'Before the game\'s scheduled start': 'Före matchens planerade start',
  'Keep recording: {min} min': 'Fortsätt spela in: {min} min',
  'After the scheduled end, for overtime and delays':
      'Efter planerat slut, för förlängning och förseningar',
  'Space for recordings: {gb} GB': 'Utrymme för inspelningar: {gb} GB',
  '{used} used. Recording stops when this is full or the storage has less than 1 GB left.':
      '{used} används. Inspelningen stoppas när det är fullt eller lagringen har mindre än 1 GB kvar.',
  'Save recordings to': 'Spara inspelningar på',
  'USB drive / SD card': 'USB-minne / SD-kort',
  'This device': 'Den här enheten',
  '{free} free of {total}': '{free} ledigt av {total}',
  'Plug in a USB drive or SD card to record to it. Recordings on this device are deleted if VesperTV is uninstalled.':
      'Sätt i ett USB-minne eller SD-kort för att spela in på det. Inspelningar på den här enheten tas bort om VesperTV avinstalleras.',
  'Recording in progress': 'Inspelning pågår',
  '{title} is recording on {channel}. Your playlist allows one connection, so playing another of its channels stops the recording.':
      '{title} spelas in på {channel}. Din spellista tillåter en anslutning, så om du spelar en annan av dess kanaler stoppas inspelningen.',
  'Recording cancelled': 'Inspelningen avbröts',
  'Not enough free space to record':
      'Inte tillräckligt med ledigt utrymme för att spela in',
  'Recording {title}': 'Spelar in {title}',
  '{title} will be recorded': '{title} kommer att spelas in',
  'No longer recording every {team} game':
      'Spelar inte längre in varje match med {team}',
  'Every {team} game will be recorded':
      'Varje match med {team} kommer att spelas in',
  'Waiting for a channel in the guide': 'Väntar på en kanal i tablån',
  'Record': 'Spela in',
  '{channel} · starts now': '{channel} · börjar nu',
  '{channel} · from {time}': '{channel} · från {time}',
  'Stop recording every {team} game': 'Sluta spela in varje match med {team}',
  'Record every {team} game': 'Spela in varje match med {team}',
  'Recordings already made are kept': 'Inspelningar som redan gjorts behålls',
  'One team at a time, on the channel {tab} picks':
      'Ett lag i taget, på kanalen som {tab} väljer',
  'Replaces {team}': 'Ersätter {team}',
  'Recording stopped': 'Inspelningen stoppades',
  'Margins, space and where recordings are saved':
      'Marginaler, utrymme och var inspelningar sparas',
  'Record until the show ends': 'Spela in tills programmet är slut',
  'Record until I stop it': 'Spela in tills jag stoppar',
  'Keeps going across shows (4 hours at most)':
      'Fortsätter över flera program (högst 4 timmar)',
  '{title} · stops at {time}': '{title} · slutar {time}',
  'No guide for this channel: stops after 2 hours':
      'Ingen tablå för den här kanalen: slutar efter 2 timmar',
  'Cleared': 'Rensat',
  'Saved — key verified ✓': 'Sparat. Nyckeln är verifierad ✓',
  'Saved, but {service} rejected the key — double-check it':
      'Sparat, men {service} avvisade nyckeln. Kontrollera den',
  'This page doesn\'t add movies or shows':
      'Den här sidan lägger inte till filmer eller serier',
  'Open Media Hub sources': 'Öppna Media Hub-källor',
  'What these keys do': 'Vad nycklarna gör',
  'Only for the "Ready" tag. Add content in Media Hub sources':
      'Bara för taggen "Redo". Lägg till innehåll i Media Hub-källor',
  'College': 'College',
  'Support VesperTV': 'Stöd VesperTV',
  'How you can help': 'Så kan du hjälpa till',
  'VesperTV is free and always will be: no ads, no tracking, no paid features. The support page shows how you can help pay for the server, the website and development.':
      'VesperTV är gratis och kommer alltid att vara det: inga annonser, ingen spårning, inga betalfunktioner. Stödsidan visar hur du kan hjälpa till att betala för servern, webbplatsen och utvecklingen.',
  'Supporting is a thank-you, never a paywall: everyone gets the same app.':
      'Att stödja är ett tack, aldrig en betalvägg: alla får samma app.',
  'Language and clock, what plays when the app starts, Fast startup, your Home wallpaper, clearing your history, and remote tips.':
      'Språk och klocka, vad som spelas när appen startar, Snabbstart, din Hem-bakgrund, rensning av historiken och fjärrtips.',
  'Remote tips': 'Fjärrtips',
  'Every hold menu and shortcut, on your phone':
      'Alla hållmenyer och genvägar, på mobilen',
  'Every hold menu and remote shortcut, on one page: hold OK on channels, groups and posters, the side panel on ← in full screen, Multiview, Sports Trak and more.':
      'Alla hållmenyer och fjärrgenvägar på en sida: håll in OK på kanaler, grupper och affischer, sidopanelen på ← i helskärm, Multivy, Sports Trak och mer.',
  'Scan with your phone, or open': 'Skanna med mobilen, eller öppna',
  'Open': 'Öppna',
  'The basics: hold OK (about half a second) opens a menu almost everywhere. Back always steps out one level. OK twice on a channel = full screen.':
      'Grunderna: håll in OK (ungefär en halv sekund) för att öppna en meny nästan överallt. Bakåt går alltid ut en nivå. OK två gånger på en kanal = helskärm.',
  'Fetching…': 'Hämtar…',
  'Plays through your other sources': 'Spelas via dina andra källor',
  'Search Live TV, Movies, TV Shows & the Media Hub':
      'Sök i Live-tv, Filmer, Serier och Media Hub',
  'This file\'s format can\'t be played here. Try another stream (an MKV or MP4 one).':
      'Filens format kan inte spelas här. Prova en annan ström (en MKV- eller MP4-ström).',
  'Your source sent a message instead of the video:':
      'Din källa skickade ett meddelande i stället för videon:',
  'Check your source (plan limits, active downloads), or pick another stream.':
      'Kontrollera din källa (gränser i abonnemanget, aktiva nedladdningar) eller välj en annan ström.',
  'Added to the Media Hub: {names}': 'Tillagt i Media Hub: {names}',
  'Added to subtitle add-ons: {names}': 'Tillagt i undertexttilläggen: {names}',
  'Already added: {names}': 'Redan tillagt: {names}',
  'Not usable in VesperTV: {names}': 'Kan inte användas i VesperTV: {names}',
  'Couldn\'t reach: {names}': 'Gick inte att nå: {names}',
  'On your phone, scan the code or open':
      'Skanna koden med mobilen eller öppna',
  'Code': 'Kod',
  'Add {n} add-ons': 'Lägg till {n} tillägg',
  'Already added': 'Redan tillagt',
  'Can\'t play in VesperTV': 'Kan inte spelas i VesperTV',
  'Several links at once work too.': 'Flera länkar på en gång fungerar också.',
  '{n} links checked': '{n} länkar kontrollerade',
  'Press OK while a channel, movie or episode plays to open a card with the stream\'s details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer and HDR. Off: OK shows only the channel info.':
      'Tryck på OK medan en kanal, film eller ett avsnitt spelas för att öppna ett kort med strömmens detaljer: upplösning, bildfrekvens, kodekar, bithastighet, kvalitetsvarianter, ljudspår, buffert och HDR. Av: OK visar bara kanalinfon.',
  'Stream details when you press OK while watching':
      'Strömdetaljer när du trycker på OK under tittandet',
  'East Division': 'Östra divisionen',
  'West Division': 'Västra divisionen',
  'Score unavailable': 'Ställning saknas',
  'Passing yards': 'Passningsyards',
  'Rushing yards': 'Löpyards',
  'Net offence': 'Nettoanfall',
  'First downs': 'First downs',
  'Sacks': 'Sacks',
  '2nd down conversions': 'Konverteringar på 2:a down',
  'Turnovers': 'Bolltapp',
  'Penalties (yards)': 'Straffar (yards)',
  'Field goals': 'Fältmål',
  'Time of possession': 'Bollinnehav',
  'Punting': 'Puntar',
  'Kickoffs': 'Avsparkar',
  'Kickoff returns': 'Avsparksreturer',
  'Punt returns': 'Puntreturer',
  'Pick channels myself': 'Välj kanaler själv',
  'All groups': 'Alla grupper',
  '{count} selected': '{count} valda',
  'Select results': 'Markera resultat',
  'Clear results': 'Rensa resultat',
  'Browse all channels': 'Bläddra bland alla kanaler',
  'My sports channels': 'Mina sportkanaler',
  'List name': 'Listnamn',
  'Add to list': 'Lägg till i lista',
  'Create list': 'Skapa lista',
  'Edit list': 'Ändra lista',
  'Versions': 'Versioner',
  'My lists': 'Mina listor',
  'League networks': 'Ligakanaler',
  'Sports networks': 'Sportkanaler',
  'Regional channels': 'Regionala kanaler',
  'Channels': 'Kanaler',
  'Games': 'Matcher',
  'Use a playlist group': 'Använd en spellistegrupp',
  'Rename list': 'Byt namn på lista',
  'Delete list': 'Ta bort lista',
  'Filters': 'Filter',
  'Edit tags': 'Ändra taggar',
  'Country': 'Land',
  'Network': 'Nätverk',
  'Sport': 'Sport',
  'League': 'Liga',
  'Group': 'Grupp',
  'Unknown': 'Okänd',
  'Clear all': 'Rensa alla',
  'Keep this list updated': 'Håll den här listan uppdaterad',
  'Comma-separated tags': 'Kommaseparerade taggar',
  'Add sources': 'Lägg till källor',
  'More sources': 'Fler källor',
  'Your added source': 'Din tillagda källa',
  'This game': 'Den här matchen',
  'hockey': 'hockey',
  'basketball': 'basket',
  'football': 'amerikansk fotboll',
  'soccer': 'fotboll',
  'baseball': 'baseboll',
  'tennis': 'tennis',
  'golf': 'golf',
  'racing': 'racing',
  'Trailer': 'Trailer',
  'Cast': 'Skådespelare',
  'Unable to open trailer': 'Det gick inte att öppna trailern',
  'Next episode airs {date}': 'Nästa avsnitt sänds {date}',
  'Next episode: {code} · {date}': 'Nästa avsnitt: {code} · {date}',
  'YouTube playback needs Android System WebView or Microsoft Edge WebView2.':
      'YouTube-uppspelning kräver Android System WebView eller Microsoft Edge WebView2.',
  'YouTube could not play this video ({code}).':
      'YouTube kunde inte spela den här videon ({code}).',
  'Open in YouTube': 'Öppna i YouTube',
  'Back 10 seconds': 'Bakåt 10 sekunder',
  'Forward 10 seconds': 'Framåt 10 sekunder',
  'Play / pause': 'Spela / pausa',
  'Mark season watched': 'Markera säsongen som sedd',
  'Mark season unwatched': 'Markera säsongen som osedd',
  'Season {season} marked as watched': 'Säsong {season} markerad som sedd',
  'Season {season} marked as unwatched': 'Säsong {season} markerad som osedd',
  'Colour': 'Färg',
  'Kids profile': 'Barnprofil',
  'Photo': 'Foto',
  'Profile': 'Profil',
  'Actions': 'Åtgärder',
  'Active': 'Aktiv',
  'Kids & PIN': 'Barn och kod',
  'Scan with your phone to add a photo':
      'Skanna med mobilen för att lägga till ett foto',
  'Choose a photo': 'Välj ett foto',
  'Remove photo': 'Ta bort foto',
  'Choose a photo and tap Send to TV.':
      'Välj ett foto och tryck på Skicka till tv.',
  'Your photo appears here automatically.': 'Ditt foto visas här automatiskt.',
  'Could not read photo. Choose a JPEG or PNG under 2 MB.':
      'Det gick inte att läsa fotot. Välj en JPEG- eller PNG-fil under 2 MB.',
  'Could not save profile. Try again.':
      'Det gick inte att spara profilen. Försök igen.',
  'Watch history': 'Tittarhistorik',
  'Hidden groups and channels': 'Dolda grupper och kanaler',
  'Home rows layout': 'Layout för Hem-rader',
  'What should this profile get from Main?':
      'Vad ska den här profilen få från Huvud?',
  'Copies are independent. Playlists, accounts and device settings stay shared.':
      'Kopiorna är oberoende. Spellistor, konton och enhetsinställningar delas fortfarande.',
  'Everything': 'Allt',
  'None': 'Inget',
  'Save name': 'Spara namn',
  'Saving…': 'Sparar…',
  'Profile restrictions are fixed when the profile is created.':
      'Profilens begränsningar fastställs när profilen skapas.',
  '{n} groups allowed': '{n} grupper tillåtna',
  '{groups} groups hidden · {channels} channels hidden':
      '{groups} grupper dolda · {channels} kanaler dolda',
  'Main cannot be deleted': 'Huvud kan inte tas bort',
  'Hold OK on a profile to edit it. Hold OK on a season to mark it watched or unwatched.':
      'Håll in OK på en profil för att ändra den. Håll in OK på en säsong för att markera den som sedd eller osedd.',
  'Coming soon': 'Kommer snart',
  'Expand': 'Utöka',
  'Fill the screen with the Timeline guide': 'Fyll skärmen med tidslinjetablån',
  'Channel numbers': 'Kanalnummer',
  'Show a number before each channel in the guide.':
      'Visa ett nummer före varje kanal i tablån.',
  'Long channel names on two lines': 'Långa kanalnamn på två rader',
  'Channel names that don\'t fit go on a second line in the guide.':
      'Kanalnamn som inte ryms går över på en andra rad i tablån.',
  'Programme details in the guide': 'Programinformation i tablån',
  'Stay on a programme for 1 second to see its description under it.':
      'Stanna kvar på ett program i 1 sekund för att se beskrivningen under det.',
  'The live channel fills the screen behind a see-through guide':
      'Live-kanalen fyller skärmen bakom en genomskinlig tablå',
  'Source: {source}': 'Källa: {source}',
  'File size: {size}': 'Filstorlek: {size}',
  'File size unavailable': 'Filstorlek saknas',
  'Automatic trailers': 'Automatiska trailers',
  'Play available trailers automatically with sound on IPTV and Media Hub movie and show pages.':
      'Spela tillgängliga trailers automatiskt med ljud på sidor för IPTV- och Media Hub-filmer och -serier.',
  'Trailers': 'Trailers',
  'Play trailers automatically on movie and show pages':
      'Spela trailers automatiskt på film- och seriesidor',
  'Trailers on Media Hub cards': 'Trailers på Media Hub-kort',
  'Resting on a title in Media Hub\'s rows and collections widens its card and plays the trailer in it, with sound (Expand collection: with Posters on Wide).':
      'Om du stannar på en titel i Media Hubs rader och samlingar blir kortet bredare och trailern spelas i det, med ljud (Utöka samling: med Affischer på Bred).',
  'Remove "{title}" from history?': 'Ta bort "{title}" från historiken?',
  'Import from storage': 'Importera från lagring',
  'Add M3U playlists and Media Hub sources from USB or external storage':
      'Lägg till M3U-spellistor och Media Hub-källor från USB eller extern lagring',
  'Choose a folder': 'Välj en mapp',
  'This file is empty.': 'Den här filen är tom.',
  'This file is too big (over {mb} MB).':
      'Den här filen är för stor (över {mb} MB).',
  'This file is one stream (HLS), not a list of channels.':
      'Den här filen är en ström (HLS), inte en lista med kanaler.',
  'This is not a channel playlist. Choose an M3U file.':
      'Det här är ingen kanalspellista. Välj en M3U-fil.',
  'All files': 'Alla filer',
  'Send it from your phone': 'Skicka den från mobilen',
  'Scan this code with your phone on the same Wi-Fi as this TV and pick the playlist file there (Downloads, Google Drive, iCloud…). It comes straight to this TV, not through the internet.':
      'Skanna koden med mobilen på samma Wi-Fi som den här tv:n och välj spellistefilen där (Hämtade filer, Google Drive, iCloud…). Den kommer direkt till tv:n, inte via internet.',
  'No network address found. Connect this TV to your Wi-Fi or network, then try again.':
      'Ingen nätverksadress hittades. Anslut tv:n till ditt Wi-Fi eller nätverk och försök igen.',
  'Pick the playlist file and tap Send to TV.':
      'Välj spellistefilen och tryck på Skicka till tv.',
  'Check the name here, then press Add Playlist.':
      'Kontrollera namnet här och tryck sedan på Lägg till spellista.',
  'Receiving… {size}': 'Tar emot… {size}',
  'Received {name}. Send another file to replace it.':
      '{name} togs emot. Skicka en annan fil för att ersätta den.',
  'This device has no file picker. Send the file from your phone instead.':
      'Den här enheten har ingen filväljare. Skicka filen från mobilen i stället.',
  'Could not read this file.': 'Det gick inte att läsa filen.',
  'Received {name} from your phone. Check the name, then press Add Playlist.':
      '{name} togs emot från mobilen. Kontrollera namnet och tryck sedan på Lägg till spellista.',
  'Playlist file': 'Spellistefil',
  'Copying the file…': 'Kopierar filen…',
  'Current file: {name}': 'Aktuell fil: {name}',
  'No file chosen yet.': 'Ingen fil vald ännu.',
  'Choose a file': 'Välj en fil',
  'Choose another file': 'Välj en annan fil',
  'The playlist stays on this device: Sync leaves it out, Transfer and backups take it along. Update Content reads this copy again; for a newer file, choose it again.':
      'Spellistan stannar på den här enheten: Synka tar inte med den, Överför och säkerhetskopior tar med den. Uppdatera innehåll läser den här kopian igen. Välj filen på nytt om du har en nyare.',
  'Choose a playlist file first.': 'Välj först en spellistefil.',
  'The file is gone. Choose it again.':
      'Filen finns inte längre. Välj den igen.',
  'File': 'Fil',
  'On this device only: Sync leaves it out. Update Content reads this copy again; for a newer file, choose it again.':
      'Bara på den här enheten: Synka tar inte med den. Uppdatera innehåll läser den här kopian igen. Välj filen på nytt om du har en nyare.',
  'Choose the file again': 'Välj filen igen',
  'The playlist file is no longer on this device. Choose it again in Playlist Manager.':
      'Spellistefilen finns inte längre på den här enheten. Välj den igen i Spellistehanteraren.',
  'Page does not open on the phone? A VPN on this TV can block it: turn the VPN off while you send the file.':
      'Öppnas inte sidan på mobilen? Ett VPN på den här tv:n kan blockera den: stäng av VPN medan du skickar filen.',
  'Import from storage?': 'Importera från lagring?',
  'Import': 'Importera',
  'Import "{name}"? M3U playlists and included Media Hub sources are added without replacing your current setup.':
      'Importera "{name}"? M3U-spellistor och medföljande Media Hub-källor läggs till utan att ersätta din nuvarande inställning.',
  'Import M3U playlists and Media Hub source links from USB, SD card or external storage. Choose M3U/M3U8 playlists or TXT/JSON source files.':
      'Importera M3U-spellistor och länkar till Media Hub-källor från USB, SD-kort eller extern lagring. Välj M3U/M3U8-spellistor eller TXT/JSON-källfiler.',
  'Could not read this storage location. Use Choose a folder to grant access.':
      'Det gick inte att läsa den här lagringsplatsen. Använd Välj en mapp för att ge åtkomst.',
  'No folder picker on this device. Browse the storage devices below instead.':
      'Ingen mappväljare på den här enheten. Bläddra bland lagringsenheterna nedan i stället.',
  'No playlists or source files in this folder.':
      'Inga spellistor eller källfiler i den här mappen.',
  'Imported {items} playlist items and {sources} Media Hub sources. {existing} sources already existed; {failed} could not be reached.':
      'Importerade {items} spellisteposter och {sources} Media Hub-källor. {existing} källor fanns redan. {failed} gick inte att nå.',
  'Could not import this file. Choose an M3U channel playlist or a TXT/JSON file containing Media Hub manifest links.':
      'Det gick inte att importera filen. Välj en M3U-kanalspellista eller en TXT/JSON-fil med länkar till Media Hub-manifest.',
  'Hide profiles': 'Dölj profiler',
  'Hides the profiles row on Home.': 'Döljer profilraden på Hem.',
  'Mini player on Home': 'Minispelare på Hem',
  'OK on a live card plays it at the top right of Home, OK again opens it full screen (with Preview on highlight on, the card you stop on plays by itself). Play/Pause or hold OK turns it off.':
      'OK på ett live-kort spelar det uppe till höger på Hem, och OK igen öppnar det i helskärm (med Förhandsvisning vid markering på spelas kortet du stannar på av sig självt). Spela/Pausa eller håll in OK stänger av den.',
  'Stop mini player': 'Stoppa minispelaren',
  'Turn off the mini player': 'Stäng av minispelaren',
  'Turn on the mini player': 'Slå på minispelaren',
  'Preferred audio language': 'Önskat ljudspråk',
  'Preferred subtitle language': 'Önskat undertextspråk',
  'Source default': 'Källans standard',
  'Movies and episodes use these languages when available. Your manual track choices take priority when resuming.':
      'Filmer och avsnitt använder de här språken när de finns. Dina manuella spårval går före när du fortsätter titta.',
  'Playback': 'Uppspelning',
  'Frame rate & resolution': 'Bildfrekvens och upplösning',
  'Video, audio, subtitles, trailers and player behaviour.':
      'Video, ljud, undertext, trailers och spelarens beteende.',
  'Theme, tabs, favourites and how the app looks.':
      'Tema, flikar, favoriter och hur appen ser ut.',
  'Audio languages, subtitles and surround sound':
      'Ljudspråk, undertext och surroundljud',
  'Media Hub playback': 'Uppspelning i Media Hub',
  'Default stream selection for movies and episodes':
      'Standardval av ström för filmer och avsnitt',
  'Boxing': 'Boxning',
  'Stream sources': 'Strömkällor',
  'Up/Down: browse · OK: switch · Back: close':
      'Upp/Ned: bläddra · OK: byt · Bakåt: stäng',
  'Could not load stream sources.': 'Det gick inte att ladda strömkällor.',
  'Could not switch stream. Try another source.':
      'Det gick inte att byta ström. Prova en annan källa.',
  'Current stream': 'Aktuell ström',
  'Size unknown': 'Okänd storlek',
  'View source URL': 'Visa källans URL',
  'Source URL': 'Käll-URL',
  'Copy URL': 'Kopiera URL',
  'URL copied': 'URL kopierad',
  'Goals alert': 'Målvarning',
  'Score alerts for My Teams on any screen':
      'Målvarningar för Mina lag på alla skärmar',
  'Show a top-left popup when a team in My Teams scores. Alerts follow the score feed and pause when scores are hidden.':
      'Visa en ruta uppe till vänster när ett lag i Mina lag gör mål. Varningarna följer resultatflödet och pausas när resultat är dolda.',
  '{team} scored!': '{team} gjorde mål!',
  '{first} {firstScore} – {secondScore} {second}':
      '{first} {firstScore} - {secondScore} {second}',
  'Catch-up is not available for this channel.':
      'Catch-up finns inte för den här kanalen.',
  'This programme is not available in catch-up.':
      'Det här programmet finns inte i catch-up.',
  'Hide Catch-up group': 'Dölj gruppen Catch-up',
  'Removes the TV tab\'s Catch-up row (every channel you can replay).':
      'Tar bort raden Catch-up på fliken TV (alla kanaler du kan spela upp i efterhand).',
  'No channels with catch-up.': 'Inga kanaler med catch-up.',
  'Catch-up playlists': 'Catch-up-spellistor',
  'Hidden here · {n} channels': 'Dold här · {n} kanaler',
  'Catch-up': 'Catch-up',
  'Previous programme': 'Föregående program',
  'Next programme': 'Nästa program',
  'Watch from the start': 'Titta från början',
  '{time} behind live': '{time} efter live',
  'Back to live': 'Tillbaka till live',
  'Catch-up {time}': 'Catch-up {time}',
  'Now': 'Nu',
  'Refined finish': 'Förfinat utseende',
  'Glossy surfaces, reflections and blur. Uses more graphics resources.':
      'Blanka ytor, reflektioner och oskärpa. Använder mer grafikresurser.',
  'Video HDR': 'Video-HDR',
  'Decoder HDR': 'Dekoder-HDR',
  'Unknown / not reported': 'Okänd / anges inte',
  '{format} (stream)': '{format} (ström)',
  '{format} (decoder)': '{format} (dekoder)',
  'File size': 'Filstorlek',
  'Remove goals alert for {league}': 'Ta bort målvarning för {league}',
  'Goals alert for all of {league}': 'Målvarning för hela {league}',
  'Notify me of every goal in this league (while VesperTV is open). Hide scores pauses alerts.':
      'Meddela mig om varje mål i den här ligan (medan VesperTV är öppet). Dölj resultat pausar varningarna.',
  'Watch game button': 'Knappen Titta på matchen',
  'A reminded game offers Watch game in the player at kickoff':
      'En match med påminnelse erbjuder Titta på matchen i spelaren vid avspark',
  'When a reminded game is about to start, a Watch game button shows in the player for 10 minutes. Press Up from the player bar to reach it, then OK to switch to the game on its best channel. Set a reminder with a hold on the game. {app} must be open. Saved for this viewer.':
      'När en match med påminnelse snart startar visas en knapp, Titta på matchen, i spelaren i 10 minuter. Tryck Upp från spelarfältet för att nå den och sedan OK för att byta till matchen på dess bästa kanal. Ställ in en påminnelse genom att hålla in på matchen. {app} måste vara öppet. Sparas för den här tittaren.',
  'Watch game': 'Titta på matchen',
  'Game stats': 'Matchstatistik',
  'When the next episode starts by itself':
      'När nästa avsnitt startar av sig självt',
  'Play the next episode': 'Spela nästa avsnitt',
  '30 seconds before the end': '30 sekunder före slutet',
  'When the episode ends': 'När avsnittet är slut',
  'Never': 'Aldrig',
  '{when}. On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.':
      '{when}. På serieavsnitt räknar kortet Nästa ned och nästa avsnitt startar av sig självt. Aldrig: ingen nedräkning, avsnittet spelas till slutet.',
  'Set goals alert for this match': 'Ställ in målvarning för den här matchen',
  'Remove goals alert for this match': 'Ta bort målvarning för den här matchen',
  'Notify me when either team scores (while VesperTV is open). Hide scores pauses alerts.':
      'Meddela mig när något av lagen gör mål (medan VesperTV är öppet). Dölj resultat pausar varningarna.',
  'Could not save score alert.': 'Det gick inte att spara resultatvarningen.',
  '1 hour before': '1 timme innan',
  '1 day before': '1 dag innan',
  '1 week before': '1 vecka innan',
  'At game time only': 'Bara vid matchstart',
  '15 minutes before': '15 minuter innan',
  'Reminder timing': 'Tid för påminnelse',
  'Advance reminders also notify at game time. VesperTV must be open.':
      'Förhandspåminnelser meddelar också vid matchstart. VesperTV måste vara öppet.',
  'This reminder time has passed': 'Tiden för den här påminnelsen har passerat',
  'Choose when to be reminded (while VesperTV is open)':
      'Välj när du vill bli påmind (medan VesperTV är öppet)',
  'Starts in 1 hour': 'Börjar om 1 timme',
  'Starts in 1 day': 'Börjar om 1 dag',
  'Starts in 1 week': 'Börjar om 1 vecka',
  'Schedule': 'Schema',
  'Every game of the season, cups included':
      'Varje match under säsongen, cuper inräknade',
  'Could not load the schedule.': 'Det gick inte att ladda schemat.',
  'OK: stats, watch or game menu · Hold OK: game menu · CH+/CH-: month':
      'OK: statistik, titta eller matchmeny · Håll in OK: matchmeny · CH+/CH-: månad',
  'No game this day.': 'Ingen match den här dagen.',
  'Next game': 'Nästa match',
  'Newest': 'Senaste',
  'What happens when a catch-up programme ends':
      'Vad som händer när ett catch-up-program tar slut',
  'Keep playing after the programme': 'Fortsätt spela efter programmet',
  'Off: catch-up pauses when the programme you picked ends, so the next one doesn\'t start on its own; press Play to carry on. On: it keeps going like the channel did.':
      'Av: catch-up pausar när programmet du valde tar slut, så att nästa inte startar av sig självt. Tryck på Spela för att fortsätta. På: det fortsätter som kanalen gjorde.',
  'Channel schedule': 'Kanalens schema',
  '▲ ▼ programmes  ·  OK to watch  ·  Back to close':
      '▲ ▼ program  ·  OK för att titta  ·  Bakåt för att stänga',
  'On now  ·  OK to watch live': 'Pågår nu  ·  OK för att titta live',
  'Catch-up  ·  OK to watch from the start':
      'Catch-up  ·  OK för att titta från början',
  'Upcoming': 'Kommande',
  'Show group counts': 'Visa antal i grupper',
  'How many channels, movies or shows each group holds, beside its name.':
      'Hur många kanaler, filmer eller serier varje grupp innehåller, bredvid namnet.',
  '{m} min back': '{m} min tillbaka',
  'Starts in 5 minutes': 'Börjar om 5 minuter',
  '5 minutes before and at programme time (while VesperTV is open)':
      '5 minuter före och vid programmets start (medan VesperTV är öppet)',
  'Overlaps {title}. Your playlist has no free recording connection.':
      'Överlappar {title}. Din spellista har ingen ledig anslutning för inspelning.',
  'Records the programme start to end. Manage it in Recordings.':
      'Spelar in programmet från start till slut. Hantera det i Inspelningar.',
  'Could not schedule recording. Check recording storage and try again.':
      'Det gick inte att schemalägga inspelningen. Kontrollera lagringen för inspelningar och försök igen.',
  '▲ ▼ programmes  ·  OK for options  ·  Back to close':
      '▲ ▼ program  ·  OK för alternativ  ·  Bakåt för att stänga',
  'Upcoming  ·  OK to remind or record':
      'Kommande  ·  OK för att påminna eller spela in',
  'Recording scheduled. Android may delay the start without exact alarm access.':
      'Inspelningen är schemalagd. Android kan försena starten utan åtkomst till exakta alarm.',
  'Connect Jellyfin / Emby / Plex': 'Anslut Jellyfin / Emby / Plex',
  'Connect Plex': 'Anslut Plex',
  'Sign in on your phone and choose a Plex server':
      'Logga in på mobilen och välj en Plex-server',
  'Sign in with Plex on your phone, then choose a server. Your movie and TV libraries appear in the Media Hub. Files play directly, without transcoding.':
      'Logga in med Plex på mobilen och välj sedan en server. Dina film- och tv-bibliotek visas i Media Hub. Filerna spelas direkt, utan omkodning.',
  'Could not connect to Plex. Try again.':
      'Det gick inte att ansluta till Plex. Försök igen.',
  'Plex sign-in expired. Try again.':
      'Plex-inloggningen har gått ut. Försök igen.',
  'Plex access was denied. Sign in again.':
      'Plex nekade åtkomst. Logga in igen.',
  'Could not reach this Plex server. Check that it is online and accessible from this device.':
      'Det gick inte att nå Plex-servern. Kontrollera att den är online och går att nå från den här enheten.',
  'Choose a Plex server': 'Välj en Plex-server',
  'No Plex servers are available on this account.':
      'Inga Plex-servrar är tillgängliga på det här kontot.',
  'Sign in again': 'Logga in igen',
  'Scan the QR code or visit {url} and enter this code:':
      'Skanna QR-koden eller gå till {url} och ange den här koden:',
  'Customize title page': 'Anpassa titelsidan',
  'Choose the order of rows below title details. Saved for this viewer.':
      'Välj ordning på raderna under titelinformationen. Sparas för den här tittaren.',
  'Set preferred channel': 'Välj önskad kanal',
  'Automatic channel': 'Automatisk kanal',
  'Preferred channel for {team}': 'Önskad kanal för {team}',
  'Saved channel is unavailable': 'Den sparade kanalen är inte tillgänglig',
  'Hold OK on a team for schedule, preferred channel or unfollow · on a game to pick the channel':
      'Håll in OK på ett lag för schema, önskad kanal eller för att sluta följa · på en match för att välja kanal',
  'Channel preferences and settings for {tab}.':
      'Kanalinställningar och inställningar för {tab}.',
  'Preferred channel countries': 'Önskade kanalländer',
  'Prefer local channels while keeping other matches available':
      'Föredra lokala kanaler men behåll andra träffar tillgängliga',
  'Prefer these countries among channels that match the game. Other countries remain available. Your game and team channel choices still come first.':
      'Föredra de här länderna bland kanaler som matchar matchen. Andra länder finns kvar. Dina val av match- och lagkanal går fortfarande först.',
  'Selected countries have equal priority. Match evidence comes before country, then video quality within each group. Saved for this viewer.':
      'Valda länder har samma prioritet. Matchningen går före land, sedan videokvalitet inom varje grupp. Sparas för den här tittaren.',
  'No country preference': 'Ingen landspreferens',
  'Keep the current automatic ranking':
      'Behåll den nuvarande automatiska rangordningen',
  'Canada': 'Kanada',
  'United States': 'USA',
  'United Kingdom': 'Storbritannien',
  'Portugal': 'Portugal',
  'Greece': 'Grekland',
  'Ireland': 'Irland',
  'Netherlands': 'Nederländerna',
  'Belgium': 'Belgien',
  'Switzerland': 'Schweiz',
  'Austria': 'Österrike',
  'Denmark': 'Danmark',
  'Sweden': 'Sverige',
  'Norway': 'Norge',
  'Finland': 'Finland',
  'Poland': 'Polen',
  'Czechia': 'Tjeckien',
  'Slovakia': 'Slovakien',
  'Hungary': 'Ungern',
  'Romania': 'Rumänien',
  'Bulgaria': 'Bulgarien',
  'Croatia': 'Kroatien',
  'Serbia': 'Serbien',
  'Slovenia': 'Slovenien',
  'Bosnia and Herzegovina': 'Bosnien och Hercegovina',
  'Albania': 'Albanien',
  'Türkiye': 'Turkiet',
  'Ukraine': 'Ukraina',
  'Australia': 'Australien',
  'New Zealand': 'Nya Zeeland',
  'Brazil': 'Brasilien',
  'Mexico': 'Mexiko',
  'Argentina': 'Argentina',
  'Cyprus': 'Cypern',
  'Estonia': 'Estland',
  'Latvia': 'Lettland',
  'Lithuania': 'Litauen',
  'Luxembourg': 'Luxemburg',
  'Malta': 'Malta',
  'Iceland': 'Island',
  'Preferred playlist': 'Önskad spellista',
  'Try matching channels from this playlist first':
      'Prova matchande kanaler från den här spellistan först',
  'Among comparable game matches, prefer this playlist, then your preferred countries, then video quality. Your game and team channel choices still come first. Other playlists remain available.':
      'Bland jämförbara matchträffar föredras den här spellistan, sedan dina önskade länder och sedan videokvalitet. Dina val av match- och lagkanal går fortfarande först. Andra spellistor finns kvar.',
  'Your preferred playlist is unavailable or disabled. Other matching playlists will be used.':
      'Din önskade spellista är inte tillgänglig eller är avstängd. Andra matchande spellistor används.',
  'No playlist preference': 'Ingen spellistepreferens',
  'Disabled': 'Avstängd',
  'No playlists yet': 'Inga spellistor ännu',
  'Selected countries have equal priority. Match evidence comes first, then preferred playlist, country and video quality. Saved for this viewer.':
      'Valda länder har samma prioritet. Matchningen går först, sedan önskad spellista, land och videokvalitet. Sparas för den här tittaren.',
  'Rank countries equally': 'Rangordna länder lika',
  'Hide leagues with no games': 'Dölj ligor utan matcher',
  'Show only leagues with games on the selected day':
      'Visa bara ligor med matcher den valda dagen',
  'Follows the selected day in Sports Trak. Leagues stay visible while schedules are loading or unavailable. Your saved leagues and their order are kept in Edit leagues. Saved for this viewer.':
      'Följer den valda dagen i Sports Trak. Ligorna förblir synliga medan scheman laddas eller saknas. Dina sparade ligor och deras ordning behålls i Ändra ligor. Sparas för den här tittaren.',
  'Free about {mb} MB and try again.':
      'Frigör ungefär {mb} MB och försök igen.',
  'Could not check free storage. Restart VesperTV and try again.':
      'Det gick inte att kontrollera ledigt lagringsutrymme. Starta om VesperTV och försök igen.',
  'Could not check the update size. Check for updates and try again.':
      'Det gick inte att kontrollera uppdateringens storlek. Sök efter uppdateringar och försök igen.',
  'Download failed. Please try again.':
      'Nedladdningen misslyckades. Försök igen.',
  'Metadata provided by TMDB.': 'Metadata från TMDB.',
  'No matching title found in your playlists.':
      'Ingen matchande titel hittades i dina spellistor.',
  'Skip intro': 'Hoppa över intro',
  'Skip recap': 'Hoppa över sammanfattning',
  'Skip credits': 'Hoppa över eftertexter',
  'Skip intro and credits button': 'Knappen Hoppa över intro och eftertexter',
  'Skip intros and credits on TV show episodes':
      'Hoppa över intron och eftertexter på serieavsnitt',
  'On TV show episodes, a button skips the intro, the recap and the credits (or plays the next episode). Press OK while it shows. Times come from IntroDB (introdb.app), a free community database: it is asked with the show\'s IMDb id, season and episode number, nothing else.':
      'På serieavsnitt hoppar en knapp över introt, sammanfattningen och eftertexterna (eller spelar nästa avsnitt). Tryck på OK medan den visas. Tiderna kommer från IntroDB (introdb.app), en gratis databas som drivs av användare: den får bara seriens IMDb-id samt säsongs- och avsnittsnummer, inget annat.',
  'Betting odds': 'Spelodds',
  'Show betting odds': 'Visa spelodds',
  'The line and over/under on game cards, more in the game stats':
      'Linjen och över/under på matchkort, mer i matchstatistiken',
  'Show the line and over/under on games':
      'Visa linjen och över/under på matcher',
  'Odds come with the scores (one sportsbook, mostly North American leagues) and show before and during a game. Display only: {app} never takes bets or links to a sportsbook. Saved for this viewer.':
      'Oddsen följer med resultaten (ett spelbolag, mest nordamerikanska ligor) och visas före och under en match. Bara visning: {app} tar aldrig emot spel och länkar aldrig till ett spelbolag. Sparas för den här tittaren.',
  'Moneyline': 'Moneyline',
  'Spread': 'Spread',
  'Over': 'Över',
  'Under': 'Under',
  'Draw': 'Oavgjort',
  'Favourite': 'Favorit',
  'Total': 'Totalt',
  'Betting odds · {book}': 'Spelodds · {book}',
  'Playlist editor': 'Spellisteredigerare',
  'Rename, hide copies, fallbacks and stream test, from your phone or PC':
      'Byt namn, dölj kopior, reservkanaler och strömtest, från mobilen eller datorn',
  'Rename, change logos, hide copies and dead streams, set fallback channels and clean up the guide, from your phone or PC. Your provider\'s playlist is never changed: edits are kept on this device and run again on every content update.':
      'Byt namn, byt logotyper, dölj kopior och döda strömmar, ställ in reservkanaler och städa tablån, från mobilen eller datorn. Leverantörens spellista ändras aldrig: ändringarna sparas på den här enheten och körs igen vid varje innehållsuppdatering.',
  'Could not open the editor: {e}': 'Det gick inte att öppna redigeraren: {e}',
  'Phone: scan the code.': 'Mobil: skanna koden.',
  'PC: open this address in a browser':
      'Dator: öppna den här adressen i en webbläsare',
  'and enter the code': 'och ange koden',
  'Same Wi-Fi or network as this device. The editor closes when you leave this screen.':
      'Samma wifi eller nätverk som den här enheten. Redigeraren stängs när du lämnar den här skärmen.',
  'Open in browser': 'Öppna i webbläsare',
  'Saved from your phone or PC: {name}':
      'Sparat från mobilen eller datorn: {name}',
  'Stream test {done}/{total}: {name}': 'Strömtest {done}/{total}: {name}',
  'Stream test: {done}/{total} tested.': 'Strömtest: {done}/{total} testade.',
  'Switch to another copy when a channel fails':
      'Byt till en annan kopia när en kanal strular',
  'If a channel doesn\'t start or keeps dropping, play its next copy (FHD, then HD…) or your fallback channels, without an error screen.':
      'Om en kanal inte startar eller ofta tappar, spelas nästa kopia (FHD, sedan HD…) eller dina reservkanaler, utan felskärm.',
  'Hide lower-quality copies': 'Dölj kopior med lägre kvalitet',
  'Only the best copy of each channel is listed; the others stay as automatic fallbacks.':
      'Bara den bästa kopian av varje kanal visas. De andra finns kvar som automatiska reserver.',
  'Hide separator rows': 'Dölj avdelarrader',
  'Rows like ##### SPORTS #####': 'Rader som ##### SPORT #####',
  '{n} channels hidden by the editor': '{n} kanaler dolda av redigeraren',
  'Rename channel': 'Byt namn på kanal',
  'Channel name': 'Kanalnamn',
  'Rename…': 'Byt namn…',
  'Use the provider\'s name': 'Använd leverantörens namn',
  'Previous month': 'Föregående månad',
  'Next month': 'Nästa månad',
  'Pause': 'Pausa',
  'No guide information': 'Ingen tablåinformation',
  'Playing {name}': 'Spelar {name}',
  'Up': 'Upp',
  'Down': 'Ner',
  'Recently added': 'Nyligen tillagda',
  'Recently added channels': 'Nyligen tillagda kanaler',
  'Adds a TV tab group with the channels your playlists added in the last 14 days.':
      'Lägger till en TV-flikgrupp med kanalerna som dina spellistor fått de senaste 14 dagarna.',
  'No channels added in the last 14 days.':
      'Inga kanaler har lagts till de senaste 14 dagarna.',
  'Live buffer': 'Livebuffert',
  'Buffer': 'Buffert',
  'Gradual': 'Gradvis',
  'Hide short dropouts on live channels': 'Dölj korta avbrott på livekanaler',
  'Small (1.5 seconds)': 'Liten (1,5 sekunder)',
  'Gradual (starts fast, builds up)': 'Gradvis (startar snabbt, byggs upp)',
  'building at 96 % speed': 'byggs upp med 96 % hastighet',
  '4 seconds': '4 sekunder',
  '8 seconds': '8 sekunder',
  '12 seconds': '12 sekunder',
  '{size}. Live channels store this much before playing, so short dropouts from the server don\'t show. Bigger hides longer dropouts, but channels start later and play that much behind live. Applies from the next channel.':
      '{size}. Livekanaler lagrar så här mycket innan uppspelning, så att korta avbrott från servern inte syns. Större buffert döljer längre avbrott, men kanalerna startar senare och ligger så mycket efter live. Gäller från nästa kanal.',
  'Seasons': 'Säsonger',
  'Playlist editor (Test flight)': 'Spellisteditor (testversion)',
  'Add screen': 'Lägg till skärm',
  'Enlarge screen': 'Förstora skärm',
  'Equal screens': 'Lika stora skärmar',
  'Exit full screen': 'Lämna helskärm',
  'Remove screen': 'Ta bort skärm',
  '= audio follows the selected screen · OK for options · hold OK to enlarge':
      '= ljudet följer vald skärm · OK för alternativ · håll in OK för att förstora',
  'Search and add': 'Sök och lägg till',
  'Hide league names': 'Dölj liganamn',
  'Show league names': 'Visa liganamn',
  'Check up to 4 live games, then choose Open Multiview':
      'Markera upp till 4 livematcher och välj sedan Öppna Multivy',
  'Only live games can be added': 'Bara livematcher kan läggas till',
  'Multiview shows up to 4 screens': 'Multivy visar upp till 4 skärmar',
  'Check at least one live game': 'Markera minst en livematch',
  'Open Multiview ({n})': 'Öppna Multivy ({n})',
  'Play in Multiview': 'Spela i Multivy',
  'Check other live games to watch together':
      'Markera fler livematcher att titta på samtidigt',
  '{n} sources': '{n} källor',
  'Not listed yet': 'Inte med ännu',
  'The newest episode may not be in the catalog yet. Press Play to ask your sources.':
      'Det senaste avsnittet finns kanske inte i katalogen än. Tryck på Spela för att fråga dina källor.',
  'The channel stopped. Still trying to reconnect...':
      'Kanalen stoppades. Försöker ansluta igen...',
  'Software video': 'Programvarubaserad video',
  'Turn on if channels or movies stay black while the sound or the stream plays. Draws the video without the graphics card path. Uses more CPU on 4K. Applies from the next video.':
      'Slå på om kanaler eller filmer förblir svarta medan ljudet eller strömmen spelas. Ritar videon utan grafikkortsvägen. Använder mer processor vid 4K. Gäller från nästa video.',
  'For PCs where video stays black': 'För datorer där videon förblir svart',
  'Sync': 'Synka',
  'Keep your setup and watch progress together across devices':
      'Håll din uppsättning och dina tittarframsteg samman på alla enheter',
  'Keep your setup and watch progress together across devices. No account needed.':
      'Håll din uppsättning och dina tittarframsteg samman på alla enheter. Inget konto behövs.',
  'Restart now': 'Starta om nu',
  'Your playlists and sources from your other devices are ready. Restart VesperTV to load them.':
      'Dina spellistor och källor från dina andra enheter är klara. Starta om VesperTV för att läsa in dem.',
  'Some changes appear after you restart VesperTV. Profile photos stay on each device. Playlists imported from a file (USB drive, SD card or folder) do not sync: import the file on each device. Playlists added with a link or an Xtream login sync normally.':
      'Vissa ändringar syns först när du startat om VesperTV. Profilbilder stannar på varje enhet. Spellistor som importerats från en fil (USB-minne, SD-kort eller mapp) synkas inte: importera filen på varje enhet. Spellistor som lagts till med en länk eller en Xtream-inloggning synkas som vanligt.',
  'The sync code was reset on another device. Link this device again.':
      'Synkkoden återställdes på en annan enhet. Länka den här enheten igen.',
  'Not synced yet': 'Inte synkad än',
  'Last sync: {time}': 'Senaste synk: {time}',
  'Sync now': 'Synka nu',
  'Link a device': 'Länka en enhet',
  'Show recovery code': 'Visa återställningskod',
  'Reset sync code': 'Återställ synkkod',
  'Stop syncing on this device': 'Sluta synka på den här enheten',
  'Your data stays on this device. Other devices keep syncing.':
      'Dina data stannar på den här enheten. Andra enheter fortsätter synka.',
  'Set up sync': 'Ställ in synk',
  'I have a code': 'Jag har en kod',
  'Recovery code': 'Återställningskod',
  'Save this code. It\'s the only way back in if you lose all your devices. We can\'t recover it.':
      'Spara koden. Den är enda vägen tillbaka om du förlorar alla dina enheter. Vi kan inte återskapa den.',
  'On the other device, open Settings > Backup & devices > Sync > I have a code.':
      'Öppna Inställningar > Kopiering och enheter > Synk > Jag har en kod på den andra enheten.',
  'Expires in {time}': 'Går ut om {time}',
  'I saved my recovery code': 'Jag har sparat min återställningskod',
  'Enter your 26-character recovery code':
      'Ange din återställningskod på 26 tecken',
  'Enter the 16-digit link code shown on the other device':
      'Ange länkkoden på 16 siffror som visas på den andra enheten',
  'Use a link code': 'Använd en länkkod',
  'Use a recovery code': 'Använd en återställningskod',
  'Link code': 'Länkkod',
  'Join sync': 'Anslut till synk',
  'This sync already has {max} devices. Stop syncing on one of them, then try again. A device unused for 30 days frees its place on its own.':
      'Den här synken har redan {max} enheter. Sluta synka på en av dem och försök igen. En enhet som inte använts på 30 dagar lämnar sin plats av sig själv.',
  'Resetting the sync code removes all your encrypted data from the server. Every other device stops syncing and must be linked again with a new code. Save the new recovery code.':
      'När du återställer synkkoden tas alla dina krypterade data bort från servern. Alla andra enheter slutar synka och måste länkas igen med en ny kod. Spara den nya återställningskoden.',
  'This code works for one device, once. Create a new code to link another device.':
      'Koden fungerar för en enhet, en gång. Skapa en ny kod för att länka en till enhet.',
  'Sync a phone? Scan the QR code': 'Synka en mobil? Skanna QR-koden',
  'This device already syncs. To link it with the scanned code, stop syncing here first.':
      'Den här enheten synkar redan. Sluta synka här först för att länka den med den skannade koden.',
  'Join the sync of the device that showed this code? From then on both keep the same playlists, favourites and settings.':
      'Ansluta till synken på enheten som visade koden? Från och med då har båda samma spellistor, favoriter och inställningar.',
  'Guide transparency': 'Tablåns genomskinlighet',
  '{percent}%': '{percent}%',
  '0% is solid; 100% is clear.': '0 % är heltäckande, 100 % är genomskinligt.',
  'Football 🏈': 'Amerikansk fotboll 🏈',
  'Football ⚽': 'Fotboll ⚽',
  'Hockey 🏒': 'Ishockey 🏒',
  'Basketball 🏀': 'Basket 🏀',
  'Baseball ⚾': 'Baseboll ⚾',
  'Golf ⛳': 'Golf ⛳',
  'Fighting 🥊': 'Kampsport 🥊',
  'Motorsport 🏎️': 'Motorsport 🏎️',
  'Tennis 🎾': 'Tennis 🎾',
  'Rugby 🏉': 'Rugby 🏉',
  'Cricket 🏏': 'Cricket 🏏',
  'Darts 🎯': 'Dart 🎯',
  'Volleyball 🏐': 'Volleyboll 🏐',
  'Australian football 🏉': 'Australisk fotboll 🏉',
  'Hide Live TV': 'Dölj Live-tv',
  'Removes the Live TV tab.': 'Tar bort fliken Live-tv.',
  'Hide Sports Trak': 'Dölj Sports Trak',
  'Removes Sports Trak from navigation and turns off Sports Mode.':
      'Tar bort Sports Trak från navigeringen och stänger av sportläget.',
  'Choose which tabs to show.': 'Välj vilka flikar som ska visas.',
  'Alerts over other apps (beta)': 'Aviseringar över andra appar (beta)',
  'Checking overlay access…': 'Kontrollerar behörighet för överlägg…',
  'Overlay access granted': 'Behörighet för överlägg beviljad',
  'Open settings to allow overlays':
      'Öppna inställningar för att tillåta överlägg',
  'Overlay access not available': 'Behörighet för överlägg finns inte',
  'Open overlay settings': 'Öppna inställningar för överlägg',
  'Allow VesperTV to display over other apps, then return here.':
      'Tillåt VesperTV att visas över andra appar och gå sedan tillbaka hit.',
  'Test popup over other apps': 'Testruta över andra appar',
  'Overlay test running. Switch to another app.':
      'Överläggstest pågår. Byt till en annan app.',
  'Waits 10 seconds, shows a test card for 6 seconds, then stops.':
      'Väntar i 10 sekunder, visar ett testkort i 6 sekunder och stoppar sedan.',
  'Test popup in 10 seconds. Switch to another app.':
      'Testruta om 10 sekunder. Byt till en annan app.',
  'The overlay test could not start. Check overlay access and try again.':
      'Överläggstestet kunde inte startas. Kontrollera behörigheten och försök igen.',
  'Test finished. Check whether the popup appeared in the other app.':
      'Testet är klart. Kontrollera om rutan syntes i den andra appen.',
  'Overlay test cancelled.': 'Överläggstestet avbröts.',
  'The overlay test could not run on this device.':
      'Överläggstestet kunde inte köras på den här enheten.',
  'VesperTV overlay test': 'VesperTV överläggstest',
  'This test closes after 6 seconds.': 'Testet stängs efter 6 sekunder.',
  'Overlay tests': 'Överläggstester',
  'No delay': 'Ingen fördröjning',
  '{value} · sound later': '{value} · ljudet senare',
  '{value} · sound earlier': '{value} · ljudet tidigare',
  'Audio sync': 'Ljudsynk',
  'Sound ahead of the picture? Press Right. Sound late? Press Left. OK when it matches.':
      'Ligger ljudet före bilden? Tryck höger. Är ljudet sent? Tryck vänster. OK när det stämmer.',
  'Reset': 'Återställ',
  'Audio delay': 'Ljudfördröjning',
  'For sound that is ahead of or behind the picture. Also in the player: Audio sync.':
      'För ljud som ligger före eller efter bilden. Finns även i spelaren: Ljudsynk.',
  'Phone notifications': 'Mobilaviseringar',
  'Game reminders': 'Matchpåminnelser',
  'Goal alerts': 'Målaviseringar',
  'Following games': 'Följda matcher',
  'Following goals: {game}': 'Följer mål: {game}',
  'Starting now': 'Startar nu',
  'Stop': 'Stoppa',
  'Notify this phone for game reminders and subscribed goals, even when the app is closed. Saved for this viewer.':
      'Avisera den här mobilen om matchpåminnelser och prenumererade mål, även när appen är stängd. Sparas för den här tittaren.',
  'Game reminders and goal alerts while the app is closed':
      'Matchpåminnelser och målaviseringar när appen är stängd',
  '{home} vs {away}': '{home} mot {away}',
  'Channels list': 'Kanallista',
  'Stream info': 'Strominfo',
  'TV add-on': 'TV-tillägg',
  'TV add-on lists a source of live channels under Media Hub > Live TV (on by itself for TV-type add-ons).':
      'TV-tillägg listar en källa med livekanaler under Media Hub > Live-tv (på av sig självt för tillägg av TV-typ).',
  'No live channels. In Media Hub sources, turn on TV add-on for a source of live channels.':
      'Inga livekanaler. Slå på TV-tillägg för en källa med livekanaler i Media Hub-källorna.',
  '◀ Catch-up': '◀ Catch-up',
  'Sound ahead of the picture? Press Right. Sound late? Press Left. Hold to go faster. OK when it matches.':
      'Ligger ljudet före bilden? Tryck höger. Är ljudet sent? Tryck vänster. Håll in för att gå snabbare. OK när det stämmer.',
  'Subtitle sync': 'Undertextsynk',
  '{value} · subtitles later': '{value} · undertexterna senare',
  '{value} · subtitles earlier': '{value} · undertexterna tidigare',
  'Subtitles too early? Press Right. Too late? Press Left. Hold to go faster. OK when they match.':
      'Kommer undertexterna för tidigt? Tryck höger. För sent? Tryck vänster. Håll in för att gå snabbare. OK när de stämmer.',
  'Saved for this channel.': 'Sparat för den här kanalen.',
  'Saved for this title.': 'Sparat för den här titeln.',
  'Saved for every episode of this show.':
      'Sparat för alla avsnitt av den här serien.',
  'This removes it for every profile on this device. To hide it for this profile only, turn off Enabled instead.':
      'Det här tar bort den för alla profiler på den här enheten. Vill du bara dölja den för den här profilen, stäng i stället av Aktiverad.',
  'Enabled and Show under Other are your own for each profile; sources are shared on this device.':
      'Aktiverad och Visa under Övrigt gäller per profil. Källorna delas på den här enheten.',
  'Downloading playlist... {mb} MB': 'Laddar ner spellista... {mb} MB',
  'The server stopped sending the playlist after {mb} MB. Try again later.':
      'Servern slutade skicka spellistan efter {mb} MB. Försök igen senare.',
  'The server did not answer within {s} seconds.':
      'Servern svarade inte inom {s} sekunder.',
  'The server closed the connection without answering.':
      'Servern stängde anslutningen utan att svara.',
  'This is a VesperTV backup.': 'Det här är en VesperTV-säkerhetskopia.',
  'Only add its Media Hub sources': 'Lägg bara till dess Media Hub-källor',
  'Add M3U playlists, Media Hub sources or a backup from USB or external storage':
      'Lägg till M3U-spellistor, Media Hub-källor eller en säkerhetskopia från USB eller externt minne',
  'This device has no file picker. Copy the backup onto a USB drive and open it in Import from storage.':
      'Den här enheten har ingen filväljare. Kopiera säkerhetskopian till ett USB-minne och öppna den i Importera från lagring.',
  'Preparing {name} for faster starts. This happens once... {p}%':
      'Förbereder {name} för snabbare start. Det sker bara en gång... {p}%',
  'Goal disallowed after review': 'Målet underkändes efter granskning',
  'Score overturned after review': 'Ställningen ändrades efter granskning',
  'I did not hear anything.': 'Jag hörde ingenting.',
  'I did not understand "{text}". Try "play TSN 1", "what\'s on" or "open the movies". Add your own AI in Settings > Vesper AI for anything else.':
      'Jag förstod inte "{text}". Prova "play TSN 1", "what\'s on" eller "open the movies". Lägg till din egen AI i Inställningar > Vesper AI för allt annat.',
  'Opened {title}': 'Öppnade {title}',
  'Playing {title}': 'Spelar {title}',
  'Playing {game} on {title}': 'Spelar {game} på {title}',
  'Playing': 'Spelar',
  'Stopped': 'Stoppad',
  'Nothing is playing.': 'Inget spelas.',
  'now: {title}': 'nu: {title}',
  'next: {title} at {time}': 'nästa: {title} kl. {time}',
  'No guide for {title}.': 'Ingen tablå för {title}.',
  'That is not in the guide.': 'Det finns inte i tablån.',
  'No favourites yet.': 'Inga favoriter än.',
  'Added {title} to Favourites': 'Lade till {title} i Favoriter',
  'Removed {title} from Favourites': 'Tog bort {title} från Favoriter',
  'Nothing watched yet.': 'Inget sett än.',
  'No games today.': 'Inga matcher idag.',
  'today': 'idag',
  'tomorrow': 'imorgon',
  'yesterday': 'igår',
  'I could not find "{title}" in your playlists.':
      'Jag hittade inte "{title}" i dina spellistor.',
  'I could not find "{title}" in Media Hub.':
      'Jag hittade inte "{title}" i Media Hub.',
  'No channel shows a {title} game today.':
      'Ingen kanal visar en {title}-match idag.',
  'I could not find the channel "{title}".':
      'Jag hittade inte kanalen "{title}".',
  'That section is hidden.': 'Den delen är dold.',
  'This channel cannot be rewound.':
      'Den här kanalen kan inte spolas tillbaka.',
  'Not available on Windows yet.': 'Finns inte för Windows än.',
  'No next episode.': 'Inget nästa avsnitt.',
  'No previous episode.': 'Inget föregående avsnitt.',
  'No subtitles in this file.': 'Ingen undertext i den här filen.',
  'This stream has no audio tracks to choose from.':
      'Den här strömmen har inga ljudspår att välja bland.',
  'That language is not in this stream.':
      'Det språket finns inte i den här strömmen.',
  'This channel has no closed captions.':
      'Den här kanalen har ingen dövtextning.',
  'No subtitles in that language.': 'Ingen undertext på det språket.',
  'That did not work.': 'Det fungerade inte.',
  'Talk from my phone': 'Prata från mobilen',
  'Scan with your phone. Works on any network, and the page has its own microphone button.':
      'Skanna med mobilen. Fungerar på alla nätverk, och sidan har en egen mikrofonknapp.',
  'Scan with your phone on the same Wi-Fi as this TV, then type or tap the microphone on your phone\'s keyboard.':
      'Skanna med mobilen på samma wifi som den här tv:n, skriv sedan eller tryck på mikrofonen på mobilens tangentbord.',
  'This TV is not on a Wi-Fi or wired network.':
      'Den här tv:n är inte ansluten till wifi eller kabelnätverk.',
  'Same Wi-Fi instead': 'Samma wifi i stället',
  'Phone not on this Wi-Fi?': 'Är mobilen inte på det här wifi-nätet?',
  'AI app': 'AI-app',
  'VesperTV may not use the microphone. Allow it in Android Settings > Apps > VesperTV, or type instead.':
      'VesperTV får inte använda mikrofonen. Tillåt det i Android-inställningar > Appar > VesperTV, eller skriv i stället.',
  'Voice needs the internet.': 'Röststyrning kräver internet.',
  'The microphone is busy. Try again.': 'Mikrofonen är upptagen. Försök igen.',
  'Voice is not available on this device. Type, or talk from your phone.':
      'Röststyrning finns inte på den här enheten. Skriv, eller prata från mobilen.',
  'Press Talk and say what you want to watch.':
      'Tryck på Prata och säg vad du vill titta på.',
  'Type what you want, or talk from your phone.':
      'Skriv vad du vill, eller prata från mobilen.',
  'Listening...': 'Lyssnar...',
  'Thinking...': 'Tänker...',
  'Built-in commands': 'Inbyggda kommandon',
  'Or type here': 'Eller skriv här',
  'Talk': 'Prata',
  'Try: "play TSN 1", "what\'s on", "pause", "go back 30 seconds", "open the movies", "put on the Habs game".':
      'Prova: "play TSN 1", "what\'s on", "pause", "go back 30 seconds", "open the movies", "put on the Habs game".',
  'Learned: {key}': 'Inlärd: {key}',
  'Vesper uses its built-in commands only.':
      'Vesper använder bara sina inbyggda kommandon.',
  'Saved. Add the model name (and the key for OpenAI).':
      'Sparat. Lägg till modellnamnet (och nyckeln för OpenAI).',
  'Saved. Add your key to use it.':
      'Sparat. Lägg till din nyckel för att använda den.',
  'Saved — it answered: {text}': 'Sparat. Den svarade: {text}',
  'Your AI key': 'Din AI-nyckel',
  'Tell VesperTV what you want: "play TSN 1", "what\'s on", "pause", "go back 30 seconds", "put on the Habs game". Everyday commands work without any AI. Add your own AI below for anything else ("make me a movie night list", "hide every Turkish group"), or link the AI app you already use.':
      'Säg till VesperTV vad du vill: "play TSN 1", "what\'s on", "pause", "go back 30 seconds", "put on the Habs game". Vardagliga kommandon fungerar utan AI. Lägg till din egen AI nedan för allt annat ("gör en filmkvällslista åt mig", "dölj alla turkiska grupper"), eller länka AI-appen du redan använder.',
  'Talk to Vesper now': 'Prata med Vesper nu',
  'Opens the Vesper panel': 'Öppnar Vesper-panelen',
  'Voice': 'Röst',
  'Remote voice button opens Vesper': 'Fjärrens rösknapp öppnar Vesper',
  'The microphone / search button of your remote, while VesperTV is open. Off: it opens the device\'s own assistant.':
      'Mikrofon- eller sökknappen på din fjärr, medan VesperTV är öppet. Av: den öppnar enhetens egen assistent.',
  'Press your remote\'s button now...': 'Tryck på knappen på din fjärr nu...',
  'Teach it your remote\'s button': 'Lär in fjärrens knapp',
  'For a remote whose button is not found by itself':
      'För en fjärr där knappen inte hittas av sig själv',
  'Forget the learned button': 'Glöm den inlärda knappen',
  'If nothing happens, your TV keeps that button for its own assistant (Fire TV always does). Use Talk to Vesper, the mic in Search, or your phone.':
      'Om inget händer behåller tv:n knappen för sin egen assistent (Fire TV gör alltid det). Använd Prata med Vesper, mikrofonen i Sök eller mobilen.',
  'Read replies aloud': 'Läs upp svar',
  'A QR code for your phone: type or speak there':
      'En QR-kod för mobilen: skriv eller tala där',
  'Make Vesper the TV\'s assistant (advanced)':
      'Gör Vesper till tv:ns assistent (avancerat)',
  'On some Android TV boxes the remote\'s assistant button can open Vesper even outside VesperTV. From a computer with ADB connected to the box, run:':
      'På vissa Android TV-boxar kan fjärrens assistentknapp öppna Vesper även utanför VesperTV. Kör detta från en dator med ADB ansluten till boxen:',
  'To undo it, pick your assistant again in the TV\'s settings (Apps > Default apps > Assistant), or run: adb shell settings delete secure assistant. Google TV and Fire TV may ignore it.':
      'Du ångrar det genom att välja din assistent igen i tv:ns inställningar (Appar > Standardappar > Assistent), eller genom att köra: adb shell settings delete secure assistant. Google TV och Fire TV kan ignorera det.',
  'Your AI': 'Din AI',
  'Bring your own AI key: VesperTV sends what you say and what it finds in your playlists straight to that AI, never through us. You pay the AI service for what you use.':
      'Ta med din egen AI-nyckel: VesperTV skickar det du säger och det den hittar i dina spellistor direkt till den AI:n, aldrig via oss. Du betalar AI-tjänsten för det du använder.',
  'OpenAI-compatible': 'OpenAI-kompatibel',
  'Key from console.anthropic.com. Models: {list}.':
      'Nyckel från console.anthropic.com. Modeller: {list}.',
  'Key from aistudio.google.com.': 'Nyckel från aistudio.google.com.',
  'OpenAI, or any service with the same API (OpenRouter, Groq, Mistral, a local Ollama or LM Studio): its address, model name and key.':
      'OpenAI, eller valfri tjänst med samma API (OpenRouter, Groq, Mistral, en lokal Ollama eller LM Studio): dess adress, modellnamn och nyckel.',
  'Model': 'Modell',
  'Default: {model}': 'Standard: {model}',
  'API key': 'API-nyckel',
  'Address': 'Adress',
  'Save and test': 'Spara och testa',
  'Key from phone': 'Nyckel från mobilen',
  'AI apps': 'AI-appar',
  'Use VesperTV from the AI app you already have (Claude, ChatGPT or any app with MCP connectors), on your phone or computer, by voice or text, with your own subscription. Plays and changes are confirmed on the TV.':
      'Använd VesperTV från AI-appen du redan har (Claude, ChatGPT eller valfri app med MCP-kopplingar), på mobilen eller datorn, med röst eller text, med din egen prenumeration. Uppspelning och ändringar bekräftas på tv:n.',
  'Let AI apps control VesperTV': 'Låt AI-appar styra VesperTV',
  'Requests pass through the VesperTV relay to this TV while the app is open. The relay keeps nothing.':
      'Förfrågningar går via VesperTV-reläet till den här tv:n medan appen är öppen. Reläet sparar ingenting.',
  'Scan with your phone to copy this connector address, then add it in your AI app:':
      'Skanna med mobilen för att kopiera den här kopplingsadressen och lägg sedan till den i din AI-app:',
  'Claude: Settings > Connectors > Add custom connector. ChatGPT: Settings > Connectors > Create (developer mode, no authentication).':
      'Claude: Inställningar > Kopplingar > Lägg till anpassad koppling. ChatGPT: Inställningar > Kopplingar > Skapa (utvecklarläge, ingen autentisering).',
  'Connecting to the relay...': 'Ansluter till reläet...',
  'Connected to the relay': 'Ansluten till reläet',
  'Keep this address private: anyone with it can control VesperTV while it is open.':
      'Håll adressen privat: alla som har den kan styra VesperTV medan det är öppet.',
  'Ask on the TV first': 'Fråga på tv:n först',
  'Playing, hiding, changing settings or clearing history from an AI app waits for OK on the TV.':
      'Uppspelning, döljande, ändrade inställningar eller rensad historik från en AI-app väntar på OK på tv:n.',
  'Reset the address': 'Återställ adressen',
  'The old address stops working; add the new one':
      'Den gamla adressen slutar fungera. Lägg till den nya',
  'Recent requests': 'Senaste förfrågningar',
  'Talk to VesperTV with your remote\'s microphone, your phone or by typing. Bring your own AI for more, or link the AI app you already use.':
      'Prata med VesperTV med fjärrens mikrofon, mobilen eller genom att skriva. Ta med din egen AI för mer, eller länka AI-appen du redan använder.',
  'Voice, your own AI, AI apps': 'Röst, din egen AI, AI-appar',
  'An AI app wants to play {title}.': 'En AI-app vill spela {title}.',
  'An AI app wants to open {title}.': 'En AI-app vill öppna {title}.',
  'An AI app wants to hide {count} groups ({words}).':
      'En AI-app vill dölja {count} grupper ({words}).',
  'An AI app wants to delete your group {group}.':
      'En AI-app vill ta bort din grupp {group}.',
  'An AI app wants to show {count} groups ({words}).':
      'En AI-app vill visa {count} grupper ({words}).',
  'An AI app wants {game} to play on {channel} in {tab}.':
      'En AI-app vill att {game} spelas på {channel} i {tab}.',
  'An AI app wants to set the channels of {count} games in {tab}.':
      'En AI-app vill ställa in kanalerna för {count} matcher i {tab}.',
  'An AI app wants to switch to the profile {name}.':
      'En AI-app vill byta till profilen {name}.',
  'An AI app wants to create the kids profile {name}.':
      'En AI-app vill skapa barnprofilen {name}.',
  'An AI app wants to create the profile {name}.':
      'En AI-app vill skapa profilen {name}.',
  'An AI app wants to rename the profile {name} to {new}.':
      'En AI-app vill byta namn på profilen {name} till {new}.',
  'Delete the profile {name}? Its favourites and history are deleted too.':
      'Ta bort profilen {name}? Dess favoriter och historik tas också bort.',
  'An AI app wants to let {name} see {count} groups ({words}).':
      'En AI-app vill låta {name} se {count} grupper ({words}).',
  'An AI app wants to block {count} groups ({words}) for {name}.':
      'En AI-app vill blockera {count} grupper ({words}) för {name}.',
  'An AI app wants to change the parental PIN.':
      'En AI-app vill ändra föräldrakoden.',
  'An AI app wants to edit your playlist: {what}.':
      'En AI-app vill ändra din spellista: {what}.',
  'An AI app wants to undo its playlist change: {what}.':
      'En AI-app vill ångra sin ändring av spellistan: {what}.',
  '{n} channels hidden': '{n} kanaler dolda',
  '{n} channels shown again': '{n} kanaler visas igen',
  '{n} channels renamed': '{n} kanaler omdöpta',
  'fallback channels changed': 'reservkanaler ändrade',
  'rules changed': 'regler ändrade',
  'settings changed': 'inställningar ändrade',
  'Nothing found.': 'Hittade inget.',
  'No channel in your playlists carries {game}.':
      'Ingen kanal i dina spellistor sänder {game}.',
  'Main guide': 'Huvudtablå',
  'Extra guide {number}': 'Extra tablå {number}',
  'Use EPG logo': 'Använd EPG-logotyp',
  'Use provider logo': 'Använd leverantörens logotyp',
  'All guide sources': 'Alla tablåkällor',
  'No EPG logo': 'Ingen EPG-logotyp',
  'Logo selected. Save changes to apply it.':
      'Logotyp vald. Spara ändringarna för att använda den.',
  'Provider logo selected. Save changes to apply it.':
      'Leverantörens logotyp vald. Spara ändringarna för att använda den.',
  'The viewer changed. Reopen the playlist editor.':
      'Tittaren byttes. Öppna spellisteditorn igen.',
  'Logo URLs must be HTTP(S) links of at most 1000 characters.':
      'Logotyp-URL:er måste vara HTTP(S)-länkar på högst 1000 tecken.',
  'Guide sources': 'Tablåkällor',
  'Guide and logo': 'Tablå och logotyp',
  'Using the channel\'s default guide match.':
      'Använder kanalens standardmatchning mot tablån.',
  'The TV is loading the guide. Search again when it finishes.':
      'Tv:n läser in tablån. Sök igen när den är klar.',
  'No matching guide channels. Try fewer words or Update EPG Now.':
      'Inga matchande tablåkanaler. Prova färre ord eller Uppdatera EPG nu.',
  'Decoder': 'Avkodare',
  'Software': 'Programvara',
  'Hardware ({api})': 'Hårdvara ({api})',
  'Stream details from a button in the player bar':
      'Strömdetaljer från en knapp i spelarfältet',
  'Adds a Data pool button to the player bar (or press I) that opens a card with the stream\'s details: resolution, frame rate, codecs, bitrate, quality variants, audio tracks, buffer, HDR and decoder.':
      'Lägger till en Datapool-knapp i spelarfältet (eller tryck I) som öppnar ett kort med strömmens detaljer: upplösning, bildfrekvens, kodekar, bithastighet, kvalitetsvarianter, ljudspår, buffert, HDR och avkodare.',
  'Arrows or a click swap · Esc to finish':
      'Pilar eller ett klick byter plats · Esc för att avsluta',
  'Recent': 'Senaste',
  'Start over': 'Börja om',
  'Stretched': 'Utsträckt',
  'Crop': 'Beskär',
  'Fit height': 'Anpassa höjd',
  'Fit width': 'Anpassa bredd',
  'Slight zoom': 'Lätt zoom',
  'Cinema zoom': 'Biozoom',
  'Fit': 'Anpassa',
  'Fill': 'Fyll',
  'Your watch list is empty.': 'Min lista är tom.',
  'Added {title} to your watch list': 'Lade till {title} i Min lista',
  '{title} is already on your watch list': '{title} finns redan i Min lista',
  'Ask me anything about what\'s on: "play TSN 1", "what\'s on tonight", "put on the Habs game", "make me a movie night list for Friday", "hide every Turkish group", "go back 30 seconds".':
      'Fråga mig vad som helst om vad som visas: "spela TSN 1", "vad är på ikväll", "sätt på Habs-matchen", "gör en filmkvällslista åt mig för fredag", "dölj alla turkiska grupper", "gå bakåt 30 sekunder".',
  'Try: "play TSN 1", "what\'s on", "pause", "go back 30 seconds", "open the movies", "put on the Habs game", "add this to my watch list". Add your own AI in Settings > Vesper AI for anything else.':
      'Prova: "play TSN 1", "what\'s on", "pause", "go back 30 seconds", "open the movies", "put on the Habs game", "add this to my watch list". Lägg till din egen AI i Inställningar > Vesper AI för allt annat.',
  'Vesper shortcut': 'Vesper-genväg',
  'A ✨ Vesper 🎙️ row in the TV menu, under Search (a mic in the phone header).':
      'En rad ✨ Vesper 🎙️ i tv-menyn, under Sök (en mikrofon i mobilens sidhuvud).',
  'Things to ask': 'Saker att fråga om',
  'Without any AI (remote, typing or phone):':
      'Utan AI (fjärr, skrivet eller mobil):',
  '"play TSN 1" · "mets RDS" · "pause" · "go back 30 seconds" · "next channel" · "next episode" · "back to live" · "what\'s on" · "what\'s on TSN 1" · "when is the Simpsons on" · "open the movies" · "search for Dune" · "put on the Habs game" · "today\'s games" · "add this to my watch list" · "my favourites" · "help"':
      '"play TSN 1" · "mets RDS" · "pause" · "go back 30 seconds" · "next channel" · "next episode" · "back to live" · "what\'s on" · "what\'s on TSN 1" · "when is the Simpsons on" · "open the movies" · "search for Dune" · "put on the Habs game" · "today\'s games" · "add this to my watch list" · "my favourites" · "help"',
  'With your AI, or from Claude / ChatGPT:':
      'Med din AI, eller från Claude / ChatGPT:',
  '"make me a movie night list for Friday" (it goes on your watch list on Home) · "hide every Turkish group" · "what crime shows do I have?" · "is the Leafs game on, and on which channel?" · "play the newest episode of something like Severance" · "pause the TV" · "tell the TV dinner is ready"':
      '"gör en filmkvällslista åt mig för fredag" (den hamnar i Min lista på Hem) · "dölj alla turkiska grupper" · "vilka deckarserier har jag?" · "går Leafs-matchen, och på vilken kanal?" · "spela senaste avsnittet av något som liknar Severance" · "pausa tv:n" · "säg till tv:n att middagen är klar"',
  'Added to watch list': 'Tillagd i Min lista',
  'Removed from watch list': 'Borttagen från Min lista',
  'This title\'s Media Hub source is not available.':
      'Den här titelns Media Hub-källa är inte tillgänglig.',
  'Nothing on your watch list yet. Open a movie or show and choose Watch list.':
      'Inget i Min lista än. Öppna en film eller serie och välj Min lista.',
  'Hold OK on a title to take it off the list.':
      'Håll in OK på en titel för att ta bort den från listan.',
  'Continue Watching · Media Hub': 'Fortsätt titta · Media Hub',
  'Mark as done': 'Markera som klar',
  'Mark as not done': 'Markera som inte klar',
  'Hold OK on a title to mark it done or take it off the list.':
      'Håll in OK på en titel för att markera den som klar eller ta bort den från listan.',
  'Watch list': 'Min lista',
  'Remove from watch list': 'Ta bort från Min lista',
  'turn on': 'slå på',
  'turn off': 'stäng av',
  'Hide scores': 'Dölj ställning',
  'Clear Media Hub history': 'Rensa Media Hub-historik',
  'An AI app wants to change settings: {what}.':
      'En AI-app vill ändra inställningar: {what}.',
  'An AI app wants to: {what}.': 'En AI-app vill: {what}.',
  'An AI app wants to clear your watch list.':
      'En AI-app vill rensa Min lista.',
  'Game card size': 'Matchkortens storlek',
  'Smaller cards for sitting closer to the TV':
      'Mindre kort för dig som sitter närmare tv:n',
  'Medium': 'Medel',
  'The original size, for watching from across the room':
      'Originalstorleken, för tittning från andra sidan rummet',
  'Smaller cards, more games on screen': 'Mindre kort, fler matcher på skärmen',
  'The most games on screen, for sitting close to the TV':
      'Flest matcher på skärmen, för dig som sitter nära tv:n',
  'Changes the game cards in {tab} rows, See all and Live now. Large is the original size. Saved for this viewer.':
      'Ändrar matchkorten i raderna i {tab}, Visa alla och Live nu. Stor är originalstorleken. Sparas för den här tittaren.',
  'This TV is on a VPN, so this code goes through the internet.':
      'Den här tv:n använder ett VPN, så koden går via internet.',
  'Page does not open? A VPN on this TV can block it: use "Phone not on this Wi-Fi?" below.':
      'Öppnas inte sidan? Ett VPN på den här tv:n kan blockera den: använd "Är mobilen inte på det här wifi-nätet?" nedan.',
  'Games layout': 'Matchlayout',
  'Game cards, or a TV guide-style list':
      'Matchkort eller en lista i tablåstil',
  'Cards': 'Kort',
  'Game cards in rows': 'Matchkort i rader',
  'A TV guide-style list, one game per row':
      'En lista i tablåstil, en match per rad',
  'Guide lists the day\'s games under the matchup, one per row, with the league, the score or start time and the channel. Moving through the leagues on the left shows their games. OK watches, OK again is full screen, hold OK opens the game menu. Cards stays the default. Saved for this viewer.':
      'Tablån listar dagens matcher under motståndarna, en per rad, med liga, ställning eller starttid och kanal. När du går bland ligorna till vänster visas deras matcher. OK för att titta, OK igen för helskärm, håll in OK för matchmenyn. Kort är fortfarande standard. Sparas för den här tittaren.',
  'OK: watch  ·  OK again: full screen  ·  Hold OK: game menu':
      'OK: titta  ·  OK igen: helskärm  ·  Håll in OK: matchmeny',
  'Sort favourites': 'Sortera favoriter',
  'Revert to original order': 'Återgå till ursprunglig ordning',
  'the app\'s own storage': 'appens egen lagring',
  'Export a backup': 'Exportera en säkerhetskopia',
  'Save a backup file anywhere on this Mac':
      'Spara en säkerhetskopia var som helst på den här Macen',
  'Backup exported.': 'Säkerhetskopian exporterades.',
  'TV home screen': 'Tv:ns startskärm',
  'Show on the TV home screen': 'Visa på tv:ns startskärm',
  'Continue watching and your Watch list in the launcher\'s Watch Next row, plus a row of your favourite channels. For Android TV launchers such as Projectivy.':
      'Fortsätt titta och Min lista i startprogrammets rad Titta härnäst, plus en rad med dina favoritkanaler. För Android TV-startprogram som Projectivy.',
  'Continue watching and favourites on the TV launcher':
      'Fortsätt titta och favoriter i tv:ns startprogram',
  'Picture-in-picture': 'Bild-i-bild',
  'Picture-in-picture isn\'t available for this stream. It works with live channels from Xtream playlists and MP4 files.':
      'Bild-i-bild finns inte för den här strömmen. Det fungerar med livekanaler från Xtream-spellistor och MP4-filer.',
  'Picture-in-picture couldn\'t open this stream.':
      'Bild-i-bild kunde inte öppna den här strömmen.',
  'Opening picture-in-picture…': 'Öppnar bild-i-bild…',
  'Playing in picture-in-picture': 'Spelar i bild-i-bild',
  'Watch here': 'Titta här',
  'VesperTV may not use the microphone. Allow Microphone and Speech Recognition in Settings > VesperTV, or type instead.':
      'VesperTV får inte använda mikrofonen. Tillåt Mikrofon och Taligenkänning i Inställningar > VesperTV, eller skriv i stället.',
  'Like watching': 'Som vid tittande',
  'No limit': 'Ingen gräns',
  '{n} Mbit/s': '{n} Mbit/s',
  'Tonight at {time}': 'Ikväll kl. {time}',
  'Today at {time}': 'Idag kl. {time}',
  'Tomorrow at {time}': 'Imorgon kl. {time}',
  'Download set for {when}. It shows in Recordings.':
      'Nedladdning inställd till {when}. Den visas i Inspelningar.',
  'Downloading. It shows in Recordings.':
      'Laddar ner. Den visas i Inspelningar.',
  'About {size}': 'Cirka {size}',
  'about {time} at your speed limit ({speed})':
      'cirka {time} med din hastighetsgräns ({speed})',
  'Network folder': 'Nätverksmapp',
  '{free} free': '{free} ledigt',
  'Download "{title}"': 'Ladda ner "{title}"',
  'Download {n} episodes': 'Ladda ner {n} avsnitt',
  'A download uses one connection to your provider. On an account with only one, it waits while you watch. It can slow your stream on Wi-Fi, and some providers don\'t allow downloads.':
      'En nedladdning använder en anslutning till din leverantör. Har kontot bara en, väntar nedladdningen medan du tittar. Den kan göra din ström långsammare på wifi, och vissa leverantörer tillåter inte nedladdningar.',
  'It can slow what you watch on Wi-Fi while it runs.':
      'Den kan göra det du tittar på långsammare på wifi medan den pågår.',
  'Best: download overnight.': 'Bäst: ladda ner över natten.',
  'Saves to {where}': 'Sparas i {where}',
  '◀ ▶ change the time': '◀ ▶ ändra tiden',
  'Tap the arrows to change the time': 'Tryck på pilarna för att ändra tiden',
  'Download now': 'Ladda ner nu',
  'Waits while you watch, if your account has one connection':
      'Väntar medan du tittar, om ditt konto har en anslutning',
  'Download': 'Ladda ner',
  'Download at {time}': 'Ladda ner kl. {time}',
  'Waiting to download': 'Väntar på nedladdning',
  'Downloading {pct}%': 'Laddar ner {pct}%',
  'Downloading {size}': 'Laddar ner {size}',
  'Downloaded': 'Nedladdad',
  'Download stopped': 'Nedladdningen stoppades',
  'Play what\'s downloaded': 'Spela det som är nedladdat',
  '{done} of {total}': '{done} av {total}',
  'Resume download': 'Återuppta nedladdning',
  'Instead of {time}': 'I stället för {time}',
  'Cancel download': 'Avbryt nedladdning',
  'Stop download': 'Stoppa nedladdning',
  'Keeps what has been downloaded': 'Behåller det som redan laddats ner',
  'Delete download': 'Ta bort nedladdning',
  'Not enough storage space': 'Inte tillräckligt med lagringsutrymme',
  'Bigger than the space left for recordings':
      'Större än utrymmet som finns kvar för inspelningar',
  'The source sent a short clip, not the file. Try again later or pick another stream.':
      'Källan skickade ett kort klipp, inte filen. Försök igen senare eller välj en annan ström.',
  'This stream is a playlist (HLS), not a file. It can\'t be downloaded.':
      'Den här strömmen är en spellista (HLS), inte en fil. Den kan inte laddas ner.',
  'Connecting…': 'Ansluter…',
  'Connected. {free} free.': 'Ansluten. {free} ledigt.',
  'Connected.': 'Ansluten.',
  'Couldn\'t use this folder: {reason}':
      'Det gick inte att använda mappen: {reason}',
  'Saved. Recordings and downloads go to the network folder.':
      'Sparat. Inspelningar och nedladdningar hamnar i nätverksmappen.',
  'Record and download to a shared folder on a computer or NAS on your network, instead of this device. On Windows: right-click a folder > Properties > Sharing.':
      'Spela in och ladda ner till en delad mapp på en dator eller NAS i ditt nätverk i stället för på den här enheten. I Windows: högerklicka på en mapp > Egenskaper > Delning.',
  'The user name and password stay on this device. Wi-Fi carries the video twice (in, then to the folder), so a wired connection or overnight downloads work best.':
      'Användarnamn och lösenord stannar på den här enheten. Wifi bär videon två gånger (in, sedan till mappen), så kabelanslutning eller nedladdning över natten fungerar bäst.',
  'Shared folder': 'Delad mapp',
  'Folder inside it (made if missing)': 'Mapp i den (skapas om den saknas)',
  'User name (empty for a guest share)': 'Användarnamn (tomt för gästdelning)',
  'Test': 'Testa',
  'Save and use it': 'Spara och använd',
  'Network folders don\'t work on this device':
      'Nätverksmappar fungerar inte på den här enheten',
  'Wrong user name or password, or no access to this folder':
      'Fel användarnamn eller lösenord, eller ingen åtkomst till mappen',
  'No shared folder with that name': 'Ingen delad mapp med det namnet',
  'The computer didn\'t answer': 'Datorn svarade inte',
  'Address not found': 'Adressen hittades inte',
  'Can\'t reach the computer (is it on, and sharing turned on?)':
      'Det går inte att nå datorn (är den på och är delning aktiverad?)',
  'Address and shared folder are needed': 'Adress och delad mapp krävs',
  'About the video\'s own bitrate: to the provider it looks like someone watching. The safest choice.':
      'Ungefär videons egen bithastighet: för leverantören ser det ut som att någon tittar. Det säkraste valet.',
  'As fast as the source sends. Some providers don\'t allow this.':
      'Så fort källan skickar. Vissa leverantörer tillåter inte det.',
  'At most this speed.': 'Högst den här hastigheten.',
  'Downloads': 'Nedladdningar',
  'Speed limit: {speed}': 'Hastighetsgräns: {speed}',
  'Always slower while you watch something.':
      'Alltid långsammare medan du tittar på något.',
  'Suggested start: {time}': 'Föreslagen start: {time}',
  'What Download offers first: overnight, while nobody watches':
      'Vad Ladda ner föreslår först: över natten, när ingen tittar',
  'Save recordings and downloads to': 'Spara inspelningar och nedladdningar i',
  'Set up a network folder': 'Ställ in en nätverksmapp',
  'Network folder settings': 'Inställningar för nätverksmapp',
  'A shared folder on a computer or NAS (SMB)':
      'En delad mapp på en dator eller NAS (SMB)',
  'Downloads: the Download button on a movie or show page.':
      'Nedladdningar: knappen Ladda ner på sidan för en film eller serie.',
  'Downloading': 'Laddar ner',
  'Waiting': 'Väntar',
  'Waits for a free connection': 'Väntar på en ledig anslutning',
  'Waiting its turn': 'Väntar på sin tur',
  'Downloaded · {size}': 'Nedladdad · {size}',
  'Interrupted · {pct}': 'Avbruten · {pct}',
  'Stopped · {pct}': 'Stoppad · {pct}',
  'This episode: {code}': 'Det här avsnittet: {code}',
  '{season}: all {n} episodes': '{season}: alla {n} avsnitt',
  '{season}: the {n} not downloaded yet':
      '{season}: de {n} som inte är nedladdade än',
  '{n} without a downloadable stream, left out.':
      '{n} utan nedladdningsbar ström, utelämnade.',
  'Typing a folder address and password with a remote is painful. Scan this code with your phone camera and fill them in there — they appear here for you to check and save.':
      'Det är krångligt att skriva mappadress och lösenord med en fjärr. Skanna koden med mobilkameran och fyll i dem där: de visas här så att du kan kontrollera och spara.',
  'Check the details here, then press Save and use it.':
      'Kontrollera uppgifterna här och tryck sedan på Spara och använd.',
  'Home wallpaper': 'Bakgrundsbild för Hem',
  'Shows behind Home when the card you are on has no picture of its own, instead of the live channels\' colours.':
      'Visas bakom Hem när kortet du står på saknar egen bild, i stället för livekanalernas färger.',
  'Could not read the picture. Choose a JPEG or PNG under 15 MB.':
      'Det gick inte att läsa bilden. Välj en JPEG eller PNG under 15 MB.',
  'On: your picture shows behind Home.': 'På: din bild visas bakom Hem.',
  'A picture of your own behind Home.': 'Din egen bild bakom Hem.',
  'Hide Downloads': 'Dölj Nedladdningar',
  'Removes the Downloads tab.': 'Tar bort fliken Nedladdningar.',
  'Speed, space and where downloads are saved':
      'Hastighet, utrymme och var nedladdningar sparas',
  'Space for downloads: {gb} GB': 'Utrymme för nedladdningar: {gb} GB',
  '{used} used. Downloads stop when this is full or the drive has less than 1 GB left.':
      '{used} använt. Nedladdningarna stoppas när det är fullt eller disken har mindre än 1 GB kvar.',
  'Save downloads to': 'Spara nedladdningar i',
  'This computer': 'Den här datorn',
  'Download set for {when}. It shows in Downloads.':
      'Nedladdning inställd till {when}. Den visas i Nedladdningar.',
  'Downloading. It shows in Downloads.':
      'Laddar ner. Den visas i Nedladdningar.',
  'VesperTV has to be open then (minimized is fine).':
      'VesperTV måste vara öppet då (minimerat går bra).',
  'Record this show': 'Spela in det här programmet',
  'Record series…': 'Spela in serie…',
  'Record series': 'Spela in serie',
  'Every showing of {title} on this channel':
      'Varje sändning av {title} på den här kanalen',
  'Every showing of {title} on {channel}':
      'Varje sändning av {title} på {channel}',
  'Stop series recording': 'Stoppa serieinspelning',
  'Series recording stopped. Recordings made stay.':
      'Serieinspelningen stoppades. Redan gjorda inspelningar finns kvar.',
  'Recordings made stay.': 'Redan gjorda inspelningar finns kvar.',
  'Cancels {count} scheduled. Recordings made stay.':
      'Avbryter {count} schemalagda. Redan gjorda inspelningar finns kvar.',
  'Every airing': 'Varje sändning',
  'Skip repeats': 'Hoppa över repriser',
  'Not an episode it already has (same guide description)':
      'Inte ett avsnitt som redan finns (samma tablåbeskrivning)',
  'Series recording on. Airings are added as the guide lists them.':
      'Serieinspelning på. Sändningar läggs till när tablån listar dem.',
  'Series recording on: {count} scheduled':
      'Serieinspelning på: {count} schemalagda',
  '{count} skipped (no free connection)':
      '{count} överhoppade (ingen ledig anslutning)',
  'Series recordings': 'Serieinspelningar',
  'Waiting for the guide': 'Väntar på tablån',
  '{count} scheduled': '{count} schemalagda',
  'Next: {when}': 'Nästa: {when}',
  'No repeats': 'Inga repriser',
  'Compact UI': 'Kompakt gränssnitt',
  'Smaller tabs, groups and channel rows so more fit on screen. Just for this profile.':
      'Mindre flikar, grupper och kanalrader så att mer ryms på skärmen. Bara för den här profilen.',
  'Playlists & sources': 'Spellistor och källor',
  'Where your channels, movies and shows come from.':
      'Varifrån dina kanaler, filmer och serier kommer.',
  'TV guide (EPG)': 'Tv-tablå (EPG)',
  'Appearance': 'Utseende',
  'Colours, language, Home, tabs and how lists look.':
      'Färger, språk, Hem, flikar och hur listor ser ut.',
  'Look': 'Utseende',
  'The colour of the focus outline, the selected tab and badges. Each profile has its own.':
      'Färgen på fokusramen, den valda fliken och märkena. Varje profil har sin egen.',
  'Language and clock': 'Språk och klocka',
  'A picture of your own behind Home and Settings, just for this profile.':
      'En egen bild bakom Hem och Inställningar, bara för den här profilen.',
  'Profiles row on Home': 'Profilrad på Hem',
  'The profile cards at the top of Home.': 'Profilkorten högst upp på Hem.',
  'Catch-up group': 'Catch-up-grupp',
  'The TV tab\'s Catch-up row (every channel you can replay).':
      'Raden Catch-up i fliken TV (varje kanal du kan spela upp i efterhand).',
  'Movies & TV Shows': 'Filmer och serier',
  'Audio & subtitles': 'Ljud och undertext',
  'On TV show episodes, the Up Next card counts down and the next episode starts by itself. Never: no countdown; the episode plays to its end.':
      'På serieavsnitt räknar kortet Nästa ner och nästa avsnitt startar av sig självt. Aldrig: ingen nedräkning, avsnittet spelas till slutet.',
  'Profiles & startup': 'Profiler och start',
  'Who is watching, and what happens when the app opens.':
      'Vem som tittar och vad som händer när appen öppnas.',
  'Resume last channel': 'Återuppta senaste kanal',
  'What plays after the splash.': 'Vad som spelas efter startbilden.',
  'What plays after the splash. Off: nothing plays at startup (a "Hold > to resume" reminder instead).':
      'Vad som spelas efter startbilden. Av: inget spelas vid start (en påminnelse "Håll in > för att fortsätta" visas i stället).',
  'With the guide open': 'När tablån är öppen',
  'Recordings & downloads': 'Inspelat och nedladdat',
  'Backup & devices': 'Kopiering och enheter',
  'Help': 'Hjälp',
  'Tips, support and how to reach us.': 'Tips, support och hur du når oss.',
  'Advanced': 'Avancerat',
  'Fixes for some devices and extra tools. Most people never need these.':
      'Lösningar för vissa enheter och extra verktyg. De flesta behöver aldrig dessa.',
  'Device fixes': 'Enhetslösningar',
  'Hide the picture behind other pages': 'Dölj bilden bakom andra sidor',
  'Info and tips': 'Info och tips',
  'Keys and services': 'Nycklar och tjänster',
  'Start here': 'Börja här',
  'An M3U link or an Xtream Codes login':
      'En M3U-länk eller en Xtream Codes-inloggning',
  'Start early': 'Starta tidigt',
  'Keep recording': 'Fortsätt spela in',
  'Speed limit': 'Hastighetsgräns',
  'Suggested start': 'Föreslagen start',
  'Storage': 'Lagring',
  'Space for recordings': 'Utrymme för inspelningar',
  'Space for downloads': 'Utrymme för nedladdningar',
  '{min} min': '{min} min',
  'Search settings': 'Sök i inställningar',
  'Type a word, like subtitles, clock or Atmos. OK on a result changes it right there.':
      'Skriv ett ord, som undertext, klocka eller Atmos. OK på ett resultat ändrar det direkt.',
  'No setting matches "{query}".': 'Ingen inställning matchar "{query}".',
  '{count} more settings match: keep typing.':
      '{count} fler inställningar matchar: fortsätt skriva.',
  'Streams': 'Strömmar',
  'Media servers': 'Mediaservrar',
  'Manage from phone': 'Hantera från mobilen',
  '{n} sources · {on} on': '{n} källor · {on} på',
  'No sources here yet. Add one with Add a source.':
      'Inga källor här än. Lägg till en med Lägg till en källa.',
  'Add, remove, turn on or off and copy links from your phone.':
      'Lägg till, ta bort, slå på eller av och kopiera länkar från mobilen.',
  'Show the code': 'Visa koden',
  'Scan it with your phone\'s camera': 'Skanna den med mobilens kamera',
  'Your phone gets this TV\'s list of sources: add, remove, turn on or off, copy a link. From any network.':
      'Din mobil får tv:ns lista över källor: lägg till, ta bort, slå på eller av, kopiera en länk. Från vilket nätverk som helst.',
  'Not available right now. Try again in a moment.':
      'Inte tillgängligt just nu. Försök igen om en stund.',
  'Scan with your phone\'s camera.': 'Skanna med mobilens kamera.',
  'Works from any network while VesperTV is open, for an hour after its last use. On and Under Other are for the profile in use here.':
      'Fungerar från vilket nätverk som helst medan VesperTV är öppet, i en timme efter senaste användning. På och Under Övrigt gäller profilen som används här.',
  'Order, rename, pin or hide its rows':
      'Ordna, byt namn på, fäst eller dölj dess rader',
  'The rows of the Media Hub tab. Hiding a row keeps its source.':
      'Raderna i fliken Media Hub. Om du döljer en rad behålls dess källa.',
  'Refresh Media Hub': 'Uppdatera Media Hub',
  'Reads every add-on again: new catalogs, logos, versions':
      'Läser alla tillägg igen: nya kataloger, logotyper, versioner',
  'Media Hub refreshed.': 'Media Hub uppdaterades.',
  'Catalogs': 'Kataloger',
  'Discover': 'Upptäck',
  'More catalogs': 'Fler kataloger',
  'Lists': 'Listor',
  'Built in': 'Inbyggd',
  'Under Other': 'Under Övrigt',
  'On. OK turns it off, Right for its options.':
      'På. OK stänger av, höger för alternativ.',
  'Off. OK turns it on, Right for its options.':
      'Av. OK slår på, höger för alternativ.',
  'On for this profile. OK turns it off, Right for its options.':
      'På för den här profilen. OK stänger av, höger för alternativ.',
  'Off for this profile. OK turns it on, Right for its options.':
      'Av för den här profilen. OK slår på, höger för alternativ.',
  'Options for {name}: Show under Other, TV add-on, its link and Remove.':
      'Alternativ för {name}: Visa under Övrigt, TV-tillägg, dess länk och Ta bort.',
  'This removes it from this device.':
      'Det här tar bort den från den här enheten.',
  'On this device': 'På den här enheten',
  'Just for this profile': 'Bara för den här profilen',
  'Its channels in Media Hub > Live TV': 'Dess kanaler i Media Hub > Live-tv',
  'See and copy its link': 'Visa och kopiera dess länk',
  'From this device': 'Från den här enheten',
  'For every profile on this device': 'För alla profiler på den här enheten',
  'Scan, paste the link on your phone':
      'Skanna och klistra in länken på mobilen',
  'Your whole list on your phone': 'Hela din lista på mobilen',
  'Sign in once, pick your add-ons': 'Logga in en gång och välj dina tillägg',
  'Your own media server': 'Din egen mediaserver',
  'Your lists in the Media Hub': 'Dina listor i Media Hub',
  'OpenSubtitles, or any subtitle add-on':
      'OpenSubtitles, eller valfritt undertexttillägg',
  'An add-on link ends with manifest.json.':
      'En tilläggslänk slutar med manifest.json.',
  'Checks the link, then adds it':
      'Kontrollerar länken och lägger sedan till den',
  'Other ways': 'Andra sätt',
  'Show this row': 'Visa den här raden',
  'Hidden': 'Dolda',
  'OK shows them': 'OK visar dem',
  'Tap to show them': 'Tryck för att visa dem',
  'Collections': 'Samlingar',
  'Rows of tiles on the Media Hub tab, like Nuvio: each tile opens a page of catalogs from your add-ons.':
      'Rader med rutor i fliken Media Hub, som i Nuvio: varje ruta öppnar en sida med kataloger från dina tillägg.',
  'Add from a link': 'Lägg till från en länk',
  'A Nuvio collections file (.json)': 'En Nuvio-samlingsfil (.json)',
  'Tiles need their catalogs in your add-ons (AIOMetadata with the same catalogs). Missing ones are left out.':
      'Rutorna behöver sina kataloger i dina tillägg (AIOMetadata med samma kataloger). De som saknas utelämnas.',
  'Send the file link from your phone': 'Skicka fillänken från mobilen',
  'Community pack: Nuvio Perfect Collections':
      'Communitypaket: Nuvio Perfect Collections',
  'Streaming, genres, studios, decades… made for the AIOMetadata catalogs of the same setup':
      'Streaming, genrer, studior, årtionden… gjort för AIOMetadata-katalogerna i samma upplägg',
  'Hide their catalogs from the rows': 'Dölj deras kataloger från raderna',
  'A catalog in a collection shows only on its tile\'s page':
      'En katalog i en samling visas bara på sin rutas sida',
  '{found} of {n} tiles found in your add-ons':
      '{found} av {n} rutor hittades i dina tillägg',
  'None of its catalogs are in your add-ons: add the AIOMetadata setup it was made for.':
      'Inga av dess kataloger finns i dina tillägg: lägg till AIOMetadata-upplägget den gjordes för.',
  'OK for its options: on or off, Home, order, update, remove.':
      'OK för alternativ: på eller av, Hem, ordning, uppdatera, ta bort.',
  'Turn on': 'Slå på',
  'Update from its link': 'Uppdatera från dess länk',
  '{n} collections added. They show on the Media Hub tab.':
      '{n} samlingar tillagda. De visas i fliken Media Hub.',
  'No collections in that file.': 'Inga samlingar i filen.',
  'Collections file link': 'Länk till samlingsfil',
  'Rows of tiles, like Nuvio': 'Rader med rutor, som i Nuvio',
  'This tile\'s catalogs aren\'t in your add-ons. Add the add-on its collection was made for (AIOMetadata) with the same catalogs.':
      'Rutans kataloger finns inte i dina tillägg. Lägg till tillägget som samlingen gjordes för (AIOMetadata) med samma kataloger.',
  '{n} catalogs': '{n} kataloger',
  'Show on Home': 'Visa på Hem',
  'Remove from Home': 'Ta bort från Hem',
  'On Home': 'På Hem',
  'Turn off this collection': 'Stäng av den här samlingen',
  '{name} is off. Settings > Media Hub sources > Collections turns it back on.':
      '{name} är av. Inställningar > Media Hub-källor > Samlingar slår på den igen.',
  'Streaming is on. Turn on the other collections here when you want them.':
      'Streaming är på. Slå på de andra samlingarna här när du vill ha dem.',
  'Interface size': 'Gränssnittsstorlek',
  'Compact': 'Kompakt',
  'Compact fits more on screen. Large has bigger text and rows, easier to read. Just for this profile.':
      'Kompakt ryms mer på skärmen. Stor har större text och rader som är lättare att läsa. Bara för den här profilen.',
  'Play / Pause': 'Spela / Pausa',
  'Stop playback': 'Stoppa uppspelning',
  'Full screen on the playing channel': 'Helskärm på kanalen som spelas',
  'Previous channel': 'Föregående kanal',
  'Channel up': 'Kanal upp',
  'Channel down': 'Kanal ner',
  'Channel info': 'Kanalinfo',
  'Live guide': 'Livetablå',
  'Next audio track': 'Nästa ljudspår',
  'Subtitles on / off': 'Undertext på / av',
  'Picture mode': 'Bildläge',
  'Record this channel': 'Spela in den här kanalen',
  'Player options': 'Spelaralternativ',
  'Side drawer': 'Sidopanel',
  'Last channel': 'Senaste kanal',
  'Player bar': 'Spelarfält',
  'Back to the guide': 'Tillbaka till tablån',
  'Nothing': 'Ingenting',
  'Fast forward': 'Spola framåt',
  'Rewind': 'Spola bakåt',
  'Last': 'Senast',
  'Info': 'Info',
  'Bookmark': 'Bokmärke',
  'Assistant': 'Assistent',
  'Green': 'Grön',
  'Yellow': 'Gul',
  'Input': 'Ingång',
  'Not available here': 'Inte tillgängligt här',
  'This stream has one audio track.': 'Den här strömmen har ett ljudspår.',
  'Audio: {name}': 'Ljud: {name}',
  'Subtitles off': 'Undertext av',
  'Subtitles on': 'Undertext på',
  'No subtitles in this stream': 'Ingen undertext i den här strömmen',
  'Subtitles: {name}': 'Undertext: {name}',
  'No live channel is playing.': 'Ingen livekanal spelas.',
  'Button {key}': 'Knapp {key}',
  'Nothing arrived. If you pressed a button, your device keeps it for itself.':
      'Inget kom fram. Om du tryckte på en knapp behåller enheten den för sig själv.',
  'Buttons your box keeps': 'Knappar som boxen behåller',
  'If Android says it is a restricted setting':
      'Om Android säger att det är en begränsad inställning',
  'Open {app}\'s App info, allow restricted settings, then turn it on again.':
      'Öppna {app}s appinfo, tillåt begränsade inställningar och slå sedan på den igen.',
  'Nothing arrived. Your device keeps that button for itself: turn on Buttons your box keeps below, then try again.':
      'Inget kom fram. Enheten behåller knappen för sig själv: slå på Knappar som boxen behåller nedan och försök igen.',
  '{button}: short press': '{button}: kort tryck',
  '{button} set. Hold it too? Open the button below.':
      '{button} inställd. Vill du ställa in långt tryck också? Öppna knappen nedan.',
  '{button}: hold': '{button}: håll in',
  'Short press: {action}': 'Kort tryck: {action}',
  'Hold: {action}': 'Håll in: {action}',
  'Forget this button': 'Glöm den här knappen',
  'Remote buttons': 'Fjärrknappar',
  'Give your remote\'s spare buttons a job in {app}: a short press and a hold each. They work while {app} is open, for this profile on this device.':
      'Ge fjärrens lediga knappar en uppgift i {app}: ett kort tryck och ett långt var. De fungerar medan {app} är öppet, för den här profilen på den här enheten.',
  'Press the button on your remote now...':
      'Tryck på knappen på din fjärr nu...',
  'Add a button': 'Lägg till en knapp',
  'OK cancels': 'OK avbryter',
  'Then choose what it does': 'Välj sedan vad den gör',
  'Press: {action}': 'Tryck: {action}',
  'OK, Back and the arrows keep their jobs. A button set here only does what you set: a hold you leave on Nothing does nothing.':
      'OK, Bakåt och piltangenterna behåller sina uppgifter. En knapp som ställs in här gör bara det du ställt in: ett långt tryck som står på Ingenting gör ingenting.',
  'Move your whole setup to another device, keep a backup of it, update VesperTV and set up your remote.':
      'Flytta hela din uppsättning till en annan enhet, spara en säkerhetskopia av den, uppdatera VesperTV och ställ in din fjärr.',
  'Remote': 'Fjärrkontroll',
  'Give spare buttons a job': 'Ge lediga knappar en uppgift',
  'Press a button on your remote, then choose what a short press and a hold do: open Favourites or the guide, change the audio track, record... For this profile on this device.':
      'Tryck på en knapp på din fjärr och välj sedan vad ett kort tryck och ett långt tryck gör: öppna Favoriter eller tablån, byta ljudspår, spela in... För den här profilen på den här enheten.',
  'Left in the player': 'Vänster i spelaren',
  'Right in the player': 'Höger i spelaren',
  'Up in the player': 'Upp i spelaren',
  'Down in the player': 'Ner i spelaren',
  'Hold Left in the player': 'Håll in vänster i spelaren',
  'Hold Right in the player': 'Håll in höger i spelaren',
  'Hold Up in the player': 'Håll in upp i spelaren',
  'Hold Down in the player': 'Håll in ner i spelaren',
  'Held about half a second. With one set, the normal press waits until you let go.':
      'Hålls in ungefär en halv sekund. När en är inställd väntar det vanliga trycket tills du släpper.',
  'In the full-screen player on a live channel, with nothing on screen.':
      'I helskärmsspelaren på en livekanal, utan något på skärmen.',
  'Reset remote buttons': 'Återställ fjärrknappar',
  'Forget every button and put the arrows back':
      'Glöm alla knappar och återställ piltangenterna',
  'Forget every button you set and put the player\'s arrows back as they were?':
      'Glömma varje knapp du ställt in och återställa spelarens piltangenter som de var?',
  'An AI app wants to add a TV guide to {playlist}.':
      'En AI-app vill lägga till en tablå i {playlist}.',
  'An AI app wants to remove a TV guide from {playlist}.':
      'En AI-app vill ta bort en tablå från {playlist}.',
  'An AI app wants to link {count} channels to the TV guide.':
      'En AI-app vill koppla {count} kanaler till tablån.',
  'An AI app wants to unlink {count} channels from the TV guide.':
      'En AI-app vill koppla bort {count} kanaler från tablån.',
  'An AI app wants to undo its TV guide change.':
      'En AI-app vill ångra sin ändring av tablån.',
  'Goals alert delay': 'Fördröjning av målaviseringar',
  'Wait before showing a goal, so the popup doesn\'t come before you see it. Streams in HLS often run 20 to 30 seconds behind. Saved for this viewer.':
      'Vänta innan ett mål visas, så att rutan inte kommer före du ser det. Strömmar i HLS ligger ofta 20 till 30 sekunder efter. Sparas för den här tittaren.',
  '{n} seconds': '{n} sekunder',
  'Mark every episode watched': 'Markera alla avsnitt som sedda',
  'Mark every episode unwatched': 'Markera alla avsnitt som osedda',
  'Mark as watched': 'Markera som sedd',
  'Mark as unwatched': 'Markera som osedd',
  'Couldn\'t load the episodes': 'Det gick inte att läsa in avsnitten',
  '{count} episodes marked as watched': '{count} avsnitt markerade som sedda',
  '{count} episodes marked as unwatched':
      '{count} avsnitt markerade som osedda',
  'Add a recording': 'Lägg till en inspelning',
  'Play a recording here': 'Spela en inspelning här',
  'Back 30 s': 'Bakåt 30 s',
  'Forward 30 s': 'Framåt 30 s',
  'Closed captions are not available in this player.':
      'Dövtextning finns inte i den här spelaren.',
  'Reads your sources again': 'Läser dina källor igen',
  'A media server or Trakt / Simkl': 'En mediaserver eller Trakt / Simkl',
  'Your own media server, or your Trakt / Simkl lists.':
      'Din egen mediaserver, eller dina Trakt- / Simkl-listor.',
  'Connect your Jellyfin, Emby or Plex server, or your Trakt / Simkl lists, in Settings > Media Hub sources.':
      'Anslut din Jellyfin-, Emby- eller Plex-server, eller dina Trakt- / Simkl-listor, i Inställningar > Media Hub-källor.',
  'Your media server and Trakt / Simkl lists':
      'Din mediaserver och Trakt- / Simkl-listor',
  'Give this code to the developer with what happened, so your log can be found.':
      'Ge utvecklaren den här koden tillsammans med vad som hände, så att din logg kan hittas.',
  'From your media server': 'Från din mediaserver',
  'Bring your own collections for your server':
      'Ta med egna samlingar för din server',
  'Bring your own collections for your server: rows of tiles on the Media Hub tab, each opening a page of your server\'s libraries.':
      'Ta med egna samlingar för din server: rader med rutor i fliken Media Hub, där varje ruta öppnar en sida med serverns bibliotek.',
  'A collections file (.json)': 'En samlingsfil (.json)',
  'Tiles need their catalogs as libraries on your server. Missing ones are left out.':
      'Rutorna behöver sina kataloger som bibliotek på din server. De som saknas utelämnas.',
  '{found} of {n} tiles found on your server':
      '{found} av {n} rutor hittades på din server',
  'None of its catalogs are libraries on your server yet.':
      'Inga av dess kataloger finns som bibliotek på din server än.',
  'This tile\'s catalogs aren\'t libraries on your server yet.':
      'Rutans kataloger finns inte som bibliotek på din server än.',
  'Minimalist': 'Minimalistiskt',
  'A plain IPTV player: the classic compact guide, groups that fold away, no Refined finish, and no Home, profiles, Sports Trak or Media Hub. Turn it off to put everything back as it was. Tabs can also be turned back on one by one.':
      'En enkel IPTV-spelare: den klassiska kompakta tablån, grupper som viks ihop, inget förfinat utseende och inget Hem, inga profiler, ingen Sports Trak och ingen Media Hub. Stäng av för att få tillbaka allt som det var. Flikar kan också slås på igen en och en.',
  'Removes the Home tab.': 'Tar bort fliken Hem.',
  'Press Menu again to go to the Apple TV Home screen.':
      'Tryck på Meny igen för att gå till Apple TV:s startskärm.',
  'Hide Home': 'Dölj Hem',
  'An AI app wants to change the order of the TV guides of {playlist}.':
      'En AI-app vill ändra ordningen på tablåerna i {playlist}.',
  'No other source for this channel.': 'Ingen annan källa för den här kanalen.',
  'Add another source': 'Lägg till en annan källa',
  'Any channel, any playlist: tried first if this one fails':
      'Valfri kanal, valfri spellista: prövas först om den här misslyckas',
  'Another source for {channel}': 'En annan källa för {channel}',
  'That source is already on the list.': 'Den källan finns redan i listan.',
  'Type a channel name.': 'Skriv ett kanalnamn.',
  'Showing the first {n}. Type more to narrow it down.':
      'Visar de första {n}. Skriv mer för att begränsa.',
  'Stream badges': 'Strömmärken',
  'Picture badges on Media Hub sources (4K, HDR, Atmos…)':
      'Bildmärken på Media Hub-källor (4K, HDR, Atmos…)',
  'Saved. Media Hub sources now show these badges.':
      'Sparat. Media Hub-källor visar nu de här märkena.',
  'This address is not a badge pack.': 'Den här adressen är inget märkespaket.',
  'Could not download the badge pack ({error}).':
      'Det gick inte att ladda ner märkespaketet ({error}).',
  'Show picture badges such as 4K, Dolby Vision or Atmos on Media Hub sources. Paste the address of a badge pack made for Nuvio or Fusion (their badge URL).':
      'Visa bildmärken som 4K, Dolby Vision eller Atmos på Media Hub-källor. Klistra in adressen till ett märkespaket gjort för Nuvio eller Fusion (deras märkes-URL).',
  'Without a pack, sources show VesperTV\'s own tags. Leave empty to turn it off.':
      'Utan paket visar källorna VesperTV:s egna taggar. Lämna tomt för att stänga av.',
  'Badge pack address': 'Adress till märkespaket',
  '{n} badges in this pack': '{n} märken i det här paketet',
  '{n} could not be read and are left out.':
      '{n} kunde inte läsas och utelämnas.',
  'Stream badges saved: {n} badges. Turn them on or off under Stream badges.':
      'Strömmärken sparade: {n} märken. Slå på eller av dem under Strömmärken.',
  'Badge pack removed: sources show VesperTV\'s own tags.':
      'Märkespaketet togs bort: källorna visar VesperTV:s egna taggar.',
  'Show stream badges': 'Visa strömmärken',
  'Change badge pack': 'Byt märkespaket',
  'Add a badge pack': 'Lägg till ett märkespaket',
  'Its address, typed or from your phone':
      'Dess adress, skriven eller från mobilen',
  'Remove badge pack': 'Ta bort märkespaket',
  'Sources show VesperTV\'s own tags': 'Källorna visar VesperTV:s egna taggar',
  'Every stream of a channel in the player\'s Sources':
      'Varje ström för en kanal i spelarens Källor',
  'Dispatcharr switched the channel to {stream}.':
      'Dispatcharr bytte kanalen till {stream}.',
  'Dispatcharr refused the saved sign-in. Sign in again.':
      'Dispatcharr avvisade den sparade inloggningen. Logga in igen.',
  'Dispatcharr doesn\'t answer right now.': 'Dispatcharr svarar inte just nu.',
  'Couldn\'t find a Dispatcharr server at that address.':
      'Hittade ingen Dispatcharr-server på den adressen.',
  'Connected to {server} as {user}': 'Ansluten till {server} som {user}',
  'No playlist loads from this server yet.':
      'Ingen spellista läses in från den här servern än.',
  'Playlists on this server: {names}': 'Spellistor på den här servern: {names}',
  'In the player, Sources lists every stream Dispatcharr has for the channel. Picking one plays it for you only: other viewers keep theirs.':
      'I spelaren listar Källor alla strömmar som Dispatcharr har för kanalen. Om du väljer en spelas den bara för dig: andra tittare behåller sina.',
  'Add as a playlist': 'Lägg till som spellista',
  'Sources in the player': 'Källor i spelaren',
  'Which streams Sources lists for a Dispatcharr channel':
      'Vilka strömmar Källor listar för en Dispatcharr-kanal',
  'Dispatcharr\'s first': 'Dispatcharrs först',
  'Then VesperTV\'s matches: quality copies, fallbacks, other playlists':
      'Sedan VesperTV:s träffar: kvalitetskopior, reserver, andra spellistor',
  'Only Dispatcharr\'s': 'Bara Dispatcharrs',
  'The channel and the streams you assigned to it in Dispatcharr':
      'Kanalen och strömmarna du tilldelat den i Dispatcharr',
  'Only VesperTV\'s': 'Bara VesperTV:s',
  'Quality copies, fallbacks and other playlists, as without Dispatcharr':
      'Kvalitetskopior, reserver och andra spellistor, som utan Dispatcharr',
  'An AI app wants to save the network folder {folder}.':
      'En AI-app vill spara nätverksmappen {folder}.',
  'An AI app wants to forget the network folder {folder}.':
      'En AI-app vill glömma nätverksmappen {folder}.',
  'Select…': 'Markera…',
  'Stop selecting': 'Sluta markera',
  '{count} added to Favourites': '{count} tillagda i Favoriter',
  '{count} removed from Favourites': '{count} borttagna från Favoriter',
  'Add to group…': 'Lägg till i grupp…',
  'Add {count} channels to': 'Lägg till {count} kanaler i',
  '{count} added to {group}': '{count} tillagda i {group}',
  '{count} selected · OK: tick · Hold OK: see options · Back: done':
      '{count} markerade · OK: bocka i · Håll in OK: visa alternativ · Bakåt: klar',
  'Subscription ended': 'Prenumerationen har gått ut',
  'Subscription ends today': 'Prenumerationen går ut idag',
  'Subscription ends tomorrow': 'Prenumerationen går ut imorgon',
  'Subscription ends in {days} days': 'Prenumerationen går ut om {days} dagar',
  'Renew with your provider so it keeps playing.':
      'Förnya hos din leverantör så att det fortsätter spela.',
  'Add another playlist from it': 'Lägg till en annan spellista från den',
  'Dispatcharr merges several provider streams into each channel. Sign in to load its channels and to pick those streams from the player\'s Sources.':
      'Dispatcharr slår ihop flera leverantörsströmmar till varje kanal. Logga in för att läsa in dess kanaler och för att välja bland dessa strömmar i spelarens Källor.',
  'Your password is only sent to your server, once. VesperTV keeps your Dispatcharr API key (an existing one is reused, never replaced), not the password.':
      'Ditt lösenord skickas bara till din server, en enda gång. VesperTV sparar din Dispatcharr API-nyckel (en befintlig återanvänds, aldrig ersätts), inte lösenordet.',
  'Too many tries. Wait a minute, then connect again.':
      'För många försök. Vänta en minut och anslut sedan igen.',
  'This Dispatcharr user has no XC password, so it would be added as an M3U playlist. For an Xtream playlist (steadier, with catch-up, movies and shows), give the user an XC password in Dispatcharr (Users > Edit), then come back here.':
      'Den här Dispatcharr-användaren har inget XC-lösenord, så den skulle läggas till som M3U-spellista. För en Xtream-spellista (stabilare, med catch-up, filmer och serier), ge användaren ett XC-lösenord i Dispatcharr (Användare > Ändra) och kom sedan tillbaka hit.',
  'Enter the server address, then your user name and password or your API key.':
      'Ange serveradressen och sedan ditt användarnamn och lösenord eller din API-nyckel.',
  'Dispatcharr refused this API key.':
      'Dispatcharr avvisade den här API-nyckeln.',
  'Or your API key': 'Eller din API-nyckel',
  'Instead of the user name and password':
      'I stället för användarnamn och lösenord',
  'Your Dispatcharr only allows the password sign-in from some networks. Use your API key instead.':
      'Din Dispatcharr tillåter bara inloggning med lösenord från vissa nätverk. Använd din API-nyckel i stället.',
  'Dispatcharr refused the sign-in (HTTP {code}).':
      'Dispatcharr avvisade inloggningen (HTTP {code}).',
  'Your password works, but your server refused to hand over your API key (HTTP {code}). Paste your API key instead.':
      'Ditt lösenord fungerar, men din server vägrade lämna ut din API-nyckel (HTTP {code}). Klistra in din API-nyckel i stället.',
  'Tuliprox refused the saved sign-in. Sign in again.':
      'Tuliprox avvisade den sparade inloggningen. Logga in igen.',
  'Tuliprox doesn\'t answer right now.': 'Tuliprox svarar inte just nu.',
  'This login can\'t see the server\'s streams. Sign in with an admin login to list a channel\'s sources.':
      'Den här inloggningen kan inte se serverns strömmar. Logga in med en administratörsinloggning för att lista en kanals källor.',
  'Enter the Web UI address, your user name and password.':
      'Ange webbgränssnittets adress, ditt användarnamn och lösenord.',
  'Couldn\'t find a Tuliprox Web UI at that address. Add its path, for example /admin.':
      'Hittade inget Tuliprox-webbgränssnitt på den adressen. Lägg till sökvägen, till exempel /admin.',
  'Tuliprox refused the sign-in (HTTP {code}).':
      'Tuliprox avvisade inloggningen (HTTP {code}).',
  'Watching now: {n}': 'Tittar nu: {n}',
  'Provider connections in use': 'Leverantörsanslutningar som används',
  'In the player, Sources lists the providers Tuliprox merged into the channel and the one on air. Picking one switches the stream on the server, for everyone watching that channel.':
      'I spelaren listar Källor leverantörerna som Tuliprox slagit ihop i kanalen och den som sänder. Om du väljer en byts strömmen på servern, för alla som tittar på kanalen.',
  'Tuliprox can merge the same channel from several providers into one and switch between them on the server. Sign in with your Tuliprox Web UI login to see and switch those sources from the player\'s Sources.':
      'Tuliprox kan slå ihop samma kanal från flera leverantörer till en och växla mellan dem på servern. Logga in med din Tuliprox-webbinloggning för att se och växla bland de källorna i spelarens Källor.',
  'Web UI address': 'Webbgränssnittets adress',
  'Your password is only sent to your server, once. VesperTV keeps a sign-in token, not the password.':
      'Ditt lösenord skickas bara till din server, en enda gång. VesperTV sparar en inloggningstoken, inte lösenordet.',
  'Changing source to {stream}…': 'Byter källa till {stream}…',
  'Source changed to {stream}.': 'Källan byttes till {stream}.',
  'Source {n}': 'Källa {n}',
  'Not working right now': 'Fungerar inte just nu',
  'Someone else is watching this channel on the server, so its source can\'t be switched just for you.':
      'Någon annan tittar på kanalen på servern, så källan kan inte bytas bara för dig.',
  'Tuliprox is already switching. Try again in a moment.':
      'Tuliprox håller redan på att byta. Försök igen om en stund.',
  'Wait a moment before switching again.':
      'Vänta en stund innan du byter igen.',
  'That source didn\'t start. Still on the one before.':
      'Den källan startade inte. Du är kvar på den förra.',
  'Tuliprox couldn\'t start this channel from any of its sources. Try again later, or pick another channel.':
      'Tuliprox kunde inte starta kanalen från någon av sina källor. Försök igen senare eller välj en annan kanal.',
  'Your account is already watching on all the screens it allows. Stop one of them, or wait a moment and try again.':
      'Ditt konto tittar redan på alla skärmar det tillåter. Stoppa en av dem eller vänta en stund och försök igen.',
  'All of the server\'s provider connections are in use. Try again later, or watch a channel that\'s already playing.':
      'Alla serverns leverantörsanslutningar används. Försök igen senare eller titta på en kanal som redan spelas.',
  'A stream or recording with a higher priority took this connection.':
      'En ström eller inspelning med högre prioritet tog den här anslutningen.',
  'Your account on this server has expired.':
      'Ditt konto på servern har gått ut.',
  'The server is still setting up this account. Try again in a few minutes.':
      'Servern håller fortfarande på att ställa in kontot. Försök igen om några minuter.',
  'The stream session ended. Start the channel again.':
      'Strömsessionen avslutades. Starta kanalen igen.',
  'This source is in maintenance. Try again later.':
      'Den här källan är under underhåll. Försök igen senare.',
  'Playing now on the server, ready to join (in Sources): {channels}':
      'Spelas nu på servern, redo att ansluta till (i Källor): {channels}',
  'Playing now on the server': 'Spelas nu på servern',
  'Tuliprox didn\'t switch the source.': 'Tuliprox bytte inte källa.',
  'Switch a channel\'s providers from the player\'s Sources':
      'Byt leverantör för en kanal i spelarens Källor',
  'Add a playlist from this server':
      'Lägg till en spellista från den här servern',
  'Use an existing user': 'Använd en befintlig användare',
  'Pick a user, then type its password':
      'Välj en användare och skriv sedan dess lösenord',
  'Create a user for this TV': 'Skapa en användare för den här tv:n',
  'A new user with 1 connection and a password VesperTV picks':
      'En ny användare med 1 anslutning och ett lösenord som VesperTV väljer',
  'This login can\'t manage the server\'s users.':
      'Den här inloggningen kan inte hantera serverns användare.',
  'Pick a user': 'Välj en användare',
  'Which playlist?': 'Vilken spellista?',
  'Create {user} on {playlist}?': 'Skapa {user} på {playlist}?',
  '1 connection, a password VesperTV picks. You can delete the user in the Tuliprox Web UI.':
      '1 anslutning och ett lösenord som VesperTV väljer. Du kan ta bort användaren i Tuliprox webbgränssnitt.',
  'Tuliprox didn\'t create the user (HTTP {code}).':
      'Tuliprox skapade inte användaren (HTTP {code}).',
  'Tuliprox\'s first': 'Tuliprox först',
  'Only Tuliprox\'s': 'Bara Tuliprox',
  'The channel and the providers Tuliprox merged into it':
      'Kanalen och de leverantörer som Tuliprox slagit ihop med den',
  'Quality copies, fallbacks and other playlists, as without Tuliprox':
      'Kopior i olika kvalitet, reservkällor och andra spellistor, som utan Tuliprox',
  'Which streams Sources lists for a Tuliprox channel':
      'Vilka strömmar Källor visar för en Tuliprox-kanal',
  'Live games on the TV home screen': 'Livematcher på tv:ns startskärm',
  'Live now in Sports': 'Live nu i Sport',
  'A "Live now in Sports" row with the games on now in your Sports Trak leagues that one of your channels carries. A card plays the game\'s channel.':
      'En rad "Live nu i Sport" med matcherna som pågår i dina Sports Trak-ligor och som någon av dina kanaler sänder. Ett kort spelar matchens kanal.',
  'Test build {version} is available': 'Testversion {version} finns',
  'Update channel': 'Uppdateringskanal',
  'Stable': 'Stabil',
  'Test builds': 'Testversioner',
  'One tested update a week.': 'En testad uppdatering i veckan.',
  'Fixes as soon as they are made, before the weekly update. A test build can have new bugs: send a log if something breaks.':
      'Rättningar direkt när de är klara, före veckouppdateringen. En testversion kan ha nya fel: skicka en logg om något går sönder.',
  'Player': 'Spelare',
  'Player bar transparency': 'Genomskinlighet för spelarfältet',
  'Options row transparency': 'Genomskinlighet för alternativraden',
  'The channel info bar at the bottom and the movie / episode bar. 0% is solid, 15% as before, 100% is clear.':
      'Kanalinfofältet längst ner och film- och avsnittsfältet. 0 % är heltäckande, 15 % som förut, 100 % är genomskinligt.',
  'The row of buttons you open with Down (Channels, Subtitles, Multiview...). 0% is solid, 15% as before, 100% is clear.':
      'Knapparaden som du öppnar med Ned (Kanaler, Undertext, Multivy...). 0 % är heltäckande, 15 % som förut, 100 % är genomskinligt.',
  'Connect a media server': 'Anslut en mediaserver',
  'Jellyfin, Emby or Plex': 'Jellyfin, Emby eller Plex',
  'Connect Silo': 'Anslut Silo',
  'Sign in with a code on this screen, then pick a profile':
      'Logga in med en kod på den här skärmen och välj sedan en profil',
  'Sign in to your Silo server: its movie and TV libraries show up in the Media Hub. Files play as they are stored on the server.':
      'Logga in på din Silo-server: dess film- och tv-bibliotek visas i Media Hub. Filerna spelas som de är lagrade på servern.',
  'Couldn\'t find a Silo server at that address.':
      'Hittade ingen Silo-server på den adressen.',
  'On your phone, scan the QR code, or open {url} and enter this code:':
      'Skanna QR-koden med mobilen, eller öppna {url} och ange den här koden:',
  'Sign in with a password instead': 'Logga in med lösenord i stället',
  'Sign in with a code instead': 'Logga in med kod i stället',
  'Sign-in was refused on the server.': 'Inloggningen nekades av servern.',
  'Could not connect to Silo. Try again.':
      'Kunde inte ansluta till Silo. Försök igen.',
  'Too many tries. Try again in a few minutes.':
      'För många försök. Försök igen om några minuter.',
  'Choose a profile': 'Välj en profil',
  'PIN for {name}': 'Pinkod för {name}',
  'Wrong PIN.': 'Fel pinkod.',
  'Sign in': 'Logga in',
  'The server sign-in has expired. Connect the server again in Settings.':
      'Inloggningen på servern har gått ut. Anslut servern igen i Inställningar.',
  'The server can\'t play this file: {reason}':
      'Servern kan inte spela den här filen: {reason}',
  'The server can\'t play this file right now.':
      'Servern kan inte spela den här filen just nu.',
  'Touch surface': 'Pekyta',
  'How lightly a swipe on the Siri Remote moves the selection. This device only.':
      'Hur lätt en svepning på Siri Remote flyttar markeringen. Gäller bara den här enheten.',
  'Less sensitive': 'Mindre känslig',
  'Very sensitive': 'Mycket känslig',
  'From another device': 'Från en annan enhet',
  'Already use VesperTV on another device? Bring your playlists, favourites and settings here.':
      'Använder du redan VesperTV på en annan enhet? Ta med dig spellistor, favoriter och inställningar hit.',
  'Both devices stay up to date. On the other device: Settings > Backup & devices > Sync > Link a device, then enter its code here.':
      'Båda enheterna hålls uppdaterade. På den andra enheten: Inställningar > Kopiering och enheter > Synka > Länka en enhet, och ange sedan dess kod här.',
  'Receive a transfer': 'Ta emot en överföring',
  'Copies everything once. On the other device: Settings > Backup & devices > Transfer to another device > Send from this device.':
      'Kopierar allt en gång. På den andra enheten: Inställningar > Kopiering och enheter > Överför till en annan enhet > Skicka från den här enheten.',
  'Restore a backup': 'Återställ en säkerhetskopia',
  'From a backup file VesperTV saved':
      'Från en säkerhetskopia som VesperTV sparat',
  'this Apple TV': 'den här Apple TV-enheten',
  'Sign in to iCloud in this device\'s Settings to keep backups in iCloud.':
      'Logga in på iCloud i den här enhetens Inställningar för att spara säkerhetskopior i iCloud.',
  'iCloud is restricted on this device.':
      'iCloud är begränsat på den här enheten.',
  'iCloud backups aren\'t available in this build yet.':
      'iCloud-säkerhetskopior finns inte i den här versionen än.',
  'iCloud can\'t be reached right now. Try again later.':
      'iCloud går inte att nå just nu. Försök igen senare.',
  'Your iCloud storage is full.': 'Ditt iCloud-utrymme är fullt.',
  'Restore from iCloud': 'Återställ från iCloud',
  'Backups your iPhone, iPad or Apple TV saved to iCloud with this Apple ID. Each device keeps its newest one there.':
      'Säkerhetskopior som din iPhone, iPad eller Apple TV sparat i iCloud med det här Apple-ID:t. Varje enhet behåller sin senaste där.',
  'No backups in iCloud yet. On the other device: Settings > Backup & devices > Backup & restore > Also save to iCloud.':
      'Inga säkerhetskopior i iCloud än. På den andra enheten: Inställningar > Kopiering och enheter > Säkerhetskopiera och återställ > Spara även i iCloud.',
  'Backup saved to {path}, but not to iCloud: {error}':
      'Säkerhetskopian sparades i {path}, men inte i iCloud: {error}',
  'Backup folder': 'Säkerhetskopieringsmapp',
  'Backups now go to {name}.': 'Säkerhetskopior går nu till {name}.',
  'On this device. Choose iCloud Drive, OneDrive or a network share in Files instead.':
      'På den här enheten. Välj iCloud Drive, OneDrive eller en nätverksdelning i Filer i stället.',
  'Also save to iCloud': 'Spara även i iCloud',
  'Each backup also goes to your iCloud, so your other Apple devices (Apple TV too) can restore it. iCloud keeps the newest one from this device.':
      'Varje säkerhetskopia sparas också i din iCloud, så att dina andra Apple-enheter (även Apple TV) kan återställa den. iCloud behåller den senaste från den här enheten.',
  'From a backup your iPhone, iPad or Apple TV saved to iCloud':
      'Från en säkerhetskopia som din iPhone, iPad eller Apple TV sparat i iCloud',
  'Switches the TV to the video\'s frame rate when it starts (50 Hz for UK and European channels, 24 Hz for films), for smooth motion. Also turn on Match Frame Rate in the Apple TV\'s Settings > Video and Audio > Match Content (tvOS 17 or newer). The screen goes black for a second or two while the TV switches; channels with the same rate don\'t switch again.':
      'Växlar tv:n till videons bildfrekvens när den startar (50 Hz för brittiska och europeiska kanaler, 24 Hz för film) för jämn rörelse. Slå också på Matcha bildfrekvens i Apple TV:ns Inställningar > Video och ljud > Matcha innehåll (tvOS 17 eller senare). Skärmen blir svart i en sekund eller två när tv:n växlar. Kanaler med samma frekvens växlar inte igen.',
  'Frame rate': 'Bildfrekvens',
  'Sound out': 'Ljudutgång',
  'Continue watching, new episodes, your Watch list and your favourite channels above the Apple TV\'s home screen when VesperTV is in its top row (Top Shelf).':
      'Fortsätt titta, nya avsnitt, Min lista och dina favoritkanaler ovanför Apple TV:ns startskärm när VesperTV ligger i översta raden (Top Shelf).',
  'Rename group': 'Byt namn på grupp',
  'You already have a group named {group}.':
      'Du har redan en grupp som heter {group}.',
  '{group} now holds both groups. Hold OK on it > Use the provider\'s name to split them.':
      '{group} innehåller nu båda grupperna. Håll in OK på den > Använd leverantörens namn för att dela upp dem.',
  '{group} is now called {name}.': '{group} heter nu {name}.',
  'I could not find the group "{title}".':
      'Jag hittade inte gruppen "{title}".',
  'An AI app wants to rename your group {group} to {name}.':
      'En AI-app vill byta namn på din grupp {group} till {name}.',
  'No profile': 'Ingen profil',
  'Every profile': 'Alla profiler',
  'Only this profile ({name})': 'Bara den här profilen ({name})',
  'Which profiles get it?': 'Vilka profiler ska få den?',
  'Only this profile': 'Bara den här profilen',
  'This profile': 'Den här profilen',
  'Already added, now also on for the profiles you picked: {names}':
      'Redan tillagd, nu också på för de profiler du valde: {names}',
  'Added, off for this profile': 'Tillagd, av för den här profilen',
  '{name} was already added for other profiles. It is on for the profiles you picked now.':
      '{name} var redan tillagd för andra profiler. Den är nu på för de profiler du valde.',
  'Always hidden on a Kids profile': 'Alltid dold på en barnprofil',
  'Groups named XXX, Adult, Porn or 18+ are always hidden on a Kids profile.':
      'Grupper som heter XXX, Adult, Porn eller 18+ är alltid dolda på en barnprofil.',
  'Off turns off every sports feature on this device: the tab, Sports Mode, the games on Home and on the TV home screen, goal alerts, game reminders and the player\'s game tabs. Your leagues, teams and picks are kept. To hide only the tab, use Settings > Interface > Tabs.':
      'Av stänger av alla sportfunktioner på den här enheten: fliken, Sportläget, matcherna på Hem och på tv:ns startskärm, målaviseringar, matchpåminnelser och spelarens matchflikar. Dina ligor, lag och val finns kvar. Om du bara vill dölja fliken, använd Inställningar > Gränssnitt > Flikar.',
  'Allow {app} to install apps on the next screen, then come back and press this again.':
      'Tillåt {app} att installera appar på nästa skärm, kom sedan tillbaka och tryck på den här igen.',
  'Downloading…': 'Laddar ner…',
  'A recording on the Tuliprox server failed.':
      'En inspelning på Tuliprox-servern misslyckades.',
  'A recording on the Tuliprox server is ready.':
      'En inspelning på Tuliprox-servern är klar.',
  'Another device on your account took over this stream.':
      'En annan enhet på ditt konto tog över den här strömmen.',
  'Channel {id}': 'Kanal {id}',
  'Delete from the server': 'Ta bort från servern',
  'Every {day} at {time}': 'Varje {day} kl. {time}',
  'Not working right now · tried again in {n} s':
      'Fungerar inte just nu · försökte igen efter {n} s',
  'On the Tuliprox server': 'På Tuliprox-servern',
  'On the Tuliprox server ({server})': 'På Tuliprox-servern ({server})',
  'On your own connection now. Pick a source in Sources to switch just for you.':
      'Du har nu din egen anslutning. Välj en källa i Källor för att byta bara för dig.',
  'Only a .ts stream can get its own connection. This one plays as HLS.':
      'Bara en .ts-ström kan få en egen anslutning. Den här spelas som HLS.',
  'Record on the server': 'Spela in på servern',
  'Record weekly on the server': 'Spela in varje vecka på servern',
  'Recording is switched off on this server.':
      'Inspelning är avstängd på den här servern.',
  'Someone else is watching this channel on the server. Pick "Your own connection" in Sources first, then the source.':
      'Någon annan tittar på kanalen på servern. Välj "Din egen anslutning" i Källor först och sedan källan.',
  'Stop it and cancel the ones coming up': 'Stoppa den och avbryt de kommande',
  'Stop weekly recording': 'Stoppa veckoinspelning',
  'Stopping': 'Stoppar',
  'The server didn\'t take the recording.':
      'Servern tog inte emot inspelningen.',
  'The server is already recording as many shows as you are allowed at that time.':
      'Servern spelar redan in så många program som du får vid den tiden.',
  'The server is already recording this show.':
      'Servern spelar redan in det här programmet.',
  'The server records {title} every week.':
      'Servern spelar in {title} varje vecka.',
  'The server records {title}.': 'Servern spelar in {title}.',
  'The server\'s disk is full.': 'Serverns disk är full.',
  'This Tuliprox version can only record weekly. A one-time recording needs a newer Tuliprox.':
      'Den här Tuliprox-versionen kan bara spela in varje vecka. För en engångsinspelning behövs en nyare Tuliprox.',
  'This account may not record on the server.':
      'Det här kontot får inte spela in på servern.',
  'This show has already ended or has no times in the guide.':
      'Det här programmet har redan slutat eller saknar tider i tablån.',
  'Tuliprox couldn\'t give this channel its own connection.':
      'Tuliprox kunde inte ge kanalen en egen anslutning.',
  'Tuliprox moved this channel to another of its sources.':
      'Tuliprox flyttade kanalen till en annan av sina källor.',
  'Tuliprox records it, even with this box off.':
      'Tuliprox spelar in det, även när den här boxen är avstängd.',
  'Unstable': 'Instabil',
  'Uses one more provider connection':
      'Använder ytterligare en leverantörsanslutning',
  'Waiting for a connection': 'Väntar på en anslutning',
  'Weekly': 'Varje vecka',
  'You have as many weekly recordings on the server as you are allowed.':
      'Du har så många veckoinspelningar på servern som du får ha.',
  'You\'re the only one watching it on the server: pick the source you want directly.':
      'Du är den enda som tittar på den på servern: välj källan du vill ha direkt.',
  'Your own connection': 'Din egen anslutning',
  'Your recording space on the server is full.':
      'Ditt inspelningsutrymme på servern är fullt.',
  '{n} % reliable': '{n} % pålitlig',
  '{title} · every {day} at {time}': '{title} · varje {day} kl. {time}',
  '{used} of {cap} used on the server': '{used} av {cap} används på servern',
  '{used} used on the server': '{used} används på servern',
  'Delete from the network folder': 'Ta bort från nätverksmappen',
  'Gone for every device that uses this folder.':
      'Försvinner för alla enheter som använder den här mappen.',
  'Delete {title} from the network folder?':
      'Ta bort {title} från nätverksmappen?',
  'Keep it': 'Behåll',
  'Deleted from the network folder.': 'Borttagen från nätverksmappen.',
  'Couldn\'t delete it from the network folder.':
      'Kunde inte ta bort den från nätverksmappen.',
  'Orange': 'Orange',
  'Purple': 'Lila',
  'Pink': 'Rosa',
  'No colour': 'Ingen färg',
  'Colour…': 'Färg…',
  'Group colour': 'Gruppfärg',
  'Find games in hidden groups': 'Hitta matcher i dolda grupper',
  'Game channels can also come from the live groups you hid, so a group hidden to keep the TV tidy still carries its games. Channels you hid one by one stay out. Never on a Kids profile. Saved for this viewer.':
      'Matchkanaler kan också komma från de live-grupper du dolt, så en grupp som dolts för att hålla tv:n städad har ändå sina matcher. Kanaler du dolt en och en hålls utanför. Aldrig på en barnprofil. Sparas för den här tittaren.',
  'White': 'Vit',
  'Column lines': 'Kolumnlinjer',
  'Transparent': 'Genomskinlig',
  'The colour of the lines between the columns and in the guide. Just for this profile.':
      'Färgen på linjerna mellan kolumnerna och i tablån. Gäller bara den här profilen.',
  'Guide text': 'Tablåtext',
  'Theme match': 'Följ temat',
  'The colour of the programme titles and channel names in the Timeline guide. Just for this profile.':
      'Färgen på programtitlarna och kanalnamnen i Tidslinje-tablån. Gäller bara den här profilen.',
  'Now playing tag': 'Spelas nu-etikett',
  'The colour of the Now playing tag on the programme of the channel playing, in the Timeline guide. Just for this profile.':
      'Färgen på Spelas nu-etiketten på programmet för kanalen som spelas, i Tidslinje-tablån. Gäller bara den här profilen.',
  'Back {seconds} s': 'Bakåt {seconds} s',
  'Ahead {seconds} s': 'Framåt {seconds} s',
  '◀ Rewind': '◀ Spola tillbaka',
  'Skip buttons': 'Hoppknappar',
  'Speed': 'Hastighet',
  'Playback speed': 'Uppspelningshastighet',
  'Surround passthrough sends this sound to your receiver as it is, so the speed can\'t change. Turn it off in Settings > Playback to change speed.':
      'Skicka surroundljud vidare skickar ljudet till din receiver som det är, så hastigheten kan inte ändras. Stäng av det i Inställningar > Uppspelning för att ändra hastighet.',
  'How far one press of the back / ahead buttons and the remote\'s Rewind / Fast-forward jumps, on movies, episodes, catch-up and paused live TV. Holding them still jumps further and further.':
      'Hur långt ett tryck på bakåt- och framåtknapparna och fjärrens Spola tillbaka / Spola framåt hoppar, på filmer, avsnitt, catch-up och pausad live-tv. Om du håller in dem hoppar det ändå längre och längre.',
  'Pause & rewind live TV': 'Pausa och spola tillbaka live-tv',
  'Live channels keep their last minutes on this device while you watch, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons and Rewind go back and forward in it (a replay), LIVE jumps to now. Uses storage while you watch (about 2 GB for 30 minutes of an HD channel, deleted when you change channel); with little free space it keeps about 30 seconds in memory. Channels in the HLS format (.m3u8) don\'t have it. Applies from the next channel.':
      'Livekanaler sparar sina senaste minuter på den här enheten medan du tittar, på samma anslutning: Pausa stoppar bilden, inte strömmen, och Spela fortsätter där du pausade. Bakåt- och framåtknapparna och Spola tillbaka går bakåt och framåt i den (en repris), LIVE hoppar till nu. Använder lagringsutrymme medan du tittar (cirka 2 GB för 30 minuter av en HD-kanal, raderas när du byter kanal). Med lite ledigt utrymme sparas cirka 30 sekunder i minnet. Kanaler i HLS-format (.m3u8) har det inte. Gäller från nästa kanal.',
  'The update to {version} didn\'t install: this device still has the version above. Try again; if it fails again, free some storage or install it with the Downloader app.':
      'Uppdateringen till {version} installerades inte: den här enheten har fortfarande versionen ovan. Försök igen. Om det misslyckas igen, frigör lagringsutrymme eller installera den med appen Downloader.',
  'Episodes': 'Avsnitt',
  'Up/Down: browse · Left/Right: season · OK: play · Back: close':
      'Upp/Ned: bläddra · Vänster/Höger: säsong · OK: spela · Bakåt: stäng',
  'Up/Down: browse · OK: play · Back: close':
      'Upp/Ned: bläddra · OK: spela · Bakåt: stäng',
  'Select more groups…': 'Välj fler grupper…',
  'Colour for {count} groups': 'Färg för {count} grupper',
  'Choose a colour ({count})': 'Välj en färg ({count})',
  'OK: tick · Back: cancel · Right: choose the colour':
      'OK: bocka för · Bakåt: avbryt · Höger: välj färg',
  'My groups': 'Mina grupper',
  'Skip': 'Hoppa över',
  'Live styles…': 'Livestilar…',
  'Live styles': 'Livestilar',
  'Live style for {count} groups': 'Livestil för {count} grupper',
  'Getting live styles…': 'Hämtar livestilar…',
  'Couldn\'t get the live styles. Check the connection and try again.':
      'Kunde inte hämta livestilarna. Kontrollera anslutningen och försök igen.',
  'Seasonal': 'Säsong',
  'Fun': 'Kul',
  'Clear favourites…': 'Rensa favoriter…',
  'Delete watched history…': 'Ta bort sedd-historik…',
  'Your live styles': 'Dina livestilar',
  'Moving group backgrounds you make yourself: bring them in by link or from your phone, then pick them in Colour… > Live styles….':
      'Rörliga gruppbakgrunder som du gör själv: hämta dem via länk eller från mobilen och välj dem sedan i Färg… > Livestilar….',
  'Scan this code with your phone camera and paste a link to your style file, or the style itself — it appears here for you to check and import.':
      'Skanna koden med mobilkameran och klistra in en länk till din stilfil, eller själva stilen. Den visas här så att du kan granska och importera den.',
  '1 style imported. Hold OK on a group > Colour… > Live styles… to use it.':
      '1 stil importerades. Håll in OK på en grupp > Färg… > Livestilar… för att använda den.',
  '{n} styles imported. Hold OK on a group > Colour… > Live styles… to use them.':
      '{n} stilar importerades. Håll in OK på en grupp > Färg… > Livestilar… för att använda dem.',
  '{n} left out: nothing this version can draw.':
      '{n} utelämnades: inget som den här versionen kan rita.',
  'Could not download the style file ({error}).':
      'Kunde inte ladda ner stilfilen ({error}).',
  'This is too big for a style file.': 'Det här är för stort för en stilfil.',
  'No style in it can be drawn: check the shapes and motions it uses.':
      'Ingen stil i den kan ritas: kontrollera vilka former och rörelser den använder.',
  'This is not a live style. Paste a link to a style file or the style itself.':
      'Det här är ingen livestil. Klistra in en länk till en stilfil eller själva stilen.',
  'It came from a link with {n} styles: they all go (the link would bring it back).':
      'Den kom från en länk med {n} stilar: alla läggs till (länken skulle annars ta tillbaka den).',
  'Make your own moving backgrounds for groups and bring them in here: a link to a style file, or the style itself.':
      'Gör egna rörliga bakgrunder för grupper och hämta in dem här: en länk till en stilfil eller själva stilen.',
  'How to make one, with a starter file: {address}. An AI app connected to VesperTV can also make one for you.':
      'Så gör du en, med en startfil: {address}. En AI-app som är ansluten till VesperTV kan också göra en åt dig.',
  'Link or style': 'Länk eller stil',
  'No styles of your own yet.': 'Inga egna stilar än.',
  'Your styles': 'Dina stilar',
  'OK on a style removes it.': 'OK på en stil tar bort den.',
  'Your own styles…': 'Dina egna stilar…',
  'Connected as {name} ({profiles}) — press OK for options':
      'Ansluten som {name} ({profiles}). Tryck OK för alternativ',
  'Each profile can have its own account: connect it while that profile is in use.':
      'Varje profil kan ha sitt eget konto: anslut det medan profilen används.',
  'Use {name} ({profiles})': 'Använd {name} ({profiles})',
  'Sign in with another account': 'Logga in med ett annat konto',
  'Profiles: {profiles}': 'Profiler: {profiles}',
  'Use another account on this profile':
      'Använd ett annat konto på den här profilen',
  'Every profile that uses it is disconnected: {profiles}.':
      'Alla profiler som använder det kopplas bort: {profiles}.',
  'Copied': 'Kopierad',
  'Copy code': 'Kopiera koden',
  'Nothing on the Tuliprox server yet. Hold OK on a live channel and pick Record on the server.':
      'Inget på Tuliprox-servern än. Håll in OK på en livekanal och välj Spela in på servern.',
  'Live channels keep their last minutes on this device while you watch in full screen, on the same connection: Pause stops the picture, not the stream, and Play carries on where you paused. The back / ahead buttons go back and forward in it, LIVE jumps to now; with a remote, Up from the buttons reaches the timeline (Left / Right, then OK). Uses storage while you watch: the copy grows while the channel plays (about 3 GB an hour for an HD channel) up to {gb} GB on this device, then the channel opens again at live for a moment. It is deleted when you change channel or stop. Applies from the next channel.':
      'Livekanaler sparar sina senaste minuter på den här enheten medan du tittar i helskärm, på samma anslutning: Pausa stoppar bilden, inte strömmen, och Spela fortsätter där du pausade. Bakåt- och framåtknapparna går bakåt och framåt i den, LIVE hoppar till nu. Med en fjärrkontroll når du tidslinjen med Upp från knapparna (Vänster / Höger, sedan OK). Använder lagringsutrymme medan du tittar: kopian växer medan kanalen spelas (cirka 3 GB i timmen för en HD-kanal) upp till {gb} GB på den här enheten, och sedan öppnas kanalen live igen en kort stund. Den raderas när du byter kanal eller stoppar. Gäller från nästa kanal.',
  'Presets': 'Förval',
  'Multiview presets': 'Multivy-förval',
  'Save these screens as a preset': 'Spara de här skärmarna som ett förval',
  'No presets yet. Save the screens on show to bring them back in one step.':
      'Inga förval än. Spara skärmarna som visas så får du tillbaka dem med ett steg.',
  'Hold a preset to rename, replace or delete it':
      'Håll in ett förval för att byta namn, ersätta eller ta bort det',
  'Replace with these screens': 'Ersätt med de här skärmarna',
  'Rename preset': 'Byt namn på förval',
  'Preset name': 'Förvalets namn',
  'Saved as a preset: {name}': 'Sparat som förval: {name}',
  'Replace which preset?': 'Vilket förval ska ersättas?',
  'You can keep 5 presets. Pick the one these screens replace.':
      'Du kan ha 5 förval. Välj det som de här skärmarna ersätter.',
  '{n} of this preset\'s channels weren\'t found':
      '{n} av förvalets kanaler hittades inte',
  'This preset\'s channels weren\'t found': 'Förvalets kanaler hittades inte',
  '1 screen': '1 skärm',
  '{n} screens': '{n} skärmar',
  'Choose a source · {n} available': 'Välj en källa · {n} tillgängliga',
  'Subtitle style': 'Undertextstil',
  'Subtitle background': 'Undertextbakgrund',
  'Subtitle colour': 'Undertextfärg',
  'Subtitle font': 'Undertextsnitt',
  'Black box': 'Svart ruta',
  'Faded box': 'Tonad ruta',
  'Outline only': 'Bara kontur',
  'Shadow only': 'Bara skugga',
  'Serif': 'Serif',
  'Monospace': 'Fast breddsnitt',
  'Text subtitles and closed captions, on this device. Picture subtitles (DVB, PGS) keep their own look. Also in the player\'s Subtitles menu.':
      'Textbaserad undertext och dövtexter, på den här enheten. Bildundertext (DVB, PGS) behåller sitt eget utseende. Finns också i spelarens meny Undertext.',
  'Search again': 'Sök igen',
  'Slow add-ons often answer the second time.':
      'Långsamma tillägg svarar ofta andra gången.',
  'OK: search again · Back: close': 'OK: sök igen · Bakåt: stäng',
  'Open by itself': 'Öppna av sig själv',
  'Opens {app} when the box starts, or also when it wakes from sleep. It opens as usual: Open on and Resume last channel decide where.':
      'Öppnar {app} när boxen startar, eller även när den vaknar ur viloläge. Den öppnas som vanligt: Öppna på och Återuppta senaste kanal avgör var.',
  'When the box starts': 'När boxen startar',
  'After a restart or a power cut.': 'Efter en omstart eller ett strömavbrott.',
  'When the box starts or wakes up': 'När boxen startar eller vaknar',
  'Waking up needs the free remote buttons add-on.':
      'För att vakna krävs det gratis tillägget Remote buttons.',
  'Done: {app} opens by itself when the box starts or wakes up.':
      'Klart: {app} öppnas av sig själv när boxen startar eller vaknar.',
  'Done: {app} opens by itself when the box starts.':
      'Klart: {app} öppnas av sig själv när boxen startar.',
  'Waking up needs the add-on': 'Att vakna kräver tillägget',
  'Android doesn\'t tell a sleeping app that the box woke up. The free "{name}" add-on can: it opens {app} when the box wakes up or starts. Install it, then turn it on in Android\'s Accessibility settings.':
      'Android säger inte till en sovande app att boxen har vaknat. Det gratis tillägget "{name}" kan det: det öppnar {app} när boxen vaknar eller startar. Installera det och slå sedan på det i Androids tillgänglighetsinställningar.',
  'Install the add-on': 'Installera tillägget',
  'Update the add-on': 'Uppdatera tillägget',
  'This needs the newest "{name}" add-on: it opens {app} when the box wakes up or starts.':
      'Det här kräver det senaste tillägget "{name}": det öppnar {app} när boxen vaknar eller startar.',
  'Turn on the add-on': 'Slå på tillägget',
  'Turn on "{name}" in Android\'s Accessibility settings. If Android says it is a restricted setting, allow restricted settings in its App info first. Remote buttons has both.':
      'Slå på "{name}" i Androids tillgänglighetsinställningar. Om Android säger att det är en begränsad inställning, tillåt begränsade inställningar i appens Appinfo först. Remote buttons har båda.',
  'Open Remote buttons': 'Öppna Remote buttons',
  'Allow Display over other apps': 'Tillåt Visa över andra appar',
  'To open by itself after a restart, Android needs {app} allowed to display over other apps: turn it on for {app} on the next screen. The free remote buttons add-on can open it instead.':
      'För att öppnas av sig själv efter en omstart måste Android tillåta {app} att visas över andra appar: slå på det för {app} på nästa skärm. Det gratis tillägget Remote buttons kan öppna den i stället.',
  'Open the setting': 'Öppna inställningen',
  'One more step': 'Ett steg till',
  'This box hides Android\'s Display over other apps page. The free "{name}" add-on opens {app} instead: Settings > Backup & devices > Remote buttons.':
      'Den här boxen döljer Androids sida Visa över andra appar. Det gratis tillägget "{name}" öppnar {app} i stället: Inställningar > Kopiering och enheter > Remote buttons.',
  'Devices on this sync': 'Enheter i den här synkningen',
  '{used} of {max} places used. A device unused for 30 days frees its place on its own.':
      '{used} av {max} platser används. En enhet som inte använts på 30 dagar lämnar sin plats av sig själv.',
  'Remove one to make room for this device.':
      'Ta bort en för att göra plats åt den här enheten.',
  'A device without a name': 'En enhet utan namn',
  'Its name shows once it has VesperTV 1.0.74 or newer.':
      'Namnet visas när den har VesperTV 1.0.74 eller senare.',
  'Remove {name}': 'Ta bort {name}',
  'It stops syncing and its place is freed. What is on it stays there. To sync it again, link it with a new code.':
      'Den slutar synka och dess plats frigörs. Det som finns på den ligger kvar. Länka den med en ny kod för att synka den igen.',
  'Another device removed this one from the sync. Link it again to sync.':
      'En annan enhet tog bort den här från synkningen. Länka den igen för att synka.',
  'Last synced: {time}': 'Senast synkad: {time}',
  'Main tabs': 'Huvudflikar',
  'Where the main tabs sit: the column on the left, or a pill along the top (Settings, Update Content, Vesper AI and Exit are in its More). The pill can stay up or slide away while you browse: Up brings it back. Just for this profile.':
      'Var huvudflikarna sitter: kolumnen till vänster eller en pill längst upp (Inställningar, Uppdatera innehåll, Vesper AI och Avsluta finns under Mer). Pillen kan stå kvar eller glida undan medan du bläddrar: Upp tar fram den igen. Gäller bara den här profilen.',
  'Left column': 'Vänster kolumn',
  'Top pill': 'Flikrad upptill',
  'Top pill, slides away': 'Pill upptill, glider undan',
  'Use your phone': 'Använd mobilen',
  'Sort the groups on your phone': 'Sortera grupperna på mobilen',
  'Choose on your phone': 'Välj på mobilen',
  'Scan the code with your phone: the playlist editor opens on these groups (Live TV, Movies and TV Shows at the top). Hide, show and move them, then press Save groups there: they change here at once.':
      'Skanna koden med mobilen: spellisteredigeraren öppnas på de här grupperna (Live-tv, Filmer och Serier överst). Dölj, visa och flytta dem och tryck sedan på Spara grupper där: de ändras här direkt.',
  'When you are done, press Confirm here to save the playlist and download the groups you kept.':
      'När du är klar, tryck på Bekräfta här för att spara spellistan och ladda ner de grupper du behöll.',
  'Same Wi-Fi or network as this device. The phone stays connected until you leave Group Management.':
      'Samma wifi eller nätverk som den här enheten. Mobilen förblir ansluten tills du lämnar Grupphantering.',
  'Unlimited': 'Obegränsat',
  'Faster downloads': 'Snabbare nedladdningar',
  'Movies and episodes download over up to 3 connections at once when one connection is slower than they play: big files (4K remuxes) always, others once the download falls behind, and only when the source allows more than one connection, so a slow server doesn\'t freeze the picture.':
      'Filmer och avsnitt laddas ner över upp till 3 anslutningar samtidigt när en anslutning är långsammare än de spelas: stora filer (4K-remuxar) alltid, andra när nedladdningen halkar efter, och bara när källan tillåter fler än en anslutning, så att en långsam server inte låser bilden.',
  'Data pool overlay': 'Datapool-överlägg',
  'Download speed and stream numbers in a corner':
      'Nedladdningshastighet och strömsiffror i ett hörn',
  'Keeps the lines you tick below in a corner of the player while a channel, movie or episode plays: how fast your provider really sends the stream, how much the stream needs, the data used and the buffer. When the download speed stays under what the stream needs, it turns amber: the provider or the connection is too slow for that stream, and it will stop to buffer.':
      'Håller raderna du bockar för nedan i ett hörn av spelaren medan en kanal, film eller ett avsnitt spelas: hur snabbt din leverantör egentligen skickar strömmen, hur mycket strömmen behöver, använd data och bufferten. När nedladdningshastigheten ligger under det strömmen behöver blir det gult: leverantören eller anslutningen är för långsam för strömmen, och den kommer att stanna för att buffra.',
  'Overlay corner': 'Överläggets hörn',
  'Top left': 'Uppe till vänster',
  'Top right': 'Uppe till höger',
  'Bottom left': 'Nere till vänster',
  'Bottom right': 'Nere till höger',
  'Overlay transparency': 'Överläggets genomskinlighet',
  'How much of the picture shows through the background of the overlay. 100 %: only the text, with a shadow.':
      'Hur mycket av bilden som syns genom överläggets bakgrund. 100 %: bara texten, med skugga.',
  'Download speed': 'Nedladdningshastighet',
  'How fast the provider sends it (last 5 s)':
      'Hur snabbt leverantören skickar den (senaste 5 s)',
  'Stream needs': 'Strömmen behöver',
  'The bitrate the stream plays at': 'Den bithastighet som strömmen spelas i',
  'Data used': 'Använd data',
  'Downloaded since the stream started': 'Nedladdat sedan strömmen startade',
  'Seconds of video ready ahead': 'Sekunder video redo i förväg',
  'Resolution, frame rate and codec': 'Upplösning, bildfrekvens och codec',
  'Codec and channels': 'Codec och kanaler',
  'Frames the device could not show in time':
      'Bildrutor som enheten inte hann visa',
  'Reconnects': 'Återanslutningar',
  'Dropped connections the player opened again':
      'Tappade anslutningar som spelaren öppnade igen',
  'A line of the Data pool overlay.': 'En rad i Datapool-överlägget.',
  '{count} connections': '{count} anslutningar',
  'buffer full': 'bufferten full',
  '(file average)': '(filmedel)',
  '(declared)': '(angiven)',
  'Hide overlay': 'Dölj överlägget',
  'Show overlay': 'Visa överlägget',
  'While it is on, the player has a Hide overlay / Show overlay button.':
      'När det är på har spelaren en knapp Dölj överlägget / Visa överlägget.',
  'Overlay size': 'Överläggets storlek',
  'How big the overlay\'s text is: 100 % is the usual size.':
      'Hur stor överläggets text är: 100 % är vanlig storlek.',
  'Show / hide the Data pool overlay': 'Visa / dölj Datapool-överlägget',
  'Movies out on digital in the last 30 days':
      'Filmer som kommit på digitalt de senaste 30 dagarna',
  'TV Show': 'Serie',
  'New series': 'Ny serie',
  'New season {n}': 'Ny säsong {n}',
  'More info': 'Mer info',
  'What\'s New on Home': 'Nytt på Hem',
  'A slideshow of new movies and shows':
      'Ett bildspel med nya filmer och serier',
  'The Media Hub\'s What\'s New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your Media Hub stream add-ons.':
      'Media Hubs bildspel Nytt högst upp på Hem: filmer som nyss kommit på digitalt (hyra, köp eller streaming) och serier med en ny säsong, mest sedda först. Spela eller Mer info på var och en. De spelas från dina strömtillägg i Media Hub.',
  'The Media Hub\'s What\'s New slideshow at the top of Home: films just out on digital (rent, buy or streaming) and shows with a new season, most watched first. Play or More info on each; they play from your own media server.':
      'Media Hubs bildspel Nytt högst upp på Hem: filmer som nyss kommit på digitalt (hyra, köp eller streaming) och serier med en ny säsong, mest sedda först. Spela eller Mer info på var och en. De spelas från din egen mediaserver.',
  'History group': 'Historikgrupp',
  'The TV tab\'s History row (the channels you watched last). Each profile has its own.':
      'Raden Historik på TV-fliken (kanalerna du senast tittade på). Varje profil har sin egen.',
  'Hide History group': 'Dölj historikgruppen',
  'Hide these channels': 'Dölj de här kanalerna',
  '{count} hidden — find them again in Settings > Playlist Manager > Hidden Channels':
      '{count} dolda. Hitta dem igen i Inställningar > Spellistehanteraren > Dolda kanaler',
  'Resumed at {time}': 'Återupptog vid {time}',
  'Up to {count} extra guides per playlist.':
      'Upp till {count} extra tablåer per spellista.',
  'Remove this guide from the playlist? The channels it filled go back to no guide.':
      'Ta bort den här tablån från spellistan? Kanalerna den fyllde blir utan tablå igen.',
  'Free guides by country': 'Gratis tablåer per land',
  'The list of free guides did not answer. Try again later.':
      'Listan över gratis tablåer svarade inte. Försök igen senare.',
  'Reading the list of free guides…': 'Läser listan över gratis tablåer…',
  'Added': 'Tillagd',
  '{count} channels without a guide': '{count} kanaler utan tablå',
  'Fill the channels that have no guide with free guides from {site}, a free site run on donations. VesperTV links your channels to their channels by name. A guide only fills the channels no earlier guide fills.':
      'Fyll kanalerna som saknar tablå med gratis tablåer från {site}, en gratis sajt som drivs på donationer. VesperTV kopplar dina kanaler till deras kanaler efter namn. En tablå fyller bara de kanaler som ingen tidigare tablå fyller.',
  'Add the ticked guides ({count})':
      'Lägg till de ikryssade tablåerna ({count})',
  'Suggested for this playlist': 'Föreslagna för den här spellistan',
  'Added to this playlist': 'Tillagda i den här spellistan',
  'Networks and sports': 'Kanaler och sport',
  'Linking your channels…': 'Kopplar dina kanaler…',
  'Loading the programmes…': 'Laddar programmen…',
  'Downloading the guides…': 'Laddar ner tablåerna…',
  'This can take a few minutes. You can leave this page: it carries on.':
      'Det här kan ta några minuter. Du kan lämna sidan: det fortsätter.',
  'Adding the guides did not work: {error}':
      'Det gick inte att lägga till tablåerna: {error}',
  'No channel was linked: the names in these guides did not match your channels.':
      'Ingen kanal kopplades: namnen i de här tablåerna matchade inte dina kanaler.',
  '{count} channels now have a guide.': '{count} kanaler har nu en tablå.',
  '{count} more might be a match: link them yourself in EPG Matching (the next tab).':
      '{count} till kan vara en matchning: koppla dem själv i EPG-matchning (nästa flik).',
  'Not downloaded: {names}. They are tried again at the next guide update.':
      'Inte nedladdade: {names}. De provas igen vid nästa tablåuppdatering.',
  'An AI app wants to add {count} free guides.':
      'En AI-app vill lägga till {count} gratis tablåer.',
  'An AI app wants to remove {count} free guides.':
      'En AI-app vill ta bort {count} gratis tablåer.',
  'Your provider refused this channel: too many connections on this account. Still trying to reconnect...':
      'Din leverantör nekade den här kanalen: för många anslutningar på kontot. Försöker fortfarande återansluta...',
  'Your provider refused this channel (HTTP {code}). The account may be in use on another device, expired or blocked. Still trying to reconnect...':
      'Din leverantör nekade den här kanalen (HTTP {code}). Kontot kan användas på en annan enhet, ha gått ut eller vara spärrat. Försöker fortfarande återansluta...',
  'Your provider doesn\'t have this channel any more (HTTP {code}). Still trying to reconnect...':
      'Din leverantör har inte den här kanalen längre (HTTP {code}). Försöker fortfarande återansluta...',
  'Speed test': 'Hastighetstest',
  'How fast your internet and your provider are':
      'Hur snabbt ditt internet och din leverantör är',
  'Tests this device\'s internet, then your provider on one of your live channels. Whatever is playing stops during the test.':
      'Testar den här enhetens internet och sedan din leverantör på en av dina livekanaler. Det som spelas stoppas under testet.',
  'See how fast this device\'s internet is, and how fast your provider sends one of your channels.':
      'Se hur snabbt den här enhetens internet är och hur snabbt din leverantör skickar en av dina kanaler.',
  'Whatever is playing stops during the test. The internet part uses Cloudflare\'s free speed test: about 10 seconds, up to 300 MB on a fast line.':
      'Det som spelas stoppas under testet. Internetdelen använder Cloudflares gratis hastighetstest: cirka 10 sekunder, upp till 300 MB på en snabb anslutning.',
  'Start the test': 'Starta testet',
  'Test again': 'Testa igen',
  'Channel: {name}': 'Kanal: {name}',
  'Choose the channel to test': 'Välj kanal att testa',
  'Play a live channel once to test your provider too.':
      'Spela en livekanal en gång för att testa din leverantör också.',
  'Testing the internet...': 'Testar internet...',
  'Testing {name}...': 'Testar {name}...',
  'Internet': 'Internet',
  'Ping {n} ms': 'Ping {n} ms',
  'Enough for 4K': 'Räcker för 4K',
  'Enough for HD, not 4K': 'Räcker för HD, inte 4K',
  'Enough for SD only': 'Räcker bara för SD',
  'Too slow for most channels': 'För långsamt för de flesta kanaler',
  'Your provider': 'Din leverantör',
  'Keeps up: this channel comes in faster than it plays.':
      'Hänger med: kanalen kommer in snabbare än den spelas.',
  'Just keeps up: a busy moment could make it buffer.':
      'Hänger precis med: ett tungt ögonblick kan göra att den buffrar.',
  'Too slow: this channel comes in slower than it plays, so it will buffer.':
      'För långsamt: kanalen kommer in långsammare än den spelas, så den kommer att buffra.',
  'Needs {need} Mbit/s, came in at {got} Mbit/s':
      'Behöver {need} Mbit/s, kom in med {got} Mbit/s',
  'Came in at {n} Mbit/s. VesperTV can\'t tell what this channel needs (not MPEG-TS or HLS).':
      'Kom in med {n} Mbit/s. VesperTV kan inte avgöra vad kanalen behöver (inte MPEG-TS eller HLS).',
  'Started in {s} s': 'Startade på {s} s',
  'The provider refused the channel (HTTP {code}). If your subscription allows one connection, make sure nothing else is playing on it.':
      'Leverantören nekade kanalen (HTTP {code}). Om din prenumeration tillåter en anslutning, se till att inget annat spelas på den.',
  'The provider answered but sent no picture.':
      'Leverantören svarade men skickade ingen bild.',
  'The provider didn\'t answer.': 'Leverantören svarade inte.',
  'Skipped: a recording is using your provider connection.':
      'Hoppades över: en inspelning använder din leverantörsanslutning.',
  'Couldn\'t reach the speed test server. Check the internet connection.':
      'Kunde inte nå servern för hastighetstestet. Kontrollera internetanslutningen.',
  'All good: your internet and your provider keep up with this channel.':
      'Allt bra: ditt internet och din leverantör hänger med för den här kanalen.',
  'Your internet is fast enough: the slow part is your provider (or the way to its server).':
      'Ditt internet är snabbt nog: det långsamma är din leverantör (eller vägen till dess server).',
  'Your internet is too slow for this channel.':
      'Ditt internet är för långsamt för den här kanalen.',
  'Cloudflare\'s speed test is pausing this connection after too many tests. Try again in {n} min.':
      'Cloudflares hastighetstest pausar den här anslutningen efter för många test. Försök igen om {n} min.',
  'Media Hub rows': 'Media Hub-rader',
  'No trailer found for this title.':
      'Ingen trailer hittades för den här titeln.',
  'On digital {date}': 'På digitalt {date}',
  'What\'s New slideshow': 'Bildspelet Nytt',
  'The slideshow of new movies and shows at the top of the Media Hub\'s Movies and TV Shows. Off: they open on their rows.':
      'Bildspelet med nya filmer och serier högst upp i Media Hubs Filmer och Serier. Av: de öppnas på sina rader.',
  'Couldn\'t reach your Tuliprox server ({host}). Check this device\'s internet connection and try again.':
      'Kunde inte nå din Tuliprox-server ({host}). Kontrollera den här enhetens internetanslutning och försök igen.',
  'Your Tuliprox server ({host}) turned Vesper sync off for this playlist user. Move the sync back to VesperTV\'s server, or ask the server\'s owner to turn it on again.':
      'Din Tuliprox-server ({host}) stängde av Vesper-synkning för den här spellisteanvändaren. Flytta tillbaka synkningen till VesperTV:s server eller be serverns ägare slå på den igen.',
  'Your Tuliprox server ({host}) refused the playlist\'s sign-in. Check the playlist\'s user name and password, or move the sync back to VesperTV\'s server.':
      'Din Tuliprox-server ({host}) nekade spellistans inloggning. Kontrollera spellistans användarnamn och lösenord, eller flytta tillbaka synkningen till VesperTV:s server.',
  'Your Tuliprox server ({host}) is out of room for the sync. Free some space on it, or move the sync back to VesperTV\'s server.':
      'Din Tuliprox-server ({host}) har slut på utrymme för synkningen. Frigör utrymme på den eller flytta tillbaka synkningen till VesperTV:s server.',
  'Kept on VesperTV\'s server (up to {max} devices).':
      'Sparas på VesperTV:s server (upp till {max} enheter).',
  'Kept on your Tuliprox server ({host}), no device limit.':
      'Sparas på din Tuliprox-server ({host}), ingen enhetsgräns.',
  'Move the sync back to VesperTV\'s server':
      'Flytta tillbaka synkningen till VesperTV:s server',
  'Move the sync to your Tuliprox server':
      'Flytta synkningen till din Tuliprox-server',
  'VesperTV\'s server takes up to {max} devices. Your devices follow at their next sync; past {max}, a device stops syncing until another one is removed.':
      'VesperTV:s server tar upp till {max} enheter. Dina enheter följer med vid nästa synkning. Över {max} slutar en enhet synka tills en annan tas bort.',
  'Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist, Tuliprox or not. Your Tuliprox ({host}) only stores the data sealed: it can\'t read it. Devices on VesperTV 1.0.74 or older stay on the old copy until they\'re updated.':
      'Dina enheter följer med vid nästa synkning, utan enhetsgräns. Allt fortsätter synkas: alla spellistor, med Tuliprox eller inte. Din Tuliprox ({host}) lagrar bara data förseglad: den kan inte läsa den. Enheter med VesperTV 1.0.74 eller äldre stannar på den gamla kopian tills de uppdateras.',
  'Where should the sync live?': 'Var ska synkningen ligga?',
  'Your Tuliprox server': 'Din Tuliprox-server',
  '{host} · no device limit. It stores your data sealed: it can\'t read it.':
      '{host} · ingen enhetsgräns. Den lagrar dina data förseglade: den kan inte läsa dem.',
  'VesperTV\'s server': 'VesperTV:s server',
  'Up to {max} devices.': 'Upp till {max} enheter.',
  '{used} devices on this sync. Your Tuliprox server has no device limit. A device unused for 30 days drops off on its own.':
      '{used} enheter i den här synkningen. Din Tuliprox-server har ingen enhetsgräns. En enhet som inte använts på 30 dagar lämnar av sig själv.',
  'Watch what another device records or downloads to a shared folder':
      'Titta på det en annan enhet spelar in eller laddar ner till en delad mapp',
  'No folder with that name in the shared folder':
      'Ingen mapp med det namnet i den delade mappen',
  'This computer only accepts SMB 3, which VesperTV can\'t use on this device yet':
      'Den här datorn godtar bara SMB 3, som VesperTV inte kan använda på den här enheten än',
  'Saved. Its videos show in Recordings.':
      'Sparat. Videorna visas i Inspelningar.',
  'Watch what another VesperTV device (an Android box) records or downloads to a shared folder on a computer or NAS. Use the same folder, user name and password as on that device.':
      'Titta på det en annan VesperTV-enhet (en Android-box) spelar in eller laddar ner till en delad mapp på en dator eller NAS. Använd samma mapp, användarnamn och lösenord som på den enheten.',
  'The user name and password stay on this device. The videos show in Recordings > On the network folder.':
      'Användarnamnet och lösenordet stannar på den här enheten. Videorna visas i Inspelningar > I nätverksmappen.',
  'Folder inside it': 'Mapp i den',
  'Rebuffers': 'Ombuffringar',
  'Times the picture stopped to buffer on this channel, and for how long':
      'Gånger bilden stannade för att buffra på den här kanalen, och hur länge',
  'On this profile only ({name}). Each profile has its own switch; off on every profile frees the account\'s stream slot.':
      'Bara på den här profilen ({name}). Varje profil har sin egen strömbrytare. Av på alla profiler frigör kontots strömplats.',
  'This playlist is off for this profile — turn it on in Settings > Playlist Manager to watch.':
      'Den här spellistan är av för den här profilen. Slå på den i Inställningar > Spellistehanteraren för att titta.',
  'Your provider\'s channel numbers': 'Din leverantörs kanalnummer',
  'The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. Type one with the remote\'s number keys to change channel. A playlist without numbers counts its rows.':
      'Numren som din leverantör eller server (som Tuliprox eller Dispatcharr) ger sina kanaler, eller dina egna från spellisteredigeraren, i tablån. Skriv ett med fjärrens sifferknappar för att byta kanal. En spellista utan nummer räknar sina rader.',
  'No channel {n}': 'Ingen kanal {n}',
  'Go to a day': 'Gå till en dag',
  '{day}: pick a time': '{day}: välj en tid',
  'Radio': 'Radio',
  'Couldn\'t reach your Dispatcharr server ({host}). Check this device\'s internet connection and try again.':
      'Kunde inte nå din Dispatcharr-server ({host}). Kontrollera den här enhetens internetanslutning och försök igen.',
  'Your Dispatcharr server ({host}) has no app data storage: it needs Dispatcharr 0.33 or newer. Update Dispatcharr, or keep the sync on VesperTV\'s server.':
      'Din Dispatcharr-server ({host}) har ingen lagring för appdata: den kräver Dispatcharr 0.33 eller senare. Uppdatera Dispatcharr eller behåll synkningen på VesperTV:s server.',
  'Your Dispatcharr server ({host}) refused the sign-in VesperTV keeps for the sync. Move the sync back to VesperTV\'s server, then move it to Dispatcharr again.':
      'Din Dispatcharr-server ({host}) nekade den inloggning som VesperTV sparar för synkningen. Flytta tillbaka synkningen till VesperTV:s server och flytta den sedan till Dispatcharr igen.',
  'Your Dispatcharr user on {host} has no room left for app data ({size} needed, {limit} free). Clear another app\'s data in Dispatcharr (Users, App Data), or keep the sync on VesperTV\'s server.':
      'Din Dispatcharr-användare på {host} har inget utrymme kvar för appdata ({size} behövs, {limit} ledigt). Rensa en annan apps data i Dispatcharr (Users, App Data) eller behåll synkningen på VesperTV:s server.',
  'Your sync is {size}, and your Dispatcharr server ({host}) keeps up to {limit} for each app. It stays on VesperTV\'s server. Dispatcharr\'s admin may be able to raise the limit.':
      'Din synkning är {size}, och din Dispatcharr-server ({host}) sparar upp till {limit} per app. Den ligger kvar på VesperTV:s server. Dispatcharrs administratör kanske kan höja gränsen.',
  'Move the sync to your Dispatcharr server':
      'Flytta synkningen till din Dispatcharr-server',
  'Your devices follow at their next sync, with no device limit. Everything keeps syncing: every playlist. Your Dispatcharr ({host}) only stores the data sealed in its app data: it can\'t read it. Dispatcharr keeps a limited amount for each app (128 KB unless its admin raised it): if the sync grows past it, the sync moves back to VesperTV\'s server on its own. Devices on an older VesperTV stay on the old copy until they\'re updated.':
      'Dina enheter följer med vid nästa synkning, utan enhetsgräns. Allt fortsätter synkas: alla spellistor. Din Dispatcharr ({host}) lagrar bara data förseglad i sin appdata: den kan inte läsa den. Dispatcharr sparar en begränsad mängd per app (128 KB om inte administratören höjt det): om synkningen växer förbi det flyttas den tillbaka till VesperTV:s server av sig själv. Enheter med en äldre VesperTV stannar på den gamla kopian tills de uppdateras.',
  'Kept on your Dispatcharr server ({host}), no device limit.':
      'Sparas på din Dispatcharr-server ({host}), ingen enhetsgräns.',
  'The sync grew past what your Dispatcharr server ({host}) keeps for one app ({limit}), so it moved back to VesperTV\'s server. Your devices follow at their next sync.':
      'Synkningen växte förbi det som din Dispatcharr-server ({host}) sparar för en app ({limit}), så den flyttades tillbaka till VesperTV:s server. Dina enheter följer med vid nästa synkning.',
  '{used} devices on this sync. Your Dispatcharr server has no device limit. Each device shows when it last sent a change.':
      '{used} enheter i den här synkningen. Din Dispatcharr-server har ingen enhetsgräns. Varje enhet visar när den senast skickade en ändring.',
  'Your Dispatcharr server ({host}) doesn\'t let this device\'s network in (Dispatcharr\'s Network Access settings). Allow it there, or keep the sync on VesperTV\'s server.':
      'Din Dispatcharr-server ({host}) släpper inte in den här enhetens nätverk (Dispatcharrs Network Access-inställningar). Tillåt det där eller behåll synkningen på VesperTV:s server.',
  'Connection check': 'Anslutningskontroll',
  'Before a live channel opens, VesperTV asks your provider how many of the account\'s connections are in use. When the account is full (another TV, a Multiview screen), the same channel plays from another of your playlists instead of cutting the other stream. Xtream playlists only, for channels another playlist also has. It can add a moment to those channel starts.':
      'Innan en livekanal öppnas frågar VesperTV din leverantör hur många av kontots anslutningar som används. När kontot är fullt (en annan tv, en Multivy-skärm) spelas samma kanal från en annan av dina spellistor i stället för att kapa den andra strömmen. Bara Xtream-spellistor, för kanaler som en annan spellista också har. Det kan göra att de kanalerna startar lite senare.',
  '{full} is full ({active} of {max} in use): playing from {other}':
      '{full} är full ({active} av {max} används): spelar från {other}',
  'In use now': 'Används nu',
  '{active} of {max}': '{active} av {max}',
  '{active} (no limit)': '{active} (ingen gräns)',
  '{active} of {max} connections in use':
      '{active} av {max} anslutningar används',
  '{active} connections in use (no limit)':
      '{active} anslutningar används (ingen gräns)',
  'Row': 'Rad',
  'List': 'Lista',
  'Grid': 'Rutnät',
  'Showing {shown} of {total}: type more to narrow it down':
      'Visar {shown} av {total}: skriv mer för att begränsa',
  'New digital releases of movies and shows in the Media Hub. They play from your own media server.':
      'Nya digitala utgåvor av filmer och serier i Media Hub. De spelas från din egen mediaserver.',
  'The numbers your provider or server (like Tuliprox or Dispatcharr) gives its channels, or your own from the playlist editor, in the guide. A playlist without numbers counts its rows.':
      'Numren som din leverantör eller server (som Tuliprox eller Dispatcharr) ger sina kanaler, eller dina egna från spellisteredigeraren, i tablån. En spellista utan nummer räknar sina rader.',
  'Player app': 'Spelarapp',
  'The app that opens streams with Open in external player (hold OK on a channel, movie or episode): one on this device that opens video links (install VLC, MX Player... to see it here), or Ask each time for Android\'s list. Once one is chosen, the player\'s options row has an External player button.':
      'Appen som öppnar strömmar med Öppna i extern spelare (håll in OK på en kanal, film eller ett avsnitt): en på den här enheten som öppnar videolänkar (installera VLC, MX Player... för att se den här), eller Fråga varje gång för Androids lista. När en är vald har spelarens alternativrad en knapp Extern spelare.',
  'Ask each time': 'Fråga varje gång',
  'Not set': 'Inte vald',
  'Open in the external player automatically':
      'Öppna i den externa spelaren automatiskt',
  'Off: only the streams you choose open in the Player app (Open in external player when you hold OK, or the player\'s External player button). Live TV, Movies & episodes or Everything: those open there by themselves instead of VesperTV\'s player. The guide preview, the Home mini player, Multiview, trailers, recordings and protected (DRM) channels still play here. VesperTV\'s own features (Live pause, catch-up controls, Multiview, recording, Sources, the Data pool overlay) don\'t work inside the other app. Movies and episodes carry on where you left them when the app tells VesperTV.':
      'Av: bara strömmar du väljer öppnas i Spelarappen (Öppna i extern spelare när du håller in OK, eller spelarens knapp Extern spelare). Live-tv, Filmer och avsnitt eller Allt: de öppnas där av sig själva i stället för i VesperTV:s spelare. Förhandsvisningen i tablån, minispelaren på Hem, Multivy, trailrar, inspelningar och skyddade (DRM) kanaler spelas fortfarande här. VesperTV:s egna funktioner (Livepaus, catch-up-kontroller, Multivy, inspelning, Källor, Datapool-överlägget) fungerar inte i den andra appen. Filmer och avsnitt fortsätter där du slutade när appen berättar det för VesperTV.',
  'Movies & episodes': 'Filmer och avsnitt',
  'Open in external player': 'Öppna i extern spelare',
  'Play in external player': 'Spela i extern spelare',
  'VLC: to keep your place, VLC needs storage access (Android Settings > Apps > VLC > Permissions). No sound? Turn on Digital audio output (passthrough) in VLC\'s Settings > Audio.':
      'VLC: för att komma ihåg var du är behöver VLC åtkomst till lagring (Androids Inställningar > Appar > VLC > Behörigheter). Inget ljud? Slå på Digital ljudutgång (passthrough) i VLC:s Inställningar > Ljud.',
  'VesperTV couldn\'t see where VLC stopped. To keep your place, allow VLC\'s storage access (Android Settings > Apps > VLC > Permissions).':
      'VesperTV kunde inte se var VLC stannade. För att komma ihåg var du är, tillåt VLC åtkomst till lagring (Androids Inställningar > Appar > VLC > Behörigheter).',
  'External player': 'Extern spelare',
  '{app} is not installed any more. Playing in VesperTV.':
      '{app} är inte installerad längre. Spelar i VesperTV.',
  '{app} can\'t open this link. Playing in VesperTV.':
      '{app} kan inte öppna den här länken. Spelar i VesperTV.',
  'No other app can play this. Playing in VesperTV.':
      'Ingen annan app kan spela det här. Spelar i VesperTV.',
  'Play with': 'Spela med',
  'Frosted tab bar': 'Frostad flikrad',
  'The tab bars at the bottom of the screen (main tabs, Media Hub) turn to see-through frosted glass: the page scrolls on under them, blurred. Just for this profile.':
      'Flikraderna längst ner på skärmen (huvudflikar, Media Hub) blir genomskinligt frostat glas: sidan rullar vidare under dem, suddig. Gäller bara den här profilen.',
  'Video player': 'Videospelare',
  'Automatic: full screen goes on with mpv, on the preview\'s own stream, and uses AetherEngine (through Apple\'s own video player) for Dolby Vision and HDR, so the TV switches to its HDR mode, and for Dolby Atmos or TrueHD sound that its tags or name announce, so Atmos with height reaches your receiver. A channel or film that played that way once opens with AetherEngine straight away. A stream AetherEngine can\'t open plays with mpv. AetherEngine: every full screen, never switches to mpv (also Atmos that nothing announced). mpv: the player VesperTV always had. The preview, the mini player and Multiview always use mpv. Applies from the next channel or movie.':
      'Automatiskt: helskärm fortsätter med mpv, på förhandsvisningens egen ström, och använder AetherEngine (via Apples egen videospelare) för Dolby Vision och HDR, så att tv:n växlar till sitt HDR-läge, och för Dolby Atmos- eller TrueHD-ljud som dess taggar eller namn anger, så att Atmos med höjd når din receiver. En kanal eller film som en gång spelats så öppnas med AetherEngine direkt. En ström som AetherEngine inte kan öppna spelas med mpv. AetherEngine: all helskärm, växlar aldrig till mpv (även Atmos som inget angav). mpv: spelaren som VesperTV alltid haft. Förhandsvisningen, minispelaren och Multivy använder alltid mpv. Gäller från nästa kanal eller film.',
  'Stream info in Multiview': 'Stream-info i Multivy',
  'Every Multiview screen shows the lines ticked below for its own stream. Multiview\'s top bar and each screen\'s OK menu have a Stream info button that turns it on and off.':
      'Varje Multivy-skärm visar raderna som är ikryssade nedan för sin egen ström. Multivys övre fält och varje skärms OK-meny har en knapp Stream-info som slår på och av den.',
  'Show stream info': 'Visa stream-info',
  'Hide stream info': 'Dölj stream-info',
  'Play next': 'Spela härnäst',
  'Add to queue': 'Lägg till i kön',
  'Start radio': 'Starta radio',
  'Remove from Liked songs': 'Ta bort från Gillade låtar',
  'Like': 'Gilla',
  'Add to playlist…': 'Lägg till i spellista…',
  'Go to album': 'Gå till albumet',
  'Go to artist': 'Gå till artisten',
  'Remove from queue': 'Ta bort från kön',
  'Remove from this playlist': 'Ta bort från den här spellistan',
  '{title} plays next': '{title} spelas härnäst',
  'Added to the queue': 'Tillagd i kön',
  '{title} radio': 'Radio: {title}',
  'Add to playlist': 'Lägg till i spellista',
  'New playlist…': 'Ny spellista…',
  'New playlist': 'Ny spellista',
  'Added to {name}': 'Tillagd i {name}',
  'Send the link from your phone': 'Skicka länken från mobilen',
  'Type the link': 'Skriv länken',
  'Reading the playlist…': 'Läser spellistan…',
  'Finding songs: {done} of {total}': 'Hittar låtar: {done} av {total}',
  '{name}: {found} of {total} songs found':
      '{name}: {found} av {total} låtar hittades',
  'Playing from': 'Spelas från',
  'Shuffle': 'Blanda',
  'Repeat': 'Upprepa',
  'Repeat all': 'Upprepa alla',
  'Repeat this song': 'Upprepa den här låten',
  'Now playing': 'Spelas nu',
  'Lyrics': 'Låttext',
  'Up next': 'Nästa',
  'Sound': 'Ljud',
  'No lyrics for this song.': 'Ingen låttext för den här låten.',
  'Stops in {minutes} min': 'Stoppar om {minutes} min',
  'Same loudness for every song': 'Samma ljudstyrka för alla låtar',
  'Keep playing similar songs': 'Fortsätt spela liknande låtar',
  'When an album or playlist ends, a radio of its last song carries on.':
      'När ett album eller en spellista tar slut fortsätter en radio baserad på dess sista låt.',
  'Stops at the end of this song': 'Stoppar när den här låten är slut',
  'Stop the music': 'Stoppa musiken',
  '{minutes} minutes': '{minutes} minuter',
  'End of this song': 'Slutet av den här låten',
  'Album': 'Album',
  'Artist': 'Artist',
  'Length {time}': 'Längd {time}',
  'Liked songs': 'Gillade låtar',
  '{name} mix': 'Mix: {name}',
  'Removed from your library': 'Borttagen från ditt bibliotek',
  'Saved to your library': 'Sparad i ditt bibliotek',
  'Rename playlist': 'Byt namn på spellistan',
  'Clear history?': 'Rensa historiken?',
  'Quick picks start over from what you play next.':
      'Snabbval börjar om utifrån det du spelar härnäst.',
  'Clear history': 'Rensa historiken',
  'Songs you like show here. Hold OK on a song (or press and hold it) and pick Like.':
      'Låtar du gillar visas här. Håll in OK på en låt (eller tryck och håll) och välj Gilla.',
  'Songs you play show here.': 'Låtar du spelar visas här.',
  'Add songs with Add to playlist… in a song\'s menu (hold OK on it, or press and hold it).':
      'Lägg till låtar med Lägg till i spellista… i en låts meny (håll in OK på den, eller tryck och håll).',
  '{n} song': '{n} låt',
  '{n} songs': '{n} låtar',
  'Top songs': 'Mest spelade låtar',
  'Mix': 'Mix',
  'All songs': 'Alla låtar',
  'Saved': 'Sparat',
  'Library': 'Bibliotek',
  'Songs, albums, artists': 'Låtar, album, artister',
  'Top results': 'Toppresultat',
  'Top result': 'Toppresultat',
  'Songs': 'Låtar',
  'Albums': 'Album',
  'Artists': 'Artister',
  'Videos': 'Videor',
  'Nothing found for "{query}".': 'Hittade inget för "{query}".',
  '{artist} station': 'Station: {artist}',
  'Starting {name}…': 'Startar {name}…',
  'Play a few songs: your quick picks are made from what you listen to.':
      'Spela några låtar: dina snabbval görs av det du lyssnar på.',
  'Quick picks': 'Snabbval',
  'Based on what you play': 'Baserat på det du spelar',
  'Listen again': 'Lyssna igen',
  'Your stations': 'Dina stationer',
  'Station': 'Station',
  'Forgotten favourites': 'Bortglömda favoriter',
  'Stations of the artists you play most show here. Or pick a mood below.':
      'Stationer för artisterna du spelar mest visas här. Eller välj en stämning nedan.',
  'Song radios': 'Låtradior',
  'From songs you played': 'Från låtar du spelat',
  'Moods & genres': 'Stämningar och genrer',
  'Your music': 'Din musik',
  'Your playlists': 'Dina spellistor',
  'Saved albums': 'Sparade album',
  'Saved playlists': 'Sparade spellistor',
  'Couldn\'t play {title}.': 'Kunde inte spela {title}.',
  '3 songs in a row couldn\'t play, so the music is paused. Check the connection, then press Play.':
      '3 låtar i rad kunde inte spelas, så musiken är pausad. Kontrollera anslutningen och tryck sedan på Spela.',
  'Hide V-Musik': 'Dölj V-Musik',
  'Hides V-Musik (music).': 'Döljer V-Musik (musik).',
  'About': 'Om',
  'MORE': 'MER',
  'LESS': 'MINDRE',
  'For you': 'För dig',
  'Search your library': 'Sök i ditt bibliotek',
  'Artists you follow': 'Artister du följer',
  'Sleep timer': 'Insomningstimer',
  'Timer off': 'Timer av',
  '{n} minutes': '{n} minuter',
  'End of this programme ({time})': 'Slutet av det här programmet ({time})',
  'Sleep': 'Sov',
  'Sleep · {n} min': 'Sov · {n} min',
  'Still watching?': 'Tittar du fortfarande?',
  'The sleep timer stops playback in a minute.':
      'Insomningstimern stoppar uppspelningen om en minut.',
  'Keep watching ({n} more minutes)': 'Fortsätt titta ({n} minuter till)',
  'Stop now': 'Stoppa nu',
  'Guide time': 'Tablåtid',
  'Guide times': 'Tablåtider',
  'If every programme of a guide starts too early or too late, move that guide\'s times here.':
      'Om alla program i en tablå startar för tidigt eller för sent, flytta tablåns tider här.',
  'Guide time saved. Updating the guide…':
      'Tablåtiden sparades. Uppdaterar tablån…',
  'Guide\'s own times': 'Tablåns egna tider',
  '{h} h': '{h} tim',
  'Lock again now': 'Lås igen nu',
  'Remove the PIN lock': 'Ta bort pinlåset',
  'The PIN lock is off for {group}.': 'Pinlåset är av för {group}.',
  '{group} is locked with the PIN. Its channels show again once the PIN opens it.':
      '{group} är låst med pinkoden. Kanalerna visas igen när pinkoden öppnar den.',
  'This group is locked with the PIN.': 'Den här gruppen är låst med pinkoden.',
  'Select the group to enter the PIN.': 'Välj gruppen för att ange pinkoden.',
  'Locked with the PIN': 'Låst med pinkoden',
  'This channel is in a group locked with the PIN. Open the group with the PIN to watch it.':
      'Den här kanalen ligger i en grupp som är låst med pinkoden. Öppna gruppen med pinkoden för att titta.',
  'Groups opened with the PIN lock again at the same time.':
      'Grupper som öppnats med pinkoden låses igen samtidigt.',
  'Highlights': 'Höjdpunkter',
  'Condensed game': 'Matchen i korthet',
  'Recap': 'Sammanfattning',
  'Goal': 'Mål',
  'Looking for highlights…': 'Letar efter höjdpunkter…',
  'No highlights yet. The leagues usually post them within a few hours after the game.':
      'Inga höjdpunkter än. Ligorna lägger vanligtvis upp dem inom några timmar efter matchen.',
  'This video could not be opened.': 'Videon kunde inte öppnas.',
  'DNS': 'DNS',
  'System': 'System',
  'DNS for this provider': 'DNS för den här leverantören',
  'System: your internet provider\'s DNS, and Cloudflare / Google when it can\'t find this provider. Cloudflare or Google: always theirs, for a provider your internet provider blocks. For this provider\'s lists, guides and channels, on this device only. Applies from the next channel.':
      'System: din internetleverantörs DNS, och Cloudflare / Google när den inte hittar den här leverantören. Cloudflare eller Google: alltid deras, för en leverantör som din internetleverantör blockerar. För den här leverantörens listor, tablåer och kanaler, bara på den här enheten. Gäller från nästa kanal.',
  'User agent': 'User agent',
  'User agent for this provider': 'User agent för den här leverantören',
  'Sends: {agent}': 'Skickar: {agent}',
  'Edit…': 'Ändra…',
  'What this playlist\'s list, guide and channels tell the provider they are. Some providers only play, or only play without ads, in apps they know. A channel\'s own user agent from the playlist still wins. Applies from the next channel.':
      'Vad spellistans lista, tablå och kanaler säger till leverantören att de är. Vissa leverantörer spelar bara, eller bara utan reklam, i appar de känner till. En kanals egen user agent från spellistan gäller fortfarande före. Gäller från nästa kanal.',
  'Logos only': 'Bara loggor',
  'The guide shows each channel\'s logo without its name, bigger, in a narrower column that leaves the programmes more room. A channel without a logo keeps its name.':
      'Tablån visar varje kanals logga utan namn, större, i en smalare kolumn som ger programmen mer plats. En kanal utan logga behåller sitt namn.',
  'Channel name width': 'Kanalnamnets bredd',
  'How wide the Timeline\'s channel column is. Wider fits long channel names; the programmes get less room.':
      'Hur bred Tidslinjens kanalkolumn är. Bredare rymmer långa kanalnamn, och programmen får mindre plats.',
  'Wide': 'Bred',
  'Wider': 'Bredare',
  'Up: read all the notes': 'Upp: läs alla anteckningar',
  'Release notes': 'Versionsanteckningar',
  'What changed in each version': 'Vad som ändrats i varje version',
  'Test build {version}': 'Testversion {version}',
  'Installed': 'Installerad',
  'No release notes found.': 'Inga versionsanteckningar hittades.',
  'A key in the WireGuard file is not valid.':
      'En nyckel i WireGuard-filen är inte giltig.',
  'A playlist through a WireGuard tunnel (VPN), on this device only':
      'En spellista genom en WireGuard-tunnel (VPN), bara på den här enheten',
  'Connected: the WireGuard server answers.':
      'Ansluten: WireGuard-servern svarar.',
  'Couldn\'t download the WireGuard file ({error}).':
      'Kunde inte ladda ner WireGuard-filen ({error}).',
  'Couldn\'t find the WireGuard server\'s address.':
      'Hittade inte WireGuard-serverns adress.',
  'Couldn\'t read this file.': 'Kunde inte läsa den här filen.',
  'No WireGuard tunnels on this device yet.':
      'Inga WireGuard-tunnlar på den här enheten än.',
  'No playlist uses it yet': 'Ingen spellista använder den än',
  'OK on a tunnel: test, rename or remove it. A playlist picks its tunnel in Settings > Playlist Manager.':
      'OK på en tunnel: testa, byt namn eller ta bort den. En spellista väljer sin tunnel i Inställningar > Spellistehanteraren.',
  'Pick a file': 'Välj en fil',
  'Play without WireGuard': 'Spela utan WireGuard',
  'Play without WireGuard?': 'Spela utan WireGuard?',
  'Keep the V-Musik server reachable': 'Håll V-Musik-servern nåbar',
  'This box turns its network off in standby, so phones and Apple TVs can\'t reach the V-Musik server then. To keep it on, choose Increased energy in the box\'s energy modes.':
      'Den här boxen stänger av nätverket i viloläge, så telefoner och Apple TV når inte V-Musik-servern då. För att hålla det på väljer du Ökad energi i boxens energilägen.',
  'A Fire TV can stop answering while it sleeps, so phones and Apple TVs may lose the V-Musik server until it wakes up.':
      'En Fire TV kan sluta svara när den sover, så telefoner och Apple TV kan tappa V-Musik-servern tills den vaknar.',
  'Open energy modes': 'Öppna energilägen',
  'Send a playlist\'s lists, guides and channels through a WireGuard tunnel: the .conf file from your VPN provider or your own WireGuard server. Nothing else on this device goes through it, and no VPN permission is asked. Kept on this device only: import it on each device.':
      'Skicka en spellistas listor, tablåer och kanaler genom en WireGuard-tunnel: .conf-filen från din VPN-leverantör eller din egen WireGuard-server. Inget annat på enheten går genom den, och ingen VPN-behörighet behövs. Sparas bara på den här enheten: importera den på varje enhet.',
  'Test the tunnel': 'Testa tunneln',
  'The WireGuard file has no Address.': 'WireGuard-filen saknar Address.',
  'The WireGuard file has no AllowedIPs.': 'WireGuard-filen saknar AllowedIPs.',
  'The WireGuard file has no [Peer] with an Endpoint.':
      'WireGuard-filen saknar [Peer] med en Endpoint.',
  'The WireGuard file\'s Endpoint should look like server:51820.':
      'WireGuard-filens Endpoint ska se ut som server:51820.',
  'The WireGuard server didn\'t answer: check the file and this device\'s internet.':
      'WireGuard-servern svarade inte: kontrollera filen och enhetens internet.',
  'The WireGuard tunnel didn\'t start: {reason}':
      'WireGuard-tunneln startade inte: {reason}',
  'The WireGuard tunnel stopped.': 'WireGuard-tunneln stoppades.',
  'The tunnel is up, but this playlist\'s server didn\'t answer through it.':
      'Tunneln är uppe, men spellistans server svarade inte genom den.',
  'This is not a WireGuard file: it has no [Interface] with a PrivateKey.':
      'Det här är ingen WireGuard-fil: den saknar [Interface] med en PrivateKey.',
  'This playlist\'s lists, guides and channels go through the tunnel, on this device only; its DNS is the tunnel\'s. Applies from the next channel.':
      'Den här spellistans listor, tablåer och kanaler går genom tunneln, bara på den här enheten, och dess DNS är tunnelns. Gäller från nästa kanal.',
  'Used by {names}': 'Används av {names}',
  'WireGuard': 'WireGuard',
  'WireGuard file or a link to it': 'WireGuard-fil eller en länk till den',
  'WireGuard isn\'t in this build of VesperTV.':
      'WireGuard finns inte i den här versionen av VesperTV.',
  'WireGuard tunnel': 'WireGuard-tunnel',
  'WireGuard tunnels…': 'WireGuard-tunnlar…',
  'Without it, this channel connects straight to the provider and your internet provider can see it. VesperTV asks again once the tunnel answers.':
      'Utan den ansluter den här kanalen direkt till leverantören och din internetleverantör kan se det. VesperTV frågar igen när tunneln svarar.',
  'Your tunnels': 'Dina tunnlar',
  '{name} imported. Pick it for a playlist in Playlist Manager.':
      '{name} importerad. Välj den för en spellista i Spellistehanteraren.',
  '{n} playlists use it: they go back to their usual connection.':
      '{n} spellistor använder den: de går tillbaka till sin vanliga anslutning.',
  'No tunnel': 'Ingen tunnel',
  'Scan this code with your phone camera on the same Wi-Fi, then paste or pick the WireGuard file there. It comes straight to this TV over your Wi-Fi, for you to check and import.':
      'Skanna den här koden med mobilkameran på samma wifi, och klistra in eller välj sedan WireGuard-filen där. Den skickas direkt till den här tv:n över ditt wifi, så att du kan kontrollera och importera den.',
  'Google didn\'t sign you in. Try again.':
      'Google loggade inte in dig. Försök igen.',
  'Signed in as {name}.': 'Inloggad som {name}.',
  'This device has no Wi-Fi address, so a phone can\'t reach it.':
      'Den här enheten har ingen wifi-adress, så en telefon når den inte.',
  'V-Musik settings': 'V-Musik-inställningar',
  'Merge the bars when scrolling': 'Slå ihop fälten vid skrollning',
  'Like Square: scrolled down, the player and the tabs become one bar. Its Home button brings the tabs back; the top of the page shows both again.':
      'Som Square: när du skrollar ner blir spelaren och flikarna ett enda fält. Dess Hem-knapp tar tillbaka flikarna, och överst på sidan visas båda igen.',
  'Scan this with an Android phone that has VesperTV, on the same Wi-Fi as this TV. Sign in to Google there: the sign-in comes straight here.':
      'Skanna den här med en Android-telefon som har VesperTV, på samma wifi som den här tv:n. Logga in på Google där: inloggningen kommer direkt hit.',
  'On an iPhone, use Sign in on this TV.':
      'På en iPhone använder du Logga in på den här tv:n.',
  'The sign-in stays on this device, for this profile only. It never goes into sync, backups, Transfer or Send log, and never to VesperTV.':
      'Inloggningen stannar på den här enheten, bara för den här profilen. Den hamnar aldrig i synk, säkerhetskopior, Överför eller Skicka logg, och aldrig hos VesperTV.',
  'Sign out': 'Logga ut',
  'Sign in on this TV': 'Logga in på den här tv:n',
  'Sign in with Google': 'Logga in med Google',
  'The TV didn\'t take it. Open Use your phone on the TV again and scan its new QR.':
      'Tv:n tog inte emot den. Öppna Använd din telefon på tv:n igen och skanna den nya QR-koden.',
  'Couldn\'t reach {tv}. Is this phone on the same Wi-Fi?':
      'Kunde inte nå {tv}. Är den här telefonen på samma wifi?',
  'Done: {name} is signed in on {tv}.': 'Klart: {name} är inloggad på {tv}.',
  'Your Google sign-in goes straight to the TV over your Wi-Fi. This phone keeps nothing.':
      'Din Google-inloggning går direkt till tv:n över ditt wifi. Den här telefonen sparar ingenting.',
  'This device can\'t show Google\'s sign-in page.':
      'Den här enheten kan inte visa Googles inloggningssida.',
  'Sending to {tv}…': 'Skickar till {tv}…',
  'Open VesperTV on this phone and sign in with Google there. The sign-in goes straight to the TV over your Wi-Fi.':
      'Öppna VesperTV på den här telefonen och logga in med Google där. Inloggningen går direkt till tv:n över ditt wifi.',
  'Open VesperTV': 'Öppna VesperTV',
  'VesperTV isn\'t on this phone. Install it, or use Sign in on this TV.':
      'VesperTV finns inte på den här telefonen. Installera det, eller använd Logga in på den här tv:n.',
  'No channel plays at start: music and live TV never play together.':
      'Ingen kanal spelas vid start: musik och live-tv spelas aldrig samtidigt.',
  'Open VesperTV on V-Musik': 'Öppna VesperTV på V-Musik',
  'This device only (never synced). No channel plays at start.':
      'Bara den här enheten (synkas aldrig). Ingen kanal spelas vid start.',
  'One playlist or album': 'En spellista eller ett album',
  'A public playlist\'s or album\'s link.':
      'Länken till en offentlig spellista eller ett offentligt album.',
  'This device can\'t open a file picker.':
      'Den här enheten kan inte öppna en filväljare.',
  '2. Bring the file here': '2. Hämta filen hit',
  'Send it from my phone': 'Skicka från min telefon',
  'Choose the file': 'Välj filen',
  'In the file:': 'I filen:',
  'Liked Songs ({n})': 'Gillade låtar ({n})',
  'Playlists ({n})': 'Spellistor ({n})',
  'Saved albums ({n})': 'Sparade album ({n})',
  'Artists you follow ({n})': 'Artister du följer ({n})',
  'Finding your albums and artists: {n} of {total}':
      'Hittar dina album och artister: {n} av {total}',
  'Saving to your library…': 'Sparar i ditt bibliotek…',
  'You can leave this page: it carries on while VesperTV is open.':
      'Du kan lämna sidan: det fortsätter medan VesperTV är öppet.',
  'Stop (nothing is added)': 'Stoppa (inget läggs till)',
  'Added: {liked} liked songs, {playlists} playlists, {saved} albums and artists.':
      'Tillagt: {liked} gillade låtar, {playlists} spellistor, {saved} album och artister.',
  'Import another file': 'Importera en annan fil',
  '…and {n} more.': '…och {n} till.',
  '3. Open Library': '3. Öppna Bibliotek',
  'Sending…': 'Skickar…',
  'Sent. Carry on on the TV.': 'Skickat. Fortsätt på tv:n.',
  'It didn\'t arrive. Is this phone on the same Wi-Fi?':
      'Det kom inte fram. Är den här telefonen på samma wifi?',
  'Adds a tab with your favourite movies and shows.':
      'Lägger till en flik med dina favoritfilmer och favoritserier.',
  'Favourites tab': 'Favoritfliken',
  'Last 3 days': 'Senaste 3 dagarna',
  'Last 7 days': 'Senaste 7 dagarna',
  'Last 30 days': 'Senaste 30 dagarna',
  'This season': 'Den här säsongen',
  'Team': 'Lag',
  'All teams': 'Alla lag',
  'No finished games on these days.': 'Inga avslutade matcher de här dagarna.',
  '1 video': '1 video',
  '{n} videos': '{n} videor',
  'No videos yet': 'Inga videor än',
  'OK: the videos': 'OK: videorna',
  'OK: the videos · Hold OK: the game menu':
      'OK: videorna · Håll in OK: matchmenyn',
  'An AI app wants to make the V-Musik playlist "{name}" with {count} songs.':
      'En AI-app vill skapa V-Musik-spellistan "{name}" med {count} låtar.',
  'An AI app wants to add {count} songs to the V-Musik playlist "{name}".':
      'En AI-app vill lägga till {count} låtar i V-Musik-spellistan "{name}".',
  'An AI app wants to save {count} albums and artists to your V-Musik library.':
      'En AI-app vill spara {count} album och artister i ditt V-Musik-bibliotek.',
  'An AI app wants to remove {count} albums and artists from your V-Musik library.':
      'En AI-app vill ta bort {count} album och artister från ditt V-Musik-bibliotek.',
  'Optional: your own Quick picks, playlists and library':
      'Valfritt: dina egna Snabbval, spellistor och bibliotek',
  'Sound, equalizer and what plays next':
      'Ljud, equalizer och vad som spelas härnäst',
  'Glass, the bars and Now playing': 'Glas, fälten och Spelas nu',
  'What V-Musik keeps, and cleaning up': 'Vad V-Musik sparar, och rensning',
  'App': 'App',
  'Startup and language': 'Start och språk',
  'Equalizer, output and quality': 'Equalizer, utgång och kvalitet',
  'Listening': 'Lyssning',
  'What plays when a list ends': 'Vad som spelas när en lista tar slut',
  'What VesperTV opens on': 'Vad VesperTV öppnar på',
  'V-Musik speaks VesperTV\'s language ({language}). Change it in VesperTV\'s Settings.':
      'V-Musik använder VesperTV:s språk ({language}). Ändra det i VesperTV:s Inställningar.',
  'Glass': 'Glas',
  'The mini player and the tab bar': 'Minispelaren och flikfältet',
  'Frost': 'Frost',
  'See-through: the page shows through, blurred. Off: solid glass, lighter on the phone.':
      'Genomskinligt: sidan syns igenom, suddig. Av: solitt glas, lättare på telefonen.',
  'Frost amount': 'Frostmängd',
  'Tint': 'Nyans',
  'Light along the edge': 'Ljus längs kanten',
  'A bright rim and a sheen on the glass.':
      'En ljus kant och ett skimmer på glaset.',
  'Back to the first look': 'Tillbaka till första utseendet',
  'Bars': 'Fält',
  'The mini player and the tabs while scrolling':
      'Minispelaren och flikarna vid skrollning',
  'The background behind the song': 'Bakgrunden bakom låten',
  'Background': 'Bakgrund',
  'The cover\'s colours': 'Omslagets färger',
  'Lighter': 'Ljusare',
  'Black': 'Svart',
  'Covers cleared. They download again when they show.':
      'Omslagen rensades. De laddas ner igen när de visas.',
  'Clear listening history?': 'Rensa lyssningshistoriken?',
  'Quick picks start over from what you play next. Your liked songs and playlists stay.':
      'Snabbval börjar om utifrån det du spelar härnäst. Dina gillade låtar och spellistor finns kvar.',
  'Listening history cleared.': 'Lyssningshistoriken rensades.',
  'Covers': 'Omslag',
  'Library: {liked} liked songs, {playlists} playlists':
      'Bibliotek: {liked} gillade låtar, {playlists} spellistor',
  'Listening history: {n} plays': 'Lyssningshistorik: {n} uppspelningar',
  'Queue': 'Kö',
  'Cleaning up': 'Rensning',
  'Covers and listening history': 'Omslag och lyssningshistorik',
  'Clear covers': 'Rensa omslag',
  'They download again when they show.': 'De laddas ner igen när de visas.',
  'Clear listening history': 'Rensa lyssningshistorik',
  'Quick picks start over. Your library stays.':
      'Snabbval börjar om. Ditt bibliotek finns kvar.',
  'One per line: English': 'En per rad: svenska',
  'Equalizer': 'Equalizer',
  'Turned off': 'Avstängd',
  'Custom': 'Egen',
  'Preamp': 'Förförstärkning',
  'Reset to flat': 'Återställ till platt',
  'Save as preset': 'Spara som förinställning',
  'Saved as {name}': 'Sparad som {name}',
  'Delete preset': 'Ta bort förinställning',
  'Delete the preset {name}?': 'Ta bort förinställningen {name}?',
  'Touch and drag the bands': 'Tryck och dra i banden',
  'Left / Right picks a band, Up / Down moves it':
      'Vänster / Höger väljer ett band, Upp / Ned flyttar det',
  'Flat': 'Platt',
  'Bass boost': 'Basförstärkning',
  'Bass reducer': 'Basdämpning',
  'Treble boost': 'Diskantförstärkning',
  'Treble reducer': 'Diskantdämpning',
  'Vocal': 'Sång',
  'Spoken word': 'Talat ord',
  'Loudness': 'Loudness',
  'Rock': 'Rock',
  'Pop': 'Pop',
  'Hip-hop': 'Hiphop',
  'Electronic': 'Elektronisk',
  'Classical': 'Klassisk',
  'Jazz': 'Jazz',
  'Acoustic': 'Akustisk',
  'Output': 'Utgång',
  'The system\'s choice': 'Systemets val',
  'Not connected': 'Inte ansluten',
  'Not connected: the system\'s choice plays until it\'s back':
      'Inte ansluten: systemets val spelar tills den är tillbaka',
  'Phone speaker': 'Telefonhögtalare',
  'Built-in speaker': 'Inbyggd högtalare',
  'Wired headphones': 'Hörlurar med sladd',
  'Bluetooth': 'Bluetooth',
  'Hearing aid': 'Hörapparat',
  'USB audio': 'USB-ljud',
  'HDMI': 'HDMI',
  'HDMI ARC (soundbar or receiver)': 'HDMI ARC (soundbar eller receiver)',
  'Optical / digital out': 'Optisk / digital utgång',
  'Line out': 'Linjeutgång',
  'Dock': 'Docka',
  'High': 'Hög',
  'Data saver': 'Dataspar',
  'AAC, about 130 kbit/s': 'AAC, cirka 130 kbit/s',
  'HE-AAC, about 50 kbit/s: less than half the data':
      'HE-AAC, cirka 50 kbit/s: mindre än hälften så mycket data',
  'Sound quality': 'Ljudkvalitet',
  'Watch the video': 'Titta på videon',
  'Couldn\'t play the video.': 'Kunde inte spela videon.',
  'V-Musik server is on': 'V-Musik-servern är på',
  'Phones and Apple TVs can play V-Musik from this device.':
      'Telefoner och Apple TV kan spela V-Musik från den här enheten.',
  'V-Musik server': 'V-Musik-server',
  'Devices signed in with the old password have to sign in again.':
      'Enheter som är inloggade med det gamla lösenordet måste logga in igen.',
  'Share V-Musik': 'Dela V-Musik',
  'On': 'På',
  'Use this device as a V-Musik server':
      'Använd den här enheten som V-Musik-server',
  'VesperTV on an iPhone, iPad or Apple TV plays V-Musik from this device.':
      'VesperTV på en iPhone, iPad eller Apple TV spelar V-Musik från den här enheten.',
  'Keep this device on and VesperTV open: Back keeps the server running, Exit VesperTV stops it.':
      'Låt enheten vara på och VesperTV öppet: Bakåt håller servern igång, Avsluta VesperTV stoppar den.',
  'Your login': 'Din inloggning',
  'For the profile in use. Each profile has its own.':
      'För profilen som används. Varje profil har sin egen.',
  'Away from home (Tailscale)': 'Borta från hemmet (Tailscale)',
  'User': 'Användare',
  'Signed in': 'Inloggad',
  'A device': 'En enhet',
  'New password': 'Nytt lösenord',
  'How to': 'Så gör du',
  'On the iPhone, iPad or Apple TV': 'På iPhone, iPad eller Apple TV',
  'On the iPhone, iPad or Apple TV: VesperTV > Settings > Media Hub sources > Media servers > Jellyfin, Emby or Plex. Type the address, your profile name and this password. The V-Musik tab then appears.':
      'På iPhone, iPad eller Apple TV: VesperTV > Inställningar > Media Hub-källor > Mediaservrar > Jellyfin, Emby eller Plex. Skriv adressen, ditt profilnamn och det här lösenordet. Då visas fliken V-Musik.',
  'Away from home (the car, the gym): install Tailscale on this device and on the iPhone, sign in to the same account, then use the Tailscale address.':
      'Borta från hemmet (i bilen, på gymmet): installera Tailscale på den här enheten och på iPhone, logga in på samma konto och använd sedan Tailscale-adressen.',
  'The server couldn\'t start: port {port} is in use.':
      'Servern kunde inte starta: port {port} används redan.',
  'Play this V-Musik on an iPhone, iPad or Apple TV':
      'Spela den här V-Musik på en iPhone, iPad eller Apple TV',
  'The V-Musik server signed this device out. Add it again in Media Hub with its new password.':
      'V-Musik-servern loggade ut den här enheten. Lägg till den igen i Media Hub med det nya lösenordet.',
  'The V-Musik server didn\'t answer. Check that it\'s on and reachable, then try again.':
      'V-Musik-servern svarade inte. Kontrollera att den är på och nåbar och försök sedan igen.',
  'Turns loud songs down to the same level.':
      'Sänker höga låtar till samma nivå.',
  'From your V-Musik server.': 'Från din V-Musik-server.',
  'V-Musik downloads no songs: they play from your V-Musik server.':
      'V-Musik laddar inte ner några låtar: de spelas från din V-Musik-server.',
  'Playlists from your account': 'Spellistor från ditt konto',
  'Albums from your account': 'Album från ditt konto',
  'The V-Musik server didn\'t answer. Try again.':
      'V-Musik-servern svarade inte. Försök igen.',
  'This is a V-Musik server: V-Musik is already in this device\'s tabs.':
      'Det här är en V-Musik-server: V-Musik finns redan bland den här enhetens flikar.',
  'Removes the V-Musik tab (music from your V-Musik server).':
      'Tar bort fliken V-Musik (musik från din V-Musik-server).',
  'Sound, look and storage': 'Ljud, utseende och lagring',
  'Search from the TV home screen': 'Sök från tv:ns startskärm',
  'The TV\'s own search finds your channels, movies and shows and opens them in VesperTV. Hidden channels and groups, groups locked with the PIN and adult groups never show there. Android TV home screens only: Google TV and Fire TV search only their partners\' apps.':
      'Tv:ns egen sökning hittar dina kanaler, filmer och serier och öppnar dem i VesperTV. Dolda kanaler och grupper, grupper som är låsta med koden och vuxengrupper visas aldrig där. Bara för Android TV-startskärmar: Google TV och Fire TV söker bara i sina partners appar.',
  'Dispatcharr records it, even with this box off.':
      'Dispatcharr spelar in det, även när den här boxen är avstängd.',
  'Record every episode on the server': 'Spela in varje avsnitt på servern',
  'New episodes only': 'Bara nya avsnitt',
  'Only the ones the guide marks as new': 'Bara de som tablån markerar som nya',
  'The server records every episode of {title}.':
      'Servern spelar in varje avsnitt av {title}.',
  'The server records the new episodes of {title}.':
      'Servern spelar in de nya avsnitten av {title}.',
  'Dispatcharr has no guide for this channel, so it can\'t find the episodes.':
      'Dispatcharr har ingen tablå för den här kanalen, så den hittar inte avsnitten.',
  'On the Dispatcharr server': 'På Dispatcharr-servern',
  'Nothing on the Dispatcharr server yet. Hold OK on a live channel and pick Record on the server.':
      'Inget på Dispatcharr-servern än. Håll in OK på en live-kanal och välj Spela in på servern.',
  'A recording on the Dispatcharr server is ready.':
      'En inspelning på Dispatcharr-servern är klar.',
  'A recording on the Dispatcharr server stopped early. What it recorded is in Recordings.':
      'En inspelning på Dispatcharr-servern stoppades i förtid. Det som spelades in finns i Inspelningar.',
  'A recording on the Dispatcharr server failed.':
      'En inspelning på Dispatcharr-servern misslyckades.',
  'For 1 month': 'I 1 månad',
  'For 3 months': 'I 3 månader',
  'For 6 months': 'I 6 månader',
  'Until {date}': 'Till {date}',
  'The server records {title} every {day} at {time} until {date}.':
      'Servern spelar in {title} varje {day} klockan {time} till {date}.',
  'The server\'s clock doesn\'t match this device\'s, so a weekly recording would start at the wrong time.':
      'Serverns klocka stämmer inte med den här enhetens, så en veckoinspelning skulle starta vid fel tid.',
  'Recording on the Dispatcharr server needs DVR Access: Manage. Ask your Dispatcharr admin.':
      'Inspelning på Dispatcharr-servern kräver DVR Access: Manage. Fråga din Dispatcharr-administratör.',
  'Updating TV guide…': 'Uppdaterar tablån…',
  'Updating TV guide… {n} of {total}': 'Uppdaterar tablån… {n} av {total}',
  'Loading guide…': 'Laddar tablån…',
  'Each update downloads and reads the whole guide again, so every hour uses more of the box. On a slow box, pick 3 hours or more. While VesperTV is closed, the guide updates every 3 hours at most.':
      'Varje uppdatering laddar ner och läser hela tablån igen, så varje timme belastar boxen mer. På en långsam box väljer du 3 timmar eller mer. När VesperTV är stängt uppdateras tablån högst var tredje timme.',
  'Play on TV': 'Spela på tv',
  'Looking for TVs…': 'Letar efter tv-apparater…',
  'No TV found. Open VesperTV on your TV, on the same Wi-Fi or linked with Sync.':
      'Ingen tv hittades. Öppna VesperTV på din tv, på samma wifi eller länkad med Synk.',
  'Same Wi-Fi': 'Samma wifi',
  'Through Sync': 'Via Synk',
  'Not open now': 'Inte öppen nu',
  'Playing on {tv}': 'Spelar på {tv}',
  'VesperTV isn\'t open on {tv}': 'VesperTV är inte öppet på {tv}',
  '{tv} doesn\'t have this': '{tv} har inte det här',
  '{tv} asks for the PIN': '{tv} ber om koden',
  '{tv} said no': '{tv} sa nej',
  'Press OK on {tv} to allow this phone':
      'Tryck OK på {tv} för att tillåta den här telefonen',
  'Couldn\'t reach {tv}': 'Kunde inte nå {tv}',
  'Couldn\'t play on {tv}': 'Kunde inte spela på {tv}',
  'Allow {phone} to play on this TV?':
      'Tillåt {phone} att spela på den här tv:n?',
  'Allow': 'Tillåt',
  'Don\'t allow': 'Tillåt inte',
  'From {phone}: {title}': 'Från {phone}: {title}',
  '{phone} sent {title}: not on this TV':
      '{phone} skickade {title}: finns inte på den här tv:n',
  'Phones can send what to play here':
      'Telefoner kan skicka vad som ska spelas här',
  'A phone with VesperTV on the same Wi-Fi asks once: OK on this screen allows it. Your devices linked with Sync work from anywhere. Only while VesperTV is open.':
      'En telefon med VesperTV på samma wifi frågar en gång: OK på den här skärmen tillåter det. Dina enheter som är länkade med Synk fungerar var som helst. Bara medan VesperTV är öppet.',
  'Forget allowed phones': 'Glöm tillåtna telefoner',
  'Each phone asks again next time': 'Varje telefon frågar igen nästa gång',
  '9 screens': '9 rutor',
  '9 screens means 9 video decoders and 9 connections to your providers at once: your playlists must allow that many (see Max connections in Playlist Manager).\n\nChannels in 720p or 1080p work best. A weaker box may not keep up: screens can stutter, and some take a moment to reconnect.':
      '9 rutor betyder 9 videoavkodare och 9 anslutningar till dina leverantörer samtidigt: dina spellistor måste tillåta så många (se Max antal anslutningar i Spellistehanteraren).\n\nKanaler i 720p eller 1080p fungerar bäst. En svagare box kanske inte hänger med: rutor kan hacka och vissa behöver en stund för att ansluta igen.',
  'No video decoder left for this screen. Close a screen, or pick a 720p channel.':
      'Ingen videoavkodare kvar för den här rutan. Stäng en ruta eller välj en 720p-kanal.',
  'This screen couldn\'t play. Press OK for Reload or Change channel.':
      'Den här rutan kunde inte spela. Tryck OK för Ladda om eller Byt kanal.',
  'Only 4 screens fit this layout: the others were closed.':
      'Bara 4 rutor ryms i den här layouten: de andra stängdes.',
  'Second address': 'Andra adress',
  'Used when the first address doesn\'t answer, like the box\'s Tailscale address away from home. The box adds it by itself when it can.':
      'Används när den första adressen inte svarar, som boxens Tailscale-adress när du är borta. Boxen lägger till den själv när den kan.',
  'That isn\'t a server address.': 'Det är ingen serveradress.',
  '{tv} can\'t play music': '{tv} kan inte spela musik',
  'Can\'t play music': 'Kan inte spela musik',
  'Update VesperTV on this TV': 'Uppdatera VesperTV på den här tv:n',
  'Pick a profile on the TV first, then try again.':
      'Välj en profil på tv:n först och försök sedan igen.',
  '{phone} wants to play something. Pick a profile first.':
      '{phone} vill spela något. Välj en profil först.',
  'Programme pictures from TMDB': 'Programbilder från TMDB',
  'The preview box shows the programme\'s picture instead of the channel logo when nothing plays, and so do recordings on the Dispatcharr server. Found with your TMDB key, by the programme\'s exact title.':
      'Förhandsvisningen visar programmets bild i stället för kanallogotypen när inget spelas, och det gör inspelningar på Dispatcharr-servern också. Hittas med din TMDB-nyckel, via programmets exakta titel.',
  'One row': 'En rad',
  'Playlists and Media Hub apart': 'Spellistor och Media Hub var för sig',
  'Your playlists\' movies and shows and the Media Hub\'s together in one row, or in two rows you can move or hide on their own. Just for this profile.':
      'Filmer och serier från dina spellistor och från Media Hub tillsammans på en rad, eller på två rader som du kan flytta eller dölja var för sig. Bara för den här profilen.',
  'Best match': 'Bästa träff',
  'Newest first': 'Nyast först',
  'Oldest first': 'Äldst först',
  'Music only': 'Bara musik',
  'VesperTV opens on V-Musik alone: no live TV, movies, shows or guide updates. Profiles, sync and the V-Musik server keep working.':
      'VesperTV öppnas bara på V-Musik: ingen live-tv, inga filmer, serier eller tablåuppdateringar. Profiler, synk och V-Musik-servern fungerar som vanligt.',
  'Turn on Music only?': 'Slå på Bara musik?',
  'Turn off Music only?': 'Stäng av Bara musik?',
  'VesperTV restarts to apply it. Music playing now stops.':
      'VesperTV startar om för att tillämpa det. Musik som spelas nu stoppas.',
  'VesperTV settings': 'VesperTV-inställningar',
  'Profiles, sync, backups and updates':
      'Profiler, synk, säkerhetskopior och uppdateringar',
  'V-Musik server: playing': 'V-Musik-server: spelar',
  'V-Musik server: on': 'V-Musik-server: på',
  'Quit': 'Avsluta',
  'On this PC': 'På den här datorn',
  'Keep running when VesperTV is closed':
      'Fortsätt köra när VesperTV är stängt',
  'Closing VesperTV leaves it in the notification area (beside the clock), so iPhones and Apple TVs can still play. Quit it from that icon.':
      'När du stänger VesperTV ligger det kvar i aviseringsfältet (bredvid klockan), så iPhone och Apple TV kan fortfarande spela. Avsluta det från den ikonen.',
  'Start with Windows': 'Starta med Windows',
  'VesperTV starts in the notification area when you sign in to Windows, without a window.':
      'VesperTV startar i aviseringsfältet när du loggar in i Windows, utan fönster.',
  'While an iPhone or Apple TV plays, this PC doesn\'t go to sleep.':
      'Medan en iPhone eller Apple TV spelar går den här datorn inte i vila.',
  'If Windows asks, allow VesperTV on private networks.':
      'Om Windows frågar, tillåt VesperTV på privata nätverk.',
  'Windows didn\'t allow it. Try again.':
      'Windows tillät det inte. Försök igen.',
  'Help someone': 'Hjälp någon',
  'See their VesperTV and press its buttons for them':
      'Se deras VesperTV och tryck på knapparna åt dem',
  'They open Settings > Help > Remote assistance and read you the code. Then you see their VesperTV and press its buttons with your remote, phone or computer.':
      'De öppnar Inställningar > Hjälp > Fjärrhjälp och läser upp koden för dig. Sedan ser du deras VesperTV och trycker på knapparna med din fjärrkontroll, telefon eller dator.',
  'Enter the code shown on their screen':
      'Skriv koden som visas på deras skärm',
  'They open Settings > Help > Remote assistance on their box and read you the code.':
      'De öppnar Inställningar > Hjälp > Fjärrhjälp på sin box och läser upp koden för dig.',
  'Read this number to them:': 'Läs upp det här numret för dem:',
  'Waiting for them to press OK…': 'Väntar på att de ska trycka OK…',
  'That code isn\'t open. Check it with them, or ask them for a new one.':
      'Den koden är inte öppen. Kontrollera den med dem, eller be om en ny.',
  'They said no.': 'De sa nej.',
  'They ended remote assistance.': 'De avslutade fjärrhjälpen.',
  'Too many tries from this network. Try again later.':
      'För många försök från det här nätverket. Försök igen senare.',
  'Remote assistance is busy right now. Try again in a minute.':
      'Fjärrhjälpen är upptagen just nu. Försök igen om en minut.',
  'Remote assistance timed out.': 'Fjärrhjälpen gick ut.',
  'You left.': 'Du lämnade.',
  'The connection was lost.': 'Anslutningen bröts.',
  'Waiting for their screen…': 'Väntar på deras skärm…',
  'Your remote presses their buttons · Hold Back for options':
      'Din fjärr trycker på deras knappar · Håll in Bakåt för alternativ',
  'Helping {name}': 'Hjälper {name}',
  'Playing: {name}': 'Spelar: {name}',
  'Back to helping': 'Tillbaka till hjälpen',
  'Type text': 'Skriv text',
  'Send their log': 'Skicka deras logg',
  'Reload their channel': 'Ladda om deras kanal',
  'Their log was sent: {code}': 'Deras logg skickades: {code}',
  'Their log couldn\'t be sent.': 'Deras logg kunde inte skickas.',
  'Their channel is reloading.': 'Deras kanal laddas om.',
  'Their channel couldn\'t be reloaded.': 'Deras kanal kunde inte laddas om.',
  'Sending their log…': 'Skickar deras logg…',
  'Reloading their channel…': 'Laddar om deras kanal…',
  'It goes into the field they have selected.':
      'Det hamnar i fältet de har markerat.',
  'Left': 'Vänster',
  'Right': 'Höger',
  'Send': 'Skicka',
  'The helper left.': 'Hjälparen lämnade.',
  'You said no. Nobody was connected.': 'Du sa nej. Ingen var ansluten.',
  'Nobody used the code in time.': 'Ingen använde koden i tid.',
  'Too many codes asked from here. Try again later.':
      'För många koder har begärts härifrån. Försök igen senare.',
  'Remote assistance is busy. Try again in a minute.':
      'Fjärrhjälpen är upptagen. Försök igen om en minut.',
  'The connection was lost. Check the internet connection.':
      'Anslutningen bröts. Kontrollera internetanslutningen.',
  'Remote assistance stopped when VesperTV was closed.':
      'Fjärrhjälpen stoppades när VesperTV stängdes.',
  'Remote assistance stopped.': 'Fjärrhjälpen stoppades.',
  'Getting a code...': 'Hämtar en kod...',
  'Give this code to the person helping you. They open VesperTV > Settings > Help > Remote assistance > Help someone, or pair.vespertv.app/help on a phone or computer.':
      'Ge den här koden till personen som hjälper dig. De öppnar VesperTV > Inställningar > Hjälp > Fjärrhjälp > Hjälp någon, eller pair.vespertv.app/help på en telefon eller dator.',
  'Waiting for them to type it...': 'Väntar på att de ska skriva den...',
  'Someone': 'Någon',
  'Let {name} help you?': 'Låta {name} hjälpa dig?',
  'They will see VesperTV\'s screen and press its buttons until you stop it. Only say yes if they read you this number:':
      'De ser VesperTV:s skärm och trycker på knapparna tills du stoppar det. Säg bara ja om de läste upp det här numret för dig:',
  'Yes, let them help': 'Ja, låt dem hjälpa till',
  '{name} is helping you': '{name} hjälper dig',
  'They see VesperTV\'s screen and can press its buttons. You can keep using the remote too. To stop: press Stop here, or hold Back for 3 seconds anywhere.':
      'De ser VesperTV:s skärm och kan trycka på knapparna. Du kan fortsätta använda fjärren också. För att stoppa: tryck Stoppa här, eller håll in Bakåt i 3 sekunder var som helst.',
  'Get a new code': 'Få en ny kod',
  'Remote assistance': 'Fjärrhjälp',
  'Let someone you trust help from their phone or TV':
      'Låt någon du litar på hjälpa till från sin telefon eller tv',
  'Get help shows a code. The person helping types it in VesperTV (Settings > Help > Remote assistance > Help someone) or at pair.vespertv.app/help, then sees this screen and presses its buttons. You say yes first, and you can stop it any time. Help someone is the other way round: you see their VesperTV and press its buttons.':
      'Få hjälp visar en kod. Den som hjälper skriver den i VesperTV (Inställningar > Hjälp > Fjärrhjälp > Hjälp någon) eller på pair.vespertv.app/help, och ser sedan den här skärmen och trycker på knapparna. Du säger ja först, och du kan stoppa det när som helst. Hjälp någon är tvärtom: du ser deras VesperTV och trycker på knapparna.',
  '{name} is helping you · Hold Back to stop':
      '{name} hjälper dig · Håll in Bakåt för att stoppa',
  '{name} is helping you · Stop it in Settings > Help':
      '{name} hjälper dig · Stoppa det i Inställningar > Hjälp',
  'OLED black': 'OLED-svart',
  'A pure black background, no boxes behind the rows: just the icon and text, until the remote is on a row. Just for this profile.':
      'En helsvart bakgrund, inga rutor bakom raderna: bara ikonen och texten, tills fjärren är på en rad. Bara för den här profilen.',
  'Open on my favourite league': 'Öppna på min favoritliga',
  'Off: Sports Trak opens on All leagues. Your favourite league keeps its star.':
      'Av: Sports Trak öppnas på Alla ligor. Din favoritliga behåller sin stjärna.',
  'Details': 'Detaljer',
  'An AI app wants to mark {title} as watched.':
      'En AI-app vill markera {title} som sedd.',
  'An AI app wants to mark {title} as unwatched.':
      'En AI-app vill markera {title} som osedd.',
  'Overview': 'Översikt',
  'Updates': 'Uppdateringar',
  'Connection': 'Anslutning',
  'Login': 'Inloggning',
  'This list has no movies or TV shows. They come with an Xtream Codes login (server, username and password).':
      'Den här listan har inga filmer eller serier. De följer med en Xtream Codes-inloggning (server, användarnamn och lösenord).',
  'The link did not give a playlist: a web page or an empty list came back. Try again later.':
      'Länken gav ingen spellista: en webbsida eller en tom lista kom tillbaka. Försök igen senare.',
  'Last update refused ({date}): the link gave {n} entries, the saved list has {m}. Update Content applies the new list anyway.':
      'Senaste uppdateringen nekades ({date}): länken gav {n} poster, den sparade listan har {m}. Uppdatera innehåll tillämpar den nya listan ändå.',
  'Last update refused ({date}): the link did not give a playlist (a web page or an empty list). The saved list stays.':
      'Senaste uppdateringen nekades ({date}): länken gav ingen spellista (en webbsida eller en tom lista). Den sparade listan finns kvar.',
  'By league': 'Efter liga',
  'Album art': 'Albumomslag',
  'On-screen keyboard': 'Skärmtangentbord',
  'The keyboard that comes up when you press OK on a text field. VesperTV\'s keyboard: for a TV whose own keyboard doesn\'t move with the remote. This device only.':
      'Tangentbordet som visas när du trycker OK i ett textfält. VesperTV:s tangentbord: för en tv vars eget tangentbord inte följer fjärren. Bara den här enheten.',
  'The keyboard that comes up when you click a text field. Apple\'s full-screen keyboard is the default. VesperTV\'s keyboard types with the remote over the page, without dictation (Siri) or typing from your iPhone\'s keyboard notification. This device only.':
      'Tangentbordet som visas när du klickar på ett textfält. Apples helskärmstangentbord är standard. VesperTV:s tangentbord skriver med fjärren över sidan, utan diktering (Siri) eller skrivande från aviseringen på din iPhones tangentbord. Bara den här enheten.',
  'TV keyboard': 'Tv-tangentbord',
  'VesperTV\'s keyboard': 'VesperTV:s tangentbord',
  'Letters, numbers and symbols; no voice typing':
      'Bokstäver, siffror och symboler, ingen röstskrivning',
  'The TV\'s keyboard isn\'t taking the remote.':
      'Tv:ns tangentbord tar inte emot fjärren.',
  'VesperTV\'s keyboard types with the remote: letters, numbers and symbols. You can change it in Settings > Advanced > Device fixes.':
      'VesperTV:s tangentbord skriver med fjärren: bokstäver, siffror och symboler. Du kan ändra det i Inställningar > Avancerat > Enhetslösningar.',
  'Use VesperTV\'s keyboard': 'Använd VesperTV:s tangentbord',
  'Keep the TV keyboard': 'Behåll tv-tangentbordet',
  'OK types · hold OK: capital · Back closes':
      'OK skriver · håll in OK: versal · Bakåt stänger',
  'Go': 'Kör',
  'Get help, or help someone from your phone or TV':
      'Få hjälp, eller hjälp någon från din telefon eller tv',
  'Get help': 'Få hjälp',
  'Shows a code for someone you trust to type in':
      'Visar en kod som någon du litar på kan skriva in',
  'Keep playing on Home and Sports Trak':
      'Fortsätt spela på Hem och Sports Trak',
  'A live channel playing in the guide goes on playing when you open Home (in its mini player) or {tab}. Off: it stops when you leave the guide and plays again when you come back to it. Just for this profile.':
      'En live-kanal som spelas i tablån fortsätter spela när du öppnar Hem (i dess minispelare) eller {tab}. Av: den stoppas när du lämnar tablån och spelas igen när du kommer tillbaka. Bara för den här profilen.',
  'Keep playing after leaving V-Musik':
      'Fortsätt spela efter att du lämnat V-Musik',
  'Off: the music pauses when you go back from V-Musik.':
      'Av: musiken pausas när du går tillbaka från V-Musik.',
  'History in Movies and TV Shows': 'Historik i Filmer och Serier',
  'A History group in Movies and TV Shows: the titles you watched, newest first. Each profile has its own.':
      'En Historik-grupp i Filmer och Serier: titlarna du har tittat på, nyast först. Varje profil har sin egen.',
  'Hide History in Movies and TV Shows': 'Dölj Historik i Filmer och Serier',
  'Remove from watch history': 'Ta bort från tittarhistoriken',
  'Removes this tab\'s titles from History and Continue Watching. Where you stopped in each is kept.':
      'Tar bort den här flikens titlar från Historik och Fortsätt titta. Var du slutade i varje titel sparas.',
  'Reminder position': 'Påminnelsens plats',
  'Bottom middle': 'Nederst i mitten',
  'Where the resume reminder sits on the screen.':
      'Var påminnelsen om att fortsätta visas på skärmen.',
  'If asked, allow VesperTV to find devices on your network.':
      'Om du får frågan, tillåt VesperTV att hitta enheter i ditt nätverk.',
  'Yes, walk me through it': 'Ja, visa mig hur',
  'No, I know my way': 'Nej, jag klarar mig',
  'First time on VesperTV?': 'Första gången i VesperTV?',
  'A short walkthrough helps you add your playlist, tidy it up and set up the app the way you like. Every part can be skipped.':
      'En kort genomgång hjälper dig att lägga till din spellista, ordna den och ställa in appen som du vill. Varje del kan hoppas över.',
  'Back: return to the setup walkthrough':
      'Bakåt: tillbaka till installationsguiden',
  'Welcome': 'Välkommen',
  'Groups': 'Grupper',
  'TV guide': 'Tablå',
  'Devices': 'Enheter',
  'All set': 'Allt klart',
  'Leave the walkthrough?': 'Lämna genomgången?',
  'You can run it again any time: Settings > Help > Setup walkthrough.':
      'Du kan köra den igen när som helst: Inställningar > Hjälp > Installationsguide.',
  'Everything you set here is in Settings, to change any time.':
      'Allt du ställer in här finns i Inställningar, så du kan ändra det när som helst.',
  'Every hold menu and remote shortcut: Settings > Help > Remote tips (a code to open on your phone).':
      'Alla håll-in-menyer och fjärrgenvägar: Inställningar > Hjälp > Fjärrtips (en kod att öppna på telefonen).',
  'Ask Vesper: say or type what you want, like "play the hockey game" or "make the text bigger". Vesper AI is with the tabs.':
      'Fråga Vesper: säg eller skriv vad du vill, som "spela hockeymatchen" eller "gör texten större". Vesper AI finns bland flikarna.',
  'Run this again: Settings > Help > Setup walkthrough.':
      'Kör den här igen: Inställningar > Hjälp > Installationsguide.',
  'You\'re all set': 'Nu är allt klart',
  'Enjoy VesperTV.': 'Njut av VesperTV.',
  'Tidy up your groups': 'Ordna dina grupper',
  'Most providers send hundreds of groups: countries, languages, sports, adult. Group Management hides the ones you never watch, so the guide is shorter, easier to browse and faster on small boxes. Nothing is deleted: you can show them again any time.\n\nA small playlist with a few groups? You can skip this.':
      'De flesta leverantörer skickar hundratals grupper: länder, språk, sport, vuxet. Grupphantering döljer de du aldrig tittar på, så tablån blir kortare, lättare att bläddra i och snabbare på små boxar. Inget tas bort: du kan visa dem igen när som helst.\n\nEn liten spellista med några få grupper? Då kan du hoppa över det här.',
  'Open Group Management': 'Öppna Grupphantering',
  'Skip this part': 'Hoppa över den här delen',
  'Want to use your phone? Go all the way right on the top bar and pick Use your phone. Done when you are finished.':
      'Vill du använda telefonen? Gå längst till höger i översta fältet och välj Använd din telefon. Välj Klar när du är färdig.',
  'Untick the groups you never watch, then Done.':
      'Avmarkera grupperna du aldrig tittar på och välj sedan Klar.',
  'Hide the groups you never watch. Later: Settings > Playlist Manager > your playlist > Group Management.':
      'Dölj grupperna du aldrig tittar på. Senare: Inställningar > Spellistehanteraren > din spellista > Grupphantering.',
  'Where do you want the tabs?': 'Var vill du ha flikarna?',
  'Live TV, Movies, TV Shows and the other tabs: in a column on the left, or in a pill along the top. The pill can also slide away while you browse (Up brings it back).':
      'Live-tv, Filmer, Serier och de andra flikarna: i en kolumn till vänster eller i en pill längs toppen. Pillen kan också glida undan medan du bläddrar (Upp tar tillbaka den).',
  'How big should things be?': 'Hur stort ska allt vara?',
  'Compact fits more on screen. Large has bigger text and rows, easier to read from the couch.':
      'Kompakt ryms mer på skärmen. Stor har större text och rader, lättare att läsa från soffan.',
  'Pick a colour': 'Välj en färg',
  'News': 'Nyheter',
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File. From phone lets you type it all on your phone.':
      'Välj det din leverantör gav dig: Xtream Codes (server, användarnamn, lösenord), en M3U-URL eller en fil. Från telefon låter dig skriva allt på telefonen.',
  'Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or a File.':
      'Välj det din leverantör gav dig: Xtream Codes (server, användarnamn, lösenord), en M3U-URL eller en fil.',
  'Add your playlist': 'Lägg till din spellista',
  'A playlist is what your TV provider gave you: an Xtream login (server, username and password), an M3U link, or a file. VesperTV comes with no channels of its own: everything you watch comes from your playlist.':
      'En spellista är det din tv-leverantör gav dig: en Xtream-inloggning (server, användarnamn och lösenord), en M3U-länk eller en fil. VesperTV levereras utan egna kanaler: allt du tittar på kommer från din spellista.',
  'Add another playlist': 'Lägg till en spellista till',
  'Add a playlist': 'Lägg till en spellista',
  'You already have 1 playlist.': 'Du har redan 1 spellista.',
  'You already have {n} playlists.': 'Du har redan {n} spellistor.',
  'No playlist was added. Try again, or skip this part and add one later in Settings > Playlist Manager.':
      'Ingen spellista lades till. Försök igen, eller hoppa över den här delen och lägg till en senare i Inställningar > Spellistehanteraren.',
  'I\'ll walk you through adding your playlist, setting it up and setting up the app. Any part can be skipped, and Back goes to the page before.':
      'Jag guidar dig genom att lägga till din spellista, ställa in den och ställa in appen. Varje del kan hoppas över, och Bakåt går till sidan före.',
  'Let\'s start': 'Nu kör vi',
  'Not now': 'Inte nu',
  'Setup walkthrough': 'Installationsguide',
  'Playlist, groups, the look and more, step by step':
      'Spellista, grupper, utseendet och mer, steg för steg',
  'A kids profile only shows the groups you allow, and its settings ask for your PIN.':
      'En barnprofil visar bara grupperna du tillåter, och dess inställningar kräver din kod.',
  'Add a kids profile': 'Lägg till en barnprofil',
  'Add a team, then hold OK on a team in the standings to follow it. Back when you are done.':
      'Lägg till ett lag och håll sedan in OK på ett lag i tabellen för att följa det. Bakåt när du är klar.',
  'Add another kids profile': 'Lägg till en barnprofil till',
  'Add another profile': 'Lägg till en profil till',
  'Add leagues from the bank. OK shows or hides one of yours; hold OK to make it your favourite or send it back. Back when you are done.':
      'Lägg till ligor från banken. OK visar eller döljer en av dina: håll in OK för att göra den till din favorit eller skicka tillbaka den. Bakåt när du är klar.',
  'Choose a wallpaper': 'Välj en bakgrundsbild',
  'Choose leagues': 'Välj ligor',
  'Choose my teams': 'Välj mina lag',
  'Choose rows': 'Välj rader',
  'Choose what you see when VesperTV opens.':
      'Välj vad du ser när VesperTV öppnas.',
  'Edit my profile': 'Ändra min profil',
  'Follow your teams to see their next games and scores first, and get a reminder when they play.':
      'Följ dina lag för att se deras nästa matcher och ställning först, och få en påminnelse när de spelar.',
  'Give your profile a name and a picture. Each profile keeps its own favourites, history and settings.':
      'Ge din profil ett namn och en bild. Varje profil har sina egna favoriter, sin egen historik och sina egna inställningar.',
  'Give yourself a name and a picture, and choose what VesperTV shows first when it opens.':
      'Ge dig själv ett namn och en bild, och välj vad VesperTV visar först när det öppnas.',
  'Home shows rows: your recent channels, favourites, movies and more. Choose the ones you want to see.':
      'Hem visar rader: dina senaste kanaler, favoriter, filmer och mer. Välj dem du vill se.',
  'How VesperTV starts': 'Hur VesperTV startar',
  'Is there a child watching?': 'Är det ett barn som tittar?',
  'Live scores, schedules and standings for the leagues you follow, with the channel showing each game. Choose the leagues you want to see.':
      'Live-ställning, spelscheman och tabeller för ligorna du följer, med kanalen som visar varje match. Välj ligorna du vill se.',
  'Name the kids profile and pick a colour, then create it. Back when you are done.':
      'Ge barnprofilen ett namn och välj en färg, och skapa den sedan. Bakåt när du är klar.',
  'Name the new profile and create it. Back when you are done.':
      'Ge den nya profilen ett namn och skapa den. Bakåt när du är klar.',
  'Open Sports Trak on': 'Öppna Sports Trak på',
  'Open VesperTV on': 'Öppna VesperTV på',
  'Pick a picture, or send one from your phone. Back when you are done.':
      'Välj en bild, eller skicka en från telefonen. Bakåt när du är klar.',
  'Put a picture of your own behind Home. You can send it from your phone. This is optional.':
      'Lägg en egen bild bakom Hem. Du kan skicka den från telefonen. Det här är valfritt.',
  'Set up a profile and a home screen?':
      'Ställa in en profil och en startskärm?',
  'Set up my profile': 'Ställ in min profil',
  'Skip it': 'Hoppa över',
  'Skip the profile setup?': 'Hoppa över profilinställningen?',
  'Start on all your leagues, or on one favourite league. You can change this any time in Settings.':
      'Starta på alla dina ligor eller på en favoritliga. Du kan ändra det när som helst i Inställningar.',
  'Switch off the rows you do not want. Back when you are done.':
      'Stäng av raderna du inte vill ha. Bakåt när du är klar.',
  'Type your name and save it, then pick a picture: send one from your phone or choose a photo. Back when you are done.':
      'Skriv ditt namn och spara det, välj sedan en bild: skicka en från telefonen eller välj ett foto. Bakåt när du är klar.',
  'You can do this later in Settings > Profiles.':
      'Du kan göra det här senare i Inställningar > Profiler.',
  'Your profile': 'Din profil',
  'Start a sync here, or join one with its link code. Press Back to go on.':
      'Starta en synk här, eller gå med i en med dess länkkod. Tryck Bakåt för att gå vidare.',
  'VesperTV on another device too?': 'VesperTV på en annan enhet också?',
  'Sync keeps your playlists, favourites, settings and where you stopped the same on every device you link. Link one later with its code in Settings > Backup & devices > Sync.':
      'Synk håller dina spellistor, favoriter, inställningar och var du slutade lika på alla enheter du länkar. Länka en senare med dess kod i Inställningar > Säkerhetskopior och enheter > Synk.',
  'Set up Sync': 'Ställ in Synk',
  'Skip devices': 'Hoppa över enheter',
  'Play on TV: hold a channel, a film or an episode on this phone and pick Play on TV to start it on a TV with VesperTV.':
      'Spela på tv: håll in en kanal, en film eller ett avsnitt på den här telefonen och välj Spela på tv för att starta det på en tv med VesperTV.',
  'Your remote': 'Din fjärr',
  'A few things that make the remote nicer. All of them are optional and stay in Settings.':
      'Några saker som gör fjärren trevligare. Alla är valfria och finns kvar i Inställningar.',
  'Scan the code with your phone for every remote move. Press Back to go on.':
      'Skanna koden med telefonen för alla fjärrens rörelser. Tryck Bakåt för att gå vidare.',
  'Give a spare button on your remote a job. Press Back to go on.':
      'Ge en ledig knapp på fjärren ett jobb. Tryck Bakåt för att gå vidare.',
  'How full the guide is shows here once your channels load.':
      'Hur full tablån är visas här när dina kanaler har laddats.',
  '{n} of {m} channels have a guide.': '{n} av {m} kanaler har en tablå.',
  'Your playlist\'s own guide loads by itself and updates on its own. It shows what is on now and next on each channel.':
      'Din spellistas egen tablå laddas av sig själv och uppdateras av sig själv. Den visar vad som går nu och sedan på varje kanal.',
  'Skip TV guide': 'Hoppa över tablån',
  'Tick the countries you want, pick Add, then press Back to go on.':
      'Markera länderna du vill ha, välj Lägg till och tryck sedan Bakåt för att gå vidare.',
  'Only {p} % of your channels have a guide. Free guides by country can fill many of the others: the countries your groups name are ticked already.':
      'Bara {p} % av dina kanaler har en tablå. Gratis tablåer per land kan fylla många av de andra: länderna dina grupper nämner är redan markerade.',
  'Add free guides': 'Lägg till gratis tablåer',
  'Guide updates': 'Tablåuppdateringar',
  'How often the guide downloads again. Every 12 hours suits most playlists; a slow box is happier with fewer updates.':
      'Hur ofta tablån laddas ner igen. Var 12:e timme passar de flesta spellistor, en långsam box mår bättre av färre uppdateringar.',
  'The guide and your playlists stay fresh overnight, ready when you open the app.':
      'Tablån och dina spellistor hålls fräscha över natten, klara när du öppnar appen.',
  'Your own media server: Jellyfin, Emby, Plex or Silo.':
      'Din egen mediaserver: Jellyfin, Emby, Plex eller Silo.',
  'A V-Musik server: an Android box or computer with VesperTV shares its V-Musik. Add its address like a Jellyfin server.':
      'En V-Musik-server: en Android-box eller dator med VesperTV delar sin V-Musik. Lägg till dess adress som en Jellyfin-server.',
  'Trakt or Simkl: your watch list and what you watched, as rows.':
      'Trakt eller Simkl: din tittalista och det du har sett, som rader.',
  'Media Hub plays films and shows from sources you add yourself. VesperTV comes with no content of its own. You can add them now or later in Settings > Media Hub sources.':
      'Media Hub spelar filmer och serier från källor du lägger till själv. VesperTV levereras utan eget innehåll. Du kan lägga till dem nu eller senare i Inställningar > Media Hub-källor.',
  'Skip Media Hub': 'Hoppa över Media Hub',
  'Add a source, then press Back to go on.':
      'Lägg till en källa och tryck sedan Bakåt för att gå vidare.',
  'When you are done here, press Back to go on.':
      'När du är klar här trycker du Bakåt för att gå vidare.',
  'Skip V-Musik': 'Hoppa över V-Musik',
  'A longer swipe moves the selection: a light touch does nothing.':
      'Ett längre svep flyttar markeringen: en lätt beröring gör ingenting.',
  'Right for most people. VesperTV starts on this one.':
      'Rätt för de flesta. VesperTV startar på den här.',
  'The lightest touch moves the selection.':
      'Den lättaste beröringen flyttar markeringen.',
  'Try a swipe after picking: it changes at once.':
      'Prova ett svep efter att du valt: det ändras direkt.',
  'How do you want to use VesperTV?': 'Hur vill du använda VesperTV?',
  'Keep it simple, or have everything VesperTV can do. Both play your playlists the same way.':
      'Håll det enkelt, eller ta allt VesperTV kan. Båda spelar dina spellistor på samma sätt.',
  'Basic': 'Enkel',
  'Your typical basic IPTV player': 'Din vanliga enkla IPTV-spelare',
  'The Universal Media Player': 'Den universella mediaspelaren',
  'Live TV with the classic compact guide':
      'Live-tv med den klassiska kompakta tablån',
  'Groups that fold away': 'Grupper som fälls ihop',
  'Movies and TV Shows from your playlist':
      'Filmer och Serier från din spellista',
  'A plain look, without Refined finish':
      'En enkel stil, utan Förfinat utseende',
  'No Home, profiles, {sports}, Media Hub or V-Musik':
      'Ingen Hem, inga profiler, ingen {sports}, ingen Media Hub eller V-Musik',
  'No Home, profiles, {sports} or Media Hub':
      'Ingen Hem, inga profiler, ingen {sports} eller Media Hub',
  'Home with your own rows and profiles':
      'Hem med dina egna rader och profiler',
  '{sports}: live scores and the channel for each game':
      '{sports}: live-ställning och kanalen för varje match',
  'The Media Hub: your own media servers and sources':
      'Media Hub: dina egna mediaservrar och källor',
  'Multiview: several channels at once': 'Multivy: flera kanaler samtidigt',
  'V-Musik: your music, in its own tab': 'V-Musik: din musik, i en egen flik',
  'You can switch any time in {place}.': 'Du kan byta när som helst i {place}.',
  'Free the connection when you leave': 'Frigör anslutningen när du lämnar',
  'With a live channel playing, VesperTV lets go of its connection to your provider 2 minutes after you leave the app with the Home button, so another TV or app can use your account. Coming back plays the channel again at live, a moment slower than usual.':
      'När en live-kanal spelas släpper VesperTV anslutningen till din leverantör 2 minuter efter att du lämnat appen med Hem-knappen, så att en annan tv eller app kan använda ditt konto. När du kommer tillbaka spelas kanalen live igen, en stund långsammare än vanligt.',
  'With a live channel playing, VesperTV lets go of its connection to your provider as soon as you leave the app (the TV button, another app, the screen saver), so another TV or app can use your account. Coming back plays the channel again at live.':
      'När en live-kanal spelas släpper VesperTV anslutningen till din leverantör så fort du lämnar appen (tv-knappen, en annan app, skärmsläckaren), så att en annan tv eller app kan använda ditt konto. När du kommer tillbaka spelas kanalen live igen.',
  'Update while VesperTV is not in use': 'Uppdatera när VesperTV inte används',
  'While VesperTV stays on screen with nobody using it, the guide and your playlists update on their usual schedule, so they are ready when you come back. Never while something plays, records or V-Musik plays, or for 30 minutes after the remote.':
      'Medan VesperTV ligger kvar på skärmen utan att någon använder det uppdateras tablån och dina spellistor enligt sitt vanliga schema, så de är klara när du kommer tillbaka. Aldrig medan något spelas, spelas in eller V-Musik spelar, och inte heller under 30 minuter efter fjärren.',
  'The latest recordings in your network folder, in a row on Home. OK plays one. Just for this profile.':
      'De senaste inspelningarna i din nätverksmapp, på en rad i Hem. OK spelar en. Bara för den här profilen.',
  'Posters': 'Affischer',
  'Vertical': 'Stående',
  'Wide (16:9)': 'Bred (16:9)',
  'Make it your own…': 'Gör det till ditt eget…',
  'Card size, rounded corners, spacing and titles':
      'Kortstorlek, rundade hörn, avstånd och titlar',
  'How movies and shows show in rows and grids. Wide: bigger 16:9 cards with the backdrop; a title without one shows its poster until the provider sends it. Just for this profile.':
      'Hur filmer och serier visas i rader och rutnät. Bred: större 16:9-kort med bakgrundsbilden, en titel utan sådan visar sin affisch tills leverantören skickar den. Bara för den här profilen.',
  'Card size': 'Kortstorlek',
  'Rounded corners': 'Rundade hörn',
  'Card width': 'Kortbredd',
  'Card height': 'Korthöjd',
  'Card spacing': 'Kortavstånd',
  'Show titles': 'Visa titlar',
  'Reset to default': 'Återställ till standard',
  'Apply': 'Använd',
  'Discard': 'Kasta ändringar',
  'Apply your changes?': 'Verkställa dina ändringar?',
  'Title {n}': 'Titel {n}',
  '{count} per row · {gap} px between cards':
      '{count} per rad · {gap} px mellan korten',
  'Square': 'Kvadrat',
  '{n} px': '{n} px',
  'Changes show here first. Apply puts them on every row and grid of movies and shows, for this profile.':
      'Ändringar visas här först. Verkställ lägger dem på alla rader och rutnät med filmer och serier, för den här profilen.',
  'Personalize': 'Anpassa',
  'Make V-Musik yours': 'Gör V-Musik till ditt',
  'Step {n} of {total}': 'Steg {n} av {total}',
  'Genres': 'Genrer',
  'Pick the kinds of music you like.': 'Välj vilken sorts musik du gillar.',
  'Optional: countries whose charts and artists you want to see.':
      'Valfritt: länder vars topplistor och artister du vill se.',
  'Pick artists you like: their songs and stations fill your Home.':
      'Välj artister du gillar: deras låtar och stationer fyller ditt Hem.',
  'Search for an artist': 'Sök efter en artist',
  '{n} picked': '{n} valda',
  'No artists found.': 'Inga artister hittades.',
  'Search for an artist you like.': 'Sök efter en artist du gillar.',
  'Pick genres, artists and countries you like: Home starts from them.':
      'Välj genrer, artister och länder du gillar: Hem utgår från dem.',
  'Your artists': 'Dina artister',
  'From your picks': 'Från dina val',
  'Based on your picks': 'Baserat på dina val',
  'Top in {country}': 'Topp i {country}',
  'Pick genres, artists and countries you like':
      'Välj genrer, artister och länder du gillar',
  'Genres: {n}': 'Genrer: {n}',
  'Artists: {n}': 'Artister: {n}',
  '{range} (shown as SDR)': '{range} (visas som SDR)',
  'My genres': 'Mina genrer',
  'Also on': 'Visas även på',
  'Up/Down: browse · OK: watch · Left: sources':
      'Upp/Ned: bläddra · OK: titta · Vänster: källor',
  'No other channel shows this now.': 'Ingen annan kanal visar det här nu.',
  'Load more ({n} more)': 'Ladda fler ({n} till)',
  'Same episode': 'Samma avsnitt',
  'Search Movies': 'Sök bland filmer',
  'Search TV Shows': 'Sök bland serier',
  '{n} movies': '{n} filmer',
  '{n} shows': '{n} serier',
  'No movies match this search.': 'Inga filmer matchar sökningen.',
  'No shows match this search.': 'Inga serier matchar sökningen.',
};

/// See kFrStreams.
const Map<String, String> kSvStreams = {
  'Catalogs from Cinemeta': 'Kataloger från Cinemeta',
  'Posters and episode details may still use Cinemeta when this is off.':
      'Affischer och avsnittsinformation kan fortfarande använda Cinemeta när det här är av.',
  'The Media Hub tab shows films and series from sources you add here. Any source that follows the catalog/stream add-on format works; a source that only offers streams by IMDb id gets its posters and episodes from Cinemeta. Only direct video links are played; torrent links are ignored.':
      'Fliken Media Hub visar filmer och serier från källor du lägger till här. Alla källor som följer katalog/ström-formatet för tillägg fungerar. En källa som bara erbjuder strömmar via IMDb-id får sina affischer och avsnitt från Cinemeta. Bara direkta videolänkar spelas: torrentlänkar ignoreras.',
  'Debrid accounts': 'Debrid-konton',
  'To watch with your Real-Debrid or TorBox account, add a Media Hub source that uses it, such as Torrentio or AIOStreams set up with your debrid key. Its movies and shows then appear in the Media Hub.':
      'För att titta med ditt Real-Debrid- eller TorBox-konto lägger du till en Media Hub-källa som använder det, som Torrentio eller AIOStreams inställt med din debrid-nyckel. Dess filmer och serier visas sedan i Media Hub.',
  'Optional. Some debrid sources answer Play with a short "being downloaded" video while your account fetches the title. With your key here, VesperTV asks your account directly and puts a "Ready" tag on the poster as soon as the title is there. Without a key it still works: VesperTV asks the source again every minute.':
      'Valfritt. Vissa debrid-källor svarar på Spela med en kort "laddas ner"-video medan ditt konto hämtar titeln. Med din nyckel här frågar VesperTV ditt konto direkt och sätter en "Redo"-etikett på affischen så fort titeln finns. Utan nyckel fungerar det ändå: VesperTV frågar källan igen varje minut.',
  'Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (API key). Kept in VesperTV and only used to read your downloads list.':
      'Real-Debrid: real-debrid.com/apitoken. TorBox: torbox.app/settings (API-nyckel). Sparas i VesperTV och används bara för att läsa din nedladdningslista.',
  'Real-Debrid API token': 'Real-Debrid API-token',
  'TorBox API key': 'TorBox API-nyckel',
  'Check your source or debrid account (plan limits, active downloads), or pick another stream.':
      'Kontrollera din källa eller ditt debrid-konto (planbegränsningar, aktiva nedladdningar), eller välj en annan ström.',
  'Import from Stremio': 'Importera från Stremio',
  'Couldn\'t reach Stremio. Check your internet connection.':
      'Kunde inte nå Stremio. Kontrollera din internetanslutning.',
  'Couldn\'t read your Stremio add-ons. Try again.':
      'Kunde inte läsa dina Stremio-tillägg. Försök igen.',
  'Copy the add-ons from your Stremio account. Nothing is changed on your Stremio account.':
      'Kopiera tilläggen från ditt Stremio-konto. Inget ändras på ditt Stremio-konto.',
  'Then sign in to Stremio there. This page continues on its own.':
      'Logga sedan in på Stremio där. Den här sidan fortsätter av sig själv.',
  'Your Stremio account has no add-ons VesperTV can copy.':
      'Ditt Stremio-konto har inga tillägg som VesperTV kan kopiera.',
  'Your Stremio add-ons. Untick any you don\'t want.':
      'Dina Stremio-tillägg. Avmarkera dem du inte vill ha.',
  'Show Cinemeta catalog': 'Visa Cinemeta-katalogen',
  'Show the default Popular, New and Featured rows and Cinemeta search results. Turn off to browse only your own catalogs. Posters and episode details may still use Cinemeta.':
      'Visa standardraderna Populärt, Nytt och Utvalt samt sökresultat från Cinemeta. Stäng av för att bara bläddra bland dina egna kataloger. Affischer och avsnittsinformation kan fortfarande använda Cinemeta.',
  'A link, Stremio, a media server or Trakt / Simkl':
      'En länk, Stremio, en mediaserver eller Trakt / Simkl',
  'By luckynumb3rs (stremio-perfect-setup). Its tiles show once your AIOMetadata has the same catalogs.':
      'Av luckynumb3rs (stremio-perfect-setup). Dess rutor visas när din AIOMetadata har samma kataloger.',
  'Torrents only': 'Bara torrents',
  'Only torrent links were found, and {app} can\'t play torrents. Turn on a debrid service (Real-Debrid, TorBox…) in the add-on\'s settings so it sends direct links.':
      'Bara torrentlänkar hittades, och {app} kan inte spela torrents. Slå på en debrid-tjänst (Real-Debrid, TorBox…) i tilläggets inställningar så att det skickar direkta länkar.',
  'Usenet only': 'Bara usenet',
  'Only usenet streams were found, and {app} plays usenet on Android only for now. Here, set the add-on to a usenet service that sends links (TorBox, Easynews, NzbDAV…).':
      'Bara usenet-strömmar hittades, och {app} spelar usenet bara på Android just nu. Här ställer du in tillägget på en usenet-tjänst som skickar länkar (TorBox, Easynews, NzbDAV…).',
  'Opening the usenet file…': 'Öppnar usenet-filen…',
  'New digital releases of movies and shows in the Media Hub, with any add-on that plays IMDb titles. Works with or without Cinemeta\'s catalog.':
      'Nya digitala utgåvor av filmer och serier i Media Hub, med vilket tillägg som helst som spelar IMDb-titlar. Fungerar med eller utan Cinemetas katalog.',
  'On Fire TV sticks, a trailer that needs YouTube\'s own player plays full screen.':
      'På Fire TV-stickor spelas en trailer som kräver YouTubes egen spelare i helskärm.',
  'On: {app} can learn buttons like TV, YouTube or Prime. They keep their usual job outside {app}.':
      'På: {app} kan lära sig knappar som TV, YouTube eller Prime. De behåller sin vanliga funktion utanför {app}.',
  'Off: to use buttons like TV, YouTube or Prime, turn on "{name}" in Android\'s Accessibility settings.':
      'Av: för att använda knappar som TV, YouTube eller Prime slår du på "{name}" i Androids inställningar för hjälpmedel.',
  'To use buttons like TV, YouTube or Prime, add the free "{name}" add-on, a small separate app. Press OK to download and install it.':
      'För att använda knappar som TV, YouTube eller Prime lägger du till det kostnadsfria tillägget "{name}", en liten separat app. Tryck OK för att ladda ner och installera det.',
  'YouTube won\'t play trailers on this connection: it asks to confirm you\'re not a bot. Using a VPN? Try another server, or turn it off.':
      'YouTube spelar inte trailers på den här anslutningen: det ber dig bekräfta att du inte är en bot. Använder du en VPN? Prova en annan server, eller stäng av den.',
  'Import from Spotify': 'Importera från Spotify',
  'A public Spotify playlist or album: its songs are found on YouTube Music and saved as your playlist.':
      'En offentlig Spotify-spellista eller ett offentligt album: låtarna hittas på YouTube Music och sparas som din spellista.',
  'Spotify link': 'Spotify-länk',
  'Spotify playlist or album link': 'Länk till Spotify-spellista eller -album',
  'That isn\'t a Spotify playlist or album link.':
      'Det är ingen länk till en Spotify-spellista eller ett Spotify-album.',
  'Couldn\'t read that Spotify link. Is the playlist public?':
      'Kunde inte läsa den Spotify-länken. Är spellistan offentlig?',
  'Turns loud songs down to YouTube Music\'s level.':
      'Sänker höga låtar till YouTube Musics nivå.',
  'From YouTube Music.': 'Från YouTube Music.',
  'YouTube Music didn\'t answer. Check the connection and try again.':
      'YouTube Music svarade inte. Kontrollera anslutningen och försök igen.',
  'YouTube Music didn\'t answer. Try again.':
      'YouTube Music svarade inte. Försök igen.',
  'The music service is refusing this network: it asks to confirm you\'re not a bot. Try another network, like your phone\'s hotspot or a VPN. Already on a VPN? Try another server.':
      'Musiktjänsten nekar det här nätverket: den ber dig bekräfta att du inte är en bot. Prova ett annat nätverk, som telefonens surfzon eller en VPN. Redan på en VPN? Prova en annan server.',
  'Removes the V-Musik tab (music from YouTube Music).':
      'Tar bort fliken V-Musik (musik från YouTube Music).',
  'Spotify shows a playlist\'s first 100 songs: the rest weren\'t imported.':
      'Spotify visar en spellistas första 100 låtar: resten importerades inte.',
  'Signed out of YouTube Music on this device.':
      'Utloggad från YouTube Music på den här enheten.',
  'YouTube Music account': 'YouTube Music-konto',
  'Signed in to YouTube Music': 'Inloggad på YouTube Music',
  'Add songs played here to my YouTube history':
      'Lägg till låtar som spelas här i min YouTube-historik',
  'YouTube Music\'s own Quick picks then learn from what you play in V-Musik.':
      'YouTube Musics egna Snabbval lär sig sedan av det du spelar i V-Musik.',
  'YouTube Music signed this device out. Sign in again to see your own music.':
      'YouTube Music loggade ut den här enheten. Logga in igen för att se din egen musik.',
  'Optional: sign in to see your own Quick picks and mixes, liked songs, playlists, albums and artists from YouTube Music.':
      'Valfritt: logga in för att se dina egna Snabbval och mixar, gillade låtar, spellistor, album och artister från YouTube Music.',
  'Checking with YouTube Music…': 'Kontrollerar med YouTube Music…',
  'Sign in to YouTube Music for {tv}': 'Logga in på YouTube Music för {tv}',
  'Link YouTube Music on {tv}': 'Länka YouTube Music på {tv}',
  'Your YouTube Music playlists': 'Dina YouTube Music-spellistor',
  'Your YouTube Music albums': 'Dina YouTube Music-album',
  'Artists you follow on YouTube Music': 'Artister du följer på YouTube Music',
  'YouTube Music account, bars, sound': 'YouTube Music-konto, fält, ljud',
  'Your whole library, one playlist, or through YouTube Music':
      'Hela ditt bibliotek, en spellista eller via YouTube Music',
  'Importing from Spotify: {n} of {total}':
      'Importerar från Spotify: {n} av {total}',
  'Your whole Spotify library': 'Hela ditt Spotify-bibliotek',
  'Liked Songs, every playlist, saved albums and artists, from Spotify\'s own data download.':
      'Gillade låtar, alla spellistor, sparade album och artister, från Spotifys egen datanedladdning.',
  'Through your YouTube Music account': 'Via ditt YouTube Music-konto',
  'A transfer service copies Spotify to YouTube Music; sign in here and it shows in Library.':
      'En överföringstjänst kopierar Spotify till YouTube Music: logga in här så visas det i Bibliotek.',
  'That isn\'t Spotify\'s data download. Pick the ZIP from Spotify\'s email.':
      'Det är inte Spotifys datanedladdning. Välj ZIP-filen från Spotifys mejl.',
  'V-Musik finds every song on YouTube Music and fills your Library: Liked Songs, playlists, saved albums and artists. Nothing is sent to VesperTV, and no Spotify sign-in is needed.':
      'V-Musik hittar varje låt på YouTube Music och fyller ditt Bibliotek: gillade låtar, spellistor, sparade album och artister. Inget skickas till VesperTV, och ingen Spotify-inloggning behövs.',
  '1. Ask Spotify for your data': '1. Be Spotify om dina data',
  'On spotify.com: Account > Privacy > Download your data. Tick Account data and ask for it. Spotify emails you a link when it\'s ready; it can take a few days.':
      'På spotify.com: Konto > Sekretess > Ladda ner dina data. Markera Kontodata och begär dem. Spotify mejlar dig en länk när de är klara, det kan ta några dagar.',
  'Spotify\'s privacy page': 'Spotifys sekretesssida',
  'Scan this with your phone, on the same Wi-Fi, and pick the ZIP from Spotify\'s email.':
      'Skanna den här med telefonen, på samma wifi, och välj ZIP-filen från Spotifys mejl.',
  'The ZIP from Spotify\'s email (my_spotify_data.zip), or the JSON files inside it.':
      'ZIP-filen från Spotifys mejl (my_spotify_data.zip), eller JSON-filerna i den.',
  'Start my Quick picks from what I played on Spotify':
      'Starta mina Snabbval utifrån det jag spelat på Spotify',
  'Also add them to my YouTube Music account':
      'Lägg också till dem i mitt YouTube Music-konto',
  'Liked Songs and playlists, so the YouTube Music app has them too.':
      'Gillade låtar och spellistor, så att YouTube Music-appen har dem också.',
  'Each song is looked up on YouTube Music, so a big library takes a while ({n} songs). You can leave this page: it carries on while VesperTV is open.':
      'Varje låt slås upp på YouTube Music, så ett stort bibliotek tar en stund ({n} låtar). Du kan lämna den här sidan: det fortsätter medan VesperTV är öppet.',
  'Finding your songs on YouTube Music: {n} of {total}':
      'Hittar dina låtar på YouTube Music: {n} av {total}',
  'Adding to your YouTube Music account: {n} of {total}':
      'Lägger till i ditt YouTube Music-konto: {n} av {total}',
  '{found} of {total} songs found on YouTube Music.':
      '{found} av {total} låtar hittades på YouTube Music.',
  'Your Quick picks start from what you played on Spotify.':
      'Dina Snabbval utgår från det du spelade på Spotify.',
  'On your YouTube Music account: {liked} liked songs, {playlists} playlists.':
      'På ditt YouTube Music-konto: {liked} gillade låtar, {playlists} spellistor.',
  'YouTube Music stopped answering part way. Import the same file again later: only what\'s missing is added.':
      'YouTube Music slutade svara halvvägs. Importera samma fil igen senare: bara det som saknas läggs till.',
  'Not found on YouTube Music ({n})': 'Hittades inte på YouTube Music ({n})',
  '1. Copy Spotify to YouTube Music': '1. Kopiera Spotify till YouTube Music',
  'A transfer service such as TuneMyMusic or Soundiiz copies your Spotify playlists and liked songs to your YouTube Music account. Do it on your phone or computer. Their free plans copy a limited number of songs.':
      'En överföringstjänst som TuneMyMusic eller Soundiiz kopierar dina Spotify-spellistor och gillade låtar till ditt YouTube Music-konto. Gör det på telefonen eller datorn. Deras gratisplaner kopierar ett begränsat antal låtar.',
  '2. Sign in to YouTube Music here': '2. Logga in på YouTube Music här',
  'Your YouTube Music playlists, albums and artists show in Library, with Liked Music among the playlists.':
      'Dina YouTube Music-spellistor, album och artister visas i Bibliotek, med Gillad musik bland spellistorna.',
  'Send your Spotify data to {tv}': 'Skicka dina Spotify-data till {tv}',
  'Pick the ZIP from Spotify\'s email (my_spotify_data.zip), or the JSON files inside it.':
      'Välj ZIP-filen från Spotifys mejl (my_spotify_data.zip), eller JSON-filerna i den.',
  'Signed out by YouTube Music: sign in again':
      'Utloggad av YouTube Music: logga in igen',
  'V-Musik downloads no songs: they play from YouTube Music.':
      'V-Musik laddar inte ner några låtar: de spelas från YouTube Music.',
  'Add-ons, by their link (it ends with manifest.json). Several links at once work too.':
      'Tillägg, via deras länk (den slutar på manifest.json). Flera länkar på en gång fungerar också.',
  'Import from Stremio: sign in once, then pick your add-ons.':
      'Importera från Stremio: logga in en gång och välj sedan dina tillägg.',
  'V-Musik is the music tab. Sign in for your own quick picks, playlists and library, or bring your Spotify playlists. Both are optional and stay in V-Musik settings.':
      'V-Musik är musikfliken. Logga in för dina egna snabbval, spellistor och bibliotek, eller ta med dina Spotify-spellistor. Båda är valfria och finns kvar i V-Musik-inställningarna.',
  'V-Musik is the music tab. Connect your YouTube Music account to bring in your quick picks, playlists, likes and library, or import your Spotify playlists. Both are optional and stay in V-Musik settings.':
      'V-Musik är musikfliken. Anslut ditt YouTube Music-konto för att få med dina snabbval, spellistor, gillade låtar och bibliotek, eller importera dina Spotify-spellistor. Båda är valfria och finns kvar i V-Musik-inställningarna.',
  'Connect YouTube Music': 'Anslut YouTube Music',
};
