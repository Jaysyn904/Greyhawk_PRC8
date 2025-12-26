
#include "wpm_jump_inc"

void main()
{
    object pc = GetPCSpeaker();
    string dest = "WPM_part1b_start";
    object wp = GetObjectByTag(dest);
    JumpToWP(pc, wp);
}

