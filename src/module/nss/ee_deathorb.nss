// NOTE: Currently good PCs can gain cleric/paladin levels while possessing the orb.


// Tag-based script for the Orb of Golden Death.
// Any changes to this script should possibly also be made to the ee_gem_elemental script.

/* *************
 * On(Un)Acquire -- add/remove water breathing and fire resistance.
 *
 * OnActivate    -- teleport to elemental node or cycle to next element.
 *
 * OnSpellCastAt -- possible destruction sequence.
 * *************
 */


// -----------------------------------------------------------------------------
// This first part is standard and generic.
// There should be no need to edit it; just skip down to the next part.
// -----------------------------------------------------------------------------


#include "x2_inc_switches"
#include "prc_inc_spells"

// The individual event handlers.

void OnAcquire(object oItem, object oAcquiredBy, object oTakenFrom, int nStackSize);
void OnActivate(object oItem, object oTarget, location lTarget, object oActivator);
//void OnEquip(object oItem, object oEquippedBy);
//void OnHit(object oItem, object oTarget, object oCaster);
int  OnSpellCast(object oItem, int nSpell, object oCaster);
void OnUnacquire(object oItem, object oLostBy);
//void OnUnequip(object oItem, object oUnequippedBy);


// The main function.
void main()
{
    int nEvent = GetUserDefinedItemEventNumber();

    // Spells might continue to their spell scripts. All other events are
    // completely handled by this script.
    if ( nEvent != X2_ITEM_EVENT_SPELLCAST_AT )
        SetExecutedScriptReturnValue();

    // Determine which event triggered this script's execution.
    switch ( nEvent )
    {
        // Item was acquired.
        case X2_ITEM_EVENT_ACQUIRE:
                OnAcquire(GetModuleItemAcquired(), GetModuleItemAcquiredBy(),
                          GetModuleItemAcquiredFrom(), GetModuleItemAcquiredStackSize());
                break;

        // Item was activated ("activate item" or "unique power").
        case X2_ITEM_EVENT_ACTIVATE:
                OnActivate(GetItemActivated(), GetItemActivatedTarget(),
                           GetItemActivatedTargetLocation(), GetItemActivator());
                break;

        // Item was equipped by a PC.
        //case X2_ITEM_EVENT_EQUIP:
        //        OnEquip(GetPCItemLastEquipped(), GetPCItemLastEquippedBy());
        //        break;

        // Item is a weapon that just hit a target, or it is the armor of someone
        // who was just hit.
        //case X2_ITEM_EVENT_ONHITCAST:
        //        OnHit(PRCGetSpellCastItem(), PRCGetSpellTargetObject(), OBJECT_SELF);
        //        break;

        // A PC (or certain NPCs) cast a spell at the item.
        case X2_ITEM_EVENT_SPELLCAST_AT:
                if ( OnSpellCast(PRCGetSpellTargetObject(), PRCGetSpellId(), OBJECT_SELF) )
                    SetExecutedScriptReturnValue();
                break;

        // Item was unacquired.
        case X2_ITEM_EVENT_UNACQUIRE:
                OnUnacquire(GetModuleItemLost(), GetModuleItemLostBy());
                break;

        // Item was unequipped by a PC.
        //case X2_ITEM_EVENT_UNEQUIP:
        //        OnUnequip(GetPCItemLastUnequipped(), GetPCItemLastUnequippedBy());
        //        break;
    }
}


// -----------------------------------------------------------------------------
// Event handlers
// -----------------------------------------------------------------------------
// This second part is where you add your desired functionality. Each event
// has its own function with relavant information passed as parameters.
// -----------------------------------------------------------------------------


#include "tk_inc_water"
#include "nw_i0_generic"
#include "x0_i0_partywide"
#include "colors_inc"
#include "ee_zugg_inc"
#include "prc_class_const"


// Local variable names.
const string LV_SOCKET         = "EE_ORB_Socket_"; // Followed by the element name.
const string LV_CURRENT_SOCKET = "EE_ORB_SocketCurrent";
const string LV_FIRST_SOCKET   = "EE_ORB_SocketFirst"; // Contents will be in UPPER CASE.
const string LV_BOOM         = "EE_ORB_DestructionSequence";
const string LV_BOOM_CONTROL = "EE_ORB_DestructionControl";

// Some convenience constants to help prevent typos.
// The player does get to see these values sometimes, so keep them "pretty".
const string AIR   = "Air";
const string EARTH = "Earth";
const string FIRE  = "Fire";
const string WATER = "Water";
// This is the last "socket", filled if the other four are.
const string LAST_SOCKET = "All";

