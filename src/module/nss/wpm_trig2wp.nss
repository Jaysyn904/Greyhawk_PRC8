
#include "wpm_jump_inc"

void main()
{
    object pc = GetPCSpeaker();
    object trig = GetNearestObjectByTag("WPM_JumpTrigger", pc);
    string dest = GetLocalString(trig, "DESTINATION");
    object wp = GetObjectByTag(dest);
    JumpToWP(pc, wp);
}

