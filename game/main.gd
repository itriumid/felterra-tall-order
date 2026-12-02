extends Node
## The game: the title over the forest path to the cats' village, the village itself, and the runs
## out from it into the clearing, where the horde comes out of the jungle under the canopy.
##
## Development aids: --horde=<count> starts with that many in the clearing; --no-spawn stops more
## coming; --at=<x>,<y> starts the cat there, in meters; --gear=<0 to 2> picks the gear; --sturdy keeps the cat alive; --screenshot=<path> saves
## --dogs=<count> starts with guard dogs close by, --chainsaw=<count> with chainsaw workers; --giant=<count> starts with giants close by, --giant-from=<x>,<y> that far from him; --start=<nunchaku or handgun, or any weapon> skips choosing; --no-blood starts with blood off; --screenshot=<path> saves
## a frame after --screenshot-after seconds (default 4) and quits; --frames=<count> saves that
## many, a twentieth of a second apart, as <path>_1.png and on; --walk=<x>,<y> steers the cat
## that way on his own; --fallen=<count> scatters that many bodies; --fireflies=<count> that many
## fireflies, worth one each, some of them big; --mutations=<id>,<id> gives
## him those dodge mutations, a common card of each; --dodge-every=<seconds> dodges on his own;
## --offer=<id>,<id>,<id> hands him a card of those choices, common, uncommon and rare;
## --support=<id>,<id> puts those on his back; --machine starts with a feller buncher close by;
## --cage=<count> sets that many cages around him, the first right beside him, the rest far off;
## --village starts in the village instead of a fight; --intro tells the story's opening again;
## --area=<id> starts a liberation run in that area, --freed as if it's been freed already
## (--regrown=<runs> only that many runs grown back since), --boss with its goal done and its boss
## on the way (--boss-hurt=<share> with that share of its health
## left, marked by what he starts with; --boss-down-after=<seconds> to see it go down; --watch-boss
## to keep the camera on it); --grove starts Endless as cleansing, in a corrupted
## grove; --chairman, a grove cleansed at once with the Chairman of the Free Float straight after; --cub=<element>[:<rank>] gives the cub, and in a grove it's at his heel (with --village,
## it's at the shrine); --offerings=<count> gives that many to spend there; --seed=<number> lays out
## an Endless clearing or grove from that seed, the same every time; --horde-kind=<kind> makes the --horde that kind (wisp, tuyul, pocong, sapling, monkey);
## --villagers=<count> puts that many rescued cats in it, for this run only; --restored=<all, or
## names> shows those buildings brought back from ruin; --salvage=<count> and --cloth=<count> give
## the village that much to spend; --looks=<ids> wears those looks, as if bought; --liberated=<ids> has those areas freed already; --at-door=<building>
## stands him at its door; --shop opens what that door holds; --minute=<count> starts Endless that
## many minutes in, as hard as it is by then; --level=<count> starts the crew at that level, its
## cards played the way Autoplay plays them, for the weapon he starts with.

## The light under the canopy in the clearing, and at the village, where it's open to the sky.
const SHADE := Color(0.62, 0.68, 0.62)
const VILLAGE_SHADE := Color(0.82, 0.86, 0.8)
## The siege comes at night, as the story tells it: the village in blue dark, lit by its own roofs
## burning and the Keepers' lights, which is all anyone sees by.
const SIEGE_SHADE := Color(0.38, 0.42, 0.6)
## How long night takes to come on over the village, in seconds.
const NIGHTFALL := 4.0
## How long the mouse's pointer shows after it's moved, in seconds.
const POINTER_SHOWS := 2.0
## Sun through the canopy's gaps: where it reaches the ground, in meters.
const SHAFTS: Array[Vector2] = [
	Vector2(8.0, 6.0), Vector2(19.0, 10.0), Vector2(30.0, 7.0), Vector2(13.0, 17.0), Vector2(27.0, 18.0),
]
## Gear to try on with G, until upgrades hand it out: the start, then upgraded sets. An empty
## weapon list keeps whatever he started with.
const OUTFITS: Array[Dictionary] = [
	{"weapons": []},
	{"body": "vest", "head": "hard_hat", "neck": "bell_collar", "eyes": "goggles", "paws": "gloves", "feet": "boots", "waist": "jamu_flask", "weapons": []},
	{"body": "vest", "head": "caping", "neck": "scarf", "weapons": ["knife", "submachine_gun"]},
]
## The menus, as pages of choices. The title runs a world behind it; the pause menu and the
## summary of a run stop it (solo; online, the pause menu opens over a world that keeps running).
const PAGES := {
	"title": ["play", "together", "settings", "history", "leave"],
	# Playing online: hosting, or joining a host by their room's code (or address); a guest waiting
	# for the host to go out, their pause menu in a run, and the end of one. The code is typed, so
	# joining has one choice and Escape goes back: W and S are letters there.
	"together": ["host", "join", "back"],
	"join": ["connect"],
	"waiting": ["part"],
	"guest_pause": ["carry_on", "settings", "part", "leave"],
	"guest_summary": ["stay", "part"],
	"pause": ["carry_on", "damage", "settings", "start_again", "village", "leave"],
	"village_pause": ["carry_on", "settings", "history", "title", "leave"],
	"summary": ["home", "leave"],
}
## What each of the cub's elements is, at the shrine.
const ELEMENT_STORIES := {
	"ember": "The fire the company set, and the forest took back. It burns only what it's meant to.",
	"smoke": "The smoke monkeys taught it to hide in a cloud. It still won't share their mangoes.",
	"root": "The saplings that grew back where the forest burned, and hold on to what walks on them.",
	"river": "The river that carried the logs away, carrying the horde away now instead.",
}
## Home from the first grove: the Great Tiger gives the spirits' gift, the only magic a cat will
## ever carry, and it isn't his.
const GIFT_LINES: Array = [
	"The Great Tiger was waiting by the shrine, and something small was tumbling round his paws.",
	{"by": "great_tiger", "mood": "happy", "text": "My grandchild, Sprout. She wants to see the groves."},
	{"by": "great_tiger", "mood": "neutral", "text": "Carry her with you."},
	"He bound the cub into a charm of carved bone, and hung it on Tompel's collar, next to the bell.",
	{"by": "great_tiger", "mood": "neutral", "text": "Bring offerings from the groves, and she will grow. Slowly. Tigers do."},
	{"by": "jogiboy", "mood": "happy", "text": "Can I find things for her too?"},
	{"by": "great_tiger", "mood": "happy", "text": "You may."},
	"We used to call it our forest. It was never ours. We only live in it, like the Keepers do.",
	"Like the rats did, before somebody started paying them.",
]
## The story's opening, told once, as he walks into the village the first time, and the Elder
## walks out to meet him. Nobody knows yet what's wrong; finding out is the story.
## The line of the opening where Jogiboy comes trotting up: he waits at the Elder's door until then.
const JOGIBOY_TROTS_UP := "A ginger dog trotted up behind the Elder and pushed his nose into Tompel's pack."
const INTRO: Array = [
	"We have lived in this forest for as long as anyone remembers.",
	"The giants have lived beside it just as long. They are very tall, and they have never once looked down.",
	"Everything below their knees is ours. We call it Felterra.",
	"Last dry season the figs started dropping before they were ripe, and the stream began to taste of oil.",
	"The Elder sent Tompel down the river road to find out why. He was gone three months.",
	{"by": "elder", "mood": "happy", "text": "Tompel! Look at you. Did nobody feed you down there?"},
	{"by": "tompel", "mood": "neutral", "text": "Not much. I'm fine."},
	{"by": "elder", "mood": "neutral", "text": "Well? What did you find?"},
	{"by": "tompel", "mood": "sad", "text": "Nothing, really. I asked everyone. Fishermen, traders, a cat who sells nets at the river mouth."},
	{"by": "tompel", "mood": "neutral", "text": "Nobody's heard of anything. It's palm trees most of the way to the sea."},
	{"by": "tompel", "mood": "sad", "text": "Three months, and I've brought you nothing."},
	{"by": "elder", "mood": "neutral", "text": "You've brought yourself home. That's not nothing."},
	{"by": "elder", "mood": "worried", "text": "Hmmm..."},
	JOGIBOY_TROTS_UP,
	{"by": "tompel", "mood": "surprised", "text": "Uh. Elder?"},
	{"by": "elder", "mood": "happy", "text": "Oh, don't mind him. That's Jogiboy."},
	{"by": "elder", "mood": "neutral", "text": "I found him by the stream a month ago, half starved, with a ring of keys on his collar."},
	{"by": "elder", "mood": "neutral", "text": "He won't say where he came from."},
	{"by": "elder", "mood": "happy", "text": "He's been sleeping in your house. Under it, mostly, since the roof went."},
	{"by": "jogiboy", "mood": "happy", "text": "It smells like you in there. So I already know you."},
	{"by": "tompel", "mood": "surprised", "text": "He talks like us."},
	{"by": "elder", "mood": "neutral", "text": "Everyone below the knee does. Dogs, rats, the lot. It's only the giants who never learned."},
	{"by": "tompel", "mood": "neutral", "text": "...Okay. Hi, Jogiboy."},
	{"by": "jogiboy", "mood": "neutral", "text": "You've been near the palm trees."},
	{"by": "tompel", "mood": "surprised", "text": "How did you..."},
	{"by": "jogiboy", "mood": "happy", "text": "I'm good at finding things."},
	{"by": "elder", "mood": "worried", "text": "It's got worse since you left. Rats everywhere past the last huts. We never had rats."},
	{"by": "elder", "mood": "sad", "text": "And some of the foragers didn't come back. Uncle Anvil was the first."},
	{"by": "tompel", "mood": "worried", "text": "Hammer's gone?"},
	{"by": "elder", "mood": "neutral", "text": "He went to see who was digging out past the huts. He even took his hammer."},
	{"by": "elder", "mood": "happy", "text": "First time in years he knew where it was."},
	{"by": "Granny Whiskers", "mood": "worried", "text": "It's the Keepers, you know. They're angry with us. My grandmother always said..."},
	{"by": "elder", "mood": "neutral", "text": "Your grandmother blamed the Keepers for her knees."},
	{"by": "Granny Whiskers", "mood": "determined", "text": "Her knees were right more often than you are."},
	{"by": "tompel", "mood": "determined", "text": "I'll go. I'm not coming home with nothing twice. I'll start at the edge."},
	{"by": "elder", "mood": "worried", "text": "With what? Hammer's forge has been cold for weeks."},
	{"by": "tompel", "mood": "neutral", "text": "I picked up a few things on the way back. They're in my pack."},
	{"by": "jogiboy", "mood": "happy", "text": "I'll look after the village while you're out."},
	{"by": "tompel", "mood": "surprised", "text": "Was that statue by the gate always this ugly?"},
	{"by": "elder", "mood": "neutral", "text": "Careful. That's the Great Tiger."},
	{"by": "jogiboy", "mood": "neutral", "text": "Nobody's ever seen him. So nobody can say it's wrong."},
	{"by": "elder", "mood": "worried", "text": "Look around out there, and come home. That's all."},
]
## How far he walks into a run before it starts, in meters.
const ENTRANCE := 5.0
## Down, how long the fight is watched before the summary, how slow the world runs meanwhile, and
## how hard the last hit throws him, in meters a second.
const DOWN_PAUSE := 1.7
const DOWN_SLOW := 0.35
const DOWN_THROW := 2.4
## A walk told over is never slower than this, in meters a second: stretched to last a long story
## it became a crawl. He gets there before the story's done, and stands to hear the rest.
const SLOWEST_WALK := 1.1
## The most steps of the world one frame catches up: 60 a second down to 20 frames a second.
const CATCH_UP := 3
## After a boss falls, how long before the area's free, even with nothing to tell.
const FREED_PAUSE := 2.5
## The boss down: how long its fall is watched before the story's told, the camera going over to it
## and back; and for how much of that, how slow the world runs.
const BOSS_FALLS := 2.6
const FALL_SLOW_FOR := 0.7
const FALL_SLOW := 0.35

## What the game keeps and sends, and its terms, as the privacy page says them. The README's
## Privacy section says the same.
const PRIVACY: Array[Array] = [
	["Nothing tracks you", "No advertisements, no accounts, and nothing that counts what you do or sells it. What the game keeps, it keeps on this computer."],
	["Checking for updates", "On the title, once each launch, the game asks its own service (api.tall-order.felterra.games.itrium.id) whether there's a newer version. It sends nothing but the asking, and the service keeps no logs. Settings, Check for updates, turns it off."],
	["Playing together", "Hosting or joining by a room's code goes through the same service, only so the players can find each other; it keeps no logs. Then the game goes between the players directly, so each computer sees the others' internet addresses, as any game played directly does."],
	["Discord", "While Discord is running on this computer, your Discord friends see that you're playing: where (the village, the area you're freeing, or Endless), your level, and for how long, with a button to get the game. The game tells the Discord app on this computer, and Discord shows it; with Discord closed, nothing is sent. Settings, Discord activity, turns it off."],
	["The run log", "Off unless you turn it on. It keeps a line for each run on this computer and never sends it; Settings has a button to find the file, if you'd like to send it to us."],
	["Your progress", "Your village, your best runs and your settings are kept on this computer only. Settings, Reset all progress, clears the village and the runs."],
	["Terms", "Felterra: Tall Order is free, and free software: its code is under the GNU General Public License, version 3, and comes with no warranty. The name Felterra and the game's logo aren't covered by that license. In full, with the privacy policy: itrium.id/tall-order/terms and itrium.id/tall-order/privacy."],
]

## The tabs of the smithy and the pack: what kind of thing each shows, and what it's called.
const THING_TABS: Array[Array] = [["weapon", "Weapons"], ["gear", "Gear"], ["support", "Support"], ["mutation", "Dodge mutations"]]

## The settings page: each row's section, setting and name, by section.
const SETTING_ROWS: Array[Array] = [
	["graphics", "full_screen", "Full screen"], ["graphics", "window_scale", "Window size"],
	["graphics", "vsync", "Vertical sync"], ["graphics", "fallen", "Fallen left lying"],
	["graphics", "health", "Health shown"],
	["audio", "master", "Volume"], ["audio", "music", "Music"], ["audio", "effects", "Effects"],
	["audio", "interface", "Interface"], ["audio", "mute_away", "In another window"],
	["controls", "rebind", "Keys and buttons"], ["controls", "prompts", "Button prompts"],
	["controls", "dead_zone", "Stick dead zone"], ["controls", "rumble", "Rumble"],
	["controls", "read_cards", "Reading the cards"], ["controls", "banish", "Banishing"],
	["gameplay", "aim", "Aim"], ["gameplay", "blood", "Blood"], ["gameplay", "story_waits", "Story lines"],
	["gameplay", "damage_numbers", "Damage numbers"],
	["gameplay", "pause_away", "Run in another window"], ["gameplay", "run_log", "Run log"],
	["online", "updates", "Check for updates"], ["online", "discord", "Discord activity"],
	["online", "privacy", "Privacy and terms"],
	["progress", "show_log", "Show the run log's folder"],
	["progress", "reset", "Reset all progress"],
	["", "back", "Back"],
]
## The join page's letters, for typing a room's code on a gamepad: the code's own letters, the
## digits and a dot for an address, then taking one back, and joining.
const LETTER_GRID: Array[Array] = [
	["A", "B", "C", "D", "E", "F", "G", "H", "J", "K"],
	["M", "N", "P", "Q", "R", "S", "T", "U", "V", "W"],
	["X", "Y", "Z", "2", "3", "4", "5", "6", "7", "8"],
	["9", "0", "1", ".", "Back", "Join"],
]
## The pages shown over the title's world, not a run's.
const TITLE_PAGES: Array[String] = ["title", "together", "join", "waiting"]
## Playing together on one screen: up to this many players, the coats the allies who join come in,
## and how far apart the crew can be in meters, so nobody walks out of the one view.
const MOST_PLAYERS := 4
const ALLY_COATS: Array[String] = ["orange", "gray", "black", "cream"]
const LEASH := Vector2(13.0, 5.5)
## How close he has to be to a villager to hear what they have for him, in meters.
const TALK_REACH := 1.0
## The weapons an ally chooses between, by the button that chooses it; the third is whichever
## weapon forged at the smithy they've turned to, as his is.
## A guest goes on guessing where things are going for at most this long without word from the
## host, in seconds: past it, a stalled connection freezes the world rather than letting it drift.
const GUESSED_AHEAD := 0.15
## A guest stops guessing their own cat ahead after this long without a snapshot, in seconds.
const HOST_QUIET := 0.5
## How long a guest whose connection dropped has their cat kept for them, in seconds.
const AWAY_KEPT := 60.0

