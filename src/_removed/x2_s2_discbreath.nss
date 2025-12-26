//::///////////////////////////////////////////////
//:: Breath Weapon for Dragon Disciple Class
//:: x2_s2_discbreath
//:: Copyright (c) 2003 Bioware Corp.
//:://////////////////////////////////////////////
/*
  Damage type is Fire or by RDD variant
  Damage die is d10 or by damage type
  Save is Reflex
  Save DC depends on damage type
  Shape is cone, 30' == 10m

  Level      Fire damage  Fire save
  ---------------------------------
  3          2d10         19
  7          4d10         19
  10         6d10         19

  after 10:
   damage: 6d10  + 1d10 per 3 levels after 10
   save DC: increases by 1 every 4 levels after 10
*/
//:://////////////////////////////////////////////
//:: Created By: Georg Zoeller
//:: Created On: June, 17, 2003
//:://////////////////////////////////////////////
//:: Modified By: The Krit
//:: Modified On: January 7, 2017
//:: Modified to accommodate RDD variants.
//:://////////////////////////////////////////////


#include "nw_i0_spells"
#include "tk_rdd_include"


const float CONE_SIZE = 10.0;


// Determines the type of breath to use (acid, cold, fire, electric).
// Returns a DAMAGE_TYPE_* constant.
int GetBreathType(object oDragon);
// Calculates the damage to inflict on each target, before saves.
int GetDamage(int nLevel, int nType);
// Determines how many dice to roll for damage.
int GetNumberOfDice(int nLevel);
// Calculates the DC for the save.
int GetDC(int nLevel, int nType);
// The breath DC can be modified if the disciple's ethos no longer matches the
// dragon type.
int BeathDCAdjustment(object oDragon);
// Calculates the target location. This can differ from the intrinsic spell
// target location when self-targeting is used.
location GetAdjustedTargetLocation(object oCaster);
// Selects an appropriate area of effect visual and shows it.
void ApplyAreaVisual(location lTarget, int nType);
// Selects an appropriate impact visual effect.
int GetImpactVisualIndex(int nType);
// Converts a DAMAGE_TYPE_* constant to the corresponding SAVING_THROW_TYPE_*.
int DamageTypeToSaveType(int nDamageType);

// Adds a vector to a location.
location LocationOffset(location lSource, float fDirection, float fDistance);
// Shorthand for applying a fire-and-forget visual to a location.
void FireAndForgetLocation(int nVFX, location lTarget);
// Applies several copies of a fire-and-forget visual around a location.
void FireAndForgetScatter(int nVFX, location lTarget, float fRadius, int nCount = 60);
// Shorthand for applying a duration visual to a location.
void VisualAtLocation(int nVFX, location lTarget, float fDuration = 1.0);
// Uses a persistent area of effect visual without the normal effects.
void VisualAOEAtLocation(int nAreaEffectID, location lTarget, float fDuration = 1.0);


void main()
{
    object oDragon = OBJECT_SELF;
    int nLevel = GetLevelByClass(CLASS_TYPE_DRAGON_DISCIPLE, oDragon);
    int nType = GetBreathType(oDragon);
    int nDamage = GetDamage(nLevel, nType);
    int nSaveDC = GetDC(nLevel, nType) + BeathDCAdjustment(oDragon);
    int nSaveType = DamageTypeToSaveType(nType);
    int nSpellID = GetSpellId();
    location lFinalTarget = GetAdjustedTargetLocation(oDragon);
    effect eImpactVFX = EffectVisualEffect(GetImpactVisualIndex(nType));
    int nObjectFilter = OBJECT_TYPE_CREATURE | OBJECT_TYPE_DOOR  | OBJECT_TYPE_PLACEABLE;

    // Snazzy visuals.
    ApplyAreaVisual(lFinalTarget, nType);

    //Get first target in spell area
    object oTarget = GetFirstObjectInShape(SHAPE_SPELLCONE, CONE_SIZE, lFinalTarget, TRUE, nObjectFilter);
    while ( OBJECT_INVALID != oTarget )
    {
        if ( oTarget != oDragon  &&  !GetIsReactionTypeFriendly(oTarget, oDragon) )
        {
            //Fire cast spell at event for the specified target
            SignalEvent(oTarget, EventSpellCastAt(oDragon, nSpellID));
            //Determine effect delay
            float fDelay = GetDistanceBetween(oDragon, oTarget)/20;
            //Adjust the damage based on the Reflex Save, Evasion and Improved Evasion.
            int nPersonalDamage = PRCGetReflexAdjustedDamage(nDamage, oTarget, nSaveDC, nSaveType, oDragon);
            if ( nPersonalDamage > 0 )
            {
                //Set Damage and VFX
                effect eBreath = EffectDamage(nPersonalDamage, nType);
                //Apply the VFX impact and effects
                DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT, eImpactVFX, oTarget));
                DelayCommand(fDelay, ApplyEffectToObject(DURATION_TYPE_INSTANT, eBreath, oTarget));
             }
        }
        //Get next target in spell area
        oTarget = GetNextObjectInShape(SHAPE_SPELLCONE, CONE_SIZE, lFinalTarget, TRUE, nObjectFilter);
    }
}


