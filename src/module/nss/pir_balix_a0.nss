// action 0: introduce PC to Balix
void main()
{
    object pc = GetPCSpeaker();
    SetLocalInt(pc, "BalixIntro", TRUE);
}