var arena: Arena
var cat: Cat
## Playing online, as host or guest: what's said between them. Online, the menu doesn't stop the
## world, which is everyone's.
var _online: Online
## The room's code (or a host's address) a guest types to join, and the seed of the run under way,
## for guests to lay it out.
var _address := ""
## Host: what happened since the guests were last sent the world.
var _served: Array[Dictionary] = []
## Guest: where the host last had each thing that moves, and how long since; and their own cat,
## where it's guessed to be, the steering sent, and each guess by the steering it was made for.
var _truth := {}
var _since_world := 0.0
var _guessed := Vector2.INF
var _steered := 0
var _guesses: Array[Array] = []
var _run_seed := 0
var _world: Node2D
var _camera: Camera2D
var _overlay: Overlay
var _muzzle_light: PointLight2D
## Up a level, a glow from him that fades: how much of it is left, and the level last seen.
var _level_light: PointLight2D
var _level_glow := 0.0
var _glow_level := -1
const LEVEL_GLOW_TIME := 0.9
var _entities: EntitiesView
var _audio: AudioDirector
## The gamepads shaking as the fight does.
var _rumble := Rumble.new()
## The keys and buttons page: the row and column chosen (0 the keyboard, 1 the gamepad), the action
## waiting on a key or button ("" when none), what was last said about a binding, and the frame a
## binding was made in, whose presses mean nothing else.
var _control_choice := 0
var _control_column := 0
var _listening := ""
var _control_note := ""
var _bound_on_frame := -1
## Reading the cards and banishing, set to be pressed once and again: which are on, by action and
## player, and the frame each last flipped, so asking twice in one frame flips it once.
var _toggled := {}
var _flipped_on := {}
## The letter chosen on the join page's grid, as column and row.
var _letter_choice := Vector2i.ZERO
var _music: MusicDirector
var _ground: GroundView
var _outfit := 0
## The weapon he starts with, once chosen: until then the run waits.
var _start_weapon := ""
## Allies on one screen, players past the first, each as {device, cat, weapon, coat, forged}: they join
## on a gamepad of their own while Endless's start is being chosen, and the run waits for each of
## them to choose too.
var _allies: Array[Dictionary] = []
## The device player 0 last used, a gamepad's id or -1 for the keyboard, so their own gamepad
## never joins as someone else.
var _last_device := -1
## For screenshots: allies standing in from the start, with nobody steering them.
var _dev_crew := 0
## To try playing online: host an Endless run, held until a guest is in it; or join a host at an
## address, starting with the weapon --start names.
var _dev_host := false
var _dev_join := ""
var _dev_guest_weapon := ""
## A rooms service of one's own to try room codes against (wrangler dev, say), not the game's.
var _dev_rooms := ""
## A newer version than this one, and where to get it, once the title has asked; and, to try the
## asking out, a service of one's own to ask (--updates=<address>).
var _newer := ""
var _newer_page := ""
var _updates: Updates
var _dev_updates := ""
## Which page is showing ("" while playing), the page the settings return to, and the rows chosen.
var _page := ""
var _settings_from := "pause"
## The damage table and the run history open over another page, and go back to it; the history's
## chosen run.
var _report_from := "pause"
var _history_choice := 0
const REPORTS: Array[String] = ["damage", "history"]
var _setting_choice := 0
var records := Records.new()
## The village and what's been brought home to it; and the reset's question: "" before it's
## asked, "asking" once it has been, "done" after.
var village := Village.new()
var _reset_state := ""
## Where he is: on the "title", "arriving" in the village (walking in, a cutscene), in the
## "village", "leaving" it (seen off, a cutscene), or on a "run".
var _place := "run"
## Telling Discord what he's playing (null while it isn't), how long since it was last told, and
## since when he's been doing what it says: this run, or being home.
var _presence: DiscordPresence
var _presence_for := 0.0
var _doing_since := 0
var village_map: VillageMap
var _village_view: VillageView
var _arena_layer: Node2D
var _village_layer: Node2D
var _shade: CanvasModulate
## Puts the mouse's pointer away again, a moment after it last moved.
var _pointer_away: Timer
## Night coming on over the village, while it does.
var _nightfall: Tween
## The burning roofs' light in the siege, one for each roof that can catch.
var _fire_lights: Array[PointLight2D] = []
const SIEGE_FIRES := 4
## The cutscene playing, if one is: the walk into the village, with or without the opening told
## over it.
var _cutscene: Cutscene
var _open_village_first := false
## Whether the runs this session go out from the village, so starting again keeps its rules.
var _ran_from_village := false
## The run under way: an area's id, or "endless"; whether its story is being told going in, or
## the area is being freed; and how long the freeing has left at least.
var _run_kind := ""
var _briefing := false
## Walking into the run, from where he came in to where the run starts, and how fast.
var _entering := false
var _entering_to := Vector2.ZERO
var _entering_pace := Cat.SPEED
## How long he's been down, the run over (below 0 while it isn't).
var _down_for := -1.0
## How long since the boss went down, freeing the area; and the story to tell once its fall's been
## watched.
var _falling_for := 0.0
var _freed_lines: Array = []
var _freeing := false
var _free_for := 0.0
var _dev_area := ""
## A run's seed, fixed for trying things: the same clearing or grove, laid out the same, twice.
var _dev_seed := -1
var _dev_grove := false
## The cub to try out in a grove, as its element and rank, from --cub; and whether the last run
## home was a grove's, for the walk in.
var _dev_cub := ""
var _cleansed := false
## For trying out the Chairman of the Free Float, --chairman: a grove cleansed at once, and him out
## of the trees straight after.
var _dev_chairman := false
## How many of Jogiboy's barks, and of his words about the news, have been heard.
var _barks_heard := 0
var _moments_heard := 0
## The grove this run is in, as the village keeps that its line was told: "grove:<id>".
var _grove_told := ""
var _horde_kind := "rat"
var _dev_freed := false
## For screenshots: how many runs a freed area has had to grow back (below 0, all it needs).
var _dev_regrown := -1
var _dev_boss := false
## For screenshots: the boss with this share of its health left, as if it's been fought, by the
## weapon he starts with; and when it goes down, in seconds into the run (below 0, never).
var _boss_left := 1.0
## For screenshots: the camera kept on the boss, not on him.
var _watch_boss := false
var _boss_down_after := -1.0
var _at_door := ""
## Which forged weapon the start choice's third card shows.
var _open_shop_first := false
## --tidings: news waiting in the village, under its "!"s: at the smithy, at the board, with the
## Elder, and Jogiboy's find.
var _dev_tidings := false
## --report=<damage or history>: that page opens over the pause menu when --menu-after opens it.
var _dev_report := ""
## A line the village says (what was restored, or why not), and for how long more; and the row
## chosen in a shop.
var _village_message := ""
var _village_message_for := 0.0
var _shop_choice := 0
var _shop_tab := 0
## Buildings the story has brought back since he last walked into the village: told, and shown
## coming back, as he walks home.
var _just_restored: Array[String] = []
## What's new since he last walked in, as {title, text}: set out once the walk in is done.
var _news: Array[Dictionary] = []
## Whether Jogiboy has something to give him once he's walked in.
## The weapons a first draw is dealt from, by name: what's packed, on a run from the village; on
## any other, what any village has lying about.
func _weapon_pool() -> Array[String]:
	if _ran_from_village:
		return village.packed_weapons()
	var names: Array[String] = []
	for id in Village.STARTING:
		if id.begins_with("weapon:"):
			names.append(id.trim_prefix("weapon:"))
	return names


## Whether he last went out west, down the forest path, not through the gate: he comes home that way.
var _went_west := false
## Whether closing the news goes on to the siege: only the news set out on the walk in does.
var _besiege_after_news := false
## Whether the spirits have just beaten him back in the siege: they let the village be until he
## next walks home.
var _spirits_withdrew := false
var _force_intro := false
## For trying the late game without playing to it: the minute an Endless run starts at, and the
## level the crew starts at.
var _dev_minute := 0.0
var _dev_level := 0
## Which of the last run's numbers beat the best.
var _beaten: Array[String] = []
var settings := Settings.new()
## Settings and records are read and written only in a real session: a development flag never
## touches them.
var _keeping_settings := false
var _open_settings_first := false
## For screenshots: the privacy page opened from the settings.
var _open_privacy_first := false
## For screenshots: the keys and buttons page opened from the settings.
var _open_keys_first := false
## For pictures of the game: the title bare but for its name.
var _overlay_cover := false
var _open_menu_first := false
var _open_title_first := false
## For screenshots: he goes down this many seconds into the run (never, below 0).
var _down_after := -1.0
var _menu_after := -1.0
## For screenshots: show the cards' explanations as if Tab were held.
var _always_reading := false
var _menu_choice := 0
var _start := Arena.SIZE / 2.0
## Whether a development flag put him somewhere, so an area doesn't move him to its own start.
var _placed := false
var _fallen := 0
var _fireflies := 0
var _giants := 0
var _dogs := 0
var _chainsaws := 0
var _mutations: PackedStringArray = []
var _dodge_every := 0.0
var _offer: PackedStringArray = []
var _support: PackedStringArray = []
var _machine := false
var _cages := 0
var _since_dodge := 0.0
var _giant_from := Vector2(3.5, -1.0)
var _walk := Vector2.ZERO
var _frames := 1
var _frames_saved := 0
var _sturdy := false
var _behind := 0.0
var _screenshot_path := ""
var _screenshot_after := 4.0


func _ready() -> void:
	InputActions.register()
	# Nothing here is pointed at: the pointer's put away, and comes back for a moment when the
	# mouse is moved, so it can be found to take somewhere else.
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	_pointer_away = Timer.new()
	_pointer_away.one_shot = true
	_pointer_away.wait_time = POINTER_SHOWS
	_pointer_away.process_mode = Node.PROCESS_MODE_ALWAYS
	_pointer_away.timeout.connect(func() -> void: Input.mouse_mode = Input.MOUSE_MODE_HIDDEN)
	add_child(_pointer_away)
	var horde := 0
	var spawning := true
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--horde="):
			horde = argument.trim_prefix("--horde=").to_int()
		elif argument.begins_with("--at="):
			var parts := argument.trim_prefix("--at=").split(",")
			_start = Vector2(parts[0].to_float(), parts[1].to_float())
			_placed = true
		elif argument.begins_with("--fallen="):
			_fallen = argument.trim_prefix("--fallen=").to_int()
		elif argument.begins_with("--fireflies="):
			_fireflies = argument.trim_prefix("--fireflies=").to_int()
		elif argument.begins_with("--walk="):
			var parts := argument.trim_prefix("--walk=").split(",")
			_walk = Vector2(parts[0].to_float(), parts[1].to_float())
		elif argument.begins_with("--frames="):
			_frames = argument.trim_prefix("--frames=").to_int()
		elif argument.begins_with("--giant-from="):
			var parts := argument.trim_prefix("--giant-from=").split(",")
			_giant_from = Vector2(parts[0].to_float(), parts[1].to_float())
		elif argument.begins_with("--chainsaw="):
			_chainsaws = argument.trim_prefix("--chainsaw=").to_int()
		elif argument == "--host":
			_dev_host = true
		elif argument.begins_with("--updates="):
			_dev_updates = argument.trim_prefix("--updates=")
		elif argument.begins_with("--rooms="):
			_dev_rooms = argument.trim_prefix("--rooms=")
		elif argument.begins_with("--join="):
			_dev_join = argument.trim_prefix("--join=")
		elif argument.begins_with("--crew="):
			_dev_crew = clampi(argument.trim_prefix("--crew=").to_int(), 1, MOST_PLAYERS) - 1
		elif argument.begins_with("--cage="):
			_cages = argument.trim_prefix("--cage=").to_int()
		elif argument.begins_with("--villagers="):
			for index in argument.trim_prefix("--villagers=").to_int():
				village.cats.append({"name": Cage.NAMES[index % Cage.NAMES.size()], "coat": Cage.COATS[index % Cage.COATS.size()]})
		elif argument.begins_with("--seed="):
			_dev_seed = argument.trim_prefix("--seed=").to_int()
		elif argument.begins_with("--minute="):
			_dev_minute = argument.trim_prefix("--minute=").to_float()
		elif argument.begins_with("--level="):
			_dev_level = argument.trim_prefix("--level=").to_int()
		elif argument.begins_with("--offerings="):
			village.offerings = argument.trim_prefix("--offerings=").to_int()
		elif argument.begins_with("--salvage="):
			village.salvage = argument.trim_prefix("--salvage=").to_int()
		elif argument.begins_with("--cloth="):
			village.cloth = argument.trim_prefix("--cloth=").to_int()
		elif argument.begins_with("--at-door="):
			_at_door = argument.trim_prefix("--at-door=")
		elif argument == "--shop":
			_open_shop_first = true
		elif argument == "--tidings":
			_dev_tidings = true
		elif argument.begins_with("--report="):
			_dev_report = argument.trim_prefix("--report=")
		elif argument.begins_with("--looks="):
			# Worn, as if bought: a coat, the banners, the door curtains, the awnings.
			for id in argument.trim_prefix("--looks=").split(",", false):
				if Village.LOOKS.has(id):
					if not id in village.looks:
						village.looks.append(id)
					village.wear_look(id)
		elif argument.begins_with("--restored="):
			var names := argument.trim_prefix("--restored=")
			village.restored.assign(VillageMap.building_names() if names == "all" else Array(names.split(",", false)))
		elif argument.begins_with("--liberated="):
			# Freed, as if by the story: what freeing them teaches, and where the next run goes.
			for id in argument.trim_prefix("--liberated=").split(",", false):
				village.liberated.append(id)
			village.next_run = village.next_area()
		elif argument.begins_with("--area="):
			_dev_area = argument.trim_prefix("--area=")
		elif argument == "--grove":
			_dev_grove = true
		elif argument == "--chairman":
			_dev_grove = true
			_dev_chairman = true
		elif argument.begins_with("--cub="):
			_dev_cub = argument.trim_prefix("--cub=")
			_dev_grove = true
		elif argument.begins_with("--horde-kind="):
			_horde_kind = argument.trim_prefix("--horde-kind=")
		elif argument == "--freed":
			_dev_freed = true
		elif argument.begins_with("--regrown="):
			_dev_freed = true
			_dev_regrown = argument.trim_prefix("--regrown=").to_int()
		elif argument == "--boss":
			_dev_boss = true
		elif argument == "--watch-boss":
			_dev_boss = true
			_watch_boss = true
		elif argument.begins_with("--boss-hurt="):
			_dev_boss = true
			_boss_left = argument.trim_prefix("--boss-hurt=").to_float()
		elif argument.begins_with("--boss-down-after="):
			_dev_boss = true
			_boss_down_after = argument.trim_prefix("--boss-down-after=").to_float()
		elif argument == "--village":
			_open_village_first = true
		elif argument == "--intro":
			_force_intro = true
		elif argument == "--machine":
			_machine = true
		elif argument.begins_with("--support="):
			_support = argument.trim_prefix("--support=").split(",", false)
		elif argument.begins_with("--offer="):
			_offer = argument.trim_prefix("--offer=").split(",", false)
		elif argument.begins_with("--dodge-every="):
			_dodge_every = argument.trim_prefix("--dodge-every=").to_float()
		elif argument.begins_with("--mutations="):
			_mutations = argument.trim_prefix("--mutations=").split(",", false)
		elif argument.begins_with("--dogs="):
			_dogs = argument.trim_prefix("--dogs=").to_int()
		elif argument.begins_with("--giant="):
			_giants = argument.trim_prefix("--giant=").to_int()
		elif argument == "--no-spawn":
			spawning = false
		elif argument.begins_with("--gear="):
			_outfit = clampi(argument.trim_prefix("--gear=").to_int(), 0, OUTFITS.size() - 1)
		elif argument.begins_with("--start="):
			_start_weapon = argument.trim_prefix("--start=")
		elif argument == "--no-blood":
			settings.set_value("gameplay", "blood", false)
		elif argument == "--reading":
			_always_reading = true
		elif argument == "--menu":
			_open_menu_first = true
		elif argument == "--title":
			_open_title_first = true
		elif argument.begins_with("--down-after="):
			_down_after = argument.trim_prefix("--down-after=").to_float()
		elif argument == "--settings":
			_open_settings_first = true
		elif argument == "--cover":
			# The title with nothing on it but its name, for a picture of the game.
			_open_title_first = true
			_overlay_cover = true
		elif argument == "--privacy":
			_open_settings_first = true
			_open_privacy_first = true
		elif argument == "--keys":
			_open_settings_first = true
			_open_keys_first = true
		elif argument.begins_with("--prompts="):
			# As if a gamepad of that family were in his hands: its buttons in every prompt.
			settings.set_value("controls", "prompts", argument.trim_prefix("--prompts="))
			InputActions.last_used = "gamepad"
		elif argument.begins_with("--menu-after="):
			_menu_after = argument.trim_prefix("--menu-after=").to_float()
		elif argument == "--sturdy":
			_sturdy = true
		elif argument.begins_with("--screenshot="):
			_screenshot_path = argument.trim_prefix("--screenshot=")
		elif argument.begins_with("--screenshot-after="):
			_screenshot_after = argument.trim_prefix("--screenshot-after=").to_float()
	# The cub given, at a rank and in an element, to try out: in a grove, or at the shrine.
	if not _dev_cub.is_empty():
		if not village.truce():
			village.liberated.append("siege")
		village.give_cub()
		village.cub_rank = clampi(_dev_cub.get_slice(":", 1).to_int(), 1, Companion.MOST_RANK) if _dev_cub.contains(":") else 1
		var element := _dev_cub.get_slice(":", 0)
		if element in Companion.ELEMENTS and not element in village.elements:
			village.elements.append(element)
		village.cub_element = element if element in village.elements else "ember"
	# A screenshot can't wait for someone to choose, unless it's of the choice itself.
	if not _screenshot_path.is_empty() and _start_weapon.is_empty() and not "--choose" in OS.get_cmdline_user_args():
		_start_weapon = "handgun"
	_keeping_settings = OS.get_cmdline_user_args().is_empty()
	if _keeping_settings:
		settings.load_from()
		records.load_from()
		village.load_from()
		# A village kept before the story brought buildings back: whatever it's earned stands.
		village.catch_up()
	settings.apply()
	# A development run is silent unless asked: screenshots shouldn't blast whoever's nearby.
	_silent = not _keeping_settings and not "--sound" in OS.get_cmdline_user_args()
	_sound_on_or_off()
	_build_scene()
	_overlay.cover = _overlay_cover
	_doing_since = int(Time.get_unix_time_from_system())
	_set_up_presence()
	_entities.blood = settings.get_value("gameplay", "blood")
	_overlay.health_shown = settings.get_value("graphics", "health")
	_overlay.damage_numbers = settings.get_value("gameplay", "damage_numbers")
	_dev_guest_weapon = _start_weapon if not _start_weapon.is_empty() else "handgun"
	# A real session opens on the title; a development run goes straight into the fight it set up.
	if not _dev_join.is_empty():
		_show_title()
		_online.join(_dev_join)
		_open_page("waiting")
	elif _keeping_settings or _open_title_first:
		_show_title()
	elif _open_village_first:
		_enter_village(VillageMap.HOME_SPOT)
		_place = "village"
		if _dev_tidings:
			village.tell("board", "On the map: the deep forest", "Choose it here, at the board by the gate.")
			village.tell("elder", "Ankle cutter", "A dodge mutation, on your cards from now on.")
			village.jogiboy_found = Village.JOGIBOY_FINDS
			_teach_packing_when_due()
		for building in village_map.buildings:
			if building.name == _at_door:
				var footprint: Rect2 = building.footprint
				village_map.cat.body.position = VillageMap.door_step(footprint)
		if _open_shop_first and not _at_door.is_empty():
			_use(_at_door)
		if _force_intro:
			_enter_village(VillageMap.TITLE_SPOT)
			_arrive(true)
	else:
		_begin(horde, spawning)
		if not _dev_area.is_empty():
			if _dev_freed:
				village.liberated.append(_dev_area)
				village.told.append_array(["intro:" + _dev_area, "outro:" + _dev_area])
				if _dev_regrown >= 0 and _dev_regrown < Village.HEALS_IN:
					village.regrowing[_dev_area] = _dev_regrown
			elif _dev_boss:
				# With the goal done, the story going in is long told.
				village.told.append("intro:" + _dev_area)
			_set_up_run(_dev_area)
			if _dev_boss:
				arena.goal_done = true
				arena._bring_in_the_boss()
				if _boss_left < 1.0:
					_wear_the_boss(_boss_left)
		elif _dev_grove:
			if not village.truce():
				village.liberated.append("siege")
			_set_up_run("endless")
			if _dev_chairman:
				arena.chairman_due = true
				arena.chairman_after = 1.0
				for drain in arena.drains:
					drain.dammed = 1.0
					drain.done = true
		elif not _dev_host:
			# Endless's clearing as a run has it: its own shape, from --seed if given.
			_set_up_run("endless")
		_start_late()
		if _dev_host:
			_online.host()
			if _run_kind.is_empty():
				_set_up_run("endless")
		for index in _dev_crew:
			_join(-10 - index)
			_allies[index].weapon = "handgun"
			_dress_ally(_allies[index])
		if _open_menu_first or _open_settings_first:
			_open_page("pause")
			if _open_settings_first:
				_settings_from = "pause"
				_page = "privacy" if _open_privacy_first else ("controls" if _open_keys_first else "settings")
				if _open_keys_first:
					_control_column = 0 if InputActions.last_used == "keyboard" else 1


