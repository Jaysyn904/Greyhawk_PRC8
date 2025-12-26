//::///////////////////////////////////////////////////
//:: X0_O2_UNIQ_PERS.NSS
//:: OnOpened/OnDeath script for a treasure container.
//::
//:: Treasure type: Any, random selection from whatever is in the base container.
//::                If any items in the chest have the same tag, only one will
//::                spawn for a given party.
//:: Treasure level: TREASURE_TYPE_UNIQUE
//::
//:: This treasure will be unique per party, persistent over server resets.
//:: (Written for WoG, not by BioWare, but keeping the "X0" prefix because
//:: this is based on the SoU treasure system.)
//::
//:: NOT COMPATIBLE WITH THE x0_o2_*uniq SCRIPTS! Do not mix-and-match for
//:: containers feeding off the same base treasure container.
//::
//:: REQUIRES x0_o2_uniq_pers2 as the OnDisturbed event handler.
//::///////////////////////////////////////////////////
//:: I have avoided including x0_i0_treasure because that #include neglects
//:: the "const" keyword for its string constants, meaning including it adds
//:: overhead. The constants I needed from that have been defined below.
//:: (Although I did shorten sTreasureGeneratedVarname to get LV_DONE_FLAG.)
//:: Constants need to be kept in sync with those in x0_o2_uniq_pers2.
//:: -- The Krit
//::///////////////////////////////////////////////////
//:: There is an assumption made that area tags will not contain a double
//:: underscore (__). Not a big deal, as there would still need to be some
//:: other uncommon conditions before there is a problem, but it's something
//:: to be aware of.
//:: -- The Krit
//::///////////////////////////////////////////////////
//:: I have tried to err on the side of blocking an item from spawning, in the
//:: interest of limiting exploits. On the other hand, such blocks will only
//:: be until the next server reset, so should not be too bad in practice.
//:: (See the OnDisturbed script for the persistent blocking of duplicate spawns.)
//:: -- The Krit
//::///////////////////////////////////////////////////


#include "nw_o2_coninclude"


// Local variable name prefix indicating that treasure has been generated.
const string LV_DONE_FLAG = "X0_TREASURE_GENERATED_";
// Tags of the chests containing the treasure options.
const string sContUniqTag = "X0_TREASURE_UNIQ";
const string sModContUniq = "X0_MOD_TREASURE_UNIQ";

// Tag of the item that will be used to persistently store data.
const string DATABASE_ITEM_TAG = "dmstartingtoken";


// Returns the number of items in oBaseCont that are not flagged as having already
// been spawned for oAdventurer (or someone in oAdventurer's party or area).
int GetNumAvailableLootItems(object oBaseCont, object oAdventurer);
// Returns the nNth available item from oBaseCont, starting with the 0th (rather than 1st).
object GetLootItem(object oBaseCont, object oAdventurer, int nNth);
// Returns TRUE or FALSE, depending on whether or not the local integer named
// sVarName is set to TRUE on any member of oPC's party or any PC in oPC's area.
// (Technically, it returns the value found if any, which works out OK as long
// as these local variables are never set to anything other than TRUE or FALSE.)
int GetAreaPartyFlag(object oPC, string sVarName);
// Sets the local integer sVarName to TRUE on all PCs in oPC's party and all
// in oPC's area.
void SetAreaPartyFlag(object oPC, string sVarName);


// -----------------------------------------------------------------------------


void main()
{
    object oAdventurer = GetLastOpener();
    object oContainer = OBJECT_SELF;

    // Prevent duplicate treasure generation
    string sFlagName = LV_DONE_FLAG + ObjectToString(oContainer);
    if ( GetAreaPartyFlag(oAdventurer, sFlagName) )
        return;
    SetAreaPartyFlag(oAdventurer, sFlagName);
    // Also make sure we do not already have treasure (left behind by someone else?).
    if ( GetFirstItemInInventory(oContainer) != OBJECT_INVALID )
        return;

    // Locate the base container
    object oBaseCont = GetNearestObjectByTag(sContUniqTag);
    if ( oBaseCont == OBJECT_INVALID )
        oBaseCont = GetObjectByTag(sModContUniq);
    if ( oBaseCont == OBJECT_INVALID )
    {
        // No base container available; drop down to OC treasure generation.
        GenerateTreasure(TREASURE_BOSS, oAdventurer, oContainer);
        return;
    }

    // Get the number of available items
    int nNumChoices = GetNumAvailableLootItems(oBaseCont, oAdventurer);
    if ( nNumChoices < 1 )
        // Out of treasure.
        return;

    // Pick an available item for treasure.
    object oItem = GetLootItem(oBaseCont, oAdventurer, Random(nNumChoices));
    // Mark this choice as having been made for this PC (until the server
    // resets -- persistence is handled OnDisturbed).
    sFlagName = LV_DONE_FLAG + GetTag(GetArea(oBaseCont)) + "__" + GetTag(oItem);
    SetAreaPartyFlag(oAdventurer, sFlagName);
    // Spawn the item, then record it to prevent simultaneous dupes (in case the
    // player decides to not take the item).
    oItem = CopyItem(oItem, oContainer, TRUE);
    SetLocalObject(oBaseCont, LV_DONE_FLAG + GetTag(oItem), oItem);
    SetLocalObject(oContainer, LV_DONE_FLAG, oItem); // Used OnDisturbed.
}


