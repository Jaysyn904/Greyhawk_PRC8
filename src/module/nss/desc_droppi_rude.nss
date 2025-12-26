// sets a var on the PC (temp until reset) when PC is rude to Droppi
void main()
{
    object pc = GetPCSpeaker();
    SetLocalInt(pc, "RUDE_TO_DROPPI", TRUE);
}
