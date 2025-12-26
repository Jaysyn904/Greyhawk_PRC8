// Include file for replacement C.R.A.P. Container open and death scripts
// Created because I don't feel like copying and pasting my changes eight times.
// Created because I want to pollute BioWare's files as little as reasonable.
// Changing the C.R.A.P. scripts because they make evil use of global variables.
// And because a switch was messed up by lack of breaks.
// Yes, I feel that C.R.A.P. chose an appropriate name for themselves. -- Krit
//
// Code being changed is by KC Solberg - 11/20/05

#include "crp_inc_merchant"
#include "x0_i0_treasure"

// Simplistic wrapper for CreateItemOnObject that can be delayed/assigned.
void CreateItemOnObjectVoid(string sResRef);
// NOTE: This file should be included in few scripts, so if a naming clash occurs,
//       you can probably drop this definition.
void CreateItemOnObjectVoid(string sResRef)
{
    CreateItemOnObject(sResRef);
}

// If oItem should be destroyed, returns the ResRef of the replacement item.
// Otherwise (keep the item), returns the empty string.
// bAltDamage flags a different set of chances for destruction.
string crp_GetDestroyedItem(object oItem, int bAltDamage)
{
    // Don't destroy plot items.
    if ( GetPlotFlag(oItem) )
        return "";

    // The chance of destruction and the ResRef of any remains.
    int iDestroyPercent = 0;
    string sResRef = bAltDamage ? "crpi_ashes" : "crpi_broken";
    // Specialize by base item.
    switch ( GetBaseItemType(oItem) )
    {
        case BASE_ITEM_AMULET:      iDestroyPercent = bAltDamage ?  0 : 40; break;
        case BASE_ITEM_BELT:        iDestroyPercent = bAltDamage ? 50 :  0; break;
        case BASE_ITEM_BOOK:        iDestroyPercent = bAltDamage ? 85 :  0; break;
        case BASE_ITEM_BOOTS:       iDestroyPercent = bAltDamage ? 60 :  0; break;
        case BASE_ITEM_CLOAK:       iDestroyPercent = bAltDamage ? 80 :  0; break;
        case BASE_ITEM_HEALERSKIT:  iDestroyPercent = bAltDamage ? 70 :  0; break;
        case BASE_ITEM_MISCLARGE:   iDestroyPercent = bAltDamage ? 60 : 40; break;
        case BASE_ITEM_MISCMEDIUM:  iDestroyPercent = bAltDamage ? 60 : 40; break;
        case BASE_ITEM_MISCSMALL:   iDestroyPercent = bAltDamage ? 60 : 40; break;
        case BASE_ITEM_MISCTHIN:    iDestroyPercent = bAltDamage ? 60 : 40; break;
        case BASE_ITEM_SPELLSCROLL: iDestroyPercent = bAltDamage ? 99 :  0; break;
        case BASE_ITEM_TORCH:       iDestroyPercent = bAltDamage ? 99 :  0; break;
        case BASE_ITEM_TRAPKIT:     iDestroyPercent = bAltDamage ? 40 :  0; break;

        case BASE_ITEM_ARROW:
        case BASE_ITEM_BOLT:        iDestroyPercent = bAltDamage ? 80 : 60;
                                    if ( !bAltDamage )
                                        sResRef = "crpi_brkn_wood";
                                    break;

        case BASE_ITEM_SHORTBOW:
        case BASE_ITEM_LONGBOW:     iDestroyPercent = bAltDamage ? 40 : 20;
                                    if ( !bAltDamage )
                                        sResRef = "crpi_brkn_wood";
                                    break;

        case BASE_ITEM_POTIONS:     iDestroyPercent = bAltDamage ? 30 : 90;
                                    if ( bAltDamage )
                                        sResRef = "crpi_broken";
                                    break;
    }

    // Check for destruction.
    return ( d100() <= iDestroyPercent ) ? sResRef : "";
}

// Goes through the inventory of OBJECT_SELF, replacing items that fail to
// survive the destruction of their container with remains of some sort.
void crp_BreakFragileItems()
{
    // Certain damage is more effective at destroying items.
    int iSpecialDamage = GetDamageDealtByType(DAMAGE_TYPE_ACID) +
                         GetDamageDealtByType(DAMAGE_TYPE_ELECTRICAL) +
                         GetDamageDealtByType(DAMAGE_TYPE_FIRE) +
                         GetDamageDealtByType(DAMAGE_TYPE_MAGICAL);
    int bAltDamage = iSpecialDamage >= 3;
    if(CRP_DEBUG) SendMessageToPC(GetFirstPC(), "Alt Damage: " + IntToString(bAltDamage));

    object oItem = GetFirstItemInInventory(OBJECT_SELF);
    while ( OBJECT_INVALID != oItem ) {
        string sResRefRemains = crp_GetDestroyedItem(oItem, bAltDamage);
        if ( "" != sResRefRemains ) {
            DestroyObject(oItem);
            // Delay item creation so it can fill the hole left by the removed item.
            DelayCommand(0.1, CreateItemOnObjectVoid(sResRefRemains));
        }
        oItem = GetNextItemInInventory(OBJECT_SELF);
    }
}

// Generates treasure based on the C.R.A.P. system. This augments the standard
// X0 system by allowing the creation of coins (copper, silver, etc.).
// In addition, this supports damaging treasure when the container is bashed.
//
//  nTreasure Type: TREASURE_TYPE_{LOW|MED|HIGH|UNIQUE}
//  oPC:            If OnDeath: GetLastKiller(). If OnOpened: GetLastOpenedBy().
//  bChestDead:     Set to TRUE when the container was destroyed
void CRP_CreateTreasure(int nTreasureType, object oPC, int bChestDead = FALSE);
void CRP_CreateTreasure(int nTreasureType, object oPC, int bChestDead = FALSE)
{
    object oSelf = OBJECT_SELF;

    // Generate treasure only once.
    if ( !GetLocalInt(oSelf, "DO_ONCE") ) {
        SetLocalInt(oSelf, "DO_ONCE", TRUE);

        // If using coins, they can be generated based on local variables.
        int nCP = 0;
        int nSP = 0;
        int nEP = 0;
        int nGP = 0;
        int nPP = 0;
        int bGiveCoins = FALSE;
        if ( CRP_USE_COINS ) {
            nCP = GetLocalInt(oSelf, "CP");
            nSP = GetLocalInt(oSelf, "SP");
            nEP = GetLocalInt(oSelf, "EP");
            nGP = GetLocalInt(oSelf, "GP");
            nPP = GetLocalInt(oSelf, "PP");
            bGiveCoins = (nCP + nSP + nEP + nGP + nPP) > 0;
        }

        // Generate treasure if this is otherwise empty.
        if ( !bGiveCoins )
            if ( OBJECT_INVALID == GetFirstItemInInventory(oSelf) )
                CTG_CreateTreasure(nTreasureType, oPC, oSelf);

        if ( bGiveCoins )
        {
            GiveCoinsTo(oSelf, nCP, COIN_COPPER);
            GiveCoinsTo(oSelf, nSP, COIN_SILVER);
            GiveCoinsTo(oSelf, nEP, COIN_ELECTRUM);
            GiveCoinsTo(oSelf, nGP, COIN_GOLD);
            GiveCoinsTo(oSelf, nPP, COIN_PLATINUM);
        }
    }

    // Break fragile items routine.
    if ( CRP_USE_BREAKABLE_ITEMS  &&  bChestDead )
        crp_BreakFragileItems();
}

