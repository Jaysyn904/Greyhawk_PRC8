
#include "_ss_include"

// create a visible open secret door in the ruined tower
// also eneable spawn of the drow rearguards inside
// and set timer to cleanup in 10 minutes
void RemoveSecret(object secret, object ruins)
{
    if ( GetAreaContainsPC(ruins) )
    {
        if (dbg) PrintString("[DelayedCleaner] area " + GetName(ruins) + " occupied, going back to sleep");
        DelayCommand(300.0, RemoveSecret(secret, ruins));
        return;
    }
    SetPlotFlag(secret, FALSE);
    DestroyObject(secret);
    SetLocalInt(ruins, "SpawnDisabled", TRUE);
    SetLocalInt(OBJECT_SELF, "EscapeRevealed", FALSE);
}

void main()
{
    if ( GetLocalInt(OBJECT_SELF, "EscapeRevealed") )
        return;

    object secret = GetObjectByTag("desc_ruinedExitN");
    if ( GetIsObjectValid(secret) )
    {
        PrintString("[desc_drowsecret] secret door exists");
        return;
    }

    if ( GetTag(OBJECT_SELF) == "desc_drowfortWindow" )
    {
        // PC used the window upstairs in the fort
        object pc = GetLastUsedBy();
        FloatingTextStringOnCreature("Heh! It looks like a drow priestess from downstairs was not quite dead.", pc, TRUE);
        FloatingTextStringOnCreature("She just ran over and went into that small round tower to the east!", pc, TRUE);
    }

    // create open secret door
    object wp = GetObjectByTag("WP_desc_ruinedExitN");
    location loc = GetLocation(wp);
    secret = CreateObject(OBJECT_TYPE_PLACEABLE, "desc_ruinedexitn", loc);
    AssignCommand(secret, PlayAnimation(ANIMATION_PLACEABLE_OPEN));
    PrintString("[desc_drowsecret] created " + GetTag(secret)
        + " in " + GetName(GetAreaFromLocation(loc)));

    // enable spawns in ruined tower
    object ruins = GetObjectByTag("desc_ruined");
    SetLocalInt(ruins, "SpawnDisabled", FALSE);

    SetLocalInt(OBJECT_SELF, "EscapeRevealed", TRUE);

    // start delayed cleanup
    DelayCommand(600.0f, RemoveSecret(secret, ruins));
}
