/*

    Henchman Inventory And Battle AI

    This file contains scripts used settings in conversations
*/

// void main() {    }


#include "x0_i0_assoc"


const string sHenchAutoRecoverTraps = "AutoRecoverTraps";
const string sHenchAutoOpenLocks = "AutoOpenLocks";
const string sHenchAutoPickup = "AutoPickup";
const string sHenchAutoOpenChest = "AutoOpenChest";
const string sHenchNoDisarmTraps = "NoDisarmTraps";


const string sHenchStealthMode = "X2_HENCH_STEALTH_MODE";
const string sHenchStopCasting = "X2_L_STOPCASTING";
const string sHenchDontDispel = "X2_HENCH_DO_NOT_DISPEL";
const string sHenchSpellChallenge = "NewHenchChallenge";
const string sHenchDisableAutoHide = "HenchDisableAutoHide";

const string sHenchDontSummon = "DontSummon";
const string sHenchDontCastMelee = "DoNotCastMelee";

const string sHenchFamiliarChallenge = "NewFamiliarChallenge";
const string sHenchFamiliarToDeath = "FamiliarToTheDeath";

const string sHenchAniCompChallenge = "NewAniCompChallenge";
const string sHenchAniCompToDeath = "AniCompToTheDeath";

const string sHenchDualWieldState = "DualWieldState";
const string sHenchLightOffHand = "LightOffHand";
const string sHenchHenchRange = "HenchRange";


const string sHenchFamiliarPreStr = "Fam";
const string sHenchAniCompPreStr = "Ani";
const string sHenchSummonPreStr = "Sum";
const string sHenchDominatePreStr = "Dom";


const string sHenchDefSettingsSet = "HENCH_DEF_SETTINGS_SET";

// Tag of the item that will store data persistently.
const string sPersistentItemTag = "dmstartingtoken";

string HenchGetAssocString(int iAssocType)
{
    if (iAssocType == ASSOCIATE_TYPE_FAMILIAR)
    {
        return sHenchFamiliarPreStr;
    }
    else if (iAssocType == ASSOCIATE_TYPE_ANIMALCOMPANION)
    {
        return sHenchAniCompPreStr;
    }
    else if (iAssocType == ASSOCIATE_TYPE_SUMMONED)
    {
        return sHenchSummonPreStr;
    }
    else if (iAssocType == ASSOCIATE_TYPE_DOMINATED)
    {
        return sHenchDominatePreStr;
    }
    return "null";
}


void HenchSetAssociateInt(string sName, int iValue)
{
    SetLocalInt(OBJECT_SELF, sName, iValue);

    int iAssocType = GetAssociateType(OBJECT_SELF);
    if ((iAssocType == ASSOCIATE_TYPE_NONE) ||
        (iAssocType == ASSOCIATE_TYPE_HENCHMAN))
    {
        return;
    }

    SetLocalInt(GetPCSpeaker(), HenchGetAssocString(iAssocType) + sName, iValue);
}


void HenchSetAssociateFloat(string sName, float fValue)
{
    SetLocalFloat(OBJECT_SELF, sName, fValue);

    int iAssocType = GetAssociateType(OBJECT_SELF);
    if ((iAssocType == ASSOCIATE_TYPE_NONE) ||
        (iAssocType == ASSOCIATE_TYPE_HENCHMAN))
    {
        return;
    }

    SetLocalFloat(GetPCSpeaker(), HenchGetAssocString(iAssocType) + sName, fValue);
}


void HenchSetDefSettings()
{
    int iAssocType = GetAssociateType(OBJECT_SELF);
    if ((iAssocType == ASSOCIATE_TYPE_NONE) ||
        (iAssocType == ASSOCIATE_TYPE_HENCHMAN))
    {
        return;
    }

    string preDefStr = HenchGetAssocString(iAssocType);
    object oPC = GetPCSpeaker();

    SetLocalInt(oPC, preDefStr + sAssociateMasterConditionVarname, GetLocalInt(OBJECT_SELF, sAssociateMasterConditionVarname));
    SetLocalInt(oPC, preDefStr + sHenchStealthMode, GetLocalInt(OBJECT_SELF, sHenchStealthMode));
    SetLocalInt(oPC, preDefStr + sHenchStopCasting, GetLocalInt(OBJECT_SELF, sHenchStopCasting));
    SetLocalInt(oPC, preDefStr + sHenchDontDispel, GetLocalInt(OBJECT_SELF, sHenchDontDispel));
}


