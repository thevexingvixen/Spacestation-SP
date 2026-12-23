# Spacestation SP module

Singleplayer additions to /tg/station. Everything SP-specific lives in this folder (plus
`code/__DEFINES/spacestation_sp.dm`) so the fork can be rebased onto upstream.

## Files
- `sp_config.dm` — config entries: `SP_AUTOPOPULATE <n>`, `SP_ENGINE_SIMULATED_OUTPUT <kW>`,
  `SP_ENGINE_REAL_EMITTERS` (experimental).
- `sp_subsystem.dm` — `SSspacestation_sp`: tracks AI crew, hooks round start for auto-populate,
  runs the 10-second engine watchdog (telemetry, anti-vacuum guard, scram, simulated output).
- `sp_crew_spawner.dm` — client-less human crew creation via `SSjob.equip_rank`, manifest injection,
  AI attach. `sp_controller_for_job()` picks the controller by department;
  `sp_essential_job_types()` guarantees, after the heads, one each of engineer, security officer, warden,
  doctor, chemist, botanist, cook, bartender, quartermaster, cargo technician and janitor, in that order.
- `sp_engineering.dm` — power monitoring and the scripted engine startup (see below).
- `sp_breach.dm` — hull breach detection and RCD repair (see below).
- `sp_botany.dm` — hydroponics helpers: which tray needs what, seed pool, produce and delivery targets.
- `sp_admin_verbs.dm` — Fun tab: "SP: Populate Station", "SP: Spawn Crew (Job)", "SP: Spawn Antagonist
  (Thief)"; Debug tab: "SP: Behaviour Tally".
- `ai/sp_crew_controller.dm` — `/datum/ai_controller/sp_crew` and the `/medical`, `/security`,
  `/engineer` subtypes. Hearing hook, incident routing, attacker memory, `TRAIT_NOHUNGER`.
- `ai/sp_crew_behaviors.dm` — leaves, decorators, targeting strategies and subtree declarations.
- `ai/sp_botanist_behaviors.dm` — the botanist's leaves and subtree declarations.
- `sp_conversation.dm` — what a crew member makes of what somebody says, standing, and one-line answers.
- `sp_dialogue.dm` — written dialogue: the files and their checks, memory, threads, reply links, Talk to.
- `sp_stand_in.dm` — the stand-in player, a debug tool that plays the player's side of a conversation.
- `ai/sp_favour_behaviors.dm` — favours: what each job will do for somebody it likes, and doing it.
- `sp_search.dm` — searches and confiscation: what security take off somebody, and where it goes.
- `ai/sp_search_behaviors.dm` — the pat-down after an arrest, and filing what it found as evidence.
- `ai/sp_warden_behaviors.dm` — the warden: cells let out and shut again, escapes called in, the armoury kept.
- `sp_cargo.dm` — the supply request queue, ordering against the cargo budget, and crate handling.
- `sp_curiosity.dm` — roaming destinations, what a character would pocket, and finding lockers and doors.
- `sp_crime.dm` — who can see a crime and what they do about it, shared by the greytide and antagonists.
- `sp_antagonist.dm` — schemes: an AI crew member's hidden goal and the score-keeping for it.
- `ai/sp_antagonist_behaviors.dm` — the antagonist controller and the leaves that pursue a scheme.
- `sp_body.dm` — bodies: who notices one, the paddles, the morgue, and the detective's reading of a scene.
- `ai/sp_body_behaviors.dm` — medbay's and the detective's side of a body: the controllers' hooks and the leaves.
- `sp_combat.dm` — combat shared by everybody: what a hostile creature is, who stands their ground, and with what.
- `ai/sp_combat_behaviors.dm` — the fight subtree and its leaves, used by the crew's defence and by schemes.
- `sp_greytide.dm` — the assistants' haunts and tastes, the prank menu, the tool-storage trips, and the
  malicious streak that smashes a light.
- `ai/sp_greytide_behaviors.dm` — the greytide's gear-up, mischief, rummage and door-trying leaves.
- `sp_chemistry.dm` — planning a medicine back to what the dispenser pours, brewing it a stage at a time,
  and driving the ChemMaster.
- `ai/sp_chemist_behaviors.dm` — the chemist's brewing, patch-printing and delivery leaves.
- `sp_role_takeover.dm` — keeping a job an AI crew member holds open to a joining player, and taking the
  holder off shift when one arrives.
- `sp_bar.dm` — the drinks menu, the two dispensers, and what counts as a made drink.
- `sp_kitchen.dm` — the prep table and counter, the prep-step table, the mixes, and the recipe scan.
- `sp_medical.dm` — where medbay is, triage, picking a treatment for a limb, and the cryo tubes.
- `ai/sp_medical_behaviors.dm` — the patient's side (hold still, come in for a checkup) and the medic's.
- `ai/sp_social_behaviors.dm` — the leaves that carry a conversation, written or otherwise.
- `ai/sp_janitor_behaviors.dm` — the janitor: a mop, water for it, and the mess.
- `ai/sp_clown_behaviors.dm` — the clown: a horn, a banana, and where a peel may go.
- `ai/sp_cargo_behaviors.dm` — the quartermaster's paperwork and the technicians' hauling.
- `ai/sp_chef_behaviors.dm` — the chef's stocking, prep, mixing, cooking and serving leaves.
- `ai/sp_curiosity_behaviors.dm` — the idle leaves every job shares: roam, rummage, try a door.
- `ai/sp_bartender_behaviors.dm` — the bartender's pouring, serving and glassware leaves.

## Behaviour trees (`ai/*.bt.json`, compiled into `build/behavior_trees/`)
- `sp_crew_core` — shared priority ladder: escape captivity > defense > safety > threat > social.
- `sp_crew_defense` — attacked: report over radio (or shout if no headset), then flee; memory expires
  after 20 s.
- `sp_crew_threat` — someone nearby holds a weapon and is not security/command: warn them and keep a
  4-7 tile distance. Driven by the `sp_scan_threats` leaf running in the tree's parallel branch. A monkey
  only counts once it is fighting or angry (`sp_armed_threat()`): Pun Pun arms themselves with whatever
  turns up behind the bar, and before that rule the crew in the bar shouted for security about it for
  minutes on end.
- `sp_crew_patient` — first thing in every tree: a medic has asked us to hold still, or we are in a working
  cryo tube or on an operating table, so stay put.
- `sp_crew_safety` — below `BB_SP_HURT_THRESHOLD`: shout for a medic, walk to medbay, wait to be seen.
- `sp_crew_checkup` — idle and carrying 15+ brute and burn (or a wound) with a medic on duty: walk to
  medbay, say so, wait to be seen.
- `sp_crew_social` — someone said our first name and nothing else: face them and ask what they want.
- `sp_crew_respond` — carry on a conversation under way, a line at a time, or give the one-line answer
  somebody is owed, unless it is 15 s too late. Officers run it below their security work.
- `sp_crew_favour` — a favour somebody agreed to: come along, open a door, fetch something, call medbay.
- `sp_crew_chatter` — the idle side of talk: introduce yourself to a newcomer, start a conversation with
  somebody nearby, and the odd remark over common. Every crew tree runs it.
- `sp_department_wander` — pick a turf in `BB_SP_WANDER_AREAS` (or home area) → JPS move → linger.
- `sp_medical_patient` — pick a patient → walk over → scan them → either take them to cryo or treat
  them limb by limb. See "Medbay" below.
- `sp_medical_cryo_setup` — connect the gas, set the freezer, put a beaker in every tube.
- `sp_medical_surgical_kit` — doctors and the CMO fetch the tools their medkit lacks off a theatre tray.
- `sp_security_respond` — suspect: equip baton, close in, attack; once they are down, cuff them;
  once restrained, pat them down and walk them to a cell; failing that, announce "area secure" and clear.
  With only a location, walk there and look around for 8 s.
- `sp_security_evidence` — carrying something confiscated: take it to the evidence closet, or to whoever can
  open it, or to a security locker.
- `sp_warden_duty` — the warden's rounds: let a prisoner out when their time is up, shut an empty cell again,
  call an escape in, open the armoury at red and lock it again on a quiet shift.
- `sp_engineer_power` — power check → say so → walk to the engine room → run the loop setup →
  wait 40 s → bring the engine online.
- `sp_engineer_repair` — find the nearest breach → announce it → put on EVA gear → open internals →
  equip the RCD → walk to a safe tile beside the hole → lay plating over it.
- `sp_botanist_tend` — find the tray that most wants attention → put the right thing in hand → walk
  over → work it. Harvest beats everything else, then clearing dead plants, weeding, watering and
  finally planting an empty tray.
- `sp_botanist_gather` — harvesting drops produce at the botanist's feet, so this picks it up and
  stows it in their bag.
- `sp_botanist_deliver` — once carrying five or more, leave a couple out as samples in hydroponics
  (at most once every four minutes), then carry the rest to a kitchen table and say so on the
  service channel.
- `sp_botanist_refill` — top the watering can up at a water tank when it runs dry.
- `sp_qm_order` — walk to a cargo console and put the outstanding requests on the order list, or a
  standing restock when nobody has asked for anything.
- `sp_qm_shuttle` — send the supply shuttle out with the orders, and call it back with the goods.
- `sp_cargo_haul` — drag a crate off the shuttle, to the department that requested it if it was
  asked for, otherwise into the cargo bay.
- `sp_chef_stock` — carry ingredients out of the fridges, cabinets and off the kitchen floor and pile
  them on one prep table. Also the unload half: an armful in hand always goes down before more is
  fetched.
- `sp_chef_mix` — take a bowl to the sink for water, back to the table for flour, and let the reaction
  make dough. Cheese is the same trip without the sink.
- `sp_chef_prep` — one rung of the cooking tree: cut with a knife, flatten with a rolling pin, or carry
  something to the griddle, the oven or the processor and switch it on.
- `sp_chef_collect` — take what has finished out of the oven and off the griddle, and switch the
  griddle off behind them.
- `sp_chef_cook` — stand at the prep table and craft whatever the pile currently supports.
- `sp_chef_serve` — carry a finished dish to the counter, set it down, and say so on the service channel.
- `sp_chef_supply` — when the kitchen has been picked clean, put a food crate on cargo's list.
- `sp_janitor_supplies` — fetch a mop off the floor, and fill it at a sink, bucket or cart.
- `sp_janitor_clean` — pick up the litter, then mop the nearest mess, maintenance last.
- `sp_clown_antics` — honk at somebody, leave a peel somewhere public, ask botany for more bananas.
- `sp_crew_rummage` — open a locker or crate in sight and pocket anything that takes their fancy.
- `sp_crew_try_door` — walk up to a door they have no access to and try it anyway.
- `sp_crew_roam` — wander off to somewhere else on the station for a while.
- `sp_greytide_gear_up` — an assistant's trip to Primary Tool Storage for gloves and a tool, three at most.
- `sp_greytide_mischief` — pick a prank from whatever is on offer where they are standing, walk to it and
  pull it, unless an officer is in sight.
- `sp_greytide_rummage` / `sp_greytide_try_door` — the nosier versions of the two curiosity subtrees that
  assistants run in place of the ordinary ones.
- `sp_medical_restock` — a medic who has run low empties a locker or a delivered crate, asks cargo for a
  crate, or asks botany for aloe.
- `sp_chemist_work` — plan a medicine back to the dispenser, brew it a stage at a time at the bench, and
  print the patches.
- `sp_chemist_deliver` — carry the patches to the chemistry fridge and the cryoxadone to the cryo room.
- `sp_bartender_pour` — take a glass to whichever tap holds the next thing the drink needs, and measure
  it in. Most cocktails want something from each of the two dispensers, so this runs twice per glass.
- `sp_bartender_serve` — carry the finished drink to the bar counter and call it out.
- `sp_bartender_glasses` — buy more glasses from the dinnerware vendor when the shelf is bare.

## Conversation and standing (`sp_conversation.dm`)
Crew talk to each other, and to you, through written conversations (next section). This file is what a crew
member makes of a line somebody says to them, and how they feel about that person.

What a player says to a crew member in singleplayer is fairly predictable, so it is read in whole words
(`sp_words()`) into an intent: a greeting, "who are you", "where is x", asking for help, thanks, abuse, "how
are you", "follow me". A crew member takes up a line with their first name in it, and looks up and asks what
you want when the name is all there is. A line naming nobody is taken by the nearest crew member free to take
it (`sp_first_to_answer()`), and a line naming somebody else is left to them. A line that opens a written
conversation starts one -- a stranger saying hello gets introduced -- and anything else gets a line back,
dropped if it would come more than 15 seconds late. Crew also introduce themselves to a player they have not
met as they come near, and make the odd remark to the whole station over common.

Every exchange moves how that crew member feels about the person, held in `BB_SP_REPUTATION`, once per line
answered: deciding whether to answer (`sp_speech_intent()`) changes nothing. Politeness and conversation raise
it, an attack drops it sharply, and it colours answers and which way a conversation goes. At the extremes it
shows on examine -- "seems to like you", "seems wary of you" -- and the rest of the time it is only felt.

None of this outranks an emergency: conversation sits in `sp_crew_core` below every alarm, so a fight, an
injury or a drawn weapon cuts it off, being attacked ends it outright, and work that turns up ends it too.
Officers talk to people from below their security work, and take nothing up while they have an incident, a
suspect, a prisoner, a briefing or a kit trip in hand.

**Busy is not the same as ignoring you.** A crew member in the middle of a job still does not stop for a chat,
but a player who names them gets a word over the shoulder -- "Bit busy, give me a minute" -- at most every 20
seconds, and the job carries on untouched (`brush_off()`). Before this a chemist on a delivery, greeted by name,
said nothing at all, and from the player's side busy and broken looked exactly alike.

**One conversation at a time, and only within reach.** A conversation never starts between two people who could
not keep it going -- five tiles apart and in sight -- so a hello called from across a room is answered with a
line rather than an introduction that dies on its first word. A newcomer already talking to somebody is
greeted by others with a line, not a second introduction to answer. And a player mid-conversation who turns
to somebody else by name is taken up by them; only a line naming nobody is read as a reply to the
conversation already going. All three were found by the stand-in rather than by reading code.

**A player comes before small talk.** A crew member chatting with a colleague is not busy: Talk to still offers
what they would talk to you about, and picking something -- or naming them -- breaks the chat off
(`drop_small_talk()`); work still comes first, with the brush-off. Somebody you have just been talking to keeps
you in mind for twenty seconds while you are still about (`engage()`): they start no small talk of their own,
nobody draws them into any, and they stay put rather than wandering off (`sp_linger_with_player`, the last thing
in the chatter subtree, so only idling waits). Any conversation with you counts as having greeted you, however it
started, so an introduction is not followed by "Didn't see you come in." The stand-in found all of it: a
geneticist drawn into a colleague's chat 0.3 seconds after being introduced, a mime who wandered into two, and an
atmospheric technician who walked straight back to Engineering after saying hello.

**Names.** Nobody calls you by a name they were never told: one-line answers and the look-up when you say
somebody's name use your first name only if they know it, and "mate" -- or "citizen" -- if not
(`sp_what_we_call()`). A passer-by used to thank the stand-in by a name it had given somebody else.

**Mimes.** TG will not let a mime speak, so a mime is cast in no spoken part: they wave at a newcomer, answer a
line with the right gesture (`sp_mime_answer()`), and press a finger to their lips when you try Talk to.

## Written dialogue (`sp_dialogue.dm`)
Conversations are written as data, one json file each in `strings/spacestation_sp/dialogue`. A dialogue is a
small graph: each node names the role that speaks it and the lines it may use, and weighted edges say where it
goes next. Roles are cast against real people when a conversation starts -- by job, by department, and by
whether a player or a crew member plays them -- so the janitor's line is the janitor's whichever of the pair
walked over.

**The vocabulary is closed.** A file may ask about a dice roll, a job, a department, what one role thinks of
the other, what one remembers of the other, whether they know the other's name, where they are, whether
somebody is hurt or holding something, how far into the shift it is, and what has happened on the station
lately. It may move standing, remember or forget a fact, learn a name, record an event, and hand over an item
-- only one the giver actually carries, since nothing is conjured. All of it is checked as the file loads and
again in a unit test: every edge and reply leads somewhere, every node can be reached, every placeholder can
be filled. A dialogue that fails is not loaded at all, and the test names it.

**Memory.** Each crew member keeps a book on people (`BB_SP_MEMORY`): whether they know the name, how often
they have talked, the last few conversations had, and facts. A player is filed under their mind, so a new body
does not make them a stranger. The crew know each other; a player's name they learn by being told -- an "I'm
Tom" in any line, or the introduction -- or by standing beside you long enough to read your ID
(`sp_notice_id()`). Until then you are "mate", or to security, "citizen".

**Your side of it.** When it is your turn, your replies appear as links under the line you are answering. A
click says the reply aloud through your own character, so everybody nearby hears it the ordinary way, and the
conversation goes where that reply leads. Only you can pick, an offer lapses after 30 seconds, and silence is
an answer the file decides what to do with. You can also start one: right-click a crew member and use **Talk
to**, which lists what they will talk to you about just now -- an introduction only to a stranger, a rumour
only once something has happened.

**Crew among themselves.** One thread speaks for both sides, a line at a time with a gap between, run from the
respond subtree so it is not left half-finished for a stroll. The other one is marked as in it
(`BB_SP_IN_THREAD`) and nobody else starts one with them. A conversation ends when the graph runs out, when the
pair drift apart, when work or an emergency turns up for either of them, or after two minutes whatever the
file says. What a pair have had lately is remembered per person, so the same one does not come round twice.

