// SL_Bohdon starting conditional: Before brought back to Critwall; following someone else.
#include "x1_inc_plot"

int StartingConditional()
{
    object oFollow = GetLocalObject(OBJECT_SELF, "FOLLOWING");
    // Backup plan -- primarily used when Bohdon is told to stay put for a while.
    if ( oFollow == OBJECT_INVALID )
        oFollow = GetLocalObject(OBJECT_SELF, "WAS_FOLLOWING");

    return GetPlot("SL_BOHDON_MISSING") == 50  &&  GetIsObjectValid(oFollow)  &&
           oFollow != GetPCSpeaker();
    // NOTE: If oFollow is not valid, the player might have been disconnected.
    //       This conditional allows other party members to resume the rescue.
    //       Hopefully, there won't be opportunists wandering nearby who steal
    //       the quest. (It's a bit less likely an opportunist will wander by
    //       in the wilderness, compared to in the city.)
}

