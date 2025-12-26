// sets a var on the PC (temp until reset) when PC takes Droppi's quest
void main()
{
    object pc = GetPCSpeaker();
    SetLocalInt(pc, "DROPPI_QUEST", TRUE);
}
