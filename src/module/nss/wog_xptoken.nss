#include "x2_inc_switches"
#include "wog_xptoken_inc"

void main()
{
    if ( GetUserDefinedItemEventNumber() != X2_ITEM_EVENT_ACTIVATE)
        return;

    object token = GetItemActivated();
    object pc = GetItemActivator();
    if ( !GetIsPC(pc) )
        return;

    int xp = GetXP(pc);
    if (xp >= 1000)
    {
        GrantLevelTwoReward(pc);
        RemoveToken(token);
        return;
    }

    // still level 1: bring up options conversation
    AssignCommand(pc, ClearAllActions());
    AssignCommand(pc, ActionStartConversation(pc, TOKEN_CONV, TRUE));
}