// Determines the type of breath to use (acid, cold, fire, electric).
// Returns a DAMAGE_TYPE_* constant.
int GetBreathType(object oDragon)
{
    // Check for a variant breath.
    int nCode = RDD_GetVariantCode(oDragon);
    if ( nCode > 0 ) {
        int nDamageType = RDD_GetBreath(nCode);
        if ( nDamageType > 0 )
            return nDamageType;
        // The variant is set but not the damage type. That means choose randomly.
        switch ( d4() ) {
            case 1: return DAMAGE_TYPE_ACID;
            case 2: return DAMAGE_TYPE_COLD;
            case 3: return DAMAGE_TYPE_FIRE;
            case 4: return DAMAGE_TYPE_ELECTRICAL;
        }
    }

    // Default backup case.
    return DAMAGE_TYPE_FIRE;
}

// Calculates the damage to inflict on each target, before saves.
int GetDamage(int nLevel, int nType)
{
    int nNumDice = GetNumberOfDice(nLevel);

    // The type determines which dice get rolled.
    switch ( nType ) {
        case DAMAGE_TYPE_ACID:       return d8(nNumDice);
        case DAMAGE_TYPE_COLD:       return d10(nNumDice);
        case DAMAGE_TYPE_ELECTRICAL: return d12(nNumDice);
        case DAMAGE_TYPE_FIRE:       return d10(nNumDice);
    }
    // This should not be reached, but better safe than sorry.
    return d10(nNumDice);  // BioWare default.
}

// Determines how many dice to roll for damage.
int GetNumberOfDice(int nLevel)
{
    if ( nLevel < 7 )
        return 2;
    else if ( nLevel < 10 )
        return 4;
    else
        return 6 + ((nLevel - 10)/3);
}


// Calculates the DC for the save.
int GetDC(int nLevel, int nType)
{
    int nDC = 19;  // BioWare default

    // Epic progression.
    if ( nLevel > 10 )
        nDC += (nLevel - 10)/4;

    // The type affects the DC.
    switch ( nType ) {
        case DAMAGE_TYPE_ACID:       nDC += 3; break;
        case DAMAGE_TYPE_ELECTRICAL: nDC -= 3; break;
    }

    return nDC;
}


// The breath DC can be modified if the disciple's ethos no longer matches the
// dragon type.
int BeathDCAdjustment(object oDragon)
{
    int nModifier = 0;
    int nCode = RDD_GetVariantCode(oDragon);

    if ( nCode > 0 ) {
        if ( GetAlignmentGoodEvil(oDragon) != RDD_GetGoodEvil(nCode) )
            nModifier -= 2;
        if ( GetAlignmentLawChaos(oDragon) != RDD_GetLawChaos(nCode) )
            nModifier -= 2;
    }

    return nModifier;
}


// Calculates the target location. This can differ from the intrinsic spell
// target location when self-targeting is used.
location GetAdjustedTargetLocation(object oCaster)
{
    // Typically we use the official spell target location.
    location lFinalTarget = GetSpellTargetLocation();
    if ( GetPositionFromLocation(lFinalTarget) == GetPosition(oCaster) )
    {
        // Since the target and origin are the same, we haveto determine the
        // direction of the spell from the facing of the caster (which is more
        // intuitive than defaulting to East everytime). To use that direction,
        // we select a location in front of the caster.
        lFinalTarget = LocationOffset(lFinalTarget, GetFacing(oCaster), CONE_SIZE/2.0);
    }

    return lFinalTarget;
}

