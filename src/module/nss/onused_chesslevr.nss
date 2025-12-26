// OnUsed event handler for the levers sending a player to the great chess
// game of the ghostly tower known as Inverness.


#include "gt_chess_include"
#include "tk_utils"


void main()
{
    object oTarget = GetWaypointByTag(GetLocalString(OBJECT_SELF, "DESTINATION"));
    object oUser = GetLastUsedBy();
    int bGameBeat = GetLocalInt(oUser, CHESS_DONE);

    // Animate the lever.
    PlayAnimation(ANIMATION_PLACEABLE_ACTIVATE);
    DelayCommand(1.0, PlayAnimation(ANIMATION_PLACEABLE_DEACTIVATE));

    // Teleport the user to the appropriate starting square.
    AssignCommand(oUser, ClearAllActions());
    DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                            EffectVisualEffect(VFX_IMP_UNSUMMON), oUser));
    DelayCommand(2.5, AssignCommand(oUser, ClearAndJump(oTarget, bGameBeat)));

    // See if this PC has not yet played chess.
    if ( !bGameBeat  &&  GetLocalString(oUser, CHESS_PIECE) == "" )
    {
        // Turn the user into a chess piece.
        SetLocalString(oUser, CHESS_PIECE, GetLocalString(OBJECT_SELF, CHESS_PIECE));
        // Make sure the initialization fires correctly.
        SetLocalInt(oUser, CHESS_ROW, 0);
        SetLocalInt(oUser, CHESS_RESET, TRUE);
    }
}

