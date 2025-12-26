// OnEnter script for the trigger that monitors the central "pyramid" of the
// Temple of Elemental Earth Evil.


#include "ee_earth_inc"


// Hack because the server is sometimes too slow.
void ForceJumpIfIn(object oJumper, location lTarget, object oTrigger)
{
    // Stop processing if the jumper was appeased.
    if ( GetLocalInt(oJumper, LV_STATE) == STATE_APPEASED )
        return;

    // Was the jump not successful?
    if ( GetIsInSubArea(oJumper, oTrigger) )
    {
        // Try again.
        AssignCommand(oJumper, JumpToLocation(lTarget));
        // Hack just in case ellies are scared or turned or something.
        if ( !GetCommandable(oJumper) )
        {
            SetCommandable(TRUE, oJumper);
            AssignCommand(oJumper, SetCommandable(FALSE, oJumper));
        }
        // Repeat until successful.
        DelayCommand(0.5, ForceJumpIfIn(oJumper, lTarget, oTrigger));
    }
}


void main()
{
    object oSelf = OBJECT_SELF;
    object oEnterer = GetEnteringObject();

    // --------------------------------
    // Reject the earthies.
    // (Appeased earthies are allowed to avoid interfering with their walk home.)
    if ( GetStringLeft(GetTag(oEnterer), 8) == EARTH_TAG_BASE  &&
         GetLocalInt(oEnterer, LV_STATE) != STATE_APPEASED )
    {
        // Various location/position info.
        float  fFacing  = GetFacing(oEnterer);
        vector vCurrent = GetPosition(oEnterer);

        // Calculate where oEnterer will go, relative to current position.
        object oCenter  = GetNearestObjectByTag("EE_EarthPillar");
        vector vChange;
        if ( oCenter != OBJECT_INVALID )
            vChange = vCurrent - GetPosition(oCenter);
        else
            vChange = -1.0*AngleToVector(fFacing);
        // We want a 1.5 meter change.
        vChange *= (1.5 / VectorMagnitude(vChange));

        // Get back!
        location lTarget = Location(GetArea(oSelf), vCurrent + vChange, fFacing);
        AssignCommand(oEnterer, JumpToLocation(lTarget));
        // Hack just in case ellies are scared or turned or something.
        if ( !GetCommandable(oEnterer) )
        {
            SetCommandable(TRUE, oEnterer);
            AssignCommand(oEnterer, SetCommandable(FALSE, oEnterer));
        }
        // Hack because the server is sometimes too slow.
        DelayCommand(0.5, ForceJumpIfIn(oEnterer, lTarget, oSelf));
    }

    // --------------------------------
    // Otherwise only react to PCs who are not wearing the special robe.
    else if ( GetIsPC(oEnterer)  &&  !GetIsEarthFriend(oEnterer) )
    {
        // See if all PCs in the area are in this trigger.
        int bAllIn = TRUE;
        int nNth = 1;
        object oIteratePC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, TRUE, oSelf, 1);
        while ( bAllIn  &&  oIteratePC != OBJECT_INVALID )
        {
            // Make the check.
            bAllIn = GetIsInSubArea(oIteratePC, oSelf)  ||  GetIsEarthFriend(oIteratePC);
            // Update the loop.
            oIteratePC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, TRUE, oSelf, ++nNth);
        }

        if ( bAllIn )
        {
            // Elementals, to your posts!
            event evPost = EventUserDefined(EVENT_TO_POST);
            int nCount = 0;
            while ( nCount++ < NUM_SENTRIES )
                SignalEvent(GetNearestObjectByTag(EARTH_TAG_BASE + IntToString(nCount), oSelf),
                            evPost);
        }
    }
}

