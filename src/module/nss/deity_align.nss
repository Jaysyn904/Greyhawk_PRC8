// "Text appears when" the PC speaker can follow the NPC's deity.
// (Despite the script's name, this includes race as well as alignment.)
// This will exclude clerics of other deities, provided that other deity
// is of the pantheon.

#include "deity_include"
#include "prc_inc_racial"

int StartingConditional()
{
    object oPriest = OBJECT_SELF;
    object oPC = GetPCSpeaker();
    int nDeity = GetDeityIndex(oPriest);

    // Set some conversation tokens.
    SetCustomToken(270, GetDeity(oPriest));
    SetCustomToken(271, GetDeityTitle(nDeity));

    // Check for cleric-ness.
	if (( GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 0 ) || ( GetLevelByClass(CLASS_TYPE_FAVOURED_SOUL, oPC) > 0 ))
    {
        int nPCDeity = GetDeityIndex(oPC);
        if ( nPCDeity >= 0  &&  nPCDeity != nDeity )
            // Already a cleric and current deity is valid. No changing allowed.
            return FALSE;
    }

    // Is the PC legal to join the religion of the NPC?
    return CheckClericAlignment(oPC, nDeity)  &&
           CheckClericRace(oPC, nDeity);
}
