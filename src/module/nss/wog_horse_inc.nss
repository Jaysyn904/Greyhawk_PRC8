#include "x3_inc_horse"
#include "wog_effect_inc"

// resrefs
const string HORSE_PLAIN      = "x3_horse001";
const string HORSE_WAR        = "x3_hvywarhorse";
const string HORSE_BLACKGUARD = "x3_nightmare001";

// appearance types for horse with no saddle, bags, or barding
const int HORSE_BROWN = 496;
const int HORSE_GRAY = 509;
const int HORSE_SPOT = 522;
const int HORSE_BLACK = 535;
const int HORSE_PALLY = 513;

// portraits
const string  HORSE_BROWN_P = "po_horse1_";
const string  HORSE_GRAY_P = "po_horse2_";
const string  HORSE_SPOT_P = "po_horse3_";
const string  HORSE_BLACK_P = "po_horse4_";

// cost
const int HORSE_GP  = 200;
const int WARHORSE_GP = 2000;

const string WOG_HORSE_EFFECT = "WOG_HORSE_EFFECT";
const string WOG_HORSE_ARCHERY_EFFECT = "WOG_HORSE_ARCHERY_EFFECT";
const string WOG_SADDLEBAG_IP = "WOG_SADDLEBAG_IP";
const float  DEFAULT_HORSE_UNSUMMON = 30.0f;

// find and return the horse whistle, create/give if necessary
object InitWhistle(object pc);

void DebugMessage(string msg)
{
    if ( GetLocalInt(GetModule(), "HORSE_DEBUG") )
        SendMessageToAllDMs(msg);
    if ( GetLocalInt(GetModule(), "HORSE_LOG") )
        PrintString(msg);
}

int GetIsJoustWpn(object item)
{
    if ( !GetIsObjectValid(item) )
        return FALSE;

    int bit = GetBaseItemType(item);
    DebugMessage("[wog_horse_joust] wpn: " + GetName(item)+ " type: " + IntToString(bit));
    switch(bit)
    {
        case BASE_ITEM_SHORTSPEAR:
        case BASE_ITEM_TRIDENT:
        case BASE_ITEM_HALBERD:
        case 92:  // lance
        case 210: // one-handed spear (CEP)
        case 300: // one-handed trident (CEP)
            return TRUE; // a minor abuse of the switch statement :)
    }
    return FALSE;
}

// force-dismount a dying creature; this is intended for dying PCs
// but could be used for mounted NPCs
void ActionDismountHorse(string msg="")
{
    DebugMessage("[" + msg + "] ActionDismountHorse: " + GetName(OBJECT_SELF));
    // force dismount
    if ( HorseGetIsMounted(OBJECT_SELF) )
    {
        DebugMessage("[" + msg + "] ActionDismountHorse: force dismount " + GetName(OBJECT_SELF));
        object horse = HorseDismount(FALSE,TRUE);
        if ( GetIsPC(OBJECT_SELF) )
            SetLocalObject(OBJECT_SELF, "ONDYING_MOUNT", horse);
    }
}

// drop a horse from the party; this is
// intended for respawning PCs
void ActionDropHorse(string msg="")
{
    DebugMessage("[" + msg + "] ActionDropHorse: " + GetName(OBJECT_SELF));
    object horse = GetLocalObject(OBJECT_SELF, "ONDYING_MOUNT");
    DeleteLocalObject(OBJECT_SELF, "ONDYING_MOUNT");
    if ( GetIsObjectValid(horse) )
    {
        DebugMessage("[" + msg + "] ActionDropHorse: dropping " + GetName(horse));
        RemoveHenchman(OBJECT_SELF, horse);
    }
}

int GetIsBlackguardMount(object horse)
{
    return (HORSE_BLACKGUARD == GetResRef(horse));
}

int GetIsPaladinMount(object horse)
{
    string resref = GetResRef(horse);
    string base = GetStringLeft(resref, GetStringLength(HORSE_PALADIN_PREFIX));
    return base == HORSE_PALADIN_PREFIX;
}

void CheckSavedHorse(object pc, object whistle=OBJECT_INVALID);
void ClearSavedHorse(object pc, object whistle=OBJECT_INVALID);
object FindHorse(object pc, object widget);
void RestoreHorse(object pc, object widget);

