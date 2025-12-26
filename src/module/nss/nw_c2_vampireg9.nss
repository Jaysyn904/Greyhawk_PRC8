//::///////////////////////////////////////////////
//:: NW_C2_VAMPIREG9.nss
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Vampire gas, when spawned in tries to
    move coffin with same name as self
*/
//:://////////////////////////////////////////////
//:: Created By:  Brent
//:: Created On:   January 2002
//:://////////////////////////////////////////////

const float BACKUP_DELAY = 120.0;   // After this many seconds, assume pathfinding is blocked.
const float SPAWN_DELAY  =   6.0;   // The number of seconds between arriving at the coffin and the vampire reforming.


// Locate a coffin from which to revive.
object FindNearestCoffin();
// Final death occurs.
void GasDies();
// Go to the specified coffin and revivify.
void RetreatTo(object oCoffin);
// Revivify into a vampire.
void Revivify(object oCoffin);
// Recreate the vampire from which this came.
// nVFX is applied instantly, so should be FNF or IMP.
object SpawnVampire(int nVFX);


void main()
{
    // Try to revive to the same coffin as before.
    object oCoffin = GetLocalObject(OBJECT_SELF, "NW_L_MYCOFFIN");
    if ( !GetIsObjectValid(oCoffin)  ||  GetArea(oCoffin) != GetArea(OBJECT_SELF) )
        // That's OK, check for something suitable nearby.
        oCoffin = FindNearestCoffin();

    // Retreat and reform.
    RetreatTo(oCoffin);
}

// Locate a coffin from which to revive.
// Returns a valid object (in the same area) or OBJECT_INVALID.
object FindNearestCoffin()
{
    object oGas = OBJECT_SELF;
    string sTag = GetTag(oGas);
    object oCoffin = OBJECT_INVALID;

    // Look for the nearest placeable (not a creature) that shares our tag.
    int nNth = 0;
    do
        oCoffin = GetNearestObjectByTag(sTag, oGas, ++nNth);
    while ( OBJECT_INVALID != oCoffin  &&
            OBJECT_TYPE_PLACEABLE != GetObjectType(oCoffin) );

    // At this point, either oCoffin is OBJECT_INVALID or it is a placeable.
    return oCoffin;
}

// Final death occurs.
void GasDies()
{
    object oGas = OBJECT_SELF;

    // Bring back the vampire so the killer can get appropriate experience.
    object oVamp = SpawnVampire(VFX_FNF_GAS_EXPLOSION_EVIL);
    SetLocalInt(oVamp, "I_AM_DOOMED", TRUE); // Flag final death.
    SetCommandable(FALSE, oVamp);

    // Recall the killer.
    object oKiller = GetLocalObject(oGas, "NW_L_MYKILLER");
    if ( !GetIsObjectValid(oKiller) ) {
        object oArea = GetArea(oGas);
        WriteTimestampedLogEntry("nw_c2_vampireg9: " +
                                 GetName(oVamp) + " in area " +
                                 GetName(oArea) + " [" + GetTag(oArea) + "]" +
                                 " has died without a killer.");
        oKiller = GetModule();
    }

    // Assign the kill.
    AssignCommand(oKiller,
        ApplyEffectToObject(DURATION_TYPE_INSTANT, SupernaturalEffect(EffectDeath(TRUE)), oVamp));

    // Remove ourselves.
    SetPlotFlag(oGas, FALSE);
    DestroyObject(oGas, 0.3);
}

// Go to the specified coffin and revivify.
void RetreatTo(object oCoffin)
{
    if ( OBJECT_INVALID == oCoffin ) {
        // No coffin available. We're done for!
        GasDies();
        return;
    }

    ActionMoveToObject(oCoffin, FALSE, 3.0);    //* moving this number too close will make this break
    ActionPlayAnimation(ANIMATION_LOOPING_CONJURE1, 1.0, SPAWN_DELAY);
    ActionDoCommand(Revivify(oCoffin));
    SetCommandable(FALSE);
    // Backup plan -- in case of being blocked.
    DelayCommand(BACKUP_DELAY, Revivify(oCoffin));
}

// Revivify into a vampire.
void Revivify(object oCoffin)
{
    object oGas = OBJECT_SELF;

    // Destroying the coffin before we get there is legitimate, but we might
    // have another place to which to run.
    if ( !GetIsObjectValid(oCoffin) ) {
        SetCommandable(TRUE);
        RetreatTo(FindNearestCoffin());
        return;
    }

    // Bring forth the vampire.
    object oVamp = SpawnVampire(VFX_FNF_SUMMON_UNDEAD);
    SetLocalObject(oVamp, "NW_L_MYCOFFIN", oCoffin);
    // Trigger a hostile response. (Using a signal means I don't have to #include the AI.)
    SignalEvent(oVamp, EventSpellCastAt(GetLocalObject(oGas, "NW_L_MYKILLER"), -1));
    // Remove ourselves.
    SetPlotFlag(oGas, FALSE);
    DestroyObject(oGas, 0.3);
}

// Recreate the vampire from which this came.
// nVFX is applied instantly, so should be FNF or IMP.
object SpawnVampire(int nVFX)
{
    object oGas = OBJECT_SELF;
    location lGas = GetLocation(oGas);

    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(nVFX), lGas);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectCutsceneGhost(), oGas);
    return CreateObject(OBJECT_TYPE_CREATURE, GetLocalString(oGas, "NW_L_MYCREATOR"), lGas, FALSE, GetTag(oGas));
}

