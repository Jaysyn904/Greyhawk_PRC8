void main()
{
    if (GetLocalInt(OBJECT_SELF, "OddRound"))
    {
        DeleteLocalInt(OBJECT_SELF, "OddRound");
        object pc = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR,PLAYER_CHAR_IS_PC);
        object token = GetItemPossessedBy(pc, "dmstartingtoken");
        if (GetLocalInt(token,"pir_zombie_quest") == 1)
            SpeakString("Shipwreck... Shipwreck...", TALKVOLUME_TALK);
    }
    else
        SetLocalInt(OBJECT_SELF, "OddRound", TRUE);
    ExecuteScript("tk_zomb_hb", OBJECT_SELF);
}
