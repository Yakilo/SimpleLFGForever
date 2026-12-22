local addonName, SLFG = ...

local L = {}
SLFG.L = L

local enUS = {
    ADDON_TITLE = "Simple LFG Forever",
    SLASH_HINT = "Type /slfg to open Simple LFG Forever.",

    -- Tabs
    TAB_FIND_GROUPS = "Find Groups",
    TAB_FIND_PLAYERS = "Find Players",
    TAB_APPLICANTS = "Applications",
    TAB_LISTING = "My Listing",
    TAB_DEVS = "For Devs",
    WELCOME_TITLE = "Welcome to Simple LFG Forever",
    WELCOME_TEXT = [[Simple LFG Forever aims to make finding a group more direct and informative. With a compatible addon, you can apply to a group without sending a normal whisper. You can also see a player's approximate location or distance to the dungeon and the languages they have provided.

    The more players take part, the easier it becomes for everyone to find a group.

    This addon is not intended to compete with other LFG projects. I would rather work together with their developers to create a better, shared interface that lets our addons cooperate.

Developers: you are warmly invited to join this effort. Technical details and the current message format are available in the "For Devs" tab.]],
    WELCOME_START = "Get started",
    WELCOME_DEVS = "For Devs",
    DEVS_TITLE = "Addon interoperability",
    DEVS_INFO = [[|cff00d1b2Purpose|r
Simple LFG Forever applications are exchanged directly between addons. They use WoW addon messages sent with distribution "WHISPER"; this is not a normal chat whisper and does not create a chat line. Both players need a compatible addon online. Blizzard's native LFG application flow is separate.

|cff00d1b2Current protocol (implementation detail)|r
Prefix: SLFGF1
Payload: TYPE~field1~field2~...
Fields escape %, ~ and | as %25, %7E and %7C; line breaks become spaces. Payloads are limited to 250 bytes. The prefix identifies the current format family, but packets do not negotiate a version or capabilities.

|cff00d1b2Packets currently used|r
P (mesh presence): name, class, level, spec, primary language, extra languages, continent, world X/Y, instance map, listing-active, mode, category ID, activity IDs, role codes, group size, note, account ID, playstyle.
APP (application, sent by whisper addon-message): name, class, level, spec, role codes, primary language, extra languages, continent, world X/Y, instance map, activity ID, note.
ACK: recipient name. POS: continent, world X/Y, instance map. CAN: applicant name. STS: status (currently INVITED or DECLINED).
OFR (group offer): leader name, class, group size, activity ID, language, note. DEL removes a listing; R asks for fresh presence; P replies with presence.

|cff00d1b2Compatibility notes|r
An addon can listen for CHAT_MSG_ADDON with prefix SLFGF1 and distribution WHISPER, then implement the same field order and escaping to display applications and send replies. The current wire format is not yet a stable, versioned public API; coordinate changes before shipping an integration. Ignore malformed/unknown packet types, validate and bound every field, and never treat packet contents as trusted.

Addon messages are not encrypted or authenticated by this addon. Presence can include a stable account identifier, character details, language, and approximate world position. Compatible addons should handle this data minimally and avoid logging or redistributing it.]],

    -- Header / Footer
    STATUS_NET_ONLINE = "Addon Net",
    STATUS_LISTED_GROUP = "Listed (Group)",
    STATUS_LISTED_SOLO = "Listed (Solo)",
    STATUS_NOT_LISTED = "Not listed",
    BTN_BLIZZARD_LFG = "Blizzard LFG",
    BTN_DELIST = "Delist",
    RESULTS_COUNT = "%d results",
    SEARCHING = "Searching...",

    -- Roles
    ROLE_TANK = "Tank",
    ROLE_HEALER = "Healer",
    ROLE_DAMAGER = "DPS",
    ROLE_ANY = "Any",

    -- Search & Filters
    CATEGORY = "Category",
    CATEGORY_DUNGEONS = "Dungeons",
    CATEGORY_RAIDS = "Raids",
    ALL_ACTIVITIES = "All Dungeons / Activities",
    SELECT_ACTIVITY = "Select dungeon / activity...",
    SELECT_ACTIVITY_HINT = "Select a dungeon or activity above and click Search.",
    SELECT_ACTIVITY_REQUIRED = "Please select at least one dungeon or activity first.",
    ACTIVITIES_SELECTED = "%d selected",
    PLAYSTYLE = "Playstyle",
    PLAYSTYLE_ALL = "All playstyles",
    PLAYSTYLES_SELECTED = "%d playstyles",
    PLAYSTYLE_SELECT = "Choose a playstyle (required)",
    PLAYSTYLE_LEARNING = "Learning",
    PLAYSTYLE_RELAXED = "Casual",
    PLAYSTYLE_COMPETITIVE = "Competitive",
    PLAYSTYLE_CARRY = "Carry offered",
    PLAYSTYLE_REQUIRED = "Choose a playstyle before publishing your listing.",
    SEARCH_BOX_PLACEHOLDER = "Filter name, note, dungeon...",
    BTN_SEARCH = "Search",
    AUTO_REFRESH = "Auto-refresh (30 sec)",
    ONLY_MY_LANG = "Only %s",
    LANG_SELECTED = "%d Languages",
    LANG_UNCERTAIN_TITLE = "Language information is uncertain",
    LANG_UNCERTAIN_EXTERNAL = "This information comes from the third-party addon \"%s\" and may be inaccurate.",
    LANG_UNCERTAIN_UNKNOWN = "Language was not explicitly set in Simple LFG Forever or a supported third-party addon.",
    FILTER_STATE_INCLUDE = "included",
    FILTER_STATE_EXCLUDE = "excluded",
    FILTER_STATE_NEUTRAL = "not filtered",
    FILTER_STATE_HINT = "Click to cycle: %s",
    DISTANCE_ALL = "Distance: Any",
    DISTANCE_500 = "< 500 m",
    DISTANCE_1500 = "< 1.5 km",
    DISTANCE_3000 = "< 3 km",
    DISTANCE_5000 = "< 5 km",
    DISTANCE_CONTINENT = "Same Continent",
    SORT_DISTANCE = "Sort: Distance",
    SORT_MEMBERS = "Sort: Members",
    SORT_NAME = "Sort: Name",
    BTN_MORE_FILTERS = "Filters",
    LEVEL_MIN = "Min Lvl",
    LEVEL_MAX = "Max Lvl",
    LEVEL_MIN_SHORT = "Min",
    LEVEL_MAX_SHORT = "Max",
    FILTER_ADDON_ONLY = "Addon users only",
    FILTER_NO_BOSSES = "No bosses defeated",
    FILTER_RECOMMENDED = "Recommended",
    FILTER_RECOMMENDED_TIP = "Filters the player list to the best matches for your current 5-player group:",
    FILTER_RECOMMENDED_TIP_ROLES = "- Hides roles that are already filled (1 Tank, 1 Healer, 3 DPS)",
    FILTER_RECOMMENDED_TIP_CLASSES = "- Shows only classes not yet in your group",
    FILTER_RECOMMENDED_TIP_DIST = "- Starts in the dungeon zone, expanding to nearby zones if none are found",
    REC_TIER_ZONE = "Dungeon zone",
    REC_TIER_NEARBY = "Nearby zones",
    REC_TIER_REGION = "Extended area",
    REC_TIER_CONTINENT = "Same continent",
    REC_TIER_ANY = "All zones",
    BTN_AUTOFILL_GROUP = "Auto-Fill (5)",
    BTN_AUTOFILL_STOP = "Stop Fill (%d/5)",
    BTN_AUTOFILL_GROUP_TIP = "Automatically invites players to fill your group to 5 as fast as possible:",
    BTN_AUTOFILL_GROUP_TIP_ROLES = "- Fills open roles first (Tank -> Healer -> DPS) and assigns roles on join",
    BTN_AUTOFILL_GROUP_TIP_CLASSES = "- Prefers unique classes (falls back to other classes if needed)",
    BTN_AUTOFILL_GROUP_TIP_DIST = "- Prefers players in the dungeon zone, then nearby zones",
    BTN_AUTOFILL_GROUP_TIP_NONOTE = "- Only invites players without a note (avoids special conditions)",
    BTN_AUTOFILL_GROUP_TIP_RETRY = "- Automatically invites alternatives on decline or after 15s until 5/5",
    AUTOFILL_CHOOSE_ROLE = "Choose your role:",
    AUTOFILL_LEVEL_LABEL = "Lvl:",
    AUTOFILL_LEVEL_TIP_TITLE = "Auto-Fill Level Range",
    AUTOFILL_LEVEL_TIP = "Optional min/max level for Auto-Fill invites. Leave blank for no level limit.",
    AUTOFILL_NOT_LEADER = "Only the group leader or an assistant can invite players.",
    AUTOFILL_GROUP_FULL = "Your group already has 5 players.",
    AUTOFILL_COMPLETE = "Simple LFG: Group is full (5/5)!",
    AUTOFILL_STOPPED = "Simple LFG: Auto-Fill stopped.",
    AUTOFILL_NO_MATCH = "No matching players found to fill the remaining slots.",
    AUTOFILL_INVITED = "Simple LFG: Invited %d player(s) (%s).",
    BTN_RESET = "Reset",

    -- Quick Apply Bar
    MY_APPLY_ROLES = "My Role:",
    APPLY_NOTE_PLACEHOLDER = "Optional note (e.g. gear, exp)...",

    -- Row Badges & Actions
    BADGE_ADDON = "Simple LFG",
    BADGE_ADDON_TIP = "Uses Simple LFG Forever: direct whisper-free application & live distance.",
    BADGE_BLIZZ = "Blizzard LFG",
    BADGE_WHISPER = "Whisper",
    DIST_INSIDE = "In Dungeon",
    DIST_CONTINENT = "Other Continent",
    DIST_UNKNOWN = "?",
    DIST_EXACT_TIP = "Exact GPS distance to %s entrance",
    DIST_APPROX_TIP = "Approximate zone distance to %s entrance (non-addon user)",
    MEMBER_DISTANCES = "Member distances:",
    BTN_APPLY = "Apply",
    BTN_APPLIED = "Applied",
    BTN_WITHDRAW = "Withdraw",
    BTN_WHISPER = "Whisper",
    BTN_OFFER = "Invite Ping",
    BTN_OFFERED = "Pinged",
    BTN_INVITE = "Invite",
    BTN_DECLINE = "Decline",
    FOOTER_STATS = "|cff00ff88%d online|r with addon  |cff888888-  seen so far: %d users (%d chars)|r",
    NET_TOOLTIP_TITLE = "Simple LFG Forever - Addon Network",
    NET_TOOLTIP_CHANNEL = "Channel: %s",
    NET_TOOLTIP_ONLINE = "Players online: %d",
    NET_TOOLTIP_HINT = "Note: WoW separates custom addon channels by faction (Alliance/Horde) and internal sub-realm. Guild and group sync work across sub-realms.",
    LANG_ALL = "All languages",
    LANG_ONLY_MINE = "Only my languages",
    CTX_HIDE = "Hide (this session)",
    BTN_ACCEPT_OFFER = "Apply",
    MEMBERS_FORMAT = "%d/%d",
    BOSSES_DEFEATED = "Bosses defeated:",
    NO_RESULTS = "No matching groups or players found. Click Search to refresh.",
    LOCKDOWN_NOTICE = "Group Finder details are restricted during combat/encounters.",

    -- Applicants Tab
    INCOMING_APPLICANTS = "Incoming Applications (Your Group)",
    OUTGOING_APPLICATIONS = "My Applications & Group Offers",
    BTN_CLEAR_ALL = "Clear All",
    NO_APPLICANTS = "No incoming applications yet.",
    NO_OUTGOING = "No active applications or group offers.",
    STS_PENDING = "Pending",
    STS_INVITED = "Invited!",
    STS_DECLINED = "Declined",
    STS_DELISTED = "Delisted",
    OFFER_PREFIX = "Group Offer:",
    APPLIED_AGO = "%ds ago",
    APPLIED_MIN_AGO = "%dm ago",

    -- Listing & Settings Tab
    MY_LISTING_TITLE = "My LFG Listing",
    MODE_GROUP = "Group looking for Players",
    MODE_SOLO = "Player looking for Group",
    ROLES_NEEDED = "Roles Needed:",
    ROLES_OFFERED = "My Roles:",
    NOTE_LABEL = "Note / Comment:",
    NOTE_PLACEHOLDER = "e.g. Chill run, quest, fast clear...",
    BTN_PUBLISH_ADDON = "Publish in Simple LFG Net",
    BTN_OPEN_BLIZZ_LISTING = "Open Blizzard Listing",
    BTN_STOP_LISTING = "Stop Listing",
    BTN_BACK = "Back",
    LISTING_ACTIVE_HINT = "Your listing is live on the Simple LFG network.",
    LISTING_INACTIVE_HINT = "Publish to receive whisper-free applications with live distance.",

    SETTINGS_TITLE = "Settings",
    SET_MY_LANGUAGES = "My Languages",
    SET_PRIMARY_LANG = "Client Language:",
    SET_EXTRA_LANGS = "Also speak:",
    SET_DISTANCE_UNIT = "Distance Calculation",
    SET_TRUE_METERS = "True meters (1 yd = 0.9144 m)",
    SET_ALL_DUNGEON_LEVELS = "Show all dungeon levels (include low-level dungeons)",
    SET_WHISPER_CATCHER = "Anti-Whisper Spam (while listed)",
    CATCHER_OFF = "Off",
    CATCHER_COLLECT = "Collect in Applications tab",
    CATCHER_SUPPRESS = "Collect & hide LFG whispers in chat",
    SET_WHISPER_MODE = "Non-Addon Whisper Mode",
    WHISPER_TEMPLATE = "1-Click send template",
    WHISPER_CHATBOX = "Open chat input box",
    SET_ASK_TEMPLATE = "Whisper Template (%dungeon%, %role%, %level%, %class%, %spec%):",
    SET_NOTIFICATIONS = "Notifications",
    SET_SHOW_TOAST = "Show popup toast on new application",
    SET_PLAY_SOUND = "Play sound on new application",
    SET_SHOW_MINIMAP = "Show Minimap button",

    -- Toast & Minimap
    TOAST_NEW_APP = "New Applicant: %s",
    TOAST_NEW_OFFER = "Group Offer: %s",
    BTN_OPEN = "Open",
    MINIMAP_LEFT = "Left-click: Toggle Simple LFG Forever",
    MINIMAP_RIGHT = "Right-click: My Listing & Options",
    MINIMAP_DRAG = "Drag: Move button",
    BINDING_TOGGLE = "Toggle Simple LFG Forever",
    BINDING_APPLICANTS = "Open Applications Tab",

    -- Languages
    LANG_DE = "German",
    LANG_EN = "English",
    LANG_FR = "French",
    LANG_ES = "Spanish",
    LANG_IT = "Italian",
    LANG_PT = "Portuguese",
    LANG_RU = "Russian",
    LANG_KO = "Korean",
    LANG_ZH = "Chinese",
}

