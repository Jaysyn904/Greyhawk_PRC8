//::///////////////////////////////////////////////
//:: Name ee_zugg_userdef
//:://////////////////////////////////////////////
/*
    On User Defined event script for Zuggtmoy, "Old Crone" form (ToEE).
*/
//:://////////////////////////////////////////////


#include "nw_i0_generic"
#include "ee_zugg_inc"


// Does the transformation to Zugg's true form.
void DoTransformation(object oSelf, object oTarget);
// Initializes Zuggtmoy's True Form.
void InitZug2(object oZuggtmoy2, object oTarget);


void main()
{
    object oSelf  = OBJECT_SELF;
    object oTarget = OBJECT_INVALID;


    // Quick abort if we already decided to transform.
    if ( GetLocalInt(oSelf, LV_TRANSFORM_DONE) )
        return;
    // Quick abort if we were hit by the Death Orb's destruction.
    if ( GetLocalInt(oSelf, LV_END_SEQUENCE) )
        return;


    // The only three events handled -- EVENT_DAMAGED, EVENT_SPELL_CAST_AT, and
    // a custom one -- share the same code, for the most part, so we only need
    // to check GetUserDefinedEventNumber() for one detail.
    if ( GetUserDefinedEventNumber() == EVENT_DEATHORB_THREATENED )
    {
        // The orb is threatened. Do we have time to transform?
        if ( GetLocalInt(oSelf, LV_DEATHORB_STAGE) > 1 )
            // No.
            return;
        // We will transform and go after the one trying to destroy our Orb.
        oTarget = GetLocalObject(oSelf, LV_DEATHORB_CASTER);
    }

    // How healthy are we (as a percentage of maximum hit points)?
    int nHealth = 100 * GetCurrentHitPoints(oSelf) / GetMaxHitPoints(oSelf);

    if ( oTarget == OBJECT_INVALID ) // We can skip the loop through effects if we already know we will transform.
    {
        // ----------------------------------------
        // Count 10% (or more) damage for each harmful effect on us.
        effect eLoop = GetFirstEffect(oSelf);
        while ( GetIsEffectValid(eLoop) )
        {
            switch ( GetEffectType(eLoop) )
            {
                // Effects counted quadruple: (the potential problems)
                case EFFECT_TYPE_PARALYZE:
                case EFFECT_TYPE_PETRIFY:
                        nHealth -= 40;
                        break;

                // Effects counted triple: (the inconveniences)
                case EFFECT_TYPE_FRIGHTENED:
                        nHealth -= 30;
                        break;

                // Effects counted twice: (the pet peeves)
                case EFFECT_TYPE_BLINDNESS:
                case EFFECT_TYPE_DISEASE:
                case EFFECT_TYPE_NEGATIVELEVEL:
                case EFFECT_TYPE_POISON:
                        nHealth -= 20;
                        break;

                // Effects counted once: (the petty annoyances)
                case EFFECT_TYPE_ABILITY_DECREASE:
                case EFFECT_TYPE_AC_DECREASE:
                case EFFECT_TYPE_ATTACK_DECREASE:
                case EFFECT_TYPE_CONFUSED:
                case EFFECT_TYPE_CURSE:
                case EFFECT_TYPE_DAMAGE_DECREASE:
                case EFFECT_TYPE_DAZED:
                case EFFECT_TYPE_ENTANGLE:
                case EFFECT_TYPE_MOVEMENT_SPEED_DECREASE:
                case EFFECT_TYPE_SAVING_THROW_DECREASE:
                case EFFECT_TYPE_SKILL_DECREASE:
                case EFFECT_TYPE_SLOW:
                case EFFECT_TYPE_SPELL_RESISTANCE_DECREASE:
                case EFFECT_TYPE_STUNNED:
                        nHealth -= 10;

                // Negative effects not counted at all (for now):
                // (Counting everything possible adds to the overhead, and these
                // strike me as uncommon or not worth being bothered by.)
                //case EFFECT_TYPE_ARCANE_SPELL_FAILURE:
                //case EFFECT_TYPE_CHARMED:
                //case EFFECT_TYPE_DAMAGE_IMMUNITY_DECREASE:
                //case EFFECT_TYPE_DARKNESS: // Is this even a negative for a creature like Zuggs?
                //case EFFECT_TYPE_DEAF:
                //case EFFECT_TYPE_DOMINATED:
                //case EFFECT_TYPE_ENEMY_ATTACK_BONUS:
                //case EFFECT_TYPE_MISS_CHANCE:
                //case EFFECT_TYPE_SILENCE:
                //case EFFECT_TYPE_SLEEP:
                //case EFFECT_TYPE_SPELL_FAILURE:
            }
            // Update the loop.
            eLoop = GetNextEffect(oSelf);
        }//while
    }//if

    // ----------------------------------------
    // Are we annoyed enough to reveal our true form?
    // The current calculation has a single "petty annoyance" insufficient by
    // itself to trigger a transformation, while a "potential problem" almost
    // guarantees a transformation.
    if ( oTarget != OBJECT_INVALID  ||  50 + d10(4) > nHealth )
    {
        // Prevent double-firings.
        SetLocalInt(oSelf, LV_TRANSFORM_DONE, TRUE);
        // Add a small variable delay so it does not seem too mechanical.
        float fDelay = (oTarget != OBJECT_INVALID) ? 0.0 : IntToFloat(Random(10))/3.0;
        DelayCommand(fDelay, DoTransformation(oSelf, oTarget));
    }
}


// Does the transformation to Zugg's true form.
void DoTransformation(object oSelf, object oTarget)
{
    if ( oTarget != OBJECT_INVALID )
    {
        // The Death Orb was used or is being destroyed. Zuggs wants it.
        SpeakString("You are the one with the Orb!");
        DelayCommand(4.0, SpeakString("GIVE IT TO ME!"));
    }
    else
    {
        // Zuggs is not happy.
        SpeakString("Vile Spider Slime!"); // I did a little research -- Zuggs competes with Lolth and Juiblex?
        DelayCommand(4.0, SpeakString("TO FILTH WITH YOU!"));
    }

    // We need something impressive-looking to lead up to the transformation.
    ClearAllActions();
    ActionCastFakeSpellAtObject(SPELL_STORM_OF_VENGEANCE, oSelf);
    DelayCommand(4.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                        EffectVisualEffect(VFX_FNF_STORM), GetLocation(oSelf)));
    DelayCommand(5.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                        EffectVisualEffect(VFX_FNF_SUMMON_GATE), GetLocation(oSelf)));

    // The transformation.
    DelayCommand(5.0, ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectCutsceneGhost(), oSelf)); // So the spawn can occupy the same location.
    DelayCommand(5.4, ClearAllActions()); // Stop moving around!
    DelayCommand(5.5, InitZug2(CreateObject(OBJECT_TYPE_CREATURE, "ee_zuggtmoy2", GetLocation(oSelf)),
                               oTarget));
    DestroyObject(oSelf, 6.5); // It takes a second or two for the spawn to become visible.
}


// Initializes Zuggtmoy's True Form.
// Eventually, this could account for antipathy doors being beat.
// For now, it just speaks a line and starts (resumes) combat.
void InitZug2(object oZuggtmoy2, object oTarget)
{
    // Attack!
    AssignCommand(oZuggtmoy2, DelayCommand(1.0, DetermineCombatRound(oTarget)));
    AssignCommand(oZuggtmoy2, DelayCommand(2.0,
        PlayVoiceChat(oTarget == OBJECT_INVALID ? VOICE_CHAT_BATTLECRY3 : VOICE_CHAT_CHEER, oZuggtmoy2)));
}