func _build_scene() -> void:
	# The menu and the interface keep running when the world is paused; the world doesn't.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_world = Node2D.new()
	_world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_world)
	# The forest floor under the canopy is dim; the sun only reaches it in shafts.
	_shade = CanvasModulate.new()
	_shade.color = SHADE
	_world.add_child(_shade)
	# The clearing's views on one layer, the village's on another: one shows at a time.
	_arena_layer = Node2D.new()
	_world.add_child(_arena_layer)
	_village_layer = Node2D.new()
	_village_layer.visible = false
	_world.add_child(_village_layer)
	_village_view = VillageView.new()
	_village_layer.add_child(_village_view)
	# A light for each roof that can burn in the siege, out until it does.
	var fire_texture := _soft_light(Vector2i(260, 220))
	for index in SIEGE_FIRES:
		var fire := PointLight2D.new()
		fire.texture = fire_texture
		fire.color = Palette.HI_VIS
		fire.height = 30.0
		fire.energy = 0.0
		_village_layer.add_child(fire)
		_fire_lights.append(fire)
	_ground = GroundView.new()
	_arena_layer.add_child(_ground)
	_entities = EntitiesView.new()
	_arena_layer.add_child(_entities)
	var canopy := CanopyView.new()
	canopy.ground = _ground
	_arena_layer.add_child(canopy)
	var shaft_texture := _soft_light(Vector2i(220, 120))
	for spot in SHAFTS:
		var shaft := PointLight2D.new()
		shaft.texture = shaft_texture
		shaft.position = spot * World.PIXELS_PER_METER
		# Slanting in from the top left.
		shaft.rotation = deg_to_rad(-30.0)
		shaft.color = Palette.BRASS_LIGHT
		shaft.energy = 0.7
		shaft.height = 60.0
		_arena_layer.add_child(shaft)
	_muzzle_light = PointLight2D.new()
	_muzzle_light.texture = _soft_light(Vector2i(96, 96))
	_muzzle_light.color = Palette.SPARK
	_muzzle_light.height = 12.0
	_muzzle_light.energy = 0.0
	_arena_layer.add_child(_muzzle_light)
	_level_light = PointLight2D.new()
	_level_light.texture = _soft_light(Vector2i(160, 160))
	_level_light.color = Palette.SPARK
	_level_light.height = 20.0
	_level_light.energy = 0.0
	_arena_layer.add_child(_level_light)
	_camera = Camera2D.new()
	_world.add_child(_camera)
	_audio = AudioDirector.new()
	add_child(_audio)
	_audio.setup(_world)
	_music = MusicDirector.new()
	add_child(_music)
	_music.setup()
	var interface := CanvasLayer.new()
	interface.layer = 10
	add_child(interface)
	_updates = Updates.new()
	_updates.found.connect(func(version: String, page: String) -> void:
		_newer = version
		_newer_page = page)
	add_child(_updates)
	_online = Online.new()
	_online.name = "Online"
	_online.game = self
	if not _dev_rooms.is_empty():
		_online.service = _dev_rooms
	add_child(_online)
	_overlay = Overlay.new()
	_overlay.allies = _allies
	interface.add_child(_overlay)


func _begin(horde: int, spawning: bool) -> void:
	_part_the_crew()
	_place = "run"
	_show_layer(false)
	_music.place = "run"
	arena = Arena.new()
	arena.spawning = spawning
	arena.most_fallen = settings.get_value("graphics", "fallen")
	cat = arena.add_cat(_start)
	cat.aim_mode = settings.get_value("gameplay", "aim")
	_dress()
	for mutation in _mutations:
		if Upgrades.MUTATIONS.has(mutation):
			Upgrades.apply(cat, {"id": "mutation:" + mutation, "rarity": Upgrades.Rarity.COMMON})
		else:
			push_warning("There's no dodge mutation called %s." % mutation)
	for support in _support:
		if Upgrades.SUPPORT.has(support):
			Upgrades.apply(cat, {"id": "support:" + support, "rarity": Upgrades.Rarity.COMMON})
		else:
			push_warning("There's no support called %s." % support)
	if not _offer.is_empty():
		var choices: Array[Dictionary] = []
		for index in mini(_offer.size(), Upgrades.CHOICES):
			choices.append({"id": _offer[index], "rarity": mini(index, Upgrades.Rarity.LEGENDARY)})
		cat.offers.append(choices)
	if _sturdy:
		cat.health = 1.0e9
	for index in horde:
		arena.add_creature(arena.edge_point() * 0.7 + Arena.SIZE * 0.15, _horde_kind)
	for index in _giants:
		arena.add_giant(_start + _giant_from + Vector2(index, index))
	for index in _chainsaws:
		arena.add_giant(_start + _giant_from + Vector2(-index, index), "chainsaw")
	if _machine:
		arena.add_machine(_start + Vector2(6.5, 1.5), PI)
	for index in _cages:
		arena.add_cage((_start + (Vector2(0.5, 0.0) if index == 0 else Vector2.from_angle(index * 2.4) * 12.0)).clamp(Vector2.ONE * 1.5, Arena.SIZE - Vector2.ONE * 1.5))
	for index in _dogs:
		arena.add_creature(_start + Vector2.from_angle(index * 2.1) * 4.0, "dog")
	for index in _fallen:
		var body := Body.new()
		body.radius = 0.08
		body.position = _start + Vector2(arena.random.randf_range(-7.0, 7.0), arena.random.randf_range(-4.0, 4.0))
		arena.fallen.append(body)
	for index in _fireflies:
		var spot := _start + Vector2(arena.random.randf_range(-8.0, 8.0), arena.random.randf_range(-5.0, 5.0))
		if spot.distance_to(_start) > Fireflies.PULL + 0.5:
			arena.fireflies.rise(spot, Fireflies.SPLIT_FROM if index % 7 == 0 else 1, arena.time - 1.0 if index % 3 else arena.time)
	_watch(arena, cat)
	# The view starts on him, even if a menu opens before the first frame moves it.
	_camera.position = World.to_screen(cat.body.position)


## Every view follows this arena, and this cat (or none, behind the title).
func _watch(watched: Arena, watched_cat: Cat) -> void:
	_entities.arena = watched
	_ground.arena = watched
	_audio.watch(watched)
	_rumble.forget()
	_toggled.clear()
	_music.arena = watched
	_music.cat = watched_cat
	_overlay.arena = watched
	_overlay.cat = watched_cat


## The title, over the forest path into the village, with him on it.
func _show_title() -> void:
	_enter_village(VillageMap.TITLE_SPOT)
	village_map.cat.facing = Vector2.RIGHT
	_place = "title"
	_music.place = "intro"
	_open_page("title")
	# Whether there's a newer version: once a launch, only in a real session, and only if the
	# player hasn't turned it off. A development run asks only a service it's given.
	if not _dev_updates.is_empty():
		_updates.check(Updates.web(_dev_updates))
	elif _keeping_settings and settings.get_value("online", "updates"):
		_updates.check()


## Into the village, with everyone he's brought home in it, and him standing at a spot.
func _enter_village(spot: Vector2) -> void:
	_doing_since = int(Time.get_unix_time_from_system())
	# Home, the allies' gamepads are his again, and guests still out with him wait for the next.
	_part_the_crew()
	if _online.hosting:
		_online.run_over({})
	_village_view.arena = null
	village_map = VillageMap.new(village.at_home(), village.restored, 39, "sawpits" in village.liberated)
	village_map.cat.body.position = spot
	village_map.cat.coat = village.coat
	_village_view.dress(village)
	_village_view.village = village_map
	_village_view.village_record = village
	_show_layer(true)
	_music.place = "village"
	# Nothing to fight here: the clearing's views watch an empty one, out of sight.
	arena = Arena.new()
	arena.spawning = false
	cat = null
	_watch(arena, null)
	_overlay.village_map = village_map
	_start_weapon = ""
	_outfit = 0
	_camera.position = _village_camera()


func _show_layer(village_showing: bool) -> void:
	_village_layer.visible = village_showing
	_arena_layer.visible = not village_showing
	if _nightfall != null:
		_nightfall.kill()
		_nightfall = null
	_shade.color = VILLAGE_SHADE if village_showing else SHADE
	_overlay.place = "village" if village_showing else "run"
	if not village_showing:
		_overlay.village_map = null
		_cutscene = null
		_overlay.intro = ""
		_overlay.cutscene = false


## He walks into the village, a cutscene: from the forest path, the first time with the Elder
## out to meet him and the story's opening told as he goes; or home from a run, with whatever
## has happened since told on the way in: what an area freed teaches him, from the cat who
## teaches it, and what's been restored. Whoever has something to say comes over to say it. Then
## what's new is set out, a line on each.
func _arrive(from_the_forest: bool) -> void:
	_place = "arriving"
	var telling := from_the_forest and (not village.intro_seen or _force_intro)
	var spot := VillageMap.HOME_SPOT if from_the_forest else (VillageMap.RETURN_WEST if _went_west else VillageMap.RETURN_SPOT)
	if telling:
		# The Elder comes out to meet him where he walks into the village.
		spot = VillageMap.MEETING_SPOT
	var lines: Array = []
	_news.clear()
	if telling:
		lines = INTRO.duplicate()
		village_map.jogi_held = true
		_news.append({"title": "The village", "text": "Walk with %s. At a door, %s uses what's inside; a ruin's door says what brings it back." % [InputActions.words("move"), InputActions.words("menu_choose")]})
		_news.append({"title": "The gate", "text": "Walk out through the gate, on the right, or back down the forest path, on the left, to set out. The board by the gate chooses where."})
	elif not from_the_forest:
		for area_id in _lessons_due():
			# What's happened at home is told on the walk in. What its cat teaches waits with them,
			# a lesson a mutation, to be gone and heard: it was too much to take in on one walk.
			lines.append_array(Areas.named(area_id).get("home", []))
			village.set_lessons(area_id)
			var after := Areas.ids().find(area_id) + 1
			if after < Areas.ids().size() and not Areas.ids()[after] in village.liberated:
				village.tell("board", "On the map: " + (Areas.named(Areas.ids()[after]).name as String).to_lower(), "Choose it here, at the board by the gate.")
		lines.append_array(village.restored_lines(_just_restored))
		# Granny Whiskers reads what papers he's brought home, to be heard at her door. And the sign
		# goes up after all, if the airstrip was freed before she had the words for it: once he's
		# heard that she has them.
		village.read_papers()
		if Village.FIVE_WORDS in village.told and "airstrip" in village.liberated and not Village.SIGN_UP in village.told and not Village.SIGN_LATER in village.told:
			lines.append_array(Areas.SIGN_LATER)
			village.told.append(Village.SIGN_LATER)
		# Home with the Chairman of the Free Float, beaten: the one who did the burning, in his own
		# words.
		if Village.CHAIRMAN_CAUGHT in village.told and not Village.CHAIRMAN in village.told:
			lines.append_array(Areas.CHAIRMAN_LINES)
			village.told.append(Village.CHAIRMAN)
			_keep_village()
		# Home from the first grove, the Great Tiger is at the shrine, with the spirits' gift.
		if _cleansed and village.give_cub():
			lines.append_array(GIFT_LINES)
			village.tell("shrine", "The charm", "The cub goes with you to the groves, at your heel. Here at the shrine, offerings from the groves rank it up, and wake its other elements.")
			_keep_village()
		_cleansed = false
		# With the last area free, the spirits come as he walks home: the first time, Jogiboy smells
		# them before anyone sees them.
		if _siege_coming() and not "send_off:siege" in village.told:
			lines.append_array(Areas.named("siege").send_off)
		# Jogiboy, the village's finder, has dug something up while he was gone: he keeps it for him.
		village.jogiboy_found += Village.JOGIBOY_FINDS
		for building in _just_restored:
			village.tell(building, _building_name(building).capitalize(), Village.EXPLAINS[building])
	if not telling:
		_teach_packing_when_due()
	_cutscene = Cutscene.new(lines, settings.get_value("gameplay", "story_waits"))
	for building in _just_restored:
		_village_view.restoring(building)
	_just_restored.clear()
	village_map.walk_to(spot)
	for line: Variant in lines:
		var who: String = line.get("by", "") if line is Dictionary else ""
		if who == "elder":
			village_map.elder_meets(spot)
		elif not who.is_empty():
			village_map.call_over(who, spot)
	# The opening's own music plays on through its walk; any other walk in has the village's.
	_music.place = "intro" if telling else "village"
	if not lines.is_empty():
		# Slow enough that he reaches the spot as the last line ends, if it's left to run.
		village_map.stroll_speed = clampf(village_map.walking_to.distance_to(village_map.cat.body.position) / _cutscene.length(), SLOWEST_WALK, VillageMap.WALK_IN_SPEED)
	_overlay.cutscene = true


## Home with the smithy standing, Uncle Anvil has a word for him, once: a run starts with whatever the
## pack deals him, so what he packs is what he'll draw. Heard at the smithy, it's taught.
func _teach_packing_when_due() -> void:
	if village.is_restored("smithy") and not Village.PACK_TAUGHT in village.told:
		village.tell("smithy", "Uncle Anvil, at the smithy",
			"\"Whatever's in your pack, you'll be grabbing it without looking once it starts: three to pick from, at the first level. So don't pack anything you can't use. Anything I forge goes in the pack too. And what the giants drop, I cut down first: everything of theirs is twice your length. Not the pistols. There's no gun shorter than a pistol.\"",
			Village.PACK_TAUGHT)


## Hears what's new there, set out on a page; the village keeps that it's been heard.
func _hear(at: String) -> void:
	var heard := village.hear(at)
	if heard.is_empty():
		return
	_keep_village()
	_overlay.news = heard
	_audio.interface("menu_choose")
	_open_page("news")


## Who he's close enough to talk to, of those who can have something for him: "jogiboy" or
## "elder", or "".
func _beside() -> String:
	var at := village_map.cat.body.position
	var near: Array[String] = []
	if village_map.jogi.body.position.distance_to(at) <= TALK_REACH:
		near.append("jogiboy")
	if village_map.elder.body.position.distance_to(at) <= TALK_REACH:
		near.append("elder")
	# Whoever has something for him, first: Jogiboy is always at his heel, and with nothing to say
	# he was in the way of the Elder, who had.
	for who in near:
		if village.has_tidings(who):
			return who
	return near[0] if not near.is_empty() else ""


## The areas freed whose lessons haven't been taught yet: they're taught at home, the first time
## he walks in after.
func _lessons_due() -> Array[String]:
	var due: Array[String] = []
	for area_id in village.liberated:
		if not ("teach:" + area_id) in village.told and not (Areas.named(area_id).get("teaches", {}).get("lines", []) as Array).is_empty():
			due.append(area_id)
	return due


## The walk in plays on its own. Enter hurries the lines along; Escape skips the whole scene, and
## he's simply there. With nothing (left) to tell, he walks in at his full pace. Then what's new.
func _arriving(delta: float) -> void:
	var skip := Input.is_action_just_pressed("pause")
	_cutscene.step(delta, Input.is_action_just_pressed("menu_choose"), skip, Input.is_action_pressed("menu_choose"))
	if village_map.jogi_held and (skip or _cutscene.done() or _cutscene.line >= INTRO.find(JOGIBOY_TROTS_UP)):
		village_map.jogi_held = false
	_overlay.intro = _cutscene.written()
	_overlay.intro_whole = _cutscene.whole()
	_overlay.speaker = _cutscene.speaker()
	_overlay.mood = _cutscene.mood()
	if _cutscene.done() or _cutscene.lines.is_empty():
		village_map.stroll_speed = VillageMap.WALK_IN_SPEED
		_music.place = "village"
	if skip and village_map.walking():
		village_map.cat.body.position = village_map.walking_to
		village_map.walking_to = Vector2.INF
	_step_village(delta)
	if not village_map.walking() and _cutscene.done() or skip:
		# Told, or skipped: either way it's been told.
		if not _cutscene.lines.is_empty() and not village.intro_seen:
			village.intro_seen = true
		for area_id in _lessons_due():
			village.told.append("teach:" + area_id)
		_keep_village()
		_place = "village"
		_cutscene = null
		_overlay.intro = ""
		_overlay.speaker = ""
		_overlay.cutscene = false
		village_map.elder_home()
		village_map.let_go()
		# What's new waits where it's told, marked with a "!": only the first walk in, with how to
		# walk at all, is set out at once.
		if not village.tidings.is_empty() or village.jogiboy_found > 0:
			_say("Something's new in the village: look for the !")
		if not _news.is_empty():
			_overlay.news = _news.duplicate()
			_besiege_after_news = true
			_open_page("news")
		else:
			_besiege()


## Whether the spirits come for the village as he walks home now.
func _siege_coming() -> bool:
	return _ran_from_village and village.siege_due() and not _spirits_withdrew


## Home with the last area free, and what's new read: the spirits are at the village, and the
## siege starts where he stands. Beaten back, they let it be until he next walks home.
func _besiege() -> void:
	if _spirits_withdrew:
		_spirits_withdrew = false
		return
	if not _siege_coming():
		return
	if not "send_off:siege" in village.told:
		village.told.append("send_off:siege")
		_keep_village()
	_note("the spirits come for the village")
	_start_run("siege")


