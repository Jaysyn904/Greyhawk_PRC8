// special area transition script for the drow escape route
#include "x0_i0_transport"
#include "x0_i0_position"

void main()
{
    object pc;
    object dest;
    if ( GetTag(OBJECT_SELF) == "desc_ruinedExitN" ) // secret placeable
    {
        pc = GetLastUsedBy();
        dest = GetObjectByTag("desc_pursuitExitSW");
    }
    else if ( GetTag(OBJECT_SELF) == "desc_pursuitExitSW") // transition
    {
        pc = GetClickingObject();
        // make sure open secret door is there since the
        // pc is coming out of it
        ExecuteScript("desc_drowsecret", OBJECT_SELF);
        dest = GetObjectByTag("desc_ruinedExitN");
    }

    PrintString("[desc_drowtrans] source: " + GetTag(OBJECT_SELF));
    PrintString("[desc_drowtrans] destination: " + GetTag(dest));
    if ( !GetIsObjectValid(dest) )
    {
        SendMessageToPC(pc, "Sorry - transition not correctly configured. Please report bug.");
        return;
    }

    object area = GetArea(dest);
    vector pos = GetPosition(dest);
    float facing = GetFacing(dest);
    facing += 180.0f;
    if (facing > 360.0f)
        facing -= 360.0f;

    pos = GetChangedPosition(pos, 1.5, facing);
    location loc = Location(area, pos, facing);

    TransportToLocation(pc, loc);


}
