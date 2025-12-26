//Standard Open Merchant Script for Wog.  The idea is to use this, or use
//ee_screngmerchant for all transactions, and eliminate all other open store scripts

#include "nw_i0_plot"

void main()
{

    // Either open the store with that tag or let the user know that no store exists.
    object oStore = GetNearestObjectByTag("WoG_Uni_Merchant");
    if(GetObjectType(oStore) == OBJECT_TYPE_STORE)
        gplotAppraiseOpenStore(oStore, GetPCSpeaker());
    else
        ActionSpeakStringByStrRef(53090, TALKVOLUME_TALK);
}
