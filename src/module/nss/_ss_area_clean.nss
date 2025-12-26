#include "_ss_include"

const int dbg2 = FALSE;

void cleanItem(object o, float delay)
{
    if ( GetIsObjectValid(o) )
    {
        if (dbg||dbg2) PrintString("[_ss_area_clean.cleanInventory] destroy: "
            + GetName(o) + "," + GetTag(o) + "," + GetResRef(o));
        ForceDestroyObject(o, delay);
    }
}
void cleanInventory(object obj, float delay=0.1f)
{
    if ( !GetHasInventory(obj) )
        return;

    if (dbg||dbg2) PrintString("[_ss_area_clean.cleanInventory: content]");
    object o = GetFirstItemInInventory(obj);
    while (GetIsObjectValid(o))
    {
        cleanItem(o, delay);
        o = GetNextItemInInventory(obj);
    }
    if (dbg||dbg2) PrintString("[_ss_area_clean.cleanInventory: slots]");
    cleanItem( GetItemInSlot(INVENTORY_SLOT_ARMS, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_ARROWS, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_BELT, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_BOLTS, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_BOOTS, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_BULLETS, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_CARMOUR, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_CHEST, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_CLOAK, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_CWEAPON_B, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_CWEAPON_L, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_CWEAPON_R, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_HEAD, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_LEFTHAND, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_LEFTRING, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_NECK, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, obj), delay );
    cleanItem( GetItemInSlot(INVENTORY_SLOT_RIGHTRING, obj), delay );
    if (dbg||dbg2) PrintString("[_ss_area_clean.cleanInventory: done]");
}

