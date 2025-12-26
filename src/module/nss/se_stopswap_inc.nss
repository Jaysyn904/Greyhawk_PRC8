// file name - se_stopswap_inc v1.2
// Modified for WoG to fix the weapon portion. -- Krit
// ...and to apply to mounted characters. -- Krit
// Added support for not-unequipable cursed items. -- Krit


// Cursed (not-unequipable) items are flagged by setting the local integer
// CURSED on them. The value of this integer should be the caster level required
// to release this item with a remove curse spell. (Negative values can be used
// if the remove curse spell is not supposed to release the item.)
// NOTE: To prevent items from being dropped to the ground directly from a slot,
//       cursed items should also get the game engine's cursed flag (e.g. by
//       calling SetItemCursedFlag() on the item).
// NOTE: When a player tries to unequip a cursed item, an unequip event is sent
//       to the tag-based scripting (shortly followed by an equip event). This
//       cannot be reliably avoided due to various possibilities (e.g. item
//       destroyed, item unequipped to ground because inventory is full).
//       To see if an event "sticks", delay doing anything for half a second
//       then check the inventory slot. (There is a safety margin in that half
//       second -- sometimes 0.15 seconds is enough.)


// -----------------------------------------------------------------------------
//  CONSTANTS
// -----------------------------------------------------------------------------

// Recompile all scripts (formerly just se_stopswap_uei) if you change these constants:
const float SAFE_DISTANCE             = 5.0;  // Set safe distance to equip items during combat.
const float STEP_DISTANCE             = 1.0;  // Set distance moved to provoke an AoO in combat.
const int LAST_PC_APPEARANCE_TYPE     = 6;    // Last standard racial type.
const int UNEQUIP_WEAPON_PROVOKES_AOO = TRUE; // TRUE or FALSE flag for the AoO with weapons.

// Recompile all scripts (formerly just se_stopswap_uei and se_stopswap_ei) if you change these constants:
const string VAR_SLOT_KEY   = "SLOT_KEY_";
const string VAR_SLOT_LOCK  = "SLOT_LOCK_";
const string VAR_SWAP_LOCK  = "SLOT_SWAP_AoO_LOCK";

const string VAR_SLOT_CURSED = "CURSED";


// -----------------------------------------------------------------------------
//  PROTOTYPES
// -----------------------------------------------------------------------------


// Returns TRUE iff oCreature is under the influence of a polymorph effect.
// Note that this will return FALSE while unequipping in preparation for a
// polymorph and while equipping as a result of un-polymorphing.
int GetIsPolymorphed(object oCreature);

// Returns TRUE if nSlot a restricted slot.
// (i.e. no item swapping allowed.)
int GetIsRestrictedSlot(int nSlot);

// Returns the slot in oPC's inventory in which oItem is equipped.
// (An item is equipped during both its equipped and unequipped events.)
int GetSlotFromItem(object oItem, object oPC);

// Returns FALSE if oPC's ability to swap equipment is restricted.
// Namely, returns FALSE if oPC is in combat and within SAFE_DISTANCE
// meters of an enemy.
int GetSwapsAllowed(object oPC);

// Checks to see if oPC entered a polymorph before declaring that an
// unequip (of oItem from slot nSlot) was not allowed.
// sMessage can be used to override the default message about being close to combat.
void ConditionalReequip(object oPC, object oItem, int nSlot, string sMessage="");

// Causes oPC to provoke an attack of opportunity if oItem is (still) in oPC's
// possession and PC is not polymorphed.
void ConditionalAOO(object oPC, object oItem);

// Causes the caller to move in combat, provoking an attack of opportunity.
// Contains a few sanity checks so players are not driven insane.
// Clears all actions unless the caller is already moving, but will restore
// combat if a current target is found.
void ProvokeAOO();

// Causes the caller to step back and return, just enough to trigger an
// attack of opportunity in combat.
void ActionTwoStep();

// --------------------------------------

