
//#include "x2_i0_spells"
#include "prc_x2_itemprop"
#include "prc_inc_racial"

int computeDC(object item, int incPerHit);
int attackerSavingThrow(object item, object pc);
int DestroyNotDrop(object oAttacker, object oWeapon);

void main()
{
    // Standard AI:
    ExecuteScript("x2_def_attacked", OBJECT_SELF);

    object oPC = GetLastAttacker();
    //PrintString("[noc_remorhazhit] attacker: " + GetName(oPC)
    //    + " distance: " + FloatToString(GetDistanceBetween(oPC, OBJECT_SELF)));

    object wpn = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oPC);
    object wpn2 = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oPC);
    if (GetIsObjectValid(wpn2) && IPGetIsMeleeWeapon(wpn2) )
    {
        if (d6() > 4)
            wpn = wpn2;
    }

    if ( GetIsObjectValid(wpn) && IPGetIsMeleeWeapon(wpn) )
    {
        // Skip plot weapons.
        if ( GetPlotFlag(wpn)  ||  GetItemCursedFlag(wpn) )
        {
            PrintString("[noc_remorhazhit] weapon is marked plot: " + GetName(wpn));
            return;
        }

        // Roll a save
        int bSave = attackerSavingThrow(wpn, oPC);
        if ( GetIsPC(oPC) )
        {
            string sMsg = "Your "+GetName(wpn)+" sizzles a bit as it strikes the blood of the beast and";
            sMsg += bSave ? " is almost too hot to hold!" : " is too hot to hold!";
            SendMessageToPC(oPC, sMsg);
        }
        if ( bSave )
            return;

        // Dispose of the weapon.
        if ( DestroyNotDrop(oPC, wpn) )
            DestroyObject(wpn);
        else
        {
            // find or create a snowdrift
            object drop = GetNearestObjectByTag("noc_snowdrift", oPC);
            if ( GetIsObjectValid(drop) )
            {
                // check how close
                if ( GetDistanceBetween(oPC, drop) > 1.0) // d>1.0m, do not re-use
                    drop = OBJECT_INVALID;
            }
            if ( !GetIsObjectValid(drop) )
                drop = CreateObject(OBJECT_TYPE_PLACEABLE, "noc_snowdrift", GetLocation(oPC));

            //PrintString("[noc_remorhazhit] dropping " + GetName(wpn));
            AssignCommand(drop, ActionTakeItem(wpn, oPC));
        }
    }
}

int DestroyNotDrop(object oAttacker, object oWeapon)
{
    // Do not drop weapons gained via polymorph.
    if ( PRCGetHasEffect(EFFECT_TYPE_POLYMORPH, oAttacker) )
        return TRUE;

    // NPCs should not drop non-droppable weapons.
    if ( !GetIsPC(oAttacker)  &&  !GetDroppableFlag(oWeapon) )
        return TRUE;

    // Other weapons can drop.
    return FALSE;
}

int computeDC(object item, int incPerHit)
{
    // count/add temporary effect
    int numHits = 0;
    effect e = GetFirstEffect(item);
    while ( GetIsEffectValid(e) )
    {
        object tc = GetEffectCreator(e);
        //PrintString("[noc_remorhazhit] found effect by: "
        //    + GetName(tc) + "," + GetTag(tc));
        //if (tc == creator)
        if ( GetSubString(GetTag(tc), 0, 12) == "noc_remorhaz" )
            numHits++;
        e = GetNextEffect(item);
    }
    // add another
    itemproperty iprop = ItemPropertyLight(IP_CONST_LIGHTBRIGHTNESS_DIM, IP_CONST_LIGHTCOLOR_RED);
    AddItemProperty(DURATION_TYPE_TEMPORARY, iprop, item, RoundsToSeconds(10));

    int dc = 10 + numHits*incPerHit; // eg 10, 10+inc, 10+2*inc, ...
    //PrintString("[noc_remorhazhit] numHits=" + IntToString(numHits) + " DC=" + IntToString(dc));
    return dc;
}

int attackerSavingThrow(object item, object attacker)
{
    int dc = computeDC(item, 3);
    if ( MyPRCGetRacialType(attacker) == RACIAL_TYPE_CONSTRUCT)
        // not sensitive to heated weapons, auto-success
        return TRUE;

    // BBoD
    if (GetResRef(item) == "it_wpblkblade001")
        // not sensitive to heated weapons, auto-success
        return TRUE;

    // default: save vs fire
    return FortitudeSave(attacker, dc, SAVING_THROW_TYPE_FIRE);
}

