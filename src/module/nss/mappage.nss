// Killer Map Books v1.0 Tag-Based item script for Map Pages
//:://////////////////////////////////////////////////////////
#include "_kmb_inc"
#include "_kmb_wog_inc"
#include "x2_inc_switches"
  
// This is the main function for the tag-based script.
void main()
{ switch( GetUserDefinedItemEventNumber())
  { case X2_ITEM_EVENT_ACTIVATE:
      { // The map page's CastSpell Activate (Touch) power was just activated.
        object   oItemUser = GetItemActivator();
        object   oMapPage  = GetItemActivated();
        object   oTarget   = GetItemActivatedTarget();
        location lTarget   = (GetIsObjectValid( oTarget) ? GetLocation( oTarget) : GetItemActivatedTargetLocation());
        if( !GetIsObjectValid( oItemUser) || !GetIsObjectValid( oMapPage))
        { SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_CONTINUE);
          return;
        }

        object oPossessor = oTarget;
        while( GetIsObjectValid( oPossessor) && (GetObjectType( oPossessor) == OBJECT_TYPE_ITEM)) oPossessor = GetItemPossessor( oPossessor);

        if( GetIsInCombat( oItemUser) || IsInConversation( oItemUser) ||
            (GetIsObjectValid( oPossessor) && (GetObjectType( oPossessor) == OBJECT_TYPE_CREATURE) && (GetIsInCombat( oPossessor) || IsInConversation( oPossessor)))) return;

        if( !GetIsObjectValid( oTarget)) SendMessageToPC( oItemUser, "Invalid target for the " +GetName( oMapPage) +".");
        else if( oTarget == oItemUser)
        { // PC targetted himself
          if( GetMapRegion( oMapPage) == GetMapRegion( GetArea( oItemUser))) ExploreAreaForPlayer( GetArea( oItemUser), oItemUser);

          object oInv = GetFirstItemInInventory( oItemUser);
          while( GetIsObjectValid( oInv))
          { if( (GetTag( oInv) == MAP_BOOK_TAG) && !GetMapBookDepictsRegion( oInv, GetMapRegion( oMapPage)))
              {
              AddRegionToMapBook( GetMapRegion( oMapPage), oInv);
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
          if( GetMapRegion( oMapPage) == GetMapRegion( GetArea( oTarget))) ExploreAreaForPlayer( GetArea( oTarget), oTarget);

          object oInv = GetFirstItemInInventory( oTarget);
          while( GetIsObjectValid( oInv))
          { if( (GetTag( oInv) == MAP_BOOK_TAG) && !GetMapBookDepictsRegion( oInv, GetMapRegion( oMapPage)))
              {
              AddRegionToMapBook( GetMapRegion( oMapPage), oInv);
              UpdateMapbookDesc(oInv);
              }
            oInv = GetNextItemInInventory( oTarget);
          }

          // Make him look like he's reading then let him know he just read a map page.
          AssignCommand( oTarget, ClearAllActions( TRUE));
          AssignCommand( oTarget, ActionPlayAnimation( ANIMATION_FIREFORGET_READ));
          SendMessageToPC( oTarget, GetName( oItemUser) +" just shared " +((GetGender( oItemUser) == GENDER_FEMALE) ? "her " : "his ") +GetName( oMapPage) +" with you.");
          SendMessageToPC( oItemUser, GetName( oTarget) +" has read your " +GetName( oMapPage) +".");
        }
        else if( (GetObjectType( oTarget) == OBJECT_TYPE_ITEM) && (GetTag( oTarget) == MAP_PAGE_TAG))
        { // PC targetted a map page
          SendMessageToPC( oTarget, "Map pages cannot be merged.");
        }
        else if( (GetObjectType( oTarget) == OBJECT_TYPE_ITEM) && (GetTag( oTarget) == MAP_BOOK_TAG))
        { // PC targetted a map book
          int bMapAdded = FALSE;
          if( !GetMapBookDepictsRegion( oTarget, GetMapRegion( oMapPage)))
          { AddRegionToMapBook( GetMapRegion( oMapPage), oTarget);
            UpdateMapbookDesc(oTarget);
            if( GetMapBookDepictsRegion( oTarget, GetMapRegion( oMapPage)))
            { bMapAdded = TRUE;   DestroyObject( oMapPage); }
          }

          // Make him look like he's reading then let him know he just added a map page to his book
          AssignCommand( oItemUser, ClearAllActions( TRUE));
          AssignCommand( oItemUser, ActionPlayAnimation( ANIMATION_FIREFORGET_READ));
          if( bMapAdded) SendMessageToPC( oItemUser, "You have inserted the " +GetName( oMapPage) +" into your " +GetName( oTarget) +".");
          else           SendMessageToPC( oItemUser, "The " +GetName( oMapPage) +" is already in your " +GetName( oTarget) +".");
        }
        else SendMessageToPC( oItemUser, "Invalid target for the " +GetName( oMapPage) +".");
      }
      SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_END);
      return;
  }
  SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_CONTINUE);
}