## In the village: he walks where he's steered, and walking out on the path to the clearing
## starts a run.
func _in_village(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		_open_page("village_pause")
		return
	_village_message_for = maxf(_village_message_for - delta, 0.0)
	var door := village_map.at_door()
	var beside := _beside()
	_overlay.door = _door_prompt(door)
	if village.has_tidings(beside):
		_overlay.door = "%s has something for you: Enter to hear it" % ("Jogiboy" if beside == "jogiboy" else "The Elder")
	if Input.is_action_just_pressed("menu_choose") and village.has_tidings(beside):
		_hear(beside)
		return
	if Input.is_action_just_pressed("menu_choose") and village.has_tidings(door) and (door == "board" or village.is_restored(door)):
		_hear(door)
		return
	_overlay.leads_to = Areas.named(village.next_run).get("name", "Endless").to_lower() if village.next_run != "endless" else ("a sick grove" if village.truce() else "Endless")
	_overlay.message = _village_message if _village_message_for > 0.0 else ""
	_overlay.village_record = village
	if Input.is_action_just_pressed("menu_choose") and not door.is_empty():
		_use(door)
		return
	village_map.cat.steering = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _walk != Vector2.ZERO:
		village_map.cat.steering = _walk
	_step_village(delta)
	if village_map.leaving():
		_send_off()


## Out through the gate, and on into the forest. The first time he goes to an area, someone has a
## word for him on the way, and comes to the gate to say it; any other time he just goes, at his
## own pace.
func _send_off() -> void:
	_note("seen off to %s" % village.next_run)
	_place = "leaving"
	_overlay.door = ""
	var scene := "send_off:" + village.next_run
	var lines: Array = []
	if village.next_run != "endless" and not scene in village.told:
		lines = Areas.send_off_lines(village.next_run, village.can_write())
	_cutscene = Cutscene.new(lines, settings.get_value("gameplay", "story_waits"))
	var speakers := lines.filter(func(line: Variant) -> bool: return line is Dictionary).map(func(line: Dictionary) -> String: return line.by)
	# Out through the gate, or back down the forest path: he comes home the way he went.
	_went_west = village_map.leaving_west()
	village_map.see_off(speakers, _went_west)
	village_map.stroll_speed = VillageMap.WALK_IN_SPEED
	if not lines.is_empty():
		village_map.stroll_speed = clampf(village_map.cat.body.position.distance_to(village_map.walking_to) / _cutscene.length(), SLOWEST_WALK, VillageMap.WALK_IN_SPEED)
	_overlay.cutscene = true


## Seen off: Enter hurries the word he's given, Escape skips the lot, and once he's out of sight
## the run starts.
func _leaving(delta: float) -> void:
	var skip := Input.is_action_just_pressed("pause")
	_cutscene.step(delta, Input.is_action_just_pressed("menu_choose"), skip, Input.is_action_pressed("menu_choose"))
	_overlay.intro = _cutscene.written()
	_overlay.intro_whole = _cutscene.whole()
	_overlay.speaker = _cutscene.speaker()
	_overlay.mood = _cutscene.mood()
	if _cutscene.done():
		village_map.stroll_speed = VillageMap.WALK_IN_SPEED
	_step_village(delta)
	if skip or (_cutscene.done() and not village_map.walking()):
		if not _cutscene.lines.is_empty():
			village.told.append("send_off:" + village.next_run)
			_keep_village()
		_cutscene = null
		_overlay.intro = ""
		_overlay.speaker = ""
		_overlay.cutscene = false
		_start_run(village.next_run)


## What Enter does at a building's door, in words: what it holds, or for a ruin, what will bring
## it back.
func _door_prompt(building: String) -> String:
	if building.is_empty():
		return ""
	var name := _building_name(building)
	if building != "board" and not village.is_restored(building):
		return "%s, in ruins: %s" % [name.capitalize(), Village.restored_when(building)]
	if village.has_tidings(building):
		return "%s: something new, Enter to hear it" % name.capitalize()
	match building:
		"board": return "The map of the forest: choose where to go"
		"home": return "Your home: pack what you take"
		"smithy": return "The smithy: forge"
		"hut_0": return "The weaver's hut: looks"
		"longhouse": return "The Elder's longhouse: the book of stories"
		"watchtower": return "Saffron's watchtower: she tells you what's out there, on the board"
		"market": return "Coffee and Cream's market: trade"
		"healer": return "Auntie Clove's hut: a tonic for the next run"
		"shrine": return "The Great Tiger's shrine: the groves, and the cub" if village.gifted() else "The Great Tiger's shrine: the way to a sick grove"
	return "%s, home to two" % name.capitalize()


func _building_name(building: String) -> String:
	match building:
		"home": return "your home"
		"smithy": return "the smithy"
		"longhouse": return "the longhouse"
		"hut_0": return "the weaver's hut"
		"watchtower": return "the watchtower"
		"market": return "the market"
		"healer": return "the healer's hut"
		"shrine": return "the shrine"
	return "a hut"


## Enter at a door: a restored building is used (his pack, the smith's forge, the Elder's book,
## the weaver's looks); a ruin waits for the story to bring it back.
func _use(building: String) -> void:
	if building != "board" and not village.is_restored(building):
		_say("Not yet: %s" % Village.restored_when(building))
		_audio.interface("menu_back")
		return
	_shop_choice = 0
	_shop_tab = 0
	match building:
		"board":
			_open_page("board")
			# The map opens on where the next run goes.
			var rows := _shop_rows()
			for index in rows.size():
				if rows[index].id == village.next_run:
					_shop_choice = index
		"home":
			_open_page("pack")
		"smithy":
			_open_page("forge")
		"longhouse":
			_open_page("book")
		"hut_0":
			_open_page("looks")
		"market":
			_open_page("market")
		"healer":
			_open_page("healer")
		"watchtower":
			_say("Saffron: \"Everything I see, I've put on the board by the gate.\"")
		"shrine":
			_open_page("shrine")
			_shop_choice = 0


func _say(line: String) -> void:
	_village_message = line
	_village_message_for = 4.0


func _keep_village() -> void:
	if _keeping_settings:
		village.save()


## The shop pages' rows: what each is, where it stands, whether Enter can do anything with it,
## and its story. The board's are the map's places; the smithy's, one tab of what can be forged and
## packed; the looks'; and the book's, the story so far, a chapter a row.
func _shop_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if _page == "privacy":
		for topic: Array in PRIVACY:
			rows.append({"id": topic[0], "name": topic[0], "state": "", "can": false, "story": topic[1]})
		return rows
	if _page == "board":
		for area: Dictionary in Areas.LIST:
			var found := village.found(area.id)
			var free: bool = area.id in village.liberated
			# The siege isn't somewhere in the forest: it comes to the village, and isn't on the map.
			if area.get("in_the_village", false):
				continue
			var state: String = "free" if free else ("held by the company: " + area.goal.title.to_lower() if found else "not found yet")
			# From the watchtower, Saffron tells what's waiting there, and how to beat it.
			var told := ""
			if found and not free and village.is_restored("watchtower"):
				told = "%s. %s" % [Overlay.BOSS_NAMES.get(area.boss.type, area.boss.type), _sentence(area.boss.tip)]
			# Jogiboy sniffs out the caged cats there.
			var smelled := ""
			if found and not free:
				var caged := Village.caged_in(area.id)
				smelled = "Jogiboy smells %d caged %s here" % [caged, "cat" if caged == 1 else "cats"] if caged > 0 else "Jogiboy smells no cages here"
			rows.append({"id": area.id, "name": area.name if found else "Somewhere in the mist", "state": state, "can": found, "found": found, "free": free, "boss": told, "smelled": smelled})
		# Once there's peace with the forest, Endless is through the shrine.
		if not village.truce():
			rows.append({"id": "endless", "name": "Endless", "state": "a fresh clearing every run", "can": true, "found": true, "free": false})
	elif _page in ["forge", "pack"]:
		var kind: String = _tabs()[_shop_tab][0]
		for id in Village.everything():
			# The pack holds what he has, and shows the mutations still to be taught, and where.
			if id.get_slice(":", 0) == kind and (_page == "forge" or kind == "mutation" or village.has(id)):
				rows.append(_forge_row(id) if _page == "forge" else _pack_row(id))
		if rows.is_empty():
			rows.append({"id": "", "name": "Nothing yet", "state": "forged at the smithy", "can": false, "story": ""})
	elif _page == "market":
		for for_what: String in Village.TRADES:
			var price: Dictionary = Village.TRADES[for_what]
			var give := "salvage" if for_what == "cloth" else "cloth"
			rows.append({"id": for_what, "name": "%d %s for %d %s" % [price[give], give, price[for_what], for_what], "state": "trade",
				"can": village.get(give) >= price[give], "story": "Coffee and Cream argue over every price, and you still get the same one."})
	elif _page == "healer":
		rows.append({"id": "tonic", "name": "Turmeric tonic", "state": "ready for the next run" if village.tonic_ready else "%d salvage" % Village.TONIC_COST,
			"can": not village.tonic_ready and village.salvage >= Village.TONIC_COST, "does": "The next run starts with %d more rerolls" % Village.TONIC_REROLLS,
			"story": "Auntie Clove's own recipe: turmeric, tamarind, and something she won't tell you. Bitter. It works."})
	elif _page == "shrine":
		var chosen := village.next_run == "endless"
		rows.append({"id": "grove", "name": "To a sick grove", "state": "chosen: out through the gate" if chosen else "choose it", "can": not chosen,
			"does": "Endless: cleanse a grove still sick from the company, a fresh one every run",
			"story": "Through the shrine, the forest is the way it was before the company came, and sick where they've been."})
		if not village.gifted():
			rows.append({"id": "", "name": "The Great Tiger", "state": "waiting", "can": false, "does": "Cleanse a grove, and come home",
				"story": "The Great Tiger lies by the shrine with his eyes half shut. He's waiting for something."})
		else:
			var cost := village.next_rank_cost()
			rows.append({"id": "rank", "name": "The cub, rank %d of %d" % [village.cub_rank, Companion.MOST_RANK], "state": "%d offerings for the next" % cost if cost >= 0 else "fully grown",
				"can": cost >= 0 and village.offerings >= cost, "does": "Each rank adds %d%% to what its pounce does" % roundi(Companion.RANK_SHARE * 100.0),
				"story": "The Great Tiger takes the offerings, and Sprout grows a little. Slowly. Tigers do."})
			for element: String in Companion.ELEMENTS:
				var woken := element in village.elements
				var price: int = Village.ELEMENT_COSTS[element]
				var taken := village.cub_element == element
				rows.append({"id": "element:" + element, "name": Village.ELEMENT_NAMES[element], "state": "its element now" if taken else ("woken: take it?" if woken else "%d offerings to wake" % price),
					"can": not taken and (woken or village.offerings >= price), "does": Village.ELEMENT_DOES[element], "story": ELEMENT_STORIES[element]})
	elif _page == "book":
		for chapter in _chapters():
			var told: Array[String] = []
			for line: Variant in chapter.lines:
				# A line someone said is written down as theirs.
				told.append("%s: \"%s\"" % [_speaker_name(line.by), line.text] if line is Dictionary else str(line))
			rows.append({"id": chapter.name, "name": chapter.name, "state": "", "can": false, "story": " ".join(told)})
	else:
		for id: String in Village.LOOKS:
			var owned := id in village.looks
			var worn := village.wearing(id)
			var state := "worn" if worn else ("owned: wear it?" if owned else "%d cloth" % Village.LOOKS[id].cloth)
			rows.append({"id": id, "name": Village.LOOKS[id].name, "state": state, "can": owned or village.cloth >= Village.LOOKS[id].cloth})
	return rows


## What kind of thing it is, in words, under its picture: gear says where it's worn.
func _kind_of(id: String, card: Dictionary) -> String:
	match card.kind:
		"weapon": return "Weapon"
		"support": return "Support"
		"gear":
			var piece := id.trim_prefix("gear:")
			return "Gear, worn on the %s" % Upgrades.GEAR[piece].slot if Upgrades.GEAR.has(piece) else "Gear"
	return "Dodge mutation" if id.begins_with("mutation:") else (card.kind as String).capitalize()


## A thing at the smithy: forged already, or what forging it costs.
func _forge_row(id: String) -> Dictionary:
	var card := Upgrades.describe({"id": id, "rarity": Upgrades.Rarity.COMMON})
	var row := {"id": id, "name": card.name, "can": false, "story": card.story, "does": card.does, "item": card.item, "kind": _kind_of(id, card)}
	if id in Village.STARTING:
		row.state = "carried from the start"
	elif Areas.gives(id) != "":
		row.state = "Uncle Anvil's" if id in village.given() else "freeing %s brings it" % (Areas.named(Areas.gives(id)).name as String).to_lower()
		if not id in village.given():
			row.hint = "Uncle Anvil will have it once %s is free. The rest of it he'll tell you then." % (Areas.named(Areas.gives(id)).name as String).to_lower()
	elif id in village.forged:
		row.state = "forged"
	else:
		row.state = "%d salvage" % Village.FORGE[id]
		row.can = village.salvage >= Village.FORGE[id]
		row.hint = "Not forged yet: %d salvage. Its numbers and where it came from, Uncle Anvil tells once it's made." % Village.FORGE[id]
	return row


## A thing in his pack at home, and where it stands: packed, worn from the start, or left home; or
## a dodge mutation not taught yet, and where it will be.
func _pack_row(id: String) -> Dictionary:
	var card := Upgrades.describe({"id": id, "rarity": Upgrades.Rarity.COMMON})
	var row := {"id": id, "name": card.name, "story": card.story, "does": card.does, "item": card.item, "kind": _kind_of(id, card),
		"can": village.has(id)}
	if village.has(id):
		row.state = "worn from the start" if village.starting_piece == id else ("left home" if id in village.left_home else "taking it")
	else:
		row.state = "not learned yet"
		row.hint = "Not learned yet. Somebody out there still caged knows it."
		for area: Dictionary in Areas.LIST:
			if id.trim_prefix("mutation:") in Areas.teaches(area.id) and village.found(area.id):
				var teacher: String = "the Elder" if area.teaches.by == "elder" else area.teaches.by
				row.state = ("go and hear it from %s" % teacher) if area.id in village.liberated else "freeing %s teaches it" % (area.name as String).to_lower()
				row.hint = ("%s is waiting to teach it: look for the \"!\" at home." % teacher) if area.id in village.liberated else "Whoever's held in %s teaches it, once it's free." % (area.name as String).to_lower()
	return row


## The tabs of the page open: the smithy forges weapons, gear and support; the pack holds those and
## the dodge mutations.
func _tabs() -> Array[Array]:
	return THING_TABS.slice(0, 3) if _page == "forge" else THING_TABS


## A line with its first letter capitalized.
static func _sentence(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


## Who said something, as the story writes them: the Elder, or a villager by name.
func _speaker_name(who: String) -> String:
	return "the Elder" if who == "elder" else who


## The story so far, as the book at the longhouse keeps it: the opening, then each area's going in
## and freeing, as far as they've been told.
func _chapters() -> Array[Dictionary]:
	var chapters: Array[Dictionary] = []
	if village.intro_seen:
		chapters.append({"name": "Something is wrong", "lines": INTRO})
	for area: Dictionary in Areas.LIST:
		if ("intro:" + area.id) in village.told:
			chapters.append({"name": "%s: going in" % area.name, "lines": area.before})
		if ("outro:" + area.id) in village.told:
			chapters.append({"name": "%s: freed" % area.name, "lines": Areas.after_lines(area.id, Village.SIGN_UP in village.told)})
		if ("teach:" + area.id) in village.told:
			# Home again, and what its cat has taught, as far as he's gone and heard it.
			var lesson: Array = (area.get("home", []) as Array).duplicate()
			if Areas.teaches(area.id).any(func(mutation: String) -> bool: return (Village.LEARN + mutation) in village.told):
				lesson = area.teaches.lines + lesson
			if not lesson.is_empty():
				chapters.append({"name": "Home from %s" % (area.name as String).to_lower(), "lines": lesson})
	# What the old cats say, as far as he's been told.
	if not village.sayings.is_empty():
		var said: Array = []
		for saying in Lore.SAYINGS:
			if saying.title in village.sayings:
				said.append("%s. %s" % [saying.title, saying.text])
		chapters.append({"name": "What the old cats say", "lines": said})
	# What the giants' own papers said, as Granny Whiskers read them, and what she made of them.
	if not village.papers_read.is_empty():
		var said: Array = []
		for id in village.papers_read:
			said.append(Areas.named(id).paper.book)
		if village.can_write():
			said.append("Five words, in their own letters: %s" % Areas.SIGN)
		chapters.append({"name": "What their papers said", "lines": said})
	if Village.SIGN_LATER in village.told:
		chapters.append({"name": "The sign", "lines": Areas.SIGN_LATER})
	if Village.CHAIRMAN in village.told:
		chapters.append({"name": "The Chairman of the Free Float", "lines": Areas.CHAIRMAN_LINES})
	if chapters.is_empty():
		chapters.append({"name": "Nothing written yet", "lines": ["The pages are empty. Go and find out what's wrong."]})
	return chapters


## A shop page: up and down choose (on the board, left and right too), left and right change the
## smithy's tab, Enter takes what's chosen (forges it, buys it, packs it, wears it, goes there), and
## Escape goes back to the village.
func _read_shop() -> void:
	var rows := _shop_rows()
	if InputActions.back():
		_audio.interface("menu_back")
		if _page == "privacy":
			# Back to the settings it was opened from.
			_page = "settings"
			_overlay.shop_rows.clear()
			_overlay.shop_note = ""
			return
		_close_page()
		return
	var back := InputActions.menu("up")
	var on := InputActions.menu("down")
	if _page == "board":
		back = back or InputActions.menu("left")
		on = on or InputActions.menu("right")
	elif _page in ["forge", "pack"] and (InputActions.menu("left") or InputActions.menu("right")):
		_shop_tab = wrapi(_shop_tab + (1 if InputActions.menu("right") else -1), 0, _tabs().size())
		_shop_choice = 0
		_audio.interface("menu_move")
		rows = _shop_rows()
	if back:
		_shop_choice = wrapi(_shop_choice - 1, 0, rows.size())
		_audio.interface("menu_move")
	if on:
		_shop_choice = wrapi(_shop_choice + 1, 0, rows.size())
		_audio.interface("menu_move")
	if Input.is_action_just_pressed("menu_choose") and not _page in ["book", "privacy"]:
		var id: String = rows[_shop_choice].id
		var done := false
		if _page == "board":
			done = rows[_shop_choice].can
			if done:
				village.next_run = id
		elif _page == "forge":
			done = village.forge(id)
		elif _page == "market":
			done = village.trade(id)
		elif _page == "healer":
			done = village.brew_tonic()
		elif _page == "shrine":
			if id == "grove":
				done = rows[_shop_choice].can
				if done:
					village.next_run = "endless"
					_overlay.shop_note = "The way to a sick grove is open: out through the gate."
			elif id == "rank":
				done = village.rank_cub()
			elif id.begins_with("element:"):
				done = village.take_element(id.get_slice(":", 1))
		elif _page == "pack":
			# Too few of its kind packed: it stays, and the page says why.
			var why := village.cant_leave_home(id)
			var was_worn := village.starting_piece == id
			done = village.repack(id)
			if not done and village.has(id):
				_overlay.shop_note = "Not left home: " + why
			elif done and was_worn and not id in village.left_home:
				_overlay.shop_note = "Back in the pack: " + why
		else:
			done = village.buy_look(id) and village.wear_look(id)
		_audio.interface("menu_choose" if done else "menu_back")
		if done:
			_keep_village()
			village_map.cat.coat = village.coat
			_village_view.dress(village)
	if InputActions.menu("up") or InputActions.menu("down") or InputActions.menu("left") or InputActions.menu("right"):
		_overlay.shop_note = ""
	_overlay.shop_page = _page
	_overlay.shop_title = {"forge": "The smithy", "pack": "Your pack", "looks": "The weaver's hut", "board": "The map of the forest", "book": "The book of stories", "privacy": "Privacy and terms", "market": "The market", "healer": "The healer's hut", "shrine": "The Great Tiger's shrine"}[_page]
	_overlay.shop_tabs.clear()
	if _page in ["forge", "pack"]:
		for tab: Array in _tabs():
			_overlay.shop_tabs.append(tab[1])
	_overlay.shop_tab = _shop_tab
	_overlay.shop_rows = _shop_rows()
	_overlay.shop_choice = _shop_choice
	_overlay.next_run = village.next_run
	_overlay.village_record = village


func _step_village(delta: float) -> void:
	# With something new waiting somewhere, Jogiboy shows the way; never in the middle of a scene.
	village_map.leads_to = village.nearest_tiding(village_map, village_map.cat.body.position) if _place == "village" else Vector2.INF
	_behind = minf(_behind + delta, Arena.STEP * 5.0)
	while _behind >= Arena.STEP:
		_behind -= Arena.STEP
		village_map.step(Arena.STEP)
	# Jogiboy barking to call him on: heard, and said in a bubble over him for a moment.
	if village_map.jogi_barks != _barks_heard:
		_barks_heard = village_map.jogi_barks
		_audio.play_at("bark", village_map.jogi.body.position, -4.0, 1.25)
		_overlay.jogi_says(JogiboySays.bark(village_map.jogi_barks), Overlay.BARK_SHOWS)
	# And what he has to say about it, as Tompel comes and goes.
	if village_map.jogi_moments != _moments_heard:
		_moments_heard = village_map.jogi_moments
		var teller := village.nearest_teller(village_map, village_map.cat.body.position)
		if not teller.is_empty():
			_overlay.jogi_says(JogiboySays.line(village_map.jogi_moment, teller, village_map.jogi_moments), Overlay.JOGI_SAYS_FOR)
	_camera.position = _village_camera()


## The view follows him about the village, but never past its edges.
func _village_camera() -> Vector2:
	var screen := get_viewport().get_visible_rect().size
	var size := VillageMap.SIZE * World.PIXELS_PER_METER
	var at := World.to_screen(village_map.cat.body.position)
	return Vector2(clampf(at.x, screen.x / 2.0, size.x - screen.x / 2.0), clampf(at.y, screen.y / 2.0, size.y - screen.y / 2.0))


## Puts the outfit on him, with the weapon he chose to start with unless the outfit names its
## own.
func _dress() -> void:
	var outfit: Dictionary = OUTFITS[_outfit].duplicate()
	# Nothing in his mouth: his first level-up deals him a weapon from the pack, and experience
	# trickles in from the start so it comes before the horde does. A weapon to start with is only
	# for trying something out.
	if (outfit.weapons as Array).is_empty() and not _start_weapon.is_empty():
		outfit.weapons = [_start_weapon]
	cat.wear(outfit)
	cat.first_pool = _weapon_pool()
	arena.head_start = cat.weapons.is_empty()
	# The piece he starts in stays on: its stats were given once, when the run began.
	if _ran_from_village and not village.starting_piece.is_empty():
		var piece := village.starting_piece.trim_prefix("gear:")
		cat.gear[Upgrades.GEAR[piece].slot] = piece
		cat.gear_levels[piece] = 1


## A soft pool of light: the one smooth thing on screen.
func _soft_light(size: Vector2i) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.width = size.x
	texture.height = size.y
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1, 1, 1, 0))
	texture.gradient = gradient
	return texture