// The amount of fire resistance granted by socketing the fire gem.
const int FIRE_RESIST = 7;


// -----------------------------------------------------------------------------
// Prototypes

// Jumps all party members of oParty who are within 50 feet to the indicated
// elemental node ("Air", "Earth", "Fire", or "Water").
void DoJump(object oParty, string sElement);

// Determines whether or not jumps to Zuggtmoy's rooms should be blocked.
int IsFinalJumpBlocked();

// Returns the socketed element after sElement on the death orb.
string GetNextElement(object oItem, string sElement);

// Configures the death orb for jumping to the indicated elemental node ("Air",
// "Earth", "Fire", or "Water").
void SetJump(object oOrb, string sElement);

// Lets Zuggs know that the Orb is stepping closer to destruction.
void AlertZuggtmoy(object oCaster, int nStage);

// Resets the destruction sequence if the player took too long.
void ResetDestruction(object oOrb, int nControl);

// Destroys oOrb and does nasty things to Zuggs and the ToEE.
// Must be assigned to the orb destroyer in order to give credit where credit is due.
void DoOrbDestruction(object oOrb, object oDestroyer);


// -----------------------------------------------------------------------------
// oItem was acquired (by a PC or an NPC).
// Run by the module.
void OnAcquire(object oItem, object oAcquiredBy, object oTakenFrom, int nStackSize)
{
    // Paladins and good clerics cannot handle this.
    if (  GetLevelByClass(CLASS_TYPE_PALADIN, oAcquiredBy) > 0  ||
        ( GetLevelByClass(CLASS_TYPE_CLERIC,  oAcquiredBy) > 0  &&  ALIGNMENT_GOOD == GetAlignmentGoodEvil(oAcquiredBy) ) ||
		( GetLevelByClass(CLASS_TYPE_FAVOURED_SOUL,  oAcquiredBy) > 0  &&  ALIGNMENT_GOOD == GetAlignmentGoodEvil(oAcquiredBy) ))
    {
        // Reset the destruction sequence, just in case.
        DeleteLocalInt(oItem, LV_BOOM);

        // Rejected! Return the item to where it was found.
        if ( GetObjectType(oTakenFrom) != OBJECT_TYPE_CREATURE )
            CopyObject(oItem, GetLocation(oAcquiredBy), oTakenFrom);
        else
            CopyObject(oItem, GetLocation(oAcquiredBy));
        DestroyObject(oItem);
        // Play one of the three pain sounds, randomly determined.
        PlayVoiceChat(VOICE_CHAT_PAIN1 + Random(3), oAcquiredBy);
        FloatingTextStringOnCreature(
            "Your hand spasms, causing you to drop " + GetName(oItem) + ".",
            oAcquiredBy, FALSE);
        // Do not continue.
        return;
    }

    // Check for the fire resistance ability.
    if ( GetLocalInt(oItem, LV_SOCKET + FIRE) != 0 )
        AssignCommand(oItem, ApplyEffectToObject(DURATION_TYPE_PERMANENT,
            SupernaturalEffect(EffectDamageResistance(DAMAGE_TYPE_FIRE, FIRE_RESIST)),
            oAcquiredBy));

    // Check for the water breathing ability.
    if ( GetLocalInt(oItem, LV_SOCKET + WATER) != 0 )
        SetWaterBreatheFromItem(oAcquiredBy);
}


// -----------------------------------------------------------------------------
// oItem was activated ("activate item" or "unique power").
// Run by the module.
void OnActivate(object oItem, object oTarget, location lTarget, object oActivator)
{
    // The element type is stored in a local variable.
    string sElement = GetLocalString(oItem, LV_CURRENT_SOCKET);

    // Reset the destruction sequence, just in case.
    DeleteLocalInt(oItem, LV_BOOM);

    // Are we jumping?
    if ( oTarget == oActivator  &&  sElement != "" )
    {
        // Jumps can only be made from within the temple.
        string sName = GetName(GetArea(oActivator));
        string sCode = GetSubString(sName, 31, 2);
        if ( GetStringLeft(sName, 31) == "The Temple of Elemental Evil - "  &&
             // Exclude the broken tower, brigand tunnel, and the exterior ("A Ghastly Edifice of Evil").
             sCode != "Br"  &&  sCode != "A " )
            // Also block jumps from within Zugg's rooms. (If the PCs need to get
            // back to the elemental nodes, the portals are there.)
            if ( !GetIsInSubArea(oActivator, GetObjectByTag(TAG_ZUGGTMOY_ROOMS)) )
            {
                // Do the jump.
                DoJump(oActivator, sElement);
                return;
            }

        // It fizzled.
        FloatingTextStrRefOnCreature(83360, oActivator, FALSE); // "* Nothing happens *"
    }

    // Are we cycling the element?
    else if ( oTarget == oItem )
    {
        // Set the orb to jump to the next element.
        sElement = GetNextElement(oItem, sElement);
        SetJump(oItem, sElement);
        FloatingTextStringOnCreature("* " + sElement + " *", oActivator, FALSE);
    }

    // Bad target.
    else
        FloatingTextStrRefOnCreature(83384, oActivator, FALSE); // "* Failure - Invalid Target *"
}


