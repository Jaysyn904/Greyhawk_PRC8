// Include script for HCR item activation.


// hcr3
// added heal ability token code.
// took out hello conversation.
// sr6.0
// added code to not check for npcs on healkit code.

// sr5.4
// added code to use stackable potions use scure at end of tag name.
// example "PotionOfCLWscure".
// sr5
//Hardcore DMTool Composite
//Archaegeo 2002 June 24
// hc_on_act_item

//(Individual credits in other scripts)

// Modified 8/17/2002 by Edward Beck (0100010)
// Added support for food,drink, and water canteen items for use with HTF system.

// Modified 8/22/2009 by The Krit
// Major clean-up and re-organization.


// ****************************************************************************
// Leftover documentation apparently from the helper items. The first part is
// still somewhat valid, but the script names referenced no longer are.
// ****************************************************************************

// ** This script goes in the OnItemActivation event of your Module
// ** Properties.  It checks to see if the item used is a DM Helper
// ** And if so, and the user isnt a DM, destroys it, otherwise it
// ** Starts the DM Helper working.  "jth_dmwand" contains the actual
// ** code that controls the Helpers effects.  If you update anything
// ** in it, you must recompile the calling dmw_<name> script to make
// ** the change take effect.

// ****************************************************************************
// Some leftover documentation that appears no no longer applicable to this
// file. Since I would have to hunt down where they apply now, I'll just
// leave it here.
// ****************************************************************************

// 27 June - Modified to support player raise deads.

// Include files, first is for the DM Helper, second for Recall stones if you
// use them, and third is the hc_inc file for all hc constants

// Modified 7/9/2002 by Brandon Mathis
// Added if cleric is 17th level or higher, and the player has enough
// gold, the cleric will cast true ressurection.
// Changed: Raise dead now cost 50*Cleric Level + 500 per PhB.
// Ressurection cost 70*cleric level + 500 per phb.
// True Ressurection cost 90*Cleric Level + 5000 per PhB.

// ****************************************************************************
// That's it for the stray documentation.
// ****************************************************************************


#include "hc_inc"
#include "hc_text_activate"


// -------------  Item identification  -------------


// Checks to see if sTag is the tag of a DM helper item.
int GetIsDMHelper(string sTag);
int GetIsDMHelper(string sTag)
{
    return sTag == "HCRHelper"  ||  sTag == "HCRHelpwand"  ||
           sTag == "DMsHelper"  ||  sTag == "WandOfFX";
}

// Checks to see if sTag is the tag of an HCR item whose tag does not start
// with "hc_" and that is not a DM helper item.
// (Does not include DMFI items.)
int GetIsOtherHCRItem(string sTag);
int GetIsOtherHCRItem(string sTag)
{
    return sTag == "EmoteWand"     ||  sTag == "PlayerCorpse"        ||
           sTag == "searchtool"    ||  sTag == "TrackerTool"         ||
           sTag == "thievesTools"  ||  sTag == "thievesToolsMaster"  ||
           FindSubString(sTag, "scure") >= 0     ||
           FindSubString(sTag, "PotionOf") >= 0;
}


// -------------  Specific activations  -------------


// Handles the activation of the paladin's badge of courage.
void HCActivate_BadgeOfCourage(object oUser);
void HCActivate_BadgeOfCourage(object oUser)
{
    location lTarget = GetLocation(oUser);
    effect eVis = EffectVisualEffect(VFX_IMP_GOOD_HELP);
    effect eSaveBoost = EffectSavingThrowIncrease(SAVING_THROW_WILL, 4, SAVING_THROW_TYPE_FEAR);

    // Visual effect on the paladin.
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eVis, oUser);

    object oTarget = GetFirstObjectInShape(SHAPE_SPHERE, 3.0, lTarget);
    while ( oTarget != OBJECT_INVALID )
    {
        // Only affect friends.
        if ( oTarget != oUser  &&  GetIsFriend(oTarget, oUser) )
        {
            // Morale boost.
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eSaveBoost, oTarget, RoundsToSeconds(d6(2)));
            if ( GetIsPC(oTarget) )
                SendMessageToPC(oTarget, IMBUECOURAGE);
        }
        // Update the loop.
        oTarget = GetNextObjectInShape(SHAPE_SPHERE, 3.0, lTarget);
    }
}


