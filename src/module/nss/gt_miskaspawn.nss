// OnEnter script for Miska and cronies to spawn and look for PCs with the RoSP.
// All spawn points in High Quarter.

#include "nw_i0_generic"
#include "x0_i0_partywide"


void main()
{
    object oSpawn, oTarget;
    effect eVFX;
    object oSelf = OBJECT_SELF;
    object oArea = OBJECT_SELF;

    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();

    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;

     ExecuteScript("anewonenter", oArea);

    // Abort if the PC does not have the item "RodofSevenPartsVII".
    if ( GetItemPossessedBy(oPC, "RodofSevenPartsVII") == OBJECT_INVALID )
        return;

     // Don't spawn the baddies twice
    if ( GetLocalInt(oArea, "MiskaSpawned")==1 )
        return;
    SetLocalInt(oArea, "MiskaSpawned", 1);

    // Spawn "Miska!"
    eVFX = EffectVisualEffect(VFX_FNF_SUMMON_MONSTER_3);
    oTarget = GetWaypointByTag("WP_Slaadi4");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "slaadblack002", GetLocation(oTarget));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    // Spawn "black slaads".
    eVFX = EffectVisualEffect(VFX_FNF_ELECTRIC_EXPLOSION);
    oTarget = GetWaypointByTag("WP_Slaadi3");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "x2_slaadblack001", GetLocation(oTarget));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    // Spawn "white slaads".
    eVFX = EffectVisualEffect(VFX_FNF_ELECTRIC_EXPLOSION);
    oTarget = GetWaypointByTag("WP_Slaadi5");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "x2_slaadwhite001", GetLocation(oTarget));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    // Spawn "gray slaads".
    eVFX = EffectVisualEffect(VFX_FNF_ELECTRIC_EXPLOSION);
    oTarget = GetWaypointByTag("WP_Slaadi2");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "nw_slaadgryboss", GetLocation(oTarget));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    // Spawn Bad Black.
    eVFX = EffectVisualEffect(VFX_FNF_ELECTRIC_EXPLOSION);
    oTarget = GetWaypointByTag("WP_Slaadi6");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "nw_slaaddthboss", GetLocation(oTarget));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    // Spawn "Reds".
    eVFX = EffectVisualEffect(VFX_FNF_ELECTRIC_EXPLOSION);
    oTarget = GetWaypointByTag("WP_Slaadi1");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "nw_slaadred", GetLocation(oTarget));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));


    // Spawn "Greens".
    eVFX = EffectVisualEffect(VFX_FNF_ELECTRIC_EXPLOSION);
    oTarget = GetWaypointByTag("WP_Slaadi7");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "nw_slaadgrn", GetLocation(oTarget));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    // Spawn "Blues".
    eVFX = EffectVisualEffect(VFX_FNF_ELECTRIC_EXPLOSION);
    oTarget = GetWaypointByTag("WP_Slaadi8");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "nw_slaadbl", GetLocation(oTarget));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

}

