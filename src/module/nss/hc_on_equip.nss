// HCR 3.03.0b
/* New script to work with the racial- and armor- movement speed toggles.
   - added by CFX 27 Feb 2005
*/
#include "tk_hips_inc"
#include "x2_inc_switches"
#include "se_stopswap_inc"
#include "x3_inc_horse"

void main()
{
    object oPC = GetPCItemLastEquippedBy();
    object oItem = GetPCItemLastEquipped();


    // * -----------------------------------------------------------------------
    // * Item-independent processing
    // *
    // To be run regardless of item-specific effects.

    // WoG-specific:
    // Allow area-specific hooks. (Used by GToI plane of water.)
    ExecuteScript(GetLocalString(GetArea(oPC), "ONEQUIP_SCRIPT"), OBJECT_SELF);


    // HCR -- armor encumbrance:
    if ( !GetIsDM(oPC)  &&  GetBaseItemType(oItem) == BASE_ITEM_ARMOR )
    {
        SetLocalInt(oPC, "EQUIP_MODE", 1);
        ExecuteScript("hc_armor_encum", oPC);
    }

    // Sir Elric's stop-swap
    SE_StopSwap_Equip(oPC, oItem);

    // HiPS restrictions (for shifting into kobold commando form, specifically):
    TK_HiPS_OnFeatChange(oPC);

    // handle changes due for weapon used vs mounted state
    // note: also handles mounted archery penalty/removal
    SetLocalObject(oPC, "EQUIP_ITEM", oItem);
    ExecuteScript("wog_horse_joust", oPC);

    // * -----------------------------------------------------------------------
    // * Item-specific processing
    // *
    // We can end this script as soon as we find something to do here.

    // BioWare's tag-based scripting:
    if ( GetModuleSwitchValue(MODULE_SWITCH_ENABLE_TAGBASED_SCRIPTS) )
    {
        SetUserDefinedItemEventNumber(X2_ITEM_EVENT_EQUIP);
        int nRet = ExecuteScriptAndReturnInt(GetUserDefinedItemEventScriptName(oItem), OBJECT_SELF);
        if ( nRet == X2_EXECUTE_SCRIPT_END )
            return;
    }
}