object GetCraftingHorse(object pc)
{
    return GetLocalObject(pc, "WOG_HORSE_TMP");
}

void NextHorseAppearance(object horse)
{
    int app = GetAppearanceType(horse);
    DebugMessage("[wog_horse_inc] NextHorseAppearance: cur = " + IntToString(app));
    app++;

    // wrap around to keep the horse color the same
    if ( GetIsPaladinMount(horse) && app == HORSE_PALLY+4)
        app = HORSE_PALLY;
    else if (app == HORSE_BROWN+13)
        app = HORSE_BROWN;
    else if (app == HORSE_GRAY+13)
        app = HORSE_GRAY;
    else if (app == HORSE_SPOT+13)
        app = HORSE_SPOT;
    else if (app == HORSE_BLACK+13)
        app = HORSE_BLACK;

    DebugMessage("[wog_horse_inc] NextHorseAppearance: next = " + IntToString(app));
    SetCreatureAppearanceType(horse, app);
}
void PrevHorseAppearance(object horse)
{
    int app = GetAppearanceType(horse);
    DebugMessage("[wog_horse_inc] PrevHorseAppearance: cur = " + IntToString(app));
    app--;

    // wrap around to keep horse color the same
    if ( GetIsPaladinMount(horse) && app == HORSE_PALLY-1)
        app = HORSE_PALLY+3;
    else if (app == HORSE_BROWN-1)
        app = HORSE_BROWN+12;
    else if (app == HORSE_GRAY-1)
        app = HORSE_GRAY+12;
    else if (app == HORSE_SPOT-1)
        app = HORSE_SPOT+12;
    else if (app == HORSE_BLACK-1)
        app = HORSE_BLACK+12;

    DebugMessage("[wog_horse_inc] PrevHorseAppearance: prev = " + IntToString(app));
    SetCreatureAppearanceType(horse, app);
}

int GetHasSkin(object oPC)
{
    object oSkin = GetItemInSlot(INVENTORY_SLOT_CARMOUR, oPC);
    if (GetIsObjectValid(oSkin))
    {
        DebugMessage("[wog_horse_inc] found skin in INVENTORY_SLOT_CARMOUR: " + GetName(oPC));
        return TRUE;
    }
    DebugMessage("[wog_horse_inc] NO skin in INVENTORY_SLOT_CARMOUR: " + GetName(oPC));
    return FALSE;
}

void SetHorseVars(object horse)
{
    DebugMessage("[wog_horse_inc] setting script hooks on horse "
        + GetName(horse) + " in " + GetName(GetArea(horse)));
    SetLocalString(horse, "X3_HORSE_PREMOUNT_SCRIPT", "wog_mount_pre");
    SetLocalString(horse, "X3_HORSE_POSTMOUNT_SCRIPT", "wog_mount_post");
    //SetLocalString(oHorse, "X3_HORSE_PREDISMOUNT_SCRIPT", "wog_dmount_pre");
    SetLocalString(horse, "X3_HORSE_POSTDISMOUNT_SCRIPT", "wog_dmount_post");
    //SetLocalString(horse, "X3_HORSE_SCRIPT_ASSIGN", "wog_horse_assign");
}

void ApplyMountedArcheryPenalty(object oRider)
{
    SetLocalInt(oRider,"bX3_M_ARCHERY", TRUE);
    HORSE_SupportAdjustMountedArcheryPenalty(oRider);
    DeleteLocalInt(oRider,"bX3_M_ARCHERY");
}

void RemoveMountedArcheryPenalty(object oRider)
{
    object creatorA = GetEffectCreatorObject(WOG_HORSE_ARCHERY_EFFECT);
    effect e = GetFirstEffect(oRider);
    while( GetIsEffectValid(e) )
    {
        if (GetEffectCreator(e) == creatorA)
        {
            DebugMessage("[wog_dmount_post] found/removing custom mounted archery effect from " + GetName(oRider));
            AssignCommand(creatorA, RemoveEffect(oRider, e));
        }
        e = GetNextEffect(oRider);
    }
}

