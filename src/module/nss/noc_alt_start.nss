// alternate starting location script - for use with the shadow dragon
// inn in the Descent into the Depths (Underdark) area.
void main()
{
    object pc = GetEnteringObject();
    if ( !GetIsPC(pc) )
        return;

    object dmToken = GetItemPossessedBy(pc, "dmstartingtoken");
    string wpTag = GetLocalString(dmToken, "AltStartLocation");
    if (wpTag != "")
    {
        object wp = GetObjectByTag(wpTag);
        if ( GetIsObjectValid(wp) )
        {
            PrintString("[noc_alt_start] " + GetName(pc) + " jumping to " + GetTag(wp)
                + " in area " + GetName(GetArea(wp)));
            // this + a check in desc_gnome_save prevents multiple uses over multiple
            // resets, currently unused
            //SetLocalInt(dmToken, "AltStartLocationUsed", TRUE);
            DelayCommand(2.0f, AssignCommand(pc, ClearAllActions()));
            DelayCommand(2.1f, AssignCommand(pc, ActionJumpToObject(wp)));
            return;
        }
    }
    // did not initiate jump, clear this
    DeleteLocalInt(dmToken, "AltStartLocationUsed");
}
