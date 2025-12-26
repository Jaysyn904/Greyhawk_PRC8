// HardCore Modular Base
// 2002 Sep Archaegeo
// hc_i0_all
// Include file for all scripts.

#include "hc_i0_token"

object oMod=GetModule();

int GFA(string sFeature)
{
    string sFeatList=GetLocalString(oMod,"FEATURELIST");
    return GetIsTokenInString(sFeature, sFeatList);
}

string GetId(object oPC)
{
    return GetName(oPC)+GetPCPublicCDKey(oPC);
}