**What they talk about.** The seven keyword topics the crew used to share are files now, in the tones picked
for them: dry office humour by default, darker where a department suits it -- the engineer who does not trust
the engine, the doctor who has "buried people who said it's nothing". Rumours retell what actually happened
(`sp_station_event()`): a fight, an arrest, the lights going out, somebody's graffiti, the clown's latest
peel, and where. Five dialogues are written for a player: introductions, asking what somebody does, asking for
a hand, chatting about the shift, and asking whether they have heard anything.

**Talk the work starts.** Some conversations are started by what the crew do rather than by idling
(`sp_talk_about()`, triggers `served`, `treated`, `delivered`): the bartender has a word with whoever ordered the
drink -- a tip, a tab, and "your usual" for a regular -- and a medic who has patched somebody up gives advice, or
"You again?" to a face they have seen before. Botany dropping produce in the kitchen gets a word from the cook,
who sometimes asks for tomatoes; that line names botany and the plant, so the botanist standing there takes it as
a real request. Others need only the right two people together: an assistant asking the Head of Personnel for all
access (refused, remembered, and less patiently the second time), two engineers handing over, and security having
a word with the assistant who pulled a prank -- station events now remember who as well as where
(`sp_station_event(tag, where, who)`, the `did_recently` condition), and the officer keeps an eye on them after.
A player gets their own versions at the bar, in medbay, and at the HoP's desk ("Ask for all access").
Conversations only something happening can start need no Talk to title, and are not on its menu.

## Favours: standing spent (`ai/sp_favour_behaviors.dm`)
How somebody feels about you used to colour what they said and nothing else. Now a crew member who thinks well
enough of you (standing 4 or better) does things for you, asked for from Talk to or by saying so:

- **Come with you** ("Ask them to come with you", or "follow me"): they keep a step behind wherever you go, until
  you say thanks or that's all, lose them, or three minutes pass.
- **Open a door** ("Ask them to open a door", or "can you get this door?"): a shut door near you that their own ID
  opens and yours does not. They walk to it, open it with their card, and hold it -- opening it again if it shuts
  on you -- until you are through. Nothing to security, command, the vault, the AI, EVA or the engine is opened
  for anybody, and no airlock out into space (`GLOB.sp_never_opened_for_others`).
- **Fetch something** ("Ask them to fetch something"): something from their own department, lying about on a floor
  or a table -- a medkit from medbay storage, insulated gloves from engineering, a dish off the kitchen counter, a
  drink off the bar, produce from hydroponics -- walked back and put in your hands. The clown has a banana on them.
- **Call a doctor** ("Ask them to call a doctor", or "I need a doctor", when you are hurt): a word on common, read
  by the medics the way security read an incident (`on_heard_call()`). One medic takes it, says so, and comes to
  you wherever you are (`BB_SP_HOUSE_CALL` in `sp_find_patient()`).

Each is a written dialogue (`ask_follow`, `ask_door`, `ask_fetch`, `ask_doctor`), offered only when it can be done
(the `can_favour` condition) and doing it through the `favour` effect. The dialogue decides who says yes: a friend
does, a stranger is told they are not known well enough yet, and somebody who dislikes you is told no. A favour
costs a point of standing when it is granted, and a thank you earns two back; calling a doctor costs nothing.
A favour sits above the job but below emergencies and conversation (`sp_crew_favour`, in `sp_crew_core`): work that
turns up ends it with a word, and a walk that stops getting any closer for twenty seconds is given up. Security do
not do favours. One at a time.

## The stand-in player (`sp_stand_in.dm`)
Most of this module is proved with unit tests and headless rounds, but the player's side of a conversation
needs a player, and the stand-in plays one. It is a body with no AI controller (which is what "a player" means
to the dialogue engine) and a trait for the one place that asks for a connected client, greeting newcomers.

It pays the crew a scripted visit in a live round: it turns up two tiles from somebody idle -- somebody whose job
has something to fetch, where it can -- is introduced, clicks "I'm Jo Standin.", draws them into small talk with a
colleague if one is about and opens Talk to anyway, asks what they do, offers a hand, says thanks, and examines
them to see whether they like it now. Then it spends that standing: asks them to come along to a door their ID
opens, to open it, to fetch it something, and -- having taken a knock -- to call it a doctor, and checks each in
the world (they kept up, the door opened, the thing arrived, a medic came). Then it visits somebody else and says
nothing, to check that silence is an answer, steps up close enough to have its ID read, and asks for the news. Everything it hears is logged as a
player's-eye transcript, and each check is a `PASS` or `FAIL` line, tallied as `standin.pass` and
`standin.fail`.

It reads reply links exactly as a client would be sent them (`sp_dialogue_offer_html()`), and clicks them the
way `/client/Topic()` ends up doing: the link's own parameters, the conversation found from them with
`locate()`, and its `Topic()` called with `usr` set to the player. What it cannot check is the chat window
drawing the link and BYOND turning a click into that call, which is how TG's own PDA replies work too.

Config key `SP_DEBUG_STAND_IN` sends one out two minutes into a round; the **SP: Stand-in Player** admin verb
sends one whenever it is wanted. Its first visit found a real problem the unit tests could not: a busy crew
member, greeted by name, said nothing at all (see "Busy is not the same as ignoring you" above). Its fifth
found one still open: idle crew chat takes people away from a player (see Known limitations).

## The janitor (`ai/sp_janitor_behaviors.dm`)
MetaStation has no custodial closet, so the mop and the janitorial cart in the janitor's office are the
whole kit, and the map's own decals -- some five hundred of them, mostly dirt -- are the work. It never
runs out, so the order is what matters: litter first, because somebody can slip on that, then the nearest
stain, with maintenance pushed to the back of the queue because the crew see the hallways.

**Nothing happens until you wait for it.** TG's cleaner component runs the cleaning itself through
`INVOKE_ASYNC`, so clicking a floor with a mop returns within the same tick while the mopping goes on behind
it. The first version checked whether the stain had gone two milliseconds after asking, declared failure, and
walked off to the next one -- which cancelled the `do_after` that was still running. Four rounds of a janitor
losing a unit of water per stain and cleaning none of them came down to that. The leaf now stands still and
waits for the stain to actually go, up to a deadline. A unit test could not have caught it: the test called
the cleaning directly and slept, which is exactly what the live crew member was not doing.

**Two ways to starve a janitor**, both found in play and both fixed by remembering a failure rather than
repeating it. Litter outranks mess, because people slip on it, so one bag of popcorn behind a wall in
maintenance won that contest every few seconds, failed the walk, and cancelled the walk to the mess each
time: litter now gets the same give-up list a mess has. And a stain in a room the janitor has no access to is
every stain in that room, so the whole area is set aside for a few minutes rather than each decal costing its
own 45-second timeout.

**Water is the catch.** A mop below `SP_MOP_DRY` cleans nothing and says so in a balloon nobody reads.
Every mop bucket and the janitorial cart start the round bone dry, the janitor's own cart included, so a
dry one is skipped rather than walked to; sinks fill themselves at Initialize and are the reliable source.
Filling from a bucket or cart is the *secondary* interaction (`mop_bucket.dm`), so a plain click on one
does nothing at all, while a sink takes the plain one. Each janitor finds a sink to fall back on once, at
the start of the shift, rather than searching the station every time the mop runs dry.

Not built: replacing broken light tubes. The light replacer is in engineering's shared storage on this
map, not in the janitor's office, and the greytide's smashed tubes are what would make it worth the trip.

## The clown (`ai/sp_clown_behaviors.dm`)
Honks at whoever is nearby, and leaves a banana peel where somebody will find it. The horn is harmless by
TG's own numbers -- no force, no hitsound -- and is used in hand rather than swung at anybody. The peel is
the banana's own trash type, made directly rather than by eating, because a clown mask is in the way of
eating and the peel is the point.

**Where a peel may go** is the only line drawn: hallways, the commons and the service end. Never medbay,
security, engineering or atmospherics, where somebody going over is a ruined shift rather than a joke.

The clown starts with one banana, so the supply is the loop: out of bananas, they ask botany over the
radio, in the words botany listens for, and bananas are now something botany can be asked to grow. Clown
asks, botany plants, clown drops, janitor clears up.

## An arrest is not an attack
A person being taken in radios that the officer attacked them, and they are not wrong: the officer did hit
them. Acting on that report turns one arrest into a brawl. In a live round the suspect called it in, every
other officer took the arresting officer for an attacker, and four of them fought each other in the aft
hallway while the suspect wandered off to try the mech bay door — and no arrest in five rounds ever reached
a cell until this was fixed.

`sp_is_arresting()` answers the question two ways: the officer's current incident is this person, or the
person's record says they are wanted. A report naming an officer who is arresting the reporter is dropped,
and somebody shouting for help while being taken in does not summon the department. A genuine attack on an
officer still gets answered, which is what `sp_arrest_is_not_an_attack` pins.

The same goes between officers. Three of them closing on one schemer hit each other with a baton and a disabler
shot, each took the other for an attacker, and the detective stunned, cuffed, wrote up and jailed a security
officer. A blow from another AI officer is now nobody to go for (`/datum/ai_controller/sp_crew/security/on_attacked()`).

## Incident reporting chain
1. A crew member is attacked → `on_attacked` sets `BB_SP_ATTACKER`.
2. `sp_report_attack` speaks the report (radio when the crew member wears a headset, otherwise a
   local shout) and stores a structured record in `BB_SP_LAST_INCIDENT`.
3. Every AI crew member hearing that line reads the reporter's record in `on_pre_hear`; the security
   controller turns it into `BB_SP_INCIDENT_TARGET` / `BB_SP_INCIDENT_LOCATION` and acknowledges over
   the security channel.
4. Players get the same effect for free: a call for help sets an incident location for nearby AI security
   (`sp_message_is_distress`). Words of violence count on their own. "Help" and "security" count only when
   the line sounds urgent (an exclamation mark, capitals, the word leading the line, or nothing but
   pleading), never in a calm request: "can you help" used to send every officer in earshot running.

## Engine startup (`sp_engineering.dm`)
`sp_run_engine_setup()` performs the standard /tg/ cold-loop procedure, restricted to machines inside
`/area/station/engineering/supermatter`: connect and open the nitrogen canisters, run the loop pumps
at max pressure (bypass/mix pumps untouched), turn on filters, drop the freezers to their minimum,
raise the chamber vents' pressure bound so the chamber actually fills, and set the chamber scrubbers
to scrub waste gases only. It also maxes every station SMES and sets solar tracking to auto.

By default the crystal is **not** energized. Once the chamber holds ≥400 moles of ≥90% nitrogen the
engineer declares the engine online and `SSspacestation_sp` feeds
`SP_ENGINE_SIMULATED_OUTPUT` kW into the engine-room SMES units every watchdog tick. This keeps the
lights on reliably without depending on a perfectly tuned coolant loop.

Setting `SP_ENGINE_REAL_EMITTERS` switches to real emitters: circulation is enabled once the chamber
is full, and the emitters only fire when it is ≥600 moles, ≥90% nitrogen and below 200 K. This is
experimental — on MetaStation the waste side of the loop still needs tuning, and the watchdog will
scram the emitters as the crystal heats.

The watchdog always runs: it disables circulation if the chamber drops below 250 moles (a vacuum
around an energized crystal superheats instantly), pauses the emitters for 2 minutes at the first
temperature warning, and scrams for 10 minutes with a radio call if integrity starts falling.

## Hull breaches (`sp_breach.dm`)
A breach is a space turf inside a station area that still has a real floor next to it. Solar arrays,
external maintenance and space catwalks are made of space turfs with no adjacent floor, so they never
match; `GLOB.sp_breach_area_blacklist` covers anything else that is open by design.

`SSspacestation_sp` walks a twelfth of the station's areas every five seconds, so a full sweep is
spread over about a minute and costs almost nothing per tick. Patched turfs drop out of the cache on
the next pass.

Engineers carry an RCD already; SP additionally issues them an EVA softsuit and helmet
(`equip_extra_gear` on the engineer controller), because patching a vented room means standing in
vacuum and TG only gives them a hardhat. Plating over space costs 3 RCD matter and is instant, so one
RCD is good for roughly 50 tiles.

Two obstacles had to be cleared for any of this to work, and both are worth knowing about:
- **Access.** JPS will not path through a door the pawn cannot open, and breaches happen behind locked
  doors, so AI engineers are granted station-wide access on their ID in `equip_extra_gear`.
- **Firelocks.** A breach slams every firelock around it shut, and a closed firelock is dense, so
  pathfinding refused to route into the damaged room at all. `/obj/machinery/door/firedoor/CanAStarPass`
  now lets pathfinding through an unwelded firelock, and the crew controller opens one when it bumps
  into it (`on_bump`), which is what a person does anyway.

Damage that genuinely cannot be walked to (a room sealed behind blast doors, say) is written off after
90 seconds and ignored for five minutes, so engineers get back to work instead of looping on it.

`SP_DEBUG_BREACH_COUNT <n>` punches n holes in a random room a minute after round start, for
exercising the behaviour in headless tests. Leave it at 0 for real play. Uncomment `SP_BREACH_DEBUG`
in `code/_compile_options.dm` for verbose target/move/failure logging.

## Botany (`sp_botany.dm`)
`sp_tray_job()` decides what a tray needs, in priority order: harvest, clear a dead plant, weed above
level 2, water below level 30, or plant if it is empty. Every one of those is done through the same
interaction a player uses, so trays, seeds and produce behave exactly as they normally would.

TG only gives botanists an apron and a plant analyser; the hoe and watering can are family heirlooms
most characters never roll. `equip_extra_gear` hands them a cultivator, a full watering can and two
packets each of six seed types drawn at random from `GLOB.sp_botany_seed_pool`. The pool is weighted
towards things the chef can cook, with a tail of the botanist's own interests, so the garden differs
every round. Whether any of it is legal is Security's problem, not botany's.

### Seeds, buying and experiments
Three slower errands sit between delivery and tending in the botanist's tree, each on its own cooldown:
- `sp_botanist_extract` — produce whose species they hold no packet of is carried to a seed extractor
  and turned into seeds, which is how a botanist locks in something new. They also fall back to
  seeding whatever they have when down to their last few packets.
- `sp_botanist_shop` — buys a packet of something they have never grown from the MegaSeed Servitor,
  paid for out of their own wages via their ID's bank account.
- `sp_botanist_experiment` — pours a full beaker of unstable mutagen into a growing plant that has
  somewhere to mutate to. They commit to one tray and keep returning to it, because instability only
  pays off near 60 and dosing whatever is nearest would never finish an experiment.

SP issues four large beakers of mutagen in the starting kit. Chemistry normally supplies this and
botanists only get it in the mail, so without it they could never deliberately breed anything.

