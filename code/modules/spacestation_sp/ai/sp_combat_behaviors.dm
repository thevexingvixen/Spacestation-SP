// Combat leaves and decorators shared by the crew's defence, security and the antagonists' schemes (sp_combat.dm).

/**
 * Face somebody: the best thing we carry in hand, close the distance, swing. One swing per pass, with the leaves
 * security's response already used. Whoever includes this says who (the binding), and decides when.
 */
/datum/bt_node/subtree/sp_crew_fight
	behavior_tree_json = "code/modules/spacestation_sp/ai/sp_crew_fight.bt.json"

/// Puts the hardest-hitting thing we carry in hand (sp_best_weapon()). Fails with nothing better than fists.
/datum/bt_node/ai_behavior/sp_equip_best_weapon
	/// The least force worth drawing.
	var/min_force = SP_FIGHT_MIN_FORCE

/datum/bt_node/ai_behavior/sp_equip_best_weapon/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/pawn = controller.pawn
	var/obj/item/weapon = sp_best_weapon(pawn, min_force)
	if(isnull(weapon))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/already_out = pawn.get_active_held_item() == weapon
	if(!sp_take_in_hand(pawn, weapon))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	// Said once as it comes out, so a round's log shows who stood their ground and with what.
	if(!already_out)
		sp_record("crew.drew_weapon")
		log_sp("[pawn.real_name] took [weapon] in hand in [get_area_name(pawn)]")
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/// Passes while we would stand and face whoever is in `key` (stands_and_fights()).
/datum/bt_node/decorator/sp_stands_and_fights
	var/key = BB_SP_ATTACKER

/datum/bt_node/decorator/sp_stands_and_fights/check_condition(datum/ai_controller/controller)
	var/datum/ai_controller/sp_crew/crew_controller = controller
	return istype(crew_controller) && crew_controller.stands_and_fights(controller.blackboard[key])

/// Passes while we would hit back at whoever is in `key`, having nowhere to run (fights_when_cornered()).
/datum/bt_node/decorator/sp_fights_when_cornered
	var/key = BB_SP_ATTACKER

/datum/bt_node/decorator/sp_fights_when_cornered/check_condition(datum/ai_controller/controller)
	var/datum/ai_controller/sp_crew/crew_controller = controller
	return istype(crew_controller) && crew_controller.fights_when_cornered(controller.blackboard[key])
