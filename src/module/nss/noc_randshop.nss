#include "_mod_include"
#include "noc_loot_inc"

const int STD_SHIFT = 0;

// nPotions, nKit, nArmor, nWeapon, nMisc
const int nPotions = 2;
const int nKit = 1;
const int nArmor = 1;
const int nWeapon = 1;
const int nMisc = 1;

const string RESREF_CLW = "nw_it_mpotion001";
const string RESREF_CMW = "nw_it_mpotion020";
const string RESREF_CSW = "nw_it_mpotion002";
const string RESREF_CCW = "nw_it_mpotion003";

void doInit(object merc, object pc);

void main()
{
    object merchant = OBJECT_SELF;
    object pc = GetLastOpenedBy();

    int initHour = GetLocalInt(merchant, "NOC_LAST_INIT");
    int curHour = GetAbsoluteHour();
    int dt = curHour - initHour;
    PrintString("[noc_randshop] curHour - initHour = "
        + IntToString(curHour) + " - " + IntToString(initHour)
        + " = " + IntToString(dt));
    if ( dt > 24 )
    {
        PrintString("[noc_randshop] resetting merchant inventory");
        doInit(merchant, pc);
        SetLocalInt(merchant, "NOC_LAST_INIT", curHour);
    }
}

// post create checks and setup
void post(object item)
{
    int destroy = FALSE;
    destroy = destroy || GetItemHasItemProperty(item, ITEM_PROPERTY_HASTE);
    destroy = destroy || GetItemHasItemProperty(item, ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS);
    destroy = destroy || GetItemHasItemProperty(item, ITEM_PROPERTY_MIND_BLANK);
    destroy = destroy || GetItemHasItemProperty(item, ITEM_PROPERTY_TRUE_SEEING);
    destroy = destroy || GetItemHasItemProperty(item, ITEM_PROPERTY_HOLY_AVENGER);

    if (destroy)
    {
        PrintString("[noc_randshop] destroyed: " + GetName(item));
        DestroyObject(item);
    }
    else
    {
        PrintString("[noc_randshop] created: " + GetName(item));
    }
}

void cleanStore(object merchant)
{
    object item = GetFirstItemInInventory(merchant);
    while ( GetIsObjectValid(item) )
    {
        DestroyObject(item);
        item = GetNextItemInInventory(merchant);
    }
}

// randomly equip the merchant with suitable stuff
void doInit(object merchant, object pc)
{
    cleanStore(merchant);

    object item;
    int i;
    int n;

    // cure potions: random of each type
    n = d8() + 2;
    for (i=0; i<n; i++)
        CreateItemOnObject(RESREF_CLW, merchant, 1);
    n = d4() + 2;
    for (i=0; i<n; i++)
        CreateItemOnObject(RESREF_CMW, merchant, 1);
    n = d2() + 2;
    for (i=0; i<n; i++)
        CreateItemOnObject(RESREF_CSW, merchant, 1);
    n = d3();
    for (i=0; i<n; i++)
        CreateItemOnObject(RESREF_CCW, merchant, 1);

    // nPotions, nKit, nArmor, nWeapon, nMisc
    if (nPotions > 0)
    {
        n = d6(nPotions);
        for (i=0; i<n; i++)
        {
            item = CreatePotion(merchant, pc, STD_SHIFT);
            post(item);
        }
    }

    if (nKit > 0)
    {
        n = d6(nKit);
        for (i=0; i<n; i++)
        {
            item = CreateKit(merchant, pc, STD_SHIFT);
            post(item);
        }
    }

    if (nArmor > 0)
    {
        n = d6(nArmor);
        for (i=0; i<n; i++)
        {
            switch( Random(3) + 1)
            {
                case 1:
                item = CreateGenericLightArmor(merchant, pc, STD_SHIFT);
                break;
                case 2:
                item = CreateGenericMediumArmor(merchant, pc, STD_SHIFT);
                break;
                case 3:
                item = CreateGenericHeavyArmor(merchant, pc, STD_SHIFT);
                break;
            }
            post(item);
        }
    }

    if (nWeapon > 0)
    {
        int n = d6(nWeapon);
        for (i=0; i<n; i++)
        {
            switch( Random(13) + 1)
            {
                case 1:
                item = CreateGenericRodStaffWand(merchant, pc, STD_SHIFT);
                break;
                case 2:
                item = CreateSpecificRodStaffWand(merchant, pc);
                break;
                case 3:
                item = CreateGenericWizardWeapon(merchant, pc, STD_SHIFT);
                break;
                case 4:
                item = CreateSpecificWizardWeapon(merchant, pc, STD_SHIFT);
                break;
                case 5:
                case 6:
                item = CreateGenericSimple(merchant, pc, STD_SHIFT);
                break;
                case 7:
                item = CreateSpecificSimple(merchant, pc);
                break;
                case 8:
                case 9:
                item = CreateGenericMartial(merchant, pc, STD_SHIFT);
                break;
                case 10:
                case 11:
                item = CreateSpecificMartial(merchant, pc);
                break;
                case 12:
                item = CreateGenericExotic(merchant, pc, STD_SHIFT);
                break;
                case 13:
                item = CreateSpecificExotic(merchant, pc);
                break;
            }
            post(item);
        }
    }

    if (nMisc > 0)
    {
        int n = d6(nMisc);
        for (i=0; i<n; i++)
        {
            if (i < n/2)
                item = CreateGenericMiscItem(merchant, pc, STD_SHIFT);
            else
                item = CreateSpecificMiscItem(merchant, pc);
            post(item);
        }
    }
}
