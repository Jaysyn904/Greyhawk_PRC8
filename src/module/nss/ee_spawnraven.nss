// ee_spawnraven.nss
// OnEnter script for AssassinAttempt trigger in "Hommlet - The Old Road to Nulb" area

#include "x0_i0_partywide"

// Given a varname, value, and PC, checks if the variable is set on
// any member of the PC's party. Returns the value of the first party
// member for whom the variable isn't 0, or 0 if it's 0 on all of them
// or isn't set on any of them.
int GetLocalIntOnAny(object oPC, string sVarname);


void main()
{
    object oTarget;
    object oSpawn;

    // Only fire once. Very quick check, so check it first.
    if ( GetLocalInt(OBJECT_SELF, "DO_ONCE") )
        return;

    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();

    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;

    // Abort if the PC is not exactly at stage 3 of journal quest "EE_Temple1" or "EE_Quest2".
    if ( ! ( (GetLocalInt(oPC, "NW_JOURNAL_ENTRYEE_Temple1") == 3 ) ||
             (GetLocalInt(oPC, "NW_JOURNAL_ENTRYEE_Quest2") == 3 ) ) )
        return;

    // Check if someone in the party has already triggered this
    if ( GetLocalIntOnAny(oPC, "Raven__" + GetTag(OBJECT_SELF)) != 0 )
        return;

    // Check if Raven is already there. (may not be needed)
    if ( GetIsObjectValid(GetObjectByTag("EE_Raven")) )
        return;

    // Set DO_ONCE on the trigger object and set timer to clear it after a reset period.
    SetLocalInt(OBJECT_SELF, "DO_ONCE" , TRUE);
    DelayCommand(HoursToSeconds(4),DeleteLocalInt(OBJECT_SELF, "DO_ONCE"));

    // Set a DO_ONCE on all of the party members. THIS DOES NOT PERSIST ACROSS RESETS.
    SetLocalIntOnAll(oPC, "Raven__" + GetTag(OBJECT_SELF), 1);

    // Spawn "ee_raven".
    oTarget = GetWaypointByTag("EE_AssnJump");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ee_raven", GetLocation(oTarget));
    AssignCommand(oSpawn, ActionStartConversation(oPC));
}

// Given a varname, value, and PC, checks if the variable is set on
// any member of the PC's party. Returns the value of the first party
// member for whom the variable isn't 0, or 0 if it's 0 on all of them
// or isn't set on any of them.
int GetLocalIntOnAny(object oPC, string sVarname)
{
    object oPartyMem = GetFirstFactionMember(oPC);
    int iVal = 0;
    while (GetIsObjectValid(oPartyMem)) {
        iVal = GetLocalInt(oPartyMem, sVarname);
        if ( iVal != 0 )
            return iVal;
        oPartyMem = GetNextFactionMember(oPC);
    }
    return iVal;
}