void HenchGetDefSettings()
{
    if (GetLocalInt(OBJECT_SELF, sHenchDefSettingsSet))
    {
        return;
    }

    SetLocalInt(OBJECT_SELF, sHenchDefSettingsSet, TRUE);

    int iAssocType = GetAssociateType(OBJECT_SELF);
    if ((iAssocType == ASSOCIATE_TYPE_NONE) ||
        (iAssocType == ASSOCIATE_TYPE_HENCHMAN))
    {
        return;
    }

    string preDefStr = HenchGetAssocString(iAssocType);
    object oPC = GetMaster();
    if (!GetIsObjectValid(oPC) || !GetIsPC(oPC))
    {
        return;
    }

    object oTarget;
    object oSource;
    string preSrcStr;
        // check if the PC has never had settings copied
        // for associate type
    if (!GetLocalInt(oPC, preDefStr + sHenchDefSettingsSet))
    {
        SetLocalInt(oPC, preDefStr + sHenchDefSettingsSet, TRUE);
        oTarget = oPC;
        oSource = OBJECT_SELF;
        preSrcStr = preDefStr;
        preDefStr = "";
    }
    else
    {
        oTarget = OBJECT_SELF;
        oSource = oPC;
        preSrcStr = "";
    }

    SetLocalInt(oTarget, preSrcStr + sAssociateMasterConditionVarname,
        GetLocalInt(oSource, preDefStr + sAssociateMasterConditionVarname));
    SetLocalInt(oTarget, preSrcStr + sHenchStealthMode,
        GetLocalInt(oSource, preDefStr + sHenchStealthMode));
    SetLocalInt(oTarget, preSrcStr + sHenchStopCasting,
        GetLocalInt(oSource, preDefStr + sHenchStopCasting));
    SetLocalInt(oTarget, preSrcStr + sHenchDontDispel,
        GetLocalInt(oSource, preDefStr + sHenchDontDispel));
    SetLocalInt(oTarget, preSrcStr + sHenchDisableAutoHide,
        GetLocalInt(oSource, preDefStr + sHenchDisableAutoHide));
    if (GetHasSkill(SKILL_DISABLE_TRAP))
    {
        SetLocalInt(oTarget, preSrcStr + sHenchNoDisarmTraps,
            GetLocalInt(oSource, preDefStr + sHenchNoDisarmTraps));
        SetLocalInt(oTarget, preSrcStr + sHenchAutoRecoverTraps,
            GetLocalInt(oSource, preDefStr + sHenchAutoRecoverTraps));
    }
    if (GetHasSkill(SKILL_OPEN_LOCK))
    {
        SetLocalInt(oTarget, preSrcStr + sHenchAutoOpenLocks,
            GetLocalInt(oSource, preDefStr + sHenchAutoOpenLocks));
    }
    SetLocalInt(oTarget, preSrcStr + sHenchAutoPickup,
        GetLocalInt(oSource, preDefStr + sHenchAutoPickup));
    if (GetSkillRank(SKILL_SEARCH) * 3 / 4 >= GetHitDice(OBJECT_SELF))
    {
        SetLocalInt(oTarget, preSrcStr + sHenchAutoOpenChest,
            GetLocalInt(oSource, preDefStr + sHenchAutoOpenChest));
    }
    SetLocalFloat(oTarget, preSrcStr + sHenchSpellChallenge,
        GetLocalFloat(oSource, preDefStr + sHenchSpellChallenge));
    SetLocalInt(oTarget, preSrcStr + sHenchDualWieldState,
        GetLocalInt(oSource, preDefStr + sHenchDualWieldState));
    SetLocalInt(oTarget, preSrcStr + sHenchLightOffHand,
        GetLocalInt(oSource, preDefStr + sHenchLightOffHand));
    SetLocalFloat(oTarget, preSrcStr + sHenchHenchRange,
        GetLocalFloat(oSource, preDefStr + sHenchHenchRange));
}


void HenchSetAssociateFlee(float fChallenge, int bFightToDeath)
{
    object oData = GetItemPossessedBy(GetMaster(), sPersistentItemTag);
    if ( oData == OBJECT_INVALID ) // Support for NPCs
        oData = GetMaster();

    // Set the variables
    int iAssocType = GetAssociateType(OBJECT_SELF);
    if (iAssocType == ASSOCIATE_TYPE_FAMILIAR)
    {
        SetLocalFloat(oData, sHenchFamiliarChallenge, fChallenge);
        SetLocalInt(oData, sHenchFamiliarToDeath, bFightToDeath);
    }
    else if (iAssocType == ASSOCIATE_TYPE_ANIMALCOMPANION)
    {
        SetLocalFloat(oData, sHenchAniCompChallenge, fChallenge);
        SetLocalInt(oData, sHenchAniCompToDeath, bFightToDeath);
    }
}


// Returns whether or not the caller will flee from the given challenge.
// Set bWeak to TRUE if the caller has lost enough hit points to warrant
// retreating regardless of the challenge.
// fDefaultLimit is the challenge limit to use if no limit was set.
int HenchGetAssociateFlee(float fChallenge, int bWeak, float fDefaultLimit);
int HenchGetAssociateFlee(float fChallenge, int bWeak, float fDefaultLimit)
// I cobbled this together to add persistence to the settings. (The logic used
// to be in hench_o0_ai, including the part where we assume non-familiars use
// the animal companion settings.) -- TK
{
    object oData = GetItemPossessedBy(GetMaster(), sPersistentItemTag);
    if ( oData == OBJECT_INVALID ) // Support for NPCs
        oData = GetMaster();
    int bAmFamiliar = GetAssociateType(OBJECT_SELF) == ASSOCIATE_TYPE_FAMILIAR;

    // Fight to the death?
    if ( GetLocalInt(oData, bAmFamiliar ? sHenchFamiliarToDeath : sHenchAniCompToDeath) )
        // We do not flee.
        return FALSE;

    // Health consideration?
    if ( bWeak )
        return TRUE;

    // Too much of a challenge?
    float fMyLimit = GetLocalFloat(oData, bAmFamiliar ? sHenchFamiliarChallenge : sHenchAniCompChallenge);
    if ( fMyLimit == 0.0 )
        fMyLimit = fDefaultLimit;
    return fChallenge >= fMyLimit;
}