// Stop-swap handler to be called from the module's OnEquip event.
// Call this whenever an item is equipped so that inventory slots
// can be "unlocked".
void SE_StopSwap_Equip(object oPC, object oItem);

// Stop-swap handler to be called from the module's OnUnequip event.
// This is the guts of the stop-swap routine.
void SE_StopSwap_Unequip(object oPC, object oItem);


// -----------------------------------------------------------------------------
//  FUNCTIONS
// -----------------------------------------------------------------------------


// GetIsPolymorphed()
// -------------------------
// Returns TRUE iff oCreature is under the influence of a polymorph effect.
// Note that this will return FALSE while unequipping in preparation for a
// polymorph and while equipping as a result of un-polymorphing.
int GetIsPolymorphed(object oCreature)
{
    effect eSearch = GetFirstEffect(oCreature);
    while ( GetIsEffectValid(eSearch) )
    {
        if ( GetEffectType(eSearch) == EFFECT_TYPE_POLYMORPH )
            return TRUE;
        eSearch = GetNextEffect(oCreature);
    }
    return FALSE;
}


// GetIsRestrictedSlot()
// ---------------------
// Returns TRUE if nSlot a restricted slot.
// (i.e. no item swapping allowed.)
int GetIsRestrictedSlot(int nSlot)
{
    // List here all inventory slots that cannot be changed in combat.
    // Including the left or right hand could lead to odd results when dual-wielding.
    return nSlot == INVENTORY_SLOT_ARMS       ||
           nSlot == INVENTORY_SLOT_BELT       ||
           nSlot == INVENTORY_SLOT_BOOTS      ||
           nSlot == INVENTORY_SLOT_CHEST      || // NOTE: Game engine handles chest slot.
           nSlot == INVENTORY_SLOT_CLOAK      ||
           nSlot == INVENTORY_SLOT_HEAD       ||
           nSlot == INVENTORY_SLOT_LEFTRING   ||
           nSlot == INVENTORY_SLOT_NECK       ||
           nSlot == INVENTORY_SLOT_RIGHTRING;
}


// GetSlotFromItem()
// -------------------------
// Returns the slot in oPC's inventory in which oItem is equipped.
// (An item is equipped during both its equipped and unequipped events.)
int GetSlotFromItem(object oItem, object oPC)
{
    // Loop through the inventory slots.
    // (Item is equipped during both equipped and unequipped events.)
    int nSlot = NUM_INVENTORY_SLOTS;
    while ( nSlot-- > 0 )
        if ( GetItemInSlot(nSlot, oPC) == oItem )
            // Found oItem;
            return nSlot;

    // oItem is not in a slot.
    return -1;
}


// GetSwapsAllowed()
// -----------------
// Returns FALSE if oPC's ability to swap equipment is restricted.
// Specifically, returns FALSE if oPC is in combat and within
// SAFE_DISTANCE meters of an enemy.
int GetSwapsAllowed(object oPC)
{
    // Check combat status.
    if ( GetIsInCombat(oPC) )
    {
        // Check distance to the nearest enemy.
        // (Probably more processor-intensive than checking the combat state,
        // hence this is the second condition checked.)
        float fDistance = GetDistanceBetween(oPC,
                GetNearestCreature(CREATURE_TYPE_PERCEPTION, PERCEPTION_SEEN, oPC, 1,
                                   CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY,
                                   CREATURE_TYPE_IS_ALIVE, TRUE));
        // Check for being within the minimum distance (and an enemy being found).
        if ( 0.0 < fDistance  &&  fDistance < SAFE_DISTANCE )
            // In combat, close to an enemy. Swaps are restricted.
            return FALSE;
    }

    // If we get here, no restrictions need to be enforced.
    return TRUE;
}