// Returns the number of items in oBaseCont that are not flagged as having already
// been spawned for oAdventurer (and are not still spawned in the area).
int GetNumAvailableLootItems(object oBaseCont, object oAdventurer)
{
    int nCount = 0;
    string sFlagBase = LV_DONE_FLAG + GetTag(GetArea(oBaseCont));
    object oArea = GetArea(OBJECT_SELF); // The area of the container.
    object oSpawned; // Set in a loop.

    // First, check for the "all distributed" flag.
    if ( GetAreaPartyFlag(oAdventurer, sFlagBase) )
        return 0;
    sFlagBase += "__";

    // Second, cycle through the items in oBaseCont.
    // (To be kept in logical sync with the loop in GetLootItem().)
    object oItem = GetFirstItemInInventory(oBaseCont);
    while ( oItem != OBJECT_INVALID )
    {
        // If this item is not currectly spawned in the area.
        oSpawned = GetLocalObject(oBaseCont, LV_DONE_FLAG + GetTag(oItem));
        if ( GetArea(oSpawned) != oArea  &&  GetArea(GetItemPossessor(oSpawned)) != oArea )
            // If this item has not already spawned for oAdventurer (et al.).
            // (Typically the more expensive check, so done second.)
            if ( !GetAreaPartyFlag(oAdventurer, sFlagBase + GetTag(oItem)) )
                // Item available.
                nCount++;
        // Update the loop.
        oItem = GetNextItemInInventory(oBaseCont);
    }

    return nCount;
}


// Returns the nNth available item from oBaseCont, starting with the 0th (rather than 1st).
object GetLootItem(object oBaseCont, object oAdventurer, int nNth)
{
    string sFlagBase = LV_DONE_FLAG + GetTag(GetArea(oBaseCont)) + "__";
    object oArea = GetArea(OBJECT_SELF); // The area of the container.
    object oSpawned; // Set in a loop.
    object oFound = OBJECT_INVALID;

    // Cycle through the items in oBaseCont.
    // (To be kept in logical sync with the loop in GetNumAvailableLootItems().)
    object oItem = GetFirstItemInInventory(oBaseCont);
    while ( oItem != OBJECT_INVALID  &&  nNth >= 0 )
    {
        // If this item is not currectly spawned in the area.
        oSpawned = GetLocalObject(oBaseCont, LV_DONE_FLAG + GetTag(oItem));
        if ( GetArea(oSpawned) != oArea  &&  GetArea(GetItemPossessor(oSpawned)) != oArea )
            // If this item has not already spawned for oAdventurer (et al.).
            // (Typically the more expensive check, so done second.)
            if ( !GetAreaPartyFlag(oAdventurer, sFlagBase + GetTag(oItem)) )
            {
                // Item available.
                oFound = oItem;
                nNth--;
            }
        // Update the loop.
        oItem = GetNextItemInInventory(oBaseCont);
    }

    return oFound;
}


// Returns TRUE or FALSE, depending on whether or not the local integer named
// sVarName is set to a true value on any member of oPC's party or any PC in oPC's area.
// This also makes sure the flag (as a boolean value) is synched across the party.
// (This does not support non-boolean values because I don't want to waste time
// looking for the highest integer value.)
int GetAreaPartyFlag(object oPC, string sVarName)
{
    int bFlag = FALSE;
    object oVarHolder; // Set inside loops.

    // First, check the party for the requested flag.
    object oOtherPC = GetFirstFactionMember(oPC);
    while ( !bFlag  &&  oOtherPC != OBJECT_INVALID )
    {
        // Is the flag set?
        if ( GetLocalInt(oOtherPC, sVarName) )
            bFlag = TRUE;
        else
        {
            // Also check the persistently-stored version.
            oVarHolder = GetItemPossessedBy(oOtherPC, DATABASE_ITEM_TAG);
            bFlag =  GetLocalInt(oVarHolder, sVarName) != 0; // Forcing the flag to TRUE or FALSE.
        }
        // Update the loop.
        oOtherPC = GetNextFactionMember(oPC);
    }

    if ( bFlag )
    {
        // We found the flag. Now make sure everyone in the party has it set (non-persistently).
        oOtherPC = GetFirstFactionMember(oPC);
        while ( oOtherPC != OBJECT_INVALID )
        {
            SetLocalInt(oOtherPC, sVarName, TRUE);
            oOtherPC = GetNextFactionMember(oPC);
        }
    }
    else
    {
        // Not set on anyone in the party, so now check all PCs in the area.
        object oArea = GetArea(oPC);
        oOtherPC = GetFirstPC();
        while ( !bFlag  &&  oOtherPC != OBJECT_INVALID )
        {
            // Is the flag set?
            if ( GetLocalInt(oOtherPC, sVarName) )
                bFlag = TRUE;
            else
            {
                // Also check the persistently-stored version.
                oVarHolder = GetItemPossessedBy(oOtherPC, DATABASE_ITEM_TAG);
                bFlag =  GetLocalInt(oVarHolder, sVarName) != 0; // Forcing the flag to TRUE or FALSE.
            }
            // Update the loop.
            oOtherPC = GetNextPC();
        }
    }

    // If the flag is set anywhere we care about, we've found it by now.
    return bFlag;
}


// Sets the local integer sVarName to TRUE on all PCs in oPC's party and all
// in oPC's area.
// (Set on those in the area because it is too easy to drop party momentarily to
// otherwise get around this.)
void SetAreaPartyFlag(object oPC, string sVarName)
{
    object oArea = GetArea(oPC);

    // Loop through all PCs.
    object oOtherPC = GetFirstPC();
    while ( oOtherPC != OBJECT_INVALID )
    {
        // Check for same party or same area.
        if ( GetFactionEqual(oOtherPC, oPC)  ||  GetArea(oOtherPC) == oArea )
            SetLocalInt(oOtherPC, sVarName, TRUE);
        oOtherPC = GetNextPC();
    }
}

