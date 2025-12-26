// OnUsed event handler for the lever sending a player from the great chess
// game of the ghostly tower known as Inverness to the previous room.


#include "gt_chess_include"
#include "tk_utils"


void main()
{
    object oUser = GetLastUsedBy();
    object oTarget = GetWaypointByTag("WP_Levers");

    // Animate the lever.
    PlayAnimation(ANIMATION_PLACEABLE_ACTIVATE);
    DelayCommand(1.0, PlayAnimation(ANIMATION_PLACEABLE_DEACTIVATE));

    // If the user is still a piece, do nothing.
    if ( GetLocalString(oUser, CHESS_PIECE) != "" )
        return;

    // Teleport the user (and associates) to the previous room.
    AssignCommand(oUser, ClearAllActions());
    DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                            EffectVisualEffect(VFX_IMP_UNSUMMON), oUser));
    DelayCommand(2.5, AssignCommand(oUser, ClearAndJump(oTarget, TRUE)));
}