local deDE = {
    ADDON_TITLE = "Simple LFG Forever",
    SLASH_HINT = "Tippe /slfg um Simple LFG Forever zu öffnen.",

    -- Tabs
    TAB_FIND_GROUPS = "Suche Gruppe",
    TAB_FIND_PLAYERS = "Suche Spieler",
    TAB_APPLICANTS = "Bewerbungen",
    TAB_LISTING = "Mein Eintrag",
    TAB_DEVS = "Für Entwickler",
    WELCOME_TITLE = "Willkommen bei Simple LFG Forever",
    WELCOME_TEXT = [[Simple LFG Forever soll die Gruppensuche direkter und informativer machen. Mit einem kompatiblen Addon kannst du dich für eine Gruppe anmelden, ohne eine normale Flüsternachricht zu schicken. Außerdem kannst du den ungefähren Aufenthaltsort oder die Distanz zum Dungeon sowie die angegebenen Sprachen eines Spielers sehen.

    Je mehr Spieler mitmachen, desto einfacher wird die Gruppensuche für alle.

    Dieses Addon soll nicht mit anderen LFG-Projekten konkurrieren. Ich möchte lieber mit deren Entwicklern zusammenarbeiten und eine bessere, gemeinsame Schnittstelle schaffen, über die unsere Addons miteinander funktionieren.

Entwickler sind herzlich eingeladen, dabei mitzumachen. Technische Details und das aktuelle Nachrichtenformat findet ihr im Reiter "Für Entwickler".]],
    WELCOME_START = "Los geht's",
    WELCOME_DEVS = "Für Entwickler",
    DEVS_TITLE = "Addon-Kompatibilität",
    DEVS_INFO = [[|cff00d1b2Zweck|r
Bewerbungen in Simple LFG Forever werden direkt zwischen Addons übertragen. Dafür nutzt das Addon WoW-Addon-Nachrichten mit der Verteilung "WHISPER". Das ist keine normale Chat-Flüsternachricht und erzeugt keine Chatzeile. Beide Spieler müssen online sein und ein kompatibles Addon verwenden. Der native Bewerbungsablauf der Blizzard-Gruppensuche ist davon getrennt.

|cff00d1b2Aktuelles Protokoll (Implementierungsdetail)|r
Präfix: SLFGF1
Nutzlast: TYP~feld1~feld2~...
In Feldern werden %, ~ und | als %25, %7E und %7C maskiert; Zeilenumbrüche werden zu Leerzeichen. Die Nutzlast ist auf 250 Bytes begrenzt. Das Präfix kennzeichnet die aktuelle Formatfamilie, aber Pakete handeln keine Version oder Fähigkeiten aus.

|cff00d1b2Derzeit verwendete Pakete|r
P (Mesh-Präsenz): Name, Klasse, Level, Spezialisierung, Hauptsprache, weitere Sprachen, Kontinent, Welt-X/Y, Instanzkarte, Eintrag aktiv, Modus, Kategorie-ID, Aktivitäts-IDs, Rollencodes, Gruppengröße, Notiz, Account-ID, Spielstil.
APP (Bewerbung, als WHISPER-Addon-Nachricht): Name, Klasse, Level, Spezialisierung, Rollencodes, Hauptsprache, weitere Sprachen, Kontinent, Welt-X/Y, Instanzkarte, Aktivitäts-ID, Notiz.
ACK: Name des Empfängers. POS: Kontinent, Welt-X/Y, Instanzkarte. CAN: Name des Bewerbers. STS: Status (derzeit INVITED oder DECLINED).
OFR (Gruppenangebot): Anführername, Klasse, Gruppengröße, Aktivitäts-ID, Sprache, Notiz. DEL entfernt einen Eintrag; R fordert eine aktualisierte Präsenz an; P antwortet mit Präsenzdaten.

|cff00d1b2Hinweise zur Kompatibilität|r
Ein Addon kann CHAT_MSG_ADDON mit dem Präfix SLFGF1 und der Verteilung WHISPER empfangen und durch dieselbe Feldreihenfolge und Maskierung Bewerbungen anzeigen und Antworten senden. Das aktuelle Wire-Format ist noch keine stabile, versionierte öffentliche API; stimmt Änderungen vor einer Integration miteinander ab. Ignoriert fehlerhafte/unbekannte Pakete, validiert und begrenzt jedes Feld und behandelt Paketdaten niemals als vertrauenswürdig.

Addon-Nachrichten sind durch dieses Addon weder verschlüsselt noch authentifiziert. Präsenzdaten können eine stabile Account-ID, Charakterdaten, Sprache und eine ungefähre Weltposition enthalten. Kompatible Addons sollten diese Daten sparsam verarbeiten und nicht protokollieren oder weiterverbreiten.]],

    -- Header / Footer
    STATUS_NET_ONLINE = "Addon-Netz",
    STATUS_LISTED_GROUP = "Gelistet (Gruppe)",
    STATUS_LISTED_SOLO = "Gelistet (Solo)",
    STATUS_NOT_LISTED = "Nicht gelistet",
    BTN_BLIZZARD_LFG = "Blizzard LFG",
    BTN_DELIST = "Beenden",
    RESULTS_COUNT = "%d Ergebnisse",
    SEARCHING = "Suche...",

    -- Roles
    ROLE_TANK = "Tank",
    ROLE_HEALER = "Heiler",
    ROLE_DAMAGER = "DD",
    ROLE_ANY = "Alle",

    -- Search & Filters
    CATEGORY = "Kategorie",
    CATEGORY_DUNGEONS = "Dungeons",
    CATEGORY_RAIDS = "Schlachtzüge",
    ALL_ACTIVITIES = "Alle Dungeons / Aktivitäten",
    SELECT_ACTIVITY = "Dungeon / Aktivität wählen...",
    SELECT_ACTIVITY_HINT = "Wähle oben einen Dungeon oder eine Aktivität aus und klicke auf Suchen.",
    SELECT_ACTIVITY_REQUIRED = "Bitte wähle zuerst mindestens einen Dungeon oder eine Aktivität aus.",
    ACTIVITIES_SELECTED = "%d gewählt",
    PLAYSTYLE = "Spielstil",
    PLAYSTYLE_ALL = "Alle Spielstile",
    PLAYSTYLES_SELECTED = "%d Spielstile",
    PLAYSTYLE_SELECT = "Spielstil wählen (erforderlich)",
    PLAYSTYLE_LEARNING = "Lernen",
    PLAYSTYLE_RELAXED = "Entspannt",
    PLAYSTYLE_COMPETITIVE = "Kompetitiv",
    PLAYSTYLE_CARRY = "Beförderung angeboten",
    PLAYSTYLE_REQUIRED = "Wähle vor dem Veröffentlichen einen Spielstil aus.",
    SEARCH_BOX_PLACEHOLDER = "Name, Notiz, Dungeon filtern...",
    BTN_SEARCH = "Suchen",
    AUTO_REFRESH = "Automatisch aktualisieren (30 Sek.)",
    ONLY_MY_LANG = "Nur %s",
    LANG_SELECTED = "%d Sprachen",
    LANG_UNCERTAIN_TITLE = "Spracheninformation unsicher",
    LANG_UNCERTAIN_EXTERNAL = "Diese Information stammt vom Drittanbieter-Addon \"%s\" und ist möglicherweise ungenau.",
    LANG_UNCERTAIN_UNKNOWN = "Die Sprache wurde nicht in Simple LFG Forever oder einem unterstützten Drittanbieter-Addon festgelegt.",
    FILTER_STATE_INCLUDE = "wird eingeschlossen",
    FILTER_STATE_EXCLUDE = "wird ausgeschlossen",
    FILTER_STATE_NEUTRAL = "ungefiltert",
    FILTER_STATE_HINT = "Klicken zum Umschalten: %s",
    DISTANCE_ALL = "Distanz: Alle",
    DISTANCE_500 = "< 500 m",
    DISTANCE_1500 = "< 1,5 km",
    DISTANCE_3000 = "< 3 km",
    DISTANCE_5000 = "< 5 km",
    DISTANCE_CONTINENT = "Gleicher Kontinent",
    SORT_DISTANCE = "Sortierung: Distanz",
    SORT_MEMBERS = "Sortierung: Mitglieder",
    SORT_NAME = "Sortierung: Name",
    BTN_MORE_FILTERS = "Filter",
    LEVEL_MIN = "Min Lvl",
    LEVEL_MAX = "Max Lvl",
    LEVEL_MIN_SHORT = "Min",
    LEVEL_MAX_SHORT = "Max",
    FILTER_ADDON_ONLY = "Nur Addon-Nutzer",
    FILTER_NO_BOSSES = "Keine Bosse besiegt",
    FILTER_RECOMMENDED = "Empfohlen",
    FILTER_RECOMMENDED_TIP = "Filtert die Spielerliste nach den besten Empfehlungen für deine 5er-Gruppe:",
    FILTER_RECOMMENDED_TIP_ROLES = "- Blendet bereits besetzte Rollen aus (1 Tank, 1 Heiler, 3 DD)",
    FILTER_RECOMMENDED_TIP_CLASSES = "- Zeigt nur Klassen, die noch nicht in deiner Gruppe sind",
    FILTER_RECOMMENDED_TIP_DIST = "- Zeigt zuerst Spieler im Gebiet der Ini, sonst umliegende Gebiete usw.",
    REC_TIER_ZONE = "Gebiet der Ini",
    REC_TIER_NEARBY = "Umliegende Gebiete",
    REC_TIER_REGION = "Erweiterte Umgebung",
    REC_TIER_CONTINENT = "Gleicher Kontinent",
    REC_TIER_ANY = "Alle Gebiete",
    BTN_AUTOFILL_GROUP = "Gruppe auffüllen (5)",
    BTN_AUTOFILL_STOP = "Stoppen (%d/5)",
    BTN_AUTOFILL_GROUP_TIP = "Lädt automatisch passende Spieler ein, um die Gruppe schnellstmöglich auf 5 Spieler aufzufüllen:",
    BTN_AUTOFILL_GROUP_TIP_ROLES = "- Besetzt offene Rollen zuerst (Tank -> Heiler -> DD) und setzt Rollen bei Beitritt",
    BTN_AUTOFILL_GROUP_TIP_CLASSES = "- Bevorzugt fehlende Klassen (weicht bei Bedarf auf Alternativen aus)",
    BTN_AUTOFILL_GROUP_TIP_DIST = "- Bevorzugt Spieler im Gebiet der Ini, dann umliegende Gebiete",
    BTN_AUTOFILL_GROUP_TIP_NONOTE = "- Lädt nur Spieler ohne Notiz ein (vermeidet Sonderbedingungen)",
    BTN_AUTOFILL_GROUP_TIP_RETRY = "- Sucht bei Ablehnung oder nach 15 Sek. automatisch Alternativen bis 5/5",
    AUTOFILL_CHOOSE_ROLE = "Deine Rolle wählen:",
    AUTOFILL_LEVEL_LABEL = "Lvl:",
    AUTOFILL_LEVEL_TIP_TITLE = "Level-Bereich für Auffüllen",
    AUTOFILL_LEVEL_TIP = "Optionales Min-/Max-Level für Einladungen über 'Gruppe auffüllen (5)'. Leer lassen für keine Einschränkung.",
    AUTOFILL_NOT_LEADER = "Nur Gruppenanführer oder Assistenten können Spieler einladen.",
    AUTOFILL_GROUP_FULL = "Deine Gruppe hat bereits 5 Spieler.",
    AUTOFILL_COMPLETE = "Simple LFG: Gruppe ist voll (5/5)!",
    AUTOFILL_STOPPED = "Simple LFG: Auffüllen gestoppt.",
    AUTOFILL_NO_MATCH = "Keine passenden Spieler für die freien Plätze gefunden.",
    AUTOFILL_INVITED = "Simple LFG: %d Spieler eingeladen (%s).",
    BTN_RESET = "Reset",

    -- Quick Apply Bar
    MY_APPLY_ROLES = "Meine Rolle:",
    APPLY_NOTE_PLACEHOLDER = "Optionale Notiz (z.B. Gear, Exp)...",

    -- Row Badges & Actions
    BADGE_ADDON = "Simple LFG",
    BADGE_ADDON_TIP = "Nutzt Simple LFG Forever: flüsterfreie Direktbewerbung & Live-Distanz.",
    BADGE_BLIZZ = "Blizzard LFG",
    BADGE_WHISPER = "Flüster",
    DIST_INSIDE = "Im Dungeon",
    DIST_CONTINENT = "Anderer Kontinent",
    DIST_UNKNOWN = "?",
    DIST_EXACT_TIP = "Exakte GPS-Distanz zum Eingang von %s",
    DIST_APPROX_TIP = "Geschätzte Zonen-Distanz zu %s (kein Addon-Nutzer)",
    MEMBER_DISTANCES = "Distanzen der Gruppenmitglieder:",
    BTN_APPLY = "Anmelden",
    BTN_APPLIED = "Angemeldet",
    BTN_WITHDRAW = "Zurückziehen",
    BTN_WHISPER = "Flüstern",
    BTN_OFFER = "Anfragen",
    BTN_OFFERED = "Angefragt",
    BTN_INVITE = "Einladen",
    BTN_DECLINE = "Ablehnen",
    FOOTER_STATS = "|cff00ff88%d online|r mit Addon  |cff888888-  bisher gesehen: %d Nutzer (%d Chars)|r",
    NET_TOOLTIP_TITLE = "Simple LFG Forever - Addon-Netz",
    NET_TOOLTIP_CHANNEL = "Kanal: %s",
    NET_TOOLTIP_ONLINE = "Spieler online: %d",
    NET_TOOLTIP_HINT = "Hinweis: WoW trennt Addon-Kanäle nach Fraktion (Allianz/Horde) und internem Sub-Realm. Gilde & Gruppe funktionieren sub-realm-übergreifend.",
    LANG_ALL = "Alle Sprachen",
    LANG_ONLY_MINE = "Nur meine Sprachen",
    CTX_HIDE = "Ausblenden (diese Sitzung)",
    BTN_ACCEPT_OFFER = "Anmelden",
    MEMBERS_FORMAT = "%d/%d",
    BOSSES_DEFEATED = "Besiegte Bosse:",
    NO_RESULTS = "Keine passenden Gruppen oder Spieler gefunden. Klicke Suchen zum Aktualisieren.",
    LOCKDOWN_NOTICE = "Gruppensuche-Details sind im Kampf/Encounter eingeschränkt.",

    -- Applicants Tab
    INCOMING_APPLICANTS = "Eingehende Bewerbungen (Deine Gruppe)",
    OUTGOING_APPLICATIONS = "Meine Anmeldungen & Gruppen-Anfragen",
    BTN_CLEAR_ALL = "Alle leeren",
    NO_APPLICANTS = "Noch keine eingehenden Bewerbungen.",
    NO_OUTGOING = "Keine aktiven Anmeldungen oder Gruppen-Anfragen.",
    STS_PENDING = "Wartet",
    STS_INVITED = "Eingeladen!",
    STS_DECLINED = "Abgelehnt",
    STS_DELISTED = "Geschlossen",
    OFFER_PREFIX = "Gruppen-Anfrage:",
    APPLIED_AGO = "vor %ds",
    APPLIED_MIN_AGO = "vor %dm",

    -- Listing & Settings Tab
    MY_LISTING_TITLE = "Mein LFG-Eintrag",
    MODE_GROUP = "Gruppe sucht Spieler",
    MODE_SOLO = "Spieler sucht Gruppe",
    ROLES_NEEDED = "Gesuchte Rollen:",
    ROLES_OFFERED = "Meine Rollen:",
    NOTE_LABEL = "Notiz / Kommentar:",
    NOTE_PLACEHOLDER = "z.B. Entspannter Run, Quests, schneller Clear...",
    BTN_PUBLISH_ADDON = "Im Simple-LFG-Netz veröffentlichen",
    BTN_OPEN_BLIZZ_LISTING = "Blizzard-Suche öffnen",
    BTN_STOP_LISTING = "Eintrag beenden",
    BTN_BACK = "Zurück",
    LISTING_ACTIVE_HINT = "Dein Eintrag ist im Simple-LFG-Netz aktiv.",
    LISTING_INACTIVE_HINT = "Veröffentliche deinen Eintrag für flüsterfreie Bewerbungen mit Live-Distanz.",

    SETTINGS_TITLE = "Einstellungen",
    SET_MY_LANGUAGES = "Meine Sprachen",
    SET_PRIMARY_LANG = "Client-Sprache:",
    SET_EXTRA_LANGS = "Weitere Sprachen:",
    SET_DISTANCE_UNIT = "Distanz-Berechnung",
    SET_TRUE_METERS = "Echte Meter (1 yd = 0,9144 m)",
    SET_ALL_DUNGEON_LEVELS = "Alle Dungeon-Stufen anzeigen (Low-Level-Dungeons einschließen)",
    SET_WHISPER_CATCHER = "Anti-Flüster-Spam (während gelistet)",
    CATCHER_OFF = "Aus",
    CATCHER_COLLECT = "Im Bewerber-Tab sammeln",
    CATCHER_SUPPRESS = "Sammeln & LFG-Flüstern im Chat ausblenden",
    SET_WHISPER_MODE = "Flüster-Modus (ohne Addon)",
    WHISPER_TEMPLATE = "1-Klick Vorlage senden",
    WHISPER_CHATBOX = "Chat-Eingabe öffnen",
    SET_ASK_TEMPLATE = "Flüster-Vorlage (%dungeon%, %role%, %level%, %class%, %spec%):",
    SET_NOTIFICATIONS = "Benachrichtigungen",
    SET_SHOW_TOAST = "Popup-Hinweis bei neuer Bewerbung",
    SET_PLAY_SOUND = "Sound bei neuer Bewerbung",
    SET_SHOW_MINIMAP = "Minimap-Button anzeigen",

    -- Toast & Minimap
    TOAST_NEW_APP = "Neuer Bewerber: %s",
    TOAST_NEW_OFFER = "Gruppen-Anfrage: %s",
    BTN_OPEN = "Öffnen",
    MINIMAP_LEFT = "Linksklick: Simple LFG Forever öffnen/schließen",
    MINIMAP_RIGHT = "Rechtsklick: Mein Eintrag & Optionen",
    MINIMAP_DRAG = "Ziehen: Button verschieben",
    BINDING_TOGGLE = "Simple LFG Forever umschalten",
    BINDING_APPLICANTS = "Bewerbungen-Tab öffnen",

    -- Languages
    LANG_DE = "Deutsch",
    LANG_EN = "Englisch",
    LANG_FR = "Französisch",
    LANG_ES = "Spanisch",
    LANG_IT = "Italienisch",
    LANG_PT = "Portugiesisch",
    LANG_RU = "Russisch",
    LANG_KO = "Koreanisch",
    LANG_ZH = "Chinesisch",
}