void cleanSpawns(object area)
{
    PrintString("[_ss_area_clean.cleanSpawns] cleaning " + GetName(area));
    int num = GetNumSpawnPoints(area);
    int i = SP_START;
    while (i <= num)
    {
        object wp = GetSpawnPoint(area, i);
        int isPlaceable = GetLocalInt(wp, "SpawnPlaceable");
        if ( GetIsObjectValid(wp) )
        {
            if ( GetLocalInt(wp, "WasSpawned") )
            {
                DeleteLocalInt(wp, "WasSpawned");
                string spawnTag = GetSpawnTag(wp, i);

                // check if creature exists, destroy it and record state
                // note: with multiple creatures on the same patrol they have
                // the same tag, so if some patrollers are killed then a random
                // some will get marked killed and others will respawn... likely
                // the whole patrol gets killed so should not be noticeable to players
                int n = 1;
                object obj = GetNearestObjectByTag(spawnTag, wp, n);
                while ( GetIsObjectValid(obj) && GetLocalInt(obj, "BeingDestroyed") )
                {
                    // multiple matches of tag for patrol creatures and previous
                    // DestroyObject not completed yet
                    if (dbg) PrintString("[_ss_area_clean.cleanSpawns] " + spawnTag + ": BeingDestoyed=TRUE, looking for another");
                    n++;
                    obj = GetNearestObjectByTag(spawnTag, wp, n);
                }
                if ( GetIsObjectValid(obj) )
                {
                    string resref = GetResRef(obj);
                    if (dbg||dbg2) PrintString("[_ss_area_clean.cleanSpawns] ("+IntToString(i)+") " + spawnTag + " is valid");
                    if ( isPlaceable  )
                    {
                        if (GetLocalInt(obj, "LOOTED"))
                        {
                            // dead or looted: note time
                            if (dbg||dbg2) PrintString("[_ss_area_clean.cleanSpawns] " + spawnTag + " is LOOTED, setting LastDeath");
                            SetLocalInt(wp, "LastDeath", GetAbsoluteHour());
                            // undo random spawn settings
                            DeleteLocalInt(wp, "LastTableRoll");
                            int sr = GetLocalInt(wp, "LastSpawnRate");
                            if (sr != 0)
                                SetLocalInt(wp, "SpawnRate", sr);
                            DeleteLocalInt(wp, "LastSpawnRate");
                        }
                        if (dbg||dbg2) PrintString("[_ss_area_clean.cleanSpawns] spawn " + spawnTag + "," + resref + " exists, destroying");
                        SetLocalInt(obj, "BeingDestroyed", TRUE);
                        DestroyObject(obj, 0.2);
                    }
                    else // creature
                    {
                        if ( GetIsDead(obj) )
                        {
                            // dead or looted: note time
                            if (dbg||dbg2) PrintString("[_ss_area_clean.cleanSpawns] " + spawnTag + " is DEAD, setting LastDeath");
                            SetLocalInt(wp, "LastDeath", GetAbsoluteHour());
                            // undo random spawn settings
                            DeleteLocalInt(wp, "LastTableRoll");
                            int sr = GetLocalInt(wp, "LastSpawnRate");
                            if (sr != 0)
                                SetLocalInt(wp, "SpawnRate", sr);
                            DeleteLocalInt(wp, "LastSpawnRate");
                            SetLocalInt(obj, "BeingDestroyed", TRUE);
                            cleanInventory(obj, 0.2);
                            ForceDestroyObject(obj, 0.4); // force in case HCR corpse system in play
                        }
                        else
                        {
                            if (dbg||dbg2) PrintString("[_ss_area_clean.cleanSpawns] spawn " + spawnTag + "," + resref + " is ALIVE, destroying");
                            SetLocalInt(obj, "BeingDestroyed", TRUE);
                            DestroyObject(obj);
                        }
                        object hench = GetHenchman(obj);
                        if ( GetIsObjectValid(hench) )
                        {
                            if (dbg||dbg2) PrintString("[_ss_area_clean.cleanSpawns] found henchman " + GetResRef(hench) + ", destroying");
                            cleanInventory(hench, 0.2);
                            ForceDestroyObject(hench, 0.4);
                        }
                    }
                }
                else // completely gone, note time
                {
                    if (dbg||dbg2) PrintString("[_ss_area_clean.cleanSpawns] ("+IntToString(i)+") " + spawnTag + " is GONE, setting LastDeath");
                    SetLocalInt(wp, "LastDeath", GetAbsoluteHour());
                    // undo random spawn settings
                    DeleteLocalInt(wp, "LastTableRoll");
                    int sr = GetLocalInt(wp, "LastSpawnRate");
                    if (sr != 0)
                        SetLocalInt(wp, "SpawnRate", sr);
                    DeleteLocalInt(wp, "LastSpawnRate");
                }
            }
            else
                if (dbg||dbg2) PrintString("[_ss_area_clean.cleanSpawns] ("+IntToString(i)+") " + "was not spawned");
        }
        i++;
    }
}

void debugEncounter(int num, object enc)
{
    int cur = GetEncounterSpawnsCurrent(enc);
    int max = GetEncounterSpawnsMax(enc);
    int active = GetEncounterActive(enc);
    PrintString("[_ss_area_clean] encounter: " + IntToString(num)
        + " cur="+IntToString(cur)
        + " max="+IntToString(max)
        + " active="+IntToString(active));
}

void ActivateEncounter(int num, object enc)
{
    if (dbg||dbg2) debugEncounter(num, enc);
    PrintString("[_ss_area_clean.ActivateEncounter] reactivating encounter "
        + IntToString(num));
    // set current=0 and max=1 and reactivate
    SetEncounterSpawnsCurrent(0, enc); // reset 1 -> 0
    SetEncounterSpawnsMax(1, enc); // reset 0 -> 1
    SetEncounterActive(TRUE, enc);
    if (dbg||dbg2) debugEncounter(num, enc);
}


