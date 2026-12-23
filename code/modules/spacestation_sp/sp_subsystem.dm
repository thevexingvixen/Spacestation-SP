/**
 * Spacestation SP coordinator.
 *
 * Holds SP-wide state (the list of AI crew), hooks round start so the station can be
 * auto-populated with AI crew via the SP_AUTOPOPULATE config entry, and runs the supermatter
 * watchdog that backs up the AI engineers.
 */
SUBSYSTEM_DEF(spacestation_sp)
	name = "Spacestation SP"
	ss_flags = SS_NO_FIRE
	/// Every AI crew member we have spawned this round (cleaned via COMSIG_QDELETING).
	var/list/mob/living/carbon/human/ai_crew = list()
	/// world.time of the last scripted engine setup.
	var/last_engine_setup = 0
	/// Until this world.time the emitters stay off after a watchdog scram.
	var/engine_scram_until = 0
	/// Timer id of the watchdog loop.
	var/watchdog_timer
	/// Timer id of the breach scan loop.
	var/breach_timer
	/// Outstanding supply requests from the rest of the station.
	var/list/datum/sp_supply_request/supply_requests = list()
	/// world.time of the next engine telemetry line.
	var/next_engine_log = 0
	/// TRUE once the chamber scrubbers have been switched to siphon (gas circulating through the freezers).
	var/engine_circulating = FALSE
	/// Space turfs inside the station that AI engineers should patch.
	var/list/turf/breach_turfs = list()
	/// Station areas the breach scanner walks, built once.
	var/list/area/breach_scan_areas
	/// Position in breach_scan_areas for the rolling scan.
	var/breach_scan_index = 1
	/// How many breaches the last completed sweep found.
	var/breach_count_last_sweep = 0
	/// TRUE while an AI engineer has declared the engine online (loop set up, chamber full). Drives the simulated output.
	var/engine_running = FALSE
	/// Tally of everything the AI crew have actually done this round, keyed by event name.
	var/list/event_tally = list()
	/// Timer id of the tally report loop.
	var/tally_timer

/datum/controller/subsystem/spacestation_sp/Initialize()
	SSticker.OnRoundstart(CALLBACK(src, PROC_REF(on_roundstart)))
	watchdog_timer = addtimer(CALLBACK(src, PROC_REF(engine_watchdog)), 10 SECONDS, TIMER_LOOP | TIMER_STOPPABLE)
	breach_timer = addtimer(CALLBACK(src, PROC_REF(scan_breaches)), 5 SECONDS, TIMER_LOOP | TIMER_STOPPABLE)
	tally_timer = addtimer(CALLBACK(src, PROC_REF(report_tally)), SP_TALLY_INTERVAL, TIMER_LOOP | TIMER_STOPPABLE)
	return SS_INIT_SUCCESS

/**
 * Prints what the crew have actually got done, every couple of minutes.
 *
 * Emergent behaviour is miserable to check by reading a log: you grep for a hopeful string, find
 * nothing, and cannot tell a broken behaviour from one that has simply not come up yet. A running
 * count turns that into a scoreboard — "bar.poured=0" after twenty minutes is an answer, and so is
 * "crew.door_tried=11".
 */
/datum/controller/subsystem/spacestation_sp/proc/report_tally()
	if(!length(event_tally))
		log_sp("tally: nothing yet")
		return
	var/list/parts = list()
	for(var/event in sort_list(event_tally))
		parts += "[event]=[event_tally[event]]"
	log_sp("tally: [jointext(parts, " ")]")

/**
 * Rolling hull-breach scan. Walks a slice of the station's areas on every call so a full sweep is
 * spread over roughly a minute and costs almost nothing per tick.
 */
