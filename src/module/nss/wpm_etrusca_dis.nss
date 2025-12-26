#include "_mod_include"

void resetTrig(object trig)
{
    if (dbg) PrintString("[wpm_etrusca_dis] enable: " + GetTag(trig));
    SetLocalInt(trig, "Disabled", FALSE);
}

void main()
{
    // conv scripts used spawn waypoint to store which path was chosen
    object etrusca = GetObjectByTag("SPAWN_Etrusca");

    object trig;
    // use local int on speaker, set in conversation
    if ( GetLocalInt(etrusca, "RiddleEast") )
        trig = GetObjectByTag("wpm_symbol_east");
    else if ( GetLocalInt(etrusca, "RiddleNorth") )
        trig = GetObjectByTag("wpm_symbol_north");
    else if ( GetLocalInt(etrusca, "RiddleWest") )
        trig = GetObjectByTag("wpm_symbol_west");

    if ( GetIsObjectValid(trig) )
    {
        if (dbg) PrintString("[wpm_etrusca_dis] disable: " + GetTag(trig));
        SetLocalInt(trig, "Disabled", TRUE);
        AssignCommand(trig, DelayCommand(60.0, resetTrig(trig)));
    }

    etrusca = GetObjectByTag("wpm_etrusca");
    AssignCommand(etrusca, ActionSpeakString("Well done, you may go now"));
}
