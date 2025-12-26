// special area transition script for the underdark/descent and
// demonweb pits areas
#include "x0_i0_transport"
#include "x0_i0_position"

void Open(object door)
{
    ActionPlayAnimation(ANIMATION_PLACEABLE_OPEN);
    SetLocalInt(OBJECT_SELF, "OPEN", TRUE);
}

void Close(object door)
{
    ActionPlayAnimation(ANIMATION_PLACEABLE_CLOSE);
    DeleteLocalInt(OBJECT_SELF, "OPEN");
}

void main()
{
    object pc;
    if ( GetObjectType(OBJECT_SELF) == OBJECT_TYPE_DOOR )
    {
        pc = GetClickingObject();
    }
    else if ( GetObjectType(OBJECT_SELF) == OBJECT_TYPE_PLACEABLE )
    {
        pc = GetPlaceableLastClickedBy();
        // Handle opening/closing (from crpp_secdoor_use)
        if ( GetResRef(OBJECT_SELF) == "crpp_sdoor_metal" && !GetLocalInt(OBJECT_SELF, "OPEN"))
        {
            // play animation of user opening it
            AssignCommand(pc, ActionPlayAnimation(ANIMATION_LOOPING_GET_MID));
            DelayCommand(1.0, Open(OBJECT_SELF));
            DelayCommand(60.0, Close(OBJECT_SELF));
            return;
        }
    }
    else if ( GetObjectType(OBJECT_SELF) == OBJECT_TYPE_TRIGGER)
    {
        pc = GetEnteringObject();
    }

    object dest = GetLocalObject(OBJECT_SELF, "dest");
    PrintString("[desc_transition] destination: " + GetTag(dest));

    if ( !GetIsObjectValid(dest) )
    {
        SendMessageToPC(pc, "Sorry - transition not correctly configured. Please report bug.");
        return;
    }
    object area = GetArea(dest);
    vector pos = GetPosition(dest);
    float facing = GetFacing(dest);
    if ( GetObjectType(dest) != OBJECT_TYPE_WAYPOINT)
    {
        // tweak landing position when exiting a door
        facing += 180.0f;
        if (facing > 360.0f)
            facing -= 360.0f;
        pos = GetChangedPosition(pos, 1.5, facing);
    }
    location loc = Location(area, pos, facing);

    TransportToLocation(pc, loc);
}
