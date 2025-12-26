// pre-dismount script, currently does nothing
// SetLocalString(horse, "X3_HORSE_PREDISMOUNT_SCRIPT", "wog_dmount_pre");
#include "wog_speed_inc"
#include "wog_horse_inc"

void main()
{
    object rider = OBJECT_SELF;
    DebugMessage("[wog_dmount_pre] rider = " + GetName(rider));
}
