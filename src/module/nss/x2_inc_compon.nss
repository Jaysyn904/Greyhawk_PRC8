//::///////////////////////////////////////////////
//:: x2_inc_compon
//:: Copyright (c) 2003 Bioware Corp.
//:://////////////////////////////////////////////
/*

    This include file has routines to handle the
    distribution of components requried for the
    XP2 crafting system.

*/
//:://////////////////////////////////////////////
//:: Created By:  Brent
//:: Created On:  July 30, 2003
//:://////////////////////////////////////////////
//:: Modified By:  The Krit
//:: Modified On:  May 26, 2009
//:: Added party-awareness, cleaned up some code,
//:: changed the test to a single base rank, and
//:: added skeleton knuckle drops.
//:://////////////////////////////////////////////


// const int MIN_SKILL_LEVEL = 5; // No longer used (checking base ranks instead).


// Drops craft items if killed or bashed.
// FILE: x2_inc_compon
void craft_drop_items(object oSlayer);

// Handles dropping crafting items if a placeable is bashed.
// FILE: x2_inc_compon
void craft_drop_placeable();

// Checks for a plausible interest in armor/weapon crafting by oSlayer or
// a member of oSlayer's party.
// Returns 0 if there is no interest.
// Returns 1 if there is an interest in bone wands.
// Returns 2 if there is an interest in armor or weapon crafting.
//
// FILE: x2_inc_compon (customized)
int IsInterestedInCrafting(object oSlayer);

// Checks for a plausible interest in trap crafting by oSlayer or a member
// of oSlayer's party.
// Returns FALSE if there is no interest.
// Returns TRUE  if there is an interest in trap crafting.
//
// FILE: x2_inc_compon (customized)
int IsInterestedInTrapping(object oSlayer);


// **********************  FUNCTIONS **********************

// Checks for a plausible interest in armor/weapon crafting by oSlayer or
// a member of oSlayer's party.
// Returns 0 if there is no interest.
// Returns 1 if there is an interest in bone wands.
// Returns 2 if there is an interest in armor or weapon crafting.
int IsInterestedInCrafting(object oSlayer)
{
    int nInterestLevel = 0;

    // Iterate through oSlayer's party.
    object oPartyMember = GetFirstFactionMember(oSlayer);
    while ( oPartyMember != OBJECT_INVALID )
    {
        // Check for investing ranks in one of the crafting skills.
        if ( GetSkillRank(SKILL_CRAFT_ARMOR,  oPartyMember, TRUE) > 0  ||
             GetSkillRank(SKILL_CRAFT_WEAPON, oPartyMember, TRUE) > 0 )
            // Yes, someone likes crafting.
            return 2;
        // Check for an interest in bone wands
        if ( GetHasFeat(FEAT_CRAFT_WAND, oPartyMember) )
            // Remember this, but keep checking for a crafter.
            nInterestLevel = 1;

        // Update the loop.
        oPartyMember = GetNextFactionMember(oSlayer);
    }

    // Done.
    return nInterestLevel;
}


// Checks for a plausible interest in trap crafting by oSlayer or a member
// of oSlayer's party.
// Returns FALSE if there is no interest.
// Returns TRUE  if there is an interest in trap crafting.
int IsInterestedInTrapping(object oSlayer)
{
    // Iterate through oSlayer's party.
    object oPartyMember = GetFirstFactionMember(oSlayer);
    while ( oPartyMember != OBJECT_INVALID )
    {
        // Check for investing ranks in one of the trapping skills.
        if ( GetSkillRank(SKILL_CRAFT_TRAP,  oPartyMember, TRUE) > 0  ||
             GetSkillRank(SKILL_SET_TRAP, oPartyMember, TRUE) > 0 )
            // Yes, someone likes traps.
            return TRUE;

        // Update the loop.
        oPartyMember = GetNextFactionMember(oSlayer);
    }

    // No interest found.
    return FALSE;
}


// Drops craft items if killed or bashed.
void craft_drop_items(object oSlayer)
{
    object oSelf = OBJECT_SELF;

    // Prevent clutter for players who have no interest in the crafting system.
    int nCraftInterest = IsInterestedInCrafting(oSlayer);
    int nTrapInterest  = IsInterestedInTrapping(oSlayer);
    if ( nCraftInterest  ||  nTrapInterest )
    {
        int nRow = GetAppearanceType(oSelf); // The 2DA rows are appearance types.
        string sResCol = "Generic_Drop"; // Should never be used.
        string sNumCol = "Generic_Num";  // Should never be used.

        // Determine the 2DA columns to use.
        switch ( GetObjectType(oSelf) )
        {
            case OBJECT_TYPE_CREATURE:  sResCol = "Creature_Drop";
                                        sNumCol = "Creature_Num";
                                        break;

            case OBJECT_TYPE_DOOR:      sResCol = "Door_Drop";
                                        sNumCol = "Door_Num";
                                        break;

            case OBJECT_TYPE_PLACEABLE: sResCol = "Placeable_Drop";
                                        sNumCol = "Placeable_Num";
                                        break;
        }

        // Get the ResRef from the 2DA.
        string sResRef = Get2DAString("des_crft_drop", sResCol, nRow);

        // Check that there is something interesting to create.
        if ( ( 1 < nCraftInterest   &&  sResRef != "" ) ||
             ( 1 == nCraftInterest  &&  sResRef == "x2_it_cmat_bone" ) )
        {
            int nItemCount = 0; // The number of items created.

            // Get the number of items to create from the 2DA.
            int nNum = StringToInt(Get2DAString("des_crft_drop", sNumCol, nRow));
            if ( nNum < 1 )
                nNum = 1; // Minimum number to create.

            // Determine where to create the item(s).
            if ( GetHasInventory(oSelf) )
                // Create the items in our inventory.
                while ( nItemCount++ < nNum )
                    CreateItemOnObject(sResRef, oSelf);
            else
            {
                // Create the items on the ground.
                location lHere = GetLocation(oSelf);
                while ( nItemCount++ < nNum )
                    CreateObject(OBJECT_TYPE_ITEM, sResRef, lHere);
            }
        }

        // See if we should spawn a skeleton knuckle.
        if ( nTrapInterest  &&  sResRef == "x2_it_cmat_bone"  &&
             GetObjectType(oSelf) == OBJECT_TYPE_CREATURE     &&
             GetItemPossessedBy(oSelf, "NW_IT_MSMLMISC13") == OBJECT_INVALID )
        {
            // Create a knuckle in our inventory.
            CreateItemOnObject("nw_it_msmlmisc13", oSelf);
        }
    }//if (has interest)
}


// Handles dropping crafting items if a placeable is bashed.
void craft_drop_placeable()
{
    object oKiller = GetLastKiller();

    if ( GetIsObjectValid(oKiller) )
        // I was bashed!
        craft_drop_items(oKiller);
}