/datum/controller/subsystem/spacestation_sp/proc/scan_breaches()
	if(isnull(breach_scan_areas))
		breach_scan_areas = sp_breach_scan_areas()
		if(!length(breach_scan_areas))
			return
	// Drop entries that are no longer holes (patched, or the area changed under us).
	for(var/turf/known as anything in breach_turfs)
		if(!sp_is_breach_turf(known))
			breach_turfs -= known

	var/areas_per_slice = max(1, round(length(breach_scan_areas) / 12))
	for(var/i in 1 to areas_per_slice)
		if(breach_scan_index > length(breach_scan_areas))
			breach_scan_index = 1
			breach_count_last_sweep = length(breach_turfs)
		var/area/scanning = breach_scan_areas[breach_scan_index++]
		if(QDELETED(scanning))
			continue
		for(var/turf/candidate as anything in scanning.get_turfs_from_all_zlevels())
			if(!isspaceturf(candidate) || (candidate in breach_turfs))
				continue
			if(sp_is_breach_turf(candidate))
				breach_turfs += candidate
		CHECK_TICK

/datum/controller/subsystem/spacestation_sp/stat_entry(msg)
	msg = "AI crew: [length(ai_crew)] | supply reqs: [length(supply_requests)] | scram: [engine_scrammed() ? "ON" : "off"] | breaches: [length(breach_turfs)] | events: [length(event_tally)]"
	return ..()

/// Counts one thing an AI crew member did. See report_tally().
/proc/sp_record(event, amount = 1)
	if(isnull(SSspacestation_sp) || !length(event))
		return
	SSspacestation_sp.event_tally[event] += amount

/// Fires once the round has started and player characters have been placed.
/datum/controller/subsystem/spacestation_sp/proc/on_roundstart()
#ifdef UNIT_TESTS
	// The unit tests run with a round going. Seventeen AI crew getting on with their shift in the background
	// — hurt by the debug helpers, operated on, walking into things — made TG's own tests nondeterministic,
	// and SP's tests build whatever they need themselves.
	return
#endif
	var/count = CONFIG_GET(number/sp_autopopulate)
	if(count <= 0)
		return
	var/spawned = sp_populate_station(count)
	log_sp("auto-populated the station with [spawned]/[count] AI crew")
	// The assistants on top, in the same tick for the same reason as the rest (sp_populate_station).
	var/assistants_min = CONFIG_GET(number/sp_assistants_min)
	var/assistants = rand(assistants_min, max(assistants_min, CONFIG_GET(number/sp_assistants_max)))
	if(assistants > 0)
		log_sp("spawned [sp_spawn_assistants(assistants)]/[assistants] AI assistants")
	var/debug_breaches = CONFIG_GET(number/sp_debug_breach_count)
	if(debug_breaches > 0)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(sp_debug_make_breach), debug_breaches), 1 MINUTES)
	if(CONFIG_GET(flag/sp_debug_supply_request))
		addtimer(CALLBACK(src, PROC_REF(debug_supply_request)), 2 MINUTES)
	if(CONFIG_GET(flag/sp_debug_kitchen_stock))
		addtimer(CALLBACK(src, PROC_REF(debug_kitchen_stock)), 1 MINUTES)
	if(CONFIG_GET(flag/sp_debug_medical_patients))
		addtimer(CALLBACK(src, PROC_REF(debug_medical_patients)), 90 SECONDS)
	if(CONFIG_GET(flag/sp_debug_medbay_dry))
		addtimer(CALLBACK(src, PROC_REF(debug_empty_medics)), 2 MINUTES)
	if(CONFIG_GET(flag/sp_debug_antagonist))
		addtimer(CALLBACK(src, PROC_REF(debug_make_antagonist)), 90 SECONDS)
	if(CONFIG_GET(flag/sp_debug_security_alarm))
		addtimer(CALLBACK(src, PROC_REF(debug_security_alarm)), 2 MINUTES)
	if(CONFIG_GET(flag/sp_debug_arrest))
		addtimer(CALLBACK(src, PROC_REF(debug_arrest)), 3 MINUTES)
	if(CONFIG_GET(flag/sp_debug_body))
		addtimer(CALLBACK(src, PROC_REF(debug_body)), 150 SECONDS)
	if(CONFIG_GET(flag/sp_debug_killer))
		addtimer(CALLBACK(src, PROC_REF(debug_make_antagonist), SP_SCHEME_KILL), 90 SECONDS)
	if(CONFIG_GET(flag/sp_debug_creatures))
		addtimer(CALLBACK(src, PROC_REF(debug_creatures)), 2 MINUTES)
	if(CONFIG_GET(flag/sp_debug_stand_in))
		addtimer(CALLBACK(src, PROC_REF(debug_stand_in)), 2 MINUTES)

