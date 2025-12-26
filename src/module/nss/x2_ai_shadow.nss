//::///////////////////////////////////////////////
//:: x2_ai_shadow
//:: Copyright (c) 2003 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Shadows should only do touch attacks.

    Make that "usually". -- TK.

    NOTE: These touch attacks incur attacks of
    opportunity unless the shadows are given the
    improved combat casting feat.
*/
//:://////////////////////////////////////////////
//:: Created By: Brent
//:: Created On: September 2003
//:://////////////////////////////////////////////


#include "x2_inc_switches"
#include "x0_i0_enemy"


// If the likelihood of a touch attack meets or exceeds N-in-20, then touch
// attacks will be used in preference to regular attacks, regardless of how
// many regular attacks a shadow has. (This gives the "true shadow experience"
// to weaker characters.) The following integer defines N.
const int TOUCH_ONLY_THRESHOLD = 16;
// To disable this option, set to 20 or higher.

// The following integer defines "close" when comparing touch attacks to
// regular attacks. If the difference in expected hits (over 20 rounds) is
// within this number, then there is an element of randomness as to which
// type of attack is used.
const int CLOSE_CALL = 5;
// For maximum effectiveness, set to 0 (no randomness) if the shadow's claws
// do not have an on-hit ability drain.


// -----------------------------------------------


// Wrapper for the strength attack.
void DoStrengthAttack(object oEnemy);

// Returns TRUE if oAttacker could hit oTarget at least as often with a touch
// attack as with a regular attack sequence. This function is not perfect, but
// it handles the most common circumstances adequately.
int GetTouchIsHelpful(object oAttacker, object oTarget);


void main()
{
    // For run-time efficiency.
    object oSelf = OBJECT_SELF;

    // A mini-timestamp used in case the command to clear a flag gets lost.
    // This timestamp is 1-based (goes from 1 to 60).
    int nCurTime = GetTimeSecond() + 1;

    // Prevent stacking of actions.
    int nFlagTime = GetLocalInt(oSelf, "SHADOW_COMBAT_RUNNING");
    if ( nCurTime < nFlagTime )
        // Adjust for wrap-around.
        nFlagTime -= 60;
    // Only respect flags younger than one round (six seconds) old.
    if ( nCurTime < nFlagTime + 6  &&  nFlagTime != 0 )
    {
        // Already making an attack. We're done for now.
        SetCreatureOverrideAIScriptFinished(oSelf);
        return;
    }

    // Shadowdancer shadows have a 66% chance of running the default combat AI
    if ( GetTag(oSelf) == "X1_S_SHADLORD"  ||  GetResRef(oSelf) == "x2_s_eshadlord" )
    {
        if ( GetLocalInt(oSelf, "SHADOW_COMBAT_DEFAULT") )
            // Already determined default AI for this round.
            return;
        else if ( d3() > 1 )
        {
            // Use default combat AI this round.
            SetLocalInt(oSelf, "SHADOW_COMBAT_DEFAULT", TRUE);
            DelayCommand(5.0, SetLocalInt(oSelf, "SHADOW_COMBAT_DEFAULT", FALSE));
            return;
        }
    }

    // Determine who to attack.
    object oEnemy = GetLocalObject(oSelf, "X2_NW_I0_GENERIC_INTRUDER");
    if ( !GetIsObjectValid(oEnemy) )
        oEnemy = GetNearestSeenEnemy(oSelf);

    // If no target found, fall down to the default AI.
    if ( !GetIsObjectValid(oEnemy) )
        return;

    // If target has been determined immune to ability drain, use the default AI.
    if ( GetLocalInt(oSelf, "SHADOW_COMBAT_IMMUNE_" + ObjectToString(oEnemy)) )
    {
        // Be aware of immunity expiring.
        if ( GetIsImmune(oEnemy, IMMUNITY_TYPE_ABILITY_DECREASE) )
            return;
        else
            // Hah! You're vulnerable now!
            DeleteLocalInt(oSelf, "SHADOW_COMBAT_IMMUNE_" + ObjectToString(oEnemy));
    }

    // If the target is not easier to hit with a touch attack, use the default AI.
    if ( !GetTouchIsHelpful(oSelf, oEnemy) )
        return;

    // We're handling this round.
    SetCreatureOverrideAIScriptFinished(oSelf);
    // Run the special attack on a delay so shadows don't appear synchronized.
    DelayCommand(IntToFloat(Random(7)) / 3.0, DoStrengthAttack(oEnemy));
    // Prevent double-firings before the attack is done.
    SetLocalInt(oSelf, "SHADOW_COMBAT_RUNNING", nCurTime);
}


