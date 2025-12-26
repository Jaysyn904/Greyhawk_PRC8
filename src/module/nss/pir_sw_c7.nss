// PC has defeated Scurvy Jack
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    if ( GetLocalInt(token, "pir_jack_quest") == 2)
        return FALSE; // done
    object cutlass = GetItemPossessedBy(pc, "noc_cutlass_jk");
    if (GetIsObjectValid(cutlass))
        return TRUE;
    return FALSE;
}
