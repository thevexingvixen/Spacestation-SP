// Spacestation SP — singleplayer fork defines.
// Everything SP-specific lives under code/modules/spacestation_sp/ so it can be rebased onto upstream.

/// Trait source for anything the SP crew controller adds to its pawn.
#define SP_CREW_TRAIT "spacestation_sp_crew"

// --- Blackboard keys -------------------------------------------------------------------------

/// Title of the job this AI crew member was spawned as (string).
#define BB_SP_JOB_TITLE "sp_job_title"
/// The /area this crew member considers "home" (their department).
#define BB_SP_HOME_AREA "sp_home_area"
/// List of /area typepaths this crew member wanders between. Null = the home area and its subtypes.
#define BB_SP_WANDER_AREAS "sp_wander_areas"
/// Turf we are currently wandering towards.
#define BB_SP_WANDER_TARGET "sp_wander_target"
/// Cooldown key between wander legs.
#define BB_SP_WANDER_COOLDOWN "sp_wander_cooldown"

/// Someone who said our name and nothing else; the social subtree looks up ("Yes, Tom?") and clears it.
#define BB_SP_ATTENTION_TARGET "sp_attention_target"
/// When we may next take up something said to us, so a burst of lines gets one answer rather than one each.
#define BB_SP_GREET_COOLDOWN "sp_greet_cooldown"

/// Health value below which crew consider themselves hurt and head for medbay.
#define BB_SP_HURT_THRESHOLD "sp_hurt_threshold"
/// Turf in medbay we are walking to when hurt.
#define BB_SP_MEDBAY_TARGET "sp_medbay_target"
/// Cooldown key for shouting for help.
#define BB_SP_HELP_COOLDOWN "sp_help_cooldown"
/// Cooldown key between attempts to walk to medbay (so a failed path does not thrash every tick).
#define BB_SP_MEDBAY_COOLDOWN "sp_medbay_cooldown"

/// Medical: the mob we are treating.
#define BB_SP_PATIENT "sp_patient"

/// Patient side: the medic looking after us, and the world.time until which we hold still for them.
#define BB_SP_CARER "sp_carer"
#define BB_SP_CARE_UNTIL "sp_care_until"
/// Patient side: cooldown between trips to medbay to have a minor injury looked at.
#define BB_SP_CHECKUP_COOLDOWN "sp_checkup_cooldown"
/// Brute plus burn at which a crew member with nothing better to do goes to have it looked at.
#define SP_CHECKUP_DAMAGE 15
/// How long a patient waits in medbay to be seen before giving up on it.
#define SP_CHECKUP_PATIENCE (2 MINUTES)

/// Prefix all SP game-log lines so they are easy to grep in data/logs/*/game.log
#define log_sp(msg) log_game("SP: " + (msg))

// --- Threats, attacks and incident reporting -------------------------------------------------

/// A nearby mob wielding a weapon (set by sp_scan_threats, cleared when out of sight for a while).
#define BB_SP_THREAT "sp_threat"
/// world.time we last saw the threat.
#define BB_SP_THREAT_SEEN_AT "sp_threat_seen_at"
/// Cooldown key for warning an armed person.
#define BB_SP_THREAT_WARN_COOLDOWN "sp_threat_warn_cooldown"
/// Distance band (blackboard values) kept from an armed person.
#define BB_SP_THREAT_MIN_DISTANCE "sp_threat_min_distance"
#define BB_SP_THREAT_MAX_DISTANCE "sp_threat_max_distance"
/// The mob that last attacked us (cleared by sp_expire_attacker).
#define BB_SP_ATTACKER "sp_attacker"
/// world.time we were last attacked.
#define BB_SP_ATTACKED_AT "sp_attacked_at"
/// Cooldown key for reporting an attack.
#define BB_SP_REPORT_COOLDOWN "sp_report_cooldown"
/// Turf we flee towards.
#define BB_SP_FLEE_TARGET "sp_flee_target"
/// Structured record of the last incident we reported (assoc list, SP_INCIDENT_* keys). Read by security who hear us.
#define BB_SP_LAST_INCIDENT "sp_last_incident"

// Security response
/// The suspect security is going after.
#define BB_SP_INCIDENT_TARGET "sp_incident_target"
/// Where the incident was reported from.
#define BB_SP_INCIDENT_LOCATION "sp_incident_location"
/// Cooldown key for acknowledging reports over the radio.
#define BB_SP_ACK_COOLDOWN "sp_ack_cooldown"
/// Security: equipped weapon / restraints.
#define BB_SP_WEAPON "sp_weapon"
#define BB_SP_CUFFS "sp_cuffs"

#define SP_INCIDENT_ATTACKER "attacker"
#define SP_INCIDENT_VICTIM "victim"
#define SP_INCIDENT_TURF "turf"
#define SP_INCIDENT_TIME "time"
/// Incident record: what kind of crime it was (SP_CRIME_*), and who did it, when they are a suspect to look for
/// rather than an attacker to stop.
#define SP_INCIDENT_CRIME "crime"
#define SP_INCIDENT_SUSPECT "suspect"

// --- Crime and witnesses (sp_crime.dm) -------------------------------------------------------------
/// How far away a witness can see a crime from.
#define SP_WITNESS_RANGE 7
/// The chance that a crew member who could see a crime actually notices it.
#define SP_WITNESS_NOTICE_CHANCE 70
/// How much a witness thinks less of the culprit.
#define SP_WITNESS_REPUTATION_HIT -3
/// Kinds of crime, for incident records and the tally.
#define SP_CRIME_THEFT "theft"
#define SP_CRIME_VANDALISM "vandalism"
#define SP_CRIME_TRESPASS "trespass"
/// Security: somebody a crime was reported against, and what they are said to have done. Unlike an attacker,
/// a suspect gets a word and a note on their record rather than a baton (sp_security_confront.bt.json).
#define BB_SP_SUSPECT "sp_suspect"
#define BB_SP_SUSPECT_CRIME "sp_suspect_crime"
/// How many crimes already on a record make the next one an arrest rather than another warning.
#define SP_CRIMES_BEFORE_ARREST 2
/// Until when a witness who just called a crime out keeps quiet about the next one.
#define BB_SP_CRIME_CALLOUT_COOLDOWN "sp_crime_callout_cooldown"
#define SP_CRIME_CALLOUT_COOLDOWN (30 SECONDS)
/// Antagonists: the scheme this crew member is working on (/datum/sp_scheme), if any.
#define BB_SP_SCHEME "sp_scheme"
/// The atom the scheme has us heading for: the thing to steal, or the locker it is in.
#define BB_SP_SCHEME_TARGET "sp_scheme_target"
/// Cooldown between scheme steps.
#define BB_SP_SCHEME_COOLDOWN "sp_scheme_cooldown"
/// How long the theft itself takes once we are standing over the thing.
#define SP_THEFT_TIME (3 SECONDS)
/// Until when a schemer who cannot get at their goal keeps quiet about it in the log.
#define BB_SP_SCHEME_STUCK_LOG "sp_scheme_stuck_log"
#define SP_SCHEME_STUCK_LOG_EVERY (2 MINUTES)

