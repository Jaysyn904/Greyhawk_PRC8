// PC has finished zombies but niot started witch quest
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    return ( GetLocalInt(token, "pir_zombie_quest") == 3 );
}
