// HCR 3.03.0b
/* New script for racial and armor movement toggles
   - added by CFX - 27 FEB 2005
*/

#include "x2_inc_switches"
#include "se_stopswap_inc"

void main()
{
    object oPC = GetPCItemLastUnequippedBy();
    object oItem = GetPCItemLastUnequipped();


    // * -----------------------------------------------------------------------
    // * Item-independent processing
    // *
    // To be run regardless of item-specific effects.

    // WoG-specific:
    // Allow area-specific hooks.
    ExecuteScript(GetLocalString(GetArea(oPC), "ONUNEQUIP_SCRIPT"), OBJECT_SELF);


    // HCR -- armor encumbrance:
    if ( !GetIsDM(oPC)  &&  GetBaseItemType(oItem) == BASE_ITEM_ARMOR )
    {
        SetLocalInt(oPC, "EQUIP_MODE", 2);
        ExecuteScript("hc_armor_encum", oPC);
    }

    // Sir Elric's stop-swap
    SE_StopSwap_Unequip(oPC, oItem);

    // handle changes due for weapon used vs mounted state
    // note: also handles mounted archery penalty/removal
    SetLocalObject(oPC, "UNEQUIP_ITEM", oItem);
    ExecuteScript("wog_horse_joust", oPC);

    // * -----------------------------------------------------------------------
    // * Item-specific processing
    // *
    // We can end this script as soon as we find something to do here.

    // BioWare's tag-based scripting:
    if ( GetModuleSwitchValue(MODULE_SWITCH_ENABLE_TAGBASED_SCRIPTS) )
    {
        SetUserDefinedItemEventNumber(X2_ITEM_EVENT_UNEQUIP);
        int nRet = ExecuteScriptAndReturnInt(GetUserDefinedItemEventScriptName(oItem), OBJECT_SELF);
        if ( nRet == X2_EXECUTE_SCRIPT_END )
            return;
    }

    // Former code for the boots of traveling. This can be deleted once you're
    // satisfied that the tag-based approach is working adequately.
    /*
    if ( GetTag(oItem) == "BootsofTraveling" )
    {
        effect eEffect;
        eEffect = GetFirstEffect(oPC);
        while ( GetIsEffectValid(eEffect) )
        {
            if ( GetEffectType(eEffect) == EFFECT_TYPE_MOVEMENT_SPEED_INCREASE )
                RemoveEffect(oPC, eEffect);
            eEffect = GetNextEffect(oPC);
        }
    }
    */
}

