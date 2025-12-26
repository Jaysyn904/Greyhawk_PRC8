// PC has the voodoo doll
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object voodoo = GetItemPossessedBy(pc, "pir_sw_voodoo");
    return GetIsObjectValid(voodoo);
}