// --- Malicious greytide ----------------------------------------------------------------------------
/// Rolled at spawn: only some assistants have a malicious streak. The rest keep it to harmless pranks.
#define BB_SP_TROUBLEMAKER "sp_troublemaker"
/// The chance an assistant is a troublemaker.
#define SP_TROUBLEMAKER_CHANCE 45
/// A prank with a bit of an edge: a broken light tube. Sits in the same menu as the harmless ones.
#define SP_MISCHIEF_VANDALISM "vandalism"

// --- Engineering -----------------------------------------------------------------------------

/// Turf in the engine room the engineer walks to.
#define BB_SP_ENGINE_TARGET "sp_engine_target"
/// Cooldown key between engine checks.
#define BB_SP_ENGINE_COOLDOWN "sp_engine_cooldown"

// --- Hull breaches ----------------------------------------------------------------------------

/// The space turf we are on our way to patch.
#define BB_SP_BREACH_TARGET "sp_breach_target"
/// The safe floor turf we stand on while patching it.
#define BB_SP_BREACH_STANDPOINT "sp_breach_standpoint"
/// Cooldown between breach repair attempts.
#define BB_SP_BREACH_COOLDOWN "sp_breach_cooldown"
/// Cooldown for announcing a breach over the radio.
#define BB_SP_BREACH_ANNOUNCE_COOLDOWN "sp_breach_announce_cooldown"
/// The RCD we equipped for repairs.
#define BB_SP_RCD "sp_rcd"
/// Assoc list of breach turf -> world.time after which we will try it again.
#define BB_SP_BREACH_IGNORE "sp_breach_ignore"
/// The breach we are currently walking to, and when we started walking.
#define BB_SP_BREACH_ATTEMPT "sp_breach_attempt"
#define BB_SP_BREACH_ATTEMPT_AT "sp_breach_attempt_at"
/// How long an engineer keeps trying to reach one breach before writing it off.
#define SP_BREACH_ATTEMPT_TIMEOUT (90 SECONDS)
/// How long a written-off breach stays ignored.
#define SP_BREACH_IGNORE_TIME (5 MINUTES)

// --- Botany -----------------------------------------------------------------------------------

/// The hydroponics tray we are walking to.
#define BB_SP_TRAY "sp_tray"
/// What we intend to do with it: one of the SP_TRAY_JOB_* values below.
#define BB_SP_TRAY_JOB "sp_tray_job"
/// The tool or seed we equipped for that job.
#define BB_SP_BOTANY_TOOL "sp_botany_tool"
/// Produce lying on the floor that we are about to pick up.
#define BB_SP_PRODUCE "sp_produce"
/// The kitchen table we deliver produce to.
#define BB_SP_DELIVERY_TARGET "sp_delivery_target"
/// The hydroponics table we leave sample produce on.
#define BB_SP_SAMPLE_TABLE "sp_sample_table"
/// A water source we are walking to in order to refill the watering can.
#define BB_SP_WATER_SOURCE "sp_water_source"
/// Cooldowns.
#define BB_SP_BOTANY_COOLDOWN "sp_botany_cooldown"
#define BB_SP_DELIVERY_COOLDOWN "sp_delivery_cooldown"
#define BB_SP_SAMPLE_COOLDOWN "sp_sample_cooldown"

/// Tray jobs, in the order the botanist prefers them.
#define SP_TRAY_JOB_HARVEST "harvest"
#define SP_TRAY_JOB_CLEAR "clear"
#define SP_TRAY_JOB_WEED "weed"
#define SP_TRAY_JOB_WATER "water"
#define SP_TRAY_JOB_PLANT "plant"

/// Botany: a plant another department asked us for, and the area it goes to (medbay asking for aloe).
#define BB_SP_PLANT_REQUEST "sp_plant_request"
#define BB_SP_PLANT_REQUEST_AREA "sp_plant_request_area"
/// Who asked for it, so whatever is delivered can be left for them in particular. The mob itself: the blackboard
/// tracks deletion on its own and treats a weakref as a bug.
#define BB_SP_PLANT_REQUESTER "sp_plant_requester"
/// Set while a load is going to whoever asked rather than the kitchen, so unloading it settles the request wherever it had to be left.
#define BB_SP_REQUEST_DROP "sp_request_drop"
/// The microwave requested produce is being taken to, and the tile to stand on beside it.
#define BB_SP_MICROWAVE "sp_microwave"
#define BB_SP_MICROWAVE_SPOT "sp_microwave_spot"
/// Cooldown between tries at microwaving requested produce, so a broken or unreachable microwave does not hold the delivery up.
#define BB_SP_COOK_COOLDOWN "sp_cook_cooldown"
/// Things somebody left for this crew member in particular: an assoc list of thing -> when to stop looking for it.
#define BB_SP_LEFT_FOR_ME "sp_left_for_me"
/// How long a crew member remembers something was left for them.
#define SP_LEFT_FOR_TIME (20 MINUTES)
/// How long to wait on a microwave before deciding the cook is not going to finish.
#define SP_MICROWAVE_WAIT (30 SECONDS)
/// Until when a patient let go inside medbay may route through its doors on the way back out (sp_see_out()).
#define BB_SP_SHOWN_OUT_UNTIL "sp_shown_out_until"
/// How long that lasts: plenty to walk out of the furthest operating room.
#define SP_SHOWN_OUT_TIME (3 MINUTES)
/// Trays the botanist picked recently, tray -> until when to pass them over, so one they cannot reach does not pin them.
#define BB_SP_TRAY_IGNORE "sp_tray_ignore"
/// Until when a tray job that could not get its tool in hand stays quiet about it.
#define BB_SP_EQUIP_WARNED "sp_equip_warned"

/// How much produce a botanist gathers before walking a delivery to the kitchen.
#define SP_PRODUCE_DELIVERY_BATCH 5

// Deeper botany: extraction, buying and mutation.
/// The seed extractor we are carrying produce to.
#define BB_SP_EXTRACTOR "sp_extractor"
/// Produce we intend to turn into seeds.
#define BB_SP_EXTRACT_ITEM "sp_extract_item"
/// The MegaSeed Servitor we are shopping at.
#define BB_SP_SEED_VENDOR "sp_seed_vendor"
/// A tray we are about to dose with mutagen.
#define BB_SP_MUTATE_TRAY "sp_mutate_tray"
/// Species (seed typepaths) this botanist has grown at least once.
#define BB_SP_KNOWN_SPECIES "sp_known_species"
/// Cooldowns for the slower botany errands.
#define BB_SP_EXTRACT_COOLDOWN "sp_extract_cooldown"
#define BB_SP_SHOP_COOLDOWN "sp_shop_cooldown"
#define BB_SP_MUTATE_COOLDOWN "sp_mutate_cooldown"

/// Instability at which a plant is already likely to mutate on its own; no need to add mutagen.
#define SP_MUTAGEN_INSTABILITY_TARGET 60
/// The tray the botanist has committed to as their current mutation experiment.
#define BB_SP_EXPERIMENT_TRAY "sp_experiment_tray"

// --- Conversation and standing ------------------------------------------------------------------

