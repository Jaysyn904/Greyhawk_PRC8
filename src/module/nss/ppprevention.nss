// Thaladar9's Pickpocket Prevention!
// Revised into an #include (plus some user-friendliness) for less overhead as the module loads. -- TK

//  HOW TO USE:
// In the OnItemAcquired event handler (Module Properties), towards the top:
// #include "ppprevention"
// (assuming the name of this script is ppprevention), then inside the main()
// function, before the tag-based portion (if there is one):
// DoPickPocketPrevention();


// SETTINGS:
// Change the value from FALSE to TRUE to turn on these checks.
const int T9_PPP_TAGS      = FALSE; // Prevent pocket picking based on the tag of an item.
const int T9_PPP_LEVELS    = FALSE; // Prevent pocket picking based on the level of the possessor.
const int T9_PPP_WEIGHTS   = TRUE;  // Prevent pocket picking based on the weight of the item.
const int T9_PPP_VARIABLES = FALSE; // Prevent pocket picking based on a local variable on the item.
const int T9_PPP_AREAS     = TRUE;  // Prevent pocket picking based on the area the possessor is in
                                    // (when the item is acquired; switching areas has no effect on this).
// After setting the above flags, you may want/need to configure the corresponding
// sections in the following function.

// Determines if oItem, assumed possessed by oOwner, is blocked from pickpockets.
int GetCannotPP(object oItem, object oOwner);
int GetCannotPP(object oItem, object oOwner)
{
    if ( T9_PPP_TAGS )
    {
        // TAG-BASED PREVENTION
        string sTag = GetTag(oItem);

        // Substitute the desired item tags for Tag1, Tag2, etc.
        // You can also change the number of tags checked; just keep the "||"
        // between each test (and not next to a parenthesis).
        if ( sTag == "Tag1"  ||  sTag == "Tag2"  ||  sTag == "Tag3" )
            return TRUE;
    }

    if ( T9_PPP_LEVELS )
    {
        // LEVEL-BASED PREVENTION
        int nLevel = GetHitDice(oOwner);
        // If you use non-sitandard levels (e.g. legendary levels), change the
        // above to detect oOwner's level.

        // uncomment (delete the "//") whichever of the following tests you want
        // to use, and change "x" to the level you want to test against.

        // Level equal to x:
        //if ( nLevel == x )
        //    return TRUE;

        // Level more than x:
        //if ( nLevel > x )
        //    return TRUE;

        // Level less than x:
        //if ( nLevel < x )
        //    return TRUE;
    }

    if ( T9_PPP_WEIGHTS )
    {
        // WEIGHT-BASED PREVENTION
        int nWeight = GetWeight(oItem);

        // uncomment (delete the "//") whichever of the following tests you want
        // to use, and change "x" to the weight you want to test against.
        // Remember that NWScript deals in TENTHS of pounds, so to test for
        // 2 pounds, replace "x" with "20".

        // Weight equal to x:
        //if ( nWeight == x )
        //    return TRUE;

        // Weight more than 3 pounds:
        if ( nWeight > 30 )
            return TRUE;

        // Weight less than x:
        //if ( nWeight < x )
        //    return TRUE;
    }

    if ( T9_PPP_VARIABLES )
    {
        // VARIABLE-BASED PREVENTION
        if ( GetLocalInt(oItem, "thaladar9_PP") )
            return TRUE;
        // To make an item unable to be pickpocketted via variable,
        // set a variable on it either in the Toolset or using the
        // following line (without the "//"):
        //     SetLocalInt(oItem, "thaladar9_PP", TRUE);
        // To make it pickpocketable again, use:
        //     DeleteLocalInt(oItem, "thaladar9_PP");
    }

    if ( T9_PPP_AREAS )
    {
        // AREA-BASED PREVENTION
        string sAreaTag = GetTag(GetArea(oOwner));

        // Fill in the tags of the areas where pickpocketing should not take place.
        // You can also change the number of tags checked; just keep the "||"
        // between each test (and not next to a parenthesis).
        if ( sAreaTag == "GHOldCity"                       ||
             sAreaTag == "GreyhawkRiverQuarterClerksburg"  ||
             sAreaTag == "GreyhawkOldCityNorth"            ||
             sAreaTag == "GreyhawkGardenandHighQuarters"   ||
             sAreaTag == "Borderkeep" )
            return TRUE;
    }

    // All tests passed, so do not block pickpokecting.
    return FALSE;
}


// MAIN ENTRY POINT:

// When called from the OnItemAcquired event handler, this will enforce the given
// rules against pickpocketing certain items.
void DoPickPocketPrevention();
void DoPickPocketPrevention()
{
    object oItem = GetModuleItemAcquired();

    if ( GetCannotPP(oItem, GetModuleItemAcquiredBy()) )
        // disable pickpocket
        SetPickpocketableFlag(oItem, FALSE);
}