// -------------  Generic activaton  -------------


// Handles the activation of DM helpers.
void HCActivate_Helpers(object oItem, object oUser);
void HCActivate_Helpers(object oItem, object oUser)
{
    string sConversation = "";
    string sTag = GetTag(oItem);


    // These items can only be used by DMs and player DMs.
    if ( !GetIsDM(oUser)  &&  !GetIsDMPossessed(oUser)  &&
         GetPCPlayerName(oUser) != HCRGetPersistentString(GetModule(), "PLAYERDM") )
    {
        // Inform the player, destroy the item, and abort.
        SendMessageToPC(oUser, NOMORTAL);
        DestroyObject(oItem);
        return;
    }

    // DMs helper.
    if ( sTag == "DMsHelper" )
    {
        SetLocalObject(oUser, "dmwandtarget", GetItemActivatedTarget());
        SetLocalLocation(oUser, "dmwandloc", GetItemActivatedTargetLocation());
        AssignCommand(oUser, ActionStartConversation(oUser, "dmwand", TRUE, FALSE));
    }

    // FX wand
    else if ( sTag == "WandOfFX" )
    {
        SetLocalObject(oUser, "FXWandTarget", GetItemActivatedTarget());
        SetLocalLocation(oUser, "FXWandLoc", GetItemActivatedTargetLocation());
        AssignCommand(oUser, ActionStartConversation(oUser, "fxwand", TRUE, FALSE));
    }

    // HCR helper
    else if ( sTag == "HCRHelper"  ||  sTag == "HCRHelpwand" )
    {
        SetLocalObject(oUser, "HCRHtarget", GetItemActivatedTarget());
        SetLocalLocation(oUser, "HCRHloc", GetItemActivatedTargetLocation());
        AssignCommand(oUser, ActionStartConversation(oUser, "hcrhconv", TRUE, FALSE));
   }
}


// Handles the activation of items whose tag begins with "hc_".
// This would be all HCR-specific items, but that would break
// backwards compatibility. :(
void HCActivate_Item(object oItem, object oUser);
void HCActivate_Item(object oItem, object oUser)
{
    string sTag = GetTag(oItem);

    // First are the items that do not require local variables to be set
    // before executing their script.

    // Detect evil (paladin)
    if ( sTag == "hc_paladinsymb" )
    {
        if ( 0 < GetLevelByClass(CLASS_TYPE_PALADIN, oUser) )
            ExecuteScript("hc_pal_detevil",oUser);
    }

    // Badge of courage (paladin level 2+)
    else if ( sTag == "hc_palbadgecour" )
    {
        if ( 2 < GetLevelByClass(CLASS_TYPE_PALADIN, oUser) )
            HCActivate_BadgeOfCourage(oUser);
        else
            SendMessageToPC(oUser, NOINSPIRE);
    }

    // Next are the items that do require local variables to be set before
    // executing their script.
    // I do not know why they do not use GetItemActivated() and GetItemActivatedTarget().

    // Grenade items (except oil).
    else if ( sTag == "hc_acidflask"  ||  sTag == "hc_alchfire"  ||
              sTag == "hc_holywater"  ||  sTag == "hc_tangle"    ||
              sTag == "hc_thunder" )
    {
        SetLocalObject(oUser, "GRENADE", oItem);
        SetLocalObject(oUser, "GRENADETARGET", GetItemActivatedTarget());
        ExecuteScript("hc_grenade", oUser);
    }

    else
    {
        // The rest of the scripts use these same local variables.
        SetLocalObject(oUser, "ITEM", oItem);
        SetLocalObject(oUser, "OTHER", GetItemActivatedTarget());

        // Healer's kit
        // With thanks to Andalus for taking the time to make.
        if ( sTag == "hc_healkit"  ||  sTag == "HC_HEAL_NODROP" )
            ExecuteScript("hc_act_healkit", oUser);

        // Skinning knife
        else if ( sTag == "hc_skinning" )
            ExecuteScript("hc_act_skinning", oUser);

        // Flask of oil
        else if ( sTag == "hc_oilflask" )
            ExecuteScript("hc_act_oilflask", oUser);

        // Unhandled item? Should not happen, but might as well be tidy.
        else
        {
            DeleteLocalObject(oUser, "ITEM");
            DeleteLocalObject(oUser, "OTHER");
        }
    }
}


