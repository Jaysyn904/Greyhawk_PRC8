//::///////////////////////////////////////////////////
//:: X0_O2_ANYUNIQ.NSS
//:: OnOpened/OnDeath script for a treasure container.
//:: Treasure type: Any, random selection from whatever is in base container
//:: Treasure level: TREASURE_TYPE_UNIQUE
//::
//:: Copyright (c) 2002 Floodgate Entertainment
//:: Created By: Naomi Novik
//:: Created On: 11/21/2002
//::///////////////////////////////////////////////////
//:: Modified:
//:: * Better seleciton of an item for the second and later executions in an area.
//:: * Blocks some items that were found earlier by the party (persistent world support).
//:: * Resets the treasure after time has passed (multiple party support).
//:: -- The Krit, February 2011
//::///////////////////////////////////////////////////


#include "x0_i0_treasure"
#include "x0_i0_partywide"


// A flag on an item (or base container) to indicate it is unique party-wide.
const string LV_UNIQUE = "TK_TREASURE_PARTYWIDE_UNIQUE";
// A flag on a base container to indicate it should be made not useable.
const string LV_NO_USE = "TK_TREASURE_MAKE_UNUSEABLE";

// Returns the number of items in a container.
int CountItemsInInventory(object oContainer);

// Returns the nNth item in oContainer's inventory.
// (nNth starts at 1; values less than 1 are assumed to mean 1.)
// Returns OBJECT_INVALID on error.
object GetNthItem(object oContainer, int nSelection);


// -----------------------------------------------------------------------------


void main()
{
    object oAdventurer = GetLastOpener();
    object oChest = OBJECT_SELF;

    // Prevent duplicate treasure generation.
    if ( CTG_GetIsTreasureGenerated(oChest) )
        return;
    CTG_SetIsTreasureGenerated(oChest);

    // Locate the base container.
    object oBaseCont = CTG_GetNearestBaseContainer(TREASURE_TYPE_UNIQUE, oChest);
    if ( !GetIsObjectValid(oBaseCont ) )
    {
        // No base container; generate treasure using the original default method.
        GenerateTreasure(TREASURE_BOSS, oAdventurer, oChest);
        return;
    }

    // Since the Toolset does not allow non-useable placeables to have inventory:
    if ( GetLocalInt(oBaseCont, LV_NO_USE) )
        SetUseableFlag(oBaseCont, FALSE);

    // Make sure the base container resets itself after some time has passed.
    ExecuteScript("tk_o2_resetting", oBaseCont);

    // Pick an item to give.
    int nSelection = 1+Random(CountItemsInInventory(oBaseCont));
    object oItem = GetNthItem(oBaseCont, nSelection);
    if ( oItem == OBJECT_INVALID )
        // Out of items to give. The player found an empty.
        return;

    // Copy the item.
    if ( GetLocalInt(oItem, LV_UNIQUE) + GetLocalInt(oBaseCont, LV_UNIQUE) == 0 )
        CopyItem(oItem, oChest, TRUE);
    // ... but first make sure this item is unique party-wide.
    else if ( GetItemPossessedByParty(oAdventurer, GetTag(oItem)) == OBJECT_INVALID )
        // Copy the item, removing the unique flag (but keeping other local variables).
        DeleteLocalInt(CopyItem(oItem, oChest, TRUE), LV_UNIQUE);

    // This is unique treasure, so destroy the original.
    DestroyObject(oItem);
}

// -----------------------------------------------------------------------------

// Returns the number of items in a container.
int CountItemsInInventory(object oContainer)
{
    int nItems = 0;

    // Loop through inventory.
    object oItem = GetFirstItemInInventory(oContainer);
    while ( oItem != OBJECT_INVALID )
    {
        nItems++;
        oItem = GetNextItemInInventory(oContainer);
    }

    return nItems;
}


// Returns the nNth item in oContainer's inventory.
// (nNth starts at 1; values less than 1 are assumed to mean 1.)
// Returns OBJECT_INVALID on error.
object GetNthItem(object oContainer, int nSelection)
{
    // Loop through inventory.
    object oItem = GetFirstItemInInventory(oContainer);
    while ( --nSelection > 0  &&  oItem != OBJECT_INVALID )
        oItem = GetNextItemInInventory(oContainer);

    // Done.
    return oItem;
}

