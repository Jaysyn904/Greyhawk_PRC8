#include "mrl_weapongen"
#include "PALS_MAIN2"
#include "NW_O2_CONINCLUDE"

// For Merle's Random Weapon Generator
// Created By:   Merle (merle.nwn@gmail.com)
// Last updated: May 10, 2006


void main()
{
    object oChest = OBJECT_SELF;

    if (GetLocalInt(oChest, "NW_DO_ONCE") != 1) {
        object oLastOpener = GetLastOpener();

        CreateRandomWeapon(oChest, oLastOpener, FEAT_CHECK_NO, LEVEL_CHECK_STATIC, 15, 5, BASE_ITEM_ARROW);
        GenerateLowTreasure(oLastOpener, oChest);
        SetLocalInt(oChest, "NW_DO_ONCE", 1);

        //PALS autosplit code
        AutoSplitGold(oChest,oLastOpener);
        AutoSplitItem(oChest,oLastOpener);
        MarkInv(oChest,1);
    }
}