// cleanup encounters that used the noc_enc_enter script when triggered
void cleanEncounters(object area)
{
    PrintString("[_ss_area_clean.cleanEncounters] START");
    int numEncounters = GetLocalInt(area, "NumEncounters");
    if (numEncounters == 0)
    {
        PrintString("[_ss_area_clean.cleanEncounters] no encounters using noc_enc_enter: DONE");
        return;
    }

    // foreach encounter creature, get the encounter that created it, increment
    // the number of surviving creatures, destroy the creature
    if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] cleaning creatures...");
    object obj = GetEncounter(area, 1); // make sure it is not one of the creatures :)
    int i = 1;
    object creature = GetNearestCreature(CREATURE_TYPE_IS_ALIVE, TRUE, obj, i);
    while (GetIsObjectValid(creature))
    {
        int idx = GetLocalInt(creature, "EncCreator");
        if (idx > 0)
        {
            object enc = GetEncounter(area, idx);
            int numSurvivors = GetLocalInt(enc, "NumSurvivors");
            numSurvivors++;
            SetLocalInt(enc, "NumSurvivors", numSurvivors);
            if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] found survivor from encounter " + IntToString(idx));
            SetLocalInt(creature, "BeingDestroyed", TRUE);
            DestroyObject(creature);
        }
        else
        {
            if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] found non-encounter creature: " + GetTag(creature));
            if (FindSubString(GetStringLowerCase(GetTag(creature)),"nw_fm_") != -1
                && FindSubString(GetStringLowerCase(GetResRef(creature)),"nw_fm_") != -1)
            {
                // familiar
                SetLocalInt(creature, "BeingDestroyed", TRUE);
                DestroyObject(creature);
            }
        }
        i++;
        creature = GetNearestCreature(CREATURE_TYPE_IS_ALIVE, TRUE, obj, i);
    }
    // check all the dead creatures too
    i = 1;
    creature = GetNearestCreature(CREATURE_TYPE_IS_ALIVE, FALSE, obj, i);
    while (GetIsObjectValid(creature))
    {
        int idx = GetLocalInt(creature, "EncCreator");
        if (idx > 0)
        {
            if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] found dead spawn from encounter "
                + IntToString(idx) + ": " + GetName(creature) + "/" + GetResRef(creature));
            if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] destroy: "
                + IntToString(idx) + ": " + GetName(creature) + "/" + GetResRef(creature));
            SetLocalInt(creature, "BeingDestroyed", TRUE);
            cleanInventory(creature, 0.2);
            ForceDestroyObject(creature, 0.4);
        }
        else
        {
            if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] found dead non-encounter creature: "
                + GetName(creature) + "/" + GetResRef(creature));
            if ( !GetLocalInt(creature, "BeingDestroyed") )
            {
                SetLocalInt(creature, "BeingDestroyed", TRUE);
                cleanInventory(creature, 0.2);
                ForceDestroyObject(creature, 0.4);
            }
        }
        i++;
        creature = GetNearestCreature(CREATURE_TYPE_IS_ALIVE, FALSE, obj, i);
    }

    // foreach encounter, compare NumSpawns with NumSurvivors and decide if we should
    // reset the encounter or not
    if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] resetting encounters...");
    i = 1;
    int num = GetNumEncounters(area);
    while ( i <= num)
    {
        object enc = GetEncounter(area, i);
        int numSpawns = GetLocalInt(enc, "NumSpawns");
        int numSurvivors = GetLocalInt(enc, "NumSurvivors");
        if (numSpawns > 0) // was triggered
        {
            int activate = FALSE;
            float frac = IntToFloat(numSurvivors) / IntToFloat(numSpawns);
            if (frac < 0.1) // all killed (1/8 = 0.125 is the minimum survival
                PrintString("[_ss_area_clean.cleanEncounters] encounter " + IntToString(i) + " was cleared");
            if (frac < 0.24) // mostly killed  (1/5 = 0.2, 1/4 = 0.25)
                PrintString("[_ss_area_clean.cleanEncounters] encounter " + IntToString(i) + " was defeated");
            else if ( 0.25 <= frac && frac <= 0.75 ) // some killed
            {
                if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] some killed: re-activating encounter " + IntToString(i));
                activate = TRUE;
            }
            else if (frac > 0.9) // none killed (7/8 = 0.875 is the maximum partial survival
            {
                if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] none killed: re-activating encounter " + IntToString(i));
                activate = TRUE;
            }
            DeleteLocalInt(enc, "NumSpawns");
            DeleteLocalInt(enc, "NumSurvivors");
            if (activate)
                ActivateEncounter(i, enc);
            else
            {
                if (dbg||dbg2) debugEncounter(num, enc);
                // this delay is the amount of time (seconds) after area cleanup
                // before a defeated encounter is reactivated
                float delay = GetLocalFloat(enc, "TimeToReactivate");
                if (delay == 0.0)
                    delay = 1800.0; // half an hour default
                if (delay < 300.0)
                    delay = 300.0; // 5 minutes min
                if (dbg||dbg2) PrintString("[_ss_area_clean.cleanEncounters] reactivating encounter " + IntToString(i)
                    + " in " + FloatToString(delay) + " sec");
                DelayCommand(delay, ActivateEncounter(i, enc));
            }
        }
        ReleaseMutex(enc);
        i++;
    }
    PrintString("[_ss_area_clean.cleanEncounters] DONE");
}