void RemoveMountedEffects(object oRider)
{
    object creator = GetEffectCreatorObject(WOG_HORSE_EFFECT);
    object creatorA = GetEffectCreatorObject(WOG_HORSE_ARCHERY_EFFECT);
    effect e = GetFirstEffect(oRider);
    while( GetIsEffectValid(e) )
    {
        if (GetEffectCreator(e) == creator)
        {
            DebugMessage("[wog_dmount_post] found/removing custom mount effect from " + GetName(oRider));
            AssignCommand(creator, RemoveEffect(oRider, e));
        }
        else if (GetEffectCreator(e) == creatorA)
        {
            DebugMessage("[wog_dmount_post] found/removing custom mounted archery effect from " + GetName(oRider));
            AssignCommand(creatorA, RemoveEffect(oRider, e));
        }
        e = GetNextEffect(oRider);
    }
}

void UnsummonHorse(object horse)
{
    effect vis = EffectVisualEffect(VFX_IMP_UNSUMMON);
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, vis, GetLocation(horse), 2.0f);
    DestroyObject(horse);
}

// delayed unsummon for mounts summoned by paladins and blackguards
void DelayedUnsummon(object horse, float delay=DEFAULT_HORSE_UNSUMMON)
{
    DebugMessage("[wog_horse_inc] DelayedUnsummon: START");
    if ( !GetIsObjectValid(horse) )
    {
        DebugMessage("[wog_horse_inc] DelayedUnsummon: summoned mount is no longer valid, terminating");
        return;
    }

    DebugMessage("[wog_horse_inc] DelayedUnsummon: check MY_MASTER");
    object master = GetLocalObject(horse, "MY_MASTER");
    if (GetIsObjectValid(master))
    {
        // save current name in case changed
        object whistle = InitWhistle(master);
        DebugMessage("[wog_horse_inc] SAVED_SUMMHORSE_NAME=" + GetName(horse)
            + " for " + GetName(master));
        //DebugMessage("[wog_horse_inc] SAVED_SUMMHORSE_APP=" + IntToString(GetAppearanceType(horse))
        //    + " for " + GetName(master));
        SetLocalString(whistle, "SAVED_SUMMHORSE_NAME", GetName(horse));
        //SetLocalInt(whistle, "SAVED_SUMMHORSE_APP", GetAppearanceType(horse));
    }

    if ( !GetIsObjectValid(master) )
    {
        // PC invalid == logout
        DebugMessage("[wog_horse_inc] DelayedUnsummon: master is gone, removing " + GetName(horse) + ", terminating");
        UnsummonHorse(horse);
        return;
    }

    DebugMessage("[wog_horse_inc] DelayedUnsummon: going back to sleep");
    DelayCommand(delay, DelayedUnsummon(horse, delay));
}

string GetOwnerID(object pc)
{
    return GetPCPlayerName(pc) + "/" + GetName(pc);
}

void SetHorseAppearance(object pc, object horse, int app)
{
    // set appearance and portrait
    int validApp = TRUE;
    if (HORSE_BROWN <= app && app <= HORSE_BROWN+12)
        SetPortraitResRef(horse, HORSE_BROWN_P);
    else if (HORSE_GRAY <= app && app <= HORSE_GRAY+12)
        SetPortraitResRef(horse, HORSE_GRAY_P);
    else if (HORSE_SPOT <= app && app <= HORSE_SPOT+12)
        SetPortraitResRef(horse, HORSE_SPOT_P);
    else if (HORSE_BLACK <= app && app <= HORSE_BLACK+12)
        SetPortraitResRef(horse, HORSE_BLACK_P);
    else
    {
        validApp = FALSE;
        SendMessageToPC(pc, "Failed to set/restore horse portrait properly; please report bug to forums.");
    }
    if (validApp)
        SetCreatureAppearanceType(horse, app); // set appearance
}

// create a new horse near the PC and setup vars
object CreateHorse(object pc, string resref, int app=0)
{
    DebugMessage("CreateHorse: " + GetName(pc) + "," + resref + "," + IntToString(app));
    // create a horse near the PC
    resref = GetStringLowerCase(resref);
    location loc = HORSE_SupportGetMountLocation(pc, pc);
    object horse = HorseCreateHorse(resref, loc, pc);

