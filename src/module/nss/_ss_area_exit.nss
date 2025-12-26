#include "_ss_include"

void main()
{
    object area = OBJECT_SELF;
    object pc = GetExitingObject();
    if ( !GetCausesSpawn(pc) )
        return;

    if (dbg) PrintString("[_ss_area_exit] " + GetName(area) + ": " + GetName(pc));

    // disabled so we rely on the DelayedCleaner (see: _ss_area_enter)
    //DoAreaCleanup(area);
}
