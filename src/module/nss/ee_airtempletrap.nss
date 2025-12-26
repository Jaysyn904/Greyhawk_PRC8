// Wise Script 07-17-10, World of Greyhawk Toee //
//
// This is one of the major scripts that is called in the Air Temple
// This portion is when PCs trigger traps by meddling with the
// braziers on the platform.  Other things can happen through placeable inter-
// action with braziers, to include the Summoning of Type I Demons.
// This script is complete more or less, though there are still some things I
// would like to figure out.-- DM Wise


#include "nw_i0_generic"


void main()
{
    // Since this script is called when PC's fiddle with stuff they shouldn't fiddle with
    // everthing will happen when a certain placeable(s) are opened.  I allow it to happen more than once,
    // so that every PC has an opportunity to do something stupid.

    object oPC = GetLastDisturbed();

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;
    // Only fire once per PC, per objects with the same tag.
    if ( GetLocalInt(oPC, GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(oPC, GetTag(OBJECT_SELF), TRUE);

    // Establish the Placeable that gets angry.
    object oCaster = GetObjectByTag("EE_AirTemple");

    //The first sign that things are going wrong-- Gust of Wind hits meddling PC
    DelayCommand(1.0, AssignCommand(oCaster, ActionCastSpellAtObject(
        SPELL_GUST_OF_WIND, oPC, METAMAGIC_ANY, TRUE, 9, PROJECTILE_PATH_TYPE_DEFAULT, TRUE)));
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(5, DAMAGE_TYPE_SONIC), oPC);
    PlaySound("as_cv_bellship1");

    //The idea here was to create a mini-tornado at everyone's location, knock them down
    //sound alarms everywhere, and then to release the Guardian
    object oPartyMember = GetFirstFactionMember(oPC);
    object oArea = GetArea(oPC);
    effect eKnockdown = SupernaturalEffect(EffectKnockdown());
    while ( oPartyMember != OBJECT_INVALID )
    {
        // Only affect party members in the immediate area.
        if ( GetArea(oPartyMember) == oArea )
        {
            ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_TORNADO), GetLocation(oPartyMember));
            DelayCommand(3.0, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eKnockdown, oPartyMember, 8.0f));
            DelayCommand(2.0 + Random(10)/10.0, AssignCommand(oPC, PlaySound("as_cv_bellship2")));

        }

        // Update the loop.
        oPartyMember = GetNextFactionMember(oPC);
    }

    //Releases the Guardian from his hiding place
    location lTarget = GetLocation(GetWaypointByTag("EE_DrelbSpawn"));
    object oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "ee_drelbguard", lTarget);
    SetIsTemporaryEnemy(oPC, oSpawn);
    AssignCommand(oSpawn, ActionAttack(oPC));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));

    // And then we roll out the Stinking Clouds to cover the area.
    // The custom heartbeat detects how long a PC is inside of it.
    // If PCs remain for longer than 10 rounds, they get sucked to Elemental Node of Air.
    effect eAOE = EffectAreaOfEffect(AOE_PER_FOGSTINK, "", "toee_stink_hb");
    effect eImpact = EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_NATURE);

    // First "casting":
    lTarget = GetLocation(GetObjectByTag("EE_Tornado2"));
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eImpact, lTarget);
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eAOE, lTarget, RoundsToSeconds(20)); // Change the duration as desired.

    // Second "casting"
    lTarget = GetLocation(GetObjectByTag("EE_Tornado4"));
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eImpact, lTarget);
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eAOE, lTarget, RoundsToSeconds(20)); // Change the duration as desired.

    // Third "casting"
    lTarget = GetLocation(GetObjectByTag("EE_Tornado3"));
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eImpact, lTarget);
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eAOE, lTarget, RoundsToSeconds(20)); // Change the duration as desired.

    // Fourth "casting"
    lTarget = GetLocation(GetObjectByTag("EE_Tornado1"));
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eImpact, lTarget);
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eAOE, lTarget, RoundsToSeconds(20)); // Change the duration as desired.

}