/**
 * Debug helper: empties the medics' pockets of treatment supplies, so restocking can be watched without
 * waiting for a shift's worth of patients to use them up.
 */
/datum/controller/subsystem/spacestation_sp/proc/debug_empty_medics()
	var/emptied = 0
	for(var/mob/living/carbon/human/crew as anything in ai_crew)
		if(!istype(crew.ai_controller, /datum/ai_controller/sp_crew/medical) || istype(crew.ai_controller, /datum/ai_controller/sp_crew/medical/chemist))
			continue
		for(var/obj/item/supplies as anything in crew.get_all_contents_type(/obj/item/stack/medical))
			qdel(supplies)
		for(var/obj/item/patch as anything in crew.get_all_contents_type(/obj/item/reagent_containers/applicator/patch))
			qdel(patch)
		emptied++
		log_sp("debug: emptied [crew.real_name] of treatment supplies")
	if(!emptied)
		log_sp("debug: nobody in medical to empty out")

/**
 * Debug helper: spawns one AI crew member with a thief's scheme, so the antagonist path can be watched
 * without an admin doing it by hand. Picks a random non-security job, so they have somewhere to belong
 * and are not the one meant to be catching them.
 */
/// Picking a target asks the pathfinder, which sleeps, and a timer callback is no place to do that.
/datum/controller/subsystem/spacestation_sp/proc/debug_make_antagonist(kind = SP_SCHEME_STEAL)
	INVOKE_ASYNC(src, PROC_REF(do_debug_make_antagonist), kind)

/datum/controller/subsystem/spacestation_sp/proc/do_debug_make_antagonist(kind = SP_SCHEME_STEAL)
	var/list/datum/job/pool = sp_get_crew_job_pool()
	for(var/datum/job/job as anything in shuffle(pool))
		if(ispath(sp_controller_for_job(job), /datum/ai_controller/sp_crew/security))
			continue
		var/mob/living/carbon/human/crew = sp_spawn_crew_member(job, controller_type = /datum/ai_controller/sp_crew/antagonist)
		if(isnull(crew))
			continue
		// Spawned this far into the round, the job's own roundstart landmark is long gone and they land on the
		// arrival shuttle, which is a z-level of its own: everything worth stealing is on the station below, so the
		// scheme finds nothing and says so every couple of minutes forever. Put them in a corridor, as a late
		// arrival would walk in: not on another crew member's tile, which was once the chaplain's confession booth,
		// behind a morgue door the pathfinder never plans through, and a thief who could not get out of it.
		if(!is_station_level(crew.z))
			var/turf/somewhere = sp_hallway_spot()
			if(!isnull(somewhere))
				crew.forceMove(somewhere)
				log_sp("debug: moved [crew.real_name] onto the station, into [get_area_name(somewhere)]")
		// A kill scheme is cast the way the arrest lever casts its arrest: somebody who is by themselves just now,
		// with the schemer put down a few tiles off. Three rounds went on a schemer trailing the clown round the
		// station and standing outside medbay, which is the scheme working and shows none of it. Failing anybody
		// alone, the scheme picks for itself and waits.
		var/mob/living/carbon/human/mark
		if(kind == SP_SCHEME_KILL)
			for(var/mob/living/carbon/human/other as anything in shuffle(ai_crew))
				if(isnull(sp_pick_kill_target(crew, list(other))) || length(sp_witnesses(other) - crew))
					continue
				var/turf/near = sp_stand_in_spot(other, 3) || sp_stand_in_spot(other, 2)
				if(isnull(near))
					continue
				mark = other
				crew.forceMove(near)
				log_sp("debug: put [crew.real_name] down near [other.real_name], who is alone in [get_area_name(other)]")
				break
		var/datum/sp_scheme/scheme = (kind == SP_SCHEME_KILL) ? sp_make_killer(crew.ai_controller, mark) : sp_make_thief(crew.ai_controller)
		if(isnull(scheme))
			log_sp("debug: spawned antagonist [crew.real_name] but found [kind == SP_SCHEME_KILL ? "nobody to go for" : "nothing worth stealing"]")
			return
		log_sp("debug: spawned antagonist [crew.real_name] ([job.title]) with scheme: [scheme.name]")
		return
	log_sp("debug: could not spawn an antagonist")

