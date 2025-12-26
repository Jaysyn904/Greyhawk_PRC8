//::///////////////////////////////////////////////
//:: ee_earth_ai
//:://////////////////////////////////////////////
/*
    Combat AI for the earth elementals of the Temple
    of Elemental Evil.

    This helps ensure that the elementals do not
    initiate combat with someone too far away.
*/
//:://////////////////////////////////////////////


#include "nw_i0_generic"
#include "x2_inc_switches"
#include "ee_earth_inc"


void main()
{
    object oSelf = OBJECT_SELF;
    int nState = GetLocalInt(oSelf, LV_STATE);

    // Get the virtual parameter to this script.
    object oEnemy = GetCreatureOverrideAIScriptTarget(oSelf);
    ClearCreatureOverrideAIScriptTarget(oSelf);


    // Do not interrupt the appeasement routine.
    if ( nState == STATE_APPEASED )
    {
        SetCreatureOverrideAIScriptFinished(oSelf);
        return;
    }

    // If the virtual parameter is attacking us, react normally.
    // (Not quite according to ToEE specs, but might be exploitable otherwise.)
    if ( oEnemy == GetLastHostileActor(oSelf) )
    {
        if ( nState == STATE_FROZEN  ||  nState == STATE_POST )
        {
            // We need to thaw before reacting.
            SetCreatureOverrideAIScriptFinished(oSelf);
            Thaw(oSelf);
            AssignCommand(oSelf, DetermineCombatRound(oEnemy));
        }
        return;
    }

    // If we are supposed to be frozen, do nothing.
    if ( nState == STATE_FROZEN  ||  nState == STATE_POST )
    {
        SetCreatureOverrideAIScriptFinished(oSelf);
        return;
    }

    // If the virtual parameter is valid and in range, use the default AI.
    if ( GetArea(oEnemy) == GetArea(oSelf)  &&
         ( nState == STATE_FRENZY  ||  MAX_RANGE >= GetDistanceToObject(oEnemy) ) )
        return;

    // Otherwise, just attack anything close by.
    AttackNearestInRange(nState == STATE_FRENZY ? -1.0 : MAX_RANGE);
    SetCreatureOverrideAIScriptFinished(oSelf);
}

