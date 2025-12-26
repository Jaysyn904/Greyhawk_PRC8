#include "hench_i0_heal"
#include "hench_i0_spells"
#include "hench_i0_ai"
#include "hench_i0_act"
#include "prc_inc_racial"

// Threshold challange rating for buff spells
const float PAUSANIAS_CHALLENGE_THRESHOLD = -2.0;
const float PAUSANIAS_FAMILIAR_THRESHOLD = 2.0;
const float PAUSANIAS_DISTANCE_THRESHOLD = 5.0;


// The former AI main routine, wrapped up nice and pretty so it can return
// FALSE if it decides to abort without doing anything.
int oldmain();
int oldmain()
{
    object oSelf = OBJECT_SELF;

    object oIntruder = GetLocalObject(oSelf, "AIIntruderObj");
    int bForce = GetLocalInt(oSelf, "AIIntruderForce");

    int curIntrudeCount = GetLocalInt(oSelf, "AIIntruder") + 1;
    SetLocalInt(oSelf, "AIIntruder", curIntrudeCount);

    // destroy self if pseudo summons and master dead / not valid
    if ( GetLocalInt(oSelf, sHenchPseudoSummon) )
    {
        object oMaster = GetMaster();
        if ( oMaster == OBJECT_INVALID  ||  GetIsDead(oMaster) )
        {
            DestroyObject(oSelf, 0.1);
            ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, EffectVisualEffect(VFX_IMP_UNSUMMON), GetLocation(oSelf));
            return FALSE;
        }
    }

