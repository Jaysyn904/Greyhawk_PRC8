
#include "noc_loot_inc"

void main()
{
    object container = OBJECT_SELF;

    if ( GetLooted(container) )
       return;

    object oLastOpener = GetLastOpener();
    int max = GetLocalInt(container, "MAX_LEVEL");
    GenerateMediumTreasure(oLastOpener, container, max);

    SetLooted(container);

    ShoutDisturbed();
}
