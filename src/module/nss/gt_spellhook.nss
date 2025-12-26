// This is the area-specific spellhook for the "Descent into the Ghost Keep".
// It causes a cave-in if an explosive-type spell is cast by a creature.

#include "prc_inc_spells"

// How long it takes rocks to "settle" (i.e. self-destruct) after a cave-in.
// (There will be some variabilty to this so if someone is present, it's not
// all the rocks disappearing at once.)
const float CLEANUP_DELAY = 7200.0; // Two hours.


// Implements a cave-in, minus some visuals.
void DoCollapse(location lTarget);
// Implements the visuals of the cave-in.
// fScale multiplies the offsets used for some of the visuals.
void DoCollapseVisuals(location lTarget, float fScale=1.0);
// Spawns the rock placeable at the specified location and takes care of all
// the special attributes of the rocks.
object CreateRock(string sResRef, location lSpawn);


void main()
{
    // Abort if caster is not a creature (e.g. is a placeable).
    if ( GetObjectType(OBJECT_SELF) != OBJECT_TYPE_CREATURE )
    {
        // Exception: We have the AoE from the delayed-explosion spells call this.
        // (OK, the only such spell is delayed-blast fireball at the moment.)
        if ( GetLocalInt(OBJECT_SELF, "Delayed_spellhook") )
        {
            location lTarget = GetLocation(OBJECT_SELF);
            DoCollapseVisuals(lTarget);
            DelayCommand(0.4, DoCollapse(lTarget)); // We have under 1.0 seconds to finish before
                                                    // the spell script destroys OBJECT_SELF.
        }
        return;
    }

    location lTarget = PRCGetSpellTargetLocation();

    // Special effects happen based on the spell.
    switch ( PRCGetSpellId() )
    {
        // The explosive spells (cause a cave-in):
        case SPELL_BALL_LIGHTNING:
        case SPELL_CALL_LIGHTNING:
        case SPELL_CHAIN_LIGHTNING:
        //case SPELL_DELAYED_BLAST_FIREBALL:  // Handled at time of explosion, not casting.
        case SPELL_EARTHQUAKE:
        case SPELL_EPIC_HELLBALL:
        case SPELL_FIREBALL:
        case SPELL_GREAT_THUNDERCLAP:
        case SPELL_LIGHTNING_BOLT:
        case SPELL_SHADES_FIREBALL:
        case SPELLABILITY_AA_IMBUE_ARROW:
                DelayCommand(0.5, DoCollapse(lTarget)); // Delayed to separate this from the spell (for better feedback and no spellcraft bonus).
                // Intentionally no break here.

        // The almost-explosive spells (cause visuals, but no cave-in).
        case SPELL_BALAGARNSIRONHORN:
        case SPELL_DEAFENING_CLANG:
        case SPELL_FIRE_STORM:
        case SPELL_HORIZIKAULS_BOOM:
        case SPELL_SCINTILLATING_SPHERE:
        case SPELL_SOUND_BURST:
                DoCollapseVisuals(lTarget);
                break;
    }
}


// -----------------------------------------------------------------------------