/**
 * Debug helper: space carp in a corridor, so the crew's and security's answer to a creature can be watched: the
 * sighting called in, crew with something to hand standing their ground and the rest running, officers putting it
 * down. A carp goes for the first person it sees, which is what makes it a threat (sp_hostile_creature()).
 */
/datum/controller/subsystem/spacestation_sp/proc/debug_creatures(count = 2)
	// In sight of somebody in a corridor: the first pair were put in a hallway nobody walked down for four minutes.
	var/turf/where
	for(var/mob/living/carbon/human/crew as anything in shuffle(ai_crew))
		if(crew.stat != STABLE || !istype(get_area(crew), /area/station/hallway) || istype(crew.ai_controller, /datum/ai_controller/sp_crew/security))
			continue
		where = sp_stand_in_spot(crew, 4) || sp_stand_in_spot(crew, 3)
		if(!isnull(where))
			break
	where ||= sp_hallway_spot()
	if(isnull(where))
		log_sp("debug: wanted carp, but there is no corridor to put them in")
		return
	for(var/i in 1 to count)
		new /mob/living/basic/carp(where)
	log_sp("debug: [count] space carp loose in [get_area_name(where)]")

/**
 * Debug helper: a murder. Somebody standing somewhere public, who is neither security nor command, is killed where they
 * stand by a crew member who then walks off, as a knifing in a corridor would leave things: the killer's prints on the
 * victim's clothes and on the knife dropped beside them, and wounds short of what the paddles can undo. From there it
 * is the station's: the body found and called out, medbay with the paddles, the detective reading the scene, security
 * going for the name. An assistant does the killing when there is one.
 */
/datum/controller/subsystem/spacestation_sp/proc/debug_body()
	var/mob/living/carbon/human/victim
	var/mob/living/carbon/human/killer
	var/list/could_kill = list()
	for(var/mob/living/carbon/human/crew as anything in shuffle(ai_crew))
		if(crew.stat != STABLE || istype(crew.ai_controller, /datum/ai_controller/sp_crew/security) || sp_is_authority(crew))
			continue
		if(isnull(victim) && sp_clown_prank_spot(crew) && !istype(crew.ai_controller, /datum/ai_controller/sp_crew/medical))
			victim = crew
			continue
		could_kill += crew
	for(var/mob/living/carbon/human/crew as anything in could_kill)
		if(crew == victim)
			continue
		if(isnull(killer) || (istype(crew.ai_controller, /datum/ai_controller/sp_crew/assistant) && !istype(killer.ai_controller, /datum/ai_controller/sp_crew/assistant)))
			killer = crew
	if(isnull(victim) || isnull(killer))
		log_sp("debug: wanted a murder, but there is nobody standing anywhere public to kill, or nobody to do it")
		return
	// In a corridor, where somebody will pass: the third lever's victim was a chaplain in their own office, and the
	// body lay there unfound for the rest of the round, which is fair but proves nothing.
	if(!istype(get_area(victim), /area/station/hallway))
		var/turf/corridor = sp_hallway_spot()
		if(!isnull(corridor))
			victim.forceMove(corridor)
	var/turf/scene = get_turf(victim)
	var/obj/item/knife/kitchen/knife = new(scene)
	knife.add_fingerprint(killer, ignoregloves = TRUE)
	victim.w_uniform?.add_fingerprint(killer, ignoregloves = TRUE)
	victim.wear_suit?.add_fingerprint(killer, ignoregloves = TRUE)
	victim.adjust_brute_loss(120)
	victim.death()
	log_sp("debug: [killer.real_name] murdered [victim.real_name] in [get_area_name(scene)] and left the knife")