/// The person we are in a conversation with, whichever of us started it.
#define BB_SP_CHAT_PARTNER "sp_chat_partner"
/// Set when somebody has said something to us that we owe an answer to.
#define BB_SP_CHAT_REPLY_DUE "sp_chat_reply_due"
/// What they said, so the answer can suit it.
#define BB_SP_CHAT_HEARD "sp_chat_heard"
/// When the line we owe an answer to (or a look up for) was said.
#define BB_SP_CHAT_ASKED_AT "sp_chat_asked_at"

/// The shortest gap between two answers from one crew member.
#define SP_REPLY_GAP (3 SECONDS)
/// An answer not given by now is not given at all: "Hello." two minutes late reads as a malfunction.
#define SP_REPLY_STALE (15 SECONDS)

// What a line said to a crew member is after, as far as keywords can tell (sp_speech_intent()).
#define SP_INTENT_INSULT "insult"
#define SP_INTENT_THANKS "thanks"
#define SP_INTENT_FOLLOW "follow"
#define SP_INTENT_WHO "who"
#define SP_INTENT_WHERE_WORK "where_work"
#define SP_INTENT_WHERE "where"
#define SP_INTENT_HELP "help"
#define SP_INTENT_WELLBEING "wellbeing"
#define SP_INTENT_GREETING "greeting"
/// Cooldown before we start another conversation of our own.
#define BB_SP_CHAT_COOLDOWN "sp_chat_cooldown"
/// Cooldown on remarks made to the whole station over common.
#define BB_SP_YAP_COOLDOWN "sp_yap_cooldown"
/// Who we have already introduced ourselves to, so we do not greet the same person every minute.
#define BB_SP_GREETED "sp_greeted"
/// Assoc list of person -> how well we think of them.
#define BB_SP_REPUTATION "sp_reputation"

/// Standing thresholds.
#define SP_REP_FRIENDLY 4
#define SP_REP_HOSTILE -4

// --- Cargo ---------------------------------------------------------------------------------------

/// The cargo console the quartermaster works at.
#define BB_SP_CARGO_CONSOLE "sp_cargo_console"
/// A crate we are hauling, and where we are hauling it to.
#define BB_SP_CRATE "sp_crate"
#define BB_SP_CRATE_DESTINATION "sp_crate_destination"
/// Cooldowns for the quartermaster's paperwork and the shuttle run.
#define BB_SP_ORDER_COOLDOWN "sp_order_cooldown"
#define BB_SP_SHUTTLE_COOLDOWN "sp_shuttle_cooldown"
#define BB_SP_HAUL_COOLDOWN "sp_haul_cooldown"

/// Supply request states.
#define SP_REQUEST_PENDING "pending"
#define SP_REQUEST_ORDERED "ordered"
#define SP_REQUEST_DELIVERED "delivered"
/// Who to tell when we actually pick a requested crate up.
#define BB_SP_CRATE_ANNOUNCE "sp_crate_announce"
/// When the current haul is abandoned if the crate has not reached its destination.
#define BB_SP_HAUL_DEADLINE "sp_haul_deadline"
/// How long one crate may be dragged before we give up on it.
#define SP_HAUL_TIMEOUT (2 MINUTES)
/// Who a crate on its way over is for, kept until it is set down so they can be told where it was left.
#define BB_SP_CRATE_FOR "sp_crate_for"
/// How many tiles back from the first door they cannot open a courier looks for somewhere out of the way to leave a delivery.
#define SP_DROP_STEP_BACK 4

// --- Kitchen ---------------------------------------------------------------------------------------

/// The kitchen table the chef works at: ingredients are piled on it and dishes are assembled beside it.
#define BB_SP_PREP_TABLE "sp_prep_table"
/// The counter finished food is left on for the crew to take.
#define BB_SP_COUNTER "sp_counter"
/// A finished dish we are carrying out to the counter.
#define BB_SP_DISH "sp_dish"
/// The /datum/sp_prep_step we are carrying out, the item it applies to, and where we have to stand.
#define BB_SP_PREP_STEP "sp_prep_step"
#define BB_SP_PREP_ITEM "sp_prep_item"
/// The rest of the load going into the same machine on the same trip.
#define BB_SP_PREP_BATCH "sp_prep_batch"
#define BB_SP_PREP_TARGET "sp_prep_target"
/// The /datum/sp_kitchen_mix we are mixing, the bowl we are mixing it in, and where we are going next.
#define BB_SP_MIX "sp_mix"
#define BB_SP_MIX_BOWL "sp_mix_bowl"
#define BB_SP_MIX_TARGET "sp_mix_target"
/// A cooking machine holding food that has finished cooking.
#define BB_SP_COOK_MACHINE "sp_cook_machine"
/// Where the next load of ingredients is coming from.
#define BB_SP_STOCK_SOURCE "sp_stock_source"
/// Cooldowns for each strand of kitchen work.
#define BB_SP_COOK_COOLDOWN "sp_cook_cooldown"
#define BB_SP_PREP_COOLDOWN "sp_prep_cooldown"
#define BB_SP_MIX_COOLDOWN "sp_mix_cooldown"
#define BB_SP_COLLECT_COOLDOWN "sp_collect_cooldown"
#define BB_SP_STOCK_COOLDOWN "sp_stock_cooldown"
#define BB_SP_SERVE_COOLDOWN "sp_serve_cooldown"
/// Cooldown on asking cargo for another food crate.
#define BB_SP_KITCHEN_SUPPLY_COOLDOWN "sp_kitchen_supply_cooldown"

/// What a prep step does to its ingredient.
/// Use a held tool on it while it sits on the prep table (knife, rolling pin).
#define SP_PREP_TOOL "tool"
/// Lay it on the griddle and switch the griddle on.
#define SP_PREP_GRILL "grill"
/// Open the oven, put it on the tray, close the oven.
#define SP_PREP_BAKE "bake"
/// Feed it to the food processor and run it.
#define SP_PREP_PROCESS "process"

/// Verbose kitchen tracing, enabled by SP_KITCHEN_DEBUG in code/_compile_options.dm.
#ifdef SP_KITCHEN_DEBUG
#define log_kitchen(msg) log_sp("kitchen: " + (msg))
#else
#define log_kitchen(msg)
#endif

/// How many finished dishes may sit on the counter before the chef stops cooking.
#define SP_COUNTER_LIMIT 8
/// How much the chef gathers before walking it back to the prep table.
#define SP_STOCK_ARMFUL 6
/// How many items the chef keeps piled on the prep table.
#define SP_PANTRY_TARGET 14
/// The chef waits at least this long between food crates.
#define SP_KITCHEN_SUPPLY_INTERVAL (6 MINUTES)

// --- Curiosity: roaming, rummaging and trying doors -------------------------------------------------

/// Item typepaths this particular crew member would pocket if they found one. Rolled at spawn.
#define BB_SP_INTERESTS "sp_interests"
/// A locker, crate or box we are on our way to look inside.
#define BB_SP_RUMMAGE_TARGET "sp_rummage_target"
/// Assoc list of container -> world.time after which it is worth another look.
#define BB_SP_RUMMAGE_IGNORE "sp_rummage_ignore"
/// A door we are about to try, and the assoc list of ones we have already found locked.
#define BB_SP_DOOR_TARGET "sp_door_target"
#define BB_SP_DOOR_IGNORE "sp_door_ignore"
/// Somewhere on the station we have wandered off to.
#define BB_SP_ROAM_TARGET "sp_roam_target"
/// Cooldowns for each. All long: this is idle behaviour, not a job.
#define BB_SP_ROAM_COOLDOWN "sp_roam_cooldown"
#define BB_SP_RUMMAGE_COOLDOWN "sp_rummage_cooldown"
#define BB_SP_DOOR_COOLDOWN "sp_door_cooldown"
/// Cooldown on remarking about any of it out loud.
#define BB_SP_NOSY_SPEAK_COOLDOWN "sp_nosy_speak_cooldown"