// -----------------------------------------------------------------------------
// oItem was equipped by a PC.
// Run by the module.
//void OnEquip(object oItem, object oEquippedBy)
//{
//    // Default: do nothing.
//}


// -----------------------------------------------------------------------------
// oItem is a weapon that just hit a target, or it is the armor of someone who
// was just hit by someone else's weapon.
// Run by the caster.
//void OnHit(object oItem, object oTarget, object oCaster)
//{
//    // Default: do nothing.
//}


// -----------------------------------------------------------------------------
// Someone cast a spell at oItem.
// This usually only fires if a PC cast the spell, but it also fires for
// DM-possessed NPCs and NPCs in an area with the "X2_L_WILD_MAGIC" local integer set.
//
// Return TRUE to prevent the spell script from firing.
// Return FALSE to proceed normally.
//
// This fires after the UMD check, module spellhook, item creation, and
// sequencer handlers decide they don't want to handle/interrupt this spell.
// This fires before the check to see if this is a spell that normally can
// target items (and before the spell script itself runs).
//
// Run by the caster.
int OnSpellCast(object oItem, int nSpell, object oCaster)
{
    // We only intervene if all gems are socketed,
    if ( !GetLocalInt(oItem, LV_SOCKET + LAST_SOCKET) )
        return FALSE;

    switch ( nSpell )
    {
        // Part I: a wind of 50 or more mph force
        case SPELL_GUST_OF_WIND:    // Can be cast from the Orb.
                // Initiate the sequence.
                SetLocalInt(oItem, LV_BOOM, 1);
                AlertZuggtmoy(oCaster, 1);

                // Set a time limit.
                // (6 rounds -- twice the number of remaining spells)
                {
                    int nControl = GetLocalInt(oItem, LV_BOOM_CONTROL) + 1;
                    SetLocalInt(oItem, LV_BOOM_CONTROL, nControl);
                    DelayCommand(36.0, ResetDestruction(oItem, nControl));
                }

                // Some feedback.
                ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                    EffectVisualEffect(VFX_FNF_LOS_NORMAL_10),
                                    oCaster);

                // Spell is handled.
                return TRUE;

        // Part II: the strike of a maul made from a solid piece of granite
        // (This could be done external to this script via the granite_maul script.)
        // Possible spells (uncomment those that should be allowed):
        case SPELL_BOMBARDMENT:
        case SPELL_EARTHQUAKE:  // Can be cast from the Orb.
                // Check that we are in the correct part of the sequence.
                if ( GetLocalInt(oItem, LV_BOOM) == 1 )
                {
                    // Update the sequence.
                    SetLocalInt(oItem, LV_BOOM, 2);
                    AlertZuggtmoy(oCaster, 2);

                    // Some feedback.
                    ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                        EffectVisualEffect(VFX_FNF_LOS_HOLY_10),
                                        oCaster);

                    // Spell is handled.
                    return TRUE;
                }
                break;

        // Part III: a very hot flame (1,000 degrees)
        case SPELL_COMBUST:
        case SPELL_DELAYED_BLAST_FIREBALL:
        case SPELL_FIRE_STORM:
        case SPELL_FIREBALL:
        case SPELL_FIREBRAND:
        case SPELL_FLAME_ARROW:
        case SPELL_FLAME_LASH:
        case SPELL_FLAME_STRIKE:    // Can be cast from the Orb.
        case SPELL_INCENDIARY_CLOUD:
        case SPELL_INFERNO:
        case SPELL_SHADES_FIREBALL:
        case SPELL_SHADES_WALL_OF_FIRE:
        case SPELL_WALL_OF_FIRE:
                // Check that we are in the correct part of the sequence.
                if ( GetLocalInt(oItem, LV_BOOM) == 2 )
                {
                    // Update the sequence.
                    SetLocalInt(oItem, LV_BOOM, 3);
                    AlertZuggtmoy(oCaster, 3);

                    // Some feedback.
                    ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                        EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_FIRE),
                                        oCaster);

                    // Spell is handled.
                    return TRUE;
                }
                break;

        // Part IV: immersion in very cold water (32 degrees)
        case SPELL_CONE_OF_COLD:
        case SPELL_DROWN:
        case SPELL_ICE_STORM:
        case SPELL_SHADES_CONE_OF_COLD:
                // Check that we are in the correct part of the sequence.
                if ( GetLocalInt(oItem, LV_BOOM) == 3 )
                {
                    // Update the sequence (just in case something odd happens).
                    SetLocalInt(oItem, LV_BOOM, 4);
                    AlertZuggtmoy(oCaster, 4);

                    // Some feedback.
                    ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                        EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_MIND),
                                        oCaster);

                    // Run the destruction, credited to the caster and bumped
                    // out of the spell script.
                    AssignCommand(oCaster, DoOrbDestruction(oItem, oCaster));

                    // Some other things to clean up.
                    OnUnacquire(oItem, GetItemPossessor(oItem));
                    DestroyObject(oItem, 6.0); // Backup destruction.

                    // Spell is handled.
                    return TRUE;
                }
                break;
    }//switch

    // If we make it to here, abort any destruction sequence in progress, then proceed normally.
    DeleteLocalInt(oItem, LV_BOOM);
    return FALSE;
}


