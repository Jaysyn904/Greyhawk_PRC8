// PC has crab hunt quest && party has the crab meat
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if (GetLocalInt(token,"pir_crab_quest") == 1)
    {
        object crabMeat = GetItemPossessedBy(pc, "pir_crabmeat");
        return GetIsObjectValid(crabMeat);
    }
    return FALSE;
}
