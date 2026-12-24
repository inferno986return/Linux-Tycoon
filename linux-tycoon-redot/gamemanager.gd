extends Node

signal stats_updated
signal message_added(msg_text: String, msg_date: int)
signal scenario_loaded(scenario_name: String)

var my_distro: DistroData
var other_distros: Array[DistroData] = []
var packages_available: Array[PackageData] = []

const MEDAL_DEFS := [
	["first_release", "Hello, World!", "Release version 1.0 of your Linux distribution."],
	["top_10", "Big Leagues", "Break into the Top 10 on DistroRank."],
	["rank_1", "King of the Penguins", "Claim the #1 spot on DistroRank."],
	["dynasty_1y", "Long Live the King", "Hold #1 on DistroRank for 365 consecutive days."],
	["users_100k", "Six Figures", "Reach 100,000 active users."],
	["users_150k", "Linux Powerhouse", "Reach 150,000 active users."],
	["zero_bugs", "Mythical Unicorn", "Achieve 0 bugs across your entire distribution."],
	["got_flash_drive", "Got a Flash Drive?", "Ship a release larger than 700 MB."],
	["years_10", "Decade of Penguins", "Survive 10 in-game years (DVD Era)."],
	["years_20", "USB Veteran", "Survive 20 in-game years (USB Flash Drive Era)."],
	["years_50", "Half-Century Distro", "Survive 50 in-game years."],
	["years_100", "Immortal Kernel", "Survive 100 in-game years."]
]

var triggered_milestones: Dictionary = {} # Acts as a set: { "rank_1": true, ... }
var unlocked_medals: Dictionary = {} # Acts as a set: { "first_release": true, ... }
var days_at_rank_1: int = 0
var playtime_seconds: float = 0.0
var is_first_run: bool = true
var is_first_worker_paid: bool = true
var is_first_worker_volunteer: bool = true
var is_paused: bool = false
var new_linux_users_daily: int = 50
var base_daily_users: int = 50
var max_media_mb: int = 700
var active_scenario_name: String = "Standard"
var active_scenario_raw: String = ""
var the_date: int = 0 # Unix timestamp in seconds

var start_date: int = 0
var has_entered_dvd_era: bool = false
var has_entered_usb_era: bool = false
var volunteers_sacrificed: int = 0
var event_deck: Array[int] = []
var recent_events: Array[int] = []
var event_valence_streak: int = 0
var _msg_seq: int = 0

var msg_text: Array[String] = []
var msg_date: Array[int] = []

func has_milestone(id: String) -> bool:
	return triggered_milestones.get(id, false)

func mark_milestone(id: String) -> void:
	triggered_milestones[id] = true

func trigger_milestone(id: String, message: String) -> bool:
	if has_milestone(id):
		return false
	mark_milestone(id)
	show_message(message)
	return true

func has_medal(id: String) -> bool:
	return unlocked_medals.get(id, false)

func unlock_medal(id: String, silent: bool = false) -> bool:
	if has_medal(id):
		return false
	unlocked_medals[id] = true
	if not silent:
		for m in MEDAL_DEFS:
			if m[0] == id:
				show_message("Medal Unlocked: %s — %s" % [m[1], m[2]])
				break
	return true

func check_medals(silent: bool = false) -> void:
	if my_distro == null or my_distro.released_ver <= 0:
		return
	unlock_medal("first_release", silent)
	var rank := _get_my_rank()
	if rank <= 10:
		unlock_medal("top_10", silent)
	if rank == 1:
		unlock_medal("rank_1", silent)
	if days_at_rank_1 >= 365:
		unlock_medal("dynasty_1y", silent)
	if my_distro.users >= 100000:
		unlock_medal("users_100k", silent)
	if my_distro.users >= 150000:
		unlock_medal("users_150k", silent)
	if my_distro.packages_included.size() > 0 and my_distro.get_distro_bugs() == 0:
		unlock_medal("zero_bugs", silent)
	if my_distro.get_distro_size_in_mb() > 700:
		unlock_medal("got_flash_drive", silent)
	var elapsed_days := int(maxf(0.0, float(the_date - start_date) / 86400.0))
	if elapsed_days >= 3650:
		unlock_medal("years_10", silent)
	if elapsed_days >= 7300:
		unlock_medal("years_20", silent)
	if elapsed_days >= 18250:
		unlock_medal("years_50", silent)
	if elapsed_days >= 36500:
		unlock_medal("years_100", silent)

func format_playtime() -> String:
	var total := int(playtime_seconds)
	var hrs := total / 3600
	var mins := (total % 3600) / 60
	var secs := total % 60
	return "%02d:%02d:%02d" % [hrs, mins, secs]

func _ready() -> void:
	the_date = int(Time.get_unix_time_from_system())
	reset_new_game_state()

func reset_new_game_state() -> void:
	the_date = int(Time.get_unix_time_from_system())
	start_date = the_date
	has_entered_dvd_era = false
	has_entered_usb_era = false
	volunteers_sacrificed = 0
	days_at_rank_1 = 0
	playtime_seconds = 0.0
	is_paused = false
	is_first_run = true
	is_first_worker_paid = true
	is_first_worker_volunteer = true
	new_linux_users_daily = 50
	base_daily_users = 50
	max_media_mb = 700
	event_deck.clear()
	recent_events.clear()
	event_valence_streak = 0
	msg_text.clear()
	msg_date.clear()

	my_distro = DistroData.new()
	my_distro.version = 1
	my_distro.released_ver = 0
	my_distro.record_user_history()

	if not active_scenario_raw.is_empty():
		if not load_file_string(active_scenario_raw, false, active_scenario_name):
			active_scenario_raw = ""
			active_scenario_name = "Standard"
			build_initial_package_list()
			build_initial_distro_list()
	else:
		build_initial_package_list()
		build_initial_distro_list()
	
	triggered_milestones.clear()
	unlocked_medals.clear()

