
#include "noc_loot_inc"
#include "_mod_include"

void main()
{
    object container = OBJECT_SELF;

    if ( GetLooted(container) )
       return;

    object oLastOpener = GetLastOpener();
    // trigger loot bassed on a random PC in the party
    object pc = GetRandomPC(oLastOpener, OBJECT_INVALID);

    int max = GetLocalInt(container, "MAX_LEVEL");
    GenerateHighTreasure(pc, container, max);

    SetLooted(container);

    ShoutDisturbed();
}