local commonLocales = {
    esES = {
        ADDON_TITLE = "Simple LFG Forever",
        SLASH_HINT = "Escribe /slfg para abrir Simple LFG Forever.",
        TAB_FIND_GROUPS = "Buscar grupos", TAB_FIND_PLAYERS = "Buscar jugadores",
        TAB_APPLICANTS = "Solicitudes", TAB_LISTING = "Mi anuncio", TAB_DEVS = "Para desarrolladores",
        WELCOME_TITLE = "Te damos la bienvenida a Simple LFG Forever",
        WELCOME_TEXT = [[Simple LFG Forever quiere hacer que encontrar grupo sea más fácil y ofrecer más información. Con un addon compatible, puedes solicitar unirte a un grupo sin enviar un susurro normal. También puedes ver la ubicación aproximada o la distancia a la mazmorra y los idiomas que indica cada jugador.

Cuantos más jugadores participen, más fácil será encontrar grupo para todos.

Este addon no pretende competir con otros proyectos de búsqueda de grupo. Quiero colaborar con sus desarrolladores para crear una interfaz común mejor y hacer que nuestros addons funcionen juntos.

Invito cordialmente a los desarrolladores a participar. Encontraréis los detalles técnicos y el formato actual de mensajes en la pestaña «Para desarrolladores».]],
        WELCOME_START = "Empezar", WELCOME_DEVS = "Para desarrolladores",
        DEVS_TITLE = "Compatibilidad entre addons",
        DEVS_INFO = [[|cff00d1b2Objetivo|r
Las solicitudes se envían directamente entre addons mediante mensajes de addon de WoW con distribución "WHISPER". No es un susurro normal y no aparece en el chat. Ambos jugadores deben estar conectados y usar un addon compatible. El sistema nativo de solicitudes de Blizzard es independiente.

|cff00d1b2Protocolo actual (detalle de implementación)|r
Prefijo: SLFGF1. Formato: TIPO~campo1~campo2~... Los caracteres %, ~ y | se codifican como %25, %7E y %7C; los saltos de línea se convierten en espacios. Máximo: 250 bytes. No hay negociación de versión ni capacidades.

|cff00d1b2Paquetes|r
P: presencia, personaje, idiomas, posición, anuncio, actividad, roles, grupo y nota.
APP: solicitud; ACK: confirmación; POS: posición; CAN: cancelar; STS: estado; OFR: oferta de grupo; DEL: retirar anuncio; R: pedir presencia.

|cff00d1b2Compatibilidad y privacidad|r
Escucha CHAT_MSG_ADDON con prefijo SLFGF1 y distribución WHISPER; respeta el orden de campos y la codificación. El formato aún no es una API pública estable y versionada: coordinad cualquier cambio. Valida y limita los datos, ignora paquetes desconocidos y no confíes en su contenido.

Los mensajes no están cifrados ni autenticados. La presencia puede incluir un identificador de cuenta estable, datos del personaje, idioma y ubicación aproximada. Minimiza el tratamiento de estos datos y no los registres ni redistribuyas.]],
        STATUS_NET_ONLINE = "Red del addon", STATUS_LISTED_GROUP = "Anunciado (grupo)",
        STATUS_LISTED_SOLO = "Anunciado (solo)", STATUS_NOT_LISTED = "Sin anuncio",
        BTN_BLIZZARD_LFG = "Buscador de Blizzard", BTN_DELIST = "Retirar",
        RESULTS_COUNT = "%d resultados", SEARCHING = "Buscando...",
        ROLE_TANK = "Tanque", ROLE_HEALER = "Sanador", ROLE_DAMAGER = "Daño", ROLE_ANY = "Cualquiera",
        CATEGORY = "Categoría", CATEGORY_DUNGEONS = "Mazmorras", CATEGORY_RAIDS = "Bandas",
        ALL_ACTIVITIES = "Todas las mazmorras / actividades",
        SELECT_ACTIVITY = "Elegir mazmorra / actividad...",
        SELECT_ACTIVITY_HINT = "Elige arriba una mazmorra o actividad y pulsa Buscar.",
        SELECT_ACTIVITY_REQUIRED = "Por favor, selecciona primero al menos una mazmorra o actividad.", ACTIVITIES_SELECTED = "%d seleccionadas",
        PLAYSTYLE = "Estilo de juego", PLAYSTYLE_ALL = "Todos los estilos",
        PLAYSTYLES_SELECTED = "%d estilos", PLAYSTYLE_SELECT = "Elige un estilo (obligatorio)",
        PLAYSTYLE_LEARNING = "Aprendizaje", PLAYSTYLE_RELAXED = "Tranquilo",
        PLAYSTYLE_COMPETITIVE = "Competitivo", PLAYSTYLE_CARRY = "Se ofrece ayuda",
        PLAYSTYLE_REQUIRED = "Elige un estilo antes de publicar tu anuncio.",
        SEARCH_BOX_PLACEHOLDER = "Filtrar nombre, nota o mazmorra...", BTN_SEARCH = "Buscar",
        AUTO_REFRESH = "Actualizar automáticamente (30 s)", ONLY_MY_LANG = "Solo %s",
        LANG_ALL = "Todos los idiomas", LANG_SELECTED = "%d idiomas",
        LANG_UNCERTAIN_TITLE = "El idioma no es seguro",
        LANG_UNCERTAIN_EXTERNAL = "Esta información procede del addon externo «%s» y podría ser inexacta.",
        LANG_UNCERTAIN_UNKNOWN = "No se indicó el idioma en Simple LFG Forever ni en un addon compatible.",
        FILTER_STATE_INCLUDE = "incluido", FILTER_STATE_EXCLUDE = "excluido",
        FILTER_STATE_NEUTRAL = "sin filtro", FILTER_STATE_HINT = "Haz clic para cambiar: %s",
        DISTANCE_ALL = "Distancia: cualquiera", DISTANCE_500 = "< 500 m",
        DISTANCE_1500 = "< 1,5 km", DISTANCE_3000 = "< 3 km", DISTANCE_5000 = "< 5 km",
        DISTANCE_CONTINENT = "Mismo continente", SORT_DISTANCE = "Ordenar: distancia",
        SORT_MEMBERS = "Ordenar: miembros", SORT_NAME = "Ordenar: nombre",
        BTN_MORE_FILTERS = "Filtros", LEVEL_MIN = "Nivel mín.", LEVEL_MAX = "Nivel máx.",
        FILTER_ADDON_ONLY = "Solo usuarios del addon", FILTER_NO_BOSSES = "Sin jefes derrotados",
        BTN_RESET = "Restablecer", MY_APPLY_ROLES = "Mi rol:",
        APPLY_NOTE_PLACEHOLDER = "Nota opcional (p. ej., equipo, experiencia)...",
        BADGE_ADDON = "Simple LFG", BADGE_ADDON_TIP = "Solicitud directa sin susurro y distancia en tiempo real de Simple LFG Forever.",
        BADGE_BLIZZ = "Buscador de Blizzard", BADGE_WHISPER = "Susurro",
        DIST_INSIDE = "En la mazmorra", DIST_CONTINENT = "Otro continente", DIST_UNKNOWN = "?",
        DIST_EXACT_TIP = "Distancia GPS exacta a la entrada de %s",
        DIST_APPROX_TIP = "Distancia aproximada por zona a %s (jugador sin addon)",
        MEMBER_DISTANCES = "Distancias del grupo:", BTN_APPLY = "Solicitar",
        BTN_APPLIED = "Solicitado", BTN_WITHDRAW = "Retirar solicitud", BTN_WHISPER = "Susurrar",
        BTN_OFFER = "Aviso de invitación", BTN_OFFERED = "Aviso enviado",
        BTN_INVITE = "Invitar", BTN_DECLINE = "Rechazar",
        FOOTER_STATS = "|cff00ff88%d en línea|r con addon |cff888888- vistos: %d usuarios (%d personajes)|r",
        NET_TOOLTIP_TITLE = "Simple LFG Forever - Red de Addon",
        NET_TOOLTIP_CHANNEL = "Canal: %s",
        NET_TOOLTIP_HINT = "Nota: WoW separa los canales de addon por facción (Alianza/Horda) y subreino interno. Hermandad y grupo funcionan entre subreinos.",
        LANG_ONLY_MINE = "Solo mis idiomas", CTX_HIDE = "Ocultar (esta sesión)",
        BTN_ACCEPT_OFFER = "Solicitar", MEMBERS_FORMAT = "%d/%d",
        BOSSES_DEFEATED = "Jefes derrotados:",
        NO_RESULTS = "No se encontraron grupos ni jugadores. Pulsa Buscar para actualizar.",
        LOCKDOWN_NOTICE = "Los detalles del buscador de grupos están restringidos durante el combate.",
        INCOMING_APPLICANTS = "Solicitudes recibidas (tu grupo)",
        OUTGOING_APPLICATIONS = "Mis solicitudes y ofertas de grupo", BTN_CLEAR_ALL = "Borrar todo",
        NO_APPLICANTS = "Aún no hay solicitudes recibidas.",
        NO_OUTGOING = "No hay solicitudes ni ofertas activas.", STS_PENDING = "Pendiente",
        STS_INVITED = "¡Invitado!", STS_DECLINED = "Rechazado", STS_DELISTED = "Retirado",
        OFFER_PREFIX = "Oferta de grupo:", APPLIED_AGO = "hace %ds", APPLIED_MIN_AGO = "hace %dm",
        MY_LISTING_TITLE = "Mi anuncio de grupo", MODE_GROUP = "Grupo busca jugadores",
        MODE_SOLO = "Jugador busca grupo", ROLES_NEEDED = "Roles necesarios:",
        ROLES_OFFERED = "Mis roles:", NOTE_LABEL = "Nota / comentario:",
        NOTE_PLACEHOLDER = "p. ej., grupo tranquilo, misiones, limpieza rápida...",
        BTN_PUBLISH_ADDON = "Publicar en Simple LFG", BTN_OPEN_BLIZZ_LISTING = "Abrir anuncio de Blizzard",
        BTN_STOP_LISTING = "Retirar anuncio", BTN_BACK = "Atrás",
        LISTING_ACTIVE_HINT = "Tu anuncio está activo en la red Simple LFG.",
        LISTING_INACTIVE_HINT = "Publica para recibir solicitudes sin susurros y con distancia en tiempo real.",
        SETTINGS_TITLE = "Opciones", SET_MY_LANGUAGES = "Mis idiomas",
        SET_PRIMARY_LANG = "Idioma del cliente:", SET_EXTRA_LANGS = "También hablo:",
        SET_DISTANCE_UNIT = "Cálculo de distancia", SET_TRUE_METERS = "Metros reales (1 yd = 0,9144 m)",
        SET_ALL_DUNGEON_LEVELS = "Mostrar todos los niveles de mazmorra",
        SET_WHISPER_CATCHER = "Anti-spam de susurros (con anuncio activo)",
        CATCHER_OFF = "Desactivado", CATCHER_COLLECT = "Recopilar en Solicitudes",
        CATCHER_SUPPRESS = "Recopilar y ocultar susurros de búsqueda en el chat",
        SET_WHISPER_MODE = "Modo de susurro (sin addon)", WHISPER_TEMPLATE = "Enviar plantilla con un clic",
        WHISPER_CHATBOX = "Abrir el cuadro de chat",
        SET_ASK_TEMPLATE = "Plantilla de susurro (%dungeon%, %role%, %level%, %class%, %spec%):",
        SET_NOTIFICATIONS = "Notificaciones", SET_SHOW_TOAST = "Aviso emergente al recibir una solicitud",
        SET_PLAY_SOUND = "Reproducir sonido al recibir una solicitud", SET_SHOW_MINIMAP = "Mostrar botón del minimapa",
        TOAST_NEW_APP = "Nuevo solicitante: %s", TOAST_NEW_OFFER = "Oferta de grupo: %s",
        BTN_OPEN = "Abrir", MINIMAP_LEFT = "Clic izquierdo: mostrar/ocultar Simple LFG Forever",
        MINIMAP_RIGHT = "Clic derecho: mi anuncio y opciones", MINIMAP_DRAG = "Arrastrar: mover el botón",
        BINDING_TOGGLE = "Mostrar/ocultar Simple LFG Forever", BINDING_APPLICANTS = "Abrir pestaña de solicitudes",
        LANG_DE = "Alemán", LANG_EN = "Inglés", LANG_FR = "Francés", LANG_ES = "Español",
        LANG_IT = "Italiano", LANG_PT = "Portugués", LANG_RU = "Ruso", LANG_KO = "Coreano",
        LANG_ZH = "Chino",
    },
    esMX = {},
    frFR = {
        ADDON_TITLE = "Simple LFG Forever",
        SLASH_HINT = "Tapez /slfg pour ouvrir Simple LFG Forever.",
        TAB_FIND_GROUPS = "Chercher un groupe", TAB_FIND_PLAYERS = "Chercher des joueurs",
        TAB_APPLICANTS = "Candidatures", TAB_LISTING = "Mon annonce", TAB_DEVS = "Pour les développeurs",
        WELCOME_TITLE = "Bienvenue dans Simple LFG Forever",
        WELCOME_TEXT = [[Simple LFG Forever veut rendre la recherche de groupe plus directe et informative. Avec un addon compatible, vous pouvez postuler sans envoyer de message privé classique. Vous pouvez aussi voir la position approximative ou la distance du joueur au donjon, ainsi que les langues qu'il a indiquées.

Plus il y a de joueurs, plus il devient facile pour tout le monde de trouver un groupe.

Cet addon n'a pas vocation à concurrencer les autres projets LFG. Je souhaite plutôt collaborer avec leurs développeurs pour créer une meilleure interface commune et faire fonctionner nos addons ensemble.

Les développeurs sont chaleureusement invités à participer. Les détails techniques et le format actuel des messages sont disponibles dans l'onglet « Pour les développeurs ».]],
        WELCOME_START = "Commencer", WELCOME_DEVS = "Pour les développeurs",
        DEVS_TITLE = "Interopérabilité des addons",
        DEVS_INFO = [[|cff00d1b2Objectif|r
Les candidatures sont échangées directement entre addons via les messages d'addon WoW distribués en "WHISPER". Il ne s'agit pas d'un message privé normal et aucune ligne n'apparaît dans le chat. Les deux joueurs doivent être en ligne et utiliser un addon compatible. Le système de candidature LFG natif de Blizzard est indépendant.

|cff00d1b2Protocole actuel (détail d'implémentation)|r
Préfixe : SLFGF1. Format : TYPE~champ1~champ2~... Les caractères %, ~ et | sont échappés en %25, %7E et %7C ; les retours à la ligne deviennent des espaces. Taille maximale : 250 octets. Il n'y a pas de négociation de version ou de capacités.

|cff00d1b2Paquets|r
P : présence ; APP : candidature ; ACK : accusé de réception ; POS : position ; CAN : annulation ; STS : statut ; OFR : offre de groupe ; DEL : retrait d'annonce ; R : demande de présence.

|cff00d1b2Compatibilité et confidentialité|r
Écoutez CHAT_MSG_ADDON avec le préfixe SLFGF1 et la distribution WHISPER, puis respectez l'ordre des champs et leur échappement. Le format actuel n'est pas encore une API publique stable et versionnée : coordonnez tout changement. Validez et limitez les champs, ignorez les paquets inconnus et ne faites pas confiance à leur contenu.

Les messages ne sont ni chiffrés ni authentifiés. La présence peut inclure un identifiant de compte stable, des données de personnage, la langue et une position approximative. Limitez le traitement de ces données et ne les journalisez ni ne les redistribuez.]],
        STATUS_NET_ONLINE = "Réseau de l'addon", STATUS_LISTED_GROUP = "Publié (groupe)",
        STATUS_LISTED_SOLO = "Publié (solo)", STATUS_NOT_LISTED = "Non publié",
        BTN_BLIZZARD_LFG = "LFG Blizzard", BTN_DELIST = "Retirer",
        RESULTS_COUNT = "%d résultats", SEARCHING = "Recherche...",
        ROLE_TANK = "Tank", ROLE_HEALER = "Soigneur", ROLE_DAMAGER = "DPS", ROLE_ANY = "Tous",
        CATEGORY = "Catégorie", CATEGORY_DUNGEONS = "Donjons", CATEGORY_RAIDS = "Raids",
        ALL_ACTIVITIES = "Tous les donjons / activités",
        SELECT_ACTIVITY = "Choisir un donjon / une activité...",
        SELECT_ACTIVITY_HINT = "Choisissez un donjon ou une activité ci-dessus puis cliquez sur Rechercher.",
        SELECT_ACTIVITY_REQUIRED = "Veuillez d'abord sélectionner au moins un donjon ou une activité.", ACTIVITIES_SELECTED = "%d sélectionnés",
        PLAYSTYLE = "Style de jeu", PLAYSTYLE_ALL = "Tous les styles",
        PLAYSTYLES_SELECTED = "%d styles", PLAYSTYLE_SELECT = "Choisissez un style (obligatoire)",
        PLAYSTYLE_LEARNING = "Apprentissage", PLAYSTYLE_RELAXED = "Détendu",
        PLAYSTYLE_COMPETITIVE = "Compétitif", PLAYSTYLE_CARRY = "Portage proposé",
        PLAYSTYLE_REQUIRED = "Choisissez un style avant de publier votre annonce.",
        SEARCH_BOX_PLACEHOLDER = "Filtrer nom, note, donjon...", BTN_SEARCH = "Rechercher",
        AUTO_REFRESH = "Actualisation auto (30 s)", ONLY_MY_LANG = "Uniquement %s",
        LANG_ALL = "Toutes les langues", LANG_SELECTED = "%d langues",
        LANG_UNCERTAIN_TITLE = "Langue incertaine",
        LANG_UNCERTAIN_EXTERNAL = "Cette information vient de l'addon tiers « %s » et peut être inexacte.",
        LANG_UNCERTAIN_UNKNOWN = "La langue n'a pas été définie dans Simple LFG Forever ou un addon compatible.",
        FILTER_STATE_INCLUDE = "inclus", FILTER_STATE_EXCLUDE = "exclu", FILTER_STATE_NEUTRAL = "sans filtre",
        FILTER_STATE_HINT = "Cliquer pour changer : %s", DISTANCE_ALL = "Distance : toutes",
        DISTANCE_500 = "< 500 m", DISTANCE_1500 = "< 1,5 km", DISTANCE_3000 = "< 3 km",
        DISTANCE_5000 = "< 5 km", DISTANCE_CONTINENT = "Même continent",
        SORT_DISTANCE = "Tri : distance", SORT_MEMBERS = "Tri : membres", SORT_NAME = "Tri : nom",
        BTN_MORE_FILTERS = "Filtres", LEVEL_MIN = "Niv. min.", LEVEL_MAX = "Niv. max.",
        FILTER_ADDON_ONLY = "Utilisateurs de l'addon uniquement",
        FILTER_NO_BOSSES = "Aucun boss vaincu", BTN_RESET = "Réinitialiser",
        MY_APPLY_ROLES = "Mon rôle :", APPLY_NOTE_PLACEHOLDER = "Note facultative (équipement, expérience...)",
        BADGE_ADDON = "Simple LFG", BADGE_ADDON_TIP = "Candidature directe sans message privé et distance en direct.",
        BADGE_BLIZZ = "LFG Blizzard", BADGE_WHISPER = "Message privé",
        DIST_INSIDE = "Dans le donjon", DIST_CONTINENT = "Autre continent", DIST_UNKNOWN = "?",
        DIST_EXACT_TIP = "Distance GPS exacte jusqu'à l'entrée de %s",
        DIST_APPROX_TIP = "Distance approximative par zone jusqu'à %s (sans addon)",
        MEMBER_DISTANCES = "Distances des membres :", BTN_APPLY = "Postuler",
        BTN_APPLIED = "Candidature envoyée", BTN_WITHDRAW = "Retirer", BTN_WHISPER = "Chuchoter",
        BTN_OFFER = "Proposition d'invitation", BTN_OFFERED = "Proposition envoyée",
        BTN_INVITE = "Inviter", BTN_DECLINE = "Refuser",
        FOOTER_STATS = "|cff00ff88%d en ligne|r avec l'addon |cff888888- vus : %d joueurs (%d personnages)|r",
        NET_TOOLTIP_TITLE = "Simple LFG Forever - Réseau Addon",
        NET_TOOLTIP_CHANNEL = "Canal : %s",
        NET_TOOLTIP_HINT = "Note : WoW sépare les canaux d'addon par faction (Alliance/Horde) et sous-royaume interne. Guilde et groupe fonctionnent entre sous-royaumes.",
        LANG_ONLY_MINE = "Uniquement mes langues", CTX_HIDE = "Masquer (cette session)",
        BTN_ACCEPT_OFFER = "Postuler", MEMBERS_FORMAT = "%d/%d", BOSSES_DEFEATED = "Boss vaincus :",
        NO_RESULTS = "Aucun groupe ou joueur trouvé. Cliquez sur Rechercher pour actualiser.",
        LOCKDOWN_NOTICE = "Les détails du LFG sont limités pendant un combat.",
        INCOMING_APPLICANTS = "Candidatures reçues (votre groupe)",
        OUTGOING_APPLICATIONS = "Mes candidatures et offres de groupe", BTN_CLEAR_ALL = "Tout effacer",
        NO_APPLICANTS = "Aucune candidature reçue pour le moment.",
        NO_OUTGOING = "Aucune candidature ou offre active.", STS_PENDING = "En attente",
        STS_INVITED = "Invité !", STS_DECLINED = "Refusé", STS_DELISTED = "Retiré",
        OFFER_PREFIX = "Offre de groupe :", APPLIED_AGO = "il y a %ds", APPLIED_MIN_AGO = "il y a %dm",
        MY_LISTING_TITLE = "Mon annonce LFG", MODE_GROUP = "Groupe cherche joueurs",
        MODE_SOLO = "Joueur cherche groupe", ROLES_NEEDED = "Rôles recherchés :",
        ROLES_OFFERED = "Mes rôles :", NOTE_LABEL = "Note / commentaire :",
        NOTE_PLACEHOLDER = "Ex. sortie tranquille, quêtes, nettoyage rapide...",
        BTN_PUBLISH_ADDON = "Publier sur Simple LFG", BTN_OPEN_BLIZZ_LISTING = "Ouvrir l'annonce Blizzard",
        BTN_STOP_LISTING = "Retirer l'annonce", BTN_BACK = "Retour",
        LISTING_ACTIVE_HINT = "Votre annonce est active sur le réseau Simple LFG.",
        LISTING_INACTIVE_HINT = "Publiez pour recevoir des candidatures sans message privé et avec distance en direct.",
        SETTINGS_TITLE = "Options", SET_MY_LANGUAGES = "Mes langues",
        SET_PRIMARY_LANG = "Langue du client :", SET_EXTRA_LANGS = "Je parle aussi :",
        SET_DISTANCE_UNIT = "Calcul de la distance", SET_TRUE_METERS = "Mètres réels (1 yd = 0,9144 m)",
        SET_ALL_DUNGEON_LEVELS = "Afficher tous les niveaux de donjon",
        SET_WHISPER_CATCHER = "Anti-spam des messages privés (annonce active)",
        CATCHER_OFF = "Désactivé", CATCHER_COLLECT = "Collecter dans Candidatures",
        CATCHER_SUPPRESS = "Collecter et masquer les messages LFG dans le chat",
        SET_WHISPER_MODE = "Mode message privé (sans addon)", WHISPER_TEMPLATE = "Envoyer le modèle en un clic",
        WHISPER_CHATBOX = "Ouvrir la saisie du chat",
        SET_ASK_TEMPLATE = "Modèle (%dungeon%, %role%, %level%, %class%, %spec%) :",
        SET_NOTIFICATIONS = "Notifications", SET_SHOW_TOAST = "Afficher une alerte à chaque candidature",
        SET_PLAY_SOUND = "Jouer un son à chaque candidature", SET_SHOW_MINIMAP = "Afficher le bouton de la minicarte",
        TOAST_NEW_APP = "Nouvelle candidature : %s", TOAST_NEW_OFFER = "Offre de groupe : %s",
        BTN_OPEN = "Ouvrir", MINIMAP_LEFT = "Clic gauche : afficher/masquer Simple LFG Forever",
        MINIMAP_RIGHT = "Clic droit : mon annonce et options", MINIMAP_DRAG = "Glisser : déplacer le bouton",
        BINDING_TOGGLE = "Afficher/masquer Simple LFG Forever", BINDING_APPLICANTS = "Ouvrir les candidatures",
        LANG_DE = "Allemand", LANG_EN = "Anglais", LANG_FR = "Français", LANG_ES = "Espagnol",
        LANG_IT = "Italien", LANG_PT = "Portugais", LANG_RU = "Russe", LANG_KO = "Coréen",
        LANG_ZH = "Chinois",
    },
    itIT = {
        TAB_FIND_GROUPS = "Cerca gruppi", TAB_FIND_PLAYERS = "Cerca giocatori",
        TAB_APPLICANTS = "Candidature", TAB_LISTING = "Il mio annuncio", TAB_DEVS = "Per sviluppatori",
        WELCOME_TITLE = "Benvenuto in Simple LFG Forever",
        WELCOME_TEXT = [[Simple LFG Forever vuole rendere la ricerca dei gruppi più semplice e informativa. Con un addon compatibile puoi candidarti senza inviare un normale sussurro. Puoi anche vedere la posizione approssimativa o la distanza dal dungeon e le lingue indicate dal giocatore.

Più giocatori partecipano, più sarà facile trovare un gruppo per tutti.

Questo addon non vuole competere con gli altri progetti LFG. Vorrei collaborare con i loro sviluppatori per creare una migliore interfaccia comune e far lavorare insieme i nostri addon.

Gli sviluppatori sono invitati a partecipare. I dettagli tecnici e il formato attuale dei messaggi sono nella scheda «Per sviluppatori».]],
        WELCOME_START = "Inizia", WELCOME_DEVS = "Per sviluppatori",
        DEVS_TITLE = "Interoperabilità degli addon",
        DEVS_INFO = [[|cff00d1b2Scopo|r
Le candidature vengono scambiate direttamente tra addon tramite messaggi addon di WoW con distribuzione "WHISPER". Non è un normale sussurro e non appare in chat. Entrambi i giocatori devono essere online e usare un addon compatibile. Il flusso di candidatura LFG nativo di Blizzard è separato.

|cff00d1b2Protocollo attuale (dettaglio di implementazione)|r
Prefisso: SLFGF1. Formato: TIPO~campo1~campo2~... I caratteri %, ~ e | vengono codificati come %25, %7E e %7C; le interruzioni di riga diventano spazi. Massimo 250 byte. Non c'è negoziazione di versione o capacità.

|cff00d1b2Compatibilità e privacy|r
Ascolta CHAT_MSG_ADDON con prefisso SLFGF1 e distribuzione WHISPER; rispetta ordine e codifica dei campi. Il formato non è ancora una API pubblica stabile e versionata: coordina ogni modifica. Convalida e limita i campi, ignora pacchetti sconosciuti e non fidarti dei contenuti.

I messaggi non sono cifrati né autenticati. La presenza può includere un identificatore stabile dell'account, dati del personaggio, lingua e posizione approssimativa. Riduci al minimo il trattamento di questi dati; non registrarli né ridistribuirli.]],
        STATUS_NET_ONLINE = "Rete addon", STATUS_LISTED_GROUP = "Pubblicato (gruppo)",
        STATUS_LISTED_SOLO = "Pubblicato (solo)", STATUS_NOT_LISTED = "Non pubblicato",
        BTN_BLIZZARD_LFG = "LFG Blizzard", BTN_DELIST = "Rimuovi", RESULTS_COUNT = "%d risultati",
        SEARCHING = "Ricerca...", ROLE_TANK = "Difensore", ROLE_HEALER = "Guaritore",
        ROLE_DAMAGER = "DPS", ROLE_ANY = "Qualsiasi", CATEGORY = "Categoria",
        CATEGORY_DUNGEONS = "Spedizioni", CATEGORY_RAIDS = "Incursioni",
        ALL_ACTIVITIES = "Tutte le spedizioni / attività", ACTIVITIES_SELECTED = "%d selezionate",
        PLAYSTYLE = "Stile di gioco", PLAYSTYLE_ALL = "Tutti gli stili",
        PLAYSTYLES_SELECTED = "%d stili", PLAYSTYLE_SELECT = "Scegli uno stile (obbligatorio)",
        PLAYSTYLE_LEARNING = "Apprendimento", PLAYSTYLE_RELAXED = "Tranquillo",
        PLAYSTYLE_COMPETITIVE = "Competitivo", PLAYSTYLE_CARRY = "Aiuto offerto",
        PLAYSTYLE_REQUIRED = "Scegli uno stile prima di pubblicare l'annuncio.",
        SEARCH_BOX_PLACEHOLDER = "Filtra nome, nota, spedizione...", BTN_SEARCH = "Cerca",
        AUTO_REFRESH = "Aggiornamento automatico (30 s)", ONLY_MY_LANG = "Solo %s",
        LANG_ALL = "Tutte le lingue", LANG_SELECTED = "%d lingue",
        FILTER_STATE_INCLUDE = "incluso", FILTER_STATE_EXCLUDE = "escluso",
        FILTER_STATE_NEUTRAL = "nessun filtro", FILTER_STATE_HINT = "Clicca per cambiare: %s",
        BTN_MORE_FILTERS = "Filtri", LEVEL_MIN = "Liv. min.", LEVEL_MAX = "Liv. max.",
        BTN_RESET = "Reimposta", MY_APPLY_ROLES = "Il mio ruolo:",
        APPLY_NOTE_PLACEHOLDER = "Nota facoltativa (equipaggiamento, esperienza...)",
        BADGE_ADDON = "Simple LFG", BADGE_BLIZZ = "LFG Blizzard", BADGE_WHISPER = "Sussurro",
        DIST_INSIDE = "Nel dungeon", DIST_CONTINENT = "Altro continente", DIST_UNKNOWN = "?",
        MEMBER_DISTANCES = "Distanza dei membri:", BTN_APPLY = "Candidati",
        BTN_APPLIED = "Candidato", BTN_WITHDRAW = "Ritira", BTN_WHISPER = "Sussurra",
        BTN_INVITE = "Invita", BTN_DECLINE = "Rifiuta", LANG_ONLY_MINE = "Solo le mie lingue",
        BTN_ACCEPT_OFFER = "Candidati", BOSSES_DEFEATED = "Boss sconfitti:",
        NO_RESULTS = "Nessun gruppo o giocatore trovato. Premi Cerca per aggiornare.",
        INCOMING_APPLICANTS = "Candidature in arrivo (il tuo gruppo)",
        OUTGOING_APPLICATIONS = "Le mie candidature e offerte di gruppo",
        BTN_CLEAR_ALL = "Cancella tutto", NO_APPLICANTS = "Nessuna candidatura in arrivo.",
        NO_OUTGOING = "Nessuna candidatura o offerta attiva.", STS_PENDING = "In attesa",
        STS_INVITED = "Invitato!", STS_DECLINED = "Rifiutato", STS_DELISTED = "Rimosso",
        OFFER_PREFIX = "Offerta di gruppo:", MY_LISTING_TITLE = "Il mio annuncio LFG",
        MODE_GROUP = "Gruppo cerca giocatori", MODE_SOLO = "Giocatore cerca gruppo",
        ROLES_NEEDED = "Ruoli richiesti:", ROLES_OFFERED = "I miei ruoli:",
        NOTE_LABEL = "Nota / commento:", BTN_PUBLISH_ADDON = "Pubblica su Simple LFG",
        BTN_OPEN_BLIZZ_LISTING = "Apri annuncio Blizzard", BTN_STOP_LISTING = "Interrompi annuncio",
        BTN_BACK = "Indietro", SETTINGS_TITLE = "Impostazioni",
        SET_MY_LANGUAGES = "Le mie lingue", SET_PRIMARY_LANG = "Lingua client:",
        SET_EXTRA_LANGS = "Parlo anche:", SET_DISTANCE_UNIT = "Calcolo distanza",
        SET_TRUE_METERS = "Metri reali (1 yd = 0,9144 m)",
        SET_NOTIFICATIONS = "Notifiche", BTN_OPEN = "Apri",
        LANG_DE = "Tedesco", LANG_EN = "Inglese", LANG_FR = "Francese", LANG_ES = "Spagnolo",
        LANG_IT = "Italiano", LANG_PT = "Portoghese", LANG_RU = "Russo", LANG_KO = "Coreano",
        LANG_ZH = "Cinese",
    },
    ptBR = {
        TAB_FIND_GROUPS = "Buscar grupos", TAB_FIND_PLAYERS = "Buscar jogadores",
        TAB_APPLICANTS = "Inscrições", TAB_LISTING = "Meu anúncio", TAB_DEVS = "Para desenvolvedores",
        WELCOME_TITLE = "Boas-vindas ao Simple LFG Forever",
        WELCOME_TEXT = [[O Simple LFG Forever quer tornar a busca por grupos mais direta e informativa. Com um addon compatível, você pode se candidatar sem enviar um sussurro normal. Também é possível ver a localização aproximada ou a distância até a masmorra e os idiomas informados pelo jogador.

Quanto mais jogadores participarem, mais fácil será para todos encontrarem um grupo.

Este addon não pretende competir com outros projetos de LFG. Quero colaborar com seus desenvolvedores para criar uma interface compartilhada melhor e fazer nossos addons trabalharem juntos.

Desenvolvedores são muito bem-vindos para participar. Os detalhes técnicos e o formato atual das mensagens estão na aba «Para desenvolvedores».]],
        WELCOME_START = "Começar", WELCOME_DEVS = "Para desenvolvedores",
        DEVS_TITLE = "Interoperabilidade entre addons",
        DEVS_INFO = [[|cff00d1b2Objetivo|r
As candidaturas são trocadas diretamente entre addons por mensagens de addon do WoW com distribuição "WHISPER". Não é um sussurro comum e não aparece no chat. Ambos os jogadores precisam estar online e usar um addon compatível. O fluxo nativo de candidaturas LFG da Blizzard é independente.

|cff00d1b2Protocolo atual (detalhe de implementação)|r
Prefixo: SLFGF1. Formato: TIPO~campo1~campo2~... Os caracteres %, ~ e | são codificados como %25, %7E e %7C; quebras de linha viram espaços. Limite de 250 bytes. Não há negociação de versão ou capacidades.

|cff00d1b2Compatibilidade e privacidade|r
Escute CHAT_MSG_ADDON com o prefixo SLFGF1 e distribuição WHISPER; respeite a ordem e a codificação dos campos. O formato ainda não é uma API pública estável e versionada: coordene mudanças. Valide e limite os campos, ignore pacotes desconhecidos e não confie no conteúdo.

As mensagens não são criptografadas nem autenticadas. A presença pode incluir um identificador estável da conta, dados do personagem, idioma e localização aproximada. Minimize o tratamento desses dados e não os registre nem redistribua.]],
        STATUS_NET_ONLINE = "Rede do addon", STATUS_LISTED_GROUP = "Anunciado (grupo)",
        STATUS_LISTED_SOLO = "Anunciado (solo)", STATUS_NOT_LISTED = "Não anunciado",
        BTN_BLIZZARD_LFG = "LFG da Blizzard", BTN_DELIST = "Remover",
        RESULTS_COUNT = "%d resultados", SEARCHING = "Buscando...",
        ROLE_TANK = "Tanque", ROLE_HEALER = "Curador", ROLE_DAMAGER = "Dano", ROLE_ANY = "Qualquer",
        CATEGORY = "Categoria", CATEGORY_DUNGEONS = "Masmorras", CATEGORY_RAIDS = "Raides",
        ALL_ACTIVITIES = "Todas as masmorras / atividades", ACTIVITIES_SELECTED = "%d selecionadas",
        PLAYSTYLE = "Estilo de jogo", PLAYSTYLE_ALL = "Todos os estilos",
        PLAYSTYLES_SELECTED = "%d estilos", PLAYSTYLE_SELECT = "Escolha um estilo (obrigatório)",
        PLAYSTYLE_LEARNING = "Aprendizado", PLAYSTYLE_RELAXED = "Tranquilo",
        PLAYSTYLE_COMPETITIVE = "Competitivo", PLAYSTYLE_CARRY = "Ajuda oferecida",
        PLAYSTYLE_REQUIRED = "Escolha um estilo antes de publicar seu anúncio.",
        SEARCH_BOX_PLACEHOLDER = "Filtrar nome, nota ou masmorra...", BTN_SEARCH = "Buscar",
        AUTO_REFRESH = "Atualização automática (30 s)", ONLY_MY_LANG = "Somente %s",
        LANG_ALL = "Todos os idiomas", LANG_SELECTED = "%d idiomas",
        FILTER_STATE_INCLUDE = "incluído", FILTER_STATE_EXCLUDE = "excluído",
        FILTER_STATE_NEUTRAL = "sem filtro", FILTER_STATE_HINT = "Clique para alternar: %s",
        BTN_MORE_FILTERS = "Filtros", LEVEL_MIN = "Nível mín.", LEVEL_MAX = "Nível máx.",
        BTN_RESET = "Redefinir", MY_APPLY_ROLES = "Meu papel:",
        APPLY_NOTE_PLACEHOLDER = "Nota opcional (equipamento, experiência...)",
        BADGE_ADDON = "Simple LFG", BADGE_BLIZZ = "LFG da Blizzard", BADGE_WHISPER = "Sussurro",
        DIST_INSIDE = "Na masmorra", DIST_CONTINENT = "Outro continente", DIST_UNKNOWN = "?",
        MEMBER_DISTANCES = "Distância dos membros:", BTN_APPLY = "Candidatar-se",
        BTN_APPLIED = "Candidatado", BTN_WITHDRAW = "Retirar candidatura", BTN_WHISPER = "Sussurrar",
        BTN_INVITE = "Convidar", BTN_DECLINE = "Recusar", LANG_ONLY_MINE = "Somente meus idiomas",
        BTN_ACCEPT_OFFER = "Candidatar-se", BOSSES_DEFEATED = "Chefes derrotados:",
        NO_RESULTS = "Nenhum grupo ou jogador encontrado. Clique em Buscar para atualizar.",
        INCOMING_APPLICANTS = "Candidaturas recebidas (seu grupo)",
        OUTGOING_APPLICATIONS = "Minhas candidaturas e ofertas de grupo",
        BTN_CLEAR_ALL = "Limpar tudo", NO_APPLICANTS = "Nenhuma candidatura recebida ainda.",
        NO_OUTGOING = "Nenhuma candidatura ou oferta ativa.", STS_PENDING = "Pendente",
        STS_INVITED = "Convidado!", STS_DECLINED = "Recusado", STS_DELISTED = "Removido",
        OFFER_PREFIX = "Oferta de grupo:", MY_LISTING_TITLE = "Meu anúncio LFG",
        MODE_GROUP = "Grupo procura jogadores", MODE_SOLO = "Jogador procura grupo",
        ROLES_NEEDED = "Funções necessárias:", ROLES_OFFERED = "Minhas funções:",
        NOTE_LABEL = "Nota / comentário:", BTN_PUBLISH_ADDON = "Publicar na rede Simple LFG",
        BTN_OPEN_BLIZZ_LISTING = "Abrir anúncio da Blizzard", BTN_STOP_LISTING = "Parar anúncio",
        BTN_BACK = "Voltar", SETTINGS_TITLE = "Configurações",
        SET_MY_LANGUAGES = "Meus idiomas", SET_PRIMARY_LANG = "Idioma do cliente:",
        SET_EXTRA_LANGS = "Também falo:", SET_DISTANCE_UNIT = "Cálculo de distância",
        SET_TRUE_METERS = "Metros reais (1 yd = 0,9144 m)",
        SET_NOTIFICATIONS = "Notificações", BTN_OPEN = "Abrir",
        LANG_DE = "Alemão", LANG_EN = "Inglês", LANG_FR = "Francês", LANG_ES = "Espanhol",
        LANG_IT = "Italiano", LANG_PT = "Português", LANG_RU = "Russo", LANG_KO = "Coreano",
        LANG_ZH = "Chinês",
    },
    ruRU = {
        TAB_FIND_GROUPS = "Поиск групп", TAB_FIND_PLAYERS = "Поиск игроков",
        TAB_APPLICANTS = "Заявки", TAB_LISTING = "Моё объявление", TAB_DEVS = "Разработчикам",
        WELCOME_TITLE = "Добро пожаловать в Simple LFG Forever",
        WELCOME_TEXT = [[Simple LFG Forever делает поиск группы удобнее и информативнее. С совместимым аддоном можно подать заявку без обычного шёпота. Также можно увидеть примерное местоположение игрока или расстояние до подземелья и указанные им языки.

Чем больше игроков участвует, тем проще каждому найти группу.

Аддон не стремится конкурировать с другими проектами LFG. Я хочу сотрудничать с их разработчиками, чтобы создать общий удобный интерфейс и обеспечить совместную работу аддонов.

Приглашаю разработчиков присоединиться. Технические сведения и текущий формат сообщений находятся на вкладке «Разработчикам».]],
        WELCOME_START = "Начать", WELCOME_DEVS = "Разработчикам",
        DEVS_TITLE = "Совместимость аддонов",
        DEVS_INFO = [[|cff00d1b2Назначение|r
Заявки передаются напрямую между аддонами сообщениями WoW с типом доставки "WHISPER". Это не обычный шёпот и сообщение не появляется в чате. Оба игрока должны быть в сети и использовать совместимый аддон. Нативная система заявок Blizzard работает отдельно.

|cff00d1b2Текущий протокол (деталь реализации)|r
Префикс: SLFGF1. Формат: ТИП~поле1~поле2~... Символы %, ~ и | кодируются как %25, %7E и %7C; переносы строк заменяются пробелами. Ограничение — 250 байт. Согласования версий и возможностей нет.

|cff00d1b2Совместимость и конфиденциальность|r
Слушайте CHAT_MSG_ADDON с префиксом SLFGF1 и типом WHISPER; соблюдайте порядок полей и кодирование. Формат пока не является стабильным версионируемым публичным API — согласуйте изменения заранее. Проверяйте и ограничивайте поля, игнорируйте неизвестные пакеты и не доверяйте их содержимому.

Сообщения не шифруются и не аутентифицируются. Данные присутствия могут включать постоянный идентификатор аккаунта, сведения о персонаже, язык и примерное местоположение. Минимизируйте обработку этих данных, не записывайте их в журналы и не распространяйте.]],
        STATUS_NET_ONLINE = "Сеть аддона", STATUS_LISTED_GROUP = "Опубликовано (группа)",
        STATUS_LISTED_SOLO = "Опубликовано (игрок)", STATUS_NOT_LISTED = "Не опубликовано",
        BTN_BLIZZARD_LFG = "Поиск Blizzard", BTN_DELIST = "Снять объявление",
        RESULTS_COUNT = "Результатов: %d", SEARCHING = "Поиск...",
        ROLE_TANK = "Танк", ROLE_HEALER = "Лекарь", ROLE_DAMAGER = "Урон", ROLE_ANY = "Любая",
        CATEGORY = "Категория", CATEGORY_DUNGEONS = "Подземелья", CATEGORY_RAIDS = "Рейды",
        ALL_ACTIVITIES = "Все подземелья / активности", ACTIVITIES_SELECTED = "Выбрано: %d",
        PLAYSTYLE = "Стиль игры", PLAYSTYLE_ALL = "Все стили",
        PLAYSTYLES_SELECTED = "Стилей: %d", PLAYSTYLE_SELECT = "Выберите стиль (обязательно)",
        PLAYSTYLE_LEARNING = "Обучение", PLAYSTYLE_RELAXED = "Спокойно",
        PLAYSTYLE_COMPETITIVE = "Соревнование", PLAYSTYLE_CARRY = "Помощь",
        PLAYSTYLE_REQUIRED = "Выберите стиль игры перед публикацией объявления.",
        SEARCH_BOX_PLACEHOLDER = "Фильтр по имени, заметке, подземелью...", BTN_SEARCH = "Искать",
        AUTO_REFRESH = "Автообновление (30 сек.)", ONLY_MY_LANG = "Только %s",
        LANG_ALL = "Все языки", LANG_SELECTED = "Языков: %d",
        FILTER_STATE_INCLUDE = "включено", FILTER_STATE_EXCLUDE = "исключено",
        FILTER_STATE_NEUTRAL = "без фильтра", FILTER_STATE_HINT = "Нажмите, чтобы изменить: %s",
        BTN_MORE_FILTERS = "Фильтры", LEVEL_MIN = "Мин. ур.", LEVEL_MAX = "Макс. ур.",
        BTN_RESET = "Сбросить", MY_APPLY_ROLES = "Моя роль:",
        APPLY_NOTE_PLACEHOLDER = "Примечание (экипировка, опыт...)",
        BADGE_ADDON = "Simple LFG", BADGE_BLIZZ = "Поиск Blizzard", BADGE_WHISPER = "Шёпот",
        DIST_INSIDE = "В подземелье", DIST_CONTINENT = "Другой континент", DIST_UNKNOWN = "?",
        MEMBER_DISTANCES = "Расстояние до участников:", BTN_APPLY = "Подать заявку",
        BTN_APPLIED = "Заявка отправлена", BTN_WITHDRAW = "Отозвать", BTN_WHISPER = "Шёпот",
        BTN_INVITE = "Пригласить", BTN_DECLINE = "Отклонить", LANG_ONLY_MINE = "Только мои языки",
        BTN_ACCEPT_OFFER = "Подать заявку", BOSSES_DEFEATED = "Побеждённые боссы:",
        NO_RESULTS = "Группы и игроки не найдены. Нажмите «Искать», чтобы обновить.",
        INCOMING_APPLICANTS = "Входящие заявки (ваша группа)",
        OUTGOING_APPLICATIONS = "Мои заявки и предложения группы",
        BTN_CLEAR_ALL = "Очистить всё", NO_APPLICANTS = "Входящих заявок пока нет.",
        NO_OUTGOING = "Нет активных заявок или предложений.", STS_PENDING = "Ожидание",
        STS_INVITED = "Приглашён!", STS_DECLINED = "Отклонено", STS_DELISTED = "Снято",
        OFFER_PREFIX = "Предложение группы:", MY_LISTING_TITLE = "Моё объявление LFG",
        MODE_GROUP = "Группа ищет игроков", MODE_SOLO = "Игрок ищет группу",
        ROLES_NEEDED = "Нужны роли:", ROLES_OFFERED = "Мои роли:",
        NOTE_LABEL = "Заметка / комментарий:", BTN_PUBLISH_ADDON = "Опубликовать в Simple LFG",
        BTN_OPEN_BLIZZ_LISTING = "Открыть объявление Blizzard", BTN_STOP_LISTING = "Снять объявление",
        BTN_BACK = "Назад", SETTINGS_TITLE = "Настройки",
        SET_MY_LANGUAGES = "Мои языки", SET_PRIMARY_LANG = "Язык клиента:",
        SET_EXTRA_LANGS = "Также говорю:", SET_DISTANCE_UNIT = "Расчёт расстояния",
        SET_TRUE_METERS = "Точные метры (1 yd = 0,9144 м)",
        SET_NOTIFICATIONS = "Уведомления", BTN_OPEN = "Открыть",
        LANG_DE = "Немецкий", LANG_EN = "Английский", LANG_FR = "Французский", LANG_ES = "Испанский",
        LANG_IT = "Итальянский", LANG_PT = "Португальский", LANG_RU = "Русский", LANG_KO = "Корейский",
        LANG_ZH = "Китайский",
    },
    koKR = {
        TAB_FIND_GROUPS = "파티 찾기", TAB_FIND_PLAYERS = "플레이어 찾기",
        TAB_APPLICANTS = "신청", TAB_LISTING = "내 모집 글", TAB_DEVS = "개발자 안내",
        WELCOME_TITLE = "Simple LFG Forever에 오신 것을 환영합니다",
        WELCOME_TEXT = [[Simple LFG Forever는 더 쉽고 유용한 파티 찾기를 목표로 합니다. 호환 애드온을 사용하면 일반 귓속말 없이 파티에 신청할 수 있습니다. 플레이어의 대략적인 위치나 던전까지의 거리, 플레이어가 설정한 언어도 확인할 수 있습니다.

참여하는 플레이어가 많을수록 모두가 더 쉽게 파티를 찾을 수 있습니다.

이 애드온은 다른 LFG 프로젝트와 경쟁하려는 것이 아닙니다. 더 나은 공용 인터페이스를 만들고 애드온끼리 함께 작동하도록 개발자들과 협력하고 싶습니다.

개발자 여러분의 참여를 환영합니다. 기술 정보와 현재 메시지 형식은 «개발자 안내» 탭에서 확인할 수 있습니다.]],
        WELCOME_START = "시작하기", WELCOME_DEVS = "개발자 안내",
        DEVS_TITLE = "애드온 상호 운용성",
        DEVS_INFO = [[|cff00d1b2목표|r
신청은 WoW 애드온 메시지의 "WHISPER" 배포 방식을 사용해 애드온끼리 직접 교환합니다. 일반 채팅 귓속말이 아니며 채팅창에 표시되지 않습니다. 양쪽 플레이어 모두 접속 중이고 호환 애드온을 사용해야 합니다. Blizzard 기본 LFG 신청 절차와는 별개입니다.

|cff00d1b2현재 프로토콜 (구현 세부사항)|r
접두사: SLFGF1. 형식: TYPE~field1~field2~... %, ~, | 문자는 각각 %25, %7E, %7C로 인코딩하고 줄바꿈은 공백으로 바꿉니다. 최대 250바이트입니다. 버전이나 기능 협상은 없습니다.

|cff00d1b2호환성 및 개인정보 보호|r
접두사 SLFGF1, 배포 방식 WHISPER인 CHAT_MSG_ADDON을 수신하고 필드 순서와 인코딩을 준수하세요. 현재 형식은 아직 안정적으로 버전 관리되는 공개 API가 아닙니다. 변경 사항은 사전에 조율하세요. 필드를 검증하고 길이를 제한하며 알 수 없는 패킷은 무시하고 내용을 신뢰하지 마세요.

메시지는 암호화되거나 인증되지 않습니다. 상태 정보에는 고정 계정 식별자, 캐릭터 정보, 언어, 대략적인 위치가 포함될 수 있습니다. 데이터 처리를 최소화하고 기록하거나 재배포하지 마세요.]],
        STATUS_NET_ONLINE = "애드온 네트워크", STATUS_LISTED_GROUP = "모집 중 (파티)",
        STATUS_LISTED_SOLO = "모집 중 (개인)", STATUS_NOT_LISTED = "모집 안 함",
        BTN_BLIZZARD_LFG = "Blizzard 파티 찾기", BTN_DELIST = "모집 취소",
        RESULTS_COUNT = "%d개 결과", SEARCHING = "검색 중...",
        ROLE_TANK = "방어 전담", ROLE_HEALER = "치유 전담", ROLE_DAMAGER = "공격 전담", ROLE_ANY = "무관",
        CATEGORY = "분류", CATEGORY_DUNGEONS = "던전", CATEGORY_RAIDS = "공격대",
        ALL_ACTIVITIES = "모든 던전 / 활동", ACTIVITIES_SELECTED = "%d개 선택",
        PLAYSTYLE = "플레이 방식", PLAYSTYLE_ALL = "모든 방식",
        PLAYSTYLES_SELECTED = "%d개 방식", PLAYSTYLE_SELECT = "플레이 방식을 선택하세요 (필수)",
        PLAYSTYLE_LEARNING = "학습", PLAYSTYLE_RELAXED = "편안하게",
        PLAYSTYLE_COMPETITIVE = "경쟁", PLAYSTYLE_CARRY = "도움 제공",
        PLAYSTYLE_REQUIRED = "모집 글을 게시하기 전에 플레이 방식을 선택하세요.",
        SEARCH_BOX_PLACEHOLDER = "이름, 메모, 던전 필터...", BTN_SEARCH = "검색",
        AUTO_REFRESH = "자동 새로고침 (30초)", ONLY_MY_LANG = "%s만",
        LANG_ALL = "모든 언어", LANG_SELECTED = "%d개 언어",
        FILTER_STATE_INCLUDE = "포함", FILTER_STATE_EXCLUDE = "제외",
        FILTER_STATE_NEUTRAL = "필터 없음", FILTER_STATE_HINT = "클릭하여 변경: %s",
        BTN_MORE_FILTERS = "필터", LEVEL_MIN = "최소 레벨", LEVEL_MAX = "최대 레벨",
        BTN_RESET = "초기화", MY_APPLY_ROLES = "내 역할:",
        APPLY_NOTE_PLACEHOLDER = "선택 메모 (장비, 경험 등)",
        BADGE_ADDON = "Simple LFG", BADGE_BLIZZ = "Blizzard 파티 찾기", BADGE_WHISPER = "귓속말",
        DIST_INSIDE = "던전 안", DIST_CONTINENT = "다른 대륙", DIST_UNKNOWN = "?",
        MEMBER_DISTANCES = "파티원 거리:", BTN_APPLY = "신청",
        BTN_APPLIED = "신청 완료", BTN_WITHDRAW = "신청 취소", BTN_WHISPER = "귓속말",
        BTN_INVITE = "초대", BTN_DECLINE = "거절", LANG_ONLY_MINE = "내 언어만",
        BTN_ACCEPT_OFFER = "신청", BOSSES_DEFEATED = "처치한 우두머리:",
        NO_RESULTS = "일치하는 파티나 플레이어가 없습니다. 새로고침하려면 검색을 누르세요.",
        INCOMING_APPLICANTS = "받은 신청 (내 파티)", OUTGOING_APPLICATIONS = "내 신청 및 파티 제안",
        BTN_CLEAR_ALL = "모두 지우기", NO_APPLICANTS = "아직 받은 신청이 없습니다.",
        NO_OUTGOING = "활성 신청이나 파티 제안이 없습니다.", STS_PENDING = "대기 중",
        STS_INVITED = "초대됨!", STS_DECLINED = "거절됨", STS_DELISTED = "모집 종료",
        OFFER_PREFIX = "파티 제안:", MY_LISTING_TITLE = "내 파티 모집",
        MODE_GROUP = "파티에서 플레이어 모집", MODE_SOLO = "플레이어가 파티 찾기",
        ROLES_NEEDED = "필요 역할:", ROLES_OFFERED = "내 역할:",
        NOTE_LABEL = "메모 / 설명:", BTN_PUBLISH_ADDON = "Simple LFG 네트워크에 게시",
        BTN_OPEN_BLIZZ_LISTING = "Blizzard 모집 글 열기", BTN_STOP_LISTING = "모집 중지",
        BTN_BACK = "뒤로", SETTINGS_TITLE = "설정", SET_MY_LANGUAGES = "내 언어",
        SET_PRIMARY_LANG = "클라이언트 언어:", SET_EXTRA_LANGS = "추가 사용 언어:",
        SET_DISTANCE_UNIT = "거리 계산", SET_TRUE_METERS = "실제 미터 (1 yd = 0.9144 m)",
        SET_NOTIFICATIONS = "알림", BTN_OPEN = "열기",
        LANG_DE = "독일어", LANG_EN = "영어", LANG_FR = "프랑스어", LANG_ES = "스페인어",
        LANG_IT = "이탈리아어", LANG_PT = "포르투갈어", LANG_RU = "러시아어", LANG_KO = "한국어",
        LANG_ZH = "중국어",
    },
    zhCN = {
        TAB_FIND_GROUPS = "寻找队伍", TAB_FIND_PLAYERS = "寻找玩家",
        TAB_APPLICANTS = "申请", TAB_LISTING = "我的招募", TAB_DEVS = "开发者说明",
        WELCOME_TITLE = "欢迎使用 Simple LFG Forever",
        WELCOME_TEXT = [[Simple LFG Forever 希望让组队更加直接、信息更加丰富。使用兼容插件后，你可以无需发送普通密语即可申请加入队伍。你还可以查看玩家的大致位置或到副本的距离，以及玩家填写的语言。

参与的玩家越多，大家就越容易找到队伍。

本插件无意与其他 LFG 项目竞争。我希望与其他开发者合作，建立更好的通用接口，让不同插件能够协同工作。

欢迎开发者参与合作。技术细节和当前消息格式请查看“开发者说明”标签页。]],
        WELCOME_START = "开始使用", WELCOME_DEVS = "开发者说明",
        DEVS_TITLE = "插件互通",
        DEVS_INFO = [[|cff00d1b2目标|r
申请由插件之间直接交换，使用 WoW 插件消息的 "WHISPER" 分发方式。这不是普通聊天密语，也不会显示为聊天记录。双方都必须在线并使用兼容插件。暴雪原生 LFG 申请流程与此独立。

|cff00d1b2当前协议（实现细节）|r
前缀：SLFGF1。格式：类型~字段1~字段2~... 字符 %, ~ 和 | 分别编码为 %25、%7E 和 %7C；换行符转换为空格。上限为 250 字节。不协商版本或功能。

|cff00d1b2兼容性与隐私|r
监听前缀为 SLFGF1、分发方式为 WHISPER 的 CHAT_MSG_ADDON，并遵守字段顺序和转义规则。目前格式尚不是稳定且带版本的公共 API；请在发布更改前协调。请验证并限制字段，忽略未知数据包，不要信任数据内容。

消息未加密或认证。在线状态可能包含稳定的账号标识、角色信息、语言和大致位置。请尽量减少数据处理，不要记录或转发这些信息。]],
        STATUS_NET_ONLINE = "插件网络", STATUS_LISTED_GROUP = "招募中（队伍）",
        STATUS_LISTED_SOLO = "招募中（个人）", STATUS_NOT_LISTED = "未招募",
        BTN_BLIZZARD_LFG = "暴雪队伍查找器", BTN_DELIST = "取消招募",
        RESULTS_COUNT = "%d 个结果", SEARCHING = "搜索中...",
        ROLE_TANK = "坦克", ROLE_HEALER = "治疗", ROLE_DAMAGER = "输出", ROLE_ANY = "不限",
        CATEGORY = "类别", CATEGORY_DUNGEONS = "地下城", CATEGORY_RAIDS = "团队副本",
        ALL_ACTIVITIES = "所有地下城 / 活动", ACTIVITIES_SELECTED = "已选 %d 项",
        PLAYSTYLE = "游戏风格", PLAYSTYLE_ALL = "所有风格",
        PLAYSTYLES_SELECTED = "%d 种风格", PLAYSTYLE_SELECT = "请选择游戏风格（必填）",
        PLAYSTYLE_LEARNING = "学习", PLAYSTYLE_RELAXED = "休闲",
        PLAYSTYLE_COMPETITIVE = "竞技", PLAYSTYLE_CARRY = "提供带打",
        PLAYSTYLE_REQUIRED = "发布招募前请选择游戏风格。",
        SEARCH_BOX_PLACEHOLDER = "筛选名称、备注或地下城...", BTN_SEARCH = "搜索",
        AUTO_REFRESH = "自动刷新（30 秒）", ONLY_MY_LANG = "仅限 %s",
        LANG_ALL = "所有语言", LANG_SELECTED = "%d 种语言",
        FILTER_STATE_INCLUDE = "包含", FILTER_STATE_EXCLUDE = "排除",
        FILTER_STATE_NEUTRAL = "不筛选", FILTER_STATE_HINT = "点击切换：%s",
        BTN_MORE_FILTERS = "筛选", LEVEL_MIN = "最低等级", LEVEL_MAX = "最高等级",
        BTN_RESET = "重置", MY_APPLY_ROLES = "我的职责：",
        APPLY_NOTE_PLACEHOLDER = "可选备注（装备、经验等）",
        BADGE_ADDON = "Simple LFG", BADGE_BLIZZ = "暴雪队伍查找器", BADGE_WHISPER = "密语",
        DIST_INSIDE = "在地下城内", DIST_CONTINENT = "其他大陆", DIST_UNKNOWN = "?",
        MEMBER_DISTANCES = "队员距离：", BTN_APPLY = "申请",
        BTN_APPLIED = "已申请", BTN_WITHDRAW = "撤回申请", BTN_WHISPER = "密语",
        BTN_INVITE = "邀请", BTN_DECLINE = "拒绝", LANG_ONLY_MINE = "仅我的语言",
        BTN_ACCEPT_OFFER = "申请", BOSSES_DEFEATED = "已击败首领：",
        NO_RESULTS = "未找到符合条件的队伍或玩家。点击“搜索”刷新。",
        INCOMING_APPLICANTS = "收到的申请（你的队伍）", OUTGOING_APPLICATIONS = "我的申请和队伍邀请",
        BTN_CLEAR_ALL = "全部清除", NO_APPLICANTS = "暂时没有收到申请。",
        NO_OUTGOING = "没有有效申请或队伍邀请。", STS_PENDING = "等待中",
        STS_INVITED = "已邀请！", STS_DECLINED = "已拒绝", STS_DELISTED = "已取消",
        OFFER_PREFIX = "队伍邀请：", MY_LISTING_TITLE = "我的队伍招募",
        MODE_GROUP = "队伍招募玩家", MODE_SOLO = "玩家寻找队伍",
        ROLES_NEEDED = "需求职责：", ROLES_OFFERED = "我的职责：",
        NOTE_LABEL = "备注 / 说明：", BTN_PUBLISH_ADDON = "发布到 Simple LFG 网络",
        BTN_OPEN_BLIZZ_LISTING = "打开暴雪招募", BTN_STOP_LISTING = "停止招募",
        BTN_BACK = "返回", SETTINGS_TITLE = "设置", SET_MY_LANGUAGES = "我的语言",
        SET_PRIMARY_LANG = "客户端语言：", SET_EXTRA_LANGS = "还会说：",
        SET_DISTANCE_UNIT = "距离计算", SET_TRUE_METERS = "实际米数（1 码 = 0.9144 米）",
        SET_NOTIFICATIONS = "通知", BTN_OPEN = "打开",
        LANG_DE = "德语", LANG_EN = "英语", LANG_FR = "法语", LANG_ES = "西班牙语",
        LANG_IT = "意大利语", LANG_PT = "葡萄牙语", LANG_RU = "俄语", LANG_KO = "韩语",
        LANG_ZH = "中文",
    },
    zhTW = {
        TAB_FIND_GROUPS = "尋找隊伍", TAB_FIND_PLAYERS = "尋找玩家",
        TAB_APPLICANTS = "申請", TAB_LISTING = "我的招募", TAB_DEVS = "開發者說明",
        WELCOME_TITLE = "歡迎使用 Simple LFG Forever",
        WELCOME_TEXT = [[Simple LFG Forever 希望讓組隊更直接、資訊更豐富。使用相容插件後，你可以不用傳送一般密語就申請加入隊伍。你也能查看玩家的大約位置或到副本的距離，以及玩家填寫的語言。

參與的玩家越多，大家就越容易找到隊伍。

本插件無意與其他 LFG 專案競爭。我希望與其他開發者合作，建立更好的共用介面，讓不同插件能夠協同運作。

歡迎開發者加入合作。技術細節和目前的訊息格式請查看「開發者說明」分頁。]],
        WELCOME_START = "開始使用", WELCOME_DEVS = "開發者說明",
        DEVS_TITLE = "插件互通",
        DEVS_INFO = [[|cff00d1b2目標|r
申請由插件之間直接交換，使用 WoW 插件訊息的 "WHISPER" 發送方式。這不是一般聊天密語，也不會顯示在聊天紀錄中。雙方都必須在線並使用相容插件。暴雪原生 LFG 申請流程與此無關。

|cff00d1b2目前協定（實作細節）|r
前綴：SLFGF1。格式：類型~欄位1~欄位2~... 字元 %, ~ 和 | 分別編碼為 %25、%7E 和 %7C；換行會轉成空格。上限為 250 位元組。不會協商版本或功能。

|cff00d1b2相容性與隱私|r
監聽前綴為 SLFGF1、發送方式為 WHISPER 的 CHAT_MSG_ADDON，並遵守欄位順序和跳脫規則。目前格式尚非穩定且有版本管理的公開 API；發布變更前請先協調。請驗證並限制欄位、忽略未知封包，且不要信任封包內容。

訊息未經加密或驗證。上線狀態可能包含固定帳號識別碼、角色資料、語言和大約位置。請盡量減少資料處理，不要記錄或轉發這些資訊。]],
        STATUS_NET_ONLINE = "插件網路", STATUS_LISTED_GROUP = "招募中（隊伍）",
        STATUS_LISTED_SOLO = "招募中（個人）", STATUS_NOT_LISTED = "未招募",
        BTN_BLIZZARD_LFG = "暴雪隊伍搜尋器", BTN_DELIST = "取消招募",
        RESULTS_COUNT = "%d 個結果", SEARCHING = "搜尋中...",
        ROLE_TANK = "坦克", ROLE_HEALER = "治療", ROLE_DAMAGER = "輸出", ROLE_ANY = "不限",
        CATEGORY = "類別", CATEGORY_DUNGEONS = "地城", CATEGORY_RAIDS = "團隊副本",
        ALL_ACTIVITIES = "所有地城 / 活動", ACTIVITIES_SELECTED = "已選 %d 項",
        PLAYSTYLE = "遊戲風格", PLAYSTYLE_ALL = "所有風格",
        PLAYSTYLES_SELECTED = "%d 種風格", PLAYSTYLE_SELECT = "請選擇遊戲風格（必填）",
        PLAYSTYLE_LEARNING = "學習", PLAYSTYLE_RELAXED = "休閒",
        PLAYSTYLE_COMPETITIVE = "競技", PLAYSTYLE_CARRY = "提供協助",
        PLAYSTYLE_REQUIRED = "發布招募前請選擇遊戲風格。",
        SEARCH_BOX_PLACEHOLDER = "篩選名稱、備註或地城...", BTN_SEARCH = "搜尋",
        AUTO_REFRESH = "自動重新整理（30 秒）", ONLY_MY_LANG = "僅限 %s",
        LANG_ALL = "所有語言", LANG_SELECTED = "%d 種語言",
        FILTER_STATE_INCLUDE = "包含", FILTER_STATE_EXCLUDE = "排除",
        FILTER_STATE_NEUTRAL = "不篩選", FILTER_STATE_HINT = "點擊切換：%s",
        BTN_MORE_FILTERS = "篩選", LEVEL_MIN = "最低等級", LEVEL_MAX = "最高等級",
        BTN_RESET = "重設", MY_APPLY_ROLES = "我的職責：",
        APPLY_NOTE_PLACEHOLDER = "選填備註（裝備、經驗等）",
        BADGE_ADDON = "Simple LFG", BADGE_BLIZZ = "暴雪隊伍搜尋器", BADGE_WHISPER = "密語",
        DIST_INSIDE = "在地城內", DIST_CONTINENT = "其他大陸", DIST_UNKNOWN = "?",
        MEMBER_DISTANCES = "隊員距離：", BTN_APPLY = "申請",
        BTN_APPLIED = "已申請", BTN_WITHDRAW = "撤回申請", BTN_WHISPER = "密語",
        BTN_INVITE = "邀請", BTN_DECLINE = "拒絕", LANG_ONLY_MINE = "僅我的語言",
        BTN_ACCEPT_OFFER = "申請", BOSSES_DEFEATED = "已擊敗首領：",
        NO_RESULTS = "找不到符合條件的隊伍或玩家。點擊「搜尋」重新整理。",
        INCOMING_APPLICANTS = "收到的申請（你的隊伍）", OUTGOING_APPLICATIONS = "我的申請和隊伍邀請",
        BTN_CLEAR_ALL = "全部清除", NO_APPLICANTS = "目前沒有收到申請。",
        NO_OUTGOING = "沒有有效申請或隊伍邀請。", STS_PENDING = "等待中",
        STS_INVITED = "已邀請！", STS_DECLINED = "已拒絕", STS_DELISTED = "已取消",
        OFFER_PREFIX = "隊伍邀請：", MY_LISTING_TITLE = "我的隊伍招募",
        MODE_GROUP = "隊伍招募玩家", MODE_SOLO = "玩家尋找隊伍",
        ROLES_NEEDED = "需求職責：", ROLES_OFFERED = "我的職責：",
        NOTE_LABEL = "備註 / 說明：", BTN_PUBLISH_ADDON = "發布到 Simple LFG 網路",
        BTN_OPEN_BLIZZ_LISTING = "開啟暴雪招募", BTN_STOP_LISTING = "停止招募",
        BTN_BACK = "返回", SETTINGS_TITLE = "設定", SET_MY_LANGUAGES = "我的語言",
        SET_PRIMARY_LANG = "用戶端語言：", SET_EXTRA_LANGS = "也會說：",
        SET_DISTANCE_UNIT = "距離計算", SET_TRUE_METERS = "實際公尺（1 碼 = 0.9144 公尺）",
        SET_NOTIFICATIONS = "通知", BTN_OPEN = "開啟",
        LANG_DE = "德文", LANG_EN = "英文", LANG_FR = "法文", LANG_ES = "西班牙文",
        LANG_IT = "義大利文", LANG_PT = "葡萄牙文", LANG_RU = "俄文", LANG_KO = "韓文",
        LANG_ZH = "中文",
    },
}

local commonLocaleExtras = {
    itIT = {
        ADDON_TITLE = "Simple LFG Forever", SLASH_HINT = "Digita /slfg per aprire Simple LFG Forever.",
        LANG_UNCERTAIN_TITLE = "Lingua non verificata",
        LANG_UNCERTAIN_EXTERNAL = "Informazione fornita dall'addon di terze parti «%s» e potenzialmente imprecisa.",
        LANG_UNCERTAIN_UNKNOWN = "Lingua non indicata in Simple LFG Forever o in un addon compatibile.",
        DISTANCE_ALL = "Distanza: qualsiasi", DISTANCE_500 = "< 500 m", DISTANCE_1500 = "< 1,5 km",
        DISTANCE_3000 = "< 3 km", DISTANCE_5000 = "< 5 km", DISTANCE_CONTINENT = "Stesso continente",
        SORT_DISTANCE = "Ordina: distanza", SORT_MEMBERS = "Ordina: membri", SORT_NAME = "Ordina: nome",
        FILTER_ADDON_ONLY = "Solo utenti dell'addon", FILTER_NO_BOSSES = "Nessun boss sconfitto",
        BADGE_ADDON_TIP = "Candidatura diretta senza sussurro e distanza in tempo reale.",
        DIST_EXACT_TIP = "Distanza GPS esatta dall'ingresso di %s",
        DIST_APPROX_TIP = "Distanza approssimativa per zona dall'ingresso di %s (senza addon)",
        BTN_OFFER = "Avviso invito", BTN_OFFERED = "Avviso inviato",
        FOOTER_STATS = "|cff00ff88%d online|r con addon |cff888888- visti: %d utenti (%d personaggi)|r",
        CTX_HIDE = "Nascondi (questa sessione)", MEMBERS_FORMAT = "%d/%d",
        LOCKDOWN_NOTICE = "I dettagli del Ricerca gruppi sono limitati durante il combattimento.",
        APPLIED_AGO = "%d s fa", APPLIED_MIN_AGO = "%d min fa",
        NOTE_PLACEHOLDER = "Es. run rilassata, missioni, completamento rapido...",
        LISTING_ACTIVE_HINT = "Il tuo annuncio è attivo nella rete Simple LFG.",
        LISTING_INACTIVE_HINT = "Pubblica per ricevere candidature senza sussurri e con distanza in tempo reale.",
        SET_ALL_DUNGEON_LEVELS = "Mostra tutti i livelli dei dungeon",
        SET_WHISPER_CATCHER = "Anti-spam sussurri (annuncio attivo)",
        CATCHER_OFF = "Disattivato", CATCHER_COLLECT = "Raccogli nella scheda Candidature",
        CATCHER_SUPPRESS = "Raccogli e nascondi i sussurri LFG in chat",
        SET_WHISPER_MODE = "Modalità sussurro (senza addon)",
        WHISPER_TEMPLATE = "Invia modello con un clic", WHISPER_CHATBOX = "Apri campo chat",
        SET_ASK_TEMPLATE = "Modello (%dungeon%, %role%, %level%, %class%, %spec%):",
        SET_SHOW_TOAST = "Mostra avviso per nuove candidature",
        SET_PLAY_SOUND = "Riproduci un suono per le nuove candidature",
        SET_SHOW_MINIMAP = "Mostra pulsante minimappa",
        TOAST_NEW_APP = "Nuovo candidato: %s", TOAST_NEW_OFFER = "Offerta di gruppo: %s",
        MINIMAP_LEFT = "Clic sinistro: mostra/nascondi Simple LFG Forever",
        MINIMAP_RIGHT = "Clic destro: il mio annuncio e le opzioni",
        MINIMAP_DRAG = "Trascina: sposta il pulsante",
        BINDING_TOGGLE = "Mostra/nascondi Simple LFG Forever",
        BINDING_APPLICANTS = "Apri scheda Candidature",
    },
    ptBR = {
        ADDON_TITLE = "Simple LFG Forever", SLASH_HINT = "Digite /slfg para abrir o Simple LFG Forever.",
        LANG_UNCERTAIN_TITLE = "Idioma não confirmado",
        LANG_UNCERTAIN_EXTERNAL = "Informação fornecida pelo addon de terceiros «%s» e possivelmente imprecisa.",
        LANG_UNCERTAIN_UNKNOWN = "O idioma não foi informado no Simple LFG Forever nem em um addon compatível.",
        DISTANCE_ALL = "Distância: qualquer", DISTANCE_500 = "< 500 m", DISTANCE_1500 = "< 1,5 km",
        DISTANCE_3000 = "< 3 km", DISTANCE_5000 = "< 5 km", DISTANCE_CONTINENT = "Mesmo continente",
        SORT_DISTANCE = "Ordenar: distância", SORT_MEMBERS = "Ordenar: membros", SORT_NAME = "Ordenar: nome",
        FILTER_ADDON_ONLY = "Somente usuários do addon", FILTER_NO_BOSSES = "Nenhum chefe derrotado",
        BADGE_ADDON_TIP = "Candidatura direta sem sussurro e distância em tempo real.",
        DIST_EXACT_TIP = "Distância GPS exata até a entrada de %s",
        DIST_APPROX_TIP = "Distância aproximada por zona até %s (jogador sem addon)",
        BTN_OFFER = "Aviso de convite", BTN_OFFERED = "Aviso enviado",
        FOOTER_STATS = "|cff00ff88%d online|r com addon |cff888888- vistos: %d usuários (%d personagens)|r",
        CTX_HIDE = "Ocultar (esta sessão)", MEMBERS_FORMAT = "%d/%d",
        LOCKDOWN_NOTICE = "Detalhes do Localizador de Grupos ficam restritos durante o combate.",
        APPLIED_AGO = "há %ds", APPLIED_MIN_AGO = "há %dm",
        NOTE_PLACEHOLDER = "Ex.: grupo tranquilo, missões, conclusão rápida...",
        LISTING_ACTIVE_HINT = "Seu anúncio está ativo na rede Simple LFG.",
        LISTING_INACTIVE_HINT = "Publique para receber candidaturas sem sussurro e com distância em tempo real.",
        SET_ALL_DUNGEON_LEVELS = "Mostrar todos os níveis de masmorra",
        SET_WHISPER_CATCHER = "Anti-spam de sussurros (com anúncio ativo)",
        CATCHER_OFF = "Desativado", CATCHER_COLLECT = "Coletar na aba Inscrições",
        CATCHER_SUPPRESS = "Coletar e ocultar sussurros de LFG no chat",
        SET_WHISPER_MODE = "Modo de sussurro (sem addon)",
        WHISPER_TEMPLATE = "Enviar modelo com um clique", WHISPER_CHATBOX = "Abrir campo de chat",
        SET_ASK_TEMPLATE = "Modelo (%dungeon%, %role%, %level%, %class%, %spec%):",
        SET_SHOW_TOAST = "Mostrar aviso ao receber nova candidatura",
        SET_PLAY_SOUND = "Tocar som ao receber nova candidatura",
        SET_SHOW_MINIMAP = "Mostrar botão do minimapa",
        TOAST_NEW_APP = "Novo candidato: %s", TOAST_NEW_OFFER = "Oferta de grupo: %s",
        MINIMAP_LEFT = "Clique esquerdo: mostrar/ocultar Simple LFG Forever",
        MINIMAP_RIGHT = "Clique direito: meu anúncio e opções",
        MINIMAP_DRAG = "Arrastar: mover botão",
        BINDING_TOGGLE = "Mostrar/ocultar Simple LFG Forever",
        BINDING_APPLICANTS = "Abrir aba de inscrições",
    },
    ruRU = {
        ADDON_TITLE = "Simple LFG Forever", SLASH_HINT = "Введите /slfg, чтобы открыть Simple LFG Forever.",
        LANG_UNCERTAIN_TITLE = "Язык не подтверждён",
        LANG_UNCERTAIN_EXTERNAL = "Эти данные получены от стороннего аддона «%s» и могут быть неточными.",
        LANG_UNCERTAIN_UNKNOWN = "Язык не указан в Simple LFG Forever или совместимом аддоне.",
        DISTANCE_ALL = "Расстояние: любое", DISTANCE_500 = "< 500 м", DISTANCE_1500 = "< 1,5 км",
        DISTANCE_3000 = "< 3 км", DISTANCE_5000 = "< 5 км", DISTANCE_CONTINENT = "Тот же континент",
        SORT_DISTANCE = "Сортировка: расстояние", SORT_MEMBERS = "Сортировка: участники",
        SORT_NAME = "Сортировка: имя", FILTER_ADDON_ONLY = "Только пользователи аддона",
        FILTER_NO_BOSSES = "Боссы не побеждены",
        BADGE_ADDON_TIP = "Заявка без шёпота и расстояние в реальном времени.",
        DIST_EXACT_TIP = "Точное GPS-расстояние до входа в подземелье «%s»",
        DIST_APPROX_TIP = "Примерное расстояние до «%s» по зоне (игрок без аддона)",
        BTN_OFFER = "Предложить приглашение", BTN_OFFERED = "Предложение отправлено",
        FOOTER_STATS = "|cff00ff88%d в сети|r с аддоном |cff888888- всего: %d игроков (%d персонажей)|r",
        CTX_HIDE = "Скрыть (до конца сеанса)", MEMBERS_FORMAT = "%d/%d",
        LOCKDOWN_NOTICE = "Сведения о поиске группы ограничены во время боя.",
        APPLIED_AGO = "%d с назад", APPLIED_MIN_AGO = "%d мин. назад",
        NOTE_PLACEHOLDER = "Например: спокойный забег, задания, быстрое прохождение...",
        LISTING_ACTIVE_HINT = "Ваше объявление активно в сети Simple LFG.",
        LISTING_INACTIVE_HINT = "Опубликуйте объявление, чтобы получать заявки без шёпота и видеть расстояние.",
        SET_ALL_DUNGEON_LEVELS = "Показывать подземелья всех уровней",
        SET_WHISPER_CATCHER = "Защита от спама шёпотом (при активном объявлении)",
        CATCHER_OFF = "Выкл.", CATCHER_COLLECT = "Собирать во вкладке «Заявки»",
        CATCHER_SUPPRESS = "Собирать и скрывать шёпот LFG в чате",
        SET_WHISPER_MODE = "Режим шёпота (без аддона)",
        WHISPER_TEMPLATE = "Отправлять шаблон одним нажатием", WHISPER_CHATBOX = "Открыть поле чата",
        SET_ASK_TEMPLATE = "Шаблон (%dungeon%, %role%, %level%, %class%, %spec%):",
        SET_SHOW_TOAST = "Показывать уведомление о новой заявке",
        SET_PLAY_SOUND = "Воспроизводить звук при новой заявке",
        SET_SHOW_MINIMAP = "Показывать кнопку у мини-карты",
        TOAST_NEW_APP = "Новый игрок: %s", TOAST_NEW_OFFER = "Предложение группы: %s",
        MINIMAP_LEFT = "ЛКМ: открыть/закрыть Simple LFG Forever",
        MINIMAP_RIGHT = "ПКМ: моё объявление и настройки", MINIMAP_DRAG = "Перетащить кнопку",
        BINDING_TOGGLE = "Открыть/закрыть Simple LFG Forever",
        BINDING_APPLICANTS = "Открыть вкладку «Заявки»",
    },
    koKR = {
        ADDON_TITLE = "Simple LFG Forever", SLASH_HINT = "/slfg 입력: Simple LFG Forever 열기",
        LANG_UNCERTAIN_TITLE = "언어 정보가 정확하지 않을 수 있습니다",
        LANG_UNCERTAIN_EXTERNAL = "외부 애드온 «%s»에서 제공한 정보로 정확하지 않을 수 있습니다.",
        LANG_UNCERTAIN_UNKNOWN = "Simple LFG Forever 또는 호환 애드온에 언어가 설정되지 않았습니다.",
        DISTANCE_ALL = "거리: 제한 없음", DISTANCE_500 = "500m 미만", DISTANCE_1500 = "1.5km 미만",
        DISTANCE_3000 = "3km 미만", DISTANCE_5000 = "5km 미만", DISTANCE_CONTINENT = "같은 대륙",
        SORT_DISTANCE = "정렬: 거리", SORT_MEMBERS = "정렬: 파티원", SORT_NAME = "정렬: 이름",
        FILTER_ADDON_ONLY = "애드온 사용자만", FILTER_NO_BOSSES = "우두머리 미처치",
        BADGE_ADDON_TIP = "귓속말 없는 직접 신청 및 실시간 거리 정보를 사용합니다.",
        DIST_EXACT_TIP = "%s 입구까지의 정확한 GPS 거리",
        DIST_APPROX_TIP = "%s까지의 대략적인 지역 거리 (애드온 미사용자)",
        BTN_OFFER = "초대 제안", BTN_OFFERED = "제안 전송됨",
        FOOTER_STATS = "|cff00ff88온라인 %d명|r 애드온 사용 |cff888888- 누적: 사용자 %d명 (캐릭터 %d개)|r",
        CTX_HIDE = "숨기기 (이번 접속)", MEMBERS_FORMAT = "%d/%d",
        LOCKDOWN_NOTICE = "전투 중에는 파티 찾기 정보가 제한됩니다.",
        APPLIED_AGO = "%d초 전", APPLIED_MIN_AGO = "%d분 전",
        NOTE_PLACEHOLDER = "예: 편안한 진행, 퀘스트, 빠른 완료...",
        LISTING_ACTIVE_HINT = "Simple LFG 네트워크에서 모집 중입니다.",
        LISTING_INACTIVE_HINT = "게시하면 귓속말 없는 신청과 실시간 거리 정보를 받을 수 있습니다.",
        SET_ALL_DUNGEON_LEVELS = "모든 던전 레벨 표시",
        SET_WHISPER_CATCHER = "귓속말 스팸 방지 (모집 중)",
        CATCHER_OFF = "사용 안 함", CATCHER_COLLECT = "신청 탭에 모으기",
        CATCHER_SUPPRESS = "모으고 채팅에서 LFG 귓속말 숨기기",
        SET_WHISPER_MODE = "일반 귓속말 모드 (애드온 미사용자)",
        WHISPER_TEMPLATE = "클릭 한 번으로 양식 전송", WHISPER_CHATBOX = "채팅 입력창 열기",
        SET_ASK_TEMPLATE = "귓속말 양식 (%dungeon%, %role%, %level%, %class%, %spec%):",
        SET_SHOW_TOAST = "새 신청 팝업 표시", SET_PLAY_SOUND = "새 신청 시 소리 재생",
        SET_SHOW_MINIMAP = "미니맵 버튼 표시", TOAST_NEW_APP = "새 신청자: %s",
        TOAST_NEW_OFFER = "파티 제안: %s",
        MINIMAP_LEFT = "왼쪽 클릭: Simple LFG Forever 열기/닫기",
        MINIMAP_RIGHT = "오른쪽 클릭: 내 모집 글 및 설정", MINIMAP_DRAG = "드래그: 버튼 이동",
        BINDING_TOGGLE = "Simple LFG Forever 열기/닫기",
        BINDING_APPLICANTS = "신청 탭 열기",
    },
    zhCN = {
        ADDON_TITLE = "Simple LFG Forever", SLASH_HINT = "输入 /slfg 打开 Simple LFG Forever。",
        LANG_UNCERTAIN_TITLE = "语言信息不确定",
        LANG_UNCERTAIN_EXTERNAL = "此信息来自第三方插件“%s”，可能不准确。",
        LANG_UNCERTAIN_UNKNOWN = "Simple LFG Forever 或兼容插件未设置语言。",
        DISTANCE_ALL = "距离：不限", DISTANCE_500 = "< 500 米", DISTANCE_1500 = "< 1.5 千米",
        DISTANCE_3000 = "< 3 千米", DISTANCE_5000 = "< 5 千米", DISTANCE_CONTINENT = "同一大陆",
        SORT_DISTANCE = "排序：距离", SORT_MEMBERS = "排序：队员", SORT_NAME = "排序：名称",
        FILTER_ADDON_ONLY = "仅限插件用户", FILTER_NO_BOSSES = "无已击败首领",
        BADGE_ADDON_TIP = "使用 Simple LFG Forever 直接申请，无需密语并显示实时距离。",
        DIST_EXACT_TIP = "到 %s 入口的精确 GPS 距离",
        DIST_APPROX_TIP = "到 %s 的大致区域距离（未使用插件的玩家）",
        BTN_OFFER = "发送邀请提示", BTN_OFFERED = "已发送提示",
        FOOTER_STATS = "|cff00ff88在线 %d 人|r 使用插件 |cff888888- 累计：%d 名用户（%d 个角色）|r",
        CTX_HIDE = "隐藏（本次登录）", MEMBERS_FORMAT = "%d/%d",
        LOCKDOWN_NOTICE = "战斗或遭遇战期间无法查看队伍查找器详情。",
        APPLIED_AGO = "%d 秒前", APPLIED_MIN_AGO = "%d 分钟前",
        NOTE_PLACEHOLDER = "例如：休闲团、任务、快速通关...",
        LISTING_ACTIVE_HINT = "你的招募信息已发布到 Simple LFG 网络。",
        LISTING_INACTIVE_HINT = "发布后即可收到免密语申请并查看实时距离。",
        SET_ALL_DUNGEON_LEVELS = "显示所有地下城等级",
        SET_WHISPER_CATCHER = "防止密语骚扰（招募期间）",
        CATCHER_OFF = "关闭", CATCHER_COLLECT = "在申请标签页收集",
        CATCHER_SUPPRESS = "收集并在聊天中隐藏 LFG 密语",
        SET_WHISPER_MODE = "普通密语模式（未安装插件）",
        WHISPER_TEMPLATE = "一键发送模板", WHISPER_CHATBOX = "打开聊天输入框",
        SET_ASK_TEMPLATE = "密语模板（%dungeon%、%role%、%level%、%class%、%spec%）：",
        SET_SHOW_TOAST = "收到新申请时显示弹窗", SET_PLAY_SOUND = "收到新申请时播放提示音",
        SET_SHOW_MINIMAP = "显示小地图按钮", TOAST_NEW_APP = "新申请者：%s",
        TOAST_NEW_OFFER = "队伍邀请：%s", MINIMAP_LEFT = "左键：打开/关闭 Simple LFG Forever",
        MINIMAP_RIGHT = "右键：我的招募和设置", MINIMAP_DRAG = "拖动：移动按钮",
        BINDING_TOGGLE = "打开/关闭 Simple LFG Forever", BINDING_APPLICANTS = "打开申请标签页",
    },
    zhTW = {
        ADDON_TITLE = "Simple LFG Forever", SLASH_HINT = "輸入 /slfg 開啟 Simple LFG Forever。",
        LANG_UNCERTAIN_TITLE = "語言資訊不確定",
        LANG_UNCERTAIN_EXTERNAL = "此資訊來自第三方插件「%s」，可能不準確。",
        LANG_UNCERTAIN_UNKNOWN = "Simple LFG Forever 或相容插件尚未設定語言。",
        DISTANCE_ALL = "距離：不限", DISTANCE_500 = "< 500 公尺", DISTANCE_1500 = "< 1.5 公里",
        DISTANCE_3000 = "< 3 公里", DISTANCE_5000 = "< 5 公里", DISTANCE_CONTINENT = "同一大陸",
        SORT_DISTANCE = "排序：距離", SORT_MEMBERS = "排序：隊員", SORT_NAME = "排序：名稱",
        FILTER_ADDON_ONLY = "僅限插件使用者", FILTER_NO_BOSSES = "沒有已擊敗首領",
        BADGE_ADDON_TIP = "使用 Simple LFG Forever 直接申請，無需密語並顯示即時距離。",
        DIST_EXACT_TIP = "到 %s 入口的精確 GPS 距離",
        DIST_APPROX_TIP = "到 %s 的大約區域距離（未使用插件的玩家）",
        BTN_OFFER = "傳送邀請提示", BTN_OFFERED = "已傳送提示",
        FOOTER_STATS = "|cff00ff88線上 %d 人|r 使用插件 |cff888888- 累計：%d 位使用者（%d 個角色）|r",
        CTX_HIDE = "隱藏（本次登入）", MEMBERS_FORMAT = "%d/%d",
        LOCKDOWN_NOTICE = "戰鬥或遭遇戰期間無法查看隊伍搜尋器詳細資訊。",
        APPLIED_AGO = "%d 秒前", APPLIED_MIN_AGO = "%d 分鐘前",
        NOTE_PLACEHOLDER = "例如：輕鬆團、任務、快速通關...",
        LISTING_ACTIVE_HINT = "你的招募資訊已發布至 Simple LFG 網路。",
        LISTING_INACTIVE_HINT = "發布後即可收到免密語申請並查看即時距離。",
        SET_ALL_DUNGEON_LEVELS = "顯示所有地城等級",
        SET_WHISPER_CATCHER = "防止密語騷擾（招募期間）",
        CATCHER_OFF = "關閉", CATCHER_COLLECT = "在申請分頁收集",
        CATCHER_SUPPRESS = "收集並在聊天中隱藏 LFG 密語",
        SET_WHISPER_MODE = "一般密語模式（未安裝插件）",
        WHISPER_TEMPLATE = "一鍵傳送範本", WHISPER_CHATBOX = "開啟聊天輸入框",
        SET_ASK_TEMPLATE = "密語範本（%dungeon%、%role%、%level%、%class%、%spec%）：",
        SET_SHOW_TOAST = "收到新申請時顯示快顯通知", SET_PLAY_SOUND = "收到新申請時播放提示音",
        SET_SHOW_MINIMAP = "顯示小地圖按鈕", TOAST_NEW_APP = "新申請者：%s",
        TOAST_NEW_OFFER = "隊伍邀請：%s", MINIMAP_LEFT = "左鍵：開啟/關閉 Simple LFG Forever",
        MINIMAP_RIGHT = "右鍵：我的招募和設定", MINIMAP_DRAG = "拖曳：移動按鈕",
        BINDING_TOGGLE = "開啟/關閉 Simple LFG Forever", BINDING_APPLICANTS = "開啟申請分頁",
    },
}

for localeKey, translations in pairs(commonLocaleExtras) do
    for key, value in pairs(translations) do
        commonLocales[localeKey][key] = value
    end
end

commonLocales.esMX = {}
for key, value in pairs(commonLocales.esES) do
    commonLocales.esMX[key] = value
end
commonLocales.esMX.WELCOME_TEXT = [[Simple LFG Forever quiere que encontrar grupo sea más sencillo y útil. Con un addon compatible, puedes solicitar unirte sin mandar un susurro normal. También puedes ver la ubicación aproximada o la distancia al calabozo, además de los idiomas que indicó cada jugador.

Entre más jugadores participen, más fácil será que todos encuentren grupo.

Este addon no busca competir con otros proyectos de LFG. Quiero colaborar con sus desarrolladores para crear una mejor interfaz compartida y lograr que nuestros addons trabajen juntos.

Invito cordialmente a los desarrolladores a participar. Encontrarán los detalles técnicos y el formato actual de los mensajes en la pestaña «Para desarrolladores».]]

local locale = (type(GetLocale) == "function" and GetLocale()) or "enUS"
local active = locale == "deDE" and deDE or commonLocales[locale] or enUS

for k, v in pairs(enUS) do
    L[k] = active[k] or v
end

SLFG.ENUS_KEYS = enUS
SLFG.DEDE_KEYS = deDE
