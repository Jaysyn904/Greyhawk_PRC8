void main()
{
    object oPC = GetLastUsedBy();
    if ( !GetLocalInt(GetModule(), "VOH_ENABLED") )
    {
        SendMessageToPC(oPC, "Sorry, portal is off-line until testing is complete");
        return;
    }

    if (!GetIsPC(oPC)) return;

    ActionStartConversation(oPC, "voh_portconvo");
}
