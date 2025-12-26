// Starting conditional for SL_Bohdon: SL_Bohdon is not currently following the PC

int StartingConditional()
{
    return GetLocalObject(OBJECT_SELF, "FOLLOWING") != GetPCSpeaker();
}

