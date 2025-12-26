// hgc_respawn: custom respawn script for hill giant's capturing a PC

#include "nw_i0_plot"
#include "x2_inc_switches"
#include "prc_x2_itemprop"
#include "_ss_include"
#include "wog_speed_inc"

const string destTag = "WP_HillGiantCell_";
void doLootStrip(object pc, object wp);
object getSpecialRespawnWP(object pc);

void main()
{
    object pc = GetLastRespawnButtonPresser();
    object wp = getSpecialRespawnWP(pc);
    if (!GetIsObjectValid(wp))
    {
        return;
    }
    // make sure the hill giant guard spawns are reset: have to have guards
    // if we have prisoners
    object area = GetArea(wp);
    int num = GetNumSpawnPoints(area);
    int i = SP_START;
    while (i <= num)
    {
        object wp = GetSpawnPoint(area, i);
        DeleteLocalInt(wp, "LastDeath");
        i++;
    }

    // apply standard respawn: 1 hp and remove/restore effects
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectResurrection(), pc);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(1), pc);
    RemoveEffects(pc);
    RemoveBootEffect(pc, FALSE);

    AssignCommand(pc, ActionJumpToObject(wp));
    doLootStrip(pc, wp);

    DelayCommand(4.0f, FloatingTextStringOnCreature("I'm not quite dead...", pc));
}

object getSpecialRespawnWP(object pc)
{
    object area = GetArea(pc);
    PrintString("[_mod_onrespawn] " + GetName(pc) + " respawned in " + GetName(area));

    string tag = destTag + IntToString(d2());
    object wp = GetWaypointByTag(tag);
    if ( GetIsObjectValid(wp) )
        PrintString("[_mod_onrespawn] found custom respawn location: " + destTag);
    return wp;
}

void removeTempIP(object item)
{
    // remove ALL existing properties
    itemproperty ip = GetFirstItemProperty(item);
    while (GetIsItemPropertyValid(ip))
    {
        if (GetItemPropertyDurationType(ip) == DURATION_TYPE_TEMPORARY)
            RemoveItemProperty(item, ip);
        ip = GetNextItemProperty(item);
    }
}

void doLootStrip(object pc, object wp)
{
    string s = GetLocalString(wp, "LOOT_STRIP_CONTAINER");
    object container = GetObjectByTag(s);
    if ( GetIsObjectValid(container) )
    {
        PrintString("[hgc_respawn] stripping " + GetName(pc) + " -> " + s);
        // right hand
        object item = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, pc);
        if (GetIsObjectValid(item) )
        {
            PrintString("[hgc_respawn] stripping " + GetName(item) + " -> " + s);
            removeTempIP(item);
            object item2 = CopyItem(item, container, TRUE);
            SetIdentified(item2, TRUE);
            DestroyObject(item);
        }
        // left hand
        item = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, pc);
        if (GetIsObjectValid(item) )
        {
            PrintString("[hgc_respawn] stripping " + GetName(item) + " -> " + s);
            removeTempIP(item);
            object item2 = CopyItem(item, container, TRUE);
            SetIdentified(item2, TRUE);
            DestroyObject(item);
        }
        // weapons in inventory
        item = GetFirstItemInInventory(pc);
        while ( GetIsObjectValid(item) )
        {
            if ( IPGetIsMeleeWeapon(item) || IPGetIsRangedWeapon(item) )
            {
                PrintString("[hgc_respawn] stripping " + GetName(item) + " -> " + s);
                removeTempIP(item);
                object item2 = CopyItem(item, container, TRUE);
                SetIdentified(item2, TRUE);
                DestroyObject(item);
            }
            item = GetNextItemInInventory(pc);
        }
    }
}
