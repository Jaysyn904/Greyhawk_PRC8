// gt_crowndestroy.nss

// This is the script that should handle the destruction of the
// the scorpion crown, and hopefully end this quest
// Things to consider-- add an acid rain everywhere, like a Storm of Vengeance
// ....and does the thing being cursed or undroppable affect this script taking it?

#include "nw_i0_generic"
#include "x0_i0_partywide"

// The destruction of the crown.
void DestroyCrown(object oPC, object oCrown);
// The start the end battle.
void CommenceEndBattle(object oPC);
// Jubliex arrives!
void SummonDemon(object oPC);

void main()
{
    // Get the creature who triggered this event.
    object oPC = GetLastOpenedBy();
    if ( !GetIsObjectValid(oPC) )
        oPC = GetLastUsedBy();
    if ( !GetIsObjectValid(oPC) )
        {
        PrintString("gt_crowndestroy error: triggered, but we are not getting a PC here.");
        return;
        }
    object oCrown = GetItemPossessedBy(oPC, "GT_ScorpCrown");
    if ( !GetIsObjectValid(oCrown) )
        {
        FloatingTextStringOnCreature("The caustic liquids in this pool could probably destroy even a cursed artifact! Of course, who knows what sort of attention that might draw...", oPC);
        return;
        }
    // Now for the beginning.
    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 3.0));
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 3.0));
    DelayCommand(0.2,SetCommandable(FALSE,oPC));
    DelayCommand(5.8,SetCommandable(TRUE,oPC));
    AssignCommand(oPC, ActionDoCommand(DestroyCrown(oPC, oCrown)));
}

// The destruction of the crown.
void DestroyCrown(object oPC, object oCrown)
{
    // Let's tell PCs what is happening.
    string sCrown = GetName(oCrown);
    FloatingTextStringOnCreature(GetName(oPC) + " manages to plunge the dreaded artifact into the abyssal ichors!", oPC);
    DestroyObject(oCrown);
    // Give 7500 experience to all involved in this nightmare.
    GiveXPToAll(oPC, 7500);
    DelayCommand(0.5,FloatingTextStringOnCreature(sCrown + " has been destroyed!", oPC));
    DelayCommand(3.5,FloatingTextStringOnCreature("But, this use of the Abyssal Fountain has not gone unnoticed!", oPC));
    // Earthquake effect (to go with the comming KD)
    effect eShake = EffectVisualEffect(356);
    DelayCommand(6.5, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eShake, OBJECT_SELF, 3.0));
    DelayCommand(8.0, CommenceEndBattle(oPC));
}

// The start the end battle.
void CommenceEndBattle(object oPC)
{
    AssignCommand(GetModule(), SummonDemon(oPC));
    // Apply an effect--knocks PC back a bit, and on his arse.
    effect eKnockdown = SupernaturalEffect(EffectKnockdown());
    effect eDamage;
    effect eVFX = EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_ACID);
    // KD and damage all PCs in the area
    object oArea = GetArea(OBJECT_SELF);
    object oCurPC = GetFirstFactionMember(oPC, FALSE);
    while ( GetIsObjectValid(oCurPC) )
        {
        if (GetArea(oCurPC)==oArea)
            {
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eKnockdown, oCurPC, 10.0);
            // Cause damage--mostly acid.
            eDamage = EffectDamage(d20(4), DAMAGE_TYPE_ACID);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eDamage, oPC);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX   , oPC);
            }
        oCurPC = GetNextFactionMember(oPC, FALSE);
        }
    // Apply the visuals.
    eVFX = EffectVisualEffect(464);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oPC);
}

// Jubliex arrives! Just when they though they were safe....
void SummonDemon(object oPC)
{
    // Make sure this isn't somehow a double-spawn
    object oJubilex = GetNearestObjectByTag("GT_Jubilex");
    if (GetIsObjectValid(oJubilex))
        return;
    // Spawn  the big bad boss, Jubilex, "gt_jubilex".
    //effect eVFX = EffectVisualEffect(VFX_FNF_UNDEAD_DRAGON);
    location lSpawnPoint = GetLocation(GetWaypointByTag("WP_JubySpawn"));
    oJubilex = CreateObject(OBJECT_TYPE_CREATURE, "gt_jubilex", lSpawnPoint);
    DelayCommand(5.0, AssignCommand(oJubilex, DetermineCombatRound(oPC)));
    //DelayCommand(5.3, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVFX, lSpawnPoint));
}

