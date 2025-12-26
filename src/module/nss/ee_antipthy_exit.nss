// OnExit script for the triggers painted around the anitpathy doors for ToEE.


// Local variables used:
const string LV_RUN  = "TOEE_ANTIPATHY_RUNNING";// On a creature; set while the creature is retreating from a door.


void main()
{
    object oTarget = GetExitingObject();

    // Only proceed if the local variable is set.
    if ( GetLocalInt(oTarget, LV_RUN) )
    {
        // Clear the variable and make commandable.
        DeleteLocalInt(oTarget, LV_RUN);
        SetCommandable(TRUE, oTarget);
    }
}
