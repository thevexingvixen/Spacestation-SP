/**
 * Combat shared by the whole crew: what counts as a hostile creature, who stands their ground, and with what.
 *
 * Security's response (sp_security_respond.bt.json) and the crew's defence (sp_crew_defense.bt.json) were written
 * for people: an armed crew member is kept at a distance, an attacker is reported and run from, and an officer
 * stuns, cuffs and walks them to a cell. A station also gets carp, spiders, xenomorphs and whatever a blob sends,
 * and none of that can be cuffed. This file is the part both trees ask: is that thing a danger (sp_hostile_creature),
 * would this crew member face it (stands_and_fights), and what would they pick up to do it (sp_best_weapon). The
 * fighting itself is the leaves security already had (sp_equip_item, move_to_target, sp_attack_target), put
 * together as one subtree (sp_crew_fight.bt.json) that the defence tree and the antagonists' schemes both use.
 */

/// Creatures somebody has already called in, keyed by ref, with when: one report per creature, not one per witness.
GLOBAL_LIST_EMPTY(sp_creature_reports)
/// Prisoners written up for violence, keyed by ref, with when.
GLOBAL_LIST_EMPTY(sp_assault_filed)
/// Creatures the head of security has counted towards the alert, keyed by ref: once each, whoever calls them in.
GLOBAL_LIST_EMPTY(sp_creatures_counted)
/// Creatures put down, keyed by ref: tallied once each, whichever officers were going for them.
GLOBAL_LIST_EMPTY(sp_creatures_down)

/// Anything alive that is not a crew member: an animal, a monster, a machine gone wrong.
/proc/sp_is_creature(mob/living/thing)
	return isliving(thing) && !ishuman(thing)

/**
 * A creature that is a danger to the crew right now. Not one of ours (a pet, a bot, anything that shares a faction
 * with whoever is asking), and either a xenomorph, which is never anything else, or something whose own AI is going
 * for a person at this moment. The second test is TG's answer rather than a list of types: a carp that has picked
 * somebody is a threat, the head of security's spider asleep by the desk is not, and a creature nobody has taught
 * this file about is covered the day it gets an AI.
 */
/proc/sp_hostile_creature(mob/living/creature, mob/living/us)
	if(!sp_is_creature(creature) || QDELETED(creature) || creature.stat == DEAD || !isturf(creature.loc))
		return FALSE
	if(!isnull(us) && us.faction_check_atom(creature))
		return FALSE
	if(isalienadult(creature))
		return TRUE
	// Something that cannot hurt anybody is not a threat whatever it is doing. A mouse keeps the person it is
	// running away from under the same key a carp keeps its prey, and the first live round with this in had a
	// mouse called in over the radio and the head of security setting an energy gun to lethal for it.
	if(creature.melee_damage_upper < SP_CREATURE_MIN_DAMAGE)
		return FALSE
	var/datum/ai_controller/their_ai = creature.ai_controller
	if(isnull(their_ai))
		return FALSE
	var/mob/living/hunted = their_ai.blackboard[BB_CURRENT_TARGET]
	return ishuman(hunted) && hunted.stat != DEAD

/// The hardest-hitting thing somebody carries that is not a gun, at or above `min_force`, or null.
/proc/sp_best_weapon(mob/living/carbon/human/who, min_force = SP_FIGHT_MIN_FORCE)
	if(!istype(who))
		return null
	var/obj/item/best
	for(var/obj/item/thing as anything in (who.get_all_gear() | who.held_items))
		if(isnull(thing) || (thing.item_flags & ABSTRACT) || HAS_TRAIT(thing, TRAIT_NODROP) || istype(thing, /obj/item/gun))
			continue
		if(thing.force < min_force)
			continue
		if(isnull(best) || thing.force > best.force)
			best = thing
	return best

// --- Who stands their ground ----------------------------------------------------------------------------

/// Whether this job faces a creature, given something to face it with. Medics are worth more alive, and the clown runs.
/datum/ai_controller/sp_crew/proc/fights_creatures()
	return TRUE

/datum/ai_controller/sp_crew/medical/fights_creatures()
	return FALSE