func _process(delta: float) -> void:
	_tell_discord(delta)
	if _online.guesting and _place == "run":
		_guest_frame(delta)
		return
	# How it's going, and on the pages for playing online, how it went: why a guest was turned away.
	_overlay.online_status = _online.status if _online.active() or _page in ["together", "waiting"] else ""
	if _page == "join":
		_overlay.online_status = "Type the room's code, or on a home network, the host's address"
	if _online.hosting and _place == "run" and arena != null:
		_online.host_frame(delta, arena, _served)
		_served.clear()
		_keep_the_away(delta)
	if not _page.is_empty():
		_read_page()
		if _page in TITLE_PAGES:
			_step_village(delta)
		_take_screenshot(delta)
		return
	if _place == "arriving":
		_arriving(delta)
		_take_screenshot(delta)
		return
	if _place == "village":
		_in_village(delta)
		_take_screenshot(delta)
		return
	if _place == "leaving":
		_leaving(delta)
		_take_screenshot(delta)
		return
	# Another window has the keyboard: a scene going in or a freeing waits for him, where it was,
	# not under the pause menu, whose ways out would leave a freeing unrecorded.
	if _held_away() and (_briefing or _entering or _freeing):
		_take_screenshot(delta)
		return
	if _briefing or _entering:
		_briefed(delta)
		_take_screenshot(delta)
		return
	if _freeing:
		_step_world(delta * (FALL_SLOW if _falling_for < FALL_SLOW_FOR else 1.0))
		_freeing_step(delta)
		_camera.position = _run_camera()
		if _falling_for < BOSS_FALLS and arena.boss != null:
			# Over to where it fell, and back to him as the story begins.
			var toward := clampf(_falling_for / 0.5, 0.0, 1.0) * clampf((BOSS_FALLS - _falling_for) / 0.6, 0.0, 1.0)
			_camera.position = _camera.position.lerp(_kept_in_view(World.to_screen(arena.boss.body.position)), toward * toward * (3.0 - 2.0 * toward))
		_take_screenshot(delta)
		return
	_read_controls()
	if _menu_after >= 0.0 and arena.time >= _menu_after:
		_menu_after = -1.0
		_open_page("pause")
		if _dev_report in REPORTS:
			_report_from = "pause"
			_page = _dev_report
			# Something to look back over: this run as it stands, kept for the page only.
			records.remember(Records.entry_of(arena, cat, "Endless"))
	_overlay.choosing = _choosing()
	# Said only when there's a gamepad to join with: one plugged in that no ally has taken.
	_overlay.joining = _can_join() and _spare_gamepad()
	if _choosing():
		_camera.position = _run_camera()
		_take_screenshot(delta)
		return
	if _down_after >= 0.0 and arena.time >= _down_after:
		_down_after = -1.0
		cat.health = 0.0
	if _boss_down_after >= 0.0 and arena.time >= _boss_down_after and arena.boss != null:
		_boss_down_after = -1.0
		_wear_the_boss(0.0)
	# Once he's down the world runs slow for a moment, before the summary.
	_step_world(delta * (DOWN_SLOW if _down_for >= 0.0 else 1.0))
	# On his spot on the ground, not his height: a hop or a throw moves him in the frame.
	_camera.position = _run_camera()
	_muzzle_light.position = World.to_screen(cat.body.position, Cat.GUN_HEIGHT) + cat.aim * 10.0
	_muzzle_light.energy = 1.6 * _entities.flash.get(cat, 0.0)
	_glow_on_level_up(delta)
	_light_the_fires()
	_sample_frame_rate(delta)
	if arena.liberated and cat.alive():
		_begin_freeing()
	elif arena.over():
		# Down: the last hit throws him, he lands on his back, and the fight goes on round him in
		# slow motion for a moment. Then the summary: never straight to it, out of nowhere.
		if _down_for < 0.0:
			_down_for = 0.0
			for each in arena.cats:
				if not each.body.airborne():
					each.body.push(Vector2.ZERO, DOWN_THROW)
		_down_for += delta
		if _down_for >= DOWN_PAUSE:
			_down_for = -1.0
			_end_run()
	_overlay.goal = arena.goal_progress()
	_take_screenshot(delta)


## The late start: the world as many minutes in as asked, and the crew as many levels up, each
## card played as Autoplay would, so a late fight can be looked at without playing to it.
func _start_late() -> void:
	if _dev_minute > 0.0:
		arena.time = _dev_minute * 60.0
	while arena.level < _dev_level:
		arena._gain_experience(Arena.experience_needed(arena.level) - arena.experience)
		for each in arena.cats:
			Autoplay.play_all(each)


## How smoothly the run went, for the run log: the frames a second, sampled once a second from
## the fifth on (the first are loading), the lowest and the average.
var _frame_rates := PackedFloat32Array()
var _since_frame_rate := 0.0


func _sample_frame_rate(delta: float) -> void:
	_since_frame_rate += delta
	if _since_frame_rate < 1.0:
		return
	_since_frame_rate -= 1.0
	if arena.time >= 5.0:
		_frame_rates.append(Engine.get_frames_per_second())


func _smoothness() -> Dictionary:
	if _frame_rates.is_empty():
		return {}
	var lowest := INF
	var total := 0.0
	for rate in _frame_rates:
		lowest = minf(lowest, rate)
		total += rate
	return {"lowest": lowest, "average": snappedf(total / _frame_rates.size(), 0.1)}


## In the siege, each roof alight throws its light about, flickering; put out, it's dark.
func _light_the_fires() -> void:
	for index in _fire_lights.size():
		var fire := _fire_lights[index]
		fire.energy = 0.0
		if index >= arena.roofs.size():
			continue
		var roof: Dictionary = arena.roofs[index]
		if not roof.lit or roof.out:
			continue
		var footprint := VillageMap.footprint_of(roof.building)
		fire.position = World.to_screen(footprint.get_center(), VillageView.FLOOR + VillageView.WALL + VillageView.ROOF)
		fire.energy = 1.5 + 0.25 * sin(_clock_seconds() * 11.0 + index * 2.0) + 0.15 * sin(_clock_seconds() * 23.0 + index)


func _clock_seconds() -> float:
	return Time.get_ticks_msec() / 1000.0


## Up a level: a glow from him, bright at once and fading.
func _glow_on_level_up(delta: float) -> void:
	if _glow_level >= 0 and arena.level > _glow_level:
		_level_glow = 1.0
	_glow_level = arena.level
	_level_glow = maxf(_level_glow - delta / LEVEL_GLOW_TIME, 0.0)
	_level_light.position = World.to_screen(cat.body.position, 0.4)
	_level_light.energy = 2.4 * _level_glow * _level_glow


## Steps the simulation to catch up with the time passed, and hands its hits to the blood and
## the sound. Never more than CATCH_UP steps for one frame: a machine too slow to keep up would
## only fall further behind, each frame slower than the last, so the world slows a little instead.
## How far off a step's time a frame can be, as a share of it, and still count as one step.
const STEP_SNAP := 0.3


func _step_world(delta: float) -> void:
	_behind = minf(_behind + delta, Arena.STEP * CATCH_UP)
	# A frame that took about a step's time is a step, exactly. Frames never take quite the same
	# time, and counted to the microsecond, one frame would step the world twice and the next not at
	# all: the same frame rate, and everything moving in fits and starts.
	if absf(_behind - Arena.STEP) < Arena.STEP * STEP_SNAP:
		_behind = Arena.STEP
	var started := Time.get_ticks_usec()
	var steps := 0
	while _behind >= Arena.STEP:
		_behind -= Arena.STEP
		arena.step()
		steps += 1
	var events: Array[Dictionary] = arena.events.duplicate()
	arena.events.clear()
	if _online.hosting:
		_served.append_array(events)
	_entities.take_events(events)
	_overlay.take_hits(events)
	if _village_view.arena != null:
		_village_view.take_events(events)
	_audio.take_events(events)
	_rumble.strength = settings.get_value("controls", "rumble")
	_rumble.feel(arena, events, _device_of)
	if steps > 0:
		_overlay.step_milliseconds = (Time.get_ticks_usec() - started) / 1000.0 / steps
	_overlay.fight_milliseconds = _entities.draw_milliseconds
	_overlay.ground_milliseconds = _ground.draw_milliseconds


## He's down: the run's numbers go into the records, and its summary opens.
func _end_run() -> void:
	_note("he's down in %s" % (_run_kind if not _run_kind.is_empty() else "a development run"))
	# The best run is Endless's: a liberation run is the story, not a score. A crew's has its own.
	_beaten.clear()
	if _run_kind in ["", "endless"]:
		_beaten = records.record(Records.of(arena), arena.together())
		if _keeping_settings:
			records.save()
	_bring_home()
	_remember_run(false)
	_overlay.summary = Records.of(arena)
	# Every run ends with something the old cats say.
	_overlay.summary.saying = village.hear_saying()
	_overlay.summary.rescued = arena.rescued.size()
	_overlay.summary.salvage = arena.salvage
	if arena.grove:
		_overlay.summary.offerings = Village.offerings_from(arena.time)
	_overlay.beaten = _beaten
	_overlay.summary.crew = arena.together()
	if _online.hosting:
		# What the run earned is everyone's: each guest takes it home to their own village.
		var numbers: Dictionary = _overlay.summary.duplicate()
		numbers.earnings = Village.earnings_of(arena)
		_online.run_over(numbers)
	_open_page("summary")


## The run just ended, kept in the history: where it was, how it went, what he took and what each
## thing did. Kept on file only in a real session.
func _remember_run(freed: bool) -> void:
	var where: String = _overlay.area_name if not _overlay.area_name.is_empty() else "Endless"
	records.remember(Records.entry_of(arena, cat, where, freed))
	if _keeping_settings:
		records.save()
		# A playtester's log, if they've turned it on: never from a development run.
		if settings.get_value("gameplay", "run_log"):
			RunLog.append(RunLog.entry_of(arena, cat, where, freed, _run_seed, _smoothness()))


## A run out from the village: into the area the map board says, or Endless. Endless is a fresh
## clearing every time; an area is the same place each time, wrecked while the company holds it
## and growing back once it's free, and the first time he goes in, its story is told first.
func _start_run(run_kind: String) -> void:
	_note("run out to %s" % run_kind)
	_begin(0, true)
	_from_the_village()
	_set_up_run(run_kind)
	_enter()
	if _online.hosting and run_kind == "endless":
		_online.run_begins(run_setup_for_guests())


## Into the run on foot, the way he came, not set down in the middle of it: the world holds still
## while he walks in, slowly enough with a story to tell for it to be told on the way, at his own
## pace without. Then he chooses what he starts with.
func _enter() -> void:
	_entering = true
	_entering_to = cat.body.position
	# From the way he came: out of the forest on the left, or for the siege, back in at the gate.
	var from: Vector2 = Areas.named(_run_kind).get("enters_from", Vector2.LEFT)
	cat.body.position = _entering_to + from * ENTRANCE
	cat.facing = -from
	_heel_the_cub()
	if _cutscene == null:
		_cutscene = Cutscene.new([], settings.get_value("gameplay", "story_waits"))
	_entering_pace = Cat.SPEED
	if not _cutscene.lines.is_empty():
		_entering_pace = clampf(ENTRANCE / _cutscene.length(), SLOWEST_WALK, Cat.SPEED)
	_overlay.cutscene = true
	_camera.position = _run_camera()


func _set_up_run(run_kind: String) -> void:
	_run_kind = run_kind
	_doing_since = int(Time.get_unix_time_from_system())
	_down_for = -1.0
	_frame_rates.clear()
	_since_frame_rate = 0.0
	_freeing = false
	_fight_in_the_village(false)
	if run_kind == "endless" or run_kind.is_empty():
		var fresh := _dev_seed if _dev_seed >= 0 else randi()
		_run_seed = fresh
		arena.random.seed = fresh
		_overlay.area_name = ""
		# Once there's peace with the forest, Endless is cleansing a grove still sick from the
		# company, laid out fresh from the run's seed.
		if run_kind == "endless" and village.truce():
			arena.begin_grove(fresh)
			arena.keepers_heard = Arena.heard_for(village.groves_cleansed)
			arena.chairman_due = not Village.CHAIRMAN_CAUGHT in village.told
			var grove := Areas.grove(fresh)
			if not _placed:
				cat.body.position = grove.start
			# The spirits' gift goes with him, at his collar, to the groves.
			if village.gifted():
				cat.charm = Companion.new(village.cub_element, village.cub_rank)
				_heel_the_cub()
			_ground.paint(grove.ground, fresh)
			_overlay.area_name = grove.name
			# The first time in each kind of grove, the book's line for it; the first time in any,
			# the Great Tiger's word on what cleansing it takes.
			_grove_told = "grove:" + (grove.id as String)
			if not _grove_told in village.told:
				var lines: Array = [Areas.GROVE_LINES.get(grove.id, "")]
				if not village.told.any(func(told: String) -> bool: return told.begins_with("grove:")):
					lines.append({"by": "great_tiger", "mood": "determined", "text": "Block the rats' ditches. Let the water come back, and the Keepers will remember who they are."})
				_cutscene = Cutscene.new(lines, settings.get_value("gameplay", "story_waits"))
				_briefing = true
				_music.place = "intro"
			return
		# Not a box: the jungle comes in round it, its own way each run.
		arena.shape(fresh)
		if not _placed:
			cat.body.position = arena.pull_inside(cat.body.position, 2.0)
		_ground.paint("clearing", fresh)
		return
	var area := Areas.named(run_kind)
	var goal_kept: bool = run_kind in village.goals_done and not run_kind in village.liberated
	# Each run there its own: where the caged are left, and the rest of its chances. A development
	# run keeps the same, so a screenshot shows the same thing twice.
	if _keeping_settings:
		arena.random.seed = randi()
	arena.begin_area(run_kind, goal_kept, village.papers)
	# He comes in where the area has him stand, unless he's been put somewhere to try something.
	if not _placed:
		cat.body.position = area.get("start", arena.size / 2.0)
	if area.get("in_the_village", false):
		_fight_in_the_village(true)
	else:
		_ground.paint(area.ground, _area_seed(run_kind), village.healed(run_kind), run_kind in village.liberated)
	_entities._freed_areas = village.liberated
	_overlay.area_name = area.name
	# The first time in, its story; back in with its goal done before, a word on what's left.
	var lines: Array = []
	if not ("intro:" + run_kind) in village.told:
		lines = (area.before as Array).duplicate()
	elif goal_kept:
		lines = (area.get("again", []) as Array).duplicate()
	if not lines.is_empty():
		_cutscene = Cutscene.new(lines, settings.get_value("gameplay", "story_waits"))
		_briefing = true
		_music.place = "intro"


