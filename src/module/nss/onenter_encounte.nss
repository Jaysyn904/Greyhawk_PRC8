// OnEnter script for encounters.
// If this is used for all encounters in an area, all encounter creatures
// will be marked with their spawning encounter object, so the encounter
// can be reset by the cleanup script.


void main()
{
    object oEncounter = OBJECT_SELF;
    int nCount = 0;

    if ( !GetEncounterActive()  ||  GetLocalInt(oEncounter, "WoG_MySpawns") > 0 )
        // We already have creatures out there, so we did not just spawn more.
        // Save some effort and abort.
        return;

    // Look for encounter creatures that are not marked yet.
    object oCreature = GetFirstObjectInArea();
    while ( oCreature != OBJECT_INVALID )
    {
        // Is this an unmarked encounter creature?
        if ( GetIsEncounterCreature(oCreature) )
            if ( GetLocalObject(oCreature, "WoG_MySpawner") == OBJECT_INVALID )
            {
                SetLocalObject(oCreature, "WoG_MySpawner", oEncounter);
                nCount++;
            }
        // Update the loop.
        oCreature = GetNextObjectInArea();
    }

    if ( nCount > 0 )
        // Record the number of creatures spawned
        SetLocalInt(oEncounter, "WoG_MySpawns", nCount);
}

