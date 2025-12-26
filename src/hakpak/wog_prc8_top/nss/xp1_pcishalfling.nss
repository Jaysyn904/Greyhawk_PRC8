// the PC is a halfling

int StartingConditional()
{
    return GetRacialType(GetPCSpeaker()) == RACIAL_TYPE_HALFLING;
}