// Handles the activation of HCR items whose tag does not begin with "hc_",
// other than the DM helper items.
// Such items need to be supported in order to maintain backwards-compatibility.
void HCActivate_OtherItem(object oItem, object oUser);
void HCActivate_OtherItem(object oItem, object oUser)
{
    string sTag = GetTag(oItem);

    // First are the items that do not require local variables to be set
    // before executing their script.

    // Emote wand
    if ( sTag == "EmoteWand" )
        AssignCommand(oUser, ActionStartConversation(oUser, "emotewand", TRUE, FALSE));

    // Tacker tool (ranger).
    else if ( sTag == "TrackerTool" )
    {
        if ( 0 < GetLevelByClass(CLASS_TYPE_RANGER, oUser) )
        {
            if ( GetLocalInt(GetModule(), "DIRTRACK") )
                ExecuteScript("hc_track_start", oUser);
            if ( GetLocalInt(GetModule(), "PLACETRACK") )
                ExecuteScript("hc_track_start2", oUser);
        }
    }


    // Next are the items that do require local variables to be set before
    // executing their script.
    // I do not know why they do not use GetTag(), GetItemActivated(), and
    // GetItemActivatedTarget().


    // Player corpses.
    else if ( sTag == "PlayerCorpse" )
    {
        SetLocalObject(oUser, "CLERIC", GetItemActivatedTarget());
        SetLocalObject(oUser, "DEADMAN", GetLocalObject(oItem, "Owner"));
        SetLocalObject(oUser, "ITEM", oItem);
        ExecuteScript("hc_act_pct", oUser);
    }

    else
    {
        // The rest of the scripts use these local variables.
        SetLocalObject(oUser, "ITEM", oItem);
        SetLocalObject(oUser, "OTHER", GetItemActivatedTarget());

        // Active trap searching, gets rid of auto-take 20 problem.
        if ( sTag == "searchtool" )
            ExecuteScript("hc_act_search", oUser);

        // Thieves' tools
        else if ( sTag == "thievesTools"  ||  sTag == "thievesToolsMaster" )
        {
            SetLocalString(oUser, "TAG", sTag);
            ExecuteScript("hc_act_thieftool", oUser);
        }

        // Stackable cures
        else if ( FindSubString(sTag, "scure") >= 0 )
        {
            SetLocalObject(oUser, "OTHER", oUser);
            SetLocalString(oUser, "TAG", sTag);
            ExecuteScript("hc_act_potion", oUser);
        }

        // Other potions.
        else if ( FindSubString(sTag, "PotionOf") >= 0 )
        {
            if ( sTag == "PotionOfHEL" )
                SetLocalObject(oUser, "OTHER", oUser);
            SetLocalString(oUser, "TAG", sTag);
            ExecuteScript("hc_act_potion", oUser);
        }

        // Unhandled item? Should not happen, but might as well be tidy.
        else
        {
            DeleteLocalObject(oUser, "ITEM");
            DeleteLocalObject(oUser, "OTHER");
        }
    }
}


// -------------  Legacy  -------------
// PLACEHOLDERS

int preEvent()
{
    return 1;
}

void postEvent()
{
    return;
}
