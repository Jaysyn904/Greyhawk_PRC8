
#include "_mod_include"
#include "noc_loot_inc"

const string CLW = "nw_it_mpotion001";
const string CMW = "nw_it_mpotion020";
const string CSW = "nw_it_mpotion002";
const string CCW = "nw_it_mpotion003";
const string LRS = "nw_it_mpotion011";

void main()
{
    object container = OBJECT_SELF;
    object oLastOpener = GetLastOpener();

    if ( GetLooted(container) )
       return;

    int cureStrength = GetLocalInt(container, "CureStrength");
    if (cureStrength == 0)
        cureStrength = 1; // default: CLW

    int numPC = GetNumPC(oLastOpener);
    string resref;
    string resref2;
    switch(cureStrength)
    {
        case 1:
            resref = CLW;
            resref2 = CMW;
            break;
        case 2:
            resref = CMW;
            resref2 = CSW;
            break;
        case 3:
            resref = CSW;
            resref2 = CCW;
            break;
        case 4:
            resref = CCW;
            resref2 = CSW;
    }
    int num = d3(numPC); // random number of specified cures
    CreateItemOnObject(resref, container, num);
    if (d10() < 3) // small chance of a few better cures
    {
        num = d3();
        CreateItemOnObject(resref2, container, num);
    }
    if (d10() < 2) // smaller chance of a few lesser restores
    {
        num = d3();
        CreateItemOnObject(LRS, container, num);
    }


    SetLooted(container);

    ShoutDisturbed();
}