/// Somewhere in a station corridor with nothing standing on it, or null if the map has no such thing.
/proc/sp_hallway_spot()
	var/list/hallways = list()
	for(var/area_type in typesof(/area/station/hallway))
		var/area/hallway = GLOB.areas_by_type[area_type]
		if(!isnull(hallway))
			hallways += hallway
	for(var/area/hallway as anything in shuffle(hallways))
		for(var/turf/open/floor in shuffle(hallway.get_turfs_from_all_zlevels()))
			if(is_station_level(floor.z) && !isspaceturf(floor) && !floor.is_blocked_turf(exclude_mobs = TRUE))
				return floor
	return null

/// Debug helper: has a random non-cargo crew member ask cargo for something.
/datum/controller/subsystem/spacestation_sp/proc/debug_supply_request()
	for(var/mob/living/carbon/human/crew as anything in shuffle(ai_crew))
		if(istype(crew.ai_controller, /datum/ai_controller/sp_crew/cargo) || crew.stat != STABLE)
			continue
		sp_request_supplies(/datum/supply_pack/organic/food, crew)
		return
	log_sp("debug: nobody available to raise a supply request")

/**
 * Debug helper: lay a set of ready-made components out on the chef's prep table.
 *
 * The kitchen is a tech tree, so a chef starting from raw stock takes a good few minutes to reach
 * anything servable. This skips to the interesting half — a cheese sandwich and a proper sandwich are
 * both craftable from what this drops — so the cook-and-serve path can be watched in one go.
 */
/datum/controller/subsystem/spacestation_sp/proc/debug_kitchen_stock()
	var/static/list/components = list(
		/obj/item/food/breadslice/plain = 4,
		/obj/item/food/cheese/wedge = 3,
		/obj/item/food/meat/steak/plain = 2,
		/obj/item/food/grown/cabbage = 2,
		/obj/item/food/grown/tomato = 2,
		/obj/item/reagent_containers/cup/bowl = 2,
	)
	for(var/mob/living/carbon/human/crew as anything in ai_crew)
		if(!istype(crew.ai_controller, /datum/ai_controller/sp_crew/chef) || crew.stat != STABLE)
			continue
		var/obj/structure/table/prep_table = crew.ai_controller.blackboard[BB_SP_PREP_TABLE] || sp_find_prep_table(crew)
		if(QDELETED(prep_table))
			break
		var/turf/table_turf = get_turf(prep_table)
		var/placed = 0
		for(var/component_type in components)
			for(var/i in 1 to components[component_type])
				new component_type(table_turf)
				placed++
		log_sp("debug: put [placed] ready-made components on [crew.real_name]'s prep table")
		return
	log_sp("debug: no chef to stock a prep table for")

/**
 * Debug helper: hurt four crew members, one of each sort of patient medbay has to handle — a cut arm
 * and a burned leg for the medkit, one bad enough to want the cryo tubes, and a broken arm for the
 * operating table. Random wounds are ruled out so each case stays what it says it is.
 */
