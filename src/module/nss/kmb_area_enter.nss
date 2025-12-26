// Killer Map Books v1.0 area OnEnter script
//::////////////////////////////////////////////
#include "_kmb_inc"

void main()
{ object oEntering = GetEnteringObject();
  if( !GetIsPC( oEntering)) return;

  if( GetMapRegion( OBJECT_SELF) < 0) ExploreAreaForPlayer( OBJECT_SELF, oEntering, FALSE);
  else if( GetPlayerHasMap( oEntering, GetMapRegion( OBJECT_SELF))) ExploreAreaForPlayer( OBJECT_SELF, oEntering);
}

