//Dm Wise
//7-18-10
//This script opens the two portcullises in ToEE Level 2.  Accessed via Chain
//Closing is handled by closedoor script placed on doors
void main()
{

    object oPC = GetLastUsedBy();
    if (!GetIsPC(oPC)) return;
    object oTarget;
    //Open Left Portcullis
    oTarget = GetObjectByTag("EE_Level2Portcullis1");
    SetLocked(oTarget, FALSE);
    DelayCommand(0.5, (ActionOpenDoor(oTarget)));
     //Open Right portcullis
    oTarget = GetObjectByTag("EE_Level2Portcullis2");
    SetLocked(oTarget, FALSE);
    DelayCommand(0.5, (ActionOpenDoor(oTarget)));

}
