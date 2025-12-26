// PC has zombie quest and has killed the respawning zombie
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "dmstartingtoken");
    return (GetLocalInt(token,"pir_zombie_quest") == 2);
}