/datum/ai_controller/sp_crew/clown/fights_creatures()
	return FALSE

/**
 * Whether we stand and face whoever is after us rather than run. Only a creature, only in good health, and only
 * with something worth swinging: an engineer with a toolbox, a botanist with a hatchet, a cook with a knife. A
 * person who attacks us is still reported and run from, which is what brings security.
 */
/datum/ai_controller/sp_crew/proc/stands_and_fights(mob/living/attacker)
	var/mob/living/carbon/human/human_pawn = pawn
	if(!istype(human_pawn) || QDELETED(attacker) || attacker.stat == DEAD || !sp_is_creature(attacker))
		return FALSE
	if(human_pawn.health < human_pawn.maxHealth * 0.5)
		return FALSE
	return fights_creatures() && !isnull(sp_best_weapon(human_pawn))

/**
 * Whether we hit back at whoever is on top of us when there is nowhere left to run. Anybody does, with whatever
 * is to hand or with nothing, except against security or command: being arrested is not being attacked
 * (sp_is_arresting()), and a brawl with an officer ends worse than the arrest.
 */
/datum/ai_controller/sp_crew/proc/fights_when_cornered(mob/living/attacker)
	var/mob/living/carbon/human/human_pawn = pawn
	if(!istype(human_pawn) || QDELETED(attacker) || attacker.stat != STABLE || get_dist(human_pawn, attacker) > 2)
		return FALSE
	if(ishuman(attacker) && sp_is_authority(attacker))
		return FALSE
	return TRUE

/**
 * A hostile creature is in sight (sp_scan_threats). Crew treat it as they would an attacker: called in over the
 * radio, then faced or run from (sp_crew_defense.bt.json). While it stays in sight the worry is kept fresh.
 */
/datum/ai_controller/sp_crew/proc/on_creature_seen(mob/living/creature)
	var/mob/living/current = blackboard[BB_SP_ATTACKER]
	if(!QDELETED(current) && current != creature && current.stat == STABLE)
		return
	if(current != creature)
		set_blackboard_key(BB_SP_ATTACKER, creature)
		sp_record("crew.creature_seen")
		log_sp("[pawn] saw \a [creature] in [get_area_name(creature)]")
	set_blackboard_key(BB_SP_ATTACKED_AT, world.time)

/// Security go for it rather than away from it, unless they already have somebody in hand.
/datum/ai_controller/sp_crew/security/on_creature_seen(mob/living/creature)
	var/mob/living/current = blackboard[BB_SP_INCIDENT_TARGET]
	if(!QDELETED(current) && current != creature && current.stat != DEAD)
		return
	if(current != creature)
		set_blackboard_key(BB_SP_INCIDENT_TARGET, creature)
		sp_record("sec.creature_engaged")
		log_sp("[pawn] is going for \a [creature] in [get_area_name(creature)]")
	set_blackboard_key(BB_SP_INCIDENT_LOCATION, get_turf(creature))

/// Whether somebody has called this creature in recently enough that nobody else needs to.
/proc/sp_creature_called_in(mob/living/creature)
	var/reported_at = GLOB.sp_creature_reports[REF(creature)]
	return !isnull(reported_at) && world.time - reported_at < SP_CREATURE_REPORT_GAP

/**
 * Writes somebody up for violence as they are taken in, once per SP_ASSAULT_REFILE. The ladder for petty crime
 * files its own notes (sp_confront_suspect()); somebody stunned and cuffed for attacking people had nothing on
 * their record at all, so there was no sentence to serve and they were cuffed, told "situation handled", and let go.
 */
/proc/sp_file_assault(mob/living/carbon/human/prisoner, mob/living/officer)
	if(!istype(prisoner))
		return FALSE
	var/filed_at = GLOB.sp_assault_filed[REF(prisoner)]
	if(!isnull(filed_at) && world.time - filed_at < SP_ASSAULT_REFILE)
		return FALSE
	GLOB.sp_assault_filed[REF(prisoner)] = world.time
	return sp_file_crime_record(prisoner, SP_CRIME_ASSAULT, "Taken in for violence in [get_area_name(prisoner)].", officer) > 0