## For screenshots: the boss fought down to this share of its health, struck as he'd strike it,
## from all round, with what he holds (or rounds, with nothing), so it's marked as a fight would mark it.
func _wear_the_boss(left: float) -> void:
	var boss: Object = arena.boss
	var most: float = boss.most_health if "most_health" in boss else Creature.KINDS[boss.kind].health
	var weapon_name: String = cat.weapons[0].name if not cat.weapons.is_empty() else "handgun"
	var by := "blade" if Weapon.named(weapon_name).kind == Weapon.Kind.MELEE else "round"
	# Marked as a fight's hits would mark it, a light hit each, then left as worn as asked.
	var hits := roundi(24.0 * (1.0 - left))
	for index in hits:
		arena.strike(boss, 0.001, Vector2.from_angle(TAU * index / maxi(hits, 1)), 0.0, 0.0, by, null, weapon_name)
	if left <= 0.0:
		arena.strike(boss, 1.0e7, Vector2.RIGHT, 0.0, 0.0, by, null, weapon_name)
	else:
		boss.health = most * left


## The siege is fought in the village itself: the village's own view draws the fight, among its
## houses, and the clearing's views are put away; or back again after.
func _fight_in_the_village(fighting: bool) -> void:
	_village_view.arena = arena if fighting else null
	if not fighting:
		return
	village_map = VillageMap.new([], village.restored)
	_village_view.village = village_map
	_village_view.village_record = village
	_village_view.dress(village)
	_village_layer.visible = true
	_arena_layer.visible = false
	# Night comes on while its story's told: never day one frame and dark the next.
	_shade.color = VILLAGE_SHADE
	_nightfall = create_tween()
	_nightfall.tween_property(_shade, "color", SIEGE_SHADE, NIGHTFALL)
	# Come home to it while another window has the keyboard: the night waits for him too.
	if _held_away():
		_nightfall.pause()
		_nightfall_held = true


## The cub at his heel, where it walks beside him: while he walks in, the world held still, it
## keeps up.
func _heel_the_cub() -> void:
	if cat == null or cat.charm == null:
		return
	cat.charm.body.position = cat.body.position + cat.charm.facing_offset(cat)
	cat.charm.facing = cat.facing


## Where the view looks during a run: at him, or the middle of the crew, but in the village, never
## past its edges.
func _run_camera() -> Vector2:
	if _watch_boss and arena.boss != null:
		return _kept_in_view(World.to_screen(arena.boss.body.position))
	var lowest := cat.body.position
	var highest := cat.body.position
	for each in arena.cats:
		lowest = lowest.min(each.body.position)
		highest = highest.max(each.body.position)
	return _kept_in_view(World.to_screen((lowest + highest) / 2.0))


## Where the camera can look, for a point it's asked to look at: on a run, within the jungle wall;
## in the village, within its edges.
func _kept_in_view(at: Vector2) -> Vector2:
	if _village_view.arena == null:
		return _within_the_wall(at)
	var screen := get_viewport().get_visible_rect().size
	var size := VillageMap.SIZE * World.PIXELS_PER_METER
	return Vector2(clampf(at.x, screen.x / 2.0, size.x - screen.x / 2.0), clampf(at.y, screen.y / 2.0, size.y - screen.y / 2.0))


## Out on a run, the camera stays over the place: never so far past its edge that it looks out past
## the jungle wall into nothing. It may show WALL_SHOWN of the wall; a place narrower than the
## screen, it's centered on, across.
const WALL_SHOWN := 56.0


func _within_the_wall(at: Vector2) -> Vector2:
	var screen := get_viewport().get_visible_rect().size
	var size := arena.size * World.PIXELS_PER_METER
	var kept := at
	for axis in 2:
		var low := screen[axis] / 2.0 - WALL_SHOWN
		var high := size[axis] - screen[axis] / 2.0 + WALL_SHOWN
		kept[axis] = size[axis] / 2.0 if low > high else clampf(at[axis], low, high)
	return kept


## Each area's ground is painted from its own seed, so it's the same place every time.
func _area_seed(run_kind: String) -> int:
	return absi(hash(run_kind)) % 100000


## Going in: the area's story told over it, the world held still, while he walks in if he's
## walking in. Enter hurries it; Escape skips it all, and he's there.
func _briefed(delta: float) -> void:
	var skip := Input.is_action_just_pressed("pause")
	_cutscene.step(delta, Input.is_action_just_pressed("menu_choose"), skip, Input.is_action_pressed("menu_choose"))
	_overlay.intro = _cutscene.written()
	_overlay.intro_whole = _cutscene.whole()
	_overlay.speaker = _cutscene.speaker()
	_overlay.mood = _cutscene.mood()
	_overlay.cutscene = true
	var arrived := true
	if _entering:
		if _cutscene.done():
			_entering_pace = Cat.SPEED
		var toward := _entering_to - cat.body.position
		arrived = skip or toward.length() <= _entering_pace * delta
		if arrived:
			cat.body.position = _entering_to
			cat.body.velocity = Vector2.ZERO
		else:
			cat.body.velocity = toward.normalized() * _entering_pace
			cat.body.position += cat.body.velocity * delta
		_heel_the_cub()
	_camera.position = _run_camera()
	if (_cutscene.done() and arrived) or skip:
		if _briefing and _run_kind in Areas.ids() and not ("intro:" + _run_kind) in village.told:
			village.told.append("intro:" + _run_kind)
			_keep_village()
		if _briefing and arena.grove and not _grove_told in village.told:
			village.told.append(_grove_told)
			_keep_village()
		_briefing = false
		_entering = false
		_cutscene = null
		_overlay.intro = ""
		_overlay.cutscene = false
		_music.place = "run"


## Whether the ending being told is the one where the cats write back.
var _written := false


## The boss is beaten: the horde scatters, the ground heals from where the boss fell, and the
## first time, the area's story going on is told to its own music. Then it's free.
func _begin_freeing() -> void:
	_freeing = true
	arena.spawning = false
	arena.fleeing = true
	var area := Areas.named(_run_kind)
	var first_time := not ("outro:" + _run_kind) in village.told
	# What freeing it teaches him is taught at home, by the cat who shows him how.
	# With the five words, the airstrip ends with the cats writing back.
	_written = first_time and village.can_write() and area.has("after_written")
	_freed_lines = Areas.after_lines(_run_kind, _written) if first_time else []
	# Its fall is watched first: the story waits for it.
	_cutscene = Cutscene.new([], settings.get_value("gameplay", "story_waits"))
	_falling_for = 0.0
	_free_for = FREED_PAUSE + BOSS_FALLS
	_music.place = "freed"


## The boss's fall watched, the area's story is told, and the fires go out: nothing grows back while
## he's there to watch.
func _tell_the_freeing() -> void:
	var area := Areas.named(_run_kind)
	if not _run_kind in village.liberated and not area.get("in_the_village", false):
		_ground.put_out()
	_cutscene = Cutscene.new(_freed_lines, settings.get_value("gameplay", "story_waits"))


func _freeing_step(delta: float) -> void:
	_free_for = maxf(_free_for - delta, 0.0)
	var was_falling := _falling_for < BOSS_FALLS
	_falling_for += delta
	if was_falling and _falling_for >= BOSS_FALLS:
		_tell_the_freeing()
	# He's still the player's to walk about the freed area, or to leave standing: never left
	# running on in whatever way he was going when it fell. Any ally stands still.
	for each in arena.cats:
		each.steering = Vector2.ZERO
	cat.steering = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _walk != Vector2.ZERO:
		cat.steering = _walk
	var skip := Input.is_action_just_pressed("pause")
	_cutscene.step(delta, Input.is_action_just_pressed("menu_choose"), skip, Input.is_action_pressed("menu_choose"))
	_overlay.intro = _cutscene.written()
	_overlay.intro_whole = _cutscene.whole()
	_overlay.speaker = _cutscene.speaker()
	_overlay.mood = _cutscene.mood()
	_overlay.cutscene = not _cutscene.lines.is_empty() and not _cutscene.done()
	# Skipped, it's over at once; left to run, it ends when its story's told and the pause is up.
	if skip or (_cutscene.done() and _free_for <= 0.0):
		_overlay.intro = ""
		_overlay.cutscene = false
		_end_liberation()


## Free: the village takes the area, and what freeing it brings the first time, and the summary
## says so.
func _end_liberation() -> void:
	_note("freed %s" % _run_kind)
	var first := village.liberate(_run_kind)
	if not ("outro:" + _run_kind) in village.told:
		village.told.append("outro:" + _run_kind)
	if _written and not Village.SIGN_UP in village.told:
		village.told.append(Village.SIGN_UP)
	_written = false
	_bring_home()
	_remember_run(true)
	_overlay.summary = Records.of(arena)
	# Every run ends with something the old cats say.
	_overlay.summary.saying = village.hear_saying()
	_overlay.summary.rescued = arena.rescued.size()
	_overlay.summary.salvage = arena.salvage
	_overlay.summary.freed = Areas.named(_run_kind).name
	_overlay.summary.first_time = first
	_overlay.summary.learned = []
	if first:
		for mutation in Areas.teaches(_run_kind):
			_overlay.summary.learned.append(Upgrades.MUTATIONS[mutation].name)
	_overlay.beaten.clear()
	_open_page("summary")


## A run out from the village carries what it gives: only what's packed can turn up on the cards
## (at first, what any village has lying about), he wears the piece he's chosen to start in, and his own
## coat.
func _from_the_village() -> void:
	_ran_from_village = true
	# Days go by on every run, and every freed place grows back a little more.
	village.time_passes()
	# Nobody caged out there has the name of a cat who's home already.
	arena.names_home.assign(village.cats.map(func(each: Dictionary) -> String: return each.get("name", "")))
	cat.coat = village.coat
	cat.locked.append_array(village.locked_for_run())
	# A tonic from the healer's hut, drunk on the way out.
	if village.tonic_ready:
		village.tonic_ready = false
		cat.rerolls += Village.TONIC_REROLLS
		_keep_village()
	if not village.starting_piece.is_empty():
		Upgrades.apply(cat, {"id": village.starting_piece, "rarity": Upgrades.Rarity.COMMON})


## What he's rescued and picked up goes home to the village, and the village is kept.
func _bring_home() -> void:
	village.bring_home(arena)
	# The goal done stays done, even if the boss still stands.
	if arena.goal_done and _run_kind in Areas.ids() and not _run_kind in village.liberated and not _run_kind in village.goals_done:
		village.goals_done.append(_run_kind)
	_just_restored.append_array(village.catch_up())
	if _keeping_settings:
		village.save()


## Home from a run: he walks back into the village on the path from the clearing.
func _go_home() -> void:
	_note("home to the village")
	_spirits_withdrew = _run_kind == "siege" and not arena.liberated
	_cleansed = arena.grove
	_enter_village(Vector2(0.5, VillageMap.RETURN_WEST.y) if _went_west else Vector2(VillageMap.SIZE.x - 0.5, VillageMap.RETURN_SPOT.y))
	_arrive(false)


func _take_screenshot(delta: float) -> void:
	if _screenshot_path.is_empty():
		return
	_screenshot_after -= delta
	if _screenshot_after <= 0.0:
		if _frames_saved == 0:
			print("sounds played: ", _audio.played)
			print("%d frames a second, %.2f ms a step, %.2f ms drawing the fight, %.2f the ground, %.2f the interface, %.2f ms a frame's processing, %d in the horde, %d fallen" % [
				Engine.get_frames_per_second(), _overlay.step_milliseconds, _entities.draw_milliseconds, _ground.draw_milliseconds, _overlay.interface_milliseconds,
				Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, arena.creatures.size(), arena.fallen.size()])
		_frames_saved += 1
		var path := _screenshot_path if _frames == 1 else _screenshot_path.replace(".png", "_%d.png" % _frames_saved)
		get_viewport().get_texture().get_image().save_png(path)
		_screenshot_after = 0.05
		if _frames_saved >= _frames:
			get_tree().quit()


## A line in the log for each move the game makes between places and pages, so a report of
## something going wrong can be traced: what was chosen, and where he went.
func _note(line: String) -> void:
	print("[flow] %s" % line)


func _open_page(page: String) -> void:
	_note("page %s, in %s" % [page, _place])
	_page = page
	_menu_choice = 0
	if not _online.active() or page == "summary":
		get_tree().paused = not page in TITLE_PAGES
	_overlay.place = "village" if _place != "run" else "run"


func _close_page() -> void:
	_page = ""
	_overlay.shop_note = ""
	_overlay.shop_rows.clear()
	_overlay.page = ""
	_overlay.menu.clear()
	_overlay.setting_rows.clear()
	get_tree().paused = false


func _read_page() -> void:
	if _page == "news":
		# Read, and put away.
		if Input.is_action_just_pressed("menu_choose") or InputActions.back():
			_audio.interface("menu_choose")
			_overlay.news.clear()
			_close_page()
			if _place == "village" and _besiege_after_news:
				_besiege_after_news = false
				_besiege()
			return
		_overlay.page = "news"
		return
	if _page in ["forge", "pack", "looks", "board", "book", "market", "healer", "shrine", "privacy"]:
		_read_shop()
		_overlay.page = _page
		return
	if _page == "settings":
		_read_settings()
	elif _page == "controls":
		_read_keys_page()
	elif _page in REPORTS:
		_read_report()
	else:
		_read_choices()
	# A choice can close its page (Play, Carry on): then there's no page left to show.
	if _page.is_empty():
		return
	_overlay.report = _page if _page in REPORTS else ""
	_overlay.history = records.history
	_overlay.history_choice = _history_choice
	_overlay.page = _shown_page()
	_overlay.menu = _menu_lines()
	_overlay.menu_choice = _menu_choice
	_overlay.setting_rows.clear()
	if _page in ["settings", "controls"]:
		_overlay.setting_rows = _setting_lines()
	_overlay.setting_choice = _setting_choice
	_overlay.control_rows.clear()
	if _page == "controls":
		_overlay.control_rows = _control_lines()
	_overlay.control_choice = _control_choice
	_overlay.control_column = _control_column
	_overlay.control_note = _control_note
	_overlay.listening = _listening
	var letters: Array[Array] = []
	if _page == "join":
		letters = LETTER_GRID.duplicate()
	_overlay.letter_grid = letters
	_overlay.letter_choice = _letter_choice if InputActions.last_used == "gamepad" else Vector2i(-1, -1)


## A page of choices: up and down choose, Enter or Space takes it, Escape closes the pause menu.
func _read_choices() -> void:
	var choices: Array = _choices(_page)
	if InputActions.back() and _page in ["pause", "village_pause", "guest_pause"]:
		_close_page()
		return
	if InputActions.back() and _page in ["together", "join"]:
		_audio.interface("menu_back")
		_open_page("title")
		return
	# On a gamepad, the code's typed from the grid of letters; on the keyboard, it's just typed.
	if _page == "join" and InputActions.last_used == "gamepad":
		_read_letter_grid()
		return
	if InputActions.menu("up"):
		_menu_choice = wrapi(_menu_choice - 1, 0, choices.size())
		_audio.interface("menu_move")
	if InputActions.menu("down"):
		_menu_choice = wrapi(_menu_choice + 1, 0, choices.size())
		_audio.interface("menu_move")
	if not Input.is_action_just_pressed("menu_choose"):
		return
	_audio.interface("menu_choose")
	_note("chose %s on %s" % [choices[_menu_choice], _page])
	match choices[_menu_choice]:
		"carry_on":
			_close_page()
		"settings":
			_settings_from = _page
			_page = "settings"
			_setting_choice = 0
		"damage", "history":
			_report_from = _page
			_page = choices[_menu_choice]
			_history_choice = 0
		"play":
			_close_page()
			_arrive(true)
		"start_again", "go_again":
			_close_page()
			_start_weapon = ""
			_outfit = 0
			if _ran_from_village:
				_start_run(_run_kind)
			else:
				_begin(0, true)
				_set_up_run(_run_kind)
		"home":
			_close_page()
			_go_home()
		"village":
			# Giving up the run: he goes home with what he's carrying, and so do his guests.
			_close_page()
			if _online.hosting:
				_online.run_over({"earnings": Village.earnings_of(arena)})
			_bring_home()
			_go_home()
		"title":
			_close_page()
			_show_title()
		"leave":
			get_tree().quit()
		"together":
			_open_page("together")
		"update":
			OS.shell_open(_newer_page)
		"back":
			_open_page("title")
		"host":
			if _online.host():
				_close_page()
				_arrive(true)
		"join":
			_open_page("join")
		"connect":
			if not _address.is_empty() and _online.join(_address):
				_open_page("waiting")
		"part":
			_online.part()
			_close_page()
			_show_title()
		"stay":
			_close_page()
			_show_title()
			_open_page("waiting")


## The page a menu's drawn from: the settings, the damage table and the run history open over
## another page, which shows behind them.
func _shown_page() -> String:
	# The privacy page is opened from the settings, over the same page they were.
	if _page in ["settings", "privacy", "controls"]:
		return _settings_from
	if _page in REPORTS:
		return _report_from
	return _page


## The damage table or the run history: Escape or Enter goes back; in the history, up and down
## choose a run to look at.
func _read_report() -> void:
	if InputActions.back() or Input.is_action_just_pressed("menu_choose"):
		_page = _report_from
		_audio.interface("menu_back")
		return
	if _page == "history" and not records.history.is_empty():
		if InputActions.menu("up"):
			_history_choice = wrapi(_history_choice - 1, 0, records.history.size())
			_audio.interface("menu_move")
		if InputActions.menu("down"):
			_history_choice = wrapi(_history_choice + 1, 0, records.history.size())
			_audio.interface("menu_move")