// -----------------------------------------------------------------------------
// oItem was unacquired/lost (by a PC or NPC).
// Run by the module.
// --> SPECIAL: Also run by a PC when the orb is destroyed.
void OnUnacquire(object oItem, object oLostBy)
{
    // Remove all effects created by oItem.
    // (This handles at least the fire resistance.)
    effect eLoop = GetFirstEffect(oLostBy);
    while ( GetIsEffectValid(eLoop) )
    {
        if ( GetEffectCreator(eLoop) == oItem )
            RemoveEffect(oLostBy, eLoop);
        // Update the loop.
        eLoop = GetNextEffect(oLostBy);
    }

    // Check for the water breathing ability.
    if ( GetLocalInt(oItem, LV_SOCKET + WATER) != 0 )
        ClearWaterBreatheFromItem(oLostBy);
}


// -----------------------------------------------------------------------------
// oItem was unequipped by a PC.
// Run by the module.
//void OnUnequip(object oItem, object oUnequippedBy)
//{
//    // Default: do nothing.
//}


// -----------------------------------------------------------------------------
// Other functions
// -----------------------------------------------------------------------------


// Jumps all party members of oParty who are within 50 feet to the indicated
// elemental node ("Air", "Earth", "Fire", or "Water").
// NOTE: This area is larger than "colossal" (~33 feet).
void DoJump(object oParty, string sElement)
{
    // Special case: cannot jump to the final location unless the boss is
    // ready to spawn.
    if ( sElement == LAST_SOCKET  &&  IsFinalJumpBlocked() )
    {
        // Sorry, cannot teleport for now.
        FloatingTextStringOnCreature("This functionality is temporarily disabled due to a massive cave-in.", oParty, FALSE);
        FloatingTextStringOnCreature("Sorry, but please try again later.", oParty, FALSE);
        SendMessageToPC(oParty, "'Later' is on the order of a few real-world hours, but could be just a few minutes if you are lucky.");
        return;
    }

    // This next line is more complicated than in ee_gem_elemental because here
    // we need to account for teleporting out of the nodes.
    object oTarget = GetWaypointByTag(sElement == LAST_SOCKET ?
                                            "WP_4ElementalPoints" :
                                            "WP_EE_" + sElement + "Node");
    object oArea   = GetArea(oParty);
    effect eImpact = EffectVisualEffect(VFX_IMP_UNSUMMON);

    // Visual pizzazz.
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_LOS_EVIL_30),
                          GetLocation(oParty));

    // Loop through party members.
    object oPC = GetFirstFactionMember(oParty);
    while ( oPC != OBJECT_INVALID )
    {
        // Only teleport party members within 15 meters (about 50 feet).
        if ( GetArea(oPC) == oArea  &&  GetDistanceBetween(oParty, oPC) <= 15.0 )
        {
            // Jump with some visuals.
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eImpact, oPC);
            DelayCommand(1.5 + Random(15)/10.0,
                AssignCommand(oPC, ClearAndJump(oTarget, TRUE)));
        }

        // Update the loop.
        oPC = GetNextFactionMember(oParty);
    }
}