    if ( !GetIsObjectValid(horse) )
    {
        SendMessageToPC(pc, "Failed to create horse: " + resref + " - please report it to the forums");
        DebugMessage("Failed to create horse: " + resref);
        return OBJECT_INVALID;
    }
    SetHorseVars(horse);
    HorseSetOwner(horse, pc, TRUE);
    SetLocalString(horse, "HORSE_OWNER", GetOwnerID(pc));
    ClearSavedHorse(pc);
    SetLocalString(InitWhistle(pc), "MY_HORSE_TAG", GetTag(horse));
    if (app == 0)
        return horse;

    SetHorseAppearance(pc, horse, app);

    return horse;
}



void BuyHorse(object pc, object merchant, string resref, int app)
{
    int price = WARHORSE_GP;
    if (resref == HORSE_PLAIN)
        price = HORSE_GP;
    if ( GetGold(pc) >= price )
    {
        // Remove some gold from the player
        TakeGoldFromCreature(price, pc, TRUE);

        // create the horse
        object horse = CreateHorse(pc, resref, app);
        if (!GetIsObjectValid(horse))
            // return gold
            GiveGoldToCreature(pc, price);
    }
    else
    {
        SendMessageToPC(pc, "You do not have enough gold to purchase that horse.");
    }
}

object InitWhistle(object pc)
{
    // give horse whistle
    object whistle = GetItemPossessedBy(pc, "wog_horsewhistle");
    if ( !GetIsObjectValid(whistle) )
        whistle = CreateItemOnObject("wog_horsewhistle", pc);
    return whistle;
}
object FindSummonedHorse(object pc)
{
    return GetLocalObject(pc, "MY_SUMMONED_HORSE");
}
object FindHorse(object pc, object widget)
{
    //object horse = HorseGetMyHorse(pc);
    //if (GetIsObjectValid(horse))
    //    return horse;

    // look for it by tag and owner
    string pcID = GetOwnerID(pc);
    string tag = GetLocalString(widget, "MY_HORSE_TAG");
    int i = 0;
    object horse = GetObjectByTag(tag, i);
    while ( GetIsObjectValid(horse) )
    {
        string ownerID = GetLocalString(horse, "HORSE_OWNER");
        PrintString("[wog_horsewhistle] found horse owned by " + ownerID);
        if (pcID == ownerID)
            return horse;
        i++;
        horse = GetObjectByTag(tag, i);
    }
    return OBJECT_INVALID;
}

int CheckHorseAllowed(object pc, object area)
{
    // check if a horse is allowed in current area (lifted from  nw_g0_transition)
    int ret = TRUE;
    if (!GetLocalInt(area, "X3_MOUNT_OK_EXCEPTION"))
    {
        if (GetLocalInt(GetModule(), "X3_MOUNTS_EXTERNAL_ONLY")
            && GetIsAreaInterior(area))
            ret = FALSE;
        else if (GetLocalInt(GetModule(), "X3_MOUNTS_NO_UNDERGROUND")
            && !GetIsAreaAboveGround(area))
            ret = FALSE;
        if (GetLocalInt(area, "X3_NO_HORSES"))
            ret = FALSE;
    }
    return ret;
}

void RestoreHorse(object pc, object widget)
{
    string resref = GetLocalString(widget, "SAVED_RESREF");
    string name = GetLocalString(widget, "SAVED_NAME");
    int app = GetLocalInt(widget, "SAVED_APPEARANCE");

    if (resref == "" || name == "" || app == 0)
    {
        SendMessageToPC(pc, "You do not have a saved horse.");
        return;
    }
    object cura = GetArea(pc);

    string locKey = GetName(pc) + GetPCPlayerName(pc) + "LOC";
    location loc = GetLocalLocation(GetModule(), locKey);
    object area = GetAreaFromLocation(loc);
    // invalid if there was a server reset since horse was saved
    if ( GetIsObjectValid(area))
    {
        if (area != cura)
        {
            SendMessageToPC(pc, "You saved your horse in '" + GetName(area) +"' and cannot restore it here");
            return;
        }
    }

    if ( !CheckHorseAllowed(pc, cura) )
    {
        SendMessageToPC(pc, "Horses are not allowed here; please go outside to restore your horse.");
        return;
    }

    // OK:

    object horse = CreateHorse(pc, resref, app);
    if (GetIsObjectValid(horse))
    {
        SetName(horse, name);
        ClearSavedHorse(pc, widget);
        DeleteLocalLocation(GetModule(), locKey);
    }
    else
    {
        SendMessageToPC(pc, "Failed to restore your saved horse: please report bug on forums.");
        return;
    }
}

