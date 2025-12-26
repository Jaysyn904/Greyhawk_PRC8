// action dis: PC dis Balix (unintroduce self)
void main()
{
    object pc = GetPCSpeaker();
    DeleteLocalInt(pc, "BalixIntro");
}