// Determines whether or not jumps to Zuggtmoy's rooms should be blocked.
// Why might they be blocked? Well, when she is defeated, the temple collapses,
// and it takes time to dig her rooms out again. Or more technically, because
// her encounter has not reset yet.
int IsFinalJumpBlocked()
{
    object oEncounter = GetObjectByTag("Zuggtmoy"); // The encounter that spawns Zuggtmoy.
    object oZuggtmoy = GetNearestObjectByTag(TAG_ZUGGTMOY, oEncounter);

    // Blocked because Zuggs will not be found at the moment?
    return  !GetEncounterActive(oEncounter)  &&  OBJECT_INVALID == oZuggtmoy;
}


// Returns the element after sElement.
string NextElement(string sElement)
{
    // The order is Air -> Earth -> Fire -> Water -> LAST_SOCKET.
    if ( sElement == AIR )
        return EARTH;
    if ( sElement == EARTH )
        return FIRE;
    if ( sElement == FIRE )
        return WATER;
    if ( sElement == WATER )
        return LAST_SOCKET;

    // After the last element, and after bad input, comes "Air".
    return AIR;
}
// Returns the socketed element after sElement on the death orb.
string GetNextElement(object oItem, string sElement)
{
    // Safety check.
    if ( sElement != AIR    &&  sElement != EARTH  &&  sElement != FIRE  &&
         sElement != WATER  &&  sElement != LAST_SOCKET )
        // Make LAST_SOCKET next, if it is available.
        sElement = WATER;

    // Cycle through all elements, looking for one that has been set.
    string sNext = NextElement(sElement);
    while ( sNext != sElement  &&  !GetLocalInt(oItem, LV_SOCKET + sNext) )
        sNext = NextElement(sNext);

    // Check for a bad configuration.
    if ( !GetLocalInt(oItem, LV_SOCKET + sNext) )
        // No socketed elements found.
        return "";

    // Found it.
    return sNext;
}



// Configures the death orb for jumping to the indicated elemental node ("Air",
// "Earth", "Fire", "Water", or "All").
void SetJump(object oOrb, string sElement)
{
    // For ease of editing, we define the ResRef of the summons here:
    // (If you edit, remember to change ee_gem_elemental as well.)
    string sSummon = (sElement == LAST_SOCKET) ? "wogsumsucubusa01" :
                                                 "X1_S_" + sElement + "Small";
    // Get the element (in CAPS) corresponding to the summon ability.
    string sFirstElement = GetLocalString(oOrb, LV_FIRST_SOCKET);

    // Record the element.
    SetLocalString(oOrb, LV_CURRENT_SOCKET, sElement);
    // Set the summons.
    SetLocalString(oOrb, "X1_SUMMON_" + sFirstElement, sSummon);

    // Inform the player.
    if ( sElement != "" )
        SetName(oOrb, GetName(oOrb, TRUE) + " - " + sElement);
    else
        SetName(oOrb, "");
}


// Lets Zuggs know that the Orb is stepping closer to destruction.
void AlertZuggtmoy(object oCaster, int nStage)
{
    object oZuggtmoy = GetNearestObjectByTag(TAG_ZUGGTMOY, oCaster);

    // Zuggs is not psychic, and out of visual range is probably too far to
    // do anything useful anyway. Check audial range as well, even though
    // that is often ignored in cases like this.
    if ( !GetObjectSeen(oCaster, oZuggtmoy)  &&  !GetObjectHeard(oCaster, oZuggtmoy) )
        return;

    // Possibly trigger a transformation.
    SetLocalInt(oZuggtmoy, LV_DEATHORB_STAGE, nStage);
    SetLocalObject(oZuggtmoy, LV_DEATHORB_CASTER, oCaster);
    SignalEvent(oZuggtmoy, EventUserDefined(EVENT_DEATHORB_THREATENED));

    // Zuggs is not happy.
    switch ( nStage )
    {
        case 1: if ( GetResRef(oZuggtmoy) != "ee_zuggtmoy" )  // The Old Crone form will supply a different line in this case.
                    AssignCommand(oZuggtmoy, SpeakString("My Skull!"));
                break;
        case 2: AssignCommand(oZuggtmoy, SpeakString("Give that to me!")); break;
        case 3: AssignCommand(oZuggtmoy, SpeakString("HANDS OFF!"));       break;
        case 4: AssignCommand(oZuggtmoy, SpeakString(ColorTokenShout() + "NO!" + ColorTokenEnd()));
                AssignCommand(oZuggtmoy, PlaySound("vs_nx0heurf_097")); // Probably won't fire because she'll be dead, but anyway...
                break;
    }

    // Attack the caster, if not already.
    SetIsTemporaryEnemy(oCaster, oZuggtmoy);
    if ( !GetIsInCombat(oZuggtmoy)  ||  GetAttackTarget(oZuggtmoy) != oCaster )
    {
        if ( nStage < 3 )
            AssignCommand(oZuggtmoy, DetermineCombatRound(oCaster));
        else
            // No time for tactics. Strike swiftly!
            AssignCommand(oZuggtmoy, ActionAttack(oCaster));
    }
}