// ConditionalReequip()
// ---------
// Checks to see if oPC entered a polymorph before declaring that an
// unequip (of oItem from slot nSlot) was not allowed.
// sMessage can be used to override the default message about being close to combat.
void ConditionalReequip(object oPC, object oItem, int nSlot, string sMessage="")
{
    // Check for an item being destroyed or otherwise lost as well as a polymorph.
    if ( GetItemPossessor(oItem) == oPC  &&  !GetIsPolymorphed(oPC) )
    {
        if ( sMessage == "" )
            sMessage = "You cannot unequip " + GetName(oItem) + " this close to combat!";

        // Lock the slot and record the key.
        SetLocalInt(oPC, VAR_SLOT_LOCK + IntToString(nSlot), TRUE);
        SetLocalObject(oPC, VAR_SLOT_KEY + IntToString(nSlot), oItem);

        // Force the PC to re-equip the item.
        AssignCommand(oPC, ActionEquipItem(oItem, nSlot));
        SendMessageToPC(oPC, sMessage);
    }
}


// ConditionalAOO()
// ---------
// Causes oPC to provoke an attack of opportunity if oItem is (still) in oPC's
// possession and PC is not polymorphed.
void ConditionalAOO(object oPC, object oItem)
{
    // Make sure oItem is still possessed by oPC (i.e. it was not disarmed or
    // destroyed) and oPC did not just enter a polymorph.
    if ( GetItemPossessor(oItem) == oPC  &&  !GetIsPolymorphed(oPC) )
    {
        // Generate attacks of opportunity and inform the player.
        SendMessageToPC(oPC, "Unequipping " + GetName(oItem) + " provokes attacks of opportunity!");
        AssignCommand(oPC, ProvokeAOO());
    }
}


// ProvokeAOO()
// ---------
// Causes the caller to move in combat, provoking an attack of opportunity.
// Contains a few sanity checks so players are not driven insane.
// Clears all actions unless the caller is already moving, but will restore
// combat if a current target is found.
void ProvokeAOO()
{
    // See if we're already moving.
    if ( GetCurrentAction() == ACTION_MOVETOPOINT )
        // No need to interrupt player-requested movement.
        return;

    // Record the current target.
    object oTarget = GetAttackTarget();
    if ( !GetIsObjectValid(oTarget) )
    {
        // Sometimes the current target gets lost. Substitute a nearby enemy.
        oTarget = GetNearestCreature(CREATURE_TYPE_PERCEPTION, PERCEPTION_SEEN, OBJECT_SELF, 1,
                                     CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY,
                                     CREATURE_TYPE_IS_ALIVE, TRUE);
        // Sanity check: is enemy in range?
        float fDistEnemy = GetDistanceToObject(oTarget);
        if ( fDistEnemy < 0.0  ||  SAFE_DISTANCE <= fDistEnemy )
            oTarget = OBJECT_INVALID;
    }

    // Take control of the caller.
    ClearAllActions();
    // Step backwards.
    ActionTwoStep();
    // Restore user control.
    ActionDoCommand(SetCommandable(TRUE));
    // Restore combat, if appropriate.
    if ( oTarget != OBJECT_INVALID )
        // Add the attack to the action queue. (ActionAttack alone bypasses the queue.)
        ActionDoCommand(ActionAttack(oTarget));

    // Ensure the movement cannot be interrupted.
    SetCommandable(FALSE);
}


// Wrapper for SetFacing because we must be commandable.
// There is some redundancy with the way things are currently setup, but
// that's so things are less likely to break if changes are made.
void RestoreFacing(float fFacing)
{
    int bCommandable = GetCommandable();

    SetCommandable(TRUE);
    SetFacing(fFacing);
    SetCommandable(bCommandable);
}


