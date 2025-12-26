//::///////////////////////////////////////////////
//:: On Percieve ToEE earth elemental
//:: ee_earth_percept
//:://////////////////////////////////////////////
/*
    Intercepts some perception events for ToEE earth
    elementals because NWN does not allow their
    perception range to be as small as TOEE specs
    require.
*/
//:://////////////////////////////////////////////


#include "ee_earth_inc"


void main()
{
    // If running at the lowest AI then exit for performance reasons.
    if ( GetAILevel() == AI_LEVEL_VERY_LOW )
        return;


    object oSelf = OBJECT_SELF;
    object oLastPerceived = GetLastPerceived();

    // Check: we like people wearing the Robe of Romaj.
    // Only do this for "seen" events to avoid doing this too often, especially
    // if this creature wears the robe but acts hostile.
    // CHANGE: Need the "heard" event also because we might attack an unseen.
    if ( ( GetLastPerceptionSeen()  ||  GetLastPerceptionHeard() )  &&
         GetIsEarthFriend(oLastPerceived) )
        // It looks friendly enough.
        SetIsTemporaryFriend(oLastPerceived, oSelf);

    // Only intercept events if not in combat.
    if ( !GetIsInCombat(oSelf) )
    {
        // Only intercept events if the event takes place out of range.
        if ( MAX_RANGE < GetDistanceToObject(oLastPerceived)  &&
             GetLocalInt(oSelf, LV_STATE) != STATE_FRENZY )
        {
            // This event should probably be ignored, regardless of the type (seen, heard, etc.).
            return;
        }
    }

    // At this point, the event is not ignored; pass it on to the AI.
    ExecuteScript("nw_c2_default2", oSelf);
}

