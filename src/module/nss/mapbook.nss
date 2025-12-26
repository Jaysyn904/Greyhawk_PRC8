// Killer Map Books v1.0 Tag-Based item script for Map Books
//:://////////////////////////////////////////////////////////
#include "_kmb_inc"
#include "_kmb_wog_inc"
#include "x2_inc_switches"
  
// This is the main function for the tag-based script.
void main()
{ switch( GetUserDefinedItemEventNumber())
  { case X2_ITEM_EVENT_ACTIVATE:
      { // The book's CastSpell Activate (Touch) power was just activated.
        object   oItemUser = GetItemActivator();
        object   oMapBook  = GetItemActivated();
        object   oTarget   = GetItemActivatedTarget();
        location lTarget   = (GetIsObjectValid( oTarget) ? GetLocation( oTarget) : GetItemActivatedTargetLocation());
        if( !GetIsObjectValid( oItemUser) || !GetIsObjectValid( oMapBook))
        { SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_CONTINUE);
          return;
        }

        object oPossessor = oTarget;
        while( GetIsObjectValid( oPossessor) && (GetObjectType( oPossessor) == OBJECT_TYPE_ITEM)) oPossessor = GetItemPossessor( oPossessor);

        if( GetIsInCombat( oItemUser) || IsInConversation( oItemUser) ||
            (GetIsObjectValid( oPossessor) && (GetObjectType( oPossessor) == OBJECT_TYPE_CREATURE) && (GetIsInCombat( oPossessor) || IsInConversation( oPossessor)))) return;

        if( !GetIsObjectValid( oTarget)) SendMessageToPC( oItemUser, "Invalid target for the " +GetName( oMapBook) +".");
        else if( oTarget == oItemUser)
        { // PC targetted himself
          if( GetMapBookDepictsRegion( oMapBook, GetMapRegion( GetArea( oItemUser)))) ExploreAreaForPlayer( GetArea( oItemUser), oItemUser);

          object oInv = GetFirstItemInInventory( oItemUser);
          while( GetIsObjectValid( oInv))
          { if( (GetTag( oInv) == MAP_BOOK_TAG) && (oInv != oMapBook))
            { int iRegion = 33;
              while( --iRegion > 0)
                if( GetMapBookDepictsRegion( oMapBook, iRegion) && !GetMapBookDepictsRegion( oInv, iRegion))
                  AddRegionToMapBook( iRegion, oInv);
              UpdateMapbookDesc(oInv);
            }

            oInv = GetNextItemInInventory( oItemUser);
          }

          // Make him look like he's reading.
          AssignCommand( oItemUser, ClearAllActions( TRUE));
          AssignCommand( oItemUser, ActionPlayAnimation( ANIMATION_FIREFORGET_READ));
        }
        else if( GetIsPC( oTarget))
        { // PC targetted another PC
          if( GetMapBookDepictsRegion( oMapBook, GetMapRegion( GetArea( oTarget)))) ExploreAreaForPlayer( GetArea( oTarget), oTarget);

          object oInv = GetFirstItemInInventory( oTarget);
          while( GetIsObjectValid( oInv))
          { if( GetTag( oInv) == MAP_BOOK_TAG)
            { int iRegion = 33;
              while( --iRegion > 0)
                if( GetMapBookDepictsRegion( oMapBook, iRegion) && !GetMapBookDepictsRegion( oInv, iRegion))
                  AddRegionToMapBook( iRegion, oInv);
              UpdateMapbookDesc(oInv);
            }

            oInv = GetNextItemInInventory( oTarget);
          }

          // Make him look like he's reading then let him know he just read a map book.
          AssignCommand( oTarget, ClearAllActions( TRUE));
          AssignCommand( oTarget, ActionPlayAnimation( ANIMATION_FIREFORGET_READ));
          SendMessageToPC( oTarget, GetName( oItemUser) +" just shared " +((GetGender( oItemUser) == GENDER_FEMALE) ? "her " : "his ") +GetName( oMapBook) +" with you.");
          SendMessageToPC( oItemUser, GetName( oTarget) +" has read your " +GetName( oMapBook) +".");
        }
        else if( (GetObjectType( oTarget) == OBJECT_TYPE_ITEM) && (GetTag( oTarget) == MAP_PAGE_TAG))
        { // PC targetted a map page
          int bMapAdded = FALSE;
          if( !GetMapBookDepictsRegion( oMapBook, GetMapRegion( oTarget)))
          { AddRegionToMapBook( GetMapRegion( oTarget), oMapBook);
            UpdateMapbookDesc(oMapBook);
            if( GetMapBookDepictsRegion( oMapBook, GetMapRegion( oTarget)))
            { bMapAdded = TRUE;   DestroyObject( oTarget); }
          }

          // Make him look like he's reading, then tell him his map was added to the book.
          AssignCommand( oItemUser, ClearAllActions( TRUE));
          AssignCommand( oItemUser, ActionPlayAnimation( ANIMATION_FIREFORGET_READ));
          if( bMapAdded) SendMessageToPC( oItemUser, "The " +GetName( oTarget) +" was inserted into your " +GetName( oMapBook) +".");
          else           SendMessageToPC( oItemUser, "The " +GetName( oTarget) +" is already in your " +GetName( oMapBook) +".");
        }
        else if( (GetObjectType( oTarget) == OBJECT_TYPE_ITEM) && (GetTag( oTarget) == MAP_BOOK_TAG))
        { // PC targetted a map book
          MergeMapBooks( oTarget, oMapBook, TRUE);
          UpdateMapbookDesc(oMapBook);
          UpdateMapbookDesc(oTarget);

          // Make him look like he's reading, then tell him his map was added to the book.
          AssignCommand( oItemUser, ClearAllActions( TRUE));
          AssignCommand( oItemUser, ActionPlayAnimation( ANIMATION_FIREFORGET_READ));
          SendMessageToPC( oItemUser, "The map books have been merged.");
        }
        else SendMessageToPC( oItemUser, "Invalid target for the " +GetName( oMapBook) +".");
      }
      SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_END);
      return;
  }
  SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_CONTINUE);
}

