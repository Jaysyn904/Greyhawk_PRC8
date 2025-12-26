// web core portal script
#include "x0_i0_transport"
#include "x0_i0_position"

void main()
{
    object pc = GetPlaceableLastClickedBy();

    // it looks all regularly setup, but chose a random waypoint anyway :)
    object dest = GetObjectByTag("WP_webcore" + IntToString(d4()));

    PrintString("[web_coreportal] destination: " + GetTag(dest));

    if ( !GetIsObjectValid(dest) )
    {
        SendMessageToPC(pc, "Sorry - transition not correctly configured. Please report bug.");
        return;
    }
    object area = GetArea(dest);
    vector pos = GetPosition(dest);
    float facing = GetFacing(dest);
    location loc = Location(area, pos, facing);

    TransportToLocation(pc, loc);
}