void ClearSavedHorse(object pc, object whistle=OBJECT_INVALID)
{
    if ( !GetIsObjectValid(whistle) )
        whistle = InitWhistle(pc);
    DeleteLocalString(whistle, "SAVED_RESREF");
    DeleteLocalString(whistle, "SAVED_NAME");
    DeleteLocalInt(whistle, "SAVED_APPEARANCE");
}

int CheckHorseSaved(object pc, object whistle=OBJECT_INVALID)
{
    if ( !GetIsObjectValid(whistle) )
        whistle = InitWhistle(pc);
    string resref = GetLocalString(whistle, "SAVED_RESREF");
    string name = GetLocalString(whistle, "SAVED_NAME");
    int app = GetLocalInt(whistle, "SAVED_APPEARANCE");

    if (resref == "" || name == "" || app == 0)
    {
        return FALSE;
    }
    return TRUE;
}

// copy saved vars from oItem to oPC's skin IFF mounted
void CopyVarsToSkin(object oPC, object oItem)
{
    int mounted = GetLocalInt(oItem,"bX3_IS_MOUNTED");
    DebugMessage("[wog_horse_inc] CopyVarsToSkin: bX3_IS_MOUNTED = " + IntToString(mounted));
    SetSkinInt(oPC,"bX3_IS_MOUNTED", mounted);
    if (mounted)
    {
        // commented out the things I know are not needed
        DebugMessage("[wog_horse_inc] CopyVarsToSkin: " + GetName(oPC) + " is mounted");
        SetSkinString(oPC,"sX3_HorseResRef",GetLocalString(oItem,"sX3_HorseResRef"));
        SetSkinString(oPC,"sX3_HorseMountTag",GetLocalString(oItem,"sX3_HorseMountTag"));
        //SetLocalString(oPC,"sX3_HorseMountScript",GetLocalString(oItem,"sX3_HorseMountScript"));
        SetLocalString(oPC,"X3_HORSE_PREMOUNT_SCRIPT",GetLocalString(oItem,"X3_HORSE_PREMOUNT_SCRIPT"));
        SetLocalString(oPC,"X3_HORSE_POSTMOUNT_SCRIPT",GetLocalString(oItem,"X3_HORSE_POSTMOUNT_SCRIPT"));
        //SetSkinString(oPC,"X3_HORSE_PREDISMOUNT_SCRIPT",GetLocalString(oItem,"X3_HORSE_PREDISMOUNT_SCRIPT"));
        SetSkinString(oPC,"X3_HORSE_POSTDISMOUNT_SCRIPT",GetLocalString(oItem,"X3_HORSE_POSTDISMOUNT_SCRIPT"));

        // this was commented out in x3_inc_horse
        //SetSkinInt(oPC,"X3_HORSE_APPEARANCE",GetLocalInt(oItem,"X3_HORSE_APPEARANCE"));

        SetLocalInt(oPC,"X3_HORSE_TAIL",GetLocalInt(oItem,"X3_HORSE_TAIL"));
        SetLocalInt(oPC,"X3_HORSE_NULL_APPEARANCE",GetLocalInt(oItem,"X3_HORSE_NULL_APPEARANCE"));
        SetSkinInt(oPC,"nX3_HorseRiderAppearance",GetLocalInt(oItem,"nX3_HorseRiderAppearance"));
        SetSkinInt(oPC,"nX3_HorseRiderPhenotype",GetLocalInt(oItem,"nX3_HorseRiderPhenotype"));
        SetSkinInt(oPC,"nX3_StoredFootstep",GetLocalInt(oItem,"nX3_StoredFootstep"));
        SetLocalInt(oPC,"X3_NO_MOUNT_ANIMATE",GetLocalInt(oItem,"X3_NO_MOUNT_ANIMATE"));
        SetLocalInt(oPC,"nX3_PALADIN_UNSUMMON",GetLocalInt(oItem,"nX3_PALADIN_UNSUMMON"));
        SetLocalInt(oPC,"nX3_HorsePortrait",GetLocalInt(oItem,"nX3_HorsePortrait"));
        //SetLocalInt(oPC,"nX3_RiderHP",GetLocalInt(oItem,"nX3_RiderHP"));
        //SetSkinInt(oPC,"nX3_HorseHP",GetLocalInt(oItem,"nX3_HorseHP"));

        // bX3_HORSE_MODIFIERS appears to be missing from default save/restore
        //SetLocalInt(oPC,"bX3_HORSE_MODIFIERS", GetLocalInt(oItem, "bX3_HORSE_MODIFIERS"));

        SetSkinInt(oPC,"nX3_HorseRiderTail",GetLocalInt(oItem, "nX3_HorseRiderTail"));
        if (GetLocalInt(GetModule(),"X3_HORSE_ENABLE_SADDLEBAGS"))
            SetLocalInt(oPC,"bX3_HAS_SADDLEBAGS",GetLocalInt(oItem,"bX3_HAS_SADDLEBAGS"));
        //if (HorseGetIsMounted(oPC)
        //    && GetStringLeft(GetSkinString(oPC,"sX3_HorseResRef"),GetStringLength(HORSE_PALADIN_PREFIX))==HORSE_PALADIN_PREFIX)
        //    AssignCommand(oPC,HORSE_SupportMonitorPaladinUnsummon(oPC));
    }
}