## The settings page: up and down choose a row, left and right change it, Escape goes back.
func _read_settings() -> void:
	if InputActions.back():
		_page = _settings_from
		_reset_state = ""
		_audio.interface("menu_back")
		return
	if InputActions.menu("up"):
		_setting_choice = wrapi(_setting_choice - 1, 0, SETTING_ROWS.size())
		_audio.interface("menu_move")
	if InputActions.menu("down"):
		_setting_choice = wrapi(_setting_choice + 1, 0, SETTING_ROWS.size())
		_audio.interface("menu_move")
	if InputActions.menu("up") or InputActions.menu("down") or InputActions.back():
		_reset_state = ""
	var row: Array = SETTING_ROWS[_setting_choice]
	var direction := 0
	if InputActions.menu("left"):
		direction = -1
	elif InputActions.menu("right") or Input.is_action_just_pressed("menu_choose"):
		direction = 1
	if direction == 0:
		return
	if row[1] == "back":
		if Input.is_action_just_pressed("menu_choose"):
			_page = _settings_from
		return
	if row[1] == "reset":
		if Input.is_action_just_pressed("menu_choose"):
			_reset_progress()
		return
	if row[1] == "show_log":
		if Input.is_action_just_pressed("menu_choose"):
			_show_run_log()
		return
	if row[1] == "rebind":
		if Input.is_action_just_pressed("menu_choose"):
			_audio.interface("menu_choose")
			_page = "controls"
			_control_choice = 0
			_control_column = 0 if InputActions.last_used == "keyboard" else 1
			_control_note = ""
		return
	if row[1] == "privacy":
		if Input.is_action_just_pressed("menu_choose"):
			_audio.interface("menu_choose")
			_page = "privacy"
			_shop_choice = 0
			_overlay.setting_rows.clear()
		return
	settings.step(row[0], row[1], direction)
	_settings_changed()
	_audio.interface("menu_choose" if direction > 0 else "menu_back")


## Reset all progress: the first press asks, the second does it. The village and the best run go
## back to nothing; the settings stay as they are. Choosing any other row first takes the
## question back.
## The folder the run log is in, opened for the player to find the file and send it. Never from a
## headless run: there's nobody to see it, and a check of the menus shouldn't open windows.
func _show_run_log() -> void:
	_audio.interface("menu_choose")
	if DisplayServer.get_name() != "headless":
		OS.shell_open(ProjectSettings.globalize_path(RunLog.PATH.get_base_dir()))


func _reset_progress() -> void:
	if _reset_state != "asking":
		_reset_state = "asking"
		_audio.interface("menu_choose")
		return
	village.clear()
	records.clear()
	if _keeping_settings:
		village.save()
		records.save()
	_reset_state = "done"
	_audio.interface("banish")


## Discord is told what he's playing in a real session with the setting on; never in a
## development run (its flags are someone trying things, not playing) or with nobody at the screen.
func _set_up_presence() -> void:
	var wanted: bool = _keeping_settings and DisplayServer.get_name() != "headless" and settings.get_value("online", "discord")
	if wanted and _presence == null:
		_presence = DiscordPresence.new()
		_presence.start()
	elif not wanted and _presence != null:
		_presence.stop()
		_presence = null


## Once a second, what he's doing, for Discord: it sends only what's changed, and no more often
## than Discord takes it.
func _tell_discord(delta: float) -> void:
	if _presence == null:
		return
	_presence_for += delta
	if _presence_for < 1.0:
		return
	_presence_for = 0.0
	_presence.show(_presence_activity(), Time.get_ticks_msec() / 1000.0)


func _presence_activity() -> Dictionary:
	if _place == "run" and arena != null:
		var level := "Level %d" % arena.level
		var crew := arena.cats.size()
		if _run_kind in Areas.ids():
			var area := Areas.named(_run_kind)
			if area.get("in_the_village", false):
				return DiscordPresence.activity("Defending the village", level, _doing_since, "liberation", "Liberation", crew)
			var name: String = area.name
			return DiscordPresence.activity("Freeing " + name.left(1).to_lower() + name.substr(1), level, _doing_since, "liberation", "Liberation", crew)
		return DiscordPresence.activity("Endless", level, _doing_since, "endless", "Endless", crew)
	if _page in TITLE_PAGES:
		return DiscordPresence.activity("On the title", "", _doing_since, "village", "The village")
	var home := village.cats.size()
	return DiscordPresence.activity("In the village", ("%d cats home" % home) if home > 1 else "", _doing_since, "village", "The village")


func _exit_tree() -> void:
	if _presence != null:
		_presence.stop()
		_presence = null


## Puts changed settings into effect, in the run too, and keeps them.
func _settings_changed() -> void:
	settings.apply()
	_sound_on_or_off()
	_set_up_presence()
	if cat != null:
		cat.aim_mode = settings.get_value("gameplay", "aim")
	_entities.blood = settings.get_value("gameplay", "blood")
	_overlay.health_shown = settings.get_value("graphics", "health")
	_overlay.damage_numbers = settings.get_value("gameplay", "damage_numbers")
	if arena != null:
		arena.most_fallen = settings.get_value("graphics", "fallen")
	if _keeping_settings:
		settings.save()


func _menu_lines() -> Array[String]:
	var lines: Array[String] = []
	var page := _shown_page()
	for item: String in _choices(page):
		lines.append({
			"play": "Play", "carry_on": "Carry on", "settings": "Settings", "start_again": "Start again",
			"damage": "Damage dealt", "history": "Run history",
			"go_again": "Straight back out", "title": "Back to the title", "leave": "Leave the game",
			"home": "Home to the village", "village": "Back to the village",
			"together": "Play together online", "host": "Host: allies join you", "join": "Join a host",
			"back": "Back", "connect": ("Join " + _address) if not _address.is_empty() else "Type the code", "part": "Leave the crew",
			"stay": "Wait for the next run", "update": "Get version %s" % _newer,
		}[item])
	return lines


## Each settings row as the page shows it: {section, name, value, volume}. A volume shows as a
## bar; the rest as words.
func _setting_lines() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for row: Array in SETTING_ROWS:
		var line := {"section": row[0], "name": row[2], "value": "", "volume": -1, "action": false}
		if row[1] == "reset":
			line.action = true
			line.value = {"": "", "asking": "Press again: it can't be undone", "done": "Done"}[_reset_state]
		elif row[1] == "show_log":
			line.action = true
			line.value = "" if FileAccess.file_exists(RunLog.PATH) else "Nothing in it yet"
		elif row[1] == "privacy":
			line.action = true
			line.value = "What's kept, what's sent"
		elif row[1] == "rebind":
			line.action = true
			line.value = "Change them"
		elif row[1] != "back":
			var value: Variant = settings.get_value(row[0], row[1])
			match row[1]:
				"window_scale": line.value = "%d by %d" % [640 * int(value), 360 * int(value)]
				"fallen": line.value = {0: "None: they crumble away", 100: "A few: 100", 300: "Some: 300", 600: "All of them: 600"}[value]
				"health": line.value = {"both": "Bar and number", "bar": "Bar only", "number": "Number only"}[value]
				"aim": line.value = {"nearest": "Nearest", "toughest": "Toughest first", "crowd": "Thickest crowd"}[value]
				"blood": line.value = "On" if value else "Off: dust and fur instead"
				"story_waits": line.value = "Wait for Enter" if value else "Move on by themselves"
				"mute_away": line.value = "Muted" if value else "Sound plays on"
				"pause_away": line.value = "Pauses" if value else "Plays on"
				"run_log": line.value = "On: kept on this computer" if value else "Off"
				"discord": line.value = "On: friends see what you play" if value else "Off"
				"prompts": line.value = {"auto": "From the gamepad", "xbox": "Xbox", "playstation": "PlayStation", "nintendo": "Nintendo"}[value]
				"dead_zone": line.value = "%d%% of the way" % value
				"read_cards", "banish": line.value = {"hold": "Hold it down", "toggle": "Press on, press off"}[value]
				_:
					if value is bool:
						line.value = "On" if value else "Off"
					else:
						line.volume = int(value)
		rows.append(line)
	return rows


func _read_controls() -> void:
	for ally in _allies.duplicate():
		_read_ally(ally)
	if _choosing():
		# Waiting on the guests online to come in: the world holds still.
		return
	cat.steering = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _walk != Vector2.ZERO:
		cat.steering = _walk
	if Input.is_action_just_pressed("dodge"):
		cat.dodge()
	if _dodge_every > 0.0:
		_since_dodge += get_process_delta_time()
		if _since_dodge >= _dodge_every and cat.dodge():
			_since_dodge = 0.0
	if Input.is_action_just_pressed("change_gear"):
		_outfit = (_outfit + 1) % OUTFITS.size()
		_dress()
	# Cards: 1, 2 and 3 play a choice from the oldest offer; with X held, they banish it instead.
	for index in 3:
		if Input.is_action_just_pressed("pick_%d" % (index + 1)):
			if _held("banish", 0):
				_let_go("banish", 0)
				if cat.banish(index, arena.random):
					_audio.interface("banish")
			elif cat.play(index):
				_audio.interface("card")
	if Input.is_action_just_pressed("reroll"):
		if cat.reroll(arena.random):
			_audio.interface("reroll")
	_overlay.reading = _held("read_cards", 0) or _always_reading
	_overlay.banishing = _held("banish", 0)
	# Shortcuts for settings: they change the saved settings, as the menu would.
	if Input.is_action_just_pressed("change_aim"):
		settings.step("gameplay", "aim", 1)
		_settings_changed()
	if Input.is_action_just_pressed("toggle_blood"):
		settings.step("gameplay", "blood", 1)
		_settings_changed()
	if Input.is_action_just_pressed("toggle_overlay"):
		_overlay.show_numbers = not _overlay.show_numbers
	if Input.is_action_just_pressed("show_kit"):
		_overlay.show_kit = not _overlay.show_kit
	if Input.is_action_just_pressed("toggle_fullscreen"):
		settings.step("graphics", "full_screen", 1)
		_settings_changed()
	if Input.is_action_just_pressed("pause") or _allies.any(func(ally: Dictionary) -> bool: return _has_buttons(ally) and Input.is_action_just_pressed(InputActions.of("pause", ally.cat.player))):
		_open_page("pause")
	elif _held_away():
		_pause_for_away = false
		_open_page("pause")


## Whether another window has the keyboard, and whether the run is still to stop for it: a fight
## under the pause menu, a scene where it is until he's back. Online, the others play on, so
## nothing stops; nor does a screenshot, which nobody is playing.
var _away := false
var _pause_for_away := false
## Whether the run is to stop for another window now: never online, even one begun while it was
## away (a gamepad still plays to a window in the background), since the others play on.
func _held_away() -> bool:
	return _pause_for_away and not (_online != null and _online.active())


## Whether the siege's nightfall was stopped with its scene, to go on when he's back.
var _nightfall_held := false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_away = true
		_pause_for_away = settings.get_value("gameplay", "pause_away") and not (_online != null and _online.active()) and _screenshot_path.is_empty()
		# The siege's night falls on its own clock: held with the scene, it's held too.
		if _pause_for_away and (_briefing or _entering) and _nightfall != null and _nightfall.is_running():
			_nightfall.pause()
			_nightfall_held = true
		_sound_on_or_off()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_away = false
		_pause_for_away = false
		if _nightfall_held:
			_nightfall_held = false
			if _nightfall != null and _nightfall.is_valid():
				_nightfall.play()
		_sound_on_or_off()


## Whether this is a development run, kept silent unless it asked for sound.
var _silent := false


## The sound on, or off: in a silent development run, or while another window has the keyboard
## and the settings say so.
func _sound_on_or_off() -> void:
	AudioServer.set_bus_mute(0, _silent or _away and settings.get_value("audio", "mute_away"))


## Whether a player has reading or banishing on: held down, or, set to be pressed once and again,
## turned on.
func _held(action: String, player: int) -> bool:
	var name := InputActions.of(action, player)
	if settings.get_value("controls", action) != "toggle":
		return Input.is_action_pressed(name)
	var frame := Engine.get_process_frames()
	if Input.is_action_just_pressed(name) and _flipped_on.get(name, -1) != frame:
		_toggled[name] = not _toggled.get(name, false)
		_flipped_on[name] = frame
	return _toggled.get(name, false)


## Turned on to banish one card, it's off again once that card's gone.
func _let_go(action: String, player: int) -> void:
	_toggled.erase(InputActions.of(action, player))


## The gamepad a player is holding, to shake: player 0's, the last one he used, if he's on one;
## an ally's, the one they joined on.
func _device_of(player: int) -> int:
	# A guest's own cat keeps the number the host gave it: only that cat is theirs to feel, and
	# the host's player 0 is someone else.
	if player == (cat.player if cat != null else 0):
		return InputActions.last_pad if InputActions.last_used == "gamepad" else -1
	if _online.guesting:
		return -1
	for device: int in InputActions.claimed:
		if InputActions.claimed[device] == player:
			return device
	return -1


## The keys and buttons page: up and down choose an action, left and right the keyboard or the
## gamepad, Enter waits for the key or button to bind it to; at the foot, putting them all back as
## they came, and going back to the settings.
func _read_keys_page() -> void:
	if not _listening.is_empty() or Engine.get_process_frames() == _bound_on_frame:
		return
	var count := InputActions.REBINDABLE.size() + 2
	if InputActions.back():
		_page = "settings"
		_control_note = ""
		_audio.interface("menu_back")
		return
	if InputActions.menu("up") or InputActions.menu("down"):
		_control_choice = wrapi(_control_choice + (-1 if InputActions.menu("up") else 1), 0, count)
		_control_note = ""
		_audio.interface("menu_move")
	if InputActions.menu("left") or InputActions.menu("right"):
		_control_column = 1 - _control_column
		_control_note = ""
		_audio.interface("menu_move")
	if not Input.is_action_just_pressed("menu_choose"):
		return
	_audio.interface("menu_choose")
	if _control_choice == count - 2:
		InputActions.reset()
		InputActions.register()
		_keep_bindings()
		_control_note = "All back as they came"
		return
	if _control_choice == count - 1:
		_page = "settings"
		return
	var action: String = InputActions.REBINDABLE[_control_choice][0]
	if _control_column == 1 and action in InputActions.WALKING:
		_control_note = "On a gamepad, walking is the left stick's"
		return
	_listening = action


## Waiting on a key or a button for the action chosen: Escape or Start leaves it as it was. A key
## or a button already bound to something else swaps with it; the menus' own can't be taken.
func _listen(event: InputEvent) -> void:
	var result := ""
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			_listening = ""
			_control_note = "Left as it was"
		elif _control_column == 0:
			result = InputActions.bind_key(_listening, event.physical_keycode)
		else:
			return
	elif event is InputEventJoypadButton and event.pressed and not InputActions.claimed.has(event.device):
		if event.button_index == JOY_BUTTON_START:
			_listening = ""
			_control_note = "Left as it was"
		elif _control_column == 1:
			result = InputActions.bind_button(_listening, event.button_index)
		else:
			return
	else:
		return
	_bound_on_frame = Engine.get_process_frames()
	get_viewport().set_input_as_handled()
	if _listening.is_empty():
		_audio.interface("menu_back")
		return
	if result == "fixed":
		_control_note = "That one's the menus' own: try another"
		return
	_control_note = "" if result.is_empty() else "Swapped with %s" % _action_name(result).to_lower()
	_listening = ""
	_keep_bindings()
	_audio.interface("menu_choose")


## An action as the keys and buttons page names it.
func _action_name(action: String) -> String:
	for entry: Array in InputActions.REBINDABLE:
		if entry[0] == action:
			return entry[1]
	return action


## The bindings kept with the settings, as they stand now.
func _keep_bindings() -> void:
	settings.take_bindings()
	if _keeping_settings:
		settings.save()


## Each row of the keys and buttons page: {name, key, button}, the key's name and the button as a
## prompt draws it; then putting them all back, and going back.
func _control_lines() -> Array[Dictionary]:
	var family := InputActions.pad_family()
	var rows: Array[Dictionary] = []
	for entry: Array in InputActions.REBINDABLE:
		var action: String = entry[0]
		var button := InputActions.prompt("move", family) if action in InputActions.WALKING else InputActions.prompt(action, family)
		rows.append({"name": entry[1], "key": InputActions.key_name(InputActions.keys[action]), "button": button, "family": family})
	rows.append({"name": "Put them all back", "key": "", "button": "", "family": family})
	rows.append({"name": "Back", "key": "", "button": "", "family": family})
	return rows


## The join page on a gamepad: the D-pad chooses a letter, A types it; Back takes the last one
## back, and Join joins.
func _read_letter_grid() -> void:
	var moved := Vector2i.ZERO
	if InputActions.menu("up"):
		moved.y = -1
	elif InputActions.menu("down"):
		moved.y = 1
	elif InputActions.menu("left"):
		moved.x = -1
	elif InputActions.menu("right"):
		moved.x = 1
	if moved != Vector2i.ZERO:
		_letter_choice.y = wrapi(_letter_choice.y + moved.y, 0, LETTER_GRID.size())
		var row: Array = LETTER_GRID[_letter_choice.y]
		_letter_choice.x = wrapi(_letter_choice.x + moved.x, 0, row.size()) if moved.x != 0 else mini(_letter_choice.x, row.size() - 1)
		_audio.interface("menu_move")
	if not Input.is_action_just_pressed("menu_choose"):
		return
	var letter: String = LETTER_GRID[_letter_choice.y][_letter_choice.x]
	_audio.interface("menu_choose")
	match letter:
		"Back":
			_address = _address.left(-1)
		"Join":
			if not _address.is_empty() and _online.join(_address):
				_open_page("waiting")
		_:
			if _address.length() < 39:
				_address += letter


## Whether the run is still waiting on someone to choose what they start with.
## Once the run is under way, it never waits again: anyone joining it chooses as it goes on.
func _choosing() -> bool:
	if _under_way():
		return false
	return _online.waiting_on_guests() or (_dev_host and not _allies.any(func(ally: Dictionary) -> bool: return ally.has("peer")))


## Whether the run has started: the world has stepped.
func _under_way() -> bool:
	return arena != null and arena.time > 0.0


## Allies join Endless only, on one screen: Liberation is one village's story, so it's his alone.
## They can join as its start is chosen, or drop in once it's under way.
## Whether a gamepad is plugged in that no ally has taken: someone who could drop in with it.
func _spare_gamepad() -> bool:
	var taken := _allies.map(func(ally: Dictionary) -> int: return ally.get("device", -1))
	return Input.get_connected_joypads().any(func(device: int) -> bool: return not device in taken)


func _can_join() -> bool:
	return _place == "run" and _run_kind == "endless" and _page.is_empty() and not _entering and not _briefing \
		and _allies.size() < MOST_PLAYERS - 1 and not _online.guesting and not arena.over()