//    Jug_Debug(GetName(oSelf) + " starting det combat int = " + GetName(oIntruder) + " action " + IntToString(GetCurrentAction()));

    int iHP = GetPercentageHPLoss(oSelf);
    int iCheckHealing = iHP < 50;

    SetLocalInt(oSelf, HENCH_HEAL_SELF_STATE, iCheckHealing ? HENCH_HEAL_SELF_CANT : HENCH_HEAL_SELF_WAIT);

    int nCurAction = GetCurrentAction();

    // ----------------------------------------------------------------------------------------
    // Oct 06/2003 - Georg Zoeller,
    // Fix for ActionRandomWalk blocking the action queue under certain circumstances
    // ----------------------------------------------------------------------------------------
    if (nCurAction == ACTION_RANDOMWALK)
    {
        ClearAllActions();
    }

    // Auldar: Don't want anything to disturb the Taunt attempt.
    if(GetAssociateState(NW_ASC_IS_BUSY) || GetAssociateState(NW_ASC_MODE_DYING) || nCurAction == ACTION_TAUNT || nCurAction == ACTION_HEAL || nCurAction == ACTION_ANIMALEMPATHY)
    {
        DeleteLocalInt(oSelf, "AIIntruder");
        return FALSE;
    }
    // MODIFIED FEBRUARY 13 2003
    // The associate will not engage in battle if in Stand Ground mode unless
    // he takes damage
    if(GetAssociateState(NW_ASC_MODE_STAND_GROUND) && !GetIsObjectValid(GetLastHostileActor()))
    {
        DeleteLocalInt(oSelf, "AIIntruder");
        return FALSE;
    }

    int iEffectsOnSelf = 0;

    effect eCheck = GetFirstEffect(oSelf);
    while (GetIsEffectValid(eCheck))
    {
        switch(GetEffectType(eCheck))
        {
    // Pausanias: sanity check for various effects
        case EFFECT_TYPE_PARALYZE:
        case EFFECT_TYPE_STUNNED:
        case EFFECT_TYPE_FRIGHTENED:
        case EFFECT_TYPE_SLEEP:
        case EFFECT_TYPE_PETRIFY:
        case EFFECT_TYPE_TURNED:
        // TODO handle daze - can walk away
        case EFFECT_TYPE_DAZED:
            DeleteLocalInt(oSelf, "AIIntruder");
            DeleteLocalObject(oSelf, "LastTarget");
            return FALSE;
        case EFFECT_TYPE_ETHEREAL:
            iEffectsOnSelf |= HENCH_HAS_ETHEREAL_EFFECT;
            break;
        case EFFECT_TYPE_CONCEALMENT:
            iEffectsOnSelf |= HENCH_HAS_CONCEALMENT_EFFECT;
            break;
        case EFFECT_TYPE_INVISIBILITY:
        case EFFECT_TYPE_IMPROVEDINVISIBILITY:
            iEffectsOnSelf |= HENCH_HAS_INVISIBILITY_EFFECT;
            break;
        case EFFECT_TYPE_SANCTUARY:
            iEffectsOnSelf |= HENCH_HAS_SANTUARY_EFFECT;
            break;
        case EFFECT_TYPE_CONFUSED:
            iEffectsOnSelf |= HENCH_HAS_CONFUSED_EFFECT;
            break;
        case EFFECT_TYPE_CHARMED:
            iEffectsOnSelf |= HENCH_HAS_CHARMED_EFFECT;
            break;
        case EFFECT_TYPE_POLYMORPH:
            iEffectsOnSelf |= HENCH_HAS_POLYMORPH_EFFECT;
            break;
        case EFFECT_TYPE_HASTE:
            iEffectsOnSelf |= HENCH_HAS_HASTE_EFFECT;
            break;
        case EFFECT_TYPE_TIMESTOP:
            iEffectsOnSelf |= HENCH_HAS_TIMESTOP_EFFECT;
            break;
        }
        eCheck = GetNextEffect(oSelf);
    }

    // Finish casting your spells if you've started.
    if ((nCurAction == ACTION_CASTSPELL) || (nCurAction == ACTION_ITEMCASTSPELL))
    {
        // cancel if target has died
        object oLastSpellTarget = GetLocalObject(oSelf, sLastSpellTargetObject);
        if (GetIsObjectValid(oLastSpellTarget) &&
            (GetCurrentHitPoints(oLastSpellTarget) > HENCH_BLEED_NEGHPS))
        {
            return FALSE;
        }
    }

    // reset action queue
    if (nCurAction != ACTION_INVALID)
    {
        ClearAllActions();
    }

    object oMaster = GetMaster();
    object oRealMaster = GetRealMaster();
    int iAmMonster = GetIsEnemy(GetFirstPC());
    int iHaveMaster = !iAmMonster && GetIsObjectValid(oMaster);

    int iAmHenchman,iAmFamiliar,iAmCompanion;
    if (iHaveMaster)
    {
        int nAssocType = GetAssociateType(oSelf);
        iAmHenchman = nAssocType == ASSOCIATE_TYPE_HENCHMAN;
        iAmFamiliar = nAssocType == ASSOCIATE_TYPE_FAMILIAR;
        iAmCompanion = nAssocType == ASSOCIATE_TYPE_ANIMALCOMPANION;
    }

    // special code for Helmed Horror in Host Tower level 4
    if (GetTag(oSelf) == "2Q6_HelmHorror")
    {
        oIntruder = GetNearestObjectByTag("2q6_sanctumgolem");
        if (!GetIsObjectValid(oIntruder))
        {
            ClearAllActions();
            DestroyObject(oSelf);
            return FALSE;
        }
        ActionAttack(oIntruder);
        return TRUE;
    }

    if (!iAmMonster)
    {
        HenchGetDefSettings();
    }

    object oClosestSeen;
    object oClosestHeard;
    object oClosestNonActive;
    object oClosestSummoned;

    int curCount = 1;
    while (TRUE)
    {
        oClosestSeen = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY,
                            oSelf, curCount, CREATURE_TYPE_PERCEPTION, PERCEPTION_SEEN,
                            CREATURE_TYPE_IS_ALIVE, TRUE);
        if (!GetIsObjectValid(oClosestSeen))
        {
            break;
        }
        if (GetPlotFlag(oClosestSeen))
        {
            // ignore plot creatures
        }
        else if (GetLocalInt(oClosestSeen,"RunningAway") || GetIsDisabled(oClosestSeen))
        {
            if (!GetIsObjectValid(oClosestNonActive))
            {
                oClosestNonActive = oClosestSeen;
            }
        }
        else if (GetAbilityScore(oSelf, ABILITY_INTELLIGENCE) > 9 && !GetIsObjectValid(oClosestSummoned) &&
            GetAssociateType(oClosestSeen) != ASSOCIATE_TYPE_HENCHMAN &&
            GetAssociateType(oClosestSeen) != ASSOCIATE_TYPE_NONE)
        {
            oClosestSummoned = oClosestSeen;
        }
        // never consider dying henchman
        else if (!GetAssociateState(NW_ASC_MODE_DYING, oClosestSeen))
        {
            break;
        }
        curCount++;
    }

    curCount = 1;
    while (TRUE)
    {
        oClosestHeard = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY,
                            oSelf, curCount, CREATURE_TYPE_PERCEPTION, PERCEPTION_HEARD_AND_NOT_SEEN,
                            CREATURE_TYPE_IS_ALIVE, TRUE);
        if (!GetIsObjectValid(oClosestHeard))
        {
            break;
        }
        if (GetPlotFlag(oClosestHeard))
        {
            // ignore plot creatures
        }
        else if (GetLocalInt(oClosestHeard, "RunningAway") || GetIsDisabled(oClosestHeard))
        {
            if (!GetIsObjectValid(oClosestNonActive))
            {
                oClosestNonActive = oClosestHeard;
            }
        }
        // never consider dying henchman
        else if (!GetAssociateState(NW_ASC_MODE_DYING, oClosestHeard))
        {
            break;
        }
        curCount++;
    }
    // find dying creatures to finish off
    if (iAmMonster && !GetIsObjectValid(oClosestNonActive))
    {
        curCount = 1;
        while (1)
        {
            oClosestNonActive = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, oSelf,
                curCount, CREATURE_TYPE_IS_ALIVE, FALSE);
            if (!GetIsObjectValid(oClosestNonActive))
            {
                break;
            }
            if (GetPlotFlag(oClosestNonActive))
            {
                // ignore plot creatures
            }
            else if (GetDistanceToObject(oClosestNonActive) >= 30.0)
            {
                oClosestNonActive = OBJECT_INVALID;
                break;
            }
            if (GetCurrentHitPoints(oClosestNonActive) > HENCH_BLEED_NEGHPS)
            {
                break;
            }
            curCount++;
        }
    }
    object oClosestSeenOrHeard;
    if (GetIsObjectValid(oClosestSummoned))
    {
        oClosestSeenOrHeard = oClosestSummoned;
    }
    else if (GetIsObjectValid(oClosestSeen))
    {
        oClosestSeenOrHeard = oClosestSeen;
    }
    else if (GetIsObjectValid(oClosestHeard))
    {
        oClosestSeenOrHeard = oClosestHeard;
    }
    else
    {
        oClosestSeenOrHeard = oClosestNonActive;
    }

    object oFriend = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND,
                        oSelf, 1, CREATURE_TYPE_PERCEPTION, PERCEPTION_SEEN,
                        CREATURE_TYPE_IS_ALIVE, TRUE);

    float fDistance = GetDistanceToObject(oClosestSeenOrHeard);
    int iMeleeAttackers = fDistance <= 5.0;

    if (iEffectsOnSelf & HENCH_HAS_TIMESTOP_EFFECT)
    {
        // no one can attack while in time stop
        iMeleeAttackers = FALSE;
    }
    else if (oClosestSeenOrHeard == oClosestNonActive)
    {
        // no one can attack if non active
        iMeleeAttackers = FALSE;
    }
        // this is the first target, use
    object oLastTarget = GetLocalObject(oSelf, "LastTarget");

    if (GetAbilityScore(oSelf, ABILITY_INTELLIGENCE) < 7)
    {
        oLastTarget = OBJECT_INVALID;
    }
    object oNotHeardOrSeen = OBJECT_INVALID;

    if(!GetIsObjectValid(oLastTarget) ||
        (GetIsDead(oLastTarget) && (GetCurrentHitPoints(oLastTarget) <= HENCH_BLEED_NEGHPS)) ||
        !GetIsEnemy(oLastTarget) ||
        GetLocalInt(oLastTarget,"RunningAway") ||
        GetAssociateState(NW_ASC_MODE_DYING, oLastTarget) ||
        GetPlotFlag(oLastTarget))
    {
        oLastTarget = OBJECT_INVALID;
    }
    else if (!GetObjectSeen(oLastTarget) && !GetObjectHeard(oLastTarget))
    {
        oLastTarget = OBJECT_INVALID;
    }
    else if (GetHasAnyEffect3(EFFECT_TYPE_PARALYZE, EFFECT_TYPE_FRIGHTENED, EFFECT_TYPE_SLEEP, oLastTarget) ||
        PRCGetHasEffect(EFFECT_TYPE_PETRIFY, oLastTarget))
    {
        oLastTarget = OBJECT_INVALID;
    }
    else if (GetArea(oSelf) != GetArea(oLastTarget) || GetLocalInt(oLastTarget,"RunningAway"))
    {
        oLastTarget = OBJECT_INVALID;
    }

    object oSaveLastTarget = oLastTarget;

    if (GetIsObjectValid(oLastTarget) && !GetObjectSeen(oLastTarget) && !LineOfSightObject(oSelf, oLastTarget))
    {
        oLastTarget = OBJECT_INVALID;
    }

    if(!GetIsObjectValid(oIntruder) ||
        GetIsDead(oIntruder) ||
        GetLocalInt(oIntruder,"RunningAway") ||
        GetAssociateState(NW_ASC_MODE_DYING, oIntruder) ||
        GetPlotFlag(oIntruder))
    {
        oIntruder = OBJECT_INVALID;
    }
    else if (!GetObjectSeen(oIntruder) && !GetObjectHeard(oIntruder))
    {
    // don't know where intruder is
        oNotHeardOrSeen = oIntruder;
        oIntruder = OBJECT_INVALID;
    }
    else if (GetArea(oSelf) != GetArea(oIntruder))
    {
        oIntruder = OBJECT_INVALID;
    }
    if (!bForce)
    {
        oIntruder = OBJECT_INVALID;
    }

    if (iHaveMaster)
    {
           // TODO more checks for allies
        if ((GetMaster(oIntruder) == oMaster) || (GetMaster(oIntruder) == oRealMaster))
        {
            oIntruder = OBJECT_INVALID;
        }
    }

    if (((d2() == 1) && (iEffectsOnSelf & HENCH_HAS_CONFUSED_EFFECT)) ||
        (iEffectsOnSelf & HENCH_HAS_CHARMED_EFFECT))
    {
        if (!GetIsObjectValid(oFriend))
        {
            // just do nothing for this case
            DeleteLocalObject(oSelf, "LastTarget");
            return FALSE;
        }
        oIntruder = oFriend;
        oLastTarget = OBJECT_INVALID;
    }
    else if (iHaveMaster && oIntruder == oRealMaster)
    {
        if (GetHenchmanOptions(HENCH_HENAI_NOATTACK) & HENCH_HENAI_NOATTACK)
        {
            oIntruder = OBJECT_INVALID;
        }
    }

    // Get all enemies within 40 meters and store them in an array.
    // Auldar: Lets try 25 meters. 40 causes monsters to go too far past the PC
    // Tony K changed - this used to not use seen or heard, used all
    // enemies within a set radius (25)
    if(iAmMonster && !iMeleeAttackers &&
        (GetMonsterOptions(HENCH_MONAI_DISTRIB) & HENCH_MONAI_DISTRIB)
        && !GetIsObjectValid(oIntruder) && !GetIsObjectValid(oLastTarget) &&
        GetIsObjectValid(oClosestSeenOrHeard))
    {
        object oNextTarget;
        int perceptionType;
        if (GetIsObjectValid(oClosestSeen))
        {
            oNextTarget = oClosestSeen;
            perceptionType = PERCEPTION_SEEN;
        }
        else
        {
            oNextTarget = oClosestHeard;
            perceptionType = PERCEPTION_HEARD_AND_NOT_SEEN;
        }
        int iNth = 0;
        int iLoop = 1;
        while (GetIsObjectValid(oNextTarget) && GetDistanceToObject(oNextTarget) < 25.)
        {
            ++iLoop;
            if (!GetLocalInt(oNextTarget,"RunningAway") && !GetAssociateState(NW_ASC_MODE_DYING, oNextTarget))
            {
                ++iNth;
                if (Random(iNth) == 0)
                {
                    oIntruder = oNextTarget;
                }
            }
            oNextTarget = GetNearestCreature(CREATURE_TYPE_REPUTATION,
                            REPUTATION_TYPE_ENEMY, oSelf, iLoop,
                            CREATURE_TYPE_PERCEPTION, perceptionType,
                            CREATURE_TYPE_IS_ALIVE, TRUE);
        }
    }

        // Determine the best target
    if (!GetIsObjectValid(oIntruder))
    {
        if (GetIsObjectValid(oLastTarget) && GetDistanceToObject(oLastTarget) <= 5.0)
        {
            if (GetObjectSeen(oLastTarget))
            {
                oIntruder = oLastTarget;
            }
            else if (GetIsObjectValid(oClosestSeen) && GetDistanceToObject(oClosestSeen) <= 5.0)
            {
                oIntruder = oClosestSeen;
            }
            else if (GetIsObjectValid(oClosestSummoned) && GetDistanceToObject(oClosestSummoned) <= 5.0)
            {
                oIntruder = oClosestSummoned;
            }
            else
            {
                oIntruder = oLastTarget;
            }
        }
        else if (GetIsObjectValid(oClosestSeen) && GetDistanceToObject(oClosestSeen) <= 5.0)
        {
            oIntruder = oClosestSeen;
        }
        else if (GetIsObjectValid(oClosestSummoned) && GetDistanceToObject(oClosestSummoned) <= 5.0)
        {
            oIntruder = oClosestSummoned;
        }
        else if (GetIsObjectValid(oClosestHeard) && GetDistanceToObject(oClosestHeard) <= 5.0)
        {
            oIntruder = oClosestHeard;
        }
        else if (GetIsObjectValid(oLastTarget))
        {
            if (GetObjectSeen(oLastTarget))
            {
                oIntruder = oLastTarget;
            }
            else if (GetIsObjectValid(oClosestSeen))
            {
                oIntruder = oClosestSeen;
            }
            else if (GetIsObjectValid(oClosestSummoned))
            {
                oIntruder = oClosestSummoned;
            }
            else
            {
                oIntruder = oLastTarget;
            }
        }
        else if (GetIsObjectValid(oClosestSeen))
        {
            oIntruder = oClosestSeen;
        }
        else if (GetIsObjectValid(oClosestSummoned))
        {
            oIntruder = oClosestSummoned;
        }
        else if (GetIsObjectValid(oClosestHeard))
        {
            oIntruder = oClosestHeard;
        }
        else if (GetIsObjectValid(oClosestNonActive))
        {
            oIntruder = oClosestNonActive;
        }
    }

    object oIntruderSeen;
    if (!GetObjectSeen(oIntruder))
    {
        if (!GetIsObjectValid(oClosestSeen) && GetObjectSeen(oClosestNonActive))
        {
            oIntruderSeen = oClosestNonActive;
        }
        else
        {
            oIntruderSeen = oClosestSeen;
        }
    }
    else
    {
        oIntruderSeen = oIntruder;
    }

    // Auldar: If we are still in Search mode when we start to attack the enemy, stop searching.
    if (GetIsObjectValid(oIntruderSeen) && GetActionMode(oSelf, ACTION_MODE_DETECT))
    {
        SetActionMode(oSelf, ACTION_MODE_DETECT, FALSE);
    }

    if (iAmMonster)
    {
        // reset scout mode (no wandering enable pursue to open doors)
        SetLocalInt(oSelf,"ScoutMode", 0);
    }

    int iSummonHelp = TRUE;
    if (GetLocalInt(oSelf, sHenchDontSummon))
        iSummonHelp = FALSE;
    int iUseMagic = GetLocalInt(oSelf, "X2_L_STOPCASTING") != 10;

    if (iHaveMaster && !GetIsObjectValid(oIntruder) && !GetIsObjectValid(oNotHeardOrSeen))
    {
//        Jug_Debug(GetName(oSelf) + " checking heal count " + IntToString(GetLocalInt(oSelf, henchHealCountStr)));
        if (GetLocalInt(oSelf, henchHealCountStr))
        {
            ExecuteScript("hench_o0_heal", oSelf);
            return TRUE;
        }
        if (GetLocalInt(oSelf, henchBuffCountStr))
        {
            ExecuteScript("hench_o0_enhanc", oSelf);
            return TRUE;
        }
        if(HenchBashDoorCheck(oIntruder, iEffectsOnSelf & HENCH_HAS_POLYMORPH_EFFECT))
        {
            DeleteLocalInt(oSelf, "AIIntruder");
            return TRUE; // Not aborting; we are bashing a door.
        }
    }

    // The following tweaks are implemented via Pausanias' dialog mods.
    int nClass = HenchDetermineClassToUse();
    // Herbivores should escape
   // special combat calls
    if(GetBehaviorState(NW_FLAG_BEHAVIOR_HERBIVORE) || nClass == CLASS_TYPE_COMMONER)
    {
        HenchTalentHide(iEffectsOnSelf, nGlobalMeleeAttackers);
        if (HenchTalentFlee(oIntruder)) return TRUE;
    }
    if (GetCombatCondition(X0_COMBAT_FLAG_COWARDLY)
        && SpecialTacticsCowardly(oClosestSeenOrHeard))
    {
        return TRUE;
    }
        //This check is to see if the master is being attacked and in need of help
    if(GetAssociateState(NW_ASC_HAVE_MASTER))
    {
        if(GetAssociateState(NW_ASC_MODE_DEFEND_MASTER))
        {
            oIntruder = GetLastHostileActor(oRealMaster);
            if(!GetIsObjectValid(oIntruder))
            {
                oIntruder = GetGoingToBeAttackedBy(oRealMaster);
                if(!GetIsObjectValid(oIntruder))
                {
                    oIntruder = GetLastHostileActor();
                    if(!GetIsObjectValid(oIntruder))
                    {
                        if (GetAssociateState(NW_ASC_USE_RANGED_WEAPON))
                        {
                            if (fDistance > 20.)
                            {
                                DeleteLocalObject(oSelf, "LastTarget");
                                return FALSE;
                            }
                        }
                        else if (fDistance > 7.0)
                        {
                            DeleteLocalObject(oSelf, "LastTarget");
                            return FALSE;
                        }
                    }
                    else if(!GetIsEnemy(oIntruder))
                    {
                        oIntruder = OBJECT_INVALID;
                    }
                    else
                    {
                        bForce = TRUE;
                    }
                }
                else
                {
                    bForce = TRUE;
                }
            }
            else
            {
                bForce = TRUE;
            }
        }
    }

    // NEXT: Do not attack if the master told you not to
    if (GetLocalInt(oSelf, "DoNotAttack") &&
        !(iEffectsOnSelf & (HENCH_HAS_CONFUSED_EFFECT | HENCH_HAS_CHARMED_EFFECT)))
    {
        if (d10() > 7 && (GetIsObjectValid(oIntruder) || GetIsObjectValid(oNotHeardOrSeen)))
        {
            if (iAmHenchman)
                SpeakString(sHenchHenchmanAskAttack);
            else if (iAmFamiliar)
                SpeakString(sHenchFamiliarAskAttack);
            else if (iAmCompanion)
                SpeakString("<" + GetName(oSelf) + sHenchAnCompAskAttack);
            else
                SpeakString(sHenchOtherFollow1 + GetName(oSelf) + sHenchOtherAskAttack);
        }
        ActionForceFollowObject(oRealMaster, GetFollowDistance());
        return FALSE; // An action was given, so this is technically not an abort.
                      // However, the action is to ignore combat, so it's an abort in spirit.
    }

    if (!GetIsObjectValid(oIntruder))
    {
        // henchmen using ranged weapons will not move to unheard and unseen enemies
        if (!bForce && !iAmMonster && GetAssociateState(NW_ASC_USE_RANGED_WEAPON))
        {
            ActionMoveToObject(oRealMaster, TRUE);
            ClearEnemyLocation();
        }
        else if (GetIsObjectValid(oNotHeardOrSeen))
        {
            SetEnemyLocation(oNotHeardOrSeen);
        }
        if (GetLocalInt(oSelf, "LastSeenOrHeard"))
        {
            InitializeItemSpells(iEffectsOnSelf & HENCH_HAS_POLYMORPH_EFFECT, HENCH_INIT_ALL_SPELLS);

            // TODO have hench buff - need to check CR
            if (iUseMagic && iAmMonster && HenchTalentHide(iEffectsOnSelf, nGlobalMeleeAttackers))
            {
            }
            else if (iUseMagic  && iAmMonster && TK_UseBestSpell(OBJECT_INVALID, OBJECT_INVALID, oFriend,
                FALSE, FALSE, FALSE, iSummonHelp, TRUE, TRUE, TRUE, FALSE, iAmMonster))
            {
            }
            else
            {
                MoveToLastSeenOrHeard();
            }
        }
        else
        {
            CleanCombatVars();
            if (iAmMonster)
            {
                SetLocalObject(oSelf, "NW_GENERIC_LAST_ATTACK_TARGET", OBJECT_INVALID);
                WalkWayPoints();
            }
            if (iAmHenchman)
            {
                ClearWeaponStates();
            }
            HenchEquipDefaultWeapons();
        }
        DeleteLocalObject(oSelf, "LastTarget");
        DeleteLocalInt(oSelf, "AIIntruder");
        // nothing more to do
        return FALSE; // An action may have been given, so this is technically not an abort.
                      // However, the action is to ignore combat, so it's an abort in spirit.
    }

    ClearEnemyLocation();
    DeleteLocalInt(oSelf, henchBuffCountStr);
    DeleteLocalInt(oSelf, henchHealCountStr);

    SetLocalObject(oSelf, "LastTarget", oIntruder);

    int combatRoundCount;
    combatRoundCount = GetLocalInt(oSelf, henchCombatRoundStr);
    combatRoundCount ++;
    SetLocalInt(oSelf, henchCombatRoundStr, combatRoundCount);

        //Shout that I was attacked
    if (!(iAmHenchman || iAmFamiliar || iAmCompanion) &&
        (HENCH_MONSTER_SHOUT_FREQUENCY > 0) &&
        (combatRoundCount % HENCH_MONSTER_SHOUT_FREQUENCY == 1))
    {
        SpeakString("NW_I_WAS_ATTACKED", TALKVOLUME_SILENT_TALK);
        SpeakString("NW_ATTACK_MY_TARGET", TALKVOLUME_SILENT_TALK);
    }

    // June 2/04: Fix for when henchmen is told to use stealth until next fight
    if(GetLocalInt(oSelf, sHenchStealthMode)==2)
    {
        SetLocalInt(oSelf, sHenchStealthMode, 0);
    }

    // ----------------------------------------------------------------------------------------
    // July 27/2003 - Georg Zoeller,
    // Added to allow a replacement for determine combat round
    // If a creature has a local string variable named X2_SPECIAL_COMBAT_AI_SCRIPT
    // set, the script name specified in the variable gets run instead
    // see x2_ai_behold for details:
    // ----------------------------------------------------------------------------------------
    string sSpecialAI = GetLocalString(oSelf,"X2_SPECIAL_COMBAT_AI_SCRIPT");
    if (sSpecialAI != "")
    {
        SetLocalObject(oSelf,"X2_NW_I0_GENERIC_INTRUDER", oIntruder);
        ExecuteScript(sSpecialAI, oSelf);
        if (GetLocalInt(oSelf,"X2_SPECIAL_COMBAT_AI_SCRIPT_OK"))
        {
            DeleteLocalInt(oSelf,"X2_SPECIAL_COMBAT_AI_SCRIPT_OK");
            return FALSE; // Technically not an abort, but a transfer of control to
                          // another script. Similar in pronciple, though.
        }
    }