/datum/controller/subsystem/spacestation_sp/proc/debug_medical_patients()
	var/list/mob/living/carbon/human/candidates = list()
	for(var/mob/living/carbon/human/crew as anything in shuffle(ai_crew))
		if(crew.stat != STABLE || istype(crew.ai_controller, /datum/ai_controller/sp_crew/medical))
			continue
		candidates += crew
		if(length(candidates) >= 4)
			break
	if(!length(candidates))
		log_sp("debug: nobody to send to medbay")
		return
	var/mob/living/carbon/human/patient = candidates[1]
	patient.apply_damage(25, BRUTE, BODY_ZONE_L_ARM, wound_bonus = CANT_WOUND)
	log_sp("debug: [patient.real_name] cut their arm (25 brute)")
	if(length(candidates) >= 2)
		patient = candidates[2]
		patient.apply_damage(25, BURN, BODY_ZONE_R_LEG, wound_bonus = CANT_WOUND)
		log_sp("debug: [patient.real_name] burned their leg (25 burn)")
	if(length(candidates) >= 3)
		patient = candidates[3]
		patient.apply_damage(40, BRUTE, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
		patient.apply_damage(30, BURN, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
		log_sp("debug: [patient.real_name] was badly hurt (40 brute, 30 burn)")
	if(length(candidates) >= 4)
		patient = candidates[4]
		var/datum/wound/blunt/bone/severe/fracture = new
		fracture.apply_wound(patient.get_bodypart(BODY_ZONE_L_ARM), wound_source = "a bad fall")
		log_sp("debug: [patient.real_name] broke their arm (hairline fracture)")

/// Registers a spawned AI crew member so we can track and clean it up.
/datum/controller/subsystem/spacestation_sp/proc/register_crew(mob/living/carbon/human/crew)
	ai_crew |= crew
	RegisterSignal(crew, COMSIG_QDELETING, PROC_REF(on_crew_deleted))

/datum/controller/subsystem/spacestation_sp/proc/on_crew_deleted(datum/source)
	SIGNAL_HANDLER
	ai_crew -= source

/// TRUE while the watchdog has the emitters locked off.
/datum/controller/subsystem/spacestation_sp/proc/engine_scrammed()
	return world.time < engine_scram_until

/**
 * Supermatter watchdog. AI engineers only ever perform a conservative startup, but if the crystal
 * still degrades (sabotage, atmos failure) this turns the emitters off and keeps them off for a while,
 * and has an engineer say so over the radio.
 */
/datum/controller/subsystem/spacestation_sp/proc/engine_watchdog()
	var/obj/machinery/power/supermatter_crystal/engine = GLOB.main_supermatter_engine
	if(QDELETED(engine))
		return
	var/status = engine.get_status()
	// Simulated engine: while online, feed the station SMES units as a real crystal would feed the grid.
	if(engine_running)
		if(status >= SUPERMATTER_WARNING)
			engine_running = FALSE
			log_sp("simulated engine taken offline: crystal status [status]")
		else if(!CONFIG_GET(flag/sp_engine_real_emitters))
			sp_feed_smes(CONFIG_GET(number/sp_engine_simulated_output) * 1000 * 10) // 10 s of output, in joules
	// Once-a-minute telemetry while the engine is doing anything, so headless tests can follow it.
	if((engine_running || status != SUPERMATTER_INACTIVE) && world.time >= next_engine_log)
		next_engine_log = world.time + 1 MINUTES
		var/datum/gas_mixture/air = sp_engine_chamber_air()
		log_sp("engine status [status], integrity [round(engine.get_integrity_percent(), 0.1)]%, chamber [air ? "[round(air.total_moles())] moles at [round(air.temperature)] K" : "n/a"], simulated [engine_running ? "ON" : "off"], SMES [round(sp_station_smes_charge() / 1e6)] MJ")
	// Anti-vacuum guard: a siphoned-out chamber around an energized crystal superheats in seconds.
	var/datum/gas_mixture/chamber_air = sp_engine_chamber_air()
	if(engine_circulating && chamber_air && chamber_air.total_moles() < 250)
		sp_engine_disable_circulation("chamber down to [round(chamber_air.total_moles())] moles")
	// Getting warm: pause the emitters, the loop will catch up.
	if(status == SUPERMATTER_NOTIFY && !engine_scrammed())
		if(sp_scram_engine("temperature notify, integrity [round(engine.get_integrity_percent())]%"))
			engine_scram_until = world.time + 2 MINUTES
		return
	if(engine_scrammed() || status < SUPERMATTER_WARNING)
		return
	var/turned_off = sp_scram_engine("status [status], integrity [round(engine.get_integrity_percent())]%")
	engine_scram_until = world.time + 10 MINUTES
	if(!turned_off)
		return
	for(var/mob/living/carbon/human/crew as anything in ai_crew)
		if(istype(crew.ai_controller, /datum/ai_controller/sp_crew/engineer) && crew.stat == STABLE)
			sp_crew_speak(crew, "Crystal integrity is dropping, I'm shutting the emitters down!", RADIO_CHANNEL_ENGINEERING)
			break

/**
 * Debug: convince the head of security that the shift has gone badly wrong.
 *
 * The count of violence they have heard about is set straight to the threshold, rather than staging a fight
 * or handing them a fabricated incident. A synthetic attacker would also become a target for their baton,
 * and an innocent crew member would get beaten for the sake of a test.
 */
/datum/controller/subsystem/spacestation_sp/proc/debug_security_alarm()
	for(var/mob/living/carbon/human/crew as anything in ai_crew)
		var/datum/ai_controller/sp_crew/security/hos/hos = crew.ai_controller
		if(!istype(hos))
			continue
		hos.set_blackboard_key(BB_SP_VIOLENCE_SEEN, SP_ALERT_RED_AFTER)
		log_sp("debug: told [crew.real_name] the station has seen [SP_ALERT_RED_AFTER] attacks")
		return
	log_sp("debug: wanted the alert raised, but no head of security is on the station")

/**
 * Debug: give somebody a record worth arresting them over, and point an officer at them.
 *
 * One crime past SP_CRIMES_BEFORE_ARREST, so the confrontation ends in an arrest rather than a word. That
 * one push is what drives the whole chain -- confront, record, arrest, the response (which is where an
 * officer finally draws and fires), the cuffs, and the cell -- none of which a quiet shift ever reaches.
 */
/datum/controller/subsystem/spacestation_sp/proc/debug_arrest()
	var/mob/living/carbon/human/culprit
	var/list/candidates = list()
	var/datum/ai_controller/sp_crew/security/officer_ai
	for(var/mob/living/carbon/human/crew as anything in shuffle(ai_crew))
		var/datum/ai_controller/sp_crew/security/sec = crew.ai_controller
		if(istype(sec))
			// The head of security gives orders and the warden keeps the brig; an ordinary officer does the walking.
			if(isnull(officer_ai) && !istype(sec, /datum/ai_controller/sp_crew/security/hos) && !istype(sec, /datum/ai_controller/sp_crew/security/warden))
				officer_ai = sec
			continue
		candidates += crew
	var/mob/living/carbon/human/officer = officer_ai?.pawn
	// Somewhere an officer can actually walk into, and the nearest of those. Two rounds were spent watching
	// the pathfinder correctly refuse to open the Head of Personnel's office and atmospherics: this lever is
	// meant to demonstrate an arrest, not to rediscover that security ID does not open every door.
	for(var/mob/living/carbon/human/crew as anything in candidates)
		if(isnull(officer) || !sp_clown_prank_spot(crew))
			continue
		// Not a head of staff or command: a baton is theirs to carry, so the search would find nothing to take.
		if(sp_is_authority(crew))
			continue
		if(!isnull(culprit) && get_dist(officer, crew) >= get_dist(officer, culprit))
			continue
		culprit = crew
	if(isnull(culprit))
		log_sp("debug: nobody is standing anywhere public; the arrest would only prove the pathfinder right")
	if(isnull(culprit) || isnull(officer))
		log_sp("debug: wanted an arrest, but there is no officer and culprit to arrange one between")
		return
	// Beside the officer, if they are not already: the lever is for the arrest, the search, the cell and the warden,
	// and two rounds went by with the officer chasing a culprit who was somewhere they could not get to.
	if(get_dist(officer, culprit) > 2 || culprit.z != officer.z)
		var/turf/beside = sp_stand_in_spot(officer, 1) || sp_stand_in_spot(officer, 2)
		if(beside)
			culprit.forceMove(beside)
			log_sp("debug: moved [culprit.real_name] beside [officer.real_name] in [get_area_name(beside)]")
	for(var/i in 1 to SP_CRIMES_BEFORE_ARREST + 1)
		sp_file_crime_record(culprit, SP_CRIME_VANDALISM, "Seen at it repeatedly.", officer)
	// Something in their bag for the search to find: a baton on a non-officer is taken and filed as evidence.
	var/obj/item/melee/baton/planted = new(culprit)
	if(culprit.equip_to_storage(planted, ITEM_SLOT_BACK, indirect_action = TRUE) || culprit.put_in_hands(planted))
		log_sp("debug: slipped [planted] into [culprit.real_name]'s bag, for the search to find")
	else
		qdel(planted)
	officer_ai.set_blackboard_key(BB_SP_SUSPECT, culprit)
	officer_ai.set_blackboard_key(BB_SP_SUSPECT_CRIME, SP_CRIME_VANDALISM)
	log_sp("debug: gave [culprit.real_name] a record and sent [officer.real_name] to have a word")
