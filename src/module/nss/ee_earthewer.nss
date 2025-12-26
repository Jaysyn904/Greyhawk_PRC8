// Tag-based script for the ewer in the ToEE Earthie room.


#include "x2_inc_switches"
#include "ee_earth_inc"


// Local variable names.
const string LV_BLOOD    = "EE_EARTH_BloodType";

// Causes the caller (an earth elemental sentry) to re-bury itself at the
// starting point of sentry number sSuffix.
void ReturnHome(string sSuffix);
// Give nXP experience points to all PCs in oPC's party, but only if they are in
// the same area as oPC.
void GiveXPToPartyInArea(object oPC, int nXP);


void main()
{
    int nEvent = GetUserDefinedItemEventNumber();

    // Spells might continue to their spell scripts. All other events are
    // completely handled by this script.
    if ( nEvent != X2_ITEM_EVENT_SPELLCAST_AT )
        SetExecutedScriptReturnValue();

    // We are only interested in activation.
    if ( nEvent != X2_ITEM_EVENT_ACTIVATE )
        return;

    // Define the parameters.
    object oItem = GetItemActivated();
    object oTarget = GetItemActivatedTarget();
    location lTarget = GetItemActivatedTargetLocation();
    object oActivator = GetItemActivator();

    // -------------------------------------------------------------------------
    // Remember:
    // OBJECT_SELF will refer to the module.
    // The item activated is oItem, the activator is oActivator, the target
    // object is oTarget, and the taget location is lTarget.
    // If oTarget is not OBJECT_INVALID, then lTarget is oTarget's location.
    // If oTarget is OBJECT_INVALID, then the player clicked on the ground.

    string sBlood = GetLocalString(oItem, LV_BLOOD);

    // Select the visuals to use.
    int nBeamVFX   = 1582;  // visual: HGVFX_PROJ_TRIO_ELEC
    int nImpactVFX = 1738;  // visual: GAOVFX_IMP_NEGATIVE_ENERGY_CYAN
    if ( sBlood == "R" )
    {
        nBeamVFX   = 1583;  // visual: HGVFX_PROJ_TRIO_EVIL
        nImpactVFX = 1742;  // visual: GAOVFX_IMP_NEGATIVE_ENERGY_RED
    }
    else if ( sBlood == "G" )
    {
        nBeamVFX   = 1588;  // visual: HGVFX_PROJ_TRIO_NATURE
        nImpactVFX = 1739;  // visual: GAOVFX_IMP_NEGATIVE_ENERGY_GREEN
    }
    else if ( sBlood == "Y" )
    {
        nBeamVFX   = 1584;  // visual: HGVFX_PROJ_TRIO_FIRE
        nImpactVFX = 1740;  // visual: GAOVFX_IMP_NEGATIVE_ENERGY_YELLOW
    }

    // Textual feedback.
    if ( oTarget != OBJECT_INVALID )
        FloatingTextStringOnCreature("You douse " + GetName(oTarget), oActivator, FALSE);
    else
    {
        // We will need an object (temporarily) for the visual effects.
        oTarget = CreateObject(OBJECT_TYPE_PLACEABLE, "x0_plc_bomb", lTarget, FALSE, "TEMP_TARGET");
        DestroyObject(oTarget, 1.0);
    }
    // Visual effects.
    AssignCommand(oActivator, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(nBeamVFX), oTarget));
    DelayCommand(GetDistanceBetween(oActivator, oTarget)/30.0,
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(nImpactVFX), oTarget));

    // Reset the ewer.
    SetName(oItem, "");
    SetDescription(oItem, "");
    itemproperty ipRemove = GetFirstItemProperty(oItem);
    while ( GetIsItemPropertyValid(ipRemove) )
    {
        RemoveItemProperty(oItem, ipRemove);
        ipRemove = GetNextItemProperty(oItem);
    }
    DeleteLocalString(oItem, LV_BLOOD);


    // Nothing else real happens unless an earth elemental is targeted with red blood.
    string sTag = GetTag(oTarget);
    if ( GetObjectType(oTarget) != OBJECT_TYPE_CREATURE )
        return;
    else if ( GetStringLeft(sTag, 8) != EARTH_TAG_BASE )
    {
        // I suppose other creatures might say something after being doused with internal fluids.
        PlayVoiceChat(VOICE_CHAT_PAIN2, oTarget);
        DelayCommand(1.0, PlayVoiceChat(VOICE_CHAT_CUSS, oTarget));
        return;
    }
    else if ( sBlood != "R" )
        return;
    // I suppose we should also avoid re-appeasing the same elemental.
    else if ( STATE_APPEASED == GetLocalInt(oTarget, LV_STATE) )
        return;

    // Elementals return to where they had come.
    Thaw(oTarget);
    AssignCommand(oTarget, ReturnHome(GetStringRight(sTag, 1)));
    // Backup: let's make sure they really disappear.
    DestroyObject(oTarget, 30.0);
    // Appeased until the next reset (do not clear LV_ELEMENTAL on the spawn spot here).
    SetLocalInt(oTarget, LV_STATE, STATE_APPEASED);
    // Reward the PC and party.
    GiveXPToPartyInArea(oActivator, EARTH_EWER_XP);
}


// Causes the caller (an earth elemental sentry) to re-bury itself at the
// starting point of sentry number sSuffix.
void ReturnHome(string sSuffix)
{
    object oSelf = OBJECT_SELF;
    object oSpawnSpot = GetNearestObjectByTag("EE_EarthSpawn" + sSuffix, oSelf);
    location lSpot = GetLocation(oSpawnSpot);

    // Break anything in the action queue.
    SetCommandable(TRUE, oSelf);
    ClearAllActions(TRUE);

    // Return home.
    ActionWait(0.8);
    ActionMoveToObject(oSpawnSpot, FALSE, 0.0);

    // Dig back under ground (visual effects).
    ActionDoCommand(ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(1771), lSpot));  // 1771: CEPVFX_AOE_FOG_DUST
    ActionWait(1.0);
    ActionDoCommand(ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_CHUNK_STONE_MEDIUM), lSpot));
    ActionDoCommand(AssignCommand(GetModule(), DelayCommand(1.0,
                    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(1772), lSpot))));// 1772: CEPVFX_AOE_WALL_DUST
    // EffectDisappear() requires a commandable creature.
    ActionDoCommand(SetCommandable(TRUE, oSelf));
    ActionDoCommand(ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDisappear(), oSelf));

    // Do not interrupt the above.
    SetPlotFlag(oSelf, TRUE);
    SetCommandable(FALSE, oSelf);
}


// Give nXP experience points to all PCs in oPC's party, but only if they are in
// the same area as oPC.
void GiveXPToPartyInArea(object oPC, int nXP)
{
    object oArea = GetArea(oPC);

    // Loop through the party.
    object oParty = GetFirstFactionMember(oPC);
    while ( oParty != OBJECT_INVALID )
    {
        // Give out XP?
        if ( GetArea(oParty) == oArea )
            GiveXPToCreature(oParty, nXP);
        // Update the loop.
        oParty = GetNextFactionMember(oPC);
    }
}

