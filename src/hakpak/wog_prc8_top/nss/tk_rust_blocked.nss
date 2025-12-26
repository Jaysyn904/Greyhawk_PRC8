//::///////////////////////////////////////////////
//:: Rust monster On Blocked
//:: tk_rust_blocked
//:://////////////////////////////////////////////
/*
    This will cause blocked rust monsters to rust
    or smash down doors.
*/
//:://////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: 11/15/2009
//:://////////////////////////////////////////////


#include "tk_rust_inc"


void main()
{
    object oBlocker = GetBlockingDoor();

    // If it's metallic, we'll eat it.
    // Omitting the metal *in* object check here, since this is probably a door.
    if ( GetMetalOnObject(oBlocker) > 0.0 )
    {
        ClearAllActions();
        EatMetal(oBlocker);
    }
    else
        // Rusties traditionally are too unintelligent to open a door.
        switch ( GetObjectType(oBlocker) )
        {
            case OBJECT_TYPE_DOOR:
                        ClearAllActions();
                        DoDoorAction(oBlocker, DOOR_ACTION_BASH);
                        ActionDoCommand(HuntMetal());
                        break;

            case OBJECT_TYPE_PLACEABLE:
                        ClearAllActions();
                        DoPlaceableObjectAction(oBlocker, PLACEABLE_ACTION_BASH);
                        ActionDoCommand(HuntMetal());
                        break;

            // Case creatures: keep trying to slip past.
        }
}

