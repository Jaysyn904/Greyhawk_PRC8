// Actions taken for the initial conversation node in the interactive waitress convo.

#include "waitress_inc"

void main()
{
    // Keep the customer seated. (NPC version.)
    if ( !GetIsPC(GetPCSpeaker()) )
    {
        // Need to store the customer as a local object because I'm having trouble
        // retrieving an NPC customer.
        object oCustomer = GetLocalObject(OBJECT_SELF, WAITRESS_LOCAL_SPEAKINGTO);
        object oChair = GetLocalObject(OBJECT_SELF, WAITRESS_LOCAL_TARGET);
        AssignCommand(oCustomer, ClearAllActions());
        AssignCommand(oCustomer, ActionSit(oChair));
    }

    // Clear locals on the waitress.
    SetLocalObject(OBJECT_SELF, WAITRESS_LOCAL_SPEAKINGTO, OBJECT_INVALID);
    SetLocalObject(OBJECT_SELF, WAITRESS_LOCAL_TARGET, OBJECT_INVALID);
    SetLocalInt(OBJECT_SELF, WAITRESS_FLAG_TAKINGORDER, FALSE);
}