/// How far a crew member notices something worth a look.
#define SP_CURIOSITY_RANGE 7
/// How long a searched container, or a door found locked, is left alone.
#define SP_RUMMAGE_IGNORE_TIME (10 MINUTES)
#define SP_DOOR_IGNORE_TIME (15 MINUTES)
/// How many things somebody will pocket out of one container.
#define SP_RUMMAGE_TAKE_LIMIT 2
/// How many interests each character rolls.
#define SP_INTEREST_COUNT 4
/// Curiosity: something lying on the floor we fancy, and the ones we have already had our look at.
#define BB_SP_LOOT_TARGET "sp_loot_target"
#define BB_SP_LOOT_IGNORE "sp_loot_ignore"
/// How long we leave a thing on the floor alone once we have decided about it.
#define SP_LOOT_IGNORE_TIME (10 MINUTES)

// --- Bar ---------------------------------------------------------------------------------------------

/// The /datum/sp_cocktail we are making, and the glass we are making it in.
#define BB_SP_DRINK "sp_drink"
#define BB_SP_GLASS "sp_glass"
/// The dispenser holding the next thing that has to go in the glass.
#define BB_SP_DISPENSER "sp_dispenser"
/// The bar counter finished drinks go out on.
#define BB_SP_BAR_COUNTER "sp_bar_counter"
/// Cooldowns for pouring, serving, and fetching more glassware.
#define BB_SP_POUR_COOLDOWN "sp_pour_cooldown"
#define BB_SP_BAR_SERVE_COOLDOWN "sp_bar_serve_cooldown"
#define BB_SP_GLASSWARE_COOLDOWN "sp_glassware_cooldown"

/// How many drinks may stand on the counter untouched before the bartender stops pouring.
#define SP_BAR_COUNTER_LIMIT 5

/// How often the round prints what the AI crew have actually managed to do.
#define SP_TALLY_INTERVAL (2 MINUTES)

/// How many units each part of a house-menu ratio is worth. A drinking glass holds fifty.
#define SP_DRINK_MEASURE 8
/// How many units of a drink a made-to-order glass aims for.
#define SP_DRINK_SERVING 30
/// How deep the bartender will chase a recipe made of other drinks.
#define SP_DRINK_MAX_DEPTH 3
/// The temperature the bar's taps pour at, which gates the reactions that will fire in the glass.
#define SP_DRINK_POUR_TEMP 274.5
/// A drink somebody has asked for by name, and who asked.
#define BB_SP_DRINK_ORDER "sp_drink_order"
#define BB_SP_ORDER_FOR "sp_order_for"
/// Who ordered it, the person rather than the name, so the bartender can have a word with them over it.
#define BB_SP_ORDER_FROM "sp_order_from"
/// Cooldown on a patron asking for something.
#define BB_SP_ORDER_COOLDOWN_PATRON "sp_order_cooldown_patron"

/// Where in our own department we are heading when we are somewhere else.
#define BB_SP_COMMUTE_TARGET "sp_commute_target"
#define BB_SP_COMMUTE_COOLDOWN "sp_commute_cooldown"

// --- Medbay ----------------------------------------------------------------------------------

/// Medical: what the medic decided after looking the patient over (SP_TRIAGE_*).
#define BB_SP_TREATMENT "sp_treatment"
/// Medical: the cryo tube the current patient is going into.
#define BB_SP_CRYO_CELL "sp_cryo_cell"
/// Medical: assoc list of patient => world.time we last ran a health analyzer over them.
#define BB_SP_SCANNED "sp_scanned"
/// Medical: assoc list of patient => world.time until which we leave them be.
#define BB_SP_PATIENT_IGNORE "sp_patient_ignore"
/// Medical: the patient we have been trying to see to, and since when.
#define BB_SP_PATIENT_ATTEMPT "sp_patient_attempt"
#define BB_SP_PATIENT_ATTEMPT_AT "sp_patient_attempt_at"
/// Medical: the next cryo setup job, and what it is done to.
#define BB_SP_CRYO_TASK "sp_cryo_task"
#define BB_SP_CRYO_TARGET "sp_cryo_target"
/// Medical: the setup target we have been working towards, and since when.
#define BB_SP_CRYO_ATTEMPT "sp_cryo_attempt"
#define BB_SP_CRYO_ATTEMPT_AT "sp_cryo_attempt_at"
/// Medical: world.time before which cryo setup is not looked at again.
#define BB_SP_CRYO_SETUP_RETRY "sp_cryo_setup_retry"

/// What triage decides to do with a patient.
#define SP_TRIAGE_NONE "none"
#define SP_TRIAGE_TREAT "treat"
#define SP_TRIAGE_CRYO "cryo"

/// Cryo setup jobs, in the order they need doing.
#define SP_CRYO_TASK_GET_WRENCH "fetch a wrench"
#define SP_CRYO_TASK_CONNECT_GAS "connect the gas"
#define SP_CRYO_TASK_FREEZER "set the freezer"
#define SP_CRYO_TASK_GET_BEAKER "fetch a cryoxadone beaker"
#define SP_CRYO_TASK_LOAD_BEAKER "load a beaker"

/// Brute or burn a patient needs before a medic bothers with the medkit.
#define SP_TREAT_DAMAGE 10
/// Brute plus burn at which a patient goes in the cryo tube instead.
#define SP_CRYO_DAMAGE 50
/// Toxin plus suffocation damage that sends a patient to cryo: no medkit touches either.
#define SP_CRYO_INTERNAL_DAMAGE 30
/// How far a medic out and about notices somebody hurt.
#define SP_MEDIC_SIGHT 7
/// How long a scan stays current before a player who walks into medbay is looked over again.
#define SP_RESCAN_TIME (10 MINUTES)
/// How long a patient we could not get to, or could not help, is left alone.
#define SP_PATIENT_IGNORE_TIME (3 MINUTES)
/// How long we keep trying to see to one patient before giving up on them.
#define SP_PATIENT_ATTEMPT_TIMEOUT (90 SECONDS)
/// Most rounds of treatment one visit gets: every limb twice over, and some.
#define SP_TREAT_MAX_ROUNDS 14
/// Gas a cryo loop needs before it is worth putting anyone in. The tube itself gives up below 5 mol.
#define SP_CRYO_MIN_MOLES 10
/// Cryoxadone left in a beaker before it counts as spent.
#define SP_CRYO_MIN_REAGENT 5
/// How long cryo setup waits after a job went wrong, or when there was nothing to do.
#define SP_CRYO_SETUP_RETRY_TIME (2 MINUTES)
#define SP_CRYO_SETUP_IDLE_TIME (20 SECONDS)
/// How long we keep working towards one setup job before giving up on it.
#define SP_CRYO_ATTEMPT_TIMEOUT (60 SECONDS)
/// How long an AI patient is asked to stay in the tube. A working tube keeps them regardless.
#define SP_CRYO_STAY (10 MINUTES)

