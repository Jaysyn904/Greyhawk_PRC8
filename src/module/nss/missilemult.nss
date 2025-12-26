// MissileMult.nss  OnActivate script for custom Missile Multiplier item.
//
// After some tests, fills a stack of missile weapons (thrown or ammo) to its full
// stack size and charges the activating PC gold for the service.
//
// The goal here isn't for this to be cheap or overpowered. It's to prevent
// players of toons who use missile weapons as a primary weapon (typically not
// melee toons who use ranged weapons now and again) from having to raid
// shops before each run to have enough basic ammo to complete a run.

// Cost Multiplier: Multiple of Toolset value to charge
const float COST_MULTIPLIER = 3.0f;

// Allow use during combat?
const int ALLOW_DURING_COMBAT = FALSE;

// Max value allowed at a particular PC level, note that if this item is itself
// somewhat expensive, there isn't much need for low level checks.
const int USE_LEVEL_CAPS = TRUE;

// For each tier level and lower, PCs can use the missile multiplier on
// ammo with the corresponding value or less. No limit above top tier.
// Rough values, for reference:
//        9.1 gp  -->  +1 EB dart / throwing axe / shuriken
//       36.1 gp  -->  +2 EB dart / throwing axe / shuriken
//       36.1 gp  -->  dart of stunning (+1 EB, DC 14 stun)
//       76.1 gp  -->  dragon's tale (+2 EB, +1d4 fire)
//       84.1 gp  -->  Asp's Nest (+1 EB, DC 14 poison)
//       84.1 gp  -->  +3 EB dart / throwing axe / shuriken
//      135.1 gp  -->  Rifthome Axe (+3 EB, +3 Mighty)
//      143.1 gp  -->  Axe of the Coming Storm (+3 EB, +1d4 electrical)
//      152.1 gp  -->  +4 EB dart / throwing axe / shuriken
//      240.1 gp  -->  +5 EB dart / throwing axe / shuriken
//      240.1 gp  -->  +5 EB dart / throwing axe / shuriken
const int DEFAULT_TIER_1_LEVEL = 10;
const float DEFAULT_TIER_1_CAP =  40.0f;
const int DEFAULT_TIER_2_LEVEL = 15;
const float DEFAULT_TIER_2_CAP = 100.0f;
const int DEFAULT_TIER_3_LEVEL = 20;
const float DEFAULT_TIER_3_CAP = 200.0f;
// Those are defaults. They translate to, a toon <= level 10 can't restock
// ammo worth more than 40 gp each, a toon <= level 15 can't restock ammo
// worth more than 100 gp each, and a toon <= level 20 can't restock ammo
// worth more than 150 gp each.
// Using them for now. We could have as many as needed
// as local int/float pairs on the item, if that were desirable.


#include"x2_inc_switches"

void main()
    {
    int nResult = X2_EXECUTE_SCRIPT_CONTINUE;
    int nEvent = GetUserDefinedItemEventNumber();
    // Exit if not an activate event
    if (nEvent !=  X2_ITEM_EVENT_ACTIVATE)  {
        SetExecutedScriptReturnValue(nResult);
        return;
        }

    nResult = X2_EXECUTE_SCRIPT_END;
    object oTarget =  GetItemActivatedTarget();
    object oPC = GetItemActivator();
    if ( !GetIsObjectValid(oTarget) )   // check for legit target
        {
        SendMessageToPC(oPC, "The target is invalid");
        SetExecutedScriptReturnValue(nResult);
        return;
        }

    string sThisItemName = GetName(GetItemActivated());

    if ( ! ALLOW_DURING_COMBAT )        // Disable use in combat
        {
        if(GetIsInCombat(oPC))
            {
            FloatingTextStringOnCreature("Can't use " + sThisItemName + " during combat.", oPC, FALSE);
            SetExecutedScriptReturnValue(nResult);
            return;
            }
        }

    int iBaseItem = GetBaseItemType(oTarget);
    int iMaxStackSize = 0;
    switch (iBaseItem)                  // Check correct base item and set max stack size
        {
        case BASE_ITEM_DART:
        case BASE_ITEM_SHURIKEN:
        case BASE_ITEM_THROWINGAXE:
            iMaxStackSize = 50;
            break;
        case BASE_ITEM_ARROW:
        case BASE_ITEM_BOLT:
        case BASE_ITEM_BULLET:
            iMaxStackSize = 99;
            break;
        default:
            SendMessageToPC(oPC, "The " + sThisItemName + " can only be used on thrown weapons and ammo.");
            SetExecutedScriptReturnValue(nResult);
            return;
            break;
        }

    string sAmmoName = GetName(oTarget);
    int iPCLevel = GetHitDice(oPC);
    int iCurrentStackSize = GetItemStackSize(oTarget);
    float fTotalGPValue = IntToFloat(GetGoldPieceValue(oTarget));
    float fGPCostEach = fTotalGPValue / iCurrentStackSize;

    // check that PC is not restocking an item more powerful than allowed
    if ( USE_LEVEL_CAPS  &&
         ( ( iPCLevel < DEFAULT_TIER_1_LEVEL ) && ( fGPCostEach > DEFAULT_TIER_1_CAP ) ) ||
         ( ( iPCLevel < DEFAULT_TIER_2_LEVEL ) && ( fGPCostEach > DEFAULT_TIER_2_CAP ) ) ||
         ( ( iPCLevel < DEFAULT_TIER_3_LEVEL ) && ( fGPCostEach > DEFAULT_TIER_3_CAP ) ) )
        {
        SendMessageToPC(oPC, sAmmoName + " are too valuable for you to restock at your current level.");
        SetExecutedScriptReturnValue(nResult);
        return;
        }

    // check the GP cost
    int iCostToRestock = FloatToInt( ( iMaxStackSize - iCurrentStackSize ) * fGPCostEach * COST_MULTIPLIER );
    if ( iCostToRestock < 1 ) // no freebies
        iCostToRestock = FloatToInt(COST_MULTIPLIER);
    int iPCGold = GetGold(oPC);
    if ( iPCGold < iCostToRestock )
        {
        SendMessageToPC(oPC, "You do not have the " + IntToString(iCostToRestock) + " GP needed to restock.");
        SetExecutedScriptReturnValue(nResult);
        return;
        }

    // If we are here (finally!) we can restock and take the required gold.
    SetItemStackSize(oTarget, iMaxStackSize);
    AssignCommand(oPC, TakeGoldFromCreature(iCostToRestock, oPC, TRUE));
    SetExecutedScriptReturnValue(nResult);
    }


