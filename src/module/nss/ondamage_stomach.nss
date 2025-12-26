// Provides feedback to let the damager know when progress is being made.
void main()
{
    object oDamager = GetLastDamager();
    object oStomach = OBJECT_SELF;

    // The current hit points and the feedback already given determine what
    // feedback is given this time.
    int nCurrent = GetCurrentHitPoints(oStomach);
    int nNotice = GetLocalInt(oStomach, "Notice_Given");

    if ( nCurrent <= 10  &&  nNotice < 3 )
    {
        // Almost done!
        FloatingTextStringOnCreature("Quickly!  You are almost free from the Dinichthys!", oDamager);
        SetLocalInt(oStomach, "Notice_Given", 3);
    }
    else if ( nCurrent <= 25  &&  nNotice < 2 )
    {
        // Getting there.
        FloatingTextStringOnCreature("The stomach lining of the Dinichthys is beginning to give way!", oDamager);
        SetLocalInt(oStomach, "Notice_Given", 2);
    }

    else if ( nNotice < 1 )
    {
        // Just starting...
        FloatingTextStringOnCreature("You must hack your way out if you're going to survive!", oDamager);
        SetLocalInt(oStomach, "Notice_Given", 1);
    }
}

