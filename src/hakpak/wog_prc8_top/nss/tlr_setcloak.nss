//Created by 420 for the CEP
//Set cloak number manually
//Based on script tlr_setitem.nss by Jake E. Fitch
// Modified By: The Krit

#include "tlr_items_inc"


//Get Spoken Body Part for CEP
string GetSpokenPart()
{
    int iCount = 0;
    int iMax = GetMatchedSubstringsCount();
    string sName;
    int iListen = GetListenPatternNumber();

    //Added DMFI support for CEP
    if(iListen == 8888 ||
       iListen == 20600)
        {
        while(iCount<iMax)
            {
            sName = sName+GetMatchedSubstring(iCount);
            iCount++;
            }
        }
    SetListening(OBJECT_SELF, FALSE);
    return sName;
}

void main()
{
    object oPC = GetPCSpeaker();
    int iNewApp = StringToInt(GetSpokenPart());
    object oItem = GetItemInSlot(INVENTORY_SLOT_CLOAK);

    RemakeCloak(OBJECT_SELF, oItem, PART_NEXT, iNewApp);
}

