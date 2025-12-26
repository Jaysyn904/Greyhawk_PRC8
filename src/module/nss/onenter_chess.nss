// OnEnter event handler for the squares of the chessboard in GToI.


#include "gt_chess_include"


void main()
{
    object oPiece = GetEnteringObject();

    // Determine which piece the PC is required to move as.
    string sPiece = GetLocalString(oPiece, CHESS_PIECE);
    if ( sPiece == "" )
        // Not required to move as a piece. Nothing to do.
        return;

    // Abort if another chess script is forcing this move.
    if ( GetLocalInt(oPiece, CHESS_RESET) )
        return;

    // Current position is encoded in our tag.
    string sSquare = GetTag(OBJECT_SELF); // "Chess_Row#Col#"
    int nCurRow = StringToInt(GetSubString(sSquare, 9, 1));
    int nCurCol = StringToInt(GetSubString(sSquare, 13, 1));
    // Old position is stored on the piece.
    int nOldRow = GetLocalInt(oPiece, CHESS_ROW);
    int nOldCol = GetLocalInt(oPiece, CHESS_COL);

    // Determine if this is a legit transition square.
    int bAllowedMove = FALSE;
    int nAbsRowChange = abs(nOldRow - nCurRow);
    int nAbsColChange = abs(nOldCol - nCurCol);

    // Validity of movement depends on the type of piece.
    if ( sPiece == "rook" )
        // Valid moves are those in which either the row or column does not change.
        bAllowedMove =  nAbsRowChange == 0  ||  nAbsColChange == 0;

    else if ( sPiece == "knight" )
        // Valid moves can utilize any square where the row and column change
        // by at most two, but not those where both row and column change by
        // exactly two.
        bAllowedMove =  nAbsRowChange <= 2  &&  nAbsColChange <= 2  &&
                      !(nAbsRowChange == 2  &&  nAbsColChange == 2);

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


    if ( !bAllowedMove )
        DelayCommand(0.2, DoBadMove(oPiece));
}