//    Jug_Debug(GetName(oSelf) + " intruder " + GetName(oIntruder) + " save target " + GetName(oSaveLastTarget));

    InitializeItemSpells(iEffectsOnSelf & HENCH_HAS_POLYMORPH_EFFECT, HENCH_INIT_ALL_SPELLS);

        // try to go invis if have sneak attack at beginning of combat (helps with sneaking)
    if (iUseMagic && (combatRoundCount < 2 || GetHasFeat(FEAT_SNEAK_ATTACK)))
    {
        HenchTalentStealth(nGlobalMeleeAttackers);
    }

    // Get distance closer than which henchman will swap to melee.
    float fThresholdDistance = GetLocalFloat(oSelf, sHenchHenchRange);
    if (fThresholdDistance == 0.0)
        fThresholdDistance = PAUSANIAS_DISTANCE_THRESHOLD;

    // Get challenge below which no defensive spells are cast
    float fThresholdChallenge = GetLocalFloat(oSelf, sHenchSpellChallenge);
    if (fThresholdChallenge == 0.0)
    {
        if (nClass == CLASS_TYPE_WIZARD || nClass == CLASS_TYPE_SORCERER)
        {
            fThresholdChallenge = -3.;
        }
        else
        {
            fThresholdChallenge = PAUSANIAS_CHALLENGE_THRESHOLD;
        }
    }

    // Signal to try to get some distance between self and the enemy.
    int iBackAway = FALSE;
    if (fThresholdDistance > 50.0)
    {
        iBackAway = TRUE;
        fThresholdDistance = PAUSANIAS_DISTANCE_THRESHOLD;
    }

    // Monsters and non-associates do not care about the challenge rating for now.
    if (iAmMonster || !iHaveMaster)
        fThresholdChallenge = -100.;

    // Should I try to cast spells if monsters are nearby? Yes by default
    int iCastMelee = TRUE;
    if (GetLocalInt(oSelf,sHenchDontCastMelee))
        iCastMelee = FALSE;

    int iHealMelee = TRUE;
    if (GetLocalInt(oSelf,"DoNotHealMelee"))
        iHealMelee = FALSE;

    // The FIRST PRIORITY: self-preservation

    int nRacialType = MyPRCGetRacialType(oSelf);

    if (iCheckHealing && iAmMonster)
    {
        int nMonsterDamageOpt = GetMonsterOptions(HENCH_MONAI_HASTE | HENCH_MONAI_HEALPT);
        if (nMonsterDamageOpt)
        {
            // Pausanias: Monsters get tougher for the harder game settings.
            if ((nMonsterDamageOpt & HENCH_MONAI_HASTE) &&
                !(iEffectsOnSelf & HENCH_HAS_HASTE_EFFECT))
            {
                ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectHaste(), oSelf, 60.);
            }
            if ((nMonsterDamageOpt & HENCH_MONAI_HEALPT) && !(iHP < 20 &&
                GetDistanceToObject(oClosestSeenOrHeard) < 4.0))
            {
                if (nRacialType != RACIAL_TYPE_UNDEAD && GetCreatureUseItems(oSelf))
                {
                    int nHeal = GetLocalInt(oSelf,"GaveHealing");
                    if (nHeal < (GetHitDice(oSelf)/2))
                    {
                        ++nHeal;
                        SetLocalInt(oSelf, "GaveHealing", nHeal);
                        CreateItemOnObject("NW_IT_MPOTION003", oSelf, 1);
                    }
                }
            }
        }
    }

    float fChallenge;
    if (iAmMonster || !iHaveMaster)
    {
        // Monsters and non-associates do not care about the challenge rating for now.
        fChallenge = 100.0;
    }
    else
    {
        // Pausanias's Combined Challenge Rating (CCR)
        fChallenge = GetEnemyChallenge();
    }

      // I am a familiar or animal companion
    if ((iAmFamiliar || iAmCompanion) && GetIsObjectValid(oClosestSeenOrHeard))
    {
        // Run away from tough enemies
        if ( HenchGetAssociateFlee(fChallenge, iHP < 30,
                                   iAmFamiliar ? PAUSANIAS_FAMILIAR_THRESHOLD : 0.0) )
        {
            if (iAmFamiliar)
            {
                switch (d10())
                {
                    case 1: SpeakString(sHenchFamiliarFlee1); break;
                    case 2: SpeakString(sHenchFamiliarFlee2); break;
                    case 3: SpeakString(sHenchFamiliarFlee3); break;
                    case 4: SpeakString(sHenchFamiliarFlee4); break;
                }
            }
            else
            {
                if (d3() == 1)
                {
                    SpeakString(sHenchAniCompFlee);
                }
            }
            ClearAllActions();
            HenchTalentHide(iEffectsOnSelf, nGlobalMeleeAttackers);
            ActionMoveAwayFromObject(oClosestSeenOrHeard,TRUE,40.);
            ActionMoveAwayFromObject(oClosestSeenOrHeard,TRUE,40.);
            ActionMoveAwayFromObject(oClosestSeenOrHeard,TRUE,40.);
            ActionMoveAwayFromObject(oClosestSeenOrHeard,TRUE,40.);
            SetLocalInt(oSelf,"RunningAway",TRUE);
            return FALSE; // Treat this as an abort as the above actions should take
                          // us well into the next combat round. If they don't, we
                          // would risk infinite recursion by returning TRUE.
        }
    }
    if (!iMeleeAttackers)
    {
        nGlobalMeleeAttackers = 0;
    }
        // Condition for immediate self-healing
    if (iCheckHealing)
    {
            // if hidden, try to bring up to max HP
        if (HenchTalentHeal(oSelf, iEffectsOnSelf, (iHP <= 90) && InvisibleTrue() ?
            HENCH_HEAL_FORCE : HENCH_HEAL_NO_MINOR)) return TRUE;
        if ((iAmHenchman || iAmFamiliar) && (GetLocalInt(oSelf, HENCH_HEAL_SELF_STATE) == HENCH_HEAL_SELF_CANT))
        {
            if (iAmHenchman)
            {
                if (Random(100) > 80) VoiceHealMe();
            }
            else
            {
                SpeakString(sHenchHealMe);
            }
        }
    }

    // get in as many melee attacks as possible before spell ends
    if (GetHasSpellEffect(SPELL_TRUE_STRIKE))
    {
        if(HenchTalentMeleeAttack(oIntruder, fThresholdDistance, iMeleeAttackers,
            iAmMonster ? 0 : (iAmHenchman ? 1 : 2), iEffectsOnSelf & HENCH_HAS_POLYMORPH_EFFECT)) {return TRUE;}
        //return; // Return without doing anything? Feels wrong. -- Krit
    }

    // NEXT priority: Heal master if needed.
    if (GetAssociateHealMaster())
    {
        if (fDistance > fThresholdDistance || iHealMelee)
        {
           if (HenchTalentHeal(oMaster, iEffectsOnSelf, HENCH_HEAL_FORCE | HENCH_HEAL_NO_MINOR)) return TRUE;
           if (d10() > 6 &&
              (nClass == CLASS_TYPE_BARD || nClass == CLASS_TYPE_CLERIC ||
               nClass == CLASS_TYPE_DRUID || nClass == CLASS_TYPE_PALADIN))
                  SpeakString(sHenchCantHealMaster);
        }
        else
           if (d10() > 6)
               SpeakString(sHenchAskHealMaster);
    }

    // NEXT priority: follow or return to master for up to three rounds.
    int nFollow = GetLocalInt(oSelf,"FollowCount");
    ++nFollow;
    if(iHaveMaster && !GetLocalInt(oSelf,"RunningAway") &&
        (!iBackAway || GetLocalInt(oSelf,"Scouting")))
    {
        SetLocalInt(oSelf,"Scouting", FALSE);

        if(GetDistanceToObject(oRealMaster) > 15.0 && !GetObjectSeen(oRealMaster))
        {
            if(GetCurrentAction(oRealMaster) != ACTION_FOLLOW)
            {
                ActionForceFollowObject(oRealMaster, GetFollowDistance());
                return FALSE; // We are counting rounds so don't risk early recursion.
            }
            else if (nFollow < 4)
            {
                return FALSE;
            }
        }
    }
    SetLocalInt(oSelf, "FollowCount", 0);

    // Pausanias: Combat has finally begun, so we are no longer scouting
    SetLocalInt(oSelf, "Scouting", FALSE);
    SetLocalInt(oSelf, "RunningAway", FALSE);

    int iPanicMode = (GetLocalInt(oSelf, "INeedHealing") == 2 && iHP < 25) || (iHaveMaster && GetPercentageHPLoss(oRealMaster) < 35);
    if (iPanicMode)
    {
        //iCastMelee = TRUE;
        iHealMelee = TRUE;
        fChallenge = 90.0;
    }