// -----------------------------------------------


// Wrapper for the strength attack.
void DoStrengthAttack(object oEnemy)
{
    ClearAllActions();
    // Strength drain.
    ActionCastSpellAtObject(769, oEnemy, METAMAGIC_ANY, TRUE);
    // Allow this AI to fire once the attack is done.
    ActionDoCommand(SetLocalInt(OBJECT_SELF, "SHADOW_COMBAT_RUNNING", 0));
    // Don't drop out of combat.
    ActionDoCommand(ActionAttack(oEnemy));
}


// Returns the attack bonus granted by a weapon that would be used in combat
// by oAttacker. (i.e. a weapon that is equipped.)
// Ignores attack penalties, as well as racial- and alignment- specific bonuses
// (which are unlikely on the shadow's weapon).
int GetWeaponAttackBonus(object oAttacker)
{
    int nBonus = 0;

    // Get a weapon that would be used in regular combat.
    object oWeapon = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oAttacker);
    if ( oWeapon == OBJECT_INVALID )
    {
        oWeapon = GetItemInSlot(INVENTORY_SLOT_CWEAPON_R, oAttacker);
        if ( oWeapon == OBJECT_INVALID )
        {
            oWeapon = GetItemInSlot(INVENTORY_SLOT_CWEAPON_L, oAttacker);
            if ( oWeapon == OBJECT_INVALID )
            {
                oWeapon = GetItemInSlot(INVENTORY_SLOT_CWEAPON_B, oAttacker);
                if ( oWeapon == OBJECT_INVALID )
                    // No weapon. Check for gloves.
                    oWeapon = GetItemInSlot(INVENTORY_SLOT_ARMS, oAttacker);
            }
        }
    }

    // Cycle through item properties.
    itemproperty ipBonus = GetFirstItemProperty(oWeapon);
    while ( GetIsItemPropertyValid(ipBonus) )
    {
        // Is this an attack bonus?
        int nPropType = GetItemPropertyType(ipBonus);
        if ( nPropType == ITEM_PROPERTY_ATTACK_BONUS  ||
             nPropType == ITEM_PROPERTY_ENHANCEMENT_BONUS )
        {
            // Remember the largest bonus.
            int nPropBonus = GetItemPropertyCostTableValue(ipBonus);
            if ( nPropBonus > nBonus )
                nBonus = nPropBonus;
        }
        // Update the loop.
        ipBonus = GetNextItemProperty(oWeapon);
    }

    return nBonus;
}


// Returns the AC value of the item in slot nSlot of oCreature, if that item
// exists and has one of the designated base item types.
int GetSlotItemAC(int nSlot, object oCreature, int nType1, int nType2=BASE_ITEM_INVALID,
                  int nType3=BASE_ITEM_INVALID, int nType4=BASE_ITEM_INVALID,
                  int nType5=BASE_ITEM_INVALID, int nType6=BASE_ITEM_INVALID,
                  int nType7=BASE_ITEM_INVALID, int nType8=BASE_ITEM_INVALID)
{
    object oItem = GetItemInSlot(nSlot, oCreature);

    if ( oItem != OBJECT_INVALID )
    {
        // Check the type of the item.
        int nType = GetBaseItemType(oItem);
        if ( nType == nType1  ||  nType == nType2  ||  nType == nType3  ||
             nType == nType4  ||  nType == nType5  ||  nType == nType6  ||
             nType == nType7  ||  nType == nType8 )
            // Count this item's AC.
            return GetItemACValue(oItem);
    }

    // Did not match the base item type. No AC to count.
    return 0;
}


