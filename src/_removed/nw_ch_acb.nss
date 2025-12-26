//::///////////////////////////////////////////////
//:: Henchmen: On Spell Cast At
//:: NW_CH_ACB
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    This determines if the spell just cast at the
    target is harmful or not.
*/
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Dec 6, 2001
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Modified By: Deva Winblood
//:: Modified On: Jan 4th, 2008
//:: Added Support for Mounted Combat Feat Support
//:://////////////////////////////////////////////

#include "hench_i0_ai"
#include "x2_i0_spells"


// Wrapper for initiating combat.
void DoCombat(object oTarget = OBJECT_INVALID);
// Returns TRUE if the caller has been told how to deal with this area of effect.
int HandleAOE(int nSpell, object oCaster);


void main()
{
    if( GetLastSpellHarmful() )
    {
        if ( !GetLocalInt(GetModule(), "X3_NO_MOUNTED_COMBAT_FEAT") )
        { // set variables on target for mounted combat
            DeleteLocalInt(OBJECT_SELF, "bX3_LAST_ATTACK_PHYSICAL");
        } // set variables on target for mounted combat


        object oCaster = GetLastSpellCaster();

        // ------------------------------------------------------------------
        // If I was hurt by someone in my own faction
        // Then clear any hostile feelings I have against them
        // After all, we're all just trying to do our job here
        // if we singe some eyebrow hair, oh well.
        if ( GetFactionEqual(oCaster) )
        {
            ClearPersonalReputation(oCaster, OBJECT_SELF);
            ClearAllActions(TRUE);
            DelayCommand(1.2, ActionDoCommand(HenchDetermineCombatRound()));
        }
        // ------------------------------------------------------------------
        else
        {
            // Set this to TRUE once we've decided how to react.
            int bReacted = FALSE;

            int nSpell = GetLastSpell();
            if ( MatchAreaOfEffectSpell(nSpell) )
                bReacted = HandleAOE(nSpell, oCaster);

            else if ( GetArea(oCaster) != GetArea(OBJECT_SELF) )
                // Do not react.
                bReacted = TRUE;

            else
            {
                // Our cover's been blown.
                if ( GetActionMode(OBJECT_SELF, ACTION_MODE_STEALTH) )
                    SetActionMode(OBJECT_SELF, ACTION_MODE_STEALTH, FALSE);
            }

            // Attack, but only if we are not already fighting.
            if ( !bReacted  &&  !GetIsFighting(OBJECT_SELF) )
                DoCombat(oCaster);
        }
    }

    if ( GetSpawnInCondition(NW_FLAG_SPELL_CAST_AT_EVENT) )
        SignalEvent(OBJECT_SELF, EventUserDefined(EVENT_SPELL_CAST_AT));
}


// -----------------------------------------------------------------------------


// Wrapper for initiating combat.
void DoCombat(object oTarget = OBJECT_INVALID)
{
    if ( GetBehaviorState(NW_FLAG_BEHAVIOR_SPECIAL) )
        HenchDetermineSpecialBehavior(oTarget);
    else
        HenchDetermineCombatRound(oTarget);
}

// Returns TRUE if the caller has been told how to deal with this area of effect.
int HandleAOE(int nSpell, object oCaster)
{
    int nAI = GetBestAOEBehavior(nSpell);
    switch ( nAI )
    {
        case X2_SPELL_AOEBEHAVIOR_DISPEL_L:
        case X2_SPELL_AOEBEHAVIOR_DISPEL_N:
        case X2_SPELL_AOEBEHAVIOR_DISPEL_M:
        case X2_SPELL_AOEBEHAVIOR_DISPEL_G:
        case X2_SPELL_AOEBEHAVIOR_DISPEL_C:
                if ( GetCommandable() )
                {
                    ActionCastSpellAtLocation(nAI, GetLocation(OBJECT_SELF));
                    ActionDoCommand(SetCommandable(TRUE));
                    ActionDoCommand(DoCombat());
                    SetCommandable(FALSE);
                }
                return TRUE;

        case X2_SPELL_AOEBEHAVIOR_FLEE:
                ClearAllActions();
                if ( GetIsObjectValid(oCaster) )
                    ActionForceMoveToObject(oCaster, TRUE, 2.0);
                else
                    ActionMoveToObject(GetMaster(), TRUE, 1.1);
                ActionDoCommand(DoCombat());
                return TRUE;

        case X2_SPELL_AOEBEHAVIOR_IGNORE:
                // well ... do nothing
                return TRUE;

        case X2_SPELL_AOEBEHAVIOR_GUST:
                if ( GetCommandable() )
                {
                    ActionCastSpellAtLocation(SPELL_GUST_OF_WIND, GetLocation(OBJECT_SELF));
                    ActionDoCommand(SetCommandable(TRUE));
                    ActionDoCommand(DoCombat());
                    SetCommandable(FALSE);
                }
                return TRUE;
    }

    // If we make it to here, we do not know what to do.
    return FALSE;
}