// Selects an appropriate area of effect visual and shows it.
void ApplyAreaVisual(location lTarget, int nType)
{
    // Pick the visual.
    switch ( nType ) {
        case DAMAGE_TYPE_ACID:
                VisualAOEAtLocation(AOE_PER_FOGACID, lTarget);
                FireAndForgetScatter(VFX_IMP_ACID_L, lTarget, CONE_SIZE/2.5);
                break;
        case DAMAGE_TYPE_COLD:
                VisualAtLocation(1781, lTarget);  // CEPVFX_AOE_FOG_COLD
                FireAndForgetScatter(821, lTarget, CONE_SIZE/2.5);  // PRCVFX_IMP_SPELLFAIL_FLAME
                break;
        case DAMAGE_TYPE_ELECTRICAL:
                FireAndForgetLocation(VFX_FNF_ELECTRIC_EXPLOSION, lTarget);
                break;
        case DAMAGE_TYPE_FIRE:
                FireAndForgetLocation(494, lTarget);   // VFX_FNF_DRAGBREATHGROUND
                break;
        default:
                // This should not be reached, but no harm in being cautious.
                FireAndForgetLocation(494, lTarget);   // BioWare default.
    }
}

// Selects an appropriate impact visual effect.
int GetImpactVisualIndex(int nType)
{
    switch ( nType ) {
        case DAMAGE_TYPE_ACID:       return VFX_FNF_GAS_EXPLOSION_ACID;
        case DAMAGE_TYPE_COLD:       return 1810;  // CEPVFX_FNF_GAS_EXPLOSION_COLD;
        case DAMAGE_TYPE_ELECTRICAL: return VFX_IMP_LIGHTNING_S;
        case DAMAGE_TYPE_FIRE:       return VFX_IMP_FLAME_M;
    }

    // This should not be reached, but better safe than sorry.
    return VFX_IMP_FLAME_M;  // BioWare default.
}

// Converts a DAMAGE_TYPE_* constant to the corresponding SAVING_THROW_TYPE_*.
int DamageTypeToSaveType(int nDamageType)
{
    // This includes more damage types than we currently need in case someone
    // decides to expand the possibilities later.
    switch ( nDamageType ) {
        case DAMAGE_TYPE_ACID:       return SAVING_THROW_TYPE_ACID;
        case DAMAGE_TYPE_COLD:       return SAVING_THROW_TYPE_COLD;
        case DAMAGE_TYPE_DIVINE:     return SAVING_THROW_TYPE_DIVINE;
        case DAMAGE_TYPE_ELECTRICAL: return SAVING_THROW_TYPE_ELECTRICITY;
        case DAMAGE_TYPE_FIRE:       return SAVING_THROW_TYPE_FIRE;
        case DAMAGE_TYPE_NEGATIVE:   return SAVING_THROW_TYPE_NEGATIVE;
        case DAMAGE_TYPE_POSITIVE:   return SAVING_THROW_TYPE_POSITIVE;
        case DAMAGE_TYPE_SONIC:      return SAVING_THROW_TYPE_SONIC;
    }
    // There are no special saving throw types for bludgeoning, piercing,
    // slashing, or magical damage.
    return SAVING_THROW_TYPE_NONE;
}

// Adds a vector to a location.
location LocationOffset(location lSource, float fDirection, float fDistance)
{
    return Location(GetAreaFromLocation(lSource),
                    GetPositionFromLocation(lSource) + fDistance*AngleToVector(fDirection),
                    GetFacingFromLocation(lSource));
}

// Shorthand for applying a fire-and-forget visual to a location.
void FireAndForgetLocation(int nVFX, location lTarget)
{
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(nVFX), lTarget);
}

// Applies several copies of a fire-and-forget visual around a location.
void FireAndForgetScatter(int nVFX, location lTarget, float fRadius, int nCount = 60)
{
    effect eVisual = EffectVisualEffect(nVFX);

    while ( nCount-- > 0 ) {
        // Choose a random location in the circle.
        float fAngle = IntToFloat(Random(360));
        float fDistance = IntToFloat(Random(FloatToInt(fRadius * 1000.0)) + 1) / 1000.0;
        location lApplyAt = LocationOffset(lTarget, fAngle, fDistance);

        // Fire the visual (delayed to de-synchronize the visuals).
        float fDelay = fDistance / fRadius;
        DelayCommand(fDelay, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVisual, lApplyAt));
    }
}

// Shorthand for applying a duration visual to a location.
void VisualAtLocation(int nVFX, location lTarget, float fDuration = 1.0)
{
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, EffectVisualEffect(nVFX), lTarget, fDuration);
}

// Uses a persistent area of effect visual without the normal effects.
void VisualAOEAtLocation(int nAreaEffectID, location lTarget, float fDuration = 1.0)
{
    effect eVisual = EffectAreaOfEffect(nAreaEffectID, "****", "****", "****");
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eVisual, lTarget, fDuration);
}

