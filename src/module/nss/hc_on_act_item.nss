// Make sure potions work right. That part was way messed up.


// Module OnActivateItem event handler.


// HCR 3.03b added support for Old Man Whistlers Loot Notification - cfx

// sr 5.4.1
// added DMFI support for enhance DM support.

// Modified 8/22/2009 by The Krit
// Major clean-up and re-organization.


#include "hc_inc_on_act"
#include "omw_plns"
#include "udk_include"
#include "x2_inc_switches"


// Creates a placeable from the supplied ResRef at the item activation's
// target location, unless that location is in an area that has a local
// integer with the name sBlockFlag set. (Setting sBlockFlag to "" disables
// the local variable check.)
// If fLifeSpan is positive, the placeable will self-destruct after that
// many seconds.
void SpawnPlaceable(string sResRef, string sBlockFlag = "", float fLifeSpan=0.0);


void main()
{
    object oItem = GetItemActivated();
    object oUser = GetItemActivator();
    string sItemTag = GetTag(oItem);
    // Other variables that might be useful in the future:
    //object oTarget = GetItemActivatedTarget();
    //location lTarget = GetItemActivatedTargetLocation();


    // Provide a module-specific abort.
    // Why HCR is calling the module and not the other way around is beyond me.
    if ( !preEvent() )
        return;


    // ------------------------------------------------------------------------
    // BioWare's tag-based scripting support.
    // ------------------------------------------------------------------------
    // Tag-based scripts should check for the item event number by calling
    // GetUserDefinedItemEventNumber(). See x2_it_example.nss for an example.
    if ( GetModuleSwitchValue(MODULE_SWITCH_ENABLE_TAGBASED_SCRIPTS) )
    {
        SetUserDefinedItemEventNumber(X2_ITEM_EVENT_ACTIVATE);
        int nRet = ExecuteScriptAndReturnInt(GetUserDefinedItemEventScriptName(oItem), OBJECT_SELF);
        if ( nRet == X2_EXECUTE_SCRIPT_END )
           return;
    }
    // Not a tag-based script. Fall down to custom handling.


    // ------------------------------------------------------------------------
    // Module-specific handling
    // ------------------------------------------------------------------------
    // This should be one long if-else-if chain.

    // Book of summons
    if ( "bookofsummons" == sItemTag )
        AssignCommand(oUser, ActionStartConversation(oUser, "summonsconvo", TRUE, FALSE));
    // Libram of necromancy.
    if ( "libramofnecroman" == sItemTag )
        AssignCommand(oUser, ActionStartConversation(oUser, "libramnecro", TRUE, FALSE));

    // Portal scrolls -- create a portal to the indicated temple.
    else if ( "scrolloffharlang" == sItemTag )
        SpawnPlaceable("portaltofharlang",   "NO_PORTALS");
    else if ( "ScrollofPelor" == sItemTag )
        SpawnPlaceable("blueprint",          "NO_PORTALS");
    else if ( "ScrollofPholtus" == sItemTag )
        SpawnPlaceable("portaltotempl001",   "NO_PORTALS");
    else if ( "ScrollofRao" == sItemTag )
        SpawnPlaceable("portaltotempl002",   "NO_PORTALS");
    else if ( "ScrollofSafety" == sItemTag )
        SpawnPlaceable("PortalToBorderkeep", "NO_PORTALS");
    else if ( "ScrollofStCuthbert" == sItemTag )
        SpawnPlaceable("portaltosacredte",   "NO_PORTALS");
    else if ( "EE_AdventGuildScroll" == sItemTag )
        SpawnPlaceable("wog_adventport",   "NO_PORTALS");
    else if ( "EE_ChaosCard" == sItemTag )
        SpawnPlaceable("wog_erythnulport",   "NO_PORTALS");
    else if ( "GruumshPortal" == sItemTag )
        SpawnPlaceable("wog_gruumshport",   "NO_PORTALS");
    else if ( "GT_PelorScroll" == sItemTag )
        SpawnPlaceable("wog_pelorport",   "NO_PORTALS");

    // Canteen -- special handling for the desert.
    else if ( "WaterCanteen" == sItemTag )
        ExecuteScript("desert_act_item", OBJECT_SELF);

    // ------------------------------------------------------------------------
    // Package-specific handling
    // ------------------------------------------------------------------------
    // This should continue the long if-else-if chain.

    // HCR items.
    else if ( "hc_" == GetStringLowerCase(GetStringLeft(sItemTag, 3)) )
        HCActivate_Item(oItem, oUser);

    // Some other HCR items that for some reason do not fit the "hc_" naming scheme.
    else if ( GetIsDMHelper(sItemTag) )
        HCActivate_Helpers(oItem, oUser);
    else if ( GetIsOtherHCRItem(sItemTag) )
        HCActivate_OtherItem(oItem, oUser);

    // DMFI support
    else if ( "dmfi_" == GetStringLeft(sItemTag, 5)  ||
              "hlslang_" == GetStringLeft(sItemTag, 8) )
        ExecuteScript("dmfi_activate", oUser);

    // Old man whistler's loot notification - cfx
    else if ( PLNS_TOGGLE_ITEM == GetStringLeft(sItemTag, GetStringLength(PLNS_TOGGLE_ITEM)) )
        PLNSToggleLootNotificationOnActivateItem(oUser, oItem);

    // Universal dye kit.
    else if ( "UDK" == GetStringLeft(sItemTag, 3) )
        EnableDyeKitMenu();

    // ------------------------------------------------------------------------
    // Default handling.
    // ------------------------------------------------------------------------

    else
    {
        SetLocalObject(oUser, "OTHER", GetItemActivatedTarget());
        SetLocalObject(oUser, "ITEM", oItem);
        SetLocalString(oUser, "TAG", sItemTag);
        ExecuteScript("hc_act_others", oUser);
    }

    // ------------------------------------------------------------------------
    // End of the long if-else-if chain.
    // ------------------------------------------------------------------------

    // Provide a module-specific cleanup.
    // Why HCR is calling the module and not the other way around is beyond me.
    postEvent();
}


// -----------------------------------------------------------------------------
// * Support functions
// -----------------------------------------------------------------------------


// Creates a placeable from the supplied ResRef at the item activation's
// target location, unless that location is in an area that has a local
// integer with the name sBlockFlag set. (Setting sBlockFlag to "" disables
// the local variable check.)
// If fLifeSpan is positive, the placeable will self-destruct after that
// many seconds.
void SpawnPlaceable(string sResRef, string sBlockFlag = "", float fLifeSpan=0.0)
{
    location lTarget = GetItemActivatedTargetLocation();

    // See if the placeable is forbidden.
    if ( sBlockFlag != ""  &&  GetLocalInt(GetAreaFromLocation(lTarget), sBlockFlag) )
    {
        // Creation is blocked; activation goes "POOF!"
        SendMessageToPC(GetItemActivator(),
            "The " + GetName(GetItemActivated()) + " fails to function.");
        ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
            EffectVisualEffect(VFX_IMP_MAGIC_PROTECTION), lTarget);
    }
    else
    {
        // Create the placeable, and...
        object oSpawn = CreateObject(OBJECT_TYPE_PLACEABLE, sResRef, lTarget);
        // ... schedule its destruction if requested.
        if ( fLifeSpan > 0.0 )
            DestroyObject(oSpawn, fLifeSpan);
    }
}

