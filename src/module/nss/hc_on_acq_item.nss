// HCR v3.03b - Added reworked DoA Gold Encumberance - CFX

// HCR v3.2.0 - Removed old craft trap exploit code.
//::////////////////////////////////////////////////////////////////////////////
//:: FileName:  HC_On_Acq_Item
//::////////////////////////////////////////////////////////////////////////////
/*

*/
//::////////////////////////////////////////////////////////////////////////////
#include "HC_Inc"
#include "HC_Inc_On_Acq"
#include "HC_Inc_Transfer"
#include "nw_i0_plot"
#include "omw_plns"
#include "pals_main2"
#include "ppprevention"
#include "x2_inc_switches"
#include "prc_class_const"
//::////////////////////////////////////////////////////////////////////////////
#include "nw_i0_plotwizard"
void main()
{
    // Unused on WoG
    //if (!preEvent())
    //    return;

    object oAcquired	= GetModuleItemAcquired();
    object oPC 		= GetItemPossessor(oAcquired);
	
	int iSize = GetCreatureSize(oPC);

    string sTag		= GetTag(oAcquired);
	string sResref 	= GetResRef(oAcquired);

    // Needs to be before all possible aborts:
    DoPickPocketPrevention();

    // * Generic Item Script Execution Code
    // * If MODULE_SWITCH_EXECUTE_TAGBASED_SCRIPTS is set to TRUE on the module,
    // * it will execute a script that has the same name as the item's tag
    // * inside this script you can manage scripts for all events by checking against
    // * GetUserDefinedItemEventNumber(). See x2_it_example.nss
    if ( GetModuleSwitchValue(MODULE_SWITCH_ENABLE_TAGBASED_SCRIPTS) )
    {
        SetUserDefinedItemEventNumber(X2_ITEM_EVENT_ACQUIRE);
        if ( X2_EXECUTE_SCRIPT_END ==
             ExecuteScriptAndReturnInt(GetUserDefinedItemEventScriptName(oAcquired), OBJECT_SELF) )
           // Event handled by tag-based scripting.
           return;
    }

    if (sTag == "cnrGemChisel")
	{		
		if (sResref == "cnrgemchisel" && iSize > CREATURE_SIZE_MEDIUM)
		{
			SendMessageToPC(oPC, "Large creature detected.");
			DestroyObject (oAcquired);
			CreateItemOnObject("cnrgemchisel002", oPC, 1);
			return;
		}
		
		if (sResref == "cnrgemchisel002" && iSize < CREATURE_SIZE_LARGE)
		{
			SendMessageToPC(oPC, "Non-large creature detected.");
			DestroyObject (oAcquired);
			CreateItemOnObject("cnrgemchisel", oPC, 1);
			return;
		}	
	}	
	
	if (sTag == "hc_skinning")
	{		
		if (sResref == "skinningknife" && iSize > CREATURE_SIZE_MEDIUM)
		{
			SendMessageToPC(oPC, "Large creature detected.");
			DestroyObject (oAcquired);
			CreateItemOnObject("skinningblade", oPC, 1);
			return;
		}
		
		if (sResref == "skinningblade" && iSize < CREATURE_SIZE_LARGE)
		{
			SendMessageToPC(oPC, "Non-large creature detected.");
			DestroyObject (oAcquired);
			CreateItemOnObject("skinningknife", oPC, 1);
			return;
		}	
	}	

    // * Module-specific handling
    if ( sTag == "HCRHelpwand" )
    {
        if ( GetPCPlayerName(oPC) != HCRGetPersistentString(GetModule(), "PLAYERDM") )
        {
            DestroyObject(oAcquired);
            SendMessageToPC(oPC, "This may only be used by Player DMs!");
        }
    }
    else if ( sTag == "hc_lantern" )
    {
        int nBurnTime  = GetLocalInt(GetModule(), "BURNTORCH");
        int nBurnCount = GetLocalInt(oAcquired, "BURNCOUNT");
        if ( nBurnTime > 0  &&  nBurnCount == 0 )
        {
            nBurnCount = nBurnTime * FloatToInt(HoursToSeconds(1)/6.0);
            SetLocalInt(oAcquired, "BURNCOUNT", nBurnCount);
        }
    }
    
	
    // The remaining checks only apply to PCs, so let's bypass the string
    // comparisons for DMs and NPCs.
    else if ( GetIsPC(oPC) )
    {
        // This looks strange, but the GetIsPC() check is faster than the more
        // precise GetIsPlayerCharacter() and will rule out the NPCs during
        // module load, when efficiency in this script is most important.
        if ( GetIsPlayerCharacter(oPC) )
        {
            // Fix for disarming weapon exploit. (Summoned Hound Archon Sword,
            // Summoned Helmed Horror Sword, Summoned Celestial Avenger Sword,
            // Balor Sword, Balor Lord Sword, Helmed/Battle Horror Sword,
            // Celestial Avenger Sword and Tenser's Sword.)
            if ( sTag == "NW_WSWMLS013"     ||  sTag == "NW_IT_CREWSW002"  ||
                 sTag == "NW_IT_CREWGS006"  ||  sTag == "NW_IT_CREWLS006"  ||
                 sTag == "NW_IT_CREWSW001"  ||  sTag == "NW_IT_CREWBS001"  ||
                 sTag == "NW_IT_CREWGS005"  ||  sTag == "NW_IT_CREWLS005" )
            {
                DestroyObject(oAcquired);
                SendMessageToPC(oPC, "The " + GetName(oAcquired) + " mysteriously vanishes from your pack!");
            }
            // Bag of gold converts to gold.
            else if ( sTag == "bagofgold" )
            {
                int nAmtGold = GetLocalInt(oAcquired, "AmtGold");
                GiveGoldToPartyMembers(oPC, nAmtGold, TRUE);
                DestroyObject(oAcquired);
            }
            //else if ( sTag == "BrandVillainHead" )
                // The following line was added by the plot wizard, but the wizard
                // put it in a less appropriate place (the beginning of this script).
                // BTW, for a module this large, using the plot wizard may be a bad
                // idea as it gives things cryptic names. -- TK
                //PWSetMinLocalIntAndJournalForItemAcquired("p004state", "p004", 2, "BrandVillainHead", 50);

            // Spellcasters automatically ID all scrolls.
            if ( GetBaseItemType(oAcquired) == BASE_ITEM_SPELLSCROLL )
            {
                if ( GetLevelByClass(CLASS_TYPE_BARD,     oPC) > 0  ||
                     GetLevelByClass(CLASS_TYPE_CLERIC,   oPC) > 0  ||
                     GetLevelByClass(CLASS_TYPE_DRUID,    oPC) > 0  ||
                     GetLevelByClass(CLASS_TYPE_PALADIN,  oPC) > 3  ||
                     GetLevelByClass(CLASS_TYPE_RANGER,   oPC) > 3  ||
                     GetLevelByClass(CLASS_TYPE_SORCERER, oPC) > 0  ||
                     GetLevelByClass(CLASS_TYPE_WIZARD,   oPC) > 0 	||					 
					GetLevelByClass(CLASS_TYPE_ASSASSIN, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_BEGUILER, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_CELEBRANT_SHARESS, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_CULTIST_SHATTERED_PEAK, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_DREAD_NECROMANCER, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_DUSKBLADE, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_HARPER, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_HEXBLADE, oPC) > 3  ||
					GetLevelByClass(CLASS_TYPE_KNIGHT_WEAVE, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_SHADOWLORD, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_SUBLIME_CHORD, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_SUEL_ARCHANAMACH, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_WARMAGE, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_ARCHIVIST, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_BLACKGUARD, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_BLIGHTER, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_FAVOURED_SOUL, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_JUSTICEWW, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_KNIGHT_CHALICE, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_KNIGHT_MIDDLECIRCLE, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_NENTYAR_HUNTER, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_OCULAR, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_SHAMAN, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_SLAYER_OF_DOMIEL, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_SOHEI, oPC) > 3  ||
					GetLevelByClass(CLASS_TYPE_SOLDIER_OF_LIGHT, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_UR_PRIEST, oPC) > 0  ||
					GetLevelByClass(CLASS_TYPE_VASSAL, oPC) > 0)
                    // Identify the scroll for the spellcaster.
                    SetIdentified(oAcquired, TRUE);
            }

            // Check for no-drop items acquired.
            // (Might be legacy and no longer needed. -- TK)
            if ( HC_GetIsItemNoDrop(oAcquired) )
                SetItemCursedFlag(oAcquired, TRUE);

            //added for old man whistlers loot notification - cfx
            if ( GetLocalInt(GetModule(),"LOOTNOTIFY") )
                RunLootNotificationOnAcquire();
        }//if ( GetIsPlayerCharacter() )
    }//if ( GetIsPC() )

    // Unused on WoG
    //postEvent();
}
//::////////////////////////////////////////////////////////////////////////////
