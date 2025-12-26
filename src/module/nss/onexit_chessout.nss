// OnExit event handler for the chessboard (chess outline) in GToI.


#include "gt_chess_include"


void main()
{
    object oPiece = GetExitingObject();

    // Determine which piece the PC is required to move as.
    string sPiece = GetLocalString(oPiece, CHESS_PIECE);
    if ( sPiece == "" )
        // Not required to move as a piece. Nothing to do.
        return;

    // Leaving the chessboard is never a valid move.
    DoBadMove(oPiece);
}

