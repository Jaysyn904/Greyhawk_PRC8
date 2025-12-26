//Combines several older scripts to streamline Thorn's xp and Medallion give

#include "nw_i0_tool"
void main()
{

    object oPC = GetPCSpeaker();
    RewardPartyXP(1000, oPC, TRUE);
    RewardPartyGP(1000, oPC, TRUE);
    CreateItemOnObject("dmw_thornmedalli", oPC);
    // Give the speaker the potions
    CreateItemOnObject("nw_it_mpotion020", GetPCSpeaker(), 1);
    CreateItemOnObject("nw_it_mpotion002", GetPCSpeaker(), 1);
    CreateItemOnObject("nw_it_mpotion003", GetPCSpeaker(), 1);

    object oItem;
    oItem = GetFirstItemInInventory(oPC);
    while (GetIsObjectValid(oItem))
        {
            if (GetTag(oItem)=="dmw_plant") DestroyObject(oItem);
            oItem = GetNextItemInInventory(oPC);
        }

}