// Returns TRUE if oAttacker could hit oTarget at least as often with a touch
// attack as with a regular attack sequence. This function is not perfect, but
// it handles the most common circumstances adequately.
int GetTouchIsHelpful(object oAttacker, object oTarget)
{
    int nTargetAC = GetAC(oTarget);

    // See how good our attacks are.
    int nAttackBonus = GetBaseAttackBonus(oAttacker);
    int nAttacksPerRound = 1 + (nAttackBonus - 1) / 5;
    nAttackBonus += GetAbilityModifier(ABILITY_STRENGTH, oAttacker);

    // See how much extra AB a melee routine would have.
    int nMeleeAdvantage = 0;
    // Finesse: (must be done first with the current implementation)
    if ( GetHasFeat(FEAT_WEAPON_FINESSE) )
    {
        nMeleeAdvantage = GetAbilityModifier(ABILITY_DEXTERITY, oAttacker) -
                          GetAbilityModifier(ABILITY_STRENGTH, oAttacker);
        // Make sure finesse is actually beneficial.
        if ( nMeleeAdvantage < 0 )
            nMeleeAdvantage = 0;
    }
    // Item properties:
    nMeleeAdvantage += GetWeaponAttackBonus(oAttacker);

    // See how much item-based AC a touch attack would ignore.
    // (Effect-based AC is impossible to identify in this regard.)
    int nTouchAdvantage = 0;
    // Sum up the armor contributed by armor, shield, and natural AC from the
    // various inventory slots. (Aware of CEP 2.2's base items.)
    nTouchAdvantage += GetItemACValue(GetItemInSlot(INVENTORY_SLOT_CHEST, oTarget));
    nTouchAdvantage += GetSlotItemAC(INVENTORY_SLOT_ARMS, oTarget, BASE_ITEM_BRACER,
                                     362);                                      // CEP's "bracer, shield"
    nTouchAdvantage += GetSlotItemAC(INVENTORY_SLOT_LEFTHAND, oTarget,
                                     BASE_ITEM_SMALLSHIELD, BASE_ITEM_LARGESHIELD,
                                     BASE_ITEM_TOWERSHIELD, 341, 345, 346, 352, // CEP's shields (small, large, tower) and buckler
                                     367);                                      // CEP's "torch, shield"
    nTouchAdvantage += GetSlotItemAC(INVENTORY_SLOT_CLOAK, oTarget, 363, 365, 366); // CEP's armor-, natural-, and shield- cloaks
    nTouchAdvantage += GetSlotItemAC(INVENTORY_SLOT_LEFTRING, oTarget, 353, 354,// CEP's armor- and natural- rings
                                     355, 368, 369, 370);                       // CEP's shield-ring and armor-, natrual-, and shield- ring2's.
    nTouchAdvantage += GetSlotItemAC(INVENTORY_SLOT_RIGHTRING, oTarget, 353, 354, // (Same as left ring.)
                                     355, 368, 369, 370);
    nTouchAdvantage += GetSlotItemAC(INVENTORY_SLOT_NECK, oTarget, BASE_ITEM_AMULET,
                                     351, 356, 358, 371, 373);                  // CEP's amulet2, armor- and shield- amulets, and armor- and shield- amulet2's.
    nTouchAdvantage += GetSlotItemAC(INVENTORY_SLOT_BELT, oTarget, 359, 360, 361); // CEP's armor-, natural-, and shield- belts


    // Calculate the expected number of touch hits over 20 rounds.
    int nTouchHits = (nAttackBonus + 21) - (nTargetAC - nTouchAdvantage);
    // Adjust for auto-hits and auto-misses.
    if ( nTouchHits > 19 )
        nTouchHits = 19;
    else if ( nTouchHits < 1 )
        nTouchHits = 1;

    // Calculate the expected number of regular hits over 20 rounds.
    int nRegularBaseHits = (nAttackBonus + nMeleeAdvantage + 21) - nTargetAC;
    int nRegularHits = 0;
    // Factor in multiple attacks.
    while ( nAttacksPerRound-- > 0 )
    {
        // Adjust for auto-hits and auto-misses.
        if ( nRegularBaseHits > 19 )
            nRegularHits += 19;
        else if ( nRegularBaseHits < 1 )
            nRegularHits += 1;
        else
            nRegularHits += nRegularBaseHits;
        // Reduce AB by 5 for additional attacks.
        nRegularBaseHits -= 5;
    }

    // Are touch attacks just too good to pass up?
    if ( nTouchHits >= TOUCH_ONLY_THRESHOLD )
        return TRUE;

    // Finally, do we get more touch hits on average than a regular attack routine?
    // Give or take being a "close call".
    return nTouchHits >= nRegularHits + Random(2*CLOSE_CALL + 1) - CLOSE_CALL;
}

