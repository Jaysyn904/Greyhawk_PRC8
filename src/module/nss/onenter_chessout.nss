// OnEnter event handler for the chessboard (chess outline) in GToI.


#include "gt_chess_include"


const float PSEUDO_DELAY = 0.8; // The number of seconds between pseudo heartbeats.
                                // Players must wait between this and twice this for a move to be recognized.
                                // Knights want this longer if they click twice per move.

// Pseudo-heartbeat to check for moves being completed.
// lPrevious should be set to the piece's current position when this is
// scheduled for later execution.
void CheckMoves(object oPiece, location lPrevious);


void main()
{
    object oPiece = GetEnteringObject();

    // Determine which piece the PC is required to move as.
    string sPiece = GetLocalString(oPiece, CHESS_PIECE);
    if ( sPiece == "" )
        // Not required to move as a piece. Nothing to do.
        return;

    if ( GetLocalInt(oPiece, CHESS_ROW) == 0 )
    {
        // First time on the board; initialze the piece's starting position.
        string sSquare = GetTag(GetNearestObject(OBJECT_TYPE_TRIGGER, oPiece)); // "Chess_Row#Col#"
        DelayCommand(PSEUDO_DELAY / 2.0, // To make sure the glow is noticeable.
            DoGoodMove(oPiece, StringToInt(GetSubString(sSquare, 9, 1)),
                       StringToInt(GetSubString(sSquare, 13, 1)), oPiece));
        DeleteLocalInt(oPiece, CHESS_RESET);
    }

    // Start a pseudo-heartbeat to track when a player finishes each move and
    // is ready to move on to the next.
    location lHere = GetLocation(oPiece);
    DelayCommand(PSEUDO_DELAY, CheckMoves(oPiece, lHere));
}


// -----------------------------------------------------------------------------


// Pseudo-heartbeat to check for moves being completed.
// lPrevious should be set to the piece's current position when this is
// scheduled for later execution.
void CheckMoves(object oPiece, location lPrevious)
{
    location lCurrent = GetLocation(oPiece);
    float fDelay = 0.0; // Used to measure how much time this script's activities will take.

    // Determine which piece the PC is required to move as.
    string sPiece = GetLocalString(oPiece, CHESS_PIECE);
    if ( sPiece == "" )
        // No longer required to move as a piece, or no longer a valid object.
        // Nothing more to do.
        return;

    // Make sure the piece is not moving.... and not dead/dying.
    if ( GetCurrentAction(oPiece) != ACTION_MOVETOPOINT  &&
         lCurrent == lPrevious  &&  !GetLocalInt(oPiece, CHESS_RESET) &&
         !GetIsDead(oPiece) )
    {
        // Check the move.
        object oSquareCenter = GetNearestObjectByTag("WP_Chess", oPiece);
        object oSquare = GetNearestObject(OBJECT_TYPE_TRIGGER, oSquareCenter);
        // Current position is encoded in the square's tag.
        string sSquare = GetTag(oSquare);   // "Chess_Row#Col#"
        int nCurRow = StringToInt(GetSubString(sSquare, 9, 1));
        int nCurCol = StringToInt(GetSubString(sSquare, 13, 1));
        // Old position is stored on the piece.
        int nOldRow = GetLocalInt(oPiece, CHESS_ROW);
        int nOldCol = GetLocalInt(oPiece, CHESS_COL);

        // Only bother checking if the piece actually moved.
        if ( nOldRow != nCurRow  ||  nOldCol != nCurCol )
        {
            // We really should be in a square, not along the borders.
            if ( !GetIsInSubArea(oPiece, oSquare) )
            {
                // Shove the piece into the square proper.
                AssignCommand(oPiece, ClearAllActions());
                AssignCommand(oPiece, JumpToObject(oSquareCenter));
                // Prevent another script firing based on this move.
                SetLocalInt(oPiece, CHESS_RESET, TRUE);
                DelayCommand(0.4, DeleteLocalInt(oPiece, CHESS_RESET));
                fDelay += 0.4;
            }

            // Determine if this is a legit end square.
            int bAllowedMove = FALSE;
            int nAbsRowChange = abs(nOldRow - nCurRow);
            int nAbsColChange = abs(nOldCol - nCurCol);

            // Validity of movement depends on the type of piece.
            if ( sPiece == "rook" )
                // Valid moves are those in which either the row or column does not change.
                bAllowedMove =  nAbsRowChange == 0  ||  nAbsColChange == 0;

            else if ( sPiece == "knight" )
                // Valid moves have a row or column change of two, while the other
                // changes by one.
                bAllowedMove =  ( nAbsRowChange == 2  &&  nAbsColChange == 1 )  ||
                                ( nAbsRowChange == 1  &&  nAbsColChange == 2 );

            else if ( sPiece == "bishop" )
                // Valid moves are those in which the row and column change by the
                // same amount, possibly in different directions.
                bAllowedMove =  nAbsRowChange == nAbsColChange;

            else if ( sPiece == "king" )
                // Valid moves are those in which neither row nor column change by
                // more than one.
                bAllowedMove =  nAbsRowChange <= 1  &&  nAbsColChange <= 1;

            else if ( sPiece == "queen" )
                // Not needed at the moment, but I'll throw in the flexibility.
                // Valid moves are those in which the row or column does not change, or
                // the row and column change by the same amount, possibly in different
                // directions.
                bAllowedMove =  nAbsRowChange == 0  ||  nAbsColChange == 0  ||
                                nAbsRowChange == nAbsColChange;

            // And the results are...
            if ( bAllowedMove )
            {
                DelayCommand(fDelay, DoGoodMove(oPiece, nCurRow, nCurCol, oSquareCenter));
                fDelay += 2.0;
            }
            else
            {
                DelayCommand(fDelay, DoBadMove(oPiece));
                fDelay += 6.0;
            }
        }//if (piece actually moved)
    }//if (not moving)

    // Iterate the pseudo-heartbeat.
    DelayCommand(PSEUDO_DELAY + fDelay, CheckMoves(oPiece, lCurrent));
}