/// Surgery: a surgeon puts the patient on the operating table.
#define SP_TRIAGE_SURGERY "surgery"
/// Medical: the operating table the current patient is going on, and the tray we are fetching tools from.
#define BB_SP_OPTABLE "sp_optable"
#define BB_SP_SURGERY_TRAY "sp_surgery_tray"
/// Medical: the tile to stand on to reach that tray (sp_reach_spot).
#define BB_SP_SURGERY_TRAY_SPOT "sp_surgery_tray_spot"
/// Medical: cooldown between trips to the theatre for surgical tools.
#define BB_SP_SURGICAL_KIT_COOLDOWN "sp_surgical_kit_cooldown"
/// Most operations one visit to the table gets before the surgeon closes up and lets the patient go.
#define SP_SURGERY_MAX_STEPS 12
/// Medical restock: the locker or crate being emptied, the ones already looked in, and the waits between
/// a trip, an ask to cargo and an ask to botany.
#define BB_SP_RESTOCK_TARGET "sp_restock_target"
#define BB_SP_RESTOCK_IGNORE "sp_restock_ignore"
#define BB_SP_RESTOCK_COOLDOWN "sp_restock_cooldown"
#define BB_SP_CARGO_ASK_COOLDOWN "sp_cargo_ask_cooldown"
#define BB_SP_BOTANY_ASK_COOLDOWN "sp_botany_ask_cooldown"
/// Uses of treatment (stack charges plus patches) a medic wants on them before they go looking for more.
#define SP_MEDIC_LOW_SUPPLIES 8
/// How much a medic takes out of one locker.
#define SP_RESTOCK_TAKE_LIMIT 4
/// How long a looked-in locker is left alone, and how long between asking cargo or botany for more.
#define SP_RESTOCK_IGNORE_TIME (5 MINUTES)
#define SP_CARGO_ASK_TIME (10 MINUTES)
#define SP_BOTANY_ASK_TIME (10 MINUTES)

/// How long a surgeon leaves a patient waiting while they go and fetch the tools for the job.
#define SP_FETCH_TOOLS_TIME (45 SECONDS)

// --- Chemistry -------------------------------------------------------------------------------

/// Chemist: what they are making next, and in what form (SP_CHEM_FORM_*).
#define BB_SP_CHEM_PRODUCT "sp_chem_product"
#define BB_SP_CHEM_FORM "sp_chem_form"
/// Chemist: the tile to brew from, and the three machines within reach of it.
#define BB_SP_CHEM_BENCH "sp_chem_bench"
#define BB_SP_CHEM_DISPENSER "sp_chem_dispenser"
#define BB_SP_CHEM_HEATER "sp_chem_heater"
#define BB_SP_CHEM_MASTER "sp_chem_master"
/// Chemist: where finished medicine is going.
#define BB_SP_CHEM_DROP "sp_chem_drop"
/// Chemist: world.time before which the order board is not looked at again.
#define BB_SP_CHEM_IDLE_UNTIL "sp_chem_idle_until"

/// What a chemist order comes out as.
#define SP_CHEM_FORM_PATCH "patch"
#define SP_CHEM_FORM_BEAKER "beaker"
/// Buffer, drawn into the bench's heater for the brews after it.
#define SP_CHEM_FORM_HEATER "heater"

/// How deep the planner follows a recipe made of other recipes.
#define SP_BREW_MAX_DEPTH 4
/// A reaction making less than this, in units a second, at room temperature gets the heater.
#define SP_BREW_SLOW_RATE 2
/// The longest one stage of a brew is waited on.
#define SP_BREW_STAGE_TIMEOUT (60 SECONDS)
/// Patches of each kind kept in the chemistry fridge.
#define SP_CHEM_PATCH_STOCK 4
/// Units of medicine in each printed patch.
#define SP_CHEM_PATCH_UNITS 9
/// Cryoxadone for the tubes, in units, below which the chemist makes more.
#define SP_CRYOXADONE_LOW 40
/// Units of either buffer in the bench's heater below which the chemist brews more before anything else. A
/// batch of libital takes seven, and a brew that runs short of buffer mid-reaction comes out a third pure.
#define SP_CHEM_BUFFER_LOW 12
/// How long the chemist leaves the order board alone when there is nothing to make.
#define SP_CHEM_IDLE_TIME (1 MINUTES)
/// A short wait after a delivery run that did not work out, so an unreachable fridge is not walked at every tick.
#define BB_SP_CHEM_DELIVER_COOLDOWN "sp_chem_deliver_cooldown"

// --- Greytide: assistants and their mischief ---------------------------------------------------

/// Assistant: world.time before which they will not think about another prank.
#define BB_SP_MISCHIEF_NEXT "sp_mischief_next"
/// Assistant: the prank planned (SP_MISCHIEF_*), what it is done to, and the tile to do it from.
#define BB_SP_MISCHIEF "sp_mischief"
#define BB_SP_MISCHIEF_TARGET "sp_mischief_target"
#define BB_SP_MISCHIEF_SPOT "sp_mischief_spot"
/// Assistant: set only while a prank is under way, so a chat does not interrupt it halfway.
#define BB_SP_PRANKING "sp_pranking"
/// Assistant: TRUE once they have their gloves and a tool from tool storage, or have given up on it.
#define BB_SP_GEARED_UP "sp_geared_up"
/// Assistant: the item being fetched from tool storage, the tile to reach it from, and trips made so far.
#define BB_SP_GEAR_TARGET "sp_gear_target"
#define BB_SP_GEAR_SPOT "sp_gear_spot"
#define BB_SP_GEAR_TRIPS "sp_gear_trips"

/// The pranks. The tally counts each one as tide.<name>.
#define SP_MISCHIEF_GRAFFITI "graffiti"
#define SP_MISCHIEF_LIGHTS "lights"
#define SP_MISCHIEF_KNOCK "knock"
#define SP_MISCHIEF_BELL "bell"
#define SP_MISCHIEF_HONK "honk"

/// How long an assistant goes between pranks, and how soon they look again when there was nothing to do.
#define SP_MISCHIEF_INTERVAL_MIN (3 MINUTES)
#define SP_MISCHIEF_INTERVAL_MAX (6 MINUTES)
#define SP_MISCHIEF_RETRY_TIME (1 MINUTES)
/// Chance an assistant who could pull a prank actually bothers, each time one comes round.
#define SP_MISCHIEF_MOOD_CHANCE 60
/// How far an assistant looks for somewhere to pull a prank.
#define SP_MISCHIEF_RANGE 9
/// How long the lights stay off before "just kidding".
#define SP_MISCHIEF_DARK_TIME (6 SECONDS)
/// Things an assistant takes from one locker, which they then leave hanging open.
#define SP_GREYTIDE_TAKE_LIMIT 3
/// Trips to tool storage before an assistant stops bothering: gloves, a tool, and one spare.
#define SP_GEAR_MAX_TRIPS 3

// --- Command: what the head of security tells everyone else -------------------------------------