// TODO HoTU adjust tactics to be more in line with HoTU overrides?
         // Should I try to cast spells if monsters are nearby? Yes by default
    int useAttackSpells = FALSE;
    int buffSelf = FALSE;
    int buffOthers = FALSE;
    int allowWeakOffSpells = FALSE;
    int allowAttackAbilities = FALSE;
    int allowUnlimitedAttackAbilities = iUseMagic;
    int allowBuffAbilities = FALSE;

    if (iUseMagic && fChallenge >= fThresholdChallenge)
    {
        buffSelf = TRUE;
        allowAttackAbilities = TRUE;
        allowBuffAbilities = TRUE;
        int nMaxHitDieTest = GetHitDice(oSelf);
        if (nMaxHitDieTest > 9)
        {
            nMaxHitDieTest = 9;
        }
        if (!iMeleeAttackers)
        {
            switch (nClass)
            {
            case CLASS_TYPE_WIZARD:
            case CLASS_TYPE_SORCERER:
            case CLASS_TYPE_FEY:
            case CLASS_TYPE_OUTSIDER:
                useAttackSpells = TRUE;
                allowWeakOffSpells = d10(2) >= nMaxHitDieTest;
                buffOthers = d2() == 1;
                break;
            case CLASS_TYPE_BARD:
            case CLASS_TYPE_DRUID:
                useAttackSpells = TRUE;
                allowWeakOffSpells = useAttackSpells && d3(3) >= nMaxHitDieTest;
                buffOthers = d2() == 1;
                break;
            case CLASS_TYPE_CLERIC:
            case CLASS_TYPE_MAGICAL_BEAST:
                useAttackSpells = d3() != 1;
                allowWeakOffSpells = useAttackSpells && d3(3) >= nMaxHitDieTest;
                buffOthers = TRUE;
                break;
            default:
                useAttackSpells = d3() == 1;
                allowWeakOffSpells = useAttackSpells && d3(3) >= nMaxHitDieTest;
                buffOthers = TRUE;
                break;
            }
        }
        else if (iCastMelee)
        {
            switch (nClass)
            {
            case CLASS_TYPE_WIZARD:
            case CLASS_TYPE_SORCERER:
                useAttackSpells = TRUE;
                allowWeakOffSpells = d10(2) >= nMaxHitDieTest;
                buffOthers = d6() == 1;
                break;
            case CLASS_TYPE_BARD:
            case CLASS_TYPE_DRUID:
            case CLASS_TYPE_FEY:
            case CLASS_TYPE_OUTSIDER:
                useAttackSpells = d2() == 1;
                allowWeakOffSpells = useAttackSpells && d4() >= nMaxHitDieTest;
                buffOthers = d6() == 1;
                break;
            case CLASS_TYPE_CLERIC:
            case CLASS_TYPE_MAGICAL_BEAST:
                useAttackSpells = d4() == 1;
                allowWeakOffSpells = useAttackSpells && d4() >= nMaxHitDieTest;
                buffOthers = d4() == 1;
                break;
            default:
                useAttackSpells = d8() == 1;
                allowWeakOffSpells = useAttackSpells && d4() >= nMaxHitDieTest;
                buffOthers = d10() == 1;
                break;
            }
        }
    }

        // if raging, then turn off most spell casting
    if (GetHasSpellEffect(SPELLABILITY_RAGE_5) || GetHasSpellEffect(SPELLABILITY_RAGE_4) ||
        GetHasSpellEffect(SPELLABILITY_RAGE_3) || GetHasSpellEffect(SPELLABILITY_FEROCITY_2) ||
        GetHasSpellEffect(SPELLABILITY_FEROCITY_1) || GetHasSpellEffect(SPELL_BLOOD_FRENZY) ||
        GetHasFeatEffect(FEAT_BARBARIAN_RAGE) || GetHasFeatEffect(SPELLABILITY_FEROCITY_3))
    {
        useAttackSpells = FALSE;
        buffSelf = buffSelf && d6() == 1;
        buffOthers = FALSE;
        allowWeakOffSpells = FALSE;
        iSummonHelp = FALSE;
    }
        // if have melee attack bonuses, then turn off most spell casting
    else if (GetHasSpellEffect(SPELLABILITY_DIVINE_STRENGTH) || GetHasSpellEffect(SPELLABILITY_DIVINE_PROTECTION) ||
        GetHasSpellEffect(SPELL_DIVINE_POWER) || GetHasSpellEffect(SPELLABILITY_BATTLE_MASTERY) ||
        GetHasSpellEffect(SPELL_DIVINE_FAVOR) || GetHasFeatEffect(FEAT_DIVINE_MIGHT) ||
        GetHasFeatEffect(FEAT_DIVINE_SHIELD))
    {
        useAttackSpells = FALSE;
        buffSelf = buffSelf && d2() == 1;
        buffOthers = FALSE;
        allowWeakOffSpells = FALSE;
        iSummonHelp = FALSE;
    }
    // TODO change this to still use potions and items (move to GetHasFixed spell)
    if ((nClass == CLASS_TYPE_SORCERER || nClass == CLASS_TYPE_WIZARD) && GetArcaneSpellFailure(oSelf) > 20)
    {
        useAttackSpells = FALSE;
        buffSelf = FALSE;
        buffOthers = FALSE;
        allowWeakOffSpells = FALSE;
        iSummonHelp = FALSE;
    }

    if (!GetIsObjectValid(oIntruderSeen))
    {
        useAttackSpells = FALSE;
        allowAttackAbilities = FALSE;
        allowUnlimitedAttackAbilities = FALSE;
        allowWeakOffSpells = FALSE;
    }

        // I am a henchman
    if (GetIsObjectValid(oClosestSeenOrHeard) && ((iAmHenchman && iBackAway) || GetCombatCondition(X0_COMBAT_FLAG_RANGED)))
    {
        if (fDistance < 8.0 && fDistance > 3.0)
        {
        // Try to get some distance for up to 3 rounds if told to do so.
            int nBackAway = GetLocalInt(oSelf,"BackAway");
            if (nBackAway < 4)
            {
                ActionMoveAwayFromObject(oClosestSeenOrHeard, TRUE, 15.0);
                ++nBackAway;
                SetLocalInt(oSelf,"BackAway", nBackAway);
                return TRUE;
            }
        }
        SetLocalInt(oSelf,"BackAway",0);
    }
    int iCloseBuff = 0;
    if (iAmHenchman && GetIsObjectValid(oClosestSeenOrHeard))
    {
        // 5% chance per round of speaking the relative challenge of the encounter.
        if (d20() == 1)
        {
            if (fChallenge < -3.) SpeakString(sHenchWeakAttacker);
            else if (fChallenge < -1.) SpeakString(sHenchModAttacker);
            else if (fChallenge < 2.) SpeakString(sHenchStrongAttacker);
            else SpeakString(sHenchOverpoweringAttacker);
        }

        // Logic: if we are at close range, and the encounter is tough
        // Then Buff the PC up once, and then fight. Otherwise, if
        // we are at close range, fight; else 20% chance of using
        // the missile weapon. Sorcerors or wizards try to cast spells
        // rather than fight.

        if ((nClass != CLASS_TYPE_WIZARD && nClass != CLASS_TYPE_SORCERER) ||
            !iCastMelee)
        {
            if (iCastMelee && iMeleeAttackers && !iPanicMode)
            {
                if (fChallenge >= 0.0)
                {
                    iCloseBuff = GetLocalInt(oSelf,"CloseRangeEnhanced");
                    iCloseBuff++;
                    if (iCloseBuff == 1)
                    {
                        buffOthers = TRUE; buffSelf = FALSE;
                    }
                    else if (iCloseBuff == 2)
                    {
                        buffOthers = FALSE; buffSelf = TRUE;
                    }
                    else
                    {
                        buffOthers = FALSE; buffSelf = FALSE;
                    }
                }
                else
                {
                    buffOthers = FALSE; buffSelf = FALSE;
                }
            }
            // 30% chance of attacking weak opponents outright even if
            // they are not at close range.
            // There's a 20% chance of attacking anyway if the missile weapon is equipped.
            if (iMeleeAttackers || (fChallenge < -3. && d100() < 30) ||
                (GetAssociateState(NW_ASC_USE_RANGED_WEAPON) && (d100() < 20)))
            {
                useAttackSpells = FALSE;
                buffSelf = FALSE;
                buffOthers = FALSE;
                allowWeakOffSpells = FALSE;
                iSummonHelp = FALSE;
            }
        }
    }
        // check for area effect spells damaging self
    if (CheckAOEForSelf()) {return TRUE;}

    /* TODO leave out for now
    if (GetCombatCondition(X0_COMBAT_FLAG_AMBUSHER)
        && SpecialTacticsAmbusher(oClosestSeenOrHeard))
    {
        return;
    }*/

        //Remove negative effects from allies
    if(iUseMagic && HenchTalentCureCondition()) {return TRUE;}
        //Check if allies or self are injured
    if(iUseMagic && HenchTalentHealAllies(iEffectsOnSelf, HENCH_HEAL_NO_MINOR)) {return TRUE;}

    if (allowBuffAbilities)
    {
         if (HenchTalentPersistentAbilities()) {return TRUE;}
         if(HenchTalentBardSong()) {return TRUE;}
    }

    if (InvisibleTrue())
    {
        // while invisible do maximum amount of buffing & summoning
        int result = TK_UseBestSpell(OBJECT_INVALID, OBJECT_INVALID, oFriend, FALSE, FALSE, FALSE,
            iSummonHelp, buffSelf, buffOthers, allowBuffAbilities, FALSE, iAmMonster);
        if ((iCloseBuff == 1 && result == TK_BUFFOTHER) || (iCloseBuff == 2 && result == TK_BUFFSELF))
        {
            SetLocalInt(oSelf,"CloseRangeEnhanced", iCloseBuff);
        }
        if (result) { return TRUE; }
        iSummonHelp = FALSE;
        buffSelf = FALSE;
        allowBuffAbilities = FALSE;
    }

        // transformation spells if got here for druid or shifter
    if (iUseMagic && allowAttackAbilities && GetLevelByClass(CLASS_TYPE_DRUID))
    {
        if (HenchTalentAdvancedPolymorph(iEffectsOnSelf & HENCH_HAS_POLYMORPH_EFFECT)) { return TRUE; }
    }

    int result = TK_UseBestSpell(oIntruderSeen, oClosestHeard, oFriend, useAttackSpells, allowAttackAbilities,
        allowUnlimitedAttackAbilities, iSummonHelp, buffSelf, buffOthers, allowBuffAbilities, allowWeakOffSpells, iAmMonster);
    if ((iCloseBuff == 1 && result == TK_BUFFOTHER) || (iCloseBuff == 2 && result == TK_BUFFSELF))
    {
        SetLocalInt(oSelf,"CloseRangeEnhanced", iCloseBuff);
    }
    if (result) { return TRUE; }

        // transformation spells if got here for wizard, sor, or druid
    if (iUseMagic && buffSelf && !(iEffectsOnSelf & HENCH_HAS_POLYMORPH_EFFECT))
    {
        if (HenchTalentPolymorph()) { return TRUE; }
    }

    if (!iMeleeAttackers && GetIsObjectValid(oIntruderSeen) && (!iAmHenchman || GetAssociateState(NW_ASC_USE_RANGED_WEAPON)) && GetCreatureUseItems(oSelf))
    {
        if (HenchUseGrenade(oIntruderSeen)) { return TRUE; }
    }
        //Attack if out of spells
    if(HenchTalentMeleeAttack(oIntruder, fThresholdDistance, iMeleeAttackers,
        iAmMonster ? 0 : (iAmHenchman ? 1 : 2), iEffectsOnSelf & HENCH_HAS_POLYMORPH_EFFECT)) {return TRUE;}

    // Really cannot do anything.
    return FALSE;
}


// Fills in gaps in the action between combat rounds.
void Followup()
{
    if ( GetCurrentAction() != ACTION_ATTACKOBJECT )
        // Cover up any breaks in the action.
        ActionDoCommand(ExecuteScript("hench_o0_ai", OBJECT_SELF));
}

void main()
{
    // Perform the old AI.
    int bContinue = oldmain();

    if ( bContinue )
        // We need to delay this so that attack actions register.
        DelayCommand(0.1, Followup());
}