void CopyVarsFromSkin(object oPC, object oItem)
{
    // commented out the things I know are not needed
    DebugMessage("[wog_horse_inc] CopyVarsFromSkin: " + GetName(oPC));
    SetLocalString(oItem,"sX3_HorseResRef",GetSkinString(oPC,"sX3_HorseResRef"));
    SetLocalString(oItem,"sX3_HorseMountTag",GetSkinString(oPC,"sX3_HorseMountTag"));
    //SetLocalString(oItem,"sX3_HorseMountScript",GetLocalString(oPC,"sX3_HorseMountScript"));
    SetLocalString(oItem,"X3_HORSE_PREMOUNT_SCRIPT",GetLocalString(oPC,"X3_HORSE_PREMOUNT_SCRIPT"));
    SetLocalString(oItem,"X3_HORSE_POSTMOUNT_SCRIPT",GetLocalString(oPC,"X3_HORSE_POSTMOUNT_SCRIPT"));
    //SetLocalString(oItem,"X3_HORSE_PREDISMOUNT_SCRIPT",GetSkinString(oPC,"X3_HORSE_PREDISMOUNT_SCRIPT"));
    SetLocalString(oItem,"X3_HORSE_POSTDISMOUNT_SCRIPT",GetSkinString(oPC,"X3_HORSE_POSTDISMOUNT_SCRIPT"));

    // this was commented out in x3_inc_horse
    //SetLocalInt(oItem,"X3_HORSE_APPEARANCE",GetSkinInt(oPC,"X3_HORSE_APPEARANCE"));

    SetLocalInt(oItem,"X3_HORSE_TAIL",GetLocalInt(oPC,"X3_HORSE_TAIL"));
    SetLocalInt(oItem,"X3_HORSE_NULL_APPEARANCE",GetLocalInt(oPC,"X3_HORSE_NULL_APPEARANCE"));
    SetLocalInt(oItem,"nX3_HorseRiderAppearance",GetSkinInt(oPC,"nX3_HorseRiderAppearance"));
    SetLocalInt(oItem,"nX3_HorseRiderPhenotype",GetSkinInt(oPC,"nX3_HorseRiderPhenotype"));
    SetLocalInt(oItem,"nX3_StoredFootstep",GetSkinInt(oPC,"nX3_StoredFootstep"));
    SetLocalInt(oItem,"X3_NO_MOUNT_ANIMATE",GetLocalInt(oPC,"X3_NO_MOUNT_ANIMATE"));
    SetLocalInt(oItem,"nX3_PALADIN_UNSUMMON",GetLocalInt(oPC,"nX3_PALADIN_UNSUMMON"));
    SetLocalInt(oItem,"nX3_HorsePortrait",GetLocalInt(oPC,"nX3_HorsePortrait"));
    //SetLocalInt(oItem,"nX3_RiderHP",GetLocalInt(oPC,"nX3_RiderHP",oPC));
    //SetLocalInt(oItem,"nX3_HorseHP",GetSkinInt(oPC,"nX3_HorseHP",oPC));

    int mounted = GetSkinInt(oPC,"bX3_IS_MOUNTED");
    DebugMessage("[wog_horse_inc] CopyVarsFromSkin: bX3_IS_MOUNTED = " + IntToString(mounted));
    SetLocalInt(oItem,"bX3_IS_MOUNTED", mounted);

    // bX3_HORSE_MODIFIERS appears to be missing from default save/restore, but
    // wog_mount_post and wog_dmount_post do not use it
    //SetLocalInt(oItem,"bX3_HORSE_MODIFIERS", GetLocalInt(oPC, "bX3_HORSE_MODIFIERS"));

    SetLocalInt(oItem,"nX3_HorseRiderTail",GetSkinInt(oPC, "nX3_HorseRiderTail"));
    if (GetLocalInt(GetModule(),"X3_HORSE_ENABLE_SADDLEBAGS"))
        SetLocalInt(oItem,"bX3_HAS_SADDLEBAGS",GetLocalInt(oPC,"bX3_HAS_SADDLEBAGS"));
}

