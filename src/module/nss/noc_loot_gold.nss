
#include "_mod_include"
#include "noc_loot_inc"

void main()
{
    object container = OBJECT_SELF;
    object oLastOpener = GetLastOpener();

    if ( GetLooted(container) )
       return;

    int fixedLoot = GetLocalInt(container, "FixedLoot");
    if (fixedLoot > 0)
    {
        int num = GetNumPC(oLastOpener);
        CreateItemOnObject("NW_IT_GOLD001", container, (fixedLoot*num));
    }
    else
    {
        CreateGold(OBJECT_SELF, GetLastOpenedBy(), TREASURE_HIGH, 4);
        //GenerateLowTreasure(oLastOpener, container);
    }

    SetLooted(container);

    ShoutDisturbed();
}

