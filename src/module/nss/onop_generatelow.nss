#include "mrl_weapongen"
#include "PALS_MAIN2"
#include "NW_O2_CONINCLUDE"

// For Merle's Random Weapon Generator
// Created By:   Merle (merle.nwn@gmail.com)
// Last updated: May 8, 2006


void main()
{
    object oChest = OBJECT_SELF;

    if (GetLocalInt(oChest, "NW_DO_ONCE") != 1) {
        object oLastOpener = GetLastOpener();

        CreateRandomWeapon(oChest, oLastOpener, FEAT_CHECK_STRONG, LEVEL_CHECK_STATIC,6,4);
        GenerateLowTreasure(oLastOpener, oChest);
        SetLocalInt(oChest, "NW_DO_ONCE", 1);

        //PALS autosplit code
        AutoSplitGold(oChest,oLastOpener);
        AutoSplitItem(oChest,oLastOpener);
        MarkInv(oChest,1);
    }
}