void checkAppearance(string prefix, object oRider)
{
    int nApp=GetAppearanceType(oRider);
    int nPheno=GetPhenoType(oRider);
    int nFoot=GetFootstepType(oRider);
    int nTail=GetCreatureTailType(oRider);
    DebugMessage("[wog_horse_inc] " + prefix
        + IntToString(nApp) + "," + IntToString(nPheno) + ","
        + IntToString(nFoot) + "," +IntToString(nTail));
}

void addSaddlebagIP(object item)
{
    if ( GetLocalInt(item, WOG_SADDLEBAG_IP) )
        return;
    itemproperty ip = ItemPropertyContainerReducedWeight(IP_CONST_CONTAINERWEIGHTRED_100_PERCENT);
    AddItemProperty(DURATION_TYPE_TEMPORARY, ip, item, 24*3600.0); // 24 hours real time
    SetLocalInt(item, WOG_SADDLEBAG_IP, TRUE);
    DebugMessage("[wog_horse_inc] addSaddlebagIP: " + GetName(item) + "," + GetTag(item));
}

void removeSaddlebagIP(object item)
{
    if (!GetIsObjectValid(item))
        return;
    if ( !GetLocalInt(item, WOG_SADDLEBAG_IP) )
        return;

    DebugMessage("[wog_horse_inc] removeSaddlebagIP: checking " + GetName(item) + "," + GetTag(item));
    int n = 0;
    itemproperty ip = GetFirstItemProperty(item);
    while ( GetIsItemPropertyValid(ip) )
    {
        // just remove all of them
        DebugMessage("[wog_saddlebag] removeSaddlebagIP: removing an itemproperty");
        RemoveItemProperty(item, ip);
        n++;
        ip = GetNextItemProperty(item);
    }
    DeleteLocalInt(item, WOG_SADDLEBAG_IP);
    DebugMessage("[wog_horse_inc] removeSaddlebagIP: removed " + IntToString(n) + " itemproperty(s)");
}

// apply/remove saddlebag bonuses
void SetSaddlebagEffect(object rider)
{
    int mounted = HorseGetIsMounted(rider);
    object item = GetFirstItemInInventory(rider);
    int nf = 0;
    int n = 0;
    while ( GetIsObjectValid(item) )
    {
        if (GetTag(item) == "wog_saddlebag")
        {
            nf++;
            if (mounted && n < 2) // just use the first two we find
            {
                addSaddlebagIP(item);
                n++;
            }
            else
            {
                if (mounted && n == 2)
                    FloatingTextStringOnCreature("You steed can only carry two saddlebags", rider);
                removeSaddlebagIP(item);
            }
        }
        item = GetNextItemInInventory(rider);
    }
    DebugMessage("[wog_horse_inc] SetSaddlebagEffect: found " + IntToString(nf) + " saddlebags");
}

//:: void main (){}