// Resets the destruction sequence if the player took too long.
void ResetDestruction(object oOrb, int nControl)
{
    // Make sure a new sequence has not started.
    if ( nControl == GetLocalInt(oOrb, LV_BOOM_CONTROL) )
        // Reset the sequence.
        DeleteLocalInt(oOrb, LV_BOOM);
}


// -----------------------------------------------------------------------------
// Functions related to the end of the orb.
// -----------------------------------------------------------------------------

// Destroys oOrb and does nasty things to Z and the ToEE.
// Must be assigned to the orb destroyer in order to give credit where credit is due.
void DoOrbDestruction(object oOrb, object oDestroyer)
{
    // Destroy the orb.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_HOWL_ODD), oDestroyer);
    FloatingTextStringOnCreature(GetName(oOrb, TRUE) + " shatters!", oDestroyer, TRUE);
    DestroyObject(oOrb);
    // For aesthetics, restore the original name:
    SetName(oOrb);


    // -----------------------------------------------------
    // Destroy Zuggtmoy, if close enough.
    // NOTE: Using "GetNearest" here to force the PC to be in the same area.
    // No fair zapping Zuggs from across the server when someone else is
    // trying to fight her.
    object oZuggtmoy = GetNearestObjectByTag(TAG_ZUGGTMOY, oDestroyer);
    if ( oZuggtmoy != OBJECT_INVALID )
    {
        int nXP;
        effect eDamage;

        // Determine how this affects Zuggs.
        if ( GetDistanceBetween(oDestroyer, oZuggtmoy) < 20.0 )
        {
            // Fatal.
            eDamage = SupernaturalEffect(EffectDeath(TRUE, TRUE));
            nXP = 2000;
        }
        else
        {
            // Merely damaging.
            eDamage = EffectLinkEffects(EffectDamage(111), EffectVisualEffect(VFX_IMP_DISEASE_S));
            nXP = 500;
        }
        // Actually affect her.
        SetImmortal(oZuggtmoy, FALSE);
        DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDamage, oZuggtmoy));
        // Plus, we really do not want Zuggs sticking around, so....
        DestroyObject(oZuggtmoy, 15.0);
        // Oddball case: Zuggs is mid-transformation.
        if ( GetLocalInt(oZuggtmoy, LV_TRANSFORM_DONE) )
        {
            // Reference point for finding the "True Form" once it is created.
            object oLandmark = GetNearestObject(OBJECT_TYPE_WAYPOINT, oZuggtmoy);
            // It could be up to 8.5 seconds before the "True Form" is created,
            // and up to 9.5 seconds before the "Old Crone" is destroyed;
            // round that up to stay on the safe side.
            AssignCommand(GetModule(), DelayCommand(10.0,
                DestroyObject(GetNearestObjectByTag(TAG_ZUGGTMOY, oLandmark))));
        }

        // Prevent the death script from repeating the end sequence.
        if ( !GetLocalInt(oZuggtmoy, LV_END_SEQUENCE) )
        {
            SetLocalInt(oZuggtmoy, LV_END_SEQUENCE, TRUE);
            // And a little extra experience for using the orb correctly.
            // Delayed so that it occurs in the combat log after the stuff more
            // directly related to Zuggs' death.
            DelayCommand(2.5, GiveXPToAll(oDestroyer, nXP));
        }
    }//if ( oZuggtmoy )

    // -----------------------------------------------------
    // Send the destroyer (and party) to someplace safer.
    DelayCommand(3.0, EscapeFromToEE(oDestroyer, oZuggtmoy));
}
