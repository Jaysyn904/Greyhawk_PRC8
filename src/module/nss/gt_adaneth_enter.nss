// OnEnter script for the trigger marking the end of the quest for Adaneth.

#include "x0_i0_spawncond"


// Clears Adaneth's tendency to follow her rescuer.
void StopFollowing()
{

    // Set Adaneth to not follow anyone.
    SetLocalObject(OBJECT_SELF, "FOLLOWING", OBJECT_INVALID);
    // Unflag special heartbeat handling.
    SetSpawnInCondition(NW_FLAG_HEARTBEAT_EVENT, FALSE);
    // Restore default AI level.
    SetAILevel(OBJECT_SELF, AI_LEVEL_DEFAULT);
    // Stop whatever we're doing.
    ClearAllActions();
}


// Causes Adaneth to attempt to thank oPC.
void StartConvo(object oPC)
{
    // Check: the thank you conversation still needs to fire.
    if ( GetLocalObject(OBJECT_SELF, "Need_To_Thank") == OBJECT_INVALID )
        // All done.
        return;

    // Check: oPC must be (valid and) in our current area, and we must not be
    // currently in a conversation.
    if ( GetArea(oPC) != GetArea(OBJECT_SELF)  ||  IsInConversation(OBJECT_SELF) )
    {
        // Try again in a round.
        DelayCommand(6.0, StartConvo(oPC));
        return;
    }

    // Go talk to the rescuer.
    ClearAllActions();
    ActionStartConversation(oPC);

    // We are really grateful. Make sure the conversation goes through.
    // (If the conversation completes, the "Need_To_Thank" local object will
    // be set to OBJECT_INVALID, ending the recursive calls.)
    DelayCommand(30.0, StartConvo(oPC));
}


void main()
{
    object oEnterer = GetEnteringObject();

    // Only Adaneth gets special treatment.
    if ( GetTag(oEnterer) != "NW_ADANETH" )
        return;

    // Who rescued Adaneth?
    object oRescuer = GetLocalObject(oEnterer, "FOLLOWING");
    if ( oRescuer == OBJECT_INVALID )
        // Backup plan -- just in case.
        oRescuer = GetLocalObject(oEnterer, "WAS_FOLLOWING");

    // Adaneth stops following his rescuer. (Clears his action queue.)
    AssignCommand(oEnterer, StopFollowing());

    // Adaneth thanks his rescuer.
    SetLocalObject(oEnterer, "Need_To_Thank", oRescuer);
    AssignCommand(oEnterer, StartConvo(oRescuer));

    // Cleanup ourselves.
    DestroyObject(OBJECT_SELF);
}

