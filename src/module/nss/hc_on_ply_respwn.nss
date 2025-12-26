// HCR v3.2.0 -
//::////////////////////////////////////////////////////////////////////////////
//:: FileName:  HC_On_Ply_Respwn
//::////////////////////////////////////////////////////////////////////////////
/*
     This goes in OnPlayerRespawn in Module Properties Events. It checks to see
    if the player has a god, and if so whether or not he feels like listening to
    them. As is now, they can pray as often as they want, with a 3% chance. (May
    set time limit or bad effect for annoying your God later). To go to normal
    respawn just comment out the section as noted below.
*/
//::////////////////////////////////////////////////////////////////////////////
#include "HC_Inc"
#include "HC_Inc_On_Respwn"
//#include "HC_Inc_RemEff"
#include "HC_Inc_RezPen"

#include "x2_inc_switches"

// added by Nocturne to reset boots of travel effect
#include "wog_speed_inc"
#include "wog_horse_inc"

// Re-applies effects that should not be lost upon death.
void RestoreSpecialEffects(object oRespawner);

//::////////////////////////////////////////////////////////////////////////////
void main()
{
    if (!preEvent())
        return;

    object oMod = GetModule();
    object oTarget = OBJECT_INVALID;
    object oRespawner = GetLastRespawnButtonPresser();
    string sID = (GetName(oRespawner) + GetPCPlayerName(oRespawner));

    AssignCommand(oRespawner, ActionDropHorse("hc_on_ply_respwn"));

    // check for custom respawn script
    string sCustomScript = GetLocalString(GetArea(oRespawner), "CUSTOM_RESPAWN_SCRIPT");
    if ( sCustomScript != "" )
    {
        // Scripts override default behavior by either raising the respawner or
        // returning X2_EXECUTE_SCRIPT_END (a.k.a. TRUE). (Yes, there is an
        // older script that raises without returning a value.)
        int bOverridden = ExecuteScriptAndReturnInt(sCustomScript, OBJECT_SELF);
        if ( !GetIsDead(oRespawner) ) // script ran successfully
        {
            // a few things we manage here anyway
            RestoreSpecialEffects(oRespawner);
            return;
        }
        else if ( bOverridden ) // Note: X2_EXECUTE_SCRIPT_CONTINUE is FALSE.
            // Respawning was blocked for some reason. Do nothing more.
            return;
    }

    // Determine where to respawn.
    switch ( GetLocalInt(oRespawner, "ResPointInt") )
    {
        case 0: oTarget = GetWaypointByTag("NW_DEATH_TEMPLE");        break;
        case 1: oTarget = GetWaypointByTag("NW_PelorRespawn");        break;
        case 2: oTarget = GetWaypointByTag("NW_PholtusRespawn");      break;
        case 3: oTarget = GetWaypointByTag("NW_RaoRespawn");          break;
        case 4: oTarget = GetWaypointByTag("NW_CuthbertRespawn");     break;
        case 5: oTarget = GetWaypointByTag("NW_RuskisRespawn");       break;
        case 6: oTarget = GetWaypointByTag("WAYPOINTMayheinePortal"); break;
        case 7: oTarget = GetWaypointByTag("WP_HommletRespawn");      break;
        case 8: oTarget = GetWaypointByTag("WP_UrnstRespawn");        break;
        case 9: oTarget = GetWaypointByTag("WP_SextantRecall");       break;
        case 10: oTarget = GetWaypointByTag("EE_NulbRespawn");        break;
        case 11: oTarget = GetWaypointByTag("WP_Tritherion_Resp");    break;
        case 12: oTarget = GetWaypointByTag("WP_ElvenTempleRespawn");    break;
        case 13: oTarget = GetWaypointByTag("WP_HeirRespawnCrit");    break;
        default: oTarget = GetWaypointByTag("NW_DEATH_TEMPLE"); // Just in case.
    }

    // Go to the respawn location (after being revived).
    DelayCommand(0.1, AssignCommand(oRespawner, ClearAllActions()));
    DelayCommand(0.2, AssignCommand(oRespawner, JumpToObject(oTarget)));
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), oRespawner);

    // Bring the player back to life and remove any lingering effects.
    int nHeal = GetMaxHitPoints(oRespawner);
    effect eHeal = EffectHeal(nHeal);
    effect eRez  = EffectResurrection();
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eRez,  oRespawner);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eHeal, oRespawner);

    // new: from wog_effect_inc
    RemoveBadEffects(oRespawner);

    // Restore the effects that should be maintained.
    RestoreSpecialEffects(oRespawner);

    // invoke optioanl death kit feature
    SetLocalInt(oRespawner, "noc_deathkit_dead", FALSE);
    ExecuteScript("noc_deathkit", oRespawner);

    // nocturne: clear rest timer so they can rest immediately
    string sRestTimer = GetPlayerID(oRespawner) + "RestTimer";
    DeleteLocalFloat(oMod, sRestTimer);

    // Jump to death location, if enabled.
    if ( GetLocalInt(oMod, "LIMBO") )
    {
        location lLoc = HCRGetPersistentLocation(oMod, "DIED_HERE" + sID);
        AssignCommand(oRespawner, JumpToLocation(lLoc));
    }
    // Apply HCR rez penalty, if enabled.
    if ( HCRGetPersistentInt(oMod, "REZPEN" + sID) )
    {
        DelayCommand(2.0, hcRezPenalty(oRespawner));
        HCRDeletePersistentInt(oMod, "REZPEN" + sID);
    }

    // Clean up their player corpse token if one exists.
    if (GetLocalInt(oMod, "LOOTSYSTEM"))
    {
        object oPCT = GetLocalObject(oMod, "PlayerCorpse" + sID);
        if (GetIsObjectValid(oPCT))
            DestroyObject(oPCT);
    }

    // XP penalty
    int nHD = GetHitDice(oRespawner);
    int nPenalty = 50 * nHD;
    // * You can not lose a level with this respawning
    int nMin = ((nHD * (nHD - 1)) / 2) * 1000;
    int nNewXP = GetXP(oRespawner) - nPenalty;
    if ( nNewXP < nMin )
       nNewXP = nMin;
    SetXP(oRespawner, nNewXP);
    DelayCommand(4.0, FloatingTextStrRefOnCreature(58299, oRespawner, FALSE)); // "XP Loss"

    // Gold penalty
    int nGoldToTake = FloatToInt(0.10 * GetGold(oRespawner));
    // * a cap of 50 000gp taken from you
    if (nGoldToTake > 50000)
        nGoldToTake = 50000;
    AssignCommand(oRespawner, TakeGoldFromCreature(nGoldToTake, oRespawner, TRUE));
    DelayCommand(4.8, FloatingTextStrRefOnCreature(58300, oRespawner, FALSE)); // "GP Loss"

    postEvent();
}
//::////////////////////////////////////////////////////////////////////////////

// Re-applies effects that should not be lost upon death.
void RestoreSpecialEffects(object oRespawner)
{
    object oMod = GetModule();

    // added by Nocturne
    if ( GetLocalInt(oMod, "SDEATHSYSTEM") )
        // set PC's player state as alive
        SPS(oRespawner, PWS_PLAYER_STATE_ALIVE);

    // Re-apply racial and armor encumbrance, if they are in effect.
    if ( GetLocalInt(oMod, "ARMORENCUMBER") )
        HC_EffectArmorEncumbrance(oRespawner);
    if ( GetLocalInt(oMod, "RACIALMOVEMENT") )
        HC_SetRacialMovementRate(oRespawner);

    // reapply boots of travel
    ApplyBootEffect(oRespawner, FALSE);
}