func _input(event: InputEvent) -> void:
	InputActions.note(event)
	if _page == "controls" and not _listening.is_empty():
		_listen(event)
		return
	if event is InputEventMouseMotion:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_pointer_away.start()
		return
	# The room's code typed in, in capitals, or a host's address with its dots; Backspace takes one
	# back.
	if _page == "join" and event is InputEventKey and event.pressed:
		var typed := (char(event.unicode) if event.unicode > 0 else "").to_upper()
		if event.keycode == KEY_BACKSPACE:
			_address = _address.left(-1)
		elif typed.length() == 1 and (typed in Rooms.LETTERS or typed in "0123456789.") and _address.length() < 39:
			_address += typed
	var device := -1
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if InputActions.claimed.has(event.device):
			return
		if event is InputEventJoypadMotion and absf(event.axis_value) < 0.5:
			return
		device = event.device
	elif not (event is InputEventKey or event is InputEventMouseButton):
		return
	# A gamepad that isn't his joins with A; his own (the one he last used) never does.
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_A \
			and device != _last_device and _can_join():
		_join(device)
		get_viewport().set_input_as_handled()
		return
	if event.is_pressed() or event is InputEventJoypadMotion:
		_last_device = device


## A player joins as an ally: a cat of their own beside him, in the first coat nobody's wearing,
## steered by their own gamepad.
func _join(device: int) -> void:
	var player := _allies.size() + 1
	if device >= 0:
		InputActions.claim(device, player)
	# Before the run they stand in it as they choose; dropping in, they come in once they've chosen.
	var ally_cat := Cat.new() if _under_way() else arena.add_cat(cat.body.position + Vector2(-0.7 * player, 0.5 * (player % 2)))
	ally_cat.player = player
	ally_cat.aim_mode = cat.aim_mode
	ally_cat.facing = cat.facing
	var worn: Array[String] = []
	for ally in _allies:
		worn.append(ally.coat)
	var coat := ALLY_COATS[0]
	for each in ALLY_COATS:
		if not each in worn:
			coat = each
			break
	ally_cat.coat = coat
	_allies.append({"device": device, "cat": ally_cat, "ready": false, "coat": coat, "reading": false})
	arena.leash = LEASH
	_audio.interface("menu_choose")


## An ally leaves before the run starts: their cat goes, and those after them move up a place.
func _leave(ally: Dictionary) -> void:
	arena.cats.erase(ally.cat)
	_allies.erase(ally)
	InputActions.release_all()
	for index in _allies.size():
		var staying: Dictionary = _allies[index]
		staying.cat.player = index + 1
		if staying.device >= 0:
			InputActions.claim(staying.device, index + 1)
	if _allies.is_empty():
		arena.leash = Vector2.ZERO
	_audio.interface("menu_back")


## Everyone back to one player: a new run starts with him alone, and allies join it afresh.
func _part_the_crew() -> void:
	_allies.clear()
	if not InputActions.claimed.is_empty():
		InputActions.release_all()


func _dress_ally(ally: Dictionary) -> void:
	var ally_cat: Cat = ally.cat
	# Empty-pawed, like him: their first level-up deals them a weapon from the same pack.
	ally_cat.wear({"weapons": []})
	ally_cat.first_pool = _weapon_pool()
	ally_cat.coat = ally.coat
	# Allied cats, given the spirits' gift too: a charm each, and a cub at each one's heel, ranked
	# and woken as the shrine has the village's.
	if arena.grove and village.gifted() and ally_cat.charm == null:
		ally_cat.charm = Companion.new(village.cub_element, village.cub_rank)
		ally_cat.charm.body.position = ally_cat.body.position + ally_cat.charm.facing_offset(ally_cat)
		ally_cat.charm.facing = ally_cat.facing


## An ally's own controls: before the run, choosing their weapon and coat, or leaving; in it, the
## same as his, on their own gamepad.
func _read_ally(ally: Dictionary) -> void:
	var ally_cat: Cat = ally.cat
	var player := ally_cat.player
	if ally.has("peer"):
		_read_guest(ally)
		return
	# Standing in for a screenshot, with nobody steering.
	if not _has_buttons(ally):
		return
	var pressed := func(action: String) -> bool: return Input.is_action_just_pressed(InputActions.of(action, player))
	if not ally.ready:
		if pressed.call("banish"):
			_leave(ally)
			return
		for way in [-1, 1]:
			if pressed.call("move_left" if way < 0 else "move_right"):
				var worn: Array[String] = []
				for other in _allies:
					if other != ally:
						worn.append(other.coat)
				var at := ALLY_COATS.find(ally.coat)
				for step in ALLY_COATS.size():
					at = wrapi(at + way, 0, ALLY_COATS.size())
					if not ALLY_COATS[at] in worn:
						break
				ally.coat = ALLY_COATS[at]
				ally_cat.coat = ally.coat
				_audio.interface("menu_move")
		# Their coat chosen, A and they're in: their weapon comes with their first level-up hand.
		if pressed.call("dodge"):
			ally.ready = true
			_dress_ally(ally)
			_audio.interface("menu_choose")
			if _under_way():
				arena.drop_in(ally_cat)
		return
	ally_cat.steering = Input.get_vector(InputActions.of("move_left", player), InputActions.of("move_right", player), InputActions.of("move_up", player), InputActions.of("move_down", player))
	if pressed.call("dodge"):
		ally_cat.dodge()
	# Asked every frame, so banishing turned on is kept until a card's chosen.
	var banishing := _held("banish", player)
	for index in 3:
		if pressed.call("pick_%d" % (index + 1)):
			if banishing:
				_let_go("banish", player)
				if ally_cat.banish(index, arena.random):
					_audio.interface("banish")
			elif ally_cat.play(index):
				_audio.interface("card")
	if pressed.call("reroll"):
		if ally_cat.reroll(arena.random):
			_audio.interface("reroll")
	# --reading shows the first ally's whole cards too, for a screenshot.
	ally.reading = _held("read_cards", player) or (_always_reading and player == 1)


# Hosting online: guests as allies.

## What a guest needs to lay out the run being chosen: its seed and whether it's a grove. Nothing
## once it's under way, or for a run that isn't Endless.
func run_setup_for_guests() -> Dictionary:
	if _place != "run" or _run_kind != "endless" or arena == null or arena.over():
		return {}
	return {"seed": _run_seed, "grove": arena.grove}


## A guest's cat comes into the run, in what they brought: their coat, what they chose to start
## with (if it's theirs to choose), and in a grove, their own cub. Returns its id, for them to
## know it by, or 0 if there's no room.
func ally_arrives(peer: int, info: Dictionary, weapon: String) -> int:
	if _allies.size() >= MOST_PLAYERS - 1 or run_setup_for_guests().is_empty():
		return 0
	var dropping_in := _under_way()
	# Empty-pawed: their first level-up hand is dealt from their own pack, what of it is a weapon.
	var pool: Array[String] = []
	for name: Variant in info.get("pack", []):
		if name is String and name in Upgrades.WEAPONS and not name in pool:
			pool.append(name)
	var player := _allies.size() + 1
	var ally_cat := Cat.new() if dropping_in else arena.add_cat(cat.body.position + Vector2(-0.7 * player, 0.5 * (player % 2)))
	ally_cat.player = player
	ally_cat.facing = cat.facing
	var coat: String = info.get("coat", "orange")
	ally_cat.wear({"weapons": []})
	ally_cat.first_pool = pool
	ally_cat.coat = coat if coat in Sprites.COATS else "orange"
	var rank: int = info.get("cub_rank", 0)
	if arena.grove and rank > 0:
		ally_cat.charm = Companion.new(info.get("cub_element", "ember"), clampi(rank, 1, Companion.MOST_RANK))
		ally_cat.charm.body.position = ally_cat.body.position + ally_cat.charm.facing_offset(ally_cat)
	_allies.append({"device": -1, "peer": peer, "token": info.get("token", ""), "cat": ally_cat, "ready": true, "coat": ally_cat.coat, "reading": false, "steering": Vector2.ZERO, "presses": []})
	_audio.interface("menu_choose")
	if dropping_in:
		arena.drop_in(ally_cat)
	return ally_cat.get_instance_id()


## A guest back after their connection dropped, by the token they said hello with: their cat, as
## it was, back in the run beside the crew. Returns its id, or 0 if there's none waiting for them.
func ally_returns(peer: int, token: String) -> int:
	for ally in _allies:
		if ally.get("away", false) and not token.is_empty() and ally.get("token", "") == token:
			ally.peer = peer
			ally.away = false
			ally.steering = Vector2.ZERO
			ally.steered_to = 0
			ally.presses = []
			arena.drop_in(ally.cat, true)
			return ally.cat.get_instance_id()
	return 0


func _ally_of(peer: int) -> Dictionary:
	for ally in _allies:
		if ally.get("peer", 0) == peer:
			return ally
	return {}


func ally_steers(peer: int, steering: Vector2, number: int) -> void:
	var ally := _ally_of(peer)
	if not ally.is_empty() and number > ally.get("steered_to", 0):
		ally.steering = steering
		ally.steered_to = number


## The last of a guest's steering their cat has been moved by, for them to check their own
## guess of where it is against.
func ally_steered_to(peer: int) -> int:
	return _ally_of(peer).get("steered_to", 0)


func ally_presses(peer: int, action: String, index: int) -> void:
	var ally := _ally_of(peer)
	if not ally.is_empty():
		(ally.presses as Array).append([action, index])


## A guest gone, their connection dropped: their cat steps out of the fight, kept for them a while,
## off the field, so the crew spends no lives on someone who can't play, and the horde is sized
## to who's here. Back in time, they pick up where they were.
func ally_gone(peer: int) -> void:
	var ally := _ally_of(peer)
	if ally.is_empty():
		return
	arena.cats.erase(ally.cat)
	ally.peer = 0
	ally.away = true
	ally.away_for = AWAY_KEPT


## A guest leaving the crew on purpose: their cat goes with them, now.
func ally_leaves(peer: int) -> void:
	var ally := _ally_of(peer)
	if ally.is_empty():
		return
	arena.cats.erase(ally.cat)
	_allies.erase(ally)


## Each frame, those away a while longer; once their time's up, they're gone for good.
func _keep_the_away(delta: float) -> void:
	for ally in _allies.duplicate():
		if ally.get("away", false):
			ally.away_for -= delta
			if ally.away_for <= 0.0:
				_allies.erase(ally)


## Whether an ally on this screen has a gamepad of their own: one standing in has none, and one
## online plays from their own screen.
func _has_buttons(ally: Dictionary) -> bool:
	return InputActions.claimed.has(ally.device) and not ally.has("peer")


## A guest's controls, as they sent them, played on their cat.
func _read_guest(ally: Dictionary) -> void:
	var ally_cat: Cat = ally.cat
	if _choosing() or ally.get("away", false):
		ally.presses.clear()
		return
	ally_cat.steering = ally.steering
	for press: Array in ally.presses:
		match press[0]:
			"dodge":
				ally_cat.dodge()
			"pick":
				ally_cat.play(press[1])
			"banish":
				ally_cat.banish(press[1], arena.random)
			"reroll":
				ally_cat.reroll(arena.random)
	ally.presses.clear()


# A guest online: the host's world on their own screen, and their own cat in it.

## What a guest brings from their own village: their coat, what's forged at their smithy, and
## the cub, if the spirits have given them one.
func what_i_bring() -> Dictionary:
	return {"coat": village.coat, "pack": village.packed_weapons(), "cub_rank": village.cub_rank if village.gifted() else 0, "cub_element": village.cub_element}


## The host has gone out to Endless: the same clearing or grove laid out here, from its seed, and
## what to start with to choose.
func guest_run_begins(setup: Dictionary) -> void:
	_close_page()
	_part_the_crew()
	_place = "run"
	_show_layer(false)
	_music.place = "run"
	_fight_in_the_village(false)
	arena = Arena.new()
	arena.spawning = false
	_overlay.area_name = ""
	if setup.get("grove", false):
		arena.begin_grove(setup.seed)
		var grove := Areas.grove(setup.seed)
		_ground.paint(grove.ground, setup.seed)
		_overlay.area_name = grove.name
	else:
		# The same clearing as the host's, from the same seed.
		arena.shape(setup.seed)
		_ground.paint("clearing", setup.seed)
	_truth.clear()
	_guessed = Vector2.INF
	_guesses.clear()
	# Until the host's cat for them arrives, one standing in, out of the world.
	cat = Cat.new()
	cat.body.position = arena.size / 2.0
	_watch(arena, cat)
	_start_weapon = ""
	_run_kind = "endless"
	_overlay.place = "run"
	_overlay.cutscene = false
	if not _dev_join.is_empty():
		_start_weapon = _dev_guest_weapon
		_online.choose(_start_weapon)


## Whether a guest is out on a run with the host, for a dropped connection to be tried again.
func guest_in_run() -> bool:
	return _place == "run"


## The host lost for good, or turned us away: back to the title, saying so.
func guest_lost() -> void:
	_close_page()
	_show_title()
	_open_page("together")
	_overlay.online_status = _online.status


func guest_run_over(numbers: Dictionary) -> void:
	if _place != "run":
		return
	# The crew's earnings, home to their own village too; and the crew's best, in their own records.
	if numbers.has("earnings"):
		village.take_earnings(numbers.earnings)
		village.catch_up()
		if _keeping_settings:
			village.save()
	var beaten: Array[String] = []
	if numbers.has("time"):
		beaten = records.record(numbers, true)
		if _keeping_settings:
			records.save()
	if not numbers.has("time"):
		_close_page()
		_show_title()
		_open_page("waiting")
		return
	_overlay.summary = numbers
	_overlay.beaten = beaten
	_open_page("guest_summary")


## Every frame of a guest's run: the world as it's come, their own controls out, and the view on
## their cat.
##
## The world comes 20 times a second; between, everything goes on the way it was going, from
## where the host last had it, so nothing jumps every third frame. Their own cat goes where they
## steer it at once, not a round trip later: where it's guessed to be is checked against where the
## host had it, for the steering it had by then, and only the difference is put right.
func _guest_frame(delta: float) -> void:
	# Word from the host stopped: say so, and hold the world still rather than guess on.
	_overlay.online_status = _online.status if _online.reconnecting else ("Waiting for the host..." if _since_world > HOST_QUIET and not _truth.is_empty() else "")
	var steered_to := -1
	if not _online.arrived.is_empty():
		for body: Body in _truth:
			body.position = _truth[body]
		for arrival: Array in _online.arrived:
			var events := _online.receiver.apply(arrival[0], arena)
			_entities.take_events(events)
			_overlay.take_hits(events)
			_audio.take_events(events)
			_rumble.strength = settings.get_value("controls", "rumble")
			_rumble.feel(arena, events, _device_of)
			steered_to = arrival[1]
		_online.arrived.clear()
		_truth.clear()
		for walker: Object in arena.cats + arena.creatures + arena.giants:
			_truth[walker.body] = walker.body.position
		_since_world = 0.0
	else:
		_since_world += delta
	for body: Body in _truth:
		body.position = _truth[body] + body.velocity * minf(_since_world, GUESSED_AHEAD)
	arena.fireflies.glide(delta, arena.cats)
	var mine: Cat = _online.receiver.objects.get(_online.my_cat_id)
	if mine != null:
		_guess_my_cat(mine, steered_to, delta)
	if mine != null and mine != cat:
		cat = mine
		_watch(arena, cat)
	_overlay.choosing = mine == null
	_overlay.joining = false
	if not _page.is_empty():
		_read_page()
	elif mine == null:
		# Back from a dropped connection, their cat is already theirs: nothing to choose.
		if _start_weapon.is_empty() and _online.my_cat_id == 0:
			_guest_chooses()
	else:
		_guest_controls(mine)
	_camera.position = World.to_screen(cat.body.position)
	_take_screenshot(delta)


## A guest comes into the run as soon as it starts: their weapon comes with their first level-up
## hand, from their own pack, so there's nothing to choose first.
func _guest_chooses() -> void:
	_start_weapon = "in"
	_online.choose("")


## Their own cat, where they're steering it: walking, it's guessed ahead; rolling, flying or down,
## it's where the host has it.
func _guess_my_cat(mine: Cat, steered_to: int, delta: float) -> void:
	var host_has: Vector2 = _truth.get(mine.body, mine.body.position)
	if steered_to >= 0:
		# Where it was guessed to be for the steering the host had: the difference put right.
		while not _guesses.is_empty() and _guesses[0][0] < steered_to:
			_guesses.pop_front()
		if not _guesses.is_empty() and _guesses[0][0] == steered_to and _guessed.is_finite():
			var off: Vector2 = host_has - _guesses[0][1]
			_guessed += off
			for guess: Array in _guesses:
				guess[1] += off
	var walking := mine.alive() and mine.dodging_for <= 0.0 and not mine.body.airborne() and mine.staggered_for <= 0.0 \
		and _since_world < HOST_QUIET
	if not walking or not _guessed.is_finite() or _guessed.distance_to(host_has) > 1.5:
		_guessed = host_has
		_guesses.clear()
	# Always sent, so the host never walks on with steering let go of; nothing while a menu's open.
	var steering := Input.get_vector("move_left", "move_right", "move_up", "move_down") if _page.is_empty() else Vector2.ZERO
	_steered += 1
	_online.send_steering(steering, _steered)
	if not walking:
		mine.body.position = _guessed
		return
	var guess := Body.new()
	guess.radius = mine.body.radius
	guess.position = _guessed + steering.limit_length(1.0) * Cat.SPEED * (1.0 + mine.speed_bonus) * delta
	arena._keep_inside(guess)
	_guessed = guess.position
	_guesses.append([_steered, _guessed])
	mine.body.position = _guessed
	_truth.erase(mine.body)
	_truth[mine.body] = host_has
	if steering.length_squared() > 0.01:
		mine.facing = steering.normalized()


func _guest_controls(mine: Cat) -> void:
	if Input.is_action_just_pressed("dodge"):
		_online.send_press("dodge", 0)
	for index in 3:
		if Input.is_action_just_pressed("pick_%d" % (index + 1)):
			_online.send_press("banish" if _held("banish", 0) else "pick", index)
			_let_go("banish", 0)
			_audio.interface("card")
	if Input.is_action_just_pressed("reroll"):
		_online.send_press("reroll", 0)
	_overlay.reading = _held("read_cards", 0)
	_overlay.banishing = _held("banish", 0)
	if Input.is_action_just_pressed("show_kit"):
		_overlay.show_kit = not _overlay.show_kit
	if Input.is_action_just_pressed("pause"):
		_open_page("guest_pause")


## A page's choices: the title's offers a newer version, once there's one to get, just after Play,
## so Enter pressed out of habit still plays.
func _choices(page: String) -> Array:
	if page == "title" and not _newer.is_empty():
		return [PAGES.title[0], "update"] + PAGES.title.slice(1)
	return PAGES[page]
