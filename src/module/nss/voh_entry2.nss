// "Actions taken" script for the portal to Hommlet.
// Delvels the PC speaker and teleports to Hommlet.


// Removes any excess items beyond what a PC normally starts with.
// Does not provide these items, as then a PC could give his starting
// items to someone else, thus "doubling-up" on them.
void ResetStartingItems(object oPC);

// Jumps the caller to the indicated object (presumably a waypoint).
void DoWaypointJump(object oTarget);


void main()
{
    object oPC = GetPCSpeaker();

    // Delevel the PC.
    SetXP(oPC, 0);

    // Strip excess items.
    ResetStartingItems(oPC);

    // Remember from where we will have come.
    SetLocalLocation(oPC, "ls_stored_loc", GetLocation(oPC));

    // Visual fun.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), oPC);

    // Jump to Hommlet.
    DelayCommand(3.0, AssignCommand(oPC, DoWaypointJump(GetWaypointByTag("VoH_SpawnPoint"))));
}


// Jumps the caller to the indicated object (presumably a waypoint).
//
void DoWaypointJump(object oTarget)
{
    // Abort if an invalid target was specified.
    if ( GetArea(oTarget) == OBJECT_INVALID )
        return;

    // Get over there.
    ClearAllActions();
    JumpToObject(oTarget);
}


// Removes any excess items beyond what a PC normally starts with.
// Does not provide these items, as then a PC could give his starting
// items to someone else, thus "doubling-up" on them.
//
void ResetStartingItems(object oPC)
{
    string sResRef = "";

    // Remove excess gold.
    if ( GetGold(oPC) > 1000 )
        AssignCommand(oPC, TakeGoldFromCreature(GetGold(oPC) - 1000, oPC, TRUE));

    // Cycle through inventory.
    object oGear = GetFirstItemInInventory(oPC);
    while ( GetIsObjectValid(oGear) )
    {
        // Exclude allowed items from the destruction.
        // This probably should use tags instead of ResRefs, but I have the
        // ResRefs in front of me.
        sResRef = GetResRef(oGear);
        if ( !GetPlotFlag(oGear)  &&  !GetItemCursedFlag(oGear)  &&
             sResRef != "bedroll"           &&  sResRef != "foodration"       &&
             sResRef != "skinningknife"     &&  sResRef != "hc_tinderbox"     &&
             sResRef != "watercanteen"      &&  sResRef != "potionofcurec001" &&
             sResRef != "emotewand"         &&  sResRef != "dmfi_pc_emote"    &&
             sResRef != "dmfi_pc_dicebag"   &&  sResRef != "dmfi_pc_follow"   &&
             sResRef != "healability"       &&  sResRef != "dmstartingtoken"  &&
             sResRef != "bookofsummons"     &&  sResRef != "WandofColdfinger" &&
             sResRef != "thievestools"      &&  sResRef != "thievestoolsm001" &&
             sResRef != "paladinsbadgeofc"  &&  sResRef != "paladinsholysymb" &&
             sResRef != "trackertool" )
            // Item is beyond starting equipment.
            DestroyObject(oGear);

        // Update the loop.
        oGear = GetNextItemInInventory(oPC);
    }

    // Cycle through inventory slots (excluding creature slots).
    int nSlot = NUM_INVENTORY_SLOTS - 4;
    while ( nSlot-- > 0 )
    {
        oGear = GetItemInSlot(nSlot, oPC);

        if ( nSlot != INVENTORY_SLOT_CHEST )
        {
            // Only cursed/plot equipment is allowed.
            // Also allow the equipable starting equipment.
            sResRef = GetResRef(oGear);
            if ( oGear != OBJECT_INVALID     &&
                 !GetPlotFlag(oGear)         && !GetItemCursedFlag(oGear)  &&
                 sResRef != "skinningknife"  &&  sResRef != "thievestoolsm001" )
                // Not allowed.
                DestroyObject(oGear);
        }
        // Only non-magical robes are allowed, unless cursed/plot.
        else if ( oGear != OBJECT_INVALID  &&  GetGoldPieceValue(oGear) > 1  &&
                  !GetPlotFlag(oGear)      &&  !GetItemCursedFlag(oGear) )
        {
            // Replace the armor with a commoner outfit.
            DestroyObject(oGear);
            oGear = CreateItemOnObject("nw_cloth022", oPC);
            AssignCommand(oPC, ActionEquipItem(oGear, INVENTORY_SLOT_CHEST));
        }
    }
}
