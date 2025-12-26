//::///////////////////////////////////////////////
//:: General Treasure Spawn Script
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Spawns in general purpose treasure, usable
    by all classes.
*/
//:://////////////////////////////////////////////
//:: Created By:   Brent
//:: Created On:   February 26 2001
//:://////////////////////////////////////////////
#include "PALS_MAIN"
#include "NW_O2_CONINCLUDE"

void main()

{
    if (GetLocalInt(OBJECT_SELF,"NW_DO_ONCE") != 0)
    {
       return;
    }
    object oLastOpener = GetLastOpener();
    GenerateLowTreasure(oLastOpener, OBJECT_SELF);
    SetLocalInt(OBJECT_SELF,"NW_DO_ONCE",1);
    ShoutDisturbed();
    //PALS autosplit code
           AutoSplitGold(OBJECT_SELF,oLastOpener);
           MarkInv(OBJECT_SELF,1);

    object oPC = GetLastKiller();

    while (GetIsObjectValid(GetMaster(oPC)))
        {
        oPC=GetMaster(oPC);
        }

    if (!GetIsPC(oPC)) return;

    int DoOnce = GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF));

    if (DoOnce==TRUE) return;

    SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);

    AdjustAlignment(oPC, ALIGNMENT_CHAOTIC, 3);
}