// ActionTwoStep()
// ---------------------
// Causes the caller to step back and return, just enough to trigger an
// attack of opportunity in combat.
void ActionTwoStep()
{
    // Decompose the creature's current location.
    location lSource   = GetLocation(OBJECT_SELF);
    object   oArea     = GetAreaFromLocation(lSource);
    vector   vPosition = GetPositionFromLocation(lSource);
    float    fFacing   = GetFacingFromLocation(lSource);

    // Generate a position behind the creature.
    float fX = STEP_DISTANCE * cos(fFacing + 180.0);
    float fY = STEP_DISTANCE * sin(fFacing + 180.0);
    vector vBackwards = Vector(fX, fY);
    // Convert the generated vector into a location.
    location lDestination = Location(oArea, vPosition + vBackwards, fFacing);

    // Run to the new location and back.
    ActionMoveToLocation(lDestination, TRUE);
    ActionMoveToLocation(lSource, TRUE);
    // Restore the facing in case we turned to move.
    ActionDoCommand(RestoreFacing(fFacing));
}


// -----------------------------------------------------------------------------
//  MASTER FUNCTIONS
// -----------------------------------------------------------------------------


// Stop-swap handler to be called from the module's OnEquip event.
// Call this whenever an item is equipped so that inventory slots
// can be "unlocked".
void SE_StopSwap_Equip(object oPC, object oItem)
{
    int nSlot = GetSlotFromItem(oItem, oPC);

    // See if oItem is the key that will unlock nSlot.
    if ( GetLocalObject(oPC, VAR_SLOT_KEY + IntToString(nSlot)) == oItem )
    {
        // unlock the slot
        DeleteLocalInt(oPC, VAR_SLOT_LOCK + IntToString(nSlot));
        DeleteLocalObject(oPC, VAR_SLOT_KEY + IntToString(nSlot));
    }
}


// Stop-swap handler to be called from the module's OnUnequip event.
// This is the guts of the stop-swap routine.
void SE_StopSwap_Unequip(object oPC, object oItem)
{
    int nSlot = GetSlotFromItem(oItem, oPC);

    // Do not restrict if oPC is polymorphed (i.e. the polymorph was cancelled).
    if ( GetIsPolymorphed(oPC) )
        return;

    // Do not restrict if the slot is locked.
    // (A locked slot indicates that the unequip originated from this routine,
    // so it should be allowed no matter what. This prevents an infinite loop.)
    if ( GetLocalInt(oPC, VAR_SLOT_LOCK + IntToString(nSlot)) )
        return;

    // Restrict cursed items.
    if ( GetLocalInt(oItem, VAR_SLOT_CURSED) != 0 )
    {
        DelayCommand(0.1, ConditionalReequip(oPC, oItem, nSlot,     // This message is patterened after BioWare's cursed item messages,
                     "That item cannot be unequipped."));           // specifically StrRef 83600 ("That item cannot be transferred.")
        return;                                                     // and 83601 ("That item cannot be given away.").
    }

    // Do not restrict if oPC is not endagered.
    if ( GetSwapsAllowed(oPC) )
        return;

    // Restrict slots not allowed to be changed in comabt.
    if ( GetIsRestrictedSlot(nSlot) )
    {
        DelayCommand(0.1, ConditionalReequip(oPC, oItem, nSlot));
        return;
    }

    // Restrict hand-held item (e.g. weapon) swaps.
    if ( nSlot == INVENTORY_SLOT_RIGHTHAND  ||  nSlot == INVENTORY_SLOT_LEFTHAND )
    {
        // Make sure swap consequences should be implemented and are not already.
        if ( UNEQUIP_WEAPON_PROVOKES_AOO  &&  !GetLocalInt(oPC, VAR_SWAP_LOCK) )
        {
            // Flag that an AoO being generated (for 2 seconds -- 1 attack flurry).
            SetLocalInt(oPC, VAR_SWAP_LOCK, TRUE);
            DelayCommand(2.0, DeleteLocalInt(oPC, VAR_SWAP_LOCK));

            // Have oPC provoke an attack of opportunity.
            // Delayed so dual-wield weapon changes go through as expected and
            // so non-swap events (e.g. disarmed, weapon destroyed) can be detected.
            DelayCommand(0.1, ConditionalAOO(oPC, oItem));
        }
    }
}

