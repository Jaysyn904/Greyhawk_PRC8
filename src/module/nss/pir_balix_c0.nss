// cond 0: PC not introduced to balix
int StartingConditional()
{
    object pc = GetPCSpeaker();
    return !GetLocalInt(pc, "BalixIntro");
}
