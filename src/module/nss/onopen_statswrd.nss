// OnOpen event handler for the statue in the Chess Room of Inverness.


#include "gt_chess_include"


void main()
{
    ExecuteScript("tk_o2_resetting",OBJECT_SELF);
    object oOpener = GetLastOpenedBy();

    // Determine if the PC is not required to move as a piece.
    if ( GetLocalString(oOpener, CHESS_PIECE) == "" )
        // Not required to move as a piece. Nothing special to do.
        return;

    // Sounds and visuals.
    PlaySound("as_cv_belltower1");
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
        EffectVisualEffect(VFX_FNF_HOWL_ODD), GetLocation(OBJECT_SELF));

    // The PC is no longer a piece.
    SetLocalInt(oOpener, CHESS_DONE, TRUE);
    DeleteLocalString(oOpener, CHESS_PIECE);
    // For neatness, clean up the other tracking variables also.
    DeleteLocalLocation(oOpener, CHESS_ORIGIN);
    DeleteLocalInt(oOpener, CHESS_ROW);
    DeleteLocalInt(oOpener, CHESS_COL);
}