### Requests from another department
A line that names botany and a plant they take requests for ("Botany, could you send some aloe up to
medbay?") is heard as a request: they say they will look, and it changes three things until it is
filled. A free tray gets that seed if they have a packet, ahead of the watering, weeding and mutagen
(`sp_find_tray_job()`: in one round the packet sat in a bag for ten minutes while all of that came first),
the trip to the seed vendor buys that packet
if they do not, and the next load of produce goes to a table in the room that asked rather than to the
kitchen, where one of the requested plant is enough to be worth the walk on its own.
`GLOB.sp_requestable_plants` is the list, and aloe is on it because microwaved aloe is the cream medics
treat burns with; bananas are for the clown, and tomatoes for the cook, who asks when botany drops off a
load -- and whose idle grumble, "If botany would send more tomatoes I'd send more food", now counts as asking.
The tally counts `botany.request_delivered`.

**One at a time, medicine first.** A botanist already growing something for somebody takes no second request
(`takes_request()`): the newest ask used to win outright, and with the clown asking for bananas every few
minutes, medbay could have been kept waiting for ever. The exception is medicine -- a plant with a cooked form,
which is aloe -- which takes over from anything that is not.

**Cooked on the way.** A raw leaf handed to a medic is a chore handed over with it, and medbay has no
microwave. A plant with an entry in `GLOB.sp_request_cooked_forms` goes to the nearest working
microwave first (the kitchen's, a wall away from the trays, which a botanist's ID opens), in one leaf at
a time, and what comes out is the delivery: aloe becomes burn cream (`sp_cook_in_microwave()`, tally
`botany.cooked`). A microwave that cannot be reached or gives nothing back is left alone for two minutes,
and the raw plant goes over instead.

**Where it goes.** Where the line says, when it says ("up to medbay" is the medbay lobby,
`sp_named_delivery_area()`), and otherwise where the asker was standing. Medics notice they are out
wherever they happen to be, and in the first round with them roaming one asked from the cargo
warehouse. A table in that room is used when the botanist can reach it, a clear bit of floor when the
room has no table; otherwise the load is left the way cargo leaves a crate, as far as they can get
(`sp_reachable_drop_spot()`), on a table beside that spot or else the floor. Whoever asked is told where
on the radio, and the delivery is left for them by name (`BB_SP_LEFT_FOR_ME`), so that medic goes and
fetches it from wherever it ended up.

## Cargo (`sp_cargo.dm`)
Requests are the point of the department, so they are first-class here. Any AI crew member can call
`sp_request_supplies(pack_type, requester)` and the queue on `SSspacestation_sp` carries it through
pending, ordered and delivered. The quartermaster notices pending requests, orders them against the
cargo budget through a real `/datum/supply_order`, and answers the requester by name on the supply
channel. When the crate comes back, a technician matches it to the request and walks it to the
department that asked rather than dumping it in the bay. The match is on the order number the supply
shuttle stamps on every crate (" - #<id>", `sp_request_for_crate()`), not on the pack's name: a pack and
its crate are often called different things, and medbay's Medical Supplies Crate arrived as a DeForest
Medical crate, matched nothing, and was left in the bay as if nobody wanted it.

A crate is claimed the moment a technician picks it, before the walk over (`sp_crate_claimed()`).
Checking only who was already dragging one left a gap the length of that walk, and every abandoned haul
in every round's log turned out to be two technicians who had picked the same crate and took the pull
off each other until both gave up. Neither steals a pull any more. And crates are only looked for while
the shuttle is docked at the station: away at CentCom its deck is another z-level, and the first round
with the haul's walks logged showed technicians setting off for the mail crate on it at roundstart.

**As far as they can get.** A request is addressed to wherever the asker was standing, and that is
often behind a door the technician cannot open: a doctor in the operating theatre, a chef in the
kitchen. Planned with the technician's own ID there is no route at all, so the walk failed on the spot,
over and over, until the haul timed out in the cargo bay; no crate had ever reached the kitchen.
`sp_reachable_drop_spot()` plans the route as if every door opened, follows it to the first door the
technician's ID does not, and leaves the crate a few tiles short of it on open floor, out of the
doorway (`sp_good_drop_spot()`). They tell the requester where it is on the common channel, and the
request keeps hold of the crate so whoever asked can find it wherever it ended up. The haul's walks
log when they fail, and the tally counts `cargo.delivered`.

With nothing requested, the quartermaster keeps the shuttle earning its keep with a small standing
restock (`GLOB.sp_cargo_standing_order`): food, medical supplies, engineering equipment, janitorial
supplies and hydroponics gear.

Cargo is staffed as an essential job, because the chef and the rest of the station depend on it.
`SP_DEBUG_SUPPLY_REQUEST` has a random crew member raise a request two minutes in, for testing the
path without waiting for a department to want something.

## The kitchen (`sp_kitchen.dm`)
/tg/'s cooking is a tech tree, not a list of recipes. Almost nothing worth eating can be assembled
straight from what a kitchen starts with: raw stock has to be cut, ground, mixed, baked and grilled
into components first, and only then does the crafting menu have anything to offer. A chef that only
knew how to craft would stand at a full table and make two things all shift.

So the chef works the tree from the bottom, using the same interactions a player does.

**The prep table** is the kitchen table with the most cooking machinery beside it, and everything hangs
off that choice. Crafting only sees one tile around the crafter, so the table the ingredients are piled
on decides which recipes are possible at all — and on MetaStation the winner is the table wedged
between the two ovens, which puts them in reach too.

**The counter** is a kitchen table with an open tile on the other side that is not the kitchen. That is
the serving hatch on any map that has one; on MetaStation it picks out exactly the row of tables the
bar stools face.

**The rungs** are `GLOB.sp_kitchen_prep_steps`: an ingredient, an operation, and what comes out. /tg/
hangs these transformations off elements and components on the ingredients themselves, so they cannot
be enumerated from an item — poking every ingredient with every tool to find out would be both slow and
absurd, so the rungs worth climbing are written down. The `result` is only used to know when to stop.
Between them they produce cutlets and patties, bread and buns, cheese wedges, boiled eggs and cut
produce, which is most of what the craftable dishes are actually made of. A slab of monkey meat is
worth nothing on its own and becomes a burger four rungs later.

**The mixes** (`GLOB.sp_kitchen_mixes`) are the one part of the tree crafting cannot reach: dough and
cheese are chemical reactions in a bowl, not recipes. The chef carries a bowl to the sink for water,
back to the table for the flour, and the reaction fires on its own. Without this there is no dough,
which means no bread, no buns and no sandwiches.

**The cooking** is not a menu. `sp_craftable_recipes()` runs /tg/'s own `check_contents` against
everything within reach and returns what would actually work, so what comes out depends on what botany
grew and what cargo delivered. Finished dishes are preferred, but half-made things get crafted too —
a raw calzone goes back on the pile and the oven rung finishes it.

**Serving** is the point of all of it. A dish counts as finished when it took crafting to make, is not
itself an ingredient in one of the prep steps, is not flagged `RAW`, and is not something the oven would
improve — dough, batter and a raw pizza all fail that last one.

That last test is `sp_bakes_into_something()`, and it is not "does it have a bakeable component". Every
food in /tg/ has one: `/obj/item/food/make_bakeable()` gives everything a default bake into a burned
mess. What separates dough from dinner is whether the bake is a *positive* one. Testing for the
component alone classified every sandwich the chef made as an unfinished ingredient, and nothing ever
reached the counter. Being *grillable* is deliberately not disqualifying either — a cheese sandwich can
become a grilled cheese, and an available upgrade does not make something an ingredient.

Dishes go out on the counter with a line on the service channel, and the chef stops once eight are
stacked up uneaten.

`SP_DEBUG_KITCHEN_STOCK` lays a set of ready-made components on the prep table a minute in, so the
cooking and serving half can be watched without first sitting through the whole cutting, mixing and
baking chain.

**Running dry** goes through cargo: when the worktop is not stocked, the chef is carrying nothing, and
there is no fridge, cabinet or pile left in the kitchen with anything in it, the chef
raises a `/datum/supply_pack/organic/food` request through `sp_request_supplies()` and asks cargo for it
over the supply channel. The quartermaster orders it, a technician walks the crate to the kitchen, and
the chef takes it apart again. Six minutes between requests, so one slow shuttle run does not turn into
a queue of crates.

TG issues a chef an apron, a hat and a moustache. The knife, the rolling pin and the bowls are all
things a real kitchen already owns or a character rolls as a family heirloom, so `equip_extra_gear`
hands them over — bowls in particular are the gate, since a great many recipes want one and the
dinnerware vendor charges most of a paycheck each.

### Two things that cost a while to find
**Click delay.** `ClickOn()` silently drops anything that arrives within a decisecond of the last
click. Every SP behaviour before the chef clicked at most once per tick, so this never came up; the
chef needs three clicks to bake something (open the oven, put the tray in, shut the door) and only the
first was landing. `sp_chef_click()` waits out `next_click` first, which is why the chef's machine work
runs in `perform_async()` — it has to be allowed to sleep.

**The oven clock.** Baking only counts while the door is shut, and the default bake is two minutes. A
chef who opened the oven every time they had one more thing to add stopped the clock over and over and
never got bread out. The oven is now loaded in one go and left alone until it is empty again;
`sp_machine_room()` is what enforces that, and it is also why the prep steps carry a batch rather than
a single ingredient.

Uncomment `SP_KITCHEN_DEBUG` in `code/_compile_options.dm` for a running commentary on what the chef
tried and why it did not work, which is how both of those turned up.

### Staffing
The cook is an essential job, so `sp_populate_station()` fills the post before filling out the rest of
the crew. There are seven heads of staff and seven essential jobs, and heads are placed first, so
`SP_AUTOPOPULATE` below 14 will leave departments empty — the dev config ships at 16.

## The bar (`sp_bar.dm`)
Drinks are much easier than food. A cocktail is a chemical reaction rather than a crafting recipe, and
the bar's two dispensers between them hold every base spirit and mixer, so there is no tech tree: pick
a drink, put a glass under the tap, measure the parts in, and the reaction does the rest. What takes
the walking is that a gin and tonic needs gin from one dispenser and tonic from the other, so most
drinks are two trips.

### Making anything, not just the house menu
`GLOB.sp_cocktails` is the house menu — what a bartender pours when nobody has asked for anything. The
rest of the book is worked out at runtime by `sp_drink_catalogue()`: for every drink reaction in the
game, walk the ingredients back until they are all things one of the two taps holds. That comes to
about seventy drinks on MetaStation, and it means anyone — a player or one of the crew — can name a
drink and get it. The walk recurses, because plenty of drinks are made of other drinks: a cuba libre is
a rum and coke with lime in it, and the reactions cascade on their own once it is all in the glass.

Two things keep the catalogue honest, and both were found by pouring the whole book in a unit test:

- **Ambiguity.** Everything goes in one glass and the reagent system fires whatever reaction it can, so
  a recipe that happens to contain vodka and orange juice makes a screwdriver on the way past whatever
  it was meant to be making. `sp_recipe_is_ambiguous()` drops any drink whose ingredients could form
  some *other* drink — reactions on the intended path excepted, since those are the point. This is what
  removed the Banzai-Tī, which turned into three different cocktails at once.
- **Power.** The taps run off a cell, and `sp_dispense_into()` spends it. Pouring seventy drinks back to
  back runs both machines flat, which in testing looked exactly like broken recipes until the test
  started recharging between rounds of pouring.

Orders are matched on the drink's own name, longest match first so a vodka martini is not served as a
martini. Crew who wander into the bar order off the house menu on their own, which is what gives the
place something to do with no players on.

`GLOB.sp_cocktails` entries each carry the reagent they *become* as well as the parts
that go in. That second field is not decoration: the reaction consumes the gin and the tonic to make
the gin and tonic, so a glass that has just been made correctly contains neither, and asking "is it
still short of gin?" answers yes forever. `sp_drink_ready()` asks the question the right way round.
Without it the bartender tops the same glass up until the end of the shift and never serves anything.

The dispenser has no clientless route through its interface, so `sp_dispense_into()` reproduces what
pressing the button does — including spending the cell charge, which is what stops a bartender pouring
out of an unpowered machine. Getting the glass in and out is real clicking: in with the glass in hand,
out with a right-click.

TG gives a bartender a bowtie, sunglasses and a box of beanbag shells, and the station has no drinking
glasses on it anywhere, so `equip_extra_gear` hands over two boxes and they buy more from the kitchen's
dinnerware vendor when those run out.

## Medbay (`sp_medical.dm`)

Medical staff see anybody hurt who has come into medbay, anybody hurt they can see from wherever they
are, and any player who walks into medbay and has not been scanned in the last ten minutes. Somebody down
comes first, then the worst hurt, then the nearest. Two AI medics never take the same patient.

### Looking a patient over
The medic walks up and runs a health analyzer over them, which the patient sees happen. Then
`sp_triage()` decides:

- **Nothing wrong** — "clean bill of health", and on their way.
- **Serious** — in crit, 50+ brute and burn, or 30+ toxin and suffocation (no medkit touches either) — and
  a cryo tube is ready: into the tube.
- **Everything else**, including serious cases when no tube is ready: the medkit.

The medic reads the scan back in plain words ("25 brute, mostly your left arm. Hold still, I'll patch you
up.") and asks an AI patient to hold still (`sp_hold_still`), which puts `sp_crew_patient` in charge of
their tree until the medic is done.

### Treating, a limb at a time
`sp_pick_treatment()` takes the worst limb it can do anything for and the best thing the medic carries for
it, judged by the stack itself (`try_heal_checks`): damage it heals, bleeding it stops, a burn it dresses,
skin it can reach through clothing. Sutures before bruise packs for brute, mesh before ointment for burns.
Gauze is left out — it dresses wounds and heals nothing. Libital and aiuri patches are the fallback, and
go on through clothing a suture cannot.

Two things the old medic got wrong, both found by reading TG's stack code:

- **It always aimed at the chest.** A medkit heals wherever the user is aiming (`zone_selected`), and
  nothing set it for AI crew, so a patient with a cut arm and an unhurt chest got nothing at all. The
  medic now aims at the limb first.
- **Mesh comes sealed.** A full stack from a medkit is still in its packet and refuses to heal until it
  is opened. The medic tears it open (clicks it in hand) before using it.

Sutures and mesh keep going across the body by themselves once started, so one round often does the lot;
the medic waits for their hands to be free before looking again. A patient nothing will help is left
alone for three minutes, and so is one the medic has spent ninety seconds failing to reach.

### Cryo
On MetaStation the cryo room starts the shift not working at all:

- **The gas loop is empty.** Both anesthetic canisters sit on their connector ports unconnected, and a
  tube with under 5 mol of gas turns off and throws its patient straight back out ("Insufficient Gas").
- **The freezer is off**, set to room temperature. Cryoxadone only heals below 273 K.
- **No tube has a beaker.** Four 30u cryoxadone beakers sit on the glass table.

`sp_medical_cryo_setup` does it the way a doctor would: fetch the medical wrench off the table and wrench
a canister onto its port, alt-click the freezer until it reads its coldest (alt-click steps room
temperature → hottest → coldest, so a fresh one takes two), ctrl-click it on, then carry a beaker to each
tube. It announces on the medical channel once everything is done. A tube only uses about 0.04u of
cryoxadone every two seconds, so one beaker lasts roughly 25 minutes of treatment.

Putting somebody in is the ordinary route too: the medic pulls the patient over, alt-clicks the tube open,
drags them onto its tile and alt-clicks it shut. The tube switches itself on once it has an occupant, lets
them out when they are mended, and says so on the medical channel. TG's drag-and-drop only works for a
patient who is incapacitated, so that is used only for somebody out cold who cannot be dragged onto the tile.
The anesthetic mix puts the occupant to sleep, which doubles cryoxadone's effect.

`sp_crew_patient` also stops an AI patient climbing back out. TG's `escape_captivity` subtree treats a
cryo tube as a box to break out of and an operating table as restraints.

### Surgery
Doctors and the CMO operate; paramedics, chemists and the rest do not. Triage sends a patient to the table
for a dislocated or broken bone, and for a serious case when no cryo tube is ready — but only when the
surgeon carries every tool the whole operation needs, so nobody is left cut open halfway.

This build has TG's reworked surgery: no surgery datum, just one operation per click, with each limb's
skin, vessels and bones recorded as flags on the limb. That suits an AI well. `sp_next_operation()` reads
the patient and returns the one next step, so an operation that is interrupted just carries on:

- **Dislocation** — a bonesetter puts it back, no cutting.
- **Hairline fracture** — incise, repair (bonesetter, bone gel or surgical tape), close.
- **Compound fracture** — the wound has already cut the skin: retract, clamp, reset, repair, close.
- **Serious brute and burn** — incise the chest and tend wounds, which loops until that damage is gone.
- **Anything left open** is closed with the cautery before the patient is let up, whatever went wrong.

The patient is strapped to the operating table by the same drag a player uses, which lays them down and
readies every limb (TG's `free_operation`), so no drapes are needed. TG only straps down somebody standing
beside the table, and a patient in tow trails a tile behind the surgeon, so they are stepped up alongside
it first (`sp_bring_alongside`). The first live round failed at exactly that point, twice. The unit test
now starts the patient two tiles from the table.

A surgeon shown a fracture without a bonesetter on them says so, goes to fetch their tools off a theatre
tray and comes back. Anyone else in medical leaves a patient whose only problem is a bone to the surgeons. A jumpsuit is rolled down off the
chest and arms; anything else over the site comes off and goes back on afterwards. Nothing hanging off
the jumpsuit — ID, belt, pockets — is dropped with it.

TG picks the operation off a radial menu whenever more than one fits the tool, and a mob with no client
never gets a menu, so `sp_perform_operation()` finds the operation it wants among those on offer and
starts it the way the menu would. A doctor's medkit has the scalpel, hemostat and cautery;
`sp_medical_surgical_kit` fetches the retractor, bonesetter and bone gel off a theatre surgery tray.

The doctor walks to a tile the tray can be reached from (`sp_reach_spot`), not to "within a tile" of it.
JPS will not end a walk on a diagonal whose two corners are both blocked, though an arm reaches across a
table there, and both trays in MetaStation's theatre sit in a corner between a table and the operating
table. In the second live round a doctor set off for them eight times in fifteen minutes and never arrived,
while the CMO, using the aft room's tray, operated.

Medics with a patient, and a chemist with an order in hand, do not stop to answer chatter
(`busy_with_work()`). A reply outranks the job subtrees and aborts them. An async job such as a brew or an
operation keeps running after the abort while the tree starts it over, so it can end up running twice. In
the third live round the CMO stopped walking a patient to the table to answer a doctor's idle question.

### Restocking
A medic carrying fewer than eight uses of treatment (stack charges plus patches) goes looking for more,
in the order that costs least:

- **A locker or crate in sight** is opened and emptied of stacks, patches and medkits, four things at a
  time. One that has been picked is left for five minutes, whether or not the walk there worked. The
  crate cargo delivers for medbay is found in sight or not: the request keeps hold of it, and it is
  usually left just outside medbay's doors, where a technician's ID stops (`sp_delivered_crates()`).
- **Supplies left for them by name**, botany's burn cream usually, are fetched from wherever the courier
  could put them down, in sight or not (`sp_pick_up_left_supplies()`).
- **Cargo**, at most every ten minutes: a medical supplies crate, through the same request queue the
  rest of the station uses, so the quartermaster orders it and a technician hauls it to medbay. It is
  addressed to the medbay lobby (`sp_medbay_delivery_area()`) rather than wherever the medic is: the
  first medic to ask with the roaming in place asked from the fitness room, and got the crate there.
- **Botany**, at most every ten minutes: aloe, which the botanist microwaves into the burn cream they
  use before bringing it over.

Nobody asks twice: a medic stays quiet while a medical crate is already on order, or while a botanist is
already working on medbay's aloe (`sp_supplies_on_order()`, `sp_plant_requested()`). In the first
restocking round both medics ran dry together and both asked cargo, then both asked botany, ten seconds
apart.

The tally counts `med.restocked`, `med.restock_asked` and `med.botany_asked`.

### Patients
**Seen out.** Medics drag the badly hurt through doors only staff can open, into the cryo tubes and onto
the operating table, and nothing let them out again: a quartermaster who came out of cryo at full health
stood in the cryo room for the rest of the round, unable to walk back to their console, and cargo placed
no orders. A patient let go inside medbay is seen out (`sp_see_out()`): for three minutes their route may
go through medbay's doors, and a medbay door they walk into opens for them as if the desk had buzzed them
through (`sp_buzz_through()`, tally `crew.buzzed_through`). Only medbay's own doors, never a bolted one.

Crew with minor injuries and nothing better to do (`sp_crew_checkup`) walk to medbay when a medic is on
duty, say so, and wait up to two minutes to be seen. The badly hurt do the same from `sp_crew_safety`
straight away. Both now wait until they are treated. The old fixed fifteen-second wait sent a patient back
to their own department every time the safety subtree's cooldown ran.

Patients head for the medbay lobby. The rest of medbay is behind doors only medical staff can open, and
JPS will not path anyone through a door they cannot open. In the first live round, patients picked a spot
on the treatment floor, failed to path there and went back to work. The cut arm and the burned leg never
arrived at all. The medic comes to them in the lobby and takes them through.

## Chemistry (`sp_chemistry.dm`)

The chemist keeps medbay stocked, starting from the basics:

- **Cryoxadone for the tubes** comes first. When the cryo tubes and the cryo room hold under 40u between
  them, the chemist brews a beaker and sets it on the table beside the tubes. The medics' own cryo setup
  loads it when a tube runs dry.
- **Libital and aiuri patches**, the brute and burn patches the medics fall back on, are kept at four of
  each in the chemistry fridge, which medbay reaches into through the wall.

### Why a medicine is planned in stages
A cocktail pours in one go. A medicine cannot. The reactions here run over time and they compete. Libital
is phenol, oxygen and nitrogen. Phenol is water, chlorine and oil, and oil is fuel, carbon and hydrogen.
Pour all of it in together and the hydrogen finds the nitrogen and makes ammonia instead.

`sp_plan_brew()` walks /tg/'s own recipes back to what the chemistry dispenser pours and lays the medicine
out as stages. Each stage adds one reaction's ingredients and lets it finish before the next goes in:

- **Libital:** oil, then phenol, then libital.
- **Aiuri:** ammonia, then aiuri.
- **Cryoxadone:** oil, acetone, mutagen, then cryoxadone.

Two more rules:

- **Nothing else may react in the beaker.** Every stage is checked against every reaction in the game, and a
  stage whose contents would also satisfy some other reaction is refused. The dispenser pours the makings
  of smoke powder and thermite, and a plan that could make either is not one to follow.
- **Whole units only.** The dispenser pours whole units, so the batch is scaled until every addition is a
  whole number (27u of libital is exactly 1u of carbon at the bottom of the tree), then as far as the
  beaker holds.

### Brewing
The chemist works from a bench tile with the dispenser, a heater and a ChemMaster all in reach.
MetaStation builds all three of its benches this way, with a chemist spawn on the standing tile. For each
stage the beaker goes into the dispenser for the additions, then into the heater:

- **Temperature.** The heater holds room temperature when the reaction runs well there, or heats it as
  close to its best as it can with a margin under the point where it overheats. Aiuri is at its best at
  300 K and flashes and bangs at 315 K, so the margin matters.
- **pH.** The heater's buffers keep the pH in range a unit at a time. Libital sours by six and a half pH as
  it forms, and every step made in the acid comes out less pure than the last.

The pH is set before the last ingredient goes in, then held during the reaction. Setting it first is what
counts: aiuri is done in about a second and a half, so a batch that starts at pH 3.6 is over before any
buffer lands. The first test brew of it came out 38% pure.

The unit test brews all three through real machines:

| Medicine | Batch | Purity | Buffer used |
|---|---|---|---|
| Libital | 27u | 98% | about 7u |
| Aiuri | 48u | 100% | about 3u |
| Cryoxadone | 27u | 97% | about 6u |

The heater holds twenty units of each buffer, so the chemist brews in a standard beaker rather than a large
one.

### Keeping the heater's buffers up
Every brew spends buffer. When the bench's heater is under twelve units of either kind, the chemist's next
order is a batch of that buffer (`sp_chem_buffer_wanted`), brewed from the dispenser like any medicine and
drawn into the heater's store the way its draw button does it. Whatever is left of the batch goes down the
ChemMaster. A standard beaker makes 50u of either buffer, basic in two stages (ammonia first) and acidic in
one, and the heater takes all of it; it keeps up to 100u of each.

The second live round showed why this is needed. The chemist brewed libital three times running, each
batch taking about seven units of basic buffer. The aiuri after that had two tenths of a unit left for a
pre-buffer that needs three, and it came out 43% pure. In the unit test, where each brew gets a fresh
heater, the same aiuri is 100%.

A second bug was behind the first. Stock was counted in the fridge only, so patches the chemist was carrying
did not count, and a delivery run that worked still locked a twenty-second pause before the next. Carried
medicine now counts as delivered, and the pause only follows a failed delivery.

Patches come off the ChemMaster, which is driven in code because its print button stops to ask for a name
through a tgui prompt that a mob with no client never answers. Whatever else was in the beaker goes down the
ChemMaster's drain. The chemist is given a beaker and a large beaker to brew in; TG hands them only a dropper.

## Idle curiosity (`sp_curiosity.dm`)
What a crew member does when they have nothing to do, shared by every job because it is character
rather than work. It sits below the job subtrees and above the department wander, so it never competes
with actual work — and above `sp_department_wander` so it beats pacing the same room.

- **Roaming.** Every five minutes or so they take a trip somewhere else on the station — a hallway, the
  bar, the dorms, maintenance — stand about for twenty seconds, and drift back when the department
  wander next picks a turf at home.
- **Rummaging.** A shut locker, crate or box in *sight* (`oview`, so only what they could actually have
  noticed) that is unlocked or opens to their ID gets opened, looked through, and shut again. Each
  character rolls four tastes from `GLOB.sp_interest_pool` at spawn, so one has a weakness for hats and
  another walks off with every screwdriver they find, and they are consistent about it all shift. They
  take at most two things and leave the container as they found it. Searched containers are left alone
  for ten minutes. What to take is chosen *before* the lid comes up: TG's closets tip their whole
  contents onto the floor as they open, and reading the contents afterwards found an empty box, so
  until this was caught the crew opened lockers all shift and took nothing (`sp_rummage_container()`).
  A locker they had to unlock is locked again behind them (`sp_relock()`): a research director left
  their own unlocked, and the next scientist to wander past helped themselves to a bio hood.
- **Pocketing.** Anything lying on the *floor* that matches their tastes is picked up in passing, on the
  same cooldown as rummaging, so it is the odd find rather than a sweep. Only the floor: what is on a
  table or a rack was put there by somebody, and the chef's ingredients, the chemist's patches and a
  beaker of cryoxadone waiting for a tube are not finds. Nor is the floor of hydroponics or the kitchen,
  where the botanist's harvest lands before it is gathered and the chef stocks up. Something they have
  decided about is left alone for ten minutes.
- **Trying doors.** Every few minutes they walk up to a door they have no access to and try it. The
  door refuses — that is the whole point — and they grumble about it and move on. A door found locked
  is left alone for fifteen minutes.

### Groundwork for greytide and antagonists
The three decisions that separate a nosy crew member from a greytider are all overridable on
`/datum/ai_controller/sp_crew`:

- `wants_item(thing)` — ordinary crew take what matches their own tastes and nothing on
  `GLOB.sp_interest_blacklist` (IDs, guns, organs). An antagonist wants rather more.
- `may_rummage()` / `may_try_doors()` — whether to bother at all.
- `on_door_denied(door)` — base crew complain out loud and walk away. This is where prying, welding or
  hacking goes.

Ordinary crew also shut lockers behind them, which a greytider will not: a corridor of hanging-open
lockers is a tell, and skipping that one line is most of the visual difference.

## Crime and witnesses (`sp_crime.dm`)
The greytide's malicious streak and the antagonists ask the same two questions before they do anything
dodgy: who can see me, and what happens if they do? One place answers them.

- `sp_witnesses(culprit)` — everyone awake, sighted and on their feet who can see the culprit.
- `sp_crime_witnesses(culprit)` — the ones who would *tell*: any player, and AI crew whose
  `reports_crimes()` is true. Assistants never grass, and a crew member running a scheme of their own
  (`BB_SP_SCHEME` set) keeps their head down.
- `sp_crime_seen(culprit, crime, description, where)` — rolls each would-tell witness; the first to
  notice calls it out (`sp_call_out_crime`): a shout at the culprit ("Hey! Put that back!"), a hit to
  their standing, and, with a headset, a report to security naming a **suspect and a place** rather than
  an attacker. Crimes are `SP_CRIME_THEFT`, `_VANDALISM`, `_TRESPASS`; the incident record carries
  `SP_INCIDENT_SUSPECT` and `SP_INCIDENT_CRIME` so a suspect with no attacker can route to *investigate*
  rather than *baton*.

**What security does about it.** A report naming an attacker is unchanged: baton, cuffs, "area secure". A
report naming a *suspect* and no attacker goes to `sp_security_confront`, which ranks directly below the
violent response and above everything else an officer does. They walk over and have a word — the line
chosen by the crime ("That is not yours. Hand it over.") — think less of them for it, and write it up
(`sp_file_crime_record()`, tally `sec.confronted` and `sec.recorded`). One note per report: every officer
on the channel hears the same callout, and the first to reach the suspect files it, keyed by who, what and
when (`GLOB.sp_filed_incidents`); the others find it filed and leave them be. Before that, a thief seen
hacking one door had three vandalism entries and an arrest called inside a minute.

The record is the memory, and the ladder is a word, then a word and a note, then an arrest. This fork has
no "suspected" status between None and Arrest, and flagging Arrest puts every secbot on the station onto
somebody over a light tube, so the wanted status is left alone until the record itself shows a pattern.
Past `SP_CRIMES_BEFORE_ARREST` prior crimes the officer calls it in, `sp_mark_for_arrest()` sets
`WANTED_ARREST`, and the suspect becomes an ordinary target for the response above (tally
`sec.arrest_ordered`). Anyone who swings at the officer escalates themselves: the security controller's
`on_attacked` already makes an attacker of them.

Seen in a round at last: `filed Vandalism against Calvin Stern (1 on record)` through to `(4 on record)`,
then `had a word with Calvin Stern about vandalism in Aft Primary Hallway`, then `called an arrest on Calvin
Stern (4 crimes on record)` -- `sec.confronted=1 sec.recorded=4 sec.arrest_ordered=1`. The ladder itself works
end to end. What happens *after* the arrest does not yet, and the two shooting guards above are the reason:
the officer emptied his disabler into a fleeing chef without downing him, so nobody was ever cuffed and the
cell was never reached.

## Command (`ai/sp_hos_behaviors.dm`)
The head of security is the only member of the department who gives orders rather than only taking them, and
has a controller of their own for it. Everyone else in security -- officers, the warden, the detective --
shares `/datum/ai_controller/sp_crew/security`, because `sp_controller_for_job()` maps by department; the head
of security is tested before that, the way the chemist is tested before medical.

**Orders ride the same rails as crime reports.** `sp_issue_order()` writes the order onto the issuer's own
blackboard (`BB_SP_LAST_ORDER`) and *then* says it aloud on the security channel, and `on_pre_hear` reads it
off the speaker at the moment it hears them. Nothing is broadcast to a roster, so an officer out of radio
contact genuinely misses it and a head of security with no headset gives no orders at all. One order per
utterance, because a second would overwrite the first before anybody had read it.

**The alert ladder has no yellow.** This fork is green, blue, red, delta, so heightened-but-not-lethal is blue.
Reports naming an attacker are counted (`BB_SP_VIOLENCE_SEEN`); blue comes after `SP_ALERT_BLUE_AFTER` and red
after `SP_ALERT_RED_AFTER`. Going red is also where lethal force is authorised -- deliberately not at the
briefing, so two orders are never spoken in one breath.

**Briefings.** `sp_hos_call_meeting` names a spot and stands on it; whoever heard walks over and waits there
(`sp_security_meeting`, ranked below an active attacker and above idling). `sp_hos_brief` says one thing per
meeting: arm, under red, or stand down otherwise.

Seen in a round: `Hayden Ann ordered meeting`, two officers logging `took meeting from Hayden Ann`, then
`ordered stand_down` -- `sec.meeting_called=1 sec.meeting_attended=3 sec.briefed=1 sec.order_heard=4`. Three
attendees because the head of security stands on their own spot; four orders heard because two officers each
took two. Arming stayed empty, which is what a green shift should look like.

**Arming is bounded by who holds the keys.** The access rules make this ladder, not a designer picking one:

- *Spawn* -- a disabler in the suit slot, handcuffs, a flash. No baton, which is why `sp_equip_item/baton` had
  been failing since the fork began and officers brawled bare-handed.
- *Their own locker* -- `ACCESS_BRIG`, which officers carry. It holds `/obj/item/storage/belt/security/full`,
  and the baton is in that belt. `sp_find_arm_locker` picks the nearest one it has confirmed holds a belt, and
  clears the order outright if the officer already has a baton anywhere in their contents, which is what makes
  the behaviour stop rather than loop.
- *The armoury* -- `ACCESS_ARMORY`, on exactly two trims in the game: the head of security and the warden. No
  officer can open it, so nothing sends them there. The warden keeps it (see "The warden" below): open at
  red, and locked again while the shift is quiet.

**Shooting.** Officers have carried a disabler in their suit slot since the fork began and never fired it,
because `sp_attack_target` tests `Adjacent()` before it swings. That test is the leaf's own, not a limit of
the interaction layer: `ai_interact()` only checks both parties exist, then calls `ClickOn()`, and a gun
clicked at something across the room fires at it. So `sp_shoot_target` is a sibling of the melee leaf rather
than new machinery, and the respond tree now runs secured, then incapacitated, then *shoot*, then close and
swing. Shooting until somebody goes down and then cuffing them is how the arrest loop was always meant to
work. With no gun, no line of sight, or a target out of range, the branch fails and the old baton path runs
exactly as before.

Two guards on that leaf were both bought with a round. **It will not fire through anybody**: TG's own ranged
attack checks this and I skipped it as apparatus I did not need, whereupon a briefing gathered the department
onto one spot and an officer shot the head of security in the back on his way to a monkey. She batoned him,
`on_attacked` made an attacker of her, and he downed and cuffed his own commanding officer -- who then spent
the round in `escape_captivity`, which outranks `sp_hos_command`, so she never reached a single command
decision and the alert never rose. One missing guard took out the entire escalation path.

**And an empty gun is not a gun.** A disabler holds twenty shots (`e_cost = LASER_SHOTS(20, ...)`). An officer
who spent them kept pulling the trigger on nothing -- the leaf went on succeeding, so the selector never fell
through -- and then beat a fleeing chef across four rooms with the dead weapon, because `sp_equip_item/baton`
had no baton to find. `can_shoot()` now fails the leaf instead, which hands the problem to the melee branch;
that branch is only any good once the officer has fetched their belt, which today needs an arming order.

`sp_take_arm_kit` equips nothing: the belt goes in the pack, and `sp_equip_item` finds the baton inside it
because `get_all_contents_type()` walks into containers.

### Fetching kit rather than being handed it

`kit_wanted()` on the controller says what a job ought to be carrying and was not handed at spawn, best
first. `TryPossessPawn` raises the same blackboard key an arming order does when that list is non-empty, so
one subtree serves both a roundstart kit and a red alert, and the pick leaf ends it once there is nothing
left worth fetching. Security is the first through: officers go to their own locker for the belt, which is
where the baton lives.

It is three mechanisms, not one, and which a department gets is decided by where its kit actually is:

- **A locker** -- security (`ACCESS_BRIG`, eleven on MetaStation), botany (`ACCESS_HYDROPONICS`, three),
  chemistry (the medicine closet, `ACCESS_MEDICAL`, three).
- **A vendor** -- the kitchen. The knife and rolling pin are stocked by the dinnerware vendor and exist in no
  locker at all. Different code, though SP already drives that vendor for the bartender.
- **Keep handing it over** -- the botanist's watering can exists in no locker, no vendor and no outfit; it is
  a Family Heirloom quirk and a mail reward, neither of which a clientless crew member will ever see.
  Engineering keeps everything, because what it is handed is not kit but station-wide ID access, without
  which JPS will not path an engineer through an airlock to a breach.

**Check before removing a handout.** Four times while working this out a search returned nothing and I read
it as "the item does not exist": the rolling pin (vendor stock is declared `typepath = count`, which a search
for `new /obj/item/...` cannot match), the map (map files place *containers*; contents appear at runtime from
`PopulateContents`), beakers (they come in boxes), and the watering can (found in a list that turned out to be
quirk heirlooms). Three of those were wrong. Removing a handout on the strength of one is how a department
stops working for good -- a botanist sent after a watering can that no locker holds simply never waters
anything again.

**A closed closet is empty.** `PopulateContents()` runs from `dump_contents()` the first time a closet is
opened, not at `Initialize` -- only `populate_contents_immediate()` puts anything inside before that. So
`get_all_contents_type()` on an unopened locker returns nothing, and the check meant to stop officers walking
to a locker with no belt in it rejected all six correct belt lockers on MetaStation instead, and sent nobody
anywhere. `sp_find_arm_locker` now only trusts the contents of a closet somebody has already opened
(`contents_initialized`); an unopened one is worth the walk, and the take leaf fails harmlessly if it turns
out to be bare.

**And opening one empties it onto the floor.** `dump_contents()` populates the closet and then moves every
item to `drop_location()`, so a moment after an officer opens their locker the belt is on the turf beside
them rather than inside the thing they just opened. A leaf that opens a container and then searches *it* will
find nothing, every time; `sp_reachable_item()` looks at what the pawn carries and then at `range(1, pawn)`,
which is why the antagonist's theft leaf uses it and why the kit leaf now does too.

**Which is why `kit_wanted()` names a locker type, not just an item.** Because an unopened closet cannot be
searched, a finder that accepts any unopened closet has no notion of where a thing lives, and the first round
with fetching working showed what that costs: an officer spent five minutes walking to a *pajama wardrobe in
the Dormitories* to look for a security belt, opened it, found nothing, and would have gone on to the next
wrong closet. The rule now is that an unopened closet is taken on its type and an opened one on its contents
-- which also, neatly, is what lets an officer draw an energy gun from an armoury the head of security has
just unlocked, since that closet's contents are known by then.

**And the trip has to be sticky.** With the right lockers finally being chosen, only one officer in three came
back with anything. None of them failed at a locker -- `opened ... but found no ...` never appeared once --
they simply never arrived. The pick leaf re-runs whenever the sequence restarts, which a briefing or an
incident causes constantly, and it chose the *nearest* locker each time: so an officer pulled away mid-journey
retargeted from wherever he now stood. One walked between three security posts in five minutes and reached
none of them. The officer who succeeded was simply the one nobody interrupted. Keeping the existing target
while it is still a plausible source fixes it without reordering the tree, which is right -- a briefing should
outrank fetching a belt; losing the journey every time you are called away should not.

**And the pairing has to name the exact subtype.** MetaStation carries `secure_closet/security` and its
`/cargo`, `/engine`, `/med` and `/science` variants at the departmental posts, plus six `/sec` in the locker
room -- and only `/sec` adds `/obj/item/storage/belt/security/full`. The rest inherit the parent's vest,
helmet, HUD and seclite and no belt at all. Pairing the item with the *family* meant `istype()` matched every
one of them, so an officer walked to Security Post - Medbay, opened the locker, and found nothing he wanted:
`opened security officer's locker but found no /obj/item/storage/belt/security to take`. A type pairing is
only as good as its narrowest correct type.

**And then the answer was that they were simply walking.** With the trip sticky and the right subtype named,
a progress line every thirty seconds finally showed what three rounds of silence had hidden: `still 16 tiles
from security officer's locker`, and fourteen seconds later, `drew security belt`. One officer set off at
06:49:02 and arrived at 06:54:50 -- nearly six minutes for a single locker trip across MetaStation, with
briefings and incidents interrupting throughout. Nothing was broken by then; the rounds had been ending
first. Three officers, three belts, once the round was long enough to contain the walk. Worth remembering
before reading a low count as a fault: check the denominator, and check the clock.

**The armoury rung was aimed at furniture this map has not got.** `sp_hos_find_armoury` looked for
`armory1`, `armory2`, `armory3` and `tac` closets; MetaStation has none of them. It has an armoury *room*
(31 tiles of `/area/station/security/armory`) but the weapons are elsewhere: parsing the map's key blocks
puts all four `/obj/item/gun/energy/laser` either on the same tile as `secure_closet/warden` -- and so inside
it, since a closed closet swallows what sits on its turf -- or on a rack in `/area/station/security/range`.
So the search correctly found nothing for seven rounds, and every explanation offered for that silence
(timing, thrashing, the rung never being reached) was wrong about an assumption nobody had checked.

The warden's locker is now in the target list: `ACCESS_ARMORY`, holding a laser, a full security belt,
zipties and flashbangs. Once the head of security opens it its contents are known, which the kit finder's
"opened closet" branch already handles, so the rung needed a corrected target rather than new machinery.

**And there is no energy gun on this map at all**, which matters twice over. The red-alert extension asked
for an `e_gun` and could never have got one; it now asks for a laser. And `sp_set_fire_mode` is inert here:
a disabler and a laser each carry one casing type, so there is no mode to switch between. It earns its place
only on a map or a round where an actual energy gun turns up, and is kept for that rather than deleted.

The armoury finder had the same thrashing fault and it went unnoticed for six rounds, because the rung that
depends on it had never once fired. What exposed it was the *officer* side working: with red alert up and an
arming order given, an officer reported `no locker they can open holds /obj/item/gun/energy/e_gun` -- exactly
right, since the armoury was still locked and the head of security had never walked over to open it. A stage
that reports itself accurately turned out to be the thing that found the bug in a different stage entirely.

## The cell (`sp_crime.dm`, the jail branch of `sp_security_respond`)
Cuffing somebody used to be the end of it: the officer said "area secure" and walked off. A cuffed prisoner
with something on their record now gets walked to a cell.

**The sentence is read off the record.** `sp_sentence_time()` gives two minutes for each crime already written
down, capped at ten. Somebody with no record serves nothing, which is not a special case: the ladder in
`sp_confront_suspect()` is what puts crimes on a record at all, so anyone who has reached an arrest already
has something to measure. The cap earns its keep -- the brig timer's own `set_timer()` clamps at `MAX_TIMER`
(15 minutes) without a word, and a sentence the machine quietly shortened would read as a bug in the ladder
rather than in the cap. `sp_sentence_escalates` pins that relationship so neither number can drift into it.

**Finding a cell is the awkward half.** A `door_timer` is wall-mounted and collects its doors, flashers and
closets by a shared `id` anywhere within `urange(20)`, which says nothing at all about which side of a door is
inside; areas are no help either, since several cells share `/area/station/security/brig`. The door and the
locker between them do. A brig windoor blocks the edge its `dir` faces, so its own tile and the tile past that
edge are the two sides, and the cell is the side the linked brig locker stands on (`sp_cell_doorway()`). The
first version sent prisoners onto the locker's own tile, which a closed locker makes solid, and jailed nobody.
`sp_free_cell()` skips a cell without a clear doorway. All three MetaStation cells have one: checked against
the map file, each door sits on the corridor tile facing south, with the cell tile beyond it.

**The walk.** `sp_find_cell` picks the cell (and keeps the one already picked, since it re-runs whenever the
escort starts over) and keeps the prisoner in `BB_SP_PRISONER`, not in the incident key a fresh report would
overwrite; it refuses a corpse. `sp_take_hold` then takes hold of them beside them -- `start_pulling`, and
`sp_hold_still()`, which has purchase only on AI crew, so a player walks off and the escort copes instead of
assuming compliance. TG breaks a pull whenever the one pulled cannot follow, and the escort used to walk on to the
cell alone and give up there: the first warden round read "no longer had hold of Rylie Powell, 9 tiles off". The
walk to the cell (`move_to_target/sp_reported/sp_escort`) now turns round the moment the hold is lost, goes back
for the prisoner, takes hold again and carries on -- inside the one leaf, because a walk that simply failed fell
through to "Situation handled" instead. The walk takes no diagonal steps either
(`/datum/ai_movement/jps/sp_crew/escort`): a pulled prisoner is moved into the tile the officer just left, and
past a wall corner that is a diagonal move, which TG refuses when a corner is dense, so the pull broke at every
corner -- four times in thirty seconds along the brig's front corridor in one round. A hold lost and taken again
on the spot costs nothing; somebody who had to be gone back for `SP_ESCORT_MAX_RETAKES` times is let go of, wanted
still (`sec.retook_hold`). The officer walks onto the inside tile, which leaves the prisoner they are pulling on
the outside one, and steps back out. TG lets a puller swap places with whoever they are pulling
(`can_mobswap_with()`), but not shove a restrained person past the one pulling them, and that shove is what
the first version tried. The swap leaves the officer outside and the prisoner in, `timer_start()` shuts the
door between them, and the record reads Incarcerated. Every way the escort can fail lets go of the prisoner
(`sp_abandon_escort()`), and the incident is closed only if it is still about this prisoner.

Three things the first cut of this could not do, now handled: a prisoner lying down is not dense, so there is
nobody to swap with, and they are dragged the last step instead (`sp_swap_into_cell()`); a cell door that would
shut itself mid-swap is held open until the handover is done (`sp_open_cell_doors()`, with `timer_start()`
closing them for good afterwards); and a report arriving mid-walk no longer pulls the officer away, because the
branch is held by the prisoner rather than by the incident key. The escort was seen through to the cell on
2026-09-21 (see Known limitations); an escort that gives up now says why in the log, at the cell and before
it, because one that stops with "Situation handled" and nothing else took a whole round to read.

A cell another officer is already walking somebody to is not free either (`sp_cell_claimed()`): the timer only
starts at the door, and two escorts a few seconds apart once put two prisoners in Cell 1.

## Searches and confiscation (`sp_search.dm`, `ai/sp_search_behaviors.dm`)
An arrest used to leave the thief with the loot: the officer cuffed them, walked them to a cell, and whatever
they had taken sat in their bag for the sentence and walked out with them. Now they are searched, and a thief is
asked for it before it ever gets that far.

**What is taken** (`sp_is_loot()`): the thing a witness saw them take -- a theft report now carries the item
itself (`SP_INCIDENT_ITEM`), so the officer can ask for it back by name; anything TG counts as contraband
(`is_contraband()`); a gun or a baton on somebody who is neither security nor command; and anything off TG's
steal catalogue that is another job's to carry -- the captain keeps their medal, and a cook found with it has
some explaining to do (`sp_is_somebody_elses()`, by the catalogue's `item_owner` and `excludefromjob`). Never
the ID on their chest, never the headset, never what they cannot take off.

**Asked first.** At the word stage, a thief still carrying what they were reported taking is told to hand it over
(`sp_confront_suspect`, async now for the wait). Crew with nothing to hide do, grumbling; a schemer never does
(`sp_hands_over()`), and a player who has not given it back in four seconds is treated the same way: "Have it your
way," and it is taken. The search itself (`sp_search_person()`) is a three-second pat-down that moves everything on
the list into the officer's bag. Somebody who walks off mid-demand keeps it for now, and the record has the crime.

**At the arrest** everybody is patted down once, between the cuffs and the walk (`sp_search_prisoner`, first in
the escort sequence; `BB_SP_SEARCHED` stops it happening twice). It always succeeds: there being nothing to take is
no reason to leave anybody on the floor.

**Where it goes.** What is taken is evidence (`BB_SP_EVIDENCE`), and evidence goes to the brig's evidence closet
(`ACCESS_ARMORY` or `ACCESS_DETECTIVE`). On this TG the officer's own trim carries `ACCESS_DETECTIVE`, so in
practice every officer files it themselves, and did in all six rounds. `sp_evidence_home()` still covers whoever
cannot: they hand it to the warden -- or, without one, the head of security -- and only once that walk has come
to nothing `SP_EVIDENCE_MAX_TRIES` times, or with nobody to hand it to, lock it in a security locker instead. Filing (`sp_file_evidence`) unlocks, opens, drops the items on the closet's tile, shuts it
(a closet sweeps its tile in as it shuts) and locks it again; a handover puts the items in the keeper's bag and the
same key on their blackboard, so the warden files them in turn. Carrying evidence counts as duty. The tally counts
`sec.searched`, `sec.confiscated`, `sec.handed_over`, `sec.evidence_handed` and `sec.evidence_filed`, and
`SP_DEBUG_ARREST` now slips a baton into the culprit's bag so a debug arrest has something to find.

## The warden (`ai/sp_warden_behaviors.dm`)
The one member of security who does not patrol. The warden's wander areas are the brig, their office, the holding
cell, the evidence room and the security office, and a report from anywhere else on the station is left to the
officers (`on_heard_incident()` and `on_heard_distress()` answer only to `/area/station/security`). Their belt comes
out of their own locker (`kit_wanted()`), which on MetaStation is also the armoury.

**The cells.** `sp_jail_target()` now notes who went into which cell and until when
(`SSspacestation_sp.prisoners`), and the warden looks the list over every few seconds (`sp_warden_check_cells`).
A timer that has run out with the record still reading Incarcerated is a walk to the cell door, a word -- "Time's
up. Out you go, and stay out of trouble." -- and the record cleared (`warden.released`). TG's own timer opens the
door and unlocks the brig locker; what nobody did before was clear the record, or shut the cell again -- a cell
door does not shut itself, so a used cell stood open for the rest of the shift. An open, empty cell is a second
walk over to shut it (`warden.cell_reset`). A prisoner out of their cell with time left is an escape: put straight back
on the arrest list, called in on the security channel, and the cell freed for the next one (`warden.escape`).
Whether somebody is in a cell is read off the doorway the escort already works out (`sp_in_cell()`: past the
door on the inside, and near it).

**The armoury.** The warden holds the same keys as the head of security and runs the same leaves: at red they
unlock it for the officers to draw from. On any shift short of red, an armoury locker left unlocked -- their own,
after the belt comes out of it -- is shut and locked again (`sp_warden_find_open_armoury`,
`sp_warden_secure_locker`, `warden.armoury_locked`). The alert only ever goes up, so once a shift is red it stays
open.

**Evidence** handed to them is filed through the same subtree the officers run. The warden is one of the
essential jobs now, so an auto-populated station always has one.

## Combat: creatures, and standing your ground (`sp_combat.dm`, `ai/sp_combat_behaviors.dm`)
The crew's defence and security's response were written for people: an armed crew member is kept at a
distance, an attacker is reported and run from, and an officer stuns, cuffs and walks them to a cell. A station
also gets carp, spiders, xenomorphs and whatever a blob sends, and none of that can be cuffed. Since
2026-11-11 the same behaviours cover both, and the fighting is one subtree everybody shares.

- **What counts as a threat.** `sp_hostile_creature()`: anything alive that is not human, not of the asker's
  faction (so not a pet or a bot), and either a xenomorph or something that can hurt
  (`melee_damage_upper` of at least `SP_CREATURE_MIN_DAMAGE`) whose own AI is going for a person at this
  moment (`BB_CURRENT_TARGET`). That is TG's answer rather than a list of types: a carp that has picked
  somebody is a threat, the head of security's spider asleep by the desk is not, and a creature this module
  has never heard of is covered the day it has an AI. The damage test is there because a mouse keeps the person
  it is running *from* under the same key: the first live round had a mouse called in over the radio and the
  head of security setting an energy gun to lethal for it.
- **Seen.** The look round every crew member makes each second (`sp_scan_threats`, now in security's trees
  too) calls `on_creature_seen()`. Crew treat the creature as they would an attacker (`BB_SP_ATTACKER`), which
  runs the defence tree: the sighting is called in over the radio, once per creature per thirty seconds however
  many see it (`GLOB.sp_creature_reports`), as an ordinary incident with the creature as the attacker, so the
  head of security's alert ladder counts it, once per creature whoever calls it in
  (`GLOB.sp_creatures_counted`). Security set it as their incident target and go for it.
- **Fight or flight** (`sp_crew_defense.bt.json`). After the report: stand and face it
  (`stands_and_fights()`: a creature, good health, a job that fights, and something carried with at least
  `SP_FIGHT_MIN_FORCE`: a toolbox, a hatchet, a kitchen knife), else run, else, with nowhere left to run, hit
  back with whatever is to hand or nothing (`fights_when_cornered()`, against anybody but security and
  command: being arrested is not being attacked). Medics and the clown always run. A person who attacks a
  crew member is still reported and run from, which is what brings security.
- **The fight** is `sp_crew_fight.bt.json`: the hardest-hitting thing carried into the hand
  (`sp_equip_best_weapon`), `move_to_target`, `sp_attack_target`, one swing per pass. Those are the leaves
  security's response always had; the subtree takes who to fight as a binding, so the defence tree points it at
  the attacker and an antagonist's scheme points it at its target.
- **Security against a creature** (`sp_security_respond.bt.json`, unchanged in shape). `sp_target_incapacitated`
  is never true of a creature, so nobody reaches for cuffs; `sp_set_fire_mode` goes lethal against one with no
  order; `sp_shoot_target` will not fire a disabler at one, because stamina damage only holds it still, and the
  response falls through to the baton, which `sp_attack_target` swings as a club (right click: an ordinary
  swing of an active baton stuns and does no damage). A creature put down closes the incident
  (`sec.creature_down`).
- **Violence goes on the record.** Somebody stunned and cuffed for attacking people had nothing on their
  record, so there was no sentence and they were cuffed, told "situation handled" and let go.
  `sp_file_assault()` writes them up as they are taken in (`SP_CRIME_ASSAULT`, once per five minutes).

`SP_DEBUG_CREATURES` puts two space carp in sight of somebody in a corridor two minutes in. Live on 2026-11-11
(`sp_carp2`): two carp in the Bar Lounge were seen within a second, called in, the head of security's energy gun
set to lethal, and both put down by the detective and two officers inside two minutes, with four crew bitten on
the way. The round before it found two things: a mouse called in as a hostile creature (above), and carp that
sat in a corridor nobody walked down, which was the lever's fault and not TG's: an AI standing on station
territory runs whether a player is near or not (`get_active_ai_status()`).

## Antagonists (`sp_antagonist.dm`, `ai/sp_antagonist_behaviors.dm`)
An antagonist is an ordinary AI crew member carrying a **scheme** (`/datum/sp_scheme` on the blackboard
at `BB_SP_SCHEME`): a goal at odds with the station, and the score-keeping for it. The behaviour tree is
how it is pursued. This is deliberately not TG's `/datum/objective` — those assume a client (an
assassinate objective against a clientless NPC completes on the spot, because no-client reads as AFK) and
the round-end report prints a blank key for a keyless mob.

- `/datum/sp_scheme/steal` — get hold of one item and keep it. The target comes from TG's own steal
  catalogue (`/datum/objective_item`, e.g. the CMO's hypospray), so it is a thing the game already knows
  is on the map, without the objective/uplink machinery. `sp_pick_steal_target()` chooses one that
  exists and this crew member does not already own; `sp_make_thief()` attaches the scheme.
- `/datum/ai_controller/sp_crew/antagonist` (tree `sp_crew_antagonist.bt.json`) wants the scheme's target
  even though it is on no interest list, and stays on task through chatter (`busy_with_work()`).
- `sp_crew_scheme.bt.json` ranks below self-preservation and above idle wandering: find the goal (the
  item, or the locker it is in), walk to it, take it (a `do_after`, witnessed as theft), then lie low.
  Completing a scheme is logged and tallied (`antag.scheme_done`, `antag.stole`), never announced.
- **The uplink kit.** `sp_make_thief()` first draws what a player traitor would buy (`sp_issue_uplink_kit()`):
  a doorjack, which hacks airlocks and windoors open and recharges, and an emag, which breaks the lock on any
  secure closet. TG keeps the two apart (the plain emag's `type_blacklist` refuses every door), so a thief
  carries both. Every walk to a target is planned first (`sp_scheme_walk_plan()`, a `/datum/sp_walk_plan`): the
  pathfinder is asked for a route with every station access but the maintenance tunnels, then with everything,
  and the doors on the route the thief's own card will not open are counted (`sp_hacks_on_path()`). A route
  with no hack is walked with the thief's own card; one with hacks is walked with the access it was planned
  under, and only once the doorjack holds the charges for all of them, or is full when the way needs more than
  it ever holds (the rest are hacked after a recharge on the way; the fourth live thief waited a whole round
  in the bar for six charges on a three-charge card). A target counts as reachable at pick time only if its
  cheapest route from there needs no more hacks than the doorjack ever holds. The corridors-first order
  matters: the first thief to walk with every door open went from cargo to medbay through the tunnels, four
  hacks for a trip the corridors do in two, and stalled flat at the fourth. The walk itself is
  `move_to_target/sp_reported/sp_scheme`, which starts from a fresh move loop and flags itself on the
  blackboard (`BB_SP_SCHEME_WALK`); on that walk and only that walk (`on_scheme_business()`) the controller's
  `get_access()` is the planned list (`BB_SP_SCHEME_WALK_ACCESS`), and a door that refuses the thief is hacked
  where they stand (`on_bump()` calls `sp_jack_door()`, one attempt per door per ten seconds). A locker their
  own ID will not open is broken open in the theft leaf (`sp_break_lock()`). A wander, or a door tried out of
  curiosity, gets the ordinary grumble: the first live thief hacked three engineering doors open before they
  had picked a target, was seen at the first, and had an arrest called before the scheme began.
  `sp_can_be_lifted()` counts a locked locker as liftable when there is an emag in the bag. Both hacks are
  witnessed as vandalism, the way a smashed light is, and both cards are contraband, so a search takes them
  back. Tallied as `antag.uplink`, `antag.door_jacked` and `antag.lock_broken`.
- `/datum/sp_scheme/kill` — the traitor's second cut (2026-11-11): one crew member, and the body out of
  sight afterwards. `sp_make_killer()` draws a combat knife from the uplink (contraband, and a weapon a search
  takes) and picks somebody (`sp_pick_kill_target()`: AI crew who are not security, command, another schemer or a
  player, preferring one the schemer can walk to with their own card). The tree is `sp_crew_scheme_kill.bt.json`,
  three branches in order:
  - *the body*, once there is one lying somewhere: walk to it, pick a closet that opens and has nobody in it
    (`sp_find_hiding_closet()`, a maintenance one for choice, never one already tried), take hold, haul it there
    with the escort's straight-step movement, and put it in the way a player does: closet opened, body dragged
    onto it, which TG takes four seconds over and shuts the closet on (`sp_hide_body_in()`). Three closets
    tried, or none in reach, and the body is left where it lies.
  - *an attempt under way* (`BB_SP_STRIKE_SINCE`): the shared fight subtree, pointed at the target. Nothing in
    the scheme swings anything; it is `sp_equip_best_weapon`, `move_to_target` and `sp_attack_target`, as for
    anybody facing a carp. It carries on for `SP_STRIKE_TIME`, then is broken off and the schemer lies low
    for `SP_KILL_RETRY`.
  - *keeping near the target*: walk to within two tiles and ask `sp_await_opening` whether this is the moment,
    which it is only when nobody else awake can see either of them (`sp_alone_together()`, players included).
    A target who never offers one is given up on after `SP_KILL_PATIENCE` and another picked.
  The station's answer is everything already built. The target is an ordinary crew member with the ordinary
  defence: the first blow is reported over the radio by name, they run, and cornered they hit back (which the
  schemer does not flee from: `on_attacked()` ignores their own target). Officers who hear it stun and cuff the
  schemer, who is written up for assault as they are taken in, searched, and loses the knife. A body in a closet
  is found by whoever opens that closet, which crew who rummage do; it then gets the callout, the paddles and
  the detective like any other, and the detective reads the schemer's prints off the body they dragged.
  `SP_DEBUG_KILLER` spawns one ninety seconds in; the admin verb is **SP: Spawn Antagonist (Killer)**.
  Four live rounds on 2026-11-11, and in none of them did the target die. In the first the schemer waited
  three and a half minutes for a moment alone in the Command Hallway, was reported by name, stunned a minute
  and a half later, searched, lost the knife, was written up for assault and jailed; it also showed that a
  schemer who starts three tiles behind a walking target never closes the gap (the opening now wants them
  side by side) and that a parallel node never fails on a repeated secondary child, so the attempt's clock is
  enforced by the branch's own observer abort instead. In the second the target was the clown, who roams the
  whole station and was never alone, and in the third a paramedic who never left medbay: the schemer gave both
  up for somebody else, late, because patience was checked only when a walk finished and a walk can sit on the
  pathfinder for minutes (it is a leaf of its own now, `sp_scheme_patience`, ticked beside the walk). For the
  fourth the lever cast the scheme as the arrest lever casts an arrest, with somebody alone in Port Maintenance
  and the schemer put down three tiles off: first blow within a second, the target's name for them on the
  radio twice as they ran, 59 brute by the time the attempt was broken off on the clock in the Central Primary
  Hallway, a paramedic who put them in cryo and had them out at 0 two minutes later, and the head of security
  taking the knife and walking the schemer to a cell. The body in a closet is unit-tested, not yet seen.

Bridging to TG's own antagonist system — so the round counts them, shares codewords and prints a
round-end line — is possible with a silent, uplink-less traitor datum, but it is **off by default**
(`SP_ANTAG_TG_DATUM`): with no client the round-end report shows a blank key and codewords reach a crew
of NPCs. The scheme drives behaviour either way. `SP_DEBUG_ANTAGONIST` turns one crew member into a
thief ninety seconds in; the admin verb **SP: Spawn Antagonist (Thief)** does it on demand.

## Bodies, revival and the detective (`sp_body.dm`, `ai/sp_body_behaviors.dm`)
Until 2026-10-12 nobody noticed a corpse, and death was permanent. Now a body is the station's business, in
three parts that one structured report sets off (`docs/03-antagonists-plan.md` §3, built for the kill schemes
to come; a player who dies gets the same).

- **Found.** The look round every crew member makes each second for armed threats (`sp_scan_threats`) also
  takes in the dead (`sp_is_body()`: a dead human lying on a tile, not on a tray or in a bag). The first to see
  one says so and, with a headset, reports it over the common channel as an incident with the dead in it and
  nobody named (`SP_INCIDENT_BODY`; `sp_body_seen()`). One callout per body (`GLOB.sp_reported_bodies`), and
  another only once it has lain there three minutes.
- **Medbay.** A doctor who hears it, or sees the body themselves, takes it like a house call: one medic per
  body, never a chemist (`take_body()`, `BB_SP_BODY`). The `sp_medical_body` subtree, above patients in the
  medical tree, walks them there and `sp_see_to_body` tries the paddles. AI doctors carry a compact
  defibrillator from spawn (`equip_extra_gear()`: TG hands them none, the full unit is in their locker), and
  `sp_try_revive()` does what a player does: paddles off the unit, wielded in both hands, placed on the chest
  with TG's own five-second routine (`sp_ai_click` on the body), the result read off `stat`. Only when TG's own
  `can_defib()` says the body can be revived; on any other verdict the reason is logged once and kept
  (`GLOB.sp_body_verdicts`) and the body goes to the morgue instead: pulled there with no diagonal steps
  (`move_to_target/sp_reported/sp_hauling`), the slab opened, the body dragged onto the tray and the slab shut
  (`sp_store_in_morgue()`; the medic stands beside the tray and within reach of the slab, never on the tray).
  A revived patient is in crit and becomes an ordinary patient; crit patients are now patched where they lie
  before any trip to cryo or the theatre.
- **Security.** The head of security counts a body as violence for the alert ladder. The detective, who now
  has a controller of their own (`/datum/ai_controller/sp_crew/security/detective`, the security tree with
  `sp_detective_scene` above the rest), takes the scene (`BB_SP_SCENE`), walks to the body, or to the tile it lay
  on if a medic has already taken it, scans it for show, and reads the prints (`sp_read_scene()`): on what the
  dead wear, where a grip or a blow by hand leaves them, and on anything lying within three tiles, a dropped
  knife above all. Prints are the md5 of a DNA identity, which the manifest keeps on every crew record
  (`sp_whose_prints()`). A name found goes on the arrest list and the record (`SP_CRIME_MURDER`) and to
  security as an attack with a known attacker, which is the baton path: officers arrest, one of them
  (`sp_take_hold_of()` leaves a prisoner already in a colleague's hands), and a murder on the record is the
  longest sentence a cell allows (`sp_sentence_time()`). No prints (gloves) is said so, and that is the end of
  it for now.

The revival window is TG's: organs decay on a corpse, and the heart of the first live victim had failed six
and a half minutes after death. `SP_DEBUG_BODY` murders somebody in a corridor two and a half minutes in,
with the killer's prints on their clothes and on a knife beside them. Four live rounds on 2026-10-12: the
first found the body in a second, named the killer and jailed them, but the coroner called to the body never
set off (a move loop that had died by itself left them marked as walking; `/datum/ai_movement/jps/sp_crew`
now clears the mark), two officers fought over one prisoner, and the CMO stood in front of the tray where
the slab could not be reached; the second revived the victim 96 seconds after death, who died again in the
corridor while the medic went to set up cryo for them (crit patients are now patched where they lie first);
the third killed a chaplain in their own office, where nobody passes, and proved nothing; the fourth did the
whole thing, revival at two minutes and a suture to 0 brute, the killer named off the shirt and the knife,
one escort, a cell, and the warden letting them out.

## Greytide: assistants (`sp_greytide.dm`)
One to three assistants join at roundstart on top of `SP_AUTOPOPULATE` (`SP_ASSISTANTS_MIN` and
`SP_ASSISTANTS_MAX`, 1 and 3 by default). They have no department and no work, and they get everything the
rest of the crew do (patients, drinks, chatter, curiosity), tuned a notch towards mischief:

- **Tool storage first.** Early in the shift they walk to Primary Tool Storage, put on insulated gloves
  (MetaStation only has the budget sort lying about) and pocket a tool. Three trips at most.
- **Nosier.** They rummage twice as often, take up to three things, and leave the locker hanging open. They
  try doors twice as often too, and grumble cheekier when the door says no.
- **Tastes.** Gloves, masks, toys and one tool, on top of the four anyone rolls.
- **Their own kit.** A crayon each, and a bike horn or a rubber duck for about half of them.
- **Somewhere to start.** An assistant who spawns outside their haunts starts in one of them instead
  (`sp_send_to_post()`). One of MetaStation's assistant spawn points is inside the cargo delivery office,
  behind shipping-access doors and delivery flaps, and the assistant who spawned there in the second
  greytide round never got out.

Every three to six minutes an assistant in the mood (60%) looks round for a prank and pulls one of whatever
is on offer where they are standing:

| Prank | What happens | Tally |
|---|---|---|
| Graffiti | a star, a corgi, a heart... in crayon on a hallway, maintenance or commons floor | `tide.graffiti` |
| Lights out | the switch in a room with people in it, "Boo!", six seconds of dark, lights back on | `tide.lights` |
| Knock | two or three knocks on a window into command, security or the AI's rooms, "Let me in!" | `tide.knock` |
| Bell | a desk bell rung a few times from the public side of the counter, "Service!" | `tide.bell` |
| Honk | the horn or the duck, at whoever is nearby | `tide.honk` |
| Vandalism | a lit tube in a public room smashed dark until somebody replaces it — troublemakers only | `tide.vandalism` |

The rules keep it fun. Nobody gets hurt, and nothing gets through a door. Most of the menu breaks nothing
either; the one thing with an edge, a smashed light tube, is off the harmless list. Only some assistants
have that streak (`BB_SP_TROUBLEMAKER`, rolled at spawn, ~45%), it is gated by `SP_GREYTIDE_MALICE` (on by
default), it happens only in the same public rooms the lights-out prank uses, and a witness calls it out
(`sp_crime_seen`, `SP_CRIME_VANDALISM`) like any other crime. Nobody pulls a prank
with an officer in sight (they look again a minute later, when security has walked on), and one turning up
on the way calls it off. Each decision is logged ("is up to something", "not in the mood", "thinks better
of it, with security about", "found nothing to get up to"). The lights always come back on: by
the switch, or, if the assistant has been pulled away, by the prank putting them back itself. The crayon
designs are the friendly end of the menu, with no chalk outlines, runes or slogans, and they are left for a
janitor to clean once there is one. A prank under way is not interrupted by a chat (`busy_with_work()`).
Tool storage trips count as `tide.geared`.

## Taking over a role (`sp_role_takeover.dm`)
The AI crew fill the station's jobs at roundstart, and TG counts them exactly like players: a job they hold
is full, and the join screen greys it out. In a singleplayer game that locked the one real player out of
every head of staff, the bar and the chemistry lab. Now a job held by AI crew is never locked:

- **The join screen** shows it as open, counting only players against it. `IsJobUnavailable` still runs
  every check TG makes (bans, playtime, the latejoin special cases); it just stops treating AI crew as full.
- **Picking it** frees a place just before TG assigns the job, after every check that could still turn
  the player away. The first AI holder goes: a dead one first (their body stays, it just stops counting),
  then one who is idle, and only then one in the middle of a job. A medic going off shift unstraps their
  patient and lets them go.
- **Going off shift** means a line to whoever is nearby ("Looks like my relief is here"), off the manifest
  and the locked records, bank account closed, and gone from the round two seconds later. TG has no way to
  free a job slot at all (no cryo, and nothing decrements `current_positions`), so the clean-up is ours,
  along the lines of the admin "retcon" smite. The tally counts it as `crew.relieved`.

At roundstart none of this comes up: TG gives readied players their jobs before the station is populated,
and the AI crew fill what is left.

## Getting to work
Two things make sure a crew member is where their job is.

`sp_send_to_post()` runs at spawn. `SSticker.PostSetup()` deletes the roundstart landmarks the moment
the populate callback yields, and that race is not reliably won — when it is lost, *every* job falls
back to the arrival shuttle. That is worse than untidy: the shuttle then leaves, taking the whole crew
to a z-level their department is not on, where every job subtree quietly finds nothing to do. So a
crew member who lands at arrivals is put where they were assigned instead.

`sp_crew_commute` is the safety net for everything else. Any crew member standing outside their own
department walks back to it. Every job subtree looks for its work near where it is standing, so without
this a displaced crew member does nothing at all and looks fine doing it.

## Movement
SP crew use `/datum/ai_movement/jps/sp_crew`, which raises the path limit from TG's
`AI_MAX_PATH_LENGTH` (30 tiles, tuned for animals that lose interest after 14) to 220. Without it no
crew member can walk to medbay, the engine room, or an incident on the far side of the station.

Plastic flaps tell the pathfinder that anyone may walk through them, then stop anyone standing up. A crew
member with the access for what lies behind a set of flaps gets routed into them and stands there until the
walk gives up. In the second live round the Head of Personnel did this all shift with a cut arm: their way
to medbay ran through the maintenance flaps in front of the bridge's delivery windoor, so they never
arrived. The module overrides `/obj/structure/plasticflaps/CanAStarPass` so standing mobs are not planned
through flaps.

Animals are the other thing the pathfinder does not see: it ignores mobs, and TG will not swap places with
one in combat mode, which every basic mob is. The Head of Security's giant spider sits in the one gap
between the desk and the security consoles, and in the third live round the HoS spent the whole shift
bumping into their own pet. Crew now step round an animal that will not budge and is not after anybody
(`sp_step_past()`, from the bump handler); the tally counts it as `crew.stepped_past`.

Both of those were invisible at first, because a walk that fails inside a cooldown logs nothing and looks
like somebody who set off and changed their mind. The walks to medbay, to a surgery tray and to the
chemist's bench and drop-off now use `move_to_target/sp_reported`, which logs
`X could not walk to Y at ... from ...` when the walk fails.

## Launching (`RUN_SP.cmd`)

Use the launcher rather than double-clicking `tgstation.dmb`. It gets two things right:

- **Trusted security.** Dream Daemon defaults to *Safe* on a fresh install, and at Safe BYOND raises a
  "Safety check: allow access to ..." dialog for every file the game reads — hundreds of them at
  startup, because each AI crew member loads several compiled behaviour trees. rust_g and dreamluau
  cannot load at all. `/tg/station` requires Trusted (`RUNNING_A_SERVER.md`, `.tgs.yml`), so the
  launcher passes `-trusted`. The GUI's Security dropdown is the equivalent for a manual launch;
  `cfg/daemon.txt` does *not* govern command-line launches.
- **Port 7777.** See the note at the bottom of this file.

`RUN_SP.cmd [port]` finds BYOND through the registry and starts the server; connect Dream Seeker to
`byond://127.0.0.1:7777`.

## Local dev config
`config/dev_overrides.txt` (gitignored; copy from `../../docs/dev_overrides.example.txt`) enables
AUTOADMIN, a 10 s lobby, `RESUME_AFTER_INITIALIZATIONS` for headless tests, `SP_AUTOPOPULATE`, and
the engine settings.

## Testing

There are two loops, and the first one is the one to reach for.

### Unit tests (fast, deterministic, gives a verdict)
`code/modules/unit_tests/spacestation_sp.dm`. Emergent crew are miserable to check by playing: you
start a round, wait, grep the log for a hopeful string, and silence tells you nothing — a behaviour
that is broken and a behaviour that has not come up yet look identical. Every bug that has actually
bitten this module has lived in ordinary deterministic logic, so that is what these assert:

- `sp_finished_dish` — a cheese sandwich is dinner, dough is not, a bread slice is a component, raw
  meat is raw. This is the exact rule that once classified every sandwich as an ingredient and left the
  counter empty for a whole session.
- `sp_prep_steps` / `sp_kitchen_mixes` / `sp_cocktails` — the data tables are real typepaths, the tools
  named are actually tools, and every drink on the bar menu comes out of a tap the bar actually has.
- `sp_pour_a_drink` — pours a gin and tonic out of both dispensers and asserts the reaction fired.
- `sp_cook_a_dish` — stands a chef beside bread and cheese, asserts a cheese sandwich is craftable,
  crafts it, and asserts the result is servable. The whole pipeline, in milliseconds.
- `sp_curiosity` — tastes are respected, IDs are never pocketed, interests roll without duplicates.
- `sp_triage` — unhurt goes home, a cut arm gets the medkit, seventy damage goes to cryo only when a tube
  is ready.
- `sp_pick_treatment` — the medic aims at the hurt limb (not the chest) and picks sealed mesh for a burn.
- `sp_treat_a_patient` — a real round through the medic's own clicks: mesh torn open, twenty burn gone.
- `sp_cryo_loading` / `sp_cryo_freezer` — a beaker goes in, a conscious patient is dragged onto the open
  tube and shut in, and the freezer ends up on and at its coldest.
- `sp_brew_plans` — libital, aiuri and cryoxadone plan down to the dispenser in whole units, in 3, 2 and 4
  stages, and the basic and acidic buffers in 2 and 1, all within a 50u beaker.
- `sp_brew` — all three brewed for real through a dispenser and heater, each checked for amount and purity.
- `sp_chem_print` — 27u of libital prints three 9u patches, the rest is drained and the patches picked up.
- `sp_chem_buffer` — an empty heater's first order is basic buffer; both buffers are brewed and drawn into
  the heater, and a topped-up heater wants no more.
- `sp_surgery_plan` — a hairline fracture reads as incise, repair, close, then nothing.
- `sp_surgery_hairline` — the whole operation on a patient in a jumpsuit: strapped down, jumpsuit rolled,
  three operations, bone mended, skin closed, jumpsuit back up, patient let up.
- `sp_surgery_tray_reach` — a tray boxed in by tables is reached from the open diagonal, and that is where
  the doctor is sent to stand.
- `sp_flaps_pathing` — the pathfinder does not plan a standing human through plastic flaps.
- `sp_busy_ignores_chatter` — a doctor with a patient and a chemist with an order do not queue a reply to
  chatter; a doctor with nobody to see still takes it up when spoken to by name.
- `sp_trees_talk` — every crew controller's tree can answer, look up at a name and start a chat, and greeting
  a newcomer is not behind the chat cooldown.
- `sp_speech_whole_words` — "they" is not "hey", "tomorrow" is not "Tom", a bare "hi" is a greeting, and the
  most specific request in a line wins.
- `sp_distress_needs_urgency` — a list of calls for help that must count and calm requests that must not.
- `sp_answer_once` — being thanked moves standing once, as the answer is given; a name alone gets a look up;
  an answer 15 s late is dropped without moving anything.
- `sp_crew_exchange` — two crew hold a written conversation end to end: it starts, the other one is marked as
  in it and free for nobody else, and when it ends neither of them is left holding anything.
- `sp_one_answer_per_line` — a hello gets one answer, from the nearer crew member whichever hears it first; a
  hello naming the other one is theirs; a crew member already owing an answer passes it on.
- `sp_security_answers` — an officer mid-arrest does not stop to chat, and a free one answers.
- `sp_role_takeover` — a CMO slot filled by two AI crew: the dead one's place is freed with the body left
  where it is, then the living one goes off shift, off the manifest and the locked records, bank account
  closed, and out of the round.
- `sp_greytide_graffiti` — an assistant draws one of the friendly designs on the floor with their crayon.
- `sp_greytide_bell` — a desk bell rung more than once.
- `sp_greytide_lights` — lights out in a room with somebody else in it, and back on afterwards.
- `sp_greytide_gear` — assistants get their own controller, leave lockers open and take more from them;
  budget insulated gloves go on, a crowbar goes in the bag, and then there is nothing left to want.
- `sp_pocket_from_floor` — a crayon on the floor is picked up; one set out on a table is left alone.
- `sp_medic_restock` — a medic with nothing counts as low, empties the medical crate beside them, and
  does not count as low afterwards.
- `sp_botany_request` — "Botany, send some aloe to medbay" reads as a request, a passing mention of
  aloe does not, and the aloe they carry is what was asked for.
- `sp_rummage_takes` — something a crew member fancies comes out of a locker and onto them, and the
  locker is shut again.
- `sp_rummage_relocks` — a locker they had to unlock is shut and locked again.
- `sp_restock_asks_once` — a medical crate on order, or aloe a botanist is already after, counts as
  asked for; a delivered crate no longer does.
- `sp_crate_matches_order` — a crate is matched to its request by the order number on it: not by a
  number that only ends the same way, and not by the pack's name.
- `sp_crate_claims` — a crate another technician is heading for is left to them.
- `sp_drop_spot_short_of_door` — a delivery behind a door the courier cannot open is left on their
  side of it and out of the doorway; with the access, it goes all the way.
- `sp_medic_finds_delivery` — a crate cargo delivered for medbay is found out of sight; one nobody
  delivered is not.
- `sp_botany_cooks_request` — aloe medbay asked for goes through a real microwave and comes out as the
  burn cream that is then the delivery.
- `sp_medic_takes_left_supplies` — cream left for a medic by name is found out of sight, picked up, and
  crossed off.
- `sp_request_names_destination` — "send some aloe up to medbay" goes to medbay, a request naming
  nowhere goes where the asker stands, and medbay's own asks are addressed to medbay.
- `sp_patient_shown_out` — a patient let go in medbay may route through, and open, medbay's doors for
  a while; not anybody else's, and not before they have been seen.
- `sp_requested_seed_first` — a requested seed goes into an empty tray ahead of a nearer tray that
  wants water, a tray picked too recently is passed over, and once the plant is growing the request
  stops jumping the queue.
- `sp_scheme_steal` — a steal scheme reads incomplete until the pawn carries the target, complete once
  they do, and a schemer does not report crimes.
- `sp_crime_witnesses` — who would tell (not assistants, not schemers); a callout drops standing and, with
  a headset, files a suspect incident with no attacker.
- `sp_break_light` — the malicious greytide's one built behaviour leaves a lit tube dark.
- `sp_steal_target_liftable` — a scheme's target has to be liftable: on the floor or in a closet counts, sealed
  in a box or carried by somebody does not.
- `sp_steal_target_reachable` — and it has to be somewhere this thief can actually walk to: wall the room off
  and the same liftable item stops being a target.
- `sp_thief_draws_a_kit` — the uplink issues a doorjack and an emag, once, both contraband; with the doorjack
  charged the controller paths with every station door, and with it flat only its own.
- `sp_emag_breaks_a_lock` — what is shut in a locked locker is out of a thief's reach until there is an emag in
  the bag; the theft leaf then breaks the lock, for good, and takes the crayon.
- `sp_doorjack_opens_the_way` — a target behind a locked door counts as reachable only with a doorjack, the walk
  to it is planned for the kit while a door that opens for us is walked through without a hack, and walked
  into, the door is hacked open, stays hacked, and is not hacked twice.
- `sp_walk_retargets` — a walk that starts while an earlier one is still going keeps the move loop but points it
  at the new place; TG left it pathing to the old one.
- `sp_one_note_per_incident` — three officers hearing one report put one note on the record between them; a
  different crime, a later report, or a note with no report behind it is each its own entry.
- `sp_body_is_called_out` — a dead crew member lying in sight is called out once, over the radio with a headset,
  as an incident with the dead in it and nobody named; a second witness leaves it.
- `sp_medic_takes_a_body_call` — a body called in is taken by one doctor, not by a chemist, and not by two.
- `sp_medic_revives_a_body` — a medic with a compact defibrillator brings a freshly dead body back the way the
  paddles do it, puts them away, and does not shock a husk.
- `sp_medic_uses_the_morgue` — a body nothing can be done for goes onto the morgue tray and the tray shuts on
  it, without the medic.
- `sp_detective_names_the_killer` — a body with only its own prints says nothing; the killer's prints on the
  clothes and on the knife name them, to security as an attacker, on the arrest list and on the record.
- `sp_body_counts_as_violence` — a body found is one count of violence for the head of security's alert ladder.
- `sp_creature_is_a_threat` — a carp going for a person is a threat; one going for nobody, a pet, or a dead one is not.
- `sp_creature_is_called_in` — a creature in sight is treated as an attacker and called in once, however many see it;
  an officer who hears the report or sees the creature goes for it.
- `sp_crew_fight_or_flee` — with a hatchet in the bag a crew member stands their ground against a creature and a medic
  does not; nobody does against a person; cornered, anybody hits back, but not at an officer; and the fight is the
  shared leaves (the hatchet comes out, the carp is hit).
- `sp_security_faces_a_creature` — no cuffs for a creature knocked down, a disabler is not fired at one, an energy gun
  goes lethal with no order, and the baton is swung as a club and does damage.
- `sp_violence_goes_on_the_record` — somebody cuffed for violence is written up as they are taken in, once, so there
  is a sentence to serve.
- `sp_kill_scheme` — the target is crew (not security, command, the dead or the schemer), the knife from the uplink is
  something a search takes, and the scheme is done only once the body has been dealt with.
- `sp_schemer_waits_for_an_opening` — not the moment with a witness in sight, the moment without; what follows is the
  shared fight leaves, which the target reports by name; the schemer does not flee their own target; an attempt
  that drags on is broken off and not begun again straight away.
- `sp_schemer_hides_the_body` — a closet that opens is picked over a nearer locked locker, the body goes in and the
  closet shuts, the scheme is done, and when the closet is opened the body still carries the prints of whoever
  dragged it.
- `sp_security_confronts_suspect` — a report naming a suspect and no attacker sends an officer to have a
  word; one naming an attacker still sets the baton target.
- `sp_crime_record_escalates` — crimes accumulate on the record, somebody with no record is left alone, and
  only a pattern turns the next word into an arrest.
- `sp_order_relay` — an order from the head of security reaches whoever hears it and changes only what it
  names: arming is not permission to kill, standing down puts the lethal weapon away but lets a kit trip
  finish, and nobody takes orders from themselves.
- `sp_arming_finds_nested_baton` — an officer starts with no baton, and one carried belt is enough to put one
  in their hand without unpacking anything. This is the claim the whole arming rung rests on: if the search
  ever stopped walking into containers, fetching a belt would still log and still tally, and the officer would
  still be empty-handed.
- `sp_sentence_escalates` — a cell sentence is measured off the record, two minutes a crime, and a long rap
  sheet is capped rather than unbounded. The last assertion is the one that matters: the cap must stay under
  the brig timer's `MAX_TIMER`, because `set_timer()` clamps without saying so, and a sentence the machine
  quietly shortened would read as a bug in the ladder rather than in the cap.
- `sp_cell_doorway_faces_the_locker` — a timer with nothing linked has no doorway; the cell is the side of
  the door's edge the locker stands on, including a locker level with the door, where plain distance ties;
  and a doorway with something solid in it is no doorway.
- `sp_cell_swap_puts_them_in` — standing, the officer and the prisoner swap places, leaving the prisoner
  inside and the officer out; lying down, where there is nothing to swap with, they are dragged the last step.
  An escort under way also keeps its branch when a fresh report names somebody else.
- `sp_baton_switched_on` — a baton drawn from the belt comes out switched on, so an arrest is a stun rather
  than a beating that runs until the suspect reaches crit.
- `sp_petty_arrest_stays_nonlethal` — under standing lethal orders the gun is set to kill, but not at somebody
  being arrested for petty crime.
- `sp_arm_locker_usable` — a locked locker nobody here has the ID for, and a welded one, are not somewhere to
  draw a kit from.
- `sp_order_acted_on_once` — an order is acted on once per listener, and the next thing the head of security
  says is not that order again.
- `sp_closed_closet_is_empty` — a freshly built locker reports nothing inside it, and opening it produces the
  belt that was there all along. This pins an assumption about upstream rather than about our own code: the
  locker search may only trust the contents of a closet somebody has opened. If TG ever populates closets at
  Initialize instead, this test fails loudly, where otherwise the symptom would be another silent round in
  which nobody fetches anything and nothing says why.
- `sp_janitor_finds_a_mop` — a mop on the floor is picked up; one in somebody else's hands is not, and a
  janitor holding one does not want another.
- `sp_janitor_keeps_the_mop_wet` — a bucket starts empty and is not worth the walk; filled, it is, and the
  mop comes away wet.
- `sp_janitor_leaves_maintenance_for_last` — the nearest mess wins until it is in maintenance, and then the
  hallway one does.
- `sp_janitor_mops_it_up` — mopping actually removes the decal, through TG's own cleaning.
- `sp_janitor_picks_up_a_peel` — a banana peel is picked up rather than mopped, so nobody slips on it.
- `sp_clown_peels_in_public` — a hallway is somewhere to leave a peel; medbay is not.
- `sp_clown_drops_a_peel` — the banana becomes a peel on the floor, and the banana is gone.
- `sp_clown_honks_at_people` — honking wants an audience, and takes the horn out of the clown's pocket.
- `sp_clown_asks_botany` — a clown with no bananas asks for some, in words botany takes as a request; one
  who has a banana does not ask again.
- `sp_dialogue_files_are_sound` — every dialogue we ship loads and hangs together, and one that leads
  nowhere is refused with a reason rather than half-run.
- `sp_dialogue_casts_by_job` — the janitor's dialogue needs a janitor, and casts them as the janitor
  whichever of the two walked over.
- `sp_dialogue_thread_runs` — a thread runs line by line to an end, moves standing on the way, is
  remembered by both, and is not picked again straight afterwards.
- `sp_dialogue_memory` — crew know each other and learn a player's name; facts are kept and let go; a player
  in a new body is still somebody they know.
- `sp_dialogue_conditions` — every condition a file can ask about answers both ways.
- `sp_dialogue_effects` — every effect does what it says, and a gift is only ever something the giver carries.
- `sp_dialogue_validation` — the loader refuses a node nothing leads to, a player's turn with no replies, a
  condition or placeholder it does not know, and a player dialogue with neither a title to offer it by nor
  anything that starts it.
- `sp_player_replies` — replies are offered, nobody else can pick them, a lapsed offer is refused, and
  silence goes where the file says.
- `sp_player_speech_opens_dialogue` — a stranger saying hello is introduced; "I'm Tom" teaches the name;
  somebody known just gets a hello back.
- `sp_id_read_up_close` — a name is read off a worn ID from beside somebody, and not from across a room.
- `sp_standing_on_examine` — how a crew member regards you shows on examine at the extremes, not between.
- `sp_talk_offers_what_fits` — the Talk to list offers what fits the two of you now, and nobody talks to
  themselves.
- `sp_topics_are_files` — the seven keyword topics are dialogue files.
- `sp_reply_link_round_trip` — a reply link's own text leads back to its conversation through `locate()`, and a
  click through `Topic()` only counts from the player it was offered to.
- `sp_busy_crew_say_so` — a busy doctor named by a player says so, once, without taking anything up or letting
  go of the patient; a line not aimed at them gets nothing.
- `sp_no_conversation_out_of_reach` — no conversation starts between two people too far apart to hold it, and a
  hello from out there is answered with a line.
- `sp_one_conversation_at_a_time` — nobody starts a second introduction with a player already talking, but a
  player who turns to somebody by name is theirs.
- `sp_player_outranks_small_talk` — Talk to still offers what fits while somebody chats with a colleague, and
  picking from it, or naming them, breaks the chat off and lets the colleague go.
- `sp_no_small_talk_while_engaged` — somebody a player has just talked to starts no small talk and is drawn into
  none while the player is still about, and is free again once they have gone.
- `sp_introduction_counts_as_greeting` — after an introduction started by a hello, nobody is left to greet.
- `sp_mimes_keep_quiet` — a mime fits no spoken part, is picked for no small talk, and waves at a newcomer.
- `sp_favours_are_earned` — a favour is offered only where it can be done, refused to a stranger, granted to a
  friend, and costs a point of standing.
- `sp_favour_follow` — somebody who agreed to come along sets off after you, stops when thanked, and stops when
  the time is up.
- `sp_favour_door` — the door chosen is one their card opens and yours does not, never the armoury; they open it
  and let go once you are through; nobody opens a door for somebody who could open it themselves.
- `sp_favour_fetch` — a botanist finds the apple lying about in their department, picks it up and puts it in your hands.
- `sp_favour_calls_a_doctor` — the call goes out on the radio, one medic takes it, and puts you at the top of their list.
- `sp_work_opens_conversations` — a drink served, a patient seen to and produce dropped off each open their own
  conversation, a regular and a returning patient get a different one, and the cook's ask for tomatoes is a
  request botany hears.
- `sp_security_remembers_the_prankster` — a prank is remembered with who pulled it; security have a word with that
  assistant and not another, and watch them after.
- `sp_all_access_is_refused` — the HoP refuses a player all access, remembers it, and answers the second ask
  differently.
- `sp_lingers_and_minds_names` — somebody a player just talked to stays put until they go, and a stranger is
  "mate" until their name is known, never their name.
- `sp_botany_requests_wait_their_turn` — a botanist growing bananas for somebody takes no tomato request on top,
  but medbay's aloe comes first, and is not bumped by bananas.
- `sp_loot_is_recognised` — a baton on an assistant, contraband, the station blueprints and the crayon a witness
  saw taken are loot; a pen, the ID, a baton on an officer and the blueprints on the chief engineer are not.
- `sp_search_takes_the_loot` — the pat-down moves the loot and only the loot into the officer's bag, as evidence
  to file, and somebody already searched is passed over.
- `sp_escort_takes_hold_again` — a hold lost beside the prisoner is taken again on the spot, one lost out of reach
  turns the walk back to them, and somebody lost too often is let go of.
- `sp_thief_is_asked_first` — asked for the crayon, crew hand it over; a schemer keeps it and is searched for it.
- `sp_evidence_finds_its_home` — the warden's card opens the evidence closet; an officer's does not, so theirs goes
  to the warden, or to a security locker once the walk to them has come to nothing.
- `sp_evidence_is_filed` — filing puts the items in the closet, shut and locked again.
- `sp_warden_lets_them_out` — a sentence that has run out clears the record at the cell door, and the empty cell
  is shut again afterwards.
- `sp_warden_calls_an_escape` — a prisoner out of a running cell goes back on the arrest list, and the cell is freed.
- `sp_warden_minds_the_brig` — a report from elsewhere is left to the officers; one from the brig is taken up.
- `sp_warden_locks_up` — an armoury locker left unlocked on a quiet shift is locked again.
- `sp_arrest_is_not_an_attack` — a report by somebody being arrested, naming the arresting officer, is
  dropped; an actual attacker still gets answered.
- `sp_janitor_leaves_shut_rooms_alone` — a room the janitor cannot get into is set aside as a room, and a
  mess in a room they can walk into is still taken.
- `sp_behaviour_trees` — every SP controller points at a tree that was actually compiled.

```
tools\build\build.bat build --define=UNIT_TESTS
<BYOND>\bin\dd.exe tgstation.dmb -close -trusted -verbose -params log-directory=ci > tests.out
```
Use `UNIT_TESTS`, not `CIBUILDING`: the CI build splits the tests across maps and silently skips these.
`PASS`/`FAIL` lines go to stdout, so capture it; `data/logs/ci/clean_run.lk` says `Success!` when the
whole suite passed. The full suite takes a while, so while working on a few tests, put
`TEST_FOCUS(/datum/unit_test/...)` lines at the bottom of the test file to run just those, and take them
out again afterwards. The station is not populated in a unit-test build. The tests run with a round going,
and seventeen AI crew getting on with their shift in the background made TG's own tests
nondeterministic. SP's tests build whatever they need themselves. Stop any running server first — a live `dd.exe` holds `tgstation.rsc` open and the
compile fails with a confusing "cannot find file" on an unrelated resource.

### Live rounds (for what only emerges in play)
Some things genuinely only show up with a station running — pathing, whether a chef can reach the
coldroom, whether anybody ever walks past a locker. For those, `SSspacestation_sp` keeps a tally of
everything the crew actually manage and prints it every two minutes:

```
SP: tally: bar.served=2 chef.cooked=7 chef.served=3 crew.door_refused=11 crew.pocketed=1
```

That is the difference between "nothing happened" and an answer. `crew.door_refused=11` with
`crew.pocketed=0` says door-trying works and rummaging does not, which is a bug report rather than a
shrug. The same counts are on the Debug tab as **SP: Behaviour Tally**, and in `stat_entry`.

Medbay adds `med.scanned`, `med.treated`, `med.cryo_setup`, `med.cryo_loaded`, `med.cryo_discharged` (and
`med.cryo_lost`), `med.surgical_kit`, `med.surgery` and `med.operations`, plus `crew.checkup` and
`crew.seen_to` from the patients' side. `SP_DEBUG_MEDICAL_PATIENTS` hurts four crew ninety seconds in, so
all of medbay can be watched in one round:

- a cut arm and a burned leg, for the medkit
- a serious case, for cryo
- a broken arm, for the table

The chemist adds `chem.brewed` (batches), `chem.patches` (printed), `chem.stocked` (put in the fridge),
`chem.cryoxadone` (beakers left in cryo) and `chem.buffer` (units drawn into the heater).


**A headless run ends in a segfault, and it means nothing.** `dd.exe` reports every test, prints
`Shutdown complete` with each subsystem closing in order, and then the process dies on final teardown. The
results above it are complete and trustworthy -- there are no runtimes and no hard-deletion warnings before
it. Worth knowing before you go looking for a crash in your own code, as I did.
## Headless test loop
```
tools\build\build.bat build
<BYOND>\bin\dd.exe tgstation.dmb 7777 -trusted -close -logself -params log-directory=sp_test
```
Then read `data/logs/sp_test/{game,runtime}.log`; SP lines are prefixed `SP:`. Kill `dd.exe` before
recompiling, and touch a changed file if the build says "Skipping 'dm' (up to date)".

Use port 7777, not 1337: Razer Synapse's RzSDKServer listens on `127.0.0.1:1337`, and a loopback-bound
socket beats Dream Daemon's wildcard bind, so clients reach Razer and fail the BYOND handshake while
the game server logs nothing at all.

## Upstream touch points (keep this list short)
- `code/controllers/master.dm` — do not sleep the world after init when
  `RESUME_AFTER_INITIALIZATIONS` is set.
- `code/game/machinery/doors/firedoor.dm` — `CanAStarPass` so AI can path through unwelded firelocks.
- `code/datums/station_traits/{neutral,positive}_traits.dm` — null-guard the client argument, which
  AI crew do not have (two traits were throwing a runtime per spawned crew member).
- `code/_compile_options.dm` — the optional `SP_BREACH_DEBUG` and `SP_KITCHEN_DEBUG` flags.
- `tgstation.dme` — include lines for this module.
- Overridden from inside the module rather than edited in place: `/obj/structure/plasticflaps/CanAStarPass`
  (`ai/sp_crew_behaviors.dm`), so JPS stops planning standing mobs through flaps they cannot cross; and
  `/mob/dead/new_player/IsJobUnavailable`, `/datum/controller/subsystem/job/assign_role` and
  `/datum/latejoin_menu/ui_data` (`sp_role_takeover.dm`), so jobs held by AI crew stay open to players.

## Known limitations
- Crew wander randomly inside their areas; no schedules or work objects yet.
- Breach repair patches floors only. Broken walls, windows and airlocks are left alone, and nobody
  re-pressurises the room afterwards.
- Threat detection is line-of-sight and weapon-in-hand only; concealed weapons do not scare anyone.
- Cargo never sells anything, works the mining or materials markets, or handles the express console;
  there are no miners yet. Crates are dragged, so a technician moves one at a time, and a haul that
  has not finished within two minutes is abandoned where it stands rather than blocking the
  quartermaster's paperwork behind it. Nobody goes back for an abandoned crate.
- Machine lookups here deliberately avoid `oview()`. It is sight-limited, so a console one room away
  behind a wall is invisible and the quartermaster would never find their own desk.
- Botanists do not compost, fight pests, or use grafts and the DNA manipulator.
- An antagonist completed a theft in a live round for the first time on 2026-09-21 (`antag.stole`), on a
  station of 32 crew, and that was one sighting: with 17 crew the same scheme found nothing liftable it could
  reach, for the access reasons written up in `docs/02-antagonist-plan.md`. The traitor's kit (2026-10-05)
  answered that: in round `sp_antag6` a quartermaster drew the cards, picked the CMO's hypospray in three
  seconds, hacked three doors and the locker on the way and had it 64 seconds after the scheme began, with two
  witnesses and one record. Five rounds before it each found one thing, now fixed: hacking while wandering,
  a walk sent to a stale destination, a tunnel route with more doors than charges, waiting for charges a card
  never holds, and a spawn inside the confession booth.
- Schemes can only steal, and only from TG's own steal catalogue filtered down to things actually
  liftable (out on a turf, or in a closet this thief can open or break open). Sabotage, framing, killing and
  escape-with-the-loot are not written: `docs/03-antagonists-plan.md`.
- The doorjack holds three charges and regains one every three minutes, so a route with more locked doors than
  that is walked in stages, with a wait on the way; and the pathfinder under a 32-crew load took up to a
  minute to answer a single planning request in these rounds, so a thief can stand thinking for a while before
  setting off. A thief seen taking the item was called out (`crime.theft_seen`) but the theft was never written
  up, only the hacks: the witness had no headset, or the officers' suspect slot was already taken by the
  vandalism report. Either way the thief kept the hypospray.
- The cell was used in a live round on 2026-09-21: *"put Isabelle Leach in Cell 1 for 8 minutes"*, 49
  seconds from the arrest being called, through the chase, the cuffing, the walk and the swap through the
  door. It took five rounds to see, and four of those failed for reasons that had nothing to do with the
  escort: the only officer was in surgery, the suspect was in atmospherics, the suspect was in the Head of
  Personnel's office, and then the arrest turned into a brawl (see below).
- The escalation above red has been seen only as far as the keys. In five rounds with `SP_DEBUG_SECURITY_ALARM`
  (2026-09-24) the head of security raised the alert to red after three attacks and unlocked the warden's
  locker every time; nobody then drew the laser from it or fired lethal, because a quiet shift gives them
  nobody to fire at. The arming order and the fire-mode switch are tested, not yet watched.
- The lawyer takes no orders at all, being in `/datum/job_department/service` rather than security, and so
  running the ordinary crew controller with no security behaviour on it.
- Antagonist theft did not fire on a fresh station until the kit, and the reason was measured rather than
  guessed. The funnel logs where it closed -- `52 catalogued, 15 on the map, 12 with a copy somewhere, 1
  liftable, none of those reachable` -- and then retries that one at a budget nobody could exceed and again
  with every door open: `ablative trenchcoat in Armory, 13 tiles off, budget 220: 21 steps with every door
  open, so it is access`. Not the catalogue, not the lift rule, not the path budget, all of which were
  theorised and all of which were wrong. TG's steal list is a challenge built for a player traitor with an
  emag; a crew member who can open only what their own ID opens will correctly find nothing on it.
- A kill scheme usually fails, and that is the defence working rather than the scheme broken: the target runs
  at the first blow and says who over the radio, medbay mends them, and security has the schemer inside two
  minutes. Nothing in the scheme stops a target running (a player traitor would stun first), the kit has no
  doorjack, so a target inside a department is waited for and then given up, and a schemer in gloves leaves
  no prints on the body for the detective. An assault is two minutes in a cell, the same as a smashed light,
  and the schemer comes out and carries on with their fists.
- Crew stand their ground against a creature only with something of force 10 or more already on them, which
  most of the station never carries; nobody picks a weapon up off a rack, and crew do not use guns. A creature
  is known for hostile by its own AI's target, so a creature driven by a player, or one with no AI, is a threat
  only if it is a xenomorph. A blob is a structure and is not faced at all yet; nothing repairs what a creature
  breaks; nobody evacuates.
- A body too damaged for the paddles (180 brute or burn), or dead past the organs' decay, goes to the morgue:
  nobody repairs a corpse (cryo and surgery on the dead are TG's answer, and not written). A revived patient
  who needs cryo is still walked there with a plain pull, which breaks at corners (the fourth live victim was
  left in the corridor, out of crit, while the medic reached the tube alone); the theatre and cryo trips want
  the escort's straight-step movement. Twice in one live round two officers were refused a pull on a cuffed
  prisoner right after cuffing them, for no reason TG's code shows in isolation; `sp_take_hold_of()` now logs
  every condition when it happens again.
- Morgue-style doors (`/obj/machinery/door/morgue`: the confession booth, the relic closet, the morgue trays' room)
  have no pathfinder rule of their own and so are impassable to JPS when shut, whatever access is offered, and
  the doorjack does not fit them. Anybody put behind one cannot plan a walk anywhere: the fifth live thief was
  spawned onto the chaplain's tile in the confession booth and reported every target on the station as
  unreachable "topology". A late spawn now goes to a corridor (`sp_hallway_spot()`).
- A search takes what the list says and nothing else: the reported item, contraband, weapons on civilians and
  the steal catalogue. Something stolen that is on none of those, and that no witness saw taken, stays with the
  thief. Nothing recovered is ever returned to where it came from; it goes to evidence and stays there. A
  prisoner's own belongings are not put in the brig locker for the sentence, so a released prisoner has nothing
  to collect.
- The warden does not take a prisoner off the arresting officer at the brig door, run the prison wing or
  genpop, or search anybody themselves; the officer who made the arrest does the searching. Nobody takes the
  cuffs off a released prisoner either: an AI prisoner works them off on their own, a player resists them.
- What has been seen live (2026-09-26, six rounds): the search, the filing, the escort with its turn-backs, the
  cell, and the warden letting the prisoner out eight minutes later. The cell shut again afterwards, an escape
  called in, and evidence handed from an officer to the warden are unit-tested but not yet watched -- officers
  open the evidence closet themselves on this TG, so the handover never comes up.
- The greytide's malicious streak is one behaviour (a smashed light tube). Emptying a locker and stashing
  the loot, prying a door, and slips in the hallway are planned, not built.
- Mutagen reliably pushes a plant's instability into the 20-50 band, where stat mutations happen. A
  full species change needs it sustained above 60, which competes with the plant stabilising between
  doses, so new species are occasional rather than routine.
- No hunger/sleep handling (trait-suppressed).
- Without a chemist on the station nobody refills cryoxadone, so the cryo tubes run on whatever beakers the
  round started with.
- Surgery covers bones and tending serious damage. No organ repair, prosthetics or reattached limbs, no
  defibrillation or blood transfusions, and no anesthetic: TG does not penalise operating on somebody
  awake, so patients simply feel it.
- Only brute, burn and bleeding are treated with the medkit. Toxin and suffocation go to cryo or nowhere.
- The chemist makes the basics only: libital and aiuri patches and cryoxadone. No multiver, epinephrine or
  pills, and nothing needing the grinder, cold recipes or catalysts.
- The chemist only tops up the heater at the bench they are brewing at, and only once it runs low. The
  other two benches keep the twenty units each that they started with.
- Medics do not yet collect patches from the chemistry fridge. They treat with what they carry, and players
  can take from the fridge.
- Standing is felt in how people speak to you, shows at the extremes, and is spent on four favours. A fetch
  only finds what is lying loose in the department -- nothing out of a shut locker, a fridge or a vending
  machine -- so a department whose tables are bare has nothing to fetch; a door is held by opening it again
  when it shuts. Directions are stock answers rather than worked out from where the crew member stands. The
  reply links and Talk to have been driven by the stand-in in live rounds, but not yet by a real client.
- Security only have a word with a prankster they happen to meet within fifteen minutes of the prank: nothing
  sends an officer looking, and the HoP's "list" is a line and a note in their own memory, not a record security
  read.
- Mimes are left out of conversation rather than given pantomime lines of their own.
- Nothing an assistant does gets through a door, starts a fight, or puts anything in anybody's face.
  Hacking, slips and lube are antagonist territory rather than theirs.

## Next
- Five minutes with a real client, when there is time. The stand-in has played the player's side in live rounds;
  what it cannot show is the chat window drawing a reply link and a click reaching the server.
- Fetching out of lockers, fridges and vendors, so a favour does not depend on what happens to be on a table.
