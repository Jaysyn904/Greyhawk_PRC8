void main()
{
    //object pc = GetEnteringObject();
    object pc = GetExitingObject();
    if ( !GetIsPC(pc) )
        return;

    PrintString("[desc_gnome_clear] clearing AltStartLocation for " + GetName(pc));
    object dmToken = GetItemPossessedBy(pc, "dmstartingtoken");
    DeleteLocalString(dmToken, "AltStartLocation");
}

