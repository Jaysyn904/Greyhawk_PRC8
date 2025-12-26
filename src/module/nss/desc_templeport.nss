// PC used the portal in the Temple of Lolth
#include "x0_i0_transport"
#include "x0_i0_position"

void main()
{
    object trig = OBJECT_SELF;
    PrintString("[desc_templePort] self: " + GetTag(trig));
    object pc = GetPCSpeaker();
    PrintString("[desc_templePort] jumper: " + GetName(pc));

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
    facing += 180.0f;
    if (facing > 360.0f)
        facing -= 360.0f;

    pos = GetChangedPosition(pos, 1.5, facing);
    location loc = Location(area, pos, facing);

    TransportToLocation(pc, loc);
}