/// An order the speaker just gave, read off their blackboard by whoever hears them (see on_pre_hear).
/// Orders travel exactly the way crime reports do: nothing structured is ever put in the spoken text.
#define BB_SP_LAST_ORDER "sp_last_order"
#define SP_ORDER_KIND "kind"
#define SP_ORDER_TIME "time"
#define SP_ORDER_WHERE "where"
#define SP_ORDER_ISSUER "issuer"
/// How long an order stays fresh for a listener to pick up, the same window incidents use.
#define SP_ORDER_FRESH (5 SECONDS)

/// The orders themselves. The tally counts each one as sec.order_<kind>.
#define SP_ORDER_MEETING "meeting"
#define SP_ORDER_ARM "arm"
#define SP_ORDER_LETHAL "lethal"
#define SP_ORDER_STAND_DOWN "stand_down"

/// Receiver side: where to be, until when, and what they were told to carry.
#define BB_SP_MEETING_SPOT "sp_meeting_spot"
#define BB_SP_MEETING_UNTIL "sp_meeting_until"
#define BB_SP_ARM_ORDER "sp_arm_order"
#define BB_SP_USE_LETHALS "sp_use_lethals"

/// Issuer side.
#define BB_SP_MEETING_COOLDOWN "sp_meeting_cooldown"
#define BB_SP_BRIEFED "sp_briefed"
/// Attacks the head of security has heard about, which is what moves them up the alert ladder.
#define BB_SP_VIOLENCE_SEEN "sp_violence_seen"

/// How long everyone stands about at a briefing, and how close counts as attending it.
#define SP_MEETING_TIME (45 SECONDS)
#define SP_MEETING_DIST 3
/// How long the head of security leaves it between briefings.
#define SP_MEETING_COOLDOWN (8 MINUTES)
/// Attacks heard before the alert goes up. This fork has no yellow: the ladder is green, blue, red, delta.
#define SP_ALERT_BLUE_AFTER 1
#define SP_ALERT_RED_AFTER 3

/// The locker an officer is walking to in order to draw their kit.
#define BB_SP_ARM_LOCKER "sp_arm_locker"
/// How long rifling a belt out of a locker takes.
#define SP_ARM_TIME (3 SECONDS)

/// The armoury locker the head of security is walking over to unlock. Only they and the warden can.
#define BB_SP_ARMOURY_TARGET "sp_armoury_target"
/// What an officer drawing a kit is actually after, so one pair of leaves serves the belt and the armoury.
#define BB_SP_ARM_WANTED "sp_arm_wanted"

/// A cell sentence: this long for each crime already on the record, capped short of the brig door timer's
/// own MAX_TIMER (15 minutes), which clamps silently -- a sentence it truncates would be a quiet lie.
#define SP_SENTENCE_PER_CRIME (2 MINUTES)
#define SP_SENTENCE_MAX (10 MINUTES)

/// The cell an officer is walking a prisoner to, and the turf inside it they are steering them onto.
#define BB_SP_CELL "sp_cell"
#define BB_SP_CELL_SPOT "sp_cell_spot"
/// How long a prisoner being walked to a cell stays put for the officer holding them. AI crew only:
/// sp_hold_still() has no purchase on a player, who is free to walk off mid-escort.
#define SP_ESCORT_TIME (3 MINUTES)
/// How many times the escort has taken hold of the prisoner, and how many lost holds are put up with.
#define BB_SP_ESCORT_RETAKES "sp_escort_retakes"
#define SP_ESCORT_MAX_RETAKES 6
/// Where the escort's walk is going just now: the cell, or back to a prisoner who has been lost on the way.
#define BB_SP_ESCORT_GOAL "sp_escort_goal"

/// Rate limit on the progress line for a kit trip, so a long walk says so without filling the log.
#define BB_SP_ARM_REPORT "sp_arm_report"

/// The suspect an officer is arresting because the confrontation ladder said so, rather than because they
/// attacked anybody. That arrest is never carried out with lethal force whatever standing orders say. It holds
/// the mob itself, so a genuine attacker who takes over as the target is not covered by it.
#define BB_SP_ARREST_NONLETHAL "sp_arrest_nonlethal"
/// The kit finder's patience with one locker: re-entries that brought the officer no closer, the distance
/// last time, and lockers given up on for a while. One bad locker used to hold an officer for a whole round.
#define BB_SP_ARM_TRIES "sp_arm_tries"
#define BB_SP_ARM_LAST_DIST "sp_arm_last_dist"
#define BB_SP_ARM_IGNORE "sp_arm_ignore"
#define SP_ARM_MAX_TRIES 12
#define SP_ARM_IGNORE_TIME (5 MINUTES)

/// The timestamp of the last order this crew member acted on, so each order is taken once. Anything else the
/// issuer says while the order is still fresh is then heard normally instead of being swallowed as the order.
#define BB_SP_LAST_ORDER_HEARD "sp_last_order_heard"

/// The person an officer is walking to a cell. A key of its own, because the escort used to read INCIDENT_TARGET,
/// which any report arriving mid-walk overwrites -- swapping the prisoner for whoever that report named.
#define BB_SP_PRISONER "sp_prisoner"
/// The tile just outside the cell door, where the officer ends up once they have swapped the prisoner inside.
#define BB_SP_CELL_OUTSIDE "sp_cell_outside"

/// When we first failed to reach the suspect we are trying to have a word with.
#define BB_SP_SUSPECT_SINCE "sp_suspect_since"
/// How long an officer keeps trying to reach a suspect before calling it in and letting it go.
#define SP_SUSPECT_PATIENCE (60 SECONDS)

/// When we last said out loud that a suspect had gone somewhere we cannot follow.
#define BB_SP_LOST_THEM_AT "sp_lost_them_at"
#define SP_LOST_THEM_GAP (45 SECONDS)

// --- Janitor -------------------------------------------------------------------------------------

/// The mess we are on our way to clean.
#define BB_SP_MESS "sp_mess"
/// Messes we could not get to: mess -> when to consider it again.
#define BB_SP_MESS_IGNORE "sp_mess_ignore"
/// Whole areas we could not get into. One stain in atmospherics is every stain in atmospherics: a janitor
/// with no access spent a round working through them one 45-second timeout at a time.
#define BB_SP_AREA_IGNORE "sp_area_ignore"
/// The mess we are currently trying to reach, and when we set off for it.
#define BB_SP_MESS_ATTEMPT "sp_mess_attempt"
#define BB_SP_MESS_ATTEMPT_AT "sp_mess_attempt_at"
/// A mop lying about that we are walking over to pick up.
#define BB_SP_MOP "sp_mop"
/// Where we are going to fill the mop, and the one in our own office to fall back on.
#define BB_SP_WATER "sp_water"
#define BB_SP_WATER_HOME "sp_water_home"
/// The last thing we said about having no work, and when, so a quiet janitor says it once rather than
/// every three seconds. A janitor who does nothing for a whole round should say why in the log.
#define BB_SP_JANI_NOTE "sp_jani_note"
#define BB_SP_JANI_NOTE_AT "sp_jani_note_at"
#define SP_JANI_NOTE_GAP (60 SECONDS)
/// Litter worth picking up by hand rather than mopping: a banana peel, a dropped wrapper.
#define BB_SP_LITTER "sp_litter"
/// Litter we could not get to, and the one we are trying for. A single unreachable wrapper starved the
/// mopping for a whole round: litter outranks mess, so it kept winning and kept failing.
#define BB_SP_LITTER_IGNORE "sp_litter_ignore"
#define BB_SP_LITTER_ATTEMPT "sp_litter_attempt"
#define BB_SP_LITTER_ATTEMPT_AT "sp_litter_attempt_at"
#define SP_LITTER_ATTEMPT_TIMEOUT (20 SECONDS)

