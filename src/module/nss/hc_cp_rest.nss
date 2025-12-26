// sr5.4
// Added code option for party rest.
#include "hc_inc_pwdb_func"
#include "hc_inc_timecheck"

int StartingConditional()
{
    int iResult = FALSE;
    object oMod = GetModule();
    object oPC = GetPCSpeaker();
    int nSSB=SecondsSinceBegin();
    int iMinRest = FloatToInt(HoursToSeconds(GetLocalInt(oMod,"RESTBREAK")));
    int iLastRest = HCRGetPersistentInt(oMod, ("LastRest" + GetName(oPC) + GetPCPlayerName(oPC)));
    int iRESTSYSTEM = GetLocalInt(oMod, "RESTSYSTEM");
    if (iRESTSYSTEM && iLastRest && ((iLastRest+iMinRest) > nSSB) && !HCRGetPersistentInt(GetArea(oPC), "ALLOWREST"))
        iResult = FALSE;
    else
        iResult = TRUE;
    return iResult;
}

