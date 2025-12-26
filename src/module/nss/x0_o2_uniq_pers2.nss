//::///////////////////////////////////////////////////
//:: X0_O2_UNIQ_PERS2.NSS
//:: OnDisturbed script for a treasure container that
//:: uses x0_o2_uniq_pers as the OnOpened/OnDeath handler.
//::///////////////////////////////////////////////////
//:: Basically, this persistently records that someone acquired unique treasure.
//:: (This often fails for stackable treasure items, so avoid those as unique treasure.)
//::///////////////////////////////////////////////////
//:: I have avoided including x0_i0_treasure because that #include neglects
//:: the "const" keyword for its string constants, meaning including it adds
//:: overhead. The constants I needed from that have been defined below.
//:: (Although I did shorten sTreasureGeneratedVarname to get LV_DONE_FLAG.)
//:: Constants need to be kept in sync with those in x0_o2_uniq_pers.
//:: -- The Krit
//::///////////////////////////////////////////////////


// Local variable name prefix indicating that treasure has been generated.
const string LV_DONE_FLAG = "X0_TREASURE_GENERATED_";
// Tags of the chests containing the treasure options.
const string sContUniqTag = "X0_TREASURE_UNIQ";
const string sModContUniq = "X0_MOD_TREASURE_UNIQ";

// Tag of the item that will be used to persistently store data.
const string DATABASE_ITEM_TAG = "dmstartingtoken";


// Checks members of oPC's party for having been given all items from oBaseCont.
// If so, that member's flags are condensed into one to reduce overhead.
void CondensePartyFlags(object oPC, object oBaseCont);
// Persistently sets the local integer sVarName to TRUE on all PCs in oPC's party.
void SetPersistentPartyFlag(object oPC, string sVarName);


// -----------------------------------------------------------------------------


void main()
{
    object oContainer = OBJECT_SELF;
    object oAdventurer = GetLastDisturbed();
    object oDisturbItem = GetInventoryDisturbItem();


    // We are only interested in item removal, and only if the removed item
    // matches the local object that was set when treasure was spawned.
    if ( GetInventoryDisturbType() != INVENTORY_DISTURB_TYPE_REMOVED  ||
         oDisturbItem != GetLocalObject(oContainer, LV_DONE_FLAG) )
        return;

    // Locate the base container
    object oBaseCont = GetNearestObjectByTag(sContUniqTag);
    if ( oBaseCont == OBJECT_INVALID )
        oBaseCont = GetObjectByTag(sModContUniq);
    if ( oBaseCont == OBJECT_INVALID )
    {
        // No base container available; nothing to do.
        return;
    }

    // Persistently record this PC as having been given this item.
    string sFlagName = LV_DONE_FLAG + GetTag(GetArea(oBaseCont)) + "__" +
                       GetTag(oDisturbItem);
    SetPersistentPartyFlag(oAdventurer, sFlagName);

    // Condense flags if possible (to reduce overhead).
    CondensePartyFlags(oAdventurer, oBaseCont);

    // Remove tracking of this item.
    DeleteLocalObject(oContainer, LV_DONE_FLAG);
}


// Checks members of oPC's party for having been given all items from oBaseCont.
// If so, that member's flags are condensed into one to reduce overhead.
void CondensePartyFlags(object oPC, object oBaseCont)
{
    string sFlagBaseName = LV_DONE_FLAG + GetTag(GetArea(oBaseCont));
    // Variables that will be set inside a loop:
    object oVarHolder, oItem;
    int bAllSet;

    // Loop through all PCs in the party.
    object oOtherPC = GetFirstFactionMember(oPC);
    while ( oOtherPC != OBJECT_INVALID )
    {
        // Initialize variables for this iteration.
        oVarHolder = GetItemPossessedBy(oOtherPC, DATABASE_ITEM_TAG);
        bAllSet = TRUE;

        // Check for a flag being set for each item in oBaseCont.
        oItem = GetFirstItemInInventory(oBaseCont);
        while ( bAllSet  &&  oItem != OBJECT_INVALID )
        {
            bAllSet = GetLocalInt(oVarHolder, sFlagBaseName + "__" + GetTag(oItem));
            oItem = GetNextItemInInventory(oBaseCont);
        }

        if ( bAllSet )
        {
            // We can condense oOtherPC's flags.
            SetLocalInt(oVarHolder, sFlagBaseName, TRUE);
            // Now remove the flags that the above replaces.
            oItem = GetFirstItemInInventory(oBaseCont);
            while ( bAllSet  &&  oItem != OBJECT_INVALID )
            {
                DeleteLocalInt(oVarHolder, sFlagBaseName + "__" + GetTag(oItem));
                oItem = GetNextItemInInventory(oBaseCont);
            }
        }

        // Update the loop.
        oOtherPC = GetNextFactionMember(oPC);
    }
}


// Persistently sets the local integer sVarName to TRUE on all PCs in oPC's party.
void SetPersistentPartyFlag(object oPC, string sVarName)
{
    object oVarHolder; // Set inside a loop.

    // Loop through all PCs in the party.
    object oOtherPC = GetFirstFactionMember(oPC);
    while ( oOtherPC != OBJECT_INVALID )
    {
        // Set the local on an undroppable item in oOtherPC's inventory.
        oVarHolder = GetItemPossessedBy(oOtherPC, DATABASE_ITEM_TAG);
        SetLocalInt(oVarHolder, sVarName, TRUE);
        // Update the loop.
        oOtherPC = GetNextFactionMember(oPC);
    }
}