// Implements a cave-in, minus some visuals.
void DoCollapse(location lTarget)
{
    // Feedback.
    FloatingTextStringOnCreature("The unstable ceiling comes tumbling down!", OBJECT_SELF);


    // Time to deal some damage (2d10, reflex save for half.)
    object oSaveVersus = GetArea(OBJECT_SELF); // To negate save bonuses vs. the caster.
    int nDamage;

    // Cycle through everyone in the affected area (20-foot radius).
    object oTarget = GetFirstObjectInShape(SHAPE_SPHERE, 6.0, lTarget);
    while ( oTarget != OBJECT_INVALID )
    {
        // Calculate damage.
        // DC 18 is based on original tournament PCs saving at about 12. To this
        // was added a guesstimate of a "typical" PC's saving throw modifier at
        // the levels this quest is aimed at -- a low-high average save of
        // (7+3)/2 == 5, plus an ability modifier of 1. Not precise, but close?
        nDamage = PRCGetReflexAdjustedDamage(d10(2), oTarget, 18, SAVING_THROW_TYPE_TRAP, oSaveVersus);
        ApplyEffectToObject(DURATION_TYPE_INSTANT,
                            EffectDamage(nDamage, DAMAGE_TYPE_BLUDGEONING),
                            oTarget);
        // Update the loop.
        oTarget = GetNextObjectInShape(SHAPE_SPHERE, 6.0, lTarget);
    }


    // Spawn some rocks to serve as barriers to be bashed through,
    object oTargetArea = GetAreaFromLocation(lTarget);
    vector vTargetPos = GetPositionFromLocation(lTarget);
    float  fTargetFacing = GetFacingFromLocation(lTarget) + IntToFloat(Random(91) - 45);
    float  fCosFacing = cos(fTargetFacing);
    float  fSinFacing = sin(fTargetFacing);

    // Central boulder.
    object oRock = CreateRock("gt_boulder0", lTarget);
    // Add some rumbling noise and dust.
    AssignCommand(oRock, PlaySound("as_na_rockfallg1"));
    AssignCommand(oRock, DelayCommand(2.0, PlaySound("as_na_rockfallg1")));
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DUST_EXPLOSION), lTarget);

    // Back-right boulder. (1 unit back, 2 to the right, as caster would view it.)
    CreateRock("gt_boulder" + IntToString(d2()),
               Location(oTargetArea,
                        vTargetPos + Vector(1.0*fCosFacing + 2.0*fSinFacing,
                                           -2.0*fCosFacing + 1.0*fSinFacing,
                                            0.0),
                        fTargetFacing + 180.0 + IntToFloat(Random(61) - 30)));

    // Back-left boulder. (1 unit back, 2 to the left, as caster would view it.)
    CreateRock("gt_boulder" + IntToString(d2()),
               Location(oTargetArea,
                        vTargetPos + Vector(1.0*fCosFacing - 2.0*fSinFacing,
                                            2.0*fCosFacing + 1.0*fSinFacing,
                                            0.0),
                        fTargetFacing + 180.0 + IntToFloat(Random(61) - 30)));

    // Front-right boulder. (1 unit forwards, 2 to the right, as caster would view it.)
    CreateRock("gt_boulder" + IntToString(d2()),
               Location(oTargetArea,
                        vTargetPos + Vector(-1.0*fCosFacing + 2.0*fSinFacing,
                                            -2.0*fCosFacing - 1.0*fSinFacing,
                                             0.0),
                        fTargetFacing + IntToFloat(Random(61) - 30)));

    // Front-left boulder. (1 unit forwards, 2 to the left, as caster would view it.)
    CreateRock("gt_boulder" + IntToString(d2()),
               Location(oTargetArea,
                        vTargetPos + Vector(-1.0*fCosFacing - 2.0*fSinFacing,
                                             2.0*fCosFacing - 1.0*fSinFacing,
                                             0.0),
                        fTargetFacing + IntToFloat(Random(61) - 30)));

    // Bigger screen shake than if no rocks fall.
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SCREEN_SHAKE), lTarget);
    // More visuals.
    DelayCommand(0.5, DoCollapseVisuals(lTarget, -1.1));
}


// Implements the visuals of the cave-in.
// fScale multiplies the offsets used for some of the visuals.
void DoCollapseVisuals(location lTarget, float fScale=1.0)
{
    effect eRocks = EffectVisualEffect(VFX_COM_CHUNK_STONE_MEDIUM);
    effect eShake = EffectVisualEffect(VFX_FNF_SCREEN_BUMP);

    // Calculate some new locations near the ceiling.
    object oArea = GetAreaFromLocation(lTarget);
    vector vTarget = GetPositionFromLocation(lTarget);
    vector vHeight = Vector(0.0, 0.0, 10.0);
    vector vOffset1 = fScale * Vector(3.0, -1.8, 0.0);
    vector vOffset2 = fScale * Vector(-1.6, 4.2, 0.0);
    location lHigh1 = Location(oArea, vTarget + vHeight, 0.0);
    location lHigh2 = Location(oArea, vTarget + vOffset1 + vHeight, 0.0);
    location lHigh3 = Location(oArea, vTarget + vOffset2 + vHeight, 0.0);

    // Rocks falling from on high.
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eRocks, lHigh1);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eRocks, lHigh2);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eRocks, lHigh3);
    // Also shake the screen.
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eShake, lTarget);
}


// Spawns the rock placeable at the specified location and takes care of all
// the special attributes of the rocks.
object CreateRock(string sResRef, location lSpawn)
{
    // Create the rock.
    object oRock = CreateObject(OBJECT_TYPE_PLACEABLE, sResRef, lSpawn);

    // Greatly reduce flame weapon's assistance in cutting through the rocks.
    // (Original specs said 24 rounds to cut through, and rocks don't burn well.)
    effect eFireImmune = SupernaturalEffect(EffectDamageImmunityIncrease(DAMAGE_TYPE_FIRE, 90));
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eFireImmune, oRock);

    // Clean this up after a while.
    float fDelay = CLEANUP_DELAY + IntToFloat(Random(300)-120)/2.0;
    AssignCommand(oRock, DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectVisualEffect(VFX_IMP_DUST_EXPLOSION), oRock)));
    DestroyObject(oRock, fDelay+1.0);

    // Done.
    return oRock;
}