/// How far a janitor will walk for a mess, and how much further maintenance has to be to be worth it.
#define SP_MESS_RANGE 14
#define SP_MESS_MAINT_PENALTY 10
/// How long a mess nobody could reach is left alone, and how long we try before writing it off.
#define SP_MESS_IGNORE_TIME (3 MINUTES)
#define SP_MESS_ATTEMPT_TIMEOUT (45 SECONDS)
/// How far a janitor looks, once at the start of the shift, for a sink to fall back on.
#define SP_MOP_HOME_RANGE 30
/// A mop is fetched from anywhere on the station; litter is only picked up close by.
#define SP_MOP_SEARCH_RANGE 60
#define SP_LITTER_RANGE 7
/// How long one mopping may take before it is written off. TG's own mopping is a second and a half.
#define SP_MOP_TIMEOUT (30 SECONDS)
/// Below this much liquid a mop cleans nothing: mop.dm gives up under 0.1 and says so.
#define SP_MOP_DRY 1

// --- Clown ---------------------------------------------------------------------------------------

/// Cooldowns on the clown's three habits.
#define BB_SP_HONK_COOLDOWN "sp_honk_cooldown"
#define BB_SP_PEEL_COOLDOWN "sp_peel_cooldown"
#define BB_SP_BANANA_COOLDOWN "sp_banana_cooldown"
/// How close somebody has to be to be worth honking at.
#define SP_CLOWN_HONK_RANGE 5

// --- Written dialogue ----------------------------------------------------------------------------

/// The dialogue thread we started and are running. The thread says both sides' lines itself.
#define BB_SP_THREAD "sp_thread"
/// The thread somebody else is running with us in it, so we are not picked for another conversation.
#define BB_SP_IN_THREAD "sp_in_thread"

/// What a crew member remembers of people: key -> entry. A player is filed under their mind, so a new body
/// does not reset what the crew know of them; a crew member under their name. See sp_memory_of().
#define BB_SP_MEMORY "sp_memory"
/// Fields of a memory entry.
#define SP_MEM_NAME "name"
#define SP_MEM_TALKED "talked"
#define SP_MEM_RECENT "recent"
#define SP_MEM_FACTS "facts"

/// How long a player has to pick a reply before the conversation takes the silence as an answer.
#define SP_DIALOGUE_ANSWER_TIME (30 SECONDS)
/// The longest any one conversation may run, however it is written.
#define SP_DIALOGUE_MAX_TIME (2 MINUTES)

/// Fields of a station event, the things the crew talk about afterwards (sp_station_event()).
#define SP_EVENT_TAG "tag"
#define SP_EVENT_AREA_NAME "area"
#define SP_EVENT_TIME "time"
/// Who did it, by name, where anybody is to blame: the assistant who smashed the light.
#define SP_EVENT_WHO "who"
/// How long something that happened stays worth talking about.
#define SP_EVENT_MEMORY (15 MINUTES)

/// Where the dialogue files live.
#define SP_DIALOGUE_PATH "strings/spacestation_sp/dialogue/"
/// The edge that ends a thread. No node may be called this.
#define SP_DIALOGUE_END "end"
/// How long a line is left hanging before the next one, unless the node says otherwise.
#define SP_DIALOGUE_GAP (3 SECONDS)
/// How many dialogues back a crew member remembers, and the most lines one thread may run to.
#define SP_DIALOGUE_MEMORY 5
#define SP_DIALOGUE_MAX_LINES 12
/// How far apart two people can drift before the conversation is over.
#define SP_DIALOGUE_RANGE 5

/// A player we have just been talking to, and until when they keep our attention. While they are still about we
/// neither start small talk with a colleague nor get drawn into one (engaged_with_player()).
#define BB_SP_ENGAGED_WITH "sp_engaged_with"
#define BB_SP_ENGAGED_UNTIL "sp_engaged_until"
#define SP_ENGAGED_TIME (20 SECONDS)

// What else a player may ask a crew member for by speaking (sp_speech_intent()).
#define SP_INTENT_DOOR "door"
#define SP_INTENT_DOCTOR "doctor"

// --- Favours: standing spent on things the crew do for you (ai/sp_favour_behaviors.dm) ------------------

#define SP_FAVOUR_FOLLOW "follow"
#define SP_FAVOUR_DOOR "door"
#define SP_FAVOUR_FETCH "fetch"
#define SP_FAVOUR_DOCTOR "doctor"
/// The favour in hand: which one, for whom, until when, what it concerns (a door, a thing), and how far along.
#define BB_SP_FAVOUR "sp_favour"
#define BB_SP_FAVOUR_FOR "sp_favour_for"
#define BB_SP_FAVOUR_UNTIL "sp_favour_until"
#define BB_SP_FAVOUR_TARGET "sp_favour_target"
#define BB_SP_FAVOUR_STAGE "sp_favour_stage"
/// The closest a favour's walk has come, and when it last got closer: one that stops closing in is given up.
#define BB_SP_FAVOUR_BEST_DIST "sp_favour_best_dist"
#define BB_SP_FAVOUR_PROGRESS_AT "sp_favour_progress_at"
#define SP_FAVOUR_STUCK (20 SECONDS)
/// How long each favour is given.
#define SP_FAVOUR_FOLLOW_TIME (3 MINUTES)
#define SP_FAVOUR_DOOR_TIME (45 SECONDS)
#define SP_FAVOUR_FETCH_TIME (150 SECONDS)
/// How near the person asking a door has to be, to be "this door".
#define SP_FAVOUR_DOOR_RANGE 3
/// Further off than this, the person a favour is for has gone elsewhere.
#define SP_FAVOUR_LOST_RANGE 12

// --- Searches, confiscation and the warden (sp_search.dm, ai/sp_warden_behaviors.dm) ------------------

/// What a witness saw taken, when the crime was a theft: the item itself, so an officer can ask for it back by name.
#define SP_INCIDENT_ITEM "item"
/// The item a suspect was reported taking, kept alongside BB_SP_SUSPECT.
#define BB_SP_SUSPECT_ITEM "sp_suspect_item"
/// Somebody we have already patted down this arrest.
#define BB_SP_SEARCHED "sp_searched"
/// How long a pat-down takes, and how long a thief is given to hand something over before it is taken.
#define SP_SEARCH_TIME (3 SECONDS)
#define SP_LOOT_DEMAND_TIME (4 SECONDS)
/// Things confiscated and not yet filed, where they are going, and how many walks there have come to nothing.
#define BB_SP_EVIDENCE "sp_evidence"
#define BB_SP_EVIDENCE_HOME "sp_evidence_home"
#define BB_SP_EVIDENCE_TRIES "sp_evidence_tries"
/// After this many walks to whoever keeps evidence that came to nothing, a security locker will do.
#define SP_EVIDENCE_MAX_TRIES 4