// hc_inc_npccorpse: name of variables to register elements with corpse
const string HC_VAR_NPCCORPSE_BLOOD = "HC_NPCCorpse_Blood";
const string HC_VAR_NPCCORPSE_BODY  = "HC_NPCCorpse_Body";

const string HCR_CORPSE_TAG         = "HC_NPCCorpse_Corpse";

void cleanItemsByTag(object area, string tag)
{
    object o = GetFirstObjectInArea(area);
    int n = 1;
    object item = GetNearestObjectByTag(tag, o, n);
    while ( GetIsObjectValid(item) )
    {
        if (dbg||dbg2) PrintString("[_ss_area_clean.cleanItems] destroy: "
            + GetName(item) + "," + GetTag(item) + "," + GetResRef(item));
        if (tag == HCR_CORPSE_TAG)
        {
            // special cleanup of HCR corpse et al. since it is had to get
            // the HCR timer and this script to play nice together
            object blood = GetLocalObject(item, HC_VAR_NPCCORPSE_BLOOD);
            if (GetIsObjectValid(blood))
                ForceDestroyObject(blood, 0.2);
            object body = GetLocalObject(item, HC_VAR_NPCCORPSE_BODY);
            if (GetIsObjectValid(body))
            {
                cleanInventory(body, 0.1);
                ForceDestroyObject(body, 0.2);
            }
        }
        cleanInventory(item, 0.1);
        ForceDestroyObject(item, 0.5);
        n++;
        item = GetNearestObjectByTag(tag, o, n);
    }
}

void cleanItems(object area)
{
    cleanItemsByTag(area, HCR_CORPSE_TAG);
    cleanItemsByTag(area, "noc_tmp_placeable");
    cleanItemsByTag(area, "Bloodstain");

    // these are the "remains" sometimes left over from destroying items with
    // inventory
    DelayCommand(10.0, cleanItemsByTag(area, "BodyBag"));
}

void listItems(object area)
{
    object item = GetFirstObjectInArea(area);
    while ( GetIsObjectValid(item) )
    {
        if (dbg||dbg2) PrintString("[_ss_area_clean.listItems] found: "
                + GetName(item)
                + ",tag='" + GetTag(item)
                + "',resref='" + GetResRef(item)+"'");
        item = GetNextObjectInArea(area);
    }
}

void main()
{
    if (DISABLE_ALL_SPAWNS)
        return;

    object area = OBJECT_SELF;
    cleanSpawns(area);
    cleanEncounters(area);
    cleanItems(area);

    //DelayCommand(15.0, listItems(area));
}