func build_initial_package_list() -> void:
	packages_available.clear()
	var T := PackageData.SoftwareType
	
	# Desktop Environments
	packages_available.append(PackageData.new("Midget", 2, "Lightweight, simple desktop environment.", true, 3, 20, 20, T.DESKTOP_ENVIRONMENT, 1))
	packages_available.append(PackageData.new("QDE", 3, "The Q Desktop Environment. Big. Slow. Lots and lots of desktop widgets.", true, 3, 10, 50, T.DESKTOP_ENVIRONMENT, 1))
	packages_available.append(PackageData.new("UCDE", 0, "The Ultra Confusing Desktop Environment. There are no icons. Only terminals.", true, 20, 1, 1, T.DESKTOP_ENVIRONMENT, 1))
	packages_available.append(PackageData.new("CinnamonToast", 2, "Warm, familiar desktop environment with a start menu right where you expect it.", true, 6, 16, 45, T.DESKTOP_ENVIRONMENT, 1))
	packages_available.append(PackageData.new("TileMaster 9000", 0, "Tiling window manager. Your mouse is now purely decorative.", true, 19, 5, 3, T.DESKTOP_ENVIRONMENT, 1))
	packages_available.append(PackageData.new("Retro95 DE", 1, "Looks suspiciously like a 1995 desktop. Nostalgic gray bevels everywhere.", true, 8, 14, 35, T.DESKTOP_ENVIRONMENT, 1))
	packages_available.append(PackageData.new("FeatherWM", 0, "Featherweight stacking window manager. Boots in 0.4 seconds on a toaster.", true, 16, 7, 2, T.DESKTOP_ENVIRONMENT, 1))
	packages_available.append(PackageData.new("BoxyDE", 1, "Crisp, snappy classic desktop that stays out of your way and sips RAM.", true, 9, 13, 18, T.DESKTOP_ENVIRONMENT, 1))
	packages_available.append(PackageData.new("CosmicShell", 3, "Brand-new desktop rewritten from scratch in a memory-safe language. Shiny and occasionally spicy.", true, 13, 15, 140, T.DESKTOP_ENVIRONMENT, 1))
	packages_available.append(PackageData.new("WobblyWindowz", 4, "3D spinning desktop cubes and flaming windows. Mandatory for 2007 YouTube videos.", true, 7, 16, 220, T.DESKTOP_ENVIRONMENT, 1))
	# Web Browsers
	packages_available.append(PackageData.new("FlamingRodent", 4, "A big, powerful web browser. Lots of features and lots of extensions.", true, 3, 15, 10, T.WEB_BROWSER, 1))
	packages_available.append(PackageData.new("ShmoogleShrome", 2, "Lightweight and superfast web browser.", true, 3, 10, 10, T.WEB_BROWSER, 1))
	packages_available.append(PackageData.new("Text-O-Web", 0, "A Text-only web browser that runs in the Terminal.", true, 20, 0, 1, T.WEB_BROWSER, 1))
	packages_available.append(PackageData.new("MidoriMint", 1, "Speedy lightweight browser built for netbooks and ancient laptops.", true, 8, 9, 14, T.WEB_BROWSER, 1))
	packages_available.append(PackageData.new("BraveSirRobin", 2, "Privacy-focused browser that boldly runs away from trackers.", true, 7, 13, 85, T.WEB_BROWSER, 1))
	packages_available.append(PackageData.new("BloatBrowse", 4, "Eats 8 GB of RAM just to render a grocery list, yet everyone uses it.", false, 0, 18, 240, T.WEB_BROWSER, 1))
	packages_available.append(PackageData.new("OnionPeeler", 1, "Routes your traffic through seventeen countries so nobody knows you're googling pizza recipes.", true, 17, 8, 95, T.WEB_BROWSER, 1))
	packages_available.append(PackageData.new("SeaOtter Suite", 2, "Web browser, email client, IRC, and HTML editor bolted together like it's 1999.", true, 12, 6, 65, T.WEB_BROWSER, 1))
	packages_available.append(PackageData.new("Vivaldissimo", 2, "A browser with 1,400 tab-tiling settings and a built-in kitchen sink.", false, 6, 12, 190, T.WEB_BROWSER, 1))
	# Office Suites
	packages_available.append(PackageData.new("ReallyFreeOffice", 4, "A big, powerful office suite.", true, 5, 15, 60, T.OFFICE_SUITE, 1))
	packages_available.append(PackageData.new("SpAnDeX", 1, "Hard to use and complicated way to build documents.", true, 15, 2, 3, T.OFFICE_SUITE, 1))
	packages_available.append(PackageData.new("OkayOffice", 1, "This office suite... is pretty ok.", true, 10, 10, 40, T.OFFICE_SUITE, 1))
	packages_available.append(PackageData.new("TinyWrite", 0, "Fast, no-nonsense word processor. Opens instantly without a splash screen.", true, 7, 11, 9, T.OFFICE_SUITE, 1))
	packages_available.append(PackageData.new("MegaSheet Studio", 3, "Enterprise spreadsheet and presentation powerhouse. Ships with 400 fonts.", false, 1, 17, 220, T.OFFICE_SUITE, 1))
	packages_available.append(PackageData.new("MarkDowner", 0, "Plain-text note and document writer. Real nerds don't need ribbons.", true, 16, 11, 8, T.OFFICE_SUITE, 1))
	packages_available.append(PackageData.new("OnlySheets", 2, "Pixel-perfect compatibility with corporate spreadsheets, at the cost of a chunky installer.", true, 5, 15, 310, T.OFFICE_SUITE, 1))
	packages_available.append(PackageData.new("PublishMaster", 3, "Desktop publishing suite for laying out zines, flyers, and 400-page Linux manuals.", true, 7, 9, 280, T.OFFICE_SUITE, 1))
	# Games
	packages_available.append(PackageData.new("PenguinZoomer", 1, "Race around and pretend that penguins are like cars.", true, 3, 8, 20, T.GAME, 1))
	packages_available.append(PackageData.new("FragBlast4000", 2, "Fancy 3D graphics and fast paced shooting of other people.", false, 1, 15, 120, T.GAME, 1))
	packages_available.append(PackageData.new("BurstABubble", 0, "There are bubbles. You hate bubbles. Pop those bubbles.", true, 0, 20, 25, T.GAME, 1))
	packages_available.append(PackageData.new("JustCards", 0, "It's a card game.", true, 0, 5, 20, T.GAME, 1))
	packages_available.append(PackageData.new("TapYerToes", 1, "Tap your toes to the beat of very boring music.", true, 0, 1, 15, T.GAME, 1))
	packages_available.append(PackageData.new("MineSweeperix", 0, "Click squares, dodge mines, pretend you're working on spreadsheets.", true, 4, 14, 3, T.GAME, 1))
	packages_available.append(PackageData.new("TuxRacer Classic", 1, "Slide down snowy mountains on your belly collecting herring.", true, 6, 15, 28, T.GAME, 1))
	packages_available.append(PackageData.new("CityMax", 2, "Design and run a very fancy city.", false, 0, 15, 120, T.GAME, 1))
	packages_available.append(PackageData.new("CouchTrainer", 3, "Teach a couch how to be a good couch.", true, 0, 5, 65, T.GAME, 1))
	packages_available.append(PackageData.new("SuperPenguinKart", 1, "High-octane 3D mascot kart racing with suspiciously slippery ice tracks.", true, 8, 15, 180, T.GAME, 1))
	packages_available.append(PackageData.new("BlockCrafter", 2, "Punch trees, stack cubes, forget what sunlight looks like.", false, 9, 19, 260, T.GAME, 1))
	packages_available.append(PackageData.new("SpaceWizard RPG", 4, "Massive open-world fantasy epic. Definitely needs a DVD (or three).", false, 6, 20, 650, T.GAME, 1))
	packages_available.append(PackageData.new("TransportTycoonix", 1, "Build an absurdly complex train network and accidentally lose an entire weekend.", true, 14, 15, 45, T.GAME, 1))
	packages_available.append(PackageData.new("AncientEmpires 0AD", 3, "Gorgeous historical real-time strategy game of ancient warfare.", true, 11, 13, 520, T.GAME, 1))
	packages_available.append(PackageData.new("VaporGameLauncher", 2, "Digital game store with a magical translation layer that runs Windews games on Linux.", false, 5, 20, 450, T.GAME, 1))
	packages_available.append(PackageData.new("CyberPenguin 2099", 5, "Neon-drenched open-world RPG. Requires an 8 GB USB drive and a fire extinguisher.", false, 4, 19, 1100, T.GAME, 1))
	packages_available.append(PackageData.new("RoguelikeASCII", 0, "You are an '@' fighting a 'D' in a dungeon. Somehow the deepest game ever made.", true, 20, 6, 2, T.GAME, 1))
	# Graphics Editing
	packages_available.append(PackageData.new("PixelPusher", 0, "A very simple image editor.", true, 1, 2, 2, T.GRAPHICS_EDITING, 1))
	packages_available.append(PackageData.new("QuickView", 0, "Instant image viewer and cropper. Opens JPEGs before you release the mouse button.", true, 6, 10, 5, T.GRAPHICS_EDITING, 1))
	packages_available.append(PackageData.new("The Dork", 2, "Robust, powerful graphics editor.", true, 5, 12, 65, T.GRAPHICS_EDITING, 1))
	packages_available.append(PackageData.new("Pictures-In-Folders", 0, "A simple photo gallery for organizing images.", true, 0, 8, 8, T.GRAPHICS_EDITING, 1))
	packages_available.append(PackageData.new("PainterMcPaint", 1, "Good for painting. Bad for anything else.", true, 0, 3, 150, T.GRAPHICS_EDITING, 1))
	packages_available.append(PackageData.new("VectorCraft", 2, "Scalable vector graphics suite for crisp logos and endless Bezier curves.", true, 9, 11, 75, T.GRAPHICS_EDITING, 1))
	packages_available.append(PackageData.new("BlendOMatic 3D", 3, "Full 3D modeling, animation, and rendering suite. Steep learning curve included.", true, 14, 16, 380, T.GRAPHICS_EDITING, 1))
	packages_available.append(PackageData.new("RawDarkroom", 2, "Professional RAW photography workflow tool with 900 confusing tone-curve sliders.", true, 10, 12, 160, T.GRAPHICS_EDITING, 1))
	packages_available.append(PackageData.new("SpriteForge", 1, "Dedicated pixel-art and animation studio for retro indie game devs.", true, 12, 13, 30, T.GRAPHICS_EDITING, 1))
	packages_available.append(PackageData.new("CADWorks Pro", 3, "Parametric 3D CAD suite for designing 3D-printed brackets and rocket parts.", true, 13, 11, 580, T.GRAPHICS_EDITING, 1))
	# Programming
	packages_available.append(PackageData.new("NanoPad", 0, "Friendly terminal text editor that politely prints the exit shortcut at the bottom.", true, 12, 13, 2, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("LunarBlackout", 4, "A good, flexible integrated development environment.", true, 10, 4, 120, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("JustPascal", 0, "Pascal programming tools.", true, 11, 1, 40, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("Lunduke Development Kit", 0, "The most awesome programming language. Ever.", true, 15, 15, 10, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("LargeTalk", 0, "Considered to be the Grand-daddy of programming tools.", true, 20, 2, 10, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("EchsCode", 7, "This is a terrible development environment. Nobody likes this or wants to use it.", false, 0, 0, 900, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("ElectronPad", 3, "A text editor that bundles an entire web browser just to edit READMEs.", true, 4, 18, 210, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("Vimacs", 0, "Combines two rival editors so nobody knows how to exit it.", true, 20, 7, 15, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("WhaleContainer", 2, "Solves 'works on my machine' by shipping your entire machine inside a container.", true, 15, 18, 260, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("Redot Engine", 1, "Lightweight, community-driven open-source game engine. Suspiciously familiar.", true, 16, 17, 180, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("MegaStudio IDE", 4, "Enterprise polyglot IDE that indexes your hard drive until the heat death of the universe.", false, 3, 17, 780, T.PROGRAMMING, 1))
	packages_available.append(PackageData.new("LocalLLM Runner", 3, "Runs a quantized AI assistant offline on your GPU. Melts laptops and fills USB sticks.", true, 18, 19, 1250, T.PROGRAMMING, 1))
	# Communication
	packages_available.append(PackageData.new("Mailinator", 1, "Super advanced email client.", true, 0, 12, 80, T.COMMUNICATION, 1))
	packages_available.append(PackageData.new("Chatchatchat", 1, "You know. For chatting.", true, 0, 5, 50, T.COMMUNICATION, 1))
	packages_available.append(PackageData.new("Fir", 0, "Terminal-only email client. ", true, 5, 1, 1, T.COMMUNICATION, 1))
	packages_available.append(PackageData.new("IRC-o-Matic", 3, "The only IRC client that matters.", true, 4, 2, 6, T.COMMUNICATION, 1))
	packages_available.append(PackageData.new("PigeonIM", 1, "Multi-protocol instant messenger uniting six chat networks nobody uses anymore.", true, 7, 12, 16, T.COMMUNICATION, 1))
	packages_available.append(PackageData.new("WhisperNet", 1, "Encrypted chat and voice app for the delightfully paranoid.", true, 11, 13, 70, T.COMMUNICATION, 1))
	packages_available.append(PackageData.new("FederateChat", 2, "Decentralized encrypted chat protocol. Explaining how federation works takes 45 minutes.", true, 15, 10, 90, T.COMMUNICATION, 1))
	packages_available.append(PackageData.new("GamerSpeak", 2, "Voice, video, and memes for gaming communities. Runs in a heavy web wrapper.", false, 2, 19, 210, T.COMMUNICATION, 1))
	packages_available.append(PackageData.new("VideoMeetup", 3, "Corporate video conferencing app. 'Sorry, I think you're on mute!'", false, 1, 16, 175, T.COMMUNICATION, 1))
	# Utility
	packages_available.append(PackageData.new("Calculator", 0, "You do want a calculator, don't you?", true, 0, 1, 1, T.UTILITY, 1))
	packages_available.append(PackageData.new("ZipZap Archiver", 0, "Extracts .tar.gz, .zip, and .7z without making you remember tar flags.", true, 8, 13, 6, T.UTILITY, 1))
	packages_available.append(PackageData.new("DiskSlicer", 0, "Graphical partition manager. Great for dual-booting or accidentally wiping drives.", true, 10, 11, 12, T.UTILITY, 1))
	packages_available.append(PackageData.new("SysPeek", 0, "Colorful terminal process monitor that makes you look like a movie hacker.", true, 13, 12, 4, T.UTILITY, 1))
	packages_available.append(PackageData.new("TimeVault Backup", 1, "Automated system snapshots so a bad update only ruins 5 minutes of your day.", true, 8, 14, 35, T.UTILITY, 1))
	packages_available.append(PackageData.new("VirtualBoxer", 2, "Run Windews inside Linux inside Linux just to prove you can.", true, 14, 16, 195, T.UTILITY, 1))
	packages_available.append(PackageData.new("PassVault", 0, "Offline encrypted password manager so you stop using 'password123'.", true, 15, 15, 18, T.UTILITY, 1))
	packages_available.append(PackageData.new("WineGlass Layer", 3, "Compatibility layer that lets legacy Windews apps run natively on Linux.", true, 13, 18, 340, T.UTILITY, 1))
	# Multimedia
	packages_available.append(PackageData.new("Video Player Thing", 1, "Plays videos. Sometimes. Then it crashes.", true, 0, 1, 10, T.MULTIMEDIA, 1))
	packages_available.append(PackageData.new("AmpBox Player", 0, "Classic skinnable MP3 player that really whips the penguin's tail.", true, 9, 14, 11, T.MULTIMEDIA, 1))
	packages_available.append(PackageData.new("vidCastGrabber", 1, "Downloads and plays video podcasts.", true, 0, 3, 55, T.MULTIMEDIA, 1))
	packages_available.append(PackageData.new("emTeeVee", 2, "Automatically generates music videos.", false, 0, 2, 120, T.MULTIMEDIA, 1))
	packages_available.append(PackageData.new("StreamCaster Pro", 2, "Live video broadcasting and screen recording studio for Linux streamers.", true, 9, 17, 160, T.MULTIMEDIA, 1))
	packages_available.append(PackageData.new("CinemaCut Studio", 3, "Non-linear video editor with Hollywood effects and dramatic render times.", true, 7, 15, 420, T.MULTIMEDIA, 1))
	packages_available.append(PackageData.new("SoundWave Studio", 1, "Multi-track audio recorder and podcast editor beloved by Linux podcasters.", true, 8, 16, 95, T.MULTIMEDIA, 1))
	packages_available.append(PackageData.new("SynthDAW Pro", 3, "Full digital audio workstation with virtual synths, drum machines, and 400 MB of samples.", true, 11, 14, 540, T.MULTIMEDIA, 1))

func build_initial_distro_list() -> void:
	other_distros.clear()
	# Matches StandardScenario embedded XML (which conMainMenu.Open loads)
	var std_distros := [
		["Ooboontoo", 100000, 12, "Midget;FlamingRodent;ReallyFreeOffice;PenguinZoomer;JustCards;Pictures-In-Folders;Mailinator;Chatchatchat;Calculator;Video Player Thing"],
		
		# --- NEW: Competitively Configured LCOS ---
		["LCOS", 85000, 2, "Midget;ShmoogleShrome;OkayOffice;CityMax;FragBlast4000;The Dork;PixelPusher;Lunduke Development Kit;IRC-o-Matic;Calculator"],
		# ------------------------------------------

		["FloppyBeanie", 50000, 16, "Midget;FlamingRodent;ReallyFreeOffice;SpAnDeX;PenguinZoomer;LunarBlackout"],
		["xTr333me", 25000, 7, "UCDE;Text-O-Web;SpAnDeX;FragBlast4000;PixelPusher;The Dork;LargeTalk;Fir;emTeeVee;vidCastGrabber"],
		["CuteLittleDoggy", 15000, 5, "QDE;FlamingRodent;ReallyFreeOffice;PenguinZoomer;Calculator;Video Player Thing"],
		["Trumpet", 1, 3, "Midget;QDE;ShmoogleShrome;Text-O-Web;ReallyFreeOffice;JustCards;Calculator"],
		["Kooboonotoo", 45000, 12, "QDE;FlamingRodent;ReallyFreeOffice;PenguinZoomer;BurstABubble;JustCards;The Dork;Calculator;Video Player Thing"],
		["LooseWare", 5000, 32, "Midget;FlamingRodent;OkayOffice;PixelPusher;Mailinator"],
		["OpenSnuggle", 500, 14, "QDE;ShmoogleShrome;ReallyFreeOffice;JustCards;Calculator"],
		["TeddyBearLinux", 50, 8, "Midget;FlamingRodent;OkayOffice;BurstABubble;Mailinator"],
		["RedundantLinux", 200, 7, "Midget;FlamingRodent;ReallyFreeOffice;PenguinZoomer;The Dork;Video Player Thing"],
		["Plebian", 8500, 3, "Midget;FlamingRodent;OkayOffice;The Dork;Mailinator;Calculator;Video Player Thing"],
		["b00nd0x", 2500, 75, "QDE;ShmoogleShrome;OkayOffice;FragBlast4000;PixelPusher;Fir"],
		["FreeHugz", 900, 1, "UCDE;FlamingRodent;OkayOffice;BurstABubble;The Dork;Mailinator"],
		["Derpnix", 800, 9, "Midget;ShmoogleShrome;SpAnDeX;OkayOffice;BurstABubble;PixelPusher"],
		["Unpronounceable", 1500, 3, "QDE;Text-O-Web;OkayOffice;JustCards;Mailinator;Fir"],
		["Lozenge", 4200, 5, "Midget;FlamingRodent;ReallyFreeOffice;PenguinZoomer;The Dork;Video Player Thing"],
		["Gat3way", 3350, 11, "UCDE;ShmoogleShrome;Text-O-Web;OkayOffice;The Dork;LargeTalk"],
		["Prune", 810, 9, "Midget;FlamingRodent;OkayOffice;PixelPusher;Mailinator"],
		["ChakaLaka", 2100, 3, "QDE;FlamingRodent;ReallyFreeOffice;The Dork"],
		["SunGlassesNix", 15, 2, "UCDE;Text-O-Web;SpAnDeX;OkayOffice;PenguinZoomer;PixelPusher;Calculator;Video Player Thing"],
		["nadrimajstorux", 90, 2, "FeatherWM;Text-O-Web;MarkDowner;JustPascal;SysPeek;AmpBox Player"],
		["Tauser Linux", 140, 2, "BoxyDE;BraveSirRobin;TinyWrite;TuxRacer Classic;PigeonIM;TimeVault Backup"],
		["Mattian", 65, 2, "Retro95 DE;ShmoogleShrome;TinyWrite;SuperPenguinKart;MineSweeperix;SoundWave Studio"]
	]
	for item in std_distros:
		var d := DistroData.new()
		d.name = item[0]
		d.users = item[1]
		d.version = item[2]
		d.released_ver = d.version - 1
		d.released_date = the_date
		d.load_in_packages_from_list(item[3])
		other_distros.append(d)
	_init_rival_ai(true)

func _init_rival_ai(stagger_dates: bool = false) -> void:
	for d in other_distros:
		if d.ai_personality.is_empty():
			var nerd := d.get_distro_nerd_cred()
			var pop := d.get_distro_package_popularity()
			var sz := d.get_distro_size_in_mb()
			var games := d.get_package_count_by_type(PackageData.SoftwareType.GAME)
			if nerd >= pop + 10:
				d.ai_personality = "nerd"
			elif games >= 2 and sz >= 300:
				d.ai_personality = "gaming"
			elif sz > 0 and sz <= 165:
				d.ai_personality = "minimalist"
			elif pop >= 55:
				d.ai_personality = "mainstream"
			else:
				d.ai_personality = "balanced"
		if d.ai_release_interval <= 0:
			match d.ai_personality:
				"nerd": d.ai_release_interval = randi_range(85, 135)
				"gaming": d.ai_release_interval = randi_range(100, 150)
				"mainstream": d.ai_release_interval = randi_range(130, 185)
				"minimalist": d.ai_release_interval = randi_range(135, 205)
				_: d.ai_release_interval = randi_range(115, 175)
			if stagger_dates and d.packages_included.size() > 0:
				d.released_date = the_date - randi_range(10, d.ai_release_interval - 10) * 86400
				d.released_bugs = d.get_distro_bugs()
		if d.user_history.is_empty():
			d.record_user_history()

func get_distro(i: int) -> DistroData:
	return my_distro if i == -1 else other_distros[i]

func get_package_index_from_name(pkg_name: String) -> int:
	for i in range(packages_available.size()):
		if packages_available[i].name == pkg_name:
			return i
	return -1

func get_total_workers_paid_for_package(at_index: int) -> int:
	var total := my_distro.get_workers_paid_for_package(at_index)
	for d in other_distros:
		total += d.get_workers_paid_for_package(at_index)
	return total

func get_total_workers_volunteers_for_package(at_index: int) -> int:
	var total := my_distro.get_workers_volunteers_for_package(at_index)
	for d in other_distros:
		total += d.get_workers_volunteers_for_package(at_index)
	return total

# --- DAILY SIMULATION LOOP ---

func increment_by_a_day() -> void:
	if is_paused:
		return

	the_date += 86400

	# --- 10-Year DVD Era Transition (3650 days) ---
	if not has_entered_dvd_era and (the_date - start_date) >= 3650 * 86400:
		has_entered_dvd_era = true
		max_media_mb = 4700
		triggered_milestones.erase("media_size_warn")
		for pkg in packages_available:
			var growth := randf_range(1.10, 1.20)
			pkg.size_in_mb = maxi(1, roundi(float(pkg.size_in_mb) * growth))
		show_message("10 years have passed! CD-ROMs are out and 4.7 GB DVDs are the new standard. Software bloat has kicked in—packages are 10-20% larger, but ISOs up to 4700 MB are now acceptable!")

	# --- 20-Year USB Flash Drive Era Transition (7300 days) ---
	if not has_entered_usb_era and (the_date - start_date) >= 7300 * 86400:
		has_entered_usb_era = true
		has_entered_dvd_era = true
		max_media_mb = 8192
		triggered_milestones.erase("media_size_warn")
		for pkg in packages_available:
			var growth := randf_range(1.10, 1.20)
			pkg.size_in_mb = maxi(1, roundi(float(pkg.size_in_mb) * growth))
		show_message("20 years have passed! Optical drives are extinct and 8 GB USB flash drives are the new standard. Software bloat continues—packages are 10-20% larger, but ISOs up to 8192 MB (8 GB) are now acceptable!")

	if my_distro.released_ver > 0:
		var my_rank := _get_my_rank()
		if my_rank == 1:
			days_at_rank_1 += 1
		else:
			days_at_rank_1 = 0
		if my_rank <= 10:
			trigger_milestone("top_10", "Incredible! %s has just broken into the Top 10 on DistroRank! You're in the big leagues now!" % my_distro.name)
		if my_rank == 1:
			trigger_milestone("rank_1", "STOP THE PRESSES! %s is officially #1 on DistroRank! You've conquered the Linux world! (Try not to let it go to your head.)" % my_distro.name)
		if my_distro.users >= 100000:
			trigger_milestone("users_100k", "100,000 users! %s isn't just a hobby project anymore—you're a legitimate Linux powerhouse!" % my_distro.name)
		if my_distro.released_ver >= 10:
			trigger_milestone("ver_10", "Version 10.0 of %s! Most distros get abandoned after version 1.2. Your stubbornness is truly inspiring." % my_distro.name)
		if my_distro.packages_included.size() > 0 and my_distro.get_distro_bugs() == 0:
			trigger_milestone("zero_bugs", "Wow! Your workers just squashed the very last bug in %s! A zero-bug Linux distro... I never thought I'd see the day! (Enjoy it before they find more tomorrow.)" % my_distro.name)
		check_medals()

	# Gentle mean reversion for daily Linux adoption rate every ~30 days (prevents runaway inflation)
	var elapsed_days_total := int(maxf(0.0, float(the_date - start_date) / 86400.0))
	if elapsed_days_total > 0 and elapsed_days_total % 30 == 0:
		if new_linux_users_daily > base_daily_users:
			var cool := maxi(1, int((new_linux_users_daily - base_daily_users) / 15.0))
			new_linux_users_daily = maxi(base_daily_users, new_linux_users_daily - cool)
		elif new_linux_users_daily < base_daily_users:
			var warm := maxi(1, int((base_daily_users - new_linux_users_daily) / 10.0))
			new_linux_users_daily = mini(base_daily_users, new_linux_users_daily + warm)

	new_day_new_users()
	new_day_new_workers()
	new_day_new_bugs()
	new_day_new_productivity()
	_update_rival_ai()
	random_event()

	stats_updated.emit()

func _get_rival_rank(d: DistroData) -> int:
	var rank := 1
	if my_distro != null and my_distro.users > d.users:
		rank += 1
	for other in other_distros:
		if other != d and other.users > d.users:
			rank += 1
	return rank

func _pick_active_rival() -> DistroData:
	var active: Array[DistroData] = []
	for d in other_distros:
		if d.packages_included.size() > 0 and d.users > 0:
			active.append(d)
	if active.is_empty():
		return null
	return active.pick_random()

func _pick_contender_rival() -> DistroData:
	var active: Array[DistroData] = []
	for d in other_distros:
		if d.packages_included.size() > 0 and d.users > 0:
			active.append(d)
	if active.is_empty():
		return null
	active.sort_custom(func(a: DistroData, b: DistroData) -> bool: return a.users > b.users)
	if randi_range(1, 10) <= 7:
		var top_n := mini(12, active.size())
		return active[randi_range(0, top_n - 1)]
	return active.pick_random()

func _rival_taste_bias(distro_name: String, pkg_name: String) -> float:
	var h := absi((distro_name + ":" + pkg_name).hash()) % 801
	return (float(h) / 100.0) - 4.0

func _get_rival_size_budget(d: DistroData) -> int:
	if d.ai_personality == "minimalist":
		var min_cap := 1600 if has_entered_usb_era else (850 if has_entered_dvd_era else 260)
		return mini(max_media_mb, min_cap)
	return maxi(200, int(float(max_media_mb) * 0.94))

func _score_package_for_rival(d: DistroData, p: PackageData, size_budget: int, is_currently_included: bool = false) -> float:
	if p.is_abandoned:
		return -60.0

	var T := PackageData.SoftwareType
	var cat_count := d.get_package_count_by_type(p.type_of_software)
	if is_currently_included:
		cat_count = maxi(0, cat_count - 1)

	var size_ratio := float(p.size_in_mb) / maxf(100.0, float(size_budget))
	var size_weight := 14.0
	var score := float(p.popularity) * 1.4 + float(p.nerd_cred) * 1.1 - float(p.bugs) * 3.5

	match d.ai_personality:
		"nerd":
			size_weight = 18.0
			score += float(p.nerd_cred) * 1.6 - (22.0 if not p.is_open_source else 0.0)
			if p.type_of_software in [T.PROGRAMMING, T.UTILITY]:
				score += 6.0
		"mainstream":
			size_weight = 10.0
			score += float(p.popularity) * 1.6
			if p.popularity <= 2:
				score -= 4.0
		"minimalist":
			size_weight = 38.0
			if p.size_in_mb <= 35 and (p.popularity + p.nerd_cred) >= 12:
				score += 14.0
		"gaming":
			size_weight = 10.0
			if p.type_of_software == T.GAME or p.type_of_software == T.MULTIMEDIA:
				score += 20.0
			elif p.type_of_software == T.UTILITY and p.popularity >= 15:
				score += 8.0
		_:
			size_weight = 14.0
			score -= float(p.bugs) * 2.0

	score -= size_ratio * size_weight

	# Category coverage & saturation control so rivals build coherent distros instead of stacking 4 DEs
	match p.type_of_software:
		T.DESKTOP_ENVIRONMENT:
			score += 32.0 if cat_count == 0 else -28.0 * float(cat_count)
		T.WEB_BROWSER:
			score += 28.0 if cat_count == 0 else -18.0 * float(cat_count)
		T.OFFICE_SUITE:
			score += 22.0 if cat_count == 0 else -14.0 * float(cat_count)
		T.GAME:
			if cat_count == 0:
				score += 18.0
			elif d.ai_personality != "gaming" and cat_count >= 2:
				score -= 4.0 * float(cat_count - 1)
			elif d.ai_personality == "gaming" and cat_count >= 5:
				score -= 4.0 * float(cat_count - 4)
		_:
			if cat_count == 0:
				score += 16.0
			elif cat_count >= 2:
				score -= 5.0 * float(cat_count - 1)

	score += _rival_taste_bias(d.name, p.name)
	return score

func _update_rival_ai() -> void:
	if packages_available.is_empty() or my_distro == null or my_distro.released_ver <= 0:
		return
	for d in other_distros:
		if d.packages_included.is_empty():
			continue
		if d.ai_release_interval <= 0:
			_init_rival_ai(false)
		# Targeted background bug maintenance scaled by distro size (prioritizes buggiest package)
		if d.users >= 1000:
			var fix_chance := clampi(220 - int(log(float(d.users)) * 14.0), 55, 165)
			if randi_range(1, fix_chance) == 1:
				var min_bugs := 1 if _get_rival_rank(d) <= 5 else 2
				var buggiest_idx := -1
				var max_bugs := min_bugs - 1
				for pkg_idx in d.packages_included:
					var b := packages_available[pkg_idx].bugs
					if b > max_bugs:
						max_bugs = b
						buggiest_idx = pkg_idx
				if buggiest_idx != -1:
					packages_available[buggiest_idx].remove_a_bug()
		# Periodic release & lineup adaptation
		if d.get_distro_age_in_days() >= d.ai_release_interval:
			_rival_release_and_adapt(d)

func _pick_best_rival_candidate(d: DistroData, size_budget: int, cur_size: int) -> Dictionary:
	var best_candidates: Array[Dictionary] = []
	for i in range(packages_available.size()):
		if d.is_package_in_distro(i):
			continue
		var p := packages_available[i]
		if cur_size + p.size_in_mb > size_budget:
			continue
		var sc := _score_package_for_rival(d, p, size_budget, false)
		if sc > 6.0:
			best_candidates.append({"idx": i, "score": sc})
	if best_candidates.is_empty():
		return {}
	best_candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["score"] > b["score"])
	var top_n := mini(3, best_candidates.size())
	return best_candidates[randi_range(0, top_n - 1)]

func _rival_release_and_adapt(d: DistroData) -> void:
	var added_name := ""
	var dropped_name := ""
	var size_budget := _get_rival_size_budget(d)
	var under_pressure := d.new_user_change < 0
	var T := PackageData.SoftwareType

	# 1. Emergency trim if bloated past media budget (e.g. after 10/20-year bloat or +15MB event)
	while d.get_distro_size_in_mb() > size_budget and d.packages_included.size() > 3:
		var trim_idx := -1
		var trim_score := 999999.0
		for pkg_idx in d.packages_included:
			var p := packages_available[pkg_idx]
			var s := _score_package_for_rival(d, p, size_budget, true) - float(p.size_in_mb) * 0.05
			if s < trim_score:
				trim_score = s
				trim_idx = pkg_idx
		if trim_idx == -1:
			break
		if dropped_name.is_empty():
			dropped_name = packages_available[trim_idx].name
		d.remove_package_from_distro(trim_idx)

	# 2. Drop abandoned or severely buggy (7+ bugs) packages
	var toxic_idx := -1
	var toxic_score := 999999.0
	for pkg_idx in d.packages_included:
		var p := packages_available[pkg_idx]
		if p.is_abandoned or p.bugs >= 7:
			var s := _score_package_for_rival(d, p, size_budget, true)
			if s < toxic_score:
				toxic_score = s
				toxic_idx = pkg_idx
	if toxic_idx != -1 and d.packages_included.size() > 3:
		if dropped_name.is_empty():
			dropped_name = packages_available[toxic_idx].name
		d.remove_package_from_distro(toxic_idx)

	# 3. Smart upgrade swap (replace weakest / redundant package if a clearly better upgrade fits)
	var swaps_to_try := 2 if under_pressure else 1
	for _s in range(swaps_to_try):
		if d.packages_included.size() <= 3:
			break
		var weakest_idx := -1
		var weakest_score := 999999.0
		for pkg_idx in d.packages_included:
			var p := packages_available[pkg_idx]
			var s := _score_package_for_rival(d, p, size_budget, true)
			if s < weakest_score:
				weakest_score = s
				weakest_idx = pkg_idx
		if weakest_idx == -1:
			break
		var weak_pkg := packages_available[weakest_idx]
		var size_without_weak := d.get_distro_size_in_mb() - weak_pkg.size_in_mb
		var best_up := _pick_best_rival_candidate(d, size_budget, size_without_weak)
		if not best_up.is_empty() and float(best_up["score"]) >= weakest_score + 10.0:
			var is_sole_core := weak_pkg.type_of_software in [T.DESKTOP_ENVIRONMENT, T.WEB_BROWSER] and d.get_package_count_by_type(weak_pkg.type_of_software) <= 1
			var new_pkg := packages_available[int(best_up["idx"])]
			if not is_sole_core or new_pkg.type_of_software == weak_pkg.type_of_software:
				if dropped_name.is_empty():
					dropped_name = weak_pkg.name
				d.remove_package_from_distro(weakest_idx)
				d.add_package_to_distro(int(best_up["idx"]))
				if added_name.is_empty():
					added_name = new_pkg.name

	# 4. Growth & era expansion scaled by media headroom (no tiny CD-era cap holding back Top 4 rivals!)
	var max_pkgs := 34 if has_entered_usb_era else (26 if has_entered_dvd_era else 18)
	if d.ai_personality == "minimalist":
		max_pkgs = 18 if has_entered_usb_era else (14 if has_entered_dvd_era else 10)
	var fill_ratio := float(d.get_distro_size_in_mb()) / maxf(1.0, float(size_budget))
	var adds_to_try := 1
	if (has_entered_dvd_era or has_entered_usb_era) and fill_ratio < 0.55:
		adds_to_try = 3
	elif fill_ratio < 0.70 or under_pressure:
		adds_to_try = 2

	for _attempt in range(adds_to_try):
		if d.packages_included.size() >= max_pkgs:
			break
		var pick := _pick_best_rival_candidate(d, size_budget, d.get_distro_size_in_mb())
		if pick.is_empty():
			break
		var chosen_idx: int = int(pick["idx"])
		d.add_package_to_distro(chosen_idx)
		if added_name.is_empty():
			added_name = packages_available[chosen_idx].name

	# 5. Ship the new release (+5 base hype, +3 polish bonus if cleaner than previous release)
	var prev_bugs := d.released_bugs
	var had_prev := d.released_ver > 0
	d.hype += 5
	if had_prev and d.get_distro_bugs() < prev_bugs:
		d.hype += 3
	d.release_new_version()

	# Reactive cadence: tighten cycle when losing users, otherwise normal jitter
	if under_pressure:
		d.ai_release_interval = clampi(d.ai_release_interval - randi_range(10, 20), 80, 215)
	else:
		d.ai_release_interval = clampi(d.ai_release_interval + randi_range(-12, 15), 85, 215)

	# 6. Focused announcements: Top 5 or direct neighbors (±2 ranks of player) with meaningful news
	var rival_rank := _get_rival_rank(d)
	var my_rank := _get_my_rank()
	var is_relevant := rival_rank <= 5 or absi(rival_rank - my_rank) <= 2
	if is_relevant:
		if not added_name.is_empty() and not dropped_name.is_empty():
			show_message("%s shipped version %d.0 — dropped %s and added %s!" % [d.name, d.released_ver, dropped_name, added_name])
		elif not added_name.is_empty():
			show_message("%s released version %d.0 featuring %s!" % [d.name, d.released_ver, added_name])
		elif not dropped_name.is_empty():
			show_message("%s released version %d.0 and trimmed %s from its ISO." % [d.name, d.released_ver, dropped_name])
		elif d.released_ver % 5 == 0:
			show_message("%s shipped milestone version %d.0!" % [d.name, d.released_ver])

func _get_my_rank() -> int:
	if my_distro == null:
		return 999
	var rank: int = 1
	for d in other_distros:
		if d.users > my_distro.users:
			rank += 1
	return rank

func new_day_new_bugs() -> void:
	for pkg in packages_available:
		var roll_max := 50 if pkg.is_abandoned else 150
		if randi_range(0, roll_max) == 1:
			pkg.bugs += 1

func new_day_new_productivity() -> void:
	for i in range(packages_available.size()):
		var vols := get_total_workers_volunteers_for_package(i)
		if vols > 0:
			var upper_vol := int(100.0 / vols)
			if upper_vol <= 0 or randi_range(0, upper_vol) == 1:
				packages_available[i].remove_a_bug()
		var paid := get_total_workers_paid_for_package(i)
		if paid > 0:
			var upper_paid := int(50.0 / paid)
			if upper_paid <= 0 or randi_range(0, upper_paid) == 1:
				packages_available[i].remove_a_bug()

func new_day_new_workers() -> void:
	# --- PAID WORKERS (diminishing returns past 5 workers) ---
	var target_paid := 0
	if my_distro.users >= 5000:
		target_paid = 5 + roundi(4.0 * log(1.0 + float(my_distro.users - 5000) / 3000.0))
	else:
		target_paid = roundi(float(my_distro.users) / 1000.0)
	if my_distro.workers_paid < target_paid:
		var paid_roll := 150 + my_distro.workers_paid * 12
		if randi_range(0, paid_roll) == 1:
			var shortfall := target_paid - my_distro.workers_paid
			var hired_amount := randi_range(1, mini(shortfall, 3))
			my_distro.workers_paid += hired_amount
			
			if is_first_worker_paid:
				is_first_worker_paid = false
				mark_milestone("first_paid")
				show_message("You've been growing so much, you can now afford your first paid worker!  A paid worker can get twice as much done in a day than a volunteer!")
			else:
				var s := "s" if hired_amount > 1 else ""
				var paid_msgs = [
					"You secured %d new paid worker%s today! Put them to work!",
					"Budget approved! We just hired %d paid worker%s to squash some bugs.",
					"Good news! %d new paid worker%s signed on this morning. Time to assign them to a package.",
					"%d new paid worker%s joined the payroll. Let's get them coding!"
				]
				show_message(paid_msgs.pick_random() % [hired_amount, s])

	# --- VOLUNTEERS (diminishing returns + negative-log sacrifice slowdown) ---
	var target_vol := 0
	if my_distro.users >= 400:
		target_vol = 20 + roundi(14.0 * log(1.0 + float(my_distro.users - 400) / 250.0))
	else:
		target_vol = roundi(float(my_distro.users) / 20.0)
	if my_distro.workers_volunteers < target_vol:
		var sac_penalty := roundi(25.0 * log(1.0 + float(volunteers_sacrificed)))
		var vol_roll := 50 + my_distro.workers_volunteers * 2 + sac_penalty
		if randi_range(0, vol_roll) == 1:
			var shortfall := target_vol - my_distro.workers_volunteers
			var max_batch := 8 if my_distro.workers_volunteers < 25 else 4
			var hired_amount := randi_range(1, mini(shortfall, max_batch))
			my_distro.workers_volunteers += hired_amount
			
			if is_first_worker_volunteer:
				is_first_worker_volunteer = false
				mark_milestone("first_volunteer")
				show_message("You just got your first volunteer!  You can assign workers to fix bugs on any package you like by using the 'Assign Workers' button.")
			else:
				var s := "s" if hired_amount > 1 else ""
				var vol_msgs = [
					"Awesome! %d new volunteer%s joined the project today. Assign them to a package to speed up bug fixes!",
					"The community is growing! %d new volunteer%s decided to help out today.",
					"Great news! We just got %d new volunteer%s offering their free time for the distro.",
					"%d open-source enthusiast%s just volunteered to join your ranks. Put them to good use!"
				]
				show_message(vol_msgs.pick_random() % [hired_amount, s])

func new_day_new_users() -> void:
	var share := int(new_linux_users_daily / 5.0)
	var for_nerd_cred := share
	var for_popularity := share
	var for_size := share
	var for_bug_count := share

	my_distro.process_hype()
	for d in other_distros:
		d.process_hype()

	my_distro.new_user_change = 0
	for d in other_distros:
		d.new_user_change = 0

	# Nerd Cred
	my_distro.new_user_change += int(for_nerd_cred * (my_distro.get_distro_nerd_cred_percentage() * 10.0))
	for d in other_distros:
		if not d.packages_included.is_empty():
			d.new_user_change += int(for_nerd_cred * (d.get_distro_nerd_cred_percentage() * 10.0))

	# Package Popularity
	my_distro.new_user_change += int(for_popularity * (my_distro.get_distro_package_popularity_percentage() * 10.0))
	for d in other_distros:
		if not d.packages_included.is_empty():
			d.new_user_change += int(for_popularity * (d.get_distro_package_popularity_percentage() * 10.0))

	# Size
	my_distro.new_user_change -= int((for_size * my_distro.get_distro_size_in_mb_percentage()) * 3.0)
	for d in other_distros:
		if not d.packages_included.is_empty():
			d.new_user_change -= int((for_size * d.get_distro_size_in_mb_percentage()) * 3.0)

	# Bigger than media limit penalty (700MB CD by default, 4700MB in DVD era)
	if my_distro.get_distro_size_in_mb() > max_media_mb:
		my_distro.new_user_change -= int(my_distro.users / 100.0)
		trigger_milestone("media_size_warn", "The ISO for %s is over %d MB! It will no longer fit on standard media. Some users with older hardware might look elsewhere." % [my_distro.name, max_media_mb])
	for d in other_distros:
		if d.get_distro_size_in_mb() > max_media_mb:
			d.new_user_change -= int(d.users / 100.0)

	# Stale release penalty past 180 days (progressive user bleed + hype erosion)
	if my_distro.released_ver > 0:
		var age := my_distro.get_distro_age_in_days()
		if age > 180:
			var overdue := age - 180
			var bleed_pct := minf(0.015, float(overdue) / 18000.0)
			my_distro.new_user_change -= maxi(5, int(float(my_distro.users) * bleed_pct))
			if overdue % 15 == 1:
				my_distro.hype -= 3
			trigger_milestone("stale_release_warn", "It's been over 180 days since your last release of %s! Users are bleeding away to fresher distros—ship a new version soon!" % my_distro.name)

	# Bug Count
	my_distro.new_user_change -= int(for_bug_count * my_distro.get_distro_bug_percentage())
	for d in other_distros:
		if not d.packages_included.is_empty():
			d.new_user_change -= int(for_bug_count * d.get_distro_bug_percentage())

	# Hype
	my_distro.new_user_change += my_distro.hype * 2
	for d in other_distros:
		if not d.packages_included.is_empty():
			d.new_user_change += d.hype * 2

	# Balanced random fluctuation (empty 0-package distros do not gain phantom users)
	my_distro.new_user_change += randi_range(-12, 12)
	for d in other_distros:
		if not d.packages_included.is_empty():
			d.new_user_change += randi_range(-12, 12)

	# Clamp ranges
	my_distro.new_user_change = clampi(my_distro.new_user_change, -255, 265)
	for d in other_distros:
		d.new_user_change = clampi(d.new_user_change, -255, 255)

	# Apply and floor at 0, then record daily user history for 30-day trend graphs
	my_distro.users = maxi(0, my_distro.users + my_distro.new_user_change)
	my_distro.record_user_history()
	for d in other_distros:
		d.users = maxi(0, d.users + d.new_user_change)
		d.record_user_history()

const TOTAL_RANDOM_EVENTS := 80

func _refill_event_deck() -> void:
	event_deck.clear()
	for i in range(1, TOTAL_RANDOM_EVENTS + 1):
		event_deck.append(i)
	event_deck.shuffle()

func _get_event_valence(ev_id: int, target: DistroData) -> int:
	# Returns +1 if net positive for player, -1 if net negative for player, 0 if neutral/world
	var is_player := (target == my_distro)
	if ev_id in [28, 33, 40, 49, 54, 59, 68]:
		return 1
	if ev_id in [17, 23, 37, 50, 78, 79, 80]:
		return -1
	if ev_id in [65, 66, 67, 70, 74]:
		return -1 # Big rival windfall = competitive pressure on player
	if ev_id == 73:
		return 1 # Rival telemetry backlash helps player
	if ev_id in [4, 24, 41]:
		return 1
	if ev_id in [5, 76, 77]:
		return -1
	if ev_id in [1, 3, 7, 8, 9, 14, 15, 16, 26, 30, 32, 35, 38, 43, 45, 47, 53, 57, 60, 69, 72, 75]:
		return 1 if is_player else -1
	if ev_id in [2, 6, 10, 11, 12, 13, 18, 25, 27, 29, 34, 46, 48, 51, 52, 58]:
		return -1 if is_player else 1
	return 0

func random_event() -> void:
	if my_distro.released_ver <= 0 or packages_available.is_empty():
		return

	# Encounter check (~7.1% daily chance -> ~26 real events/year with zero dead fizzles)
	if randi_range(1, 14) != 1:
		return

	var active_rivals: Array[DistroData] = []
	for d in other_distros:
		if d.packages_included.size() > 0:
			active_rivals.append(d)

	# Storyteller pacing: prevent long streaks and add subtle King-of-the-Hill tension
	var my_rank := _get_my_rank()
	var avoid_valence := 0
	if event_valence_streak >= 2:
		avoid_valence = 1
	elif event_valence_streak <= -2:
		avoid_valence = -1
	elif my_rank == 1 and randi_range(1, 5) == 1:
		avoid_valence = 1
	elif my_rank > 15 and event_valence_streak <= -1 and randi_range(1, 2) == 1:
		avoid_valence = -1

	var deferred: Array[int] = []
	for attempt in range(18):
		if event_deck.is_empty():
			_refill_event_deck()
		var the_event: int = event_deck.pop_back()
		if the_event in recent_events and attempt < 14:
			deferred.append(the_event)
			continue

		var target: DistroData = my_distro
		if not active_rivals.is_empty() and randi_range(1, 4) != 1:
			target = active_rivals.pick_random()
		var rival_target: DistroData = _pick_contender_rival()

		var val := _get_event_valence(the_event, target)
		# If Storyteller wants to break a streak on a shared target event, gently flip target between player/rival
		if avoid_valence != 0 and val == avoid_valence and not active_rivals.is_empty():
			var alt_target: DistroData = active_rivals.pick_random() if target == my_distro else my_distro
			if _get_event_valence(the_event, alt_target) != avoid_valence:
				target = alt_target
				val = _get_event_valence(the_event, target)

		if avoid_valence != 0 and val == avoid_valence and attempt < 14:
			deferred.append(the_event)
			continue

		var pkg := packages_available[randi_range(0, packages_available.size() - 1)]
		var seq_before := _msg_seq
		_execute_event(the_event, target, rival_target, pkg)
		if _msg_seq > seq_before:
			recent_events.append(the_event)
			if recent_events.size() > 18:
				recent_events.pop_front()
			if val > 0:
				event_valence_streak = maxi(1, event_valence_streak + 1)
			elif val < 0:
				event_valence_streak = mini(-1, event_valence_streak - 1)
			elif event_valence_streak > 0:
				event_valence_streak -= 1
			elif event_valence_streak < 0:
				event_valence_streak += 1
			break

	# Return any deferred cards to the bottom of the deck so they stay in circulation
	for d_ev in deferred:
		event_deck.push_front(d_ev)

func _execute_event(the_event: int, target: DistroData, rival_target: DistroData, pkg: PackageData) -> void:
	var T := PackageData.SoftwareType

	match the_event:
		1:
			if target.released_ver > 0:
				target.hype += 20
				show_message("%s version %d.0 was reviewed on the Linux Action Show... and it got a big thumbs up!  This should give it a big boost!" % [target.name, target.released_ver])
		2:
			if target.released_ver > 0:
				target.hype -= 20 # Fixed Xojo bug where it used MyDistro.Hype - 20
				show_message("%s version %d.0 was reviewed on the Linux Action Show... and... they compared it to stinky cheese. Not ideal..." % [target.name, target.released_ver])
		3:
			if target.released_ver > 0 and target.get_distro_age_in_days() > 30:
				target.hype += 15
				show_message("%s version %d.0 was reviewed in a popular Linux Magazine... and they liked it!  Way to go!  Time to get that article framed!" % [target.name, target.released_ver])
		4:
			new_linux_users_daily += 20
			show_message("A new version of Windews is released. Nobody likes it. More new users are switching to Linux!  All Linux Distros rejoice!")
		5:
			new_linux_users_daily = maxi(10, new_linux_users_daily - 20)
			show_message("A new version of Windews is released. And... and... this one is pretty good. People aren't switching to Linux quite so much...")
		6:
			if target.has_non_open_source_packages():
				target.hype -= 20
				show_message("%s's usage of non-Open Source software has caused some guy to declare it 'Negative in the freedom dimension'. You have no idea what that means." % target.name)
		7:
			if target.get_distro_nerd_cred() > 40:
				target.hype += 20
				show_message("%s's high Nerd Cred has resulted in some great word of mouth publicity among the Nerd Elite." % target.name)
		8:
			if target.get_distro_package_popularity() > 40:
				target.hype += 20
				show_message("%s's use of some of the most popular software has made it easy for people to switch to %s, resulting in a surge in users." % [target.name, target.name])
		9:
			if target.get_distro_size_in_mb() < 40:
				target.hype += 20
				show_message("%s's super small, lightweight Distro has earned a reputation as being great for older hardware." % target.name)
		10:
			if target.get_distro_size_in_mb() > max_media_mb + 100:
				target.hype -= 20
				var media_name := "USB flash drive" if has_entered_usb_era else ("DVD" if has_entered_dvd_era else "CD")
				show_message("%s's users are annoyed at the fact that it will not fit on a single %s." % [target.name, media_name])
		11:
			if target.get_package_count_by_type(T.DESKTOP_ENVIRONMENT) == 0:
				target.hype -= 20
				show_message("Woops. %s has no Desktop Environment. Some people find those useful." % target.name)
		12:
			if target.get_package_count_by_type(T.GAME) == 0:
				target.hype -= 20
				show_message("The lack of any games in %s has earned it the reputation of 'The Most Boringest Linux Distro Ever'." % target.name)
		13:
			if target.get_package_count_by_type(T.OFFICE_SUITE) == 0:
				target.hype -= 20
				show_message("People on the internet are making fun of %s for not having an Office Suite." % target.name)
		14:
			if target.get_package_count_by_type(T.GAME) > 4:
				target.hype += 20
				show_message("%s is earning a reputation as 'Super Duper Fun' due to its wide selection of games." % target.name)
		15:
			if target.get_package_count_by_type(T.PROGRAMMING) > 3:
				target.hype += 20
				show_message("Programmers are raving about %s, calling it 'A Coders Paradise'." % target.name)
		16:
			if target.get_package_count_by_type(T.GRAPHICS_EDITING) > 3:
				target.hype += 20
				show_message("Graphic designers and artists are switching to %s in droves." % target.name)
		17:
			if my_distro.get_distro_age_in_days() > 182:
				my_distro.hype -= 25
				show_message("It's been quite a long time since you've had a new release... your users are beginning to look elsewhere...")
		18:
			if target.get_package_count_by_type(T.WEB_BROWSER) == 0:
				target.hype -= 20
				show_message("%s has no web browser. Seriously. It's like living in the dark ages." % target.name)
		19:
			pkg.version += 1
			pkg.popularity += 1
			show_message("%s has been updated to version %d.0. Popularity increased!" % [pkg.name, pkg.version])
		20:
			pkg.version += 1
			pkg.nerd_cred += 1
			show_message("%s has been updated to version %d.0. Nerd cred increased!" % [pkg.name, pkg.version])
		21:
			pkg.version += 1
			pkg.bugs += 6
			show_message("%s has been updated to version %d.0. Unfortunately it is super buggy." % [pkg.name, pkg.version])
		22:
			pkg.version += 1
			pkg.bugs = 0
			show_message("%s has been updated to version %d.0. The developers managed to fix all known bugs!" % [pkg.name, pkg.version])
		23:
			if my_distro.released_ver > 0:
				my_distro.hype -= 15
				show_message("Bryan's goats have wandered into your yard and chewed through your Ethernet cables. Your website goes down for a day.")
		24:
			new_linux_users_daily += 15
			show_message("Someone on the internet declared this 'The Year of the Linux Desktop'—and weirdly, people actually believed them! Daily new Linux users increased!")
		25:
			if target.released_ver > 0:
				target.hype -= 15
				show_message("A 400-page forum flamewar broke out over %s's choice of init system. Nobody won, and everyone is exhausted." % target.name)
		26:
			if target.released_ver > 0:
				target.hype += 20
				show_message("Bryan did a 2-hour livestream ranting about how much he loves %s's retro aesthetics. Hype is surging!" % target.name)
		27:
			if target.released_ver > 0:
				target.hype -= 15
				show_message("%s switched to a new universal container package format. Apps now take 14 seconds to open a calculator." % target.name)
		28:
			if my_distro.released_ver > 0:
				my_distro.workers_paid += 1
				show_message("A mysterious wealthy Linux fan just donated enough money to fund 1 new paid worker for %s! Put them to work!" % my_distro.name)
		29:
			if target.released_ver > 0:
				target.hype -= 10
				show_message("%s's download mirrors melted under traffic. Half the internet is stuck at 99%% on the ISO." % target.name)
		30:
			if target.released_ver > 0 and target.get_distro_bugs() <= 3:
				target.hype += 20
				show_message("Users are praising %s for being 'rock solid' and 'actually working after an update.' What a concept!" % target.name)
		31:
			pkg.bugs += 4
			show_message("A critical zero-day vulnerability was discovered in %s! It even has its own logo and theme song. (+4 bugs)" % pkg.name)
		32:
			if target.released_ver > 0:
				target.users += 250
				show_message("A local school district just switched all their computer labs to %s! (+250 users)" % target.name)
		33:
			if my_distro.released_ver > 0:
				my_distro.hype += 15
				show_message("Bryan's goats wandered into a rival distro's server room instead of yours this time. Your uptime looks fantastic by comparison!")
		# --- RANDOM GOOD & BAD LINUX-WORLD EVENTS ---
		34: # Bad: Social Media Defamation (-1% users)
			if target.released_ver > 0 and target.users > 0:
				var lost := maxi(1, roundi(float(target.users) * 0.01))
				target.users = maxi(0, target.users - lost)
				target.hype -= 15
				show_message("PR Disaster! A prominent %s maintainer posted something defamatory on social media. The backlash cost them %d users (1%%)!" % [target.name, lost])
		35: # Good: Viral Video (+1% users, +20 hype)
			if target.released_ver > 0:
				var gained := maxi(50, roundi(float(target.users) * 0.01))
				target.users += gained
				target.hype += 20
				show_message("A YouTuber's 'Why I Switched to %s' video just went viral! (+%d users, +20 hype)" % [target.name, gained])
		36: # Good: Weekend Bug-Squash-a-Thon
			if pkg.bugs > 0:
				var fixed := mini(pkg.bugs, 3)
				pkg.bugs -= fixed
				show_message("Volunteers hosted a weekend Bug-Squash-a-Thon for %s and squashed %d bugs!" % [pkg.name, fixed])
		37: # Bad: Patent Troll Lawsuit
			if my_distro.released_ver > 0:
				if my_distro.get_distro_worker_available_paid() > 0:
					my_distro.workers_paid -= 1
					show_message("A patent troll sued %s over 'clicking a button with a mouse.' Legal fees forced you to lay off 1 paid worker." % my_distro.name)
				else:
					my_distro.hype -= 15
					show_message("A patent troll threatened to sue %s. The community rallied, but the drama cost you 15 hype." % my_distro.name)
		38: # Good: University Adoption
			if target.released_ver > 0:
				target.users += 400
				target.hype += 10
				show_message("A major university's Computer Science department just standardized on %s for all lab machines! (+400 users)" % target.name)
		39: # Bad: Rogue Maintainer Push
			pkg.bugs += 5
			show_message("A rogue maintainer pushed an untested Friday-afternoon commit to %s. (+5 bugs)" % pkg.name)
		40: # Good: Hackathon Volunteer Surge
			if my_distro.released_ver > 0:
				my_distro.workers_volunteers += 3
				show_message("A local Linux User Group hosted an install-fest for %s. 3 new volunteers signed up to help!" % my_distro.name)
		41: # The Great Windews Outage (CrowdStrike nod)
			new_linux_users_daily += 25
			if my_distro.released_ver > 0:
				my_distro.hype += 10
			show_message("A bad update to a prominent closed-source cybersecurity product has taken out every online copy of Windews with it installed. Airports and banks are blue-screening worldwide. Linux is completely unaffected! (+25 daily Linux users)")
		42: # Stealthy Backdoor Caught (XZ Utils nod)
			pkg.nerd_cred += 2
			if pkg.bugs > 0:
				pkg.bugs -= 1
			show_message("An eagle-eyed developer noticed a 500ms login delay and caught a stealthy backdoor in %s before it hit stable! The open-source community breathes a massive sigh of relief. (+2 Nerd Cred)" % pkg.name)
		43: # Boutique Hardware Deal
			if target.released_ver > 0:
				target.users += 350
				target.hype += 15
				show_message("A boutique laptop manufacturer just announced they are shipping %s pre-installed on all new hardware! (+350 users, +15 hype)" % target.name)
		44: # Dependency Drama
			pkg.bugs += 3
			show_message("A grumpy developer unpublished a 10-line helper library in a huff, briefly breaking builds for %s. (+3 bugs)" % pkg.name)
		45: # Magazine Cover Disc
			if target.released_ver > 0:
				target.users += 150
				target.hype += 10
				show_message("A popular print computer magazine included %s on this month's cover disc! Old-school readers are installing it in droves. (+150 users)" % target.name)
		46: # Minimalist Logo Backlash
			if target.released_ver > 0:
				target.hype -= 15
				show_message("%s replaced its beloved classic logo with a flat, minimalist triangle. Longtime fans are furious. (-15 hype)" % target.name)
		47: # Readable Documentation
			if target.released_ver > 0:
				target.users += 200
				target.hype += 15
				show_message("Someone actually wrote clear, beginner-friendly documentation for %s instead of just telling newcomers to 'RTFM.' People are thrilled! (+200 users, +15 hype)" % target.name)
		48: # Expired SSL Cert
			if target.released_ver > 0:
				target.hype -= 10
				target.users = maxi(0, target.users - 100)
				show_message("%s forgot to renew its website's SSL certificate. Visitors are greeted by a terrifying red browser warning. (-100 users, -10 hype)" % target.name)
		49: # Kernel Speedup
			if my_distro.released_ver > 0:
				my_distro.hype += 15
				show_message("A wizardly kernel hacker submitted a patch that shaved 15%% off boot times. %s feels snappier than ever! (+15 hype)" % my_distro.name)
		50: # Volunteer Burnout
			if my_distro.released_ver > 0:
				if my_distro.get_distro_worker_available_volunteer() > 0:
					my_distro.workers_volunteers -= 1
					show_message("One of your volunteers burned out after reading too many bug reports and moved to the mountains to raise llamas. (-1 volunteer)")
				else:
					my_distro.hype -= 10
					show_message("Your community forums got a bit spicy over a minor UI tweak. Everyone needs a nap. (-10 hype)")
		51: # Bad Magazine Review (DOS variant)
			if target.released_ver > 0 and target.get_distro_age_in_days() > 30:
				target.hype -= 15
				show_message("%s version %d.0 was reviewed in a popular Linux Magazine... and they hated it! Time to pretend that issue never existed." % [target.name, target.released_ver])
		52: # Wallpaper Controversy
			if target.released_ver > 0:
				target.hype -= 10
				show_message("The default wallpaper in %s sparked a 3-week Reddit argument over whether it's 'too corporate.' (-10 hype)" % target.name)
		53: # Retro Hardware Revival
			if target.released_ver > 0 and target.get_distro_size_in_mb() <= 350:
				target.users += 200
				target.hype += 10
				show_message("A retro-computing enthusiast got %s running smoothly on a 15-year-old ThinkPad! Nostalgic nerds are flocking to it. (+200 users, +10 hype)" % target.name)
		54: # Conference Swag Hit
			if my_distro.released_ver > 0:
				my_distro.hype += 15
				my_distro.users += 150
				show_message("Your %s laptop stickers were the hottest item at this year's LinuxFest! (+150 users, +15 hype)" % my_distro.name)
		55: # Accidental Dependency Bloat
			pkg.size_in_mb += 15
			show_message("A developer accidentally bundled an entire web browser engine inside %s just to render a settings menu. (+15 MB)" % pkg.name)
		56: # Upstream Rewrite in Rust/Go
			pkg.bugs = maxi(0, pkg.bugs - 2)
			pkg.nerd_cred += 2
			show_message("Someone rewrote %s from scratch in a memory-safe language over a long weekend! (-2 bugs, +2 Nerd Cred)" % pkg.name)
		57: # Government Migration
			if target.released_ver > 0:
				target.users += 500
				target.hype += 15
				show_message("A small European city just announced it's migrating all municipal desktops to %s! (+500 users, +15 hype)" % target.name)
		58: # Broken Audio Update
			if target.released_ver > 0:
				target.hype -= 15
				show_message("An audio server update broke sound for half of %s's users. Everyone is furiously editing config files. (-15 hype)" % target.name)
		59: # Corporate Sponsorship
			if my_distro.released_ver > 0:
				my_distro.workers_paid += 1
				my_distro.hype += 10
				show_message("A friendly tech company just became a Platinum Sponsor of %s and funded 1 new paid worker! (+1 paid worker, +10 hype)" % my_distro.name)
		60: # Meme Distro Spike
			if target.released_ver > 0:
				target.users += 300
				target.hype += 10
				show_message("A hilarious meme about %s hit the front page of the internet. People are installing it 'ironically'—and actually liking it! (+300 users, +10 hype)" % target.name)
		# --- EXPANDED 75-EVENT DECK: REAL-LIFE INSPIRED LINUX HISTORY & RIVAL SHAKEUPS ---
		61: # Package Goes Closed-Source (HashiCorp/Red Hat vibes)
			var os_pkgs: Array[PackageData] = []
			for p in packages_available:
				if p.is_open_source:
					os_pkgs.append(p)
			if not os_pkgs.is_empty():
				var p: PackageData = os_pkgs.pick_random()
				p.is_open_source = false
				p.nerd_cred = maxi(0, p.nerd_cred - 5)
				p.popularity += 2
				show_message("Corporate buyout! %s has been relicensed as closed-source proprietary software! Nerds are furious. (-5 Nerd Cred, +2 Popularity)" % p.name)
		62: # Package Goes Open-Source
			var closed_pkgs: Array[PackageData] = []
			for p in packages_available:
				if not p.is_open_source:
					closed_pkgs.append(p)
			if not closed_pkgs.is_empty():
				var p: PackageData = closed_pkgs.pick_random()
				p.is_open_source = true
				p.nerd_cred += 6
				p.popularity += 2
				show_message("Victory for FOSS! The developers of %s just open-sourced the entire codebase under the GPL! (+6 Nerd Cred, +2 Popularity)" % p.name)
		63: # Package Abandoned Upstream
			var active_pkgs: Array[PackageData] = []
			for p in packages_available:
				if not p.is_abandoned:
					active_pkgs.append(p)
			if not active_pkgs.is_empty():
				var p: PackageData = active_pkgs.pick_random()
				p.is_abandoned = true
				p.bugs += 4
				show_message("Maintainer burnout! %s has been officially abandoned upstream. Bugs will pile up faster unless someone forks it! (+4 bugs)" % p.name)
		64: # Community Fork Revives Package
			var ab_pkgs: Array[PackageData] = []
			for p in packages_available:
				if p.is_abandoned:
					ab_pkgs.append(p)
			var revived: PackageData = ab_pkgs.pick_random() if not ab_pkgs.is_empty() else pkg
			revived.is_abandoned = false
			revived.bugs = maxi(0, revived.bugs - 4)
			revived.nerd_cred += 3
			revived.version += 1
			show_message("Open-source to the rescue! A passionate community fork revived %s v%d.0 and squashed bugs! (-4 bugs, +3 Nerd Cred)" % [revived.name, revived.version])
		65: # Positive Rival: Enterprise Support Deal
			if rival_target != null:
				rival_target.users += 800
				rival_target.hype += 25
				show_message("Big break for the competition! %s signed a massive enterprise support contract! (+800 users, +25 hype)" % rival_target.name)
		66: # Positive Rival: Killer Gaming Stack
			if rival_target != null:
				rival_target.users += 600
				rival_target.hype += 20
				show_message("%s just shipped a buttery-smooth gaming stack out of the box! PC gamers are switching in droves. (+600 users, +20 hype)" % rival_target.name)
		67: # Positive Rival: Distro of the Year
			if rival_target != null:
				var gained := maxi(350, roundi(float(rival_target.users) * 0.015))
				rival_target.users += gained
				rival_target.hype += 25
				show_message("%s swept the annual Linux Community Awards and won Distro of the Year! (+%d users, +25 hype)" % [rival_target.name, gained])
		68: # Good: FOSS Foundation Micro-Grant
			if my_distro.released_ver > 0:
				my_distro.workers_paid += 1
				my_distro.hype += 20
				show_message("You won a Free Software Foundation micro-grant! Funded 1 paid worker and boosted %s's reputation! (+1 paid worker, +20 hype)" % my_distro.name)
		69: # Good: Stubborn GPU Vendor Open-Sources Drivers (NVIDIA nod)
			if target.released_ver > 0:
				new_linux_users_daily += 10
				target.users += 300
				target.hype += 15
				show_message("After years of famous public finger-wagging, a notoriously stubborn GPU vendor finally open-sourced its Linux drivers—and %s shipped them first! (+300 users, +15 hype)" % target.name)
		70: # Positive Rival: Big Tech Backing
			if rival_target != null:
				rival_target.users += 500
				rival_target.hype += 20
				for pkg_idx in rival_target.packages_included:
					if packages_available[pkg_idx].bugs > 0:
						packages_available[pkg_idx].bugs = maxi(0, packages_available[pkg_idx].bugs - 2)
						break
				show_message("A deep-pocketed tech giant backed %s with full-time engineers! (+500 users, +20 hype)" % rival_target.name)
		71: # Bad: Lead Developer Convicted of Murder (ReiserFS nod)
			var prison_pkg := pkg
			var non_abandoned: Array[PackageData] = []
			for p in packages_available:
				if not p.is_abandoned:
					non_abandoned.append(p)
			if not non_abandoned.is_empty():
				prison_pkg = non_abandoned.pick_random()
			prison_pkg.is_abandoned = true
			prison_pkg.bugs += 4
			show_message("Shocking headlines! The eccentric creator of %s was convicted of murder and sent to prison. Upstream development has halted and distros are scrambling to replace it! (+4 bugs, abandoned)" % prison_pkg.name)
		72: # Good: Space Station Migrates Laptops to Linux (ISS 2013 Debian nod)
			if target.released_ver > 0:
				target.users += 350
				target.hype += 20
				show_message("An aerospace agency announced it migrated its orbital space-station laptops from Windews to %s for 'stability and reliability.' (+350 users, +20 hype)" % target.name)
		73: # Bad for Rival: Opt-Out Telemetry Backlash (Ubuntu Amazon/telemetry nod)
			if rival_target != null and rival_target.users > 0:
				var lost := maxi(200, roundi(float(rival_target.users) * 0.02))
				rival_target.users = maxi(0, rival_target.users - lost)
				rival_target.hype -= 20
				new_linux_users_daily += 10
				show_message("%s quietly enabled opt-out desktop search telemetry. Privacy advocates are fleeing to competing distros! (-%d users for %s)" % [rival_target.name, lost, rival_target.name])
		74: # Positive Rival: Viral Handheld Port (Steam Deck nod)
			if rival_target != null:
				rival_target.users += 700
				rival_target.hype += 20
				show_message("Gamers ported %s to a popular Linux gaming handheld and it runs like a dream! (+700 users, +20 hype)" % rival_target.name)
		75: # Good: Independent Security Audit (OpenSSL/Heartbleed aftermath nod)
			if target.released_ver > 0:
				if target.get_distro_bugs() <= 10:
					target.users += 350
					target.hype += 20
					show_message("An independent security firm audited %s and found zero critical flaws! (+350 users, +20 hype)" % target.name)
				else:
					target.hype += 10
					if not target.packages_included.is_empty():
						packages_available[target.packages_included.pick_random()].remove_a_bug()
					show_message("Security researchers audited %s and submitted a clean upstream patch! (+10 hype, -1 bug)" % target.name)
		76: # Global Downward: Windews Linux Subsystem (WSL nod)
			new_linux_users_daily = maxi(10, new_linux_users_daily - 20)
			show_message("Windews just shipped a built-in Linux terminal subsystem. Fence-sitters are staying put for now. (-20 daily Linux users)")
		77: # Global Downward: Locked-Down Laptop Firmware (Secure Boot nod)
			new_linux_users_daily = maxi(10, new_linux_users_daily - 15)
			show_message("Major laptop makers started shipping locked-down firmware that refuses to boot unsigned kernels out of the box. (-15 daily Linux users)")
		78: # Player Bad: Mirror & Build Server DDoS
			if my_distro.released_ver > 0 and my_distro.users > 0:
				var lost := maxi(50, roundi(float(my_distro.users) * 0.01))
				my_distro.users = maxi(0, my_distro.users - lost)
				my_distro.hype -= 15
				show_message("A massive botnet DDoS'd %s's main download mirrors for 48 hours! Frustrated newcomers gave up waiting for the ISO. (-%d users, -15 hype)" % [my_distro.name, lost])
		79: # Player Bad: Community Schism & Fork
			if my_distro.released_ver > 0 and my_distro.users > 0:
				var lost := maxi(40, roundi(float(my_distro.users) * 0.01))
				my_distro.users = maxi(0, my_distro.users - lost)
				if my_distro.get_distro_worker_available_volunteer() > 0:
					my_distro.workers_volunteers -= 1
					my_distro.hype -= 15
					show_message("A heated governance argument split your community! A vocal group forked %s and took users and a volunteer with them. (-%d users, -1 volunteer, -15 hype)" % [my_distro.name, lost])
				else:
					my_distro.hype -= 20
					show_message("A heated governance argument split your community! A vocal group forked %s over the default theme. (-%d users, -20 hype)" % [my_distro.name, lost])
		80: # Player Bad: Kernel Wi-Fi / Sleep Regression
			if my_distro.released_ver > 0 and not my_distro.packages_included.is_empty():
				var reg_pkg := packages_available[my_distro.packages_included.pick_random()]
				reg_pkg.bugs += 4
				my_distro.hype -= 15
				show_message("A sneaky kernel update broke Wi-Fi and sleep mode on thousands of %s laptops! Forums are on fire. (+4 bugs to %s, -15 hype)" % [my_distro.name, reg_pkg.name])

func show_message(the_msg: String) -> void:
	_msg_seq += 1
	msg_text.append(the_msg)
	msg_date.append(the_date)
	if msg_text.size() > 31: # Xojo Ubound > 30
		msg_text.pop_front()
		msg_date.pop_front()
	message_added.emit(the_msg, the_date)

func format_date(unix_sec: int) -> String:
	var dt := Time.get_date_dict_from_unix_time(unix_sec)
	var months := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
	return "%s %d, %d" % [months[dt.month - 1], dt.day, dt.year]

# --- SAVE / LOAD & SCENARIO PARSING (JSON + LEGACY XML) ---

func load_file_string(content: String, is_save_file: bool, fallback_name: String = "Custom Scenario") -> bool:
	var trimmed := content.trim_prefix("\uFEFF").strip_edges()
	if trimmed.is_empty():
		push_warning("Linux Tycoon: Loaded file is empty.")
		return false
	var ok := false
	if trimmed.begins_with("{"):
		ok = load_json_string(trimmed, is_save_file, fallback_name)
	elif trimmed.begins_with("<"):
		ok = load_xml_string(trimmed, is_save_file, fallback_name)
	else:
		push_warning("Linux Tycoon: Unrecognized file format (starts with: '%s')" % trimmed.left(10))
		return false
	if ok and not is_save_file:
		active_scenario_raw = trimmed
	return ok

func generate_save_json() -> String:
	var pkgs: Array[Dictionary] = []
	for p in packages_available:
		pkgs.append(p.to_dict())

	var distros: Array[Dictionary] = [my_distro.to_dict()]
	for d in other_distros:
		distros.append(d.to_dict())

	var events: Array[Dictionary] = []
	for i in range(msg_text.size()):
		events.append({"message": msg_text[i], "date": msg_date[i]})

	var payload := {
		"format_version": 1,
		"name": "Save Game",
		"scenario": active_scenario_name,
		"date": the_date,
		"local_distro": my_distro.name,
		"rules": {
			"daily_users": new_linux_users_daily,
			"base_daily_users": base_daily_users,
			"max_media_mb": max_media_mb,
			"start_date": start_date,
			"has_entered_dvd_era": has_entered_dvd_era,
			"has_entered_usb_era": has_entered_usb_era,
			"volunteers_sacrificed": volunteers_sacrificed,
			"days_at_rank_1": days_at_rank_1,
			"playtime_seconds": playtime_seconds
		},
		"packages": pkgs,
		"distros": distros,
		"events": events,
		"milestones": triggered_milestones.keys(),
		"medals": unlocked_medals.keys()
	}
	return JSON.stringify(payload, "\t")

func load_json_string(json_content: String, is_save_file: bool, fallback_name: String = "Custom Scenario") -> bool:
	var parsed = JSON.parse_string(json_content)
	if not (parsed is Dictionary):
		push_warning("Linux Tycoon: Failed to parse JSON.")
		return false

	var raw_packages = parsed.get("packages", [])
	if not (raw_packages is Array) or raw_packages.is_empty():
		push_warning("Linux Tycoon: JSON file contains no packages.")
		return false

	packages_available.clear()
	other_distros.clear()
	triggered_milestones.clear()
	unlocked_medals.clear()
	for m in parsed.get("milestones", []):
		mark_milestone(str(m))
	for med in parsed.get("medals", []):
		unlocked_medals[str(med)] = true

	if is_save_file:
		msg_text.clear()
		msg_date.clear()
		is_first_run = false
		is_first_worker_paid = true
		is_first_worker_volunteer = true

	var rules = parsed.get("rules", {})
	if rules is Dictionary:
		if rules.has("daily_users"):
			new_linux_users_daily = maxi(10, int(rules["daily_users"]))
			if not is_save_file:
				base_daily_users = new_linux_users_daily
		if rules.has("base_daily_users"):
			base_daily_users = maxi(10, int(rules["base_daily_users"]))
		if rules.has("max_media_mb"):
			max_media_mb = maxi(1, int(rules["max_media_mb"]))
		if rules.has("has_entered_dvd_era"):
			has_entered_dvd_era = bool(rules["has_entered_dvd_era"])
		if rules.has("has_entered_usb_era"):
			has_entered_usb_era = bool(rules["has_entered_usb_era"])
		if rules.has("volunteers_sacrificed"):
			volunteers_sacrificed = maxi(0, int(rules["volunteers_sacrificed"]))
		if rules.has("days_at_rank_1"):
			days_at_rank_1 = maxi(0, int(rules["days_at_rank_1"]))
		if rules.has("playtime_seconds"):
			playtime_seconds = maxf(0.0, float(rules["playtime_seconds"]))
		if rules.has("start_date"):
			var sd = rules["start_date"]
			var parsed_start := int(Time.get_unix_time_from_datetime_string(sd)) if sd is String else int(sd)
			if parsed_start > 0:
				start_date = parsed_start
				if not is_save_file:
					the_date = parsed_start

	if is_save_file:
		if parsed.has("date"):
			the_date = int(parsed["date"])
		if parsed.has("scenario"):
			active_scenario_name = str(parsed["scenario"])
	else:
		var s_name := str(parsed.get("name", "")).strip_edges()
		active_scenario_name = s_name if not s_name.is_empty() else fallback_name
		scenario_loaded.emit(active_scenario_name)

	for p_dict in raw_packages:
		if p_dict is Dictionary:
			packages_available.append(PackageData.from_dict(p_dict))

	var distro_counter := 0
	for d_dict in parsed.get("distros", []):
		if d_dict is Dictionary:
			var d := DistroData.from_dict(d_dict, is_save_file)
			if is_save_file:
				if distro_counter == 0:
					my_distro = d
				else:
					other_distros.append(d)
				distro_counter += 1
			else:
				if not d.name.is_empty():
					other_distros.append(d)

	if is_save_file:
		if my_distro == null:
			push_warning("Linux Tycoon: Save file contains no player distro.")
			return false
		for ev in parsed.get("events", []):
			if ev is Dictionary:
				msg_text.append(str(ev.get("message", "")))
				msg_date.append(int(ev.get("date", the_date)))

	_init_rival_ai(not is_save_file)
	_sync_loaded_state_flags()
	stats_updated.emit()
	return true

func generate_save_xml() -> String:
	var lines: PackedStringArray = []
	lines.append("<!-- Linux Tycoon 1.1.2 -->")
	lines.append('<root Name="Save Game" Date="%d" LocalDistro="%s">' % [the_date, my_distro.name.xml_escape(true)])
	lines.append("<packages>")
	for p in packages_available:
		lines.append(p.get_package_xml())
	lines.append("</packages>")
	lines.append("<distros>")
	lines.append(my_distro.get_distro_xml())
	for d in other_distros:
		lines.append(d.get_distro_xml())
	lines.append("</distros>")
	lines.append("<events>")
	for i in range(msg_text.size()):
		lines.append('<event message="%s" date="%d"/>' % [msg_text[i].xml_escape(true), msg_date[i]])
	lines.append("</events>")
	lines.append("</root>")
	return "\n".join(lines)

func load_xml_string(xml_content: String, is_save_file: bool, fallback_name: String = "Custom Scenario") -> bool:
	var parser := XMLParser.new()
	if parser.open_buffer(xml_content.to_utf8_buffer()) != OK:
		return false

	packages_available.clear()
	other_distros.clear()
	triggered_milestones.clear()
	if is_save_file:
		msg_text.clear()
		msg_date.clear()
		is_first_run = false
		is_first_worker_paid = true
		is_first_worker_volunteer = true

	var distro_counter := 0

	while parser.read() == OK:
		if parser.get_node_type() == XMLParser.NODE_ELEMENT:
			var node_name := parser.get_node_name()
			match node_name:
				"root":
					if is_save_file and parser.has_attribute("Date"):
						the_date = int(parser.get_named_attribute_value("Date").to_float())
						start_date = the_date
					elif not is_save_file:
						var s_name := parser.get_named_attribute_value_safe("Name")
						if s_name.is_empty():
							s_name = parser.get_named_attribute_value_safe("name")
						active_scenario_name = s_name if not s_name.is_empty() else fallback_name
						scenario_loaded.emit(active_scenario_name)
				"package":
					var p := PackageData.new()
					p.name = parser.get_named_attribute_value_safe("Name")
					p.bugs = parser.get_named_attribute_value_safe("Bugs").to_int()
					p.description = parser.get_named_attribute_value_safe("Description")
					p.is_open_source = parser.get_named_attribute_value_safe("isOpenSource").to_lower() == "true"
					p.nerd_cred = parser.get_named_attribute_value_safe("NerdCred").to_int()
					p.popularity = parser.get_named_attribute_value_safe("Popularity").to_int()
					p.size_in_mb = parser.get_named_attribute_value_safe("SizeInMB").to_int()
					p.type_of_software = parser.get_named_attribute_value_safe("TypeOfSoftware").to_int()
					p.version = parser.get_named_attribute_value_safe("Version").to_int()
					packages_available.append(p)
				"distro":
					var d := DistroData.new()
					d.name = parser.get_named_attribute_value_safe("Name")
					d.hype = parser.get_named_attribute_value_safe("Hype").to_int()
					d.users = parser.get_named_attribute_value_safe("Users").to_int()
					d.version = parser.get_named_attribute_value_safe("Version").to_int()
					d.load_in_packages_from_list(parser.get_named_attribute_value_safe("Packages"))
					if is_save_file:
						d.load_in_workers_volunteers_from_list(parser.get_named_attribute_value_safe("WorkersVolunteerAssigned"))
						d.load_in_workers_paid_from_list(parser.get_named_attribute_value_safe("WorkersPaidAssigned"))
						d.workers_paid = parser.get_named_attribute_value_safe("WorkersPaid").to_int()
						d.workers_volunteers = parser.get_named_attribute_value_safe("WorkersVolunteer").to_int()
						d.released_ver = parser.get_named_attribute_value_safe("ReleasedVer").to_int()
						d.released_date = int(parser.get_named_attribute_value_safe("ReleasedDate").to_float())
						d.released_bugs = parser.get_named_attribute_value_safe("ReleasedBugs").to_int()
						if distro_counter == 0:
							my_distro = d
						else:
							other_distros.append(d)
						distro_counter += 1
					else:
						d.released_date = the_date
						d.released_ver = d.version - 1
						if not d.name.is_empty():
							other_distros.append(d)
				"event":
					if is_save_file:
						msg_text.append(parser.get_named_attribute_value_safe("message"))
						msg_date.append(int(parser.get_named_attribute_value_safe("date").to_float()))

	if packages_available.is_empty() or (is_save_file and my_distro == null):
		push_warning("Linux Tycoon: XML file was missing required packages or player distro.")
		return false

	_init_rival_ai(not is_save_file)
	_sync_loaded_state_flags()
	stats_updated.emit()
	return true

func _sync_loaded_state_flags() -> void:
	if my_distro == null:
		return

	if my_distro.workers_paid > 0 or has_milestone("first_paid"):
		is_first_worker_paid = false
		mark_milestone("first_paid")
	if my_distro.workers_volunteers > 0 or has_milestone("first_volunteer"):
		is_first_worker_volunteer = false
		mark_milestone("first_volunteer")
	if my_distro.get_distro_size_in_mb() > max_media_mb:
		mark_milestone("media_size_warn")

	if my_distro.user_history.is_empty():
		my_distro.record_user_history()
	if my_distro.released_ver > 0:
		var rank := _get_my_rank()
		if rank <= 10:
			mark_milestone("top_10")
		if rank == 1:
			mark_milestone("rank_1")
		if my_distro.users >= 100000:
			mark_milestone("users_100k")
		if my_distro.released_ver >= 10:
			mark_milestone("ver_10")
		if my_distro.packages_included.size() > 0 and my_distro.get_distro_bugs() == 0:
			mark_milestone("zero_bugs")
		check_medals(true)