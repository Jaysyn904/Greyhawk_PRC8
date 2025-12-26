#include "noc_loot_inc"

// create interesting/useful armor as loot
// TODO: develop further to match level/class/etc
const string MITHRIL_SHIRT = "x2_it_mithralsh";
const string SKIN_FORREST = "x1_maarcl001";
const string CHROME_BP = "nw_maarcl058";


string choseArmor()
{
    int n = d6();
    switch(n)
    {
        case 1:
        case 2:
            return MITHRIL_SHIRT;
        case 3:
        case 4:
            return SKIN_FORREST;
        // 5-6 is default below
    }
    return CHROME_BP;
}

void main()
{
    object container = OBJECT_SELF;

    if ( GetLooted(container) )
       return;

    string resref = choseArmor();

    object obj = CreateItemOnObject(resref, container);

    if ( GetIsObjectValid(obj) )
        PrintString("[noc_loot_armor] created: " + resref + " aka " + GetName(obj));
    else
        PrintString("[noc_loot_armor] failed: " + resref);

    SetIdentified(obj, TRUE);

    SetLooted(container);

    ShoutDisturbed();
}

