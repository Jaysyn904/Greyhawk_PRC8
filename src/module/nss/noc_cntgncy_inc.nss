// include for noc_contingency orb
#include "_mod_include"
#include "wog_speed_inc"

void RezSelf(object pc, object orb)
{
    PrintString("[noc_cntgncy_inc] pc: " + GetName(pc));
    ForceDestroyObject(orb, 0.2);
    if (GetIsDead(pc))
    {
        int max = GetMaxHitPoints(pc);
        int cur = GetCurrentHitPoints(pc);
        int heal = max - cur;

        effect eRaise = EffectResurrection();
        effect eHeal = EffectHeal(heal);
        effect eVis = EffectVisualEffect(VFX_IMP_RAISE_DEAD);

        ApplyEffectToObject(DURATION_TYPE_INSTANT, eRaise, pc);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, eHeal, pc);
        ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVis, GetLocation(pc));

        RemoveBadEffects(pc);
        ApplyBootEffect(pc, FALSE);
    }
}

int CheckContingency(object pc)
{
    object orb = OBJECT_INVALID;
    object item = GetFirstItemInInventory(pc);
    while ( GetIsObjectValid(item) )
    {
        if ( GetTag(item) == "noc_contingency"
            && !GetLocalInt(item, "Destroyed") )
        {
            orb = item;
            item = OBJECT_INVALID;
        }
        else
            item = GetNextItemInInventory(pc);
    }
    if (GetIsObjectValid(orb))
    {
        int active = GetLocalInt(orb, "Active");
        PrintString("[noc_cntgncy_inc] found " + GetName(orb) + " " + IntToString(active));
        if (active)
        {
            SendMessageToPC(pc, "Contingency Orb is active: resurrecting");
            DelayCommand(6.0f, RezSelf(pc, orb));
            return TRUE;
        }
        SendMessageToPC(pc, "Contingency Orb is inactive");
        return FALSE;
    }
    PrintString("[noc_cntgncy_inc] did not find noc_contingency");
    return FALSE;
}


