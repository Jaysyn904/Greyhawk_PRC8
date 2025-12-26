// Include file for functions related to the Chessboard of Inverness.
// These are collected into a single file so they are more easily kept uniform.

// Each player in this event has the following local variables tracking progress:
//  * GT_Chess_Piece -- a string with the name of the piece (e.g. "knight")
//  * GT_Chess_Origin -- a location in the square where the current move started
//  * GT_Chess_Row -- an integer with the row number where the current move started
//  * GT_Chess_Col -- an integer with the column (file) number where the current move started
//  * GT_Chess_Resetting -- a boolean flag set when a chess script is forcibly moving the PC.
//  * GT_Chess_Done -- a boolean flag set when this PC beats the game (preventing
//                     another game should the PC backtrack).


// -----------------------------------------------------------------------------


// Local variable names:
const string CHESS_PIECE  = "GT_Chess_Piece";
const string CHESS_ORIGIN = "GT_Chess_Origin";
const string CHESS_ROW    = "GT_Chess_Row";
const string CHESS_COL    = "GT_Chess_Col";
const string CHESS_RESET  = "GT_Chess_Resetting";
const string CHESS_DONE   = "GT_Chess_Done";


// -----------------------------------------------------------------------------


// Handles what happens if a PC makes a bad move.
void DoBadMove(object oPiece);
void DoBadMove(object oPiece)
{
    object oBeamSource = GetObjectByTag("InvisBeam");
    effect eGlow = EffectVisualEffect(VFX_DUR_GLOW_RED);
    effect eBeam = EffectBeam(VFX_BEAM_LIGHTNING, oBeamSource, BODY_NODE_CHEST);
    effect eHitVFX = EffectVisualEffect(VFX_COM_HIT_ELECTRICAL);

    // Bad move!
    AssignCommand(oPiece, ClearAllActions());
    SetCutsceneMode(oPiece, TRUE);
    SetPlotFlag(oPiece, FALSE); // Overriding what cutscene mode usually does.
    DelayCommand(4.0, SetCutsceneMode(oPiece, FALSE));
    // Feedback.
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eGlow, oPiece, 4.5);
    AssignCommand(oPiece, PlaySound("as_wt_thundercl2"));

    // Fire the punishment beam at the piece.
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eBeam, oPiece, 3.5));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eHitVFX, oPiece));
    // The beam hurts (attributed to something named "Statue").
    DelayCommand(0.7, AssignCommand(oBeamSource,
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(5), oPiece)));
    // Let the pseudo-heartbeat know that the piece is already being punished.
    SetLocalInt(oPiece, CHESS_RESET, TRUE);
    DelayCommand(4.0, DeleteLocalInt(oPiece, CHESS_RESET));

    // Option 1:
    // Return piece to the old square (in the middle of the beam attack).
    //DelayCommand(1.5, AssignCommand(oPiece,
    //    JumpToLocation(GetLocalLocation(oPiece, CHESS_ORIGIN))));

    // Option 2:
    // Make the current square valid.
    object oSquareCenter = GetNearestObjectByTag("WP_Chess", oPiece);
    object oSquare = GetNearestObject(OBJECT_TYPE_TRIGGER, oSquareCenter);
    // Current position is encoded in the square's tag.
    string sSquare = GetTag(oSquare);   // "Chess_Row#Col#"
    SetLocalInt(oPiece, CHESS_ROW, StringToInt(GetSubString(sSquare, 9, 1)));
    SetLocalInt(oPiece, CHESS_COL, StringToInt(GetSubString(sSquare, 13, 1)));
    SetLocalLocation(oPiece, CHESS_ORIGIN, GetLocation(oSquareCenter));
    // Make sure we are in the square. (The piece might have tried to leave the board.)
    if ( !GetIsInSubArea(oPiece, oSquare) )
        DelayCommand(1.5, AssignCommand(oPiece, JumpToObject(oSquareCenter)));

    // Make sure one of the above two options is commented out!

    // Visually signal that a new move is starting.
    DelayCommand(5.0, ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
        EffectVisualEffect(VFX_DUR_GLOW_WHITE), oPiece, 2.0));
}




// Handles what happens if a PC makes a good move.
void DoGoodMove(object oPiece, int nCurRow, int nCurCol, object oSquareCenter);
void DoGoodMove(object oPiece, int nCurRow, int nCurCol, object oSquareCenter)
{
    effect eGlowGood = EffectVisualEffect(VFX_DUR_GLOW_WHITE);

    // Feedback.
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eGlowGood, oPiece, 2.0);
    AssignCommand(oPiece, PlaySound("as_sw_x2gong1"));

    // Update the local variables.
    SetLocalInt(oPiece, CHESS_ROW, nCurRow);
    SetLocalInt(oPiece, CHESS_COL, nCurCol);
    SetLocalLocation(oPiece, CHESS_ORIGIN, GetLocation(oSquareCenter));
}

