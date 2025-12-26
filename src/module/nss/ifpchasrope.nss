// Gets the PC's rope with which to tie themselves off.
// Must be the standard C.R.A.P. rope.

int StartingConditional()
{
    object oPC = GetPCSpeaker();
    object oRope = GetItemPossessedBy(oPC, "crpi_rope");

    // Option: allow grappling ropes?
    if ( oRope == OBJECT_INVALID )
        oRope = GetItemPossessedBy(oPC, "crpi_graprope");

    // Option: allow Rope of Climbing? (It gets destroyed, so maybe mot.)
    if ( oRope == OBJECT_INVALID )
        oRope = GetItemPossessedBy(oPC, "GT_ClimbingRope");

    // Record this for future reference.
    SetLocalObject(OBJECT_SELF, "SafetyRope_" + ObjectToString(oPC), oRope);

    // Return whether or not a rope was found.
    return oRope != OBJECT_INVALID;
}

