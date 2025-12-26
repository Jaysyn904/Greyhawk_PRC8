// cond 1: PC is introduced to balix
int StartingConditional()
{
    object pc = GetPCSpeaker();
    return GetLocalInt(pc, "BalixIntro");
}