/// A prisoner's entry in SSspacestation_sp.prisoners: who, which cell, until when, and who put them there.
#define SP_PRISONER_WHO "who"
#define SP_PRISONER_CELL "cell"
#define SP_PRISONER_UNTIL "until"
#define SP_PRISONER_OFFICER "officer"
/// The cell the warden is walking to, what for, and where to stand.
#define BB_SP_CELL_DUTY "sp_cell_duty"
#define BB_SP_CELL_DUTY_KIND "sp_cell_duty_kind"
#define BB_SP_CELL_DUTY_SPOT "sp_cell_duty_spot"
#define SP_CELL_DUTY_RELEASE "release"
#define SP_CELL_DUTY_RESET "reset"
/// How far from a cell's inside tile still counts as in the cell.
#define SP_CELL_REACH 3

// --- Bodies (sp_body.dm, ai/sp_body_behaviors.dm) -------------------------------------------------------

/// Incident record: the dead, when the report is of a body found (a weakref). Medbay comes to it; security treats it as a scene.
#define SP_INCIDENT_BODY "body"
/// A crime record entry for whoever the detective's reading of a scene names.
#define SP_CRIME_MURDER "murder"
/// Medic: the body we are seeing to, and when we took it on.
#define BB_SP_BODY "sp_body"
#define BB_SP_BODY_AT "sp_body_at"
/// Medic: the morgue tray a body is going to, and the tile beside its tray to stand on.
#define BB_SP_MORGUE "sp_morgue"
#define BB_SP_MORGUE_SPOT "sp_morgue_spot"
/// Detective: the body whose scene we are going to look over, when we took it on, the tile it lay on, and what we walk to.
#define BB_SP_SCENE "sp_scene"
#define BB_SP_SCENE_AT "sp_scene_at"
#define BB_SP_SCENE_TURF "sp_scene_turf"
#define BB_SP_SCENE_GOAL "sp_scene_goal"
/// How long a medic or the detective keeps trying to reach a body before giving up on it.
#define SP_BODY_CALL_TIME (5 MINUTES)
/// A body still lying where it was is called out again after this.
#define SP_BODY_REPORT_AGAIN (3 MINUTES)
/// How far round the dead the detective looks for what was dropped.
#define SP_SCENE_RANGE 3

// --- Combat: creatures, and crew who stand their ground (sp_combat.dm, ai/sp_combat_behaviors.dm) ------

/// The least force something carried must have before a crew member will face a creature with it.
#define SP_FIGHT_MIN_FORCE 10
/// The least a creature's bite must do before it counts as a danger: a carp does 20, a rat 5, a mouse nothing.
#define SP_CREATURE_MIN_DAMAGE 8
/// A creature already called in by somebody is not called in again by anybody for this long.
#define SP_CREATURE_REPORT_GAP (30 SECONDS)
/// A crime record entry for somebody taken in for violence, so there is a sentence to serve.
#define SP_CRIME_ASSAULT "assault"
/// How long before the same prisoner is written up for violence again.
#define SP_ASSAULT_REFILE (5 MINUTES)
/// Killer: the closets already tried for the body, so a walk that fails moves on to another.
#define SP_HIDE_TRIES 3

// --- The kill scheme (sp_antagonist.dm, ai/sp_antagonist_behaviors.dm) ----------------------------------

/// What kind of scheme a kit is for.
#define SP_SCHEME_STEAL "steal"
#define SP_SCHEME_KILL "kill"
/// Killer: when the scheme was handed out, and when the first blow landed on the current attempt.
#define BB_SP_KILL_SINCE "sp_kill_since"
#define BB_SP_STRIKE_SINCE "sp_strike_since"
/// Killer: no new attempt before this, after one was broken off.
#define BB_SP_KILL_COOLDOWN "sp_kill_cooldown"
/// Killer: the closet the body is going into, and the tile beside it to stand on.
#define BB_SP_HIDE_CLOSET "sp_hide_closet"
#define BB_SP_HIDE_SPOT "sp_hide_spot"
/// How long a killer follows a target without an opening before picking another.
#define SP_KILL_PATIENCE (5 MINUTES)
/// How long one attempt may take once the first blow has landed, chasing included.
#define SP_STRIKE_TIME (30 SECONDS)
/// How long a killer lies low after breaking an attempt off.
#define SP_KILL_RETRY (1 MINUTES)
/// How far from the body a killer looks for a closet to put it in.
#define SP_HIDE_RANGE 20

// --- The traitor's kit (sp_antagonist.dm) ---------------------------------------------------------------

/// The door a thief is hacking open just now, so a dozen bumps against it are one hack and not twelve.
#define BB_SP_JACKING_DOOR "sp_jacking_door"
/// TRUE while the scheme's own walk is running (move_to_target/sp_reported/sp_scheme): the one walk hacks are for.
#define BB_SP_SCHEME_WALK "sp_scheme_walk"
/// TRUE when that walk needs the kit: our own card opens no route to the target, the doorjack does (sp_plan_scheme_walk).
#define BB_SP_SCHEME_NEEDS_KIT "sp_scheme_needs_kit"
/// The access list the scheme's walk was planned with (sp_scheme_walk_plan()), which is what the pathfinder gets on it.
#define BB_SP_SCHEME_WALK_ACCESS "sp_scheme_walk_access"
/// When the report that put a suspect on an officer's list was made, so three officers hearing it file one note.
#define BB_SP_SUSPECT_SEEN_AT "sp_suspect_seen_at"
/// How long a hacked door is left alone after the attempt, successful or not.
#define SP_JACK_RETRY (10 SECONDS)
/// How long a hack takes to show: TG's 0.6 second timer, then the door's own opening animation.
#define SP_JACK_SETTLE (2 SECONDS)

/// A call on the radio for another department's help, read off the caller as incidents are (on_pre_hear()).
#define BB_SP_LAST_CALL "sp_last_call"
#define BB_SP_LAST_CALL_HEARD "sp_last_call_heard"
#define SP_CALL_KIND "kind"
#define SP_CALL_WHO "who"
#define SP_CALL_TIME "time"
/// Somebody a medic has been called to, wherever they are, and when (sp_find_patient()).
#define BB_SP_HOUSE_CALL "sp_house_call"
#define BB_SP_HOUSE_CALL_AT "sp_house_call_at"
#define SP_HOUSE_CALL_TIME (3 MINUTES)
/// How far up a medic's list somebody they were called to goes: above anybody merely hurt, below anybody down.
#define SP_HOUSE_CALL_PRIORITY 150

// --- The stand-in player (sp_stand_in.dm) ------------------------------------------------------------

/// When we last told a player we were too busy to talk, so it is said once rather than to every line.
#define BB_SP_BRUSHED_OFF_AT "sp_brushed_off_at"
#define SP_BRUSH_OFF_GAP (20 SECONDS)

/// Marks a body the crew should treat as a player although no client is connected: the stand-in debug tool.
#define TRAIT_SP_STAND_IN "sp_stand_in"
/// The source SP traits are added under.
#define SP_TRAIT_SOURCE "spacestation_sp"
