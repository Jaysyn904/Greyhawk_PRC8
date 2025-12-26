#include "_ss_include"

void main()
{
    object enc = OBJECT_SELF;
    object ent = GetEnteringObject();
    if ( !GetCausesSpawn(ent) )
        return;

    int cur = GetEncounterSpawnsCurrent(enc);
    int max = GetEncounterSpawnsMax(enc);
    int active = GetEncounterActive(enc);
    PrintString("[noc_enc_enter] START cur="+IntToString(cur)
        + " max="+IntToString(max)
        + " active="+IntToString(active));
    object area = GetArea(enc);

    // only do this once until cleanup
    if ( !AcquireMutex(enc) )
    {
        PrintString("[noc_enc_enter] !AcquireMutex - DONE");
        return;
    }

    // force init of encounter indices: could be in area OnEnter
    GetNumEncounters(area);
    int self = GetLocalInt(enc, "EncounterIndex");
    PrintString("[noc_enc_enter] encounter index: " + IntToString(self));

    int numSpawns = 0;
    int n = 1;
    object creature = GetNearestCreature(CREATURE_TYPE_IS_ALIVE, TRUE, enc, n);
    while ( GetIsObjectValid(creature) )
    {
        if ( GetIsEncounterCreature(creature) )
        {
            int creator = GetLocalInt(creature, "EncCreator");
            if ( creator == 0)
            {
                SetLocalInt(creature, "EncCreator", self);
                numSpawns++;
                PrintString("[noc_enc_enter] found new spawn: encounter " + IntToString(self) + " created " + GetTag(creature));
            }
            else
            {
                PrintString("[noc_enc_enter] found existing creature: " + GetTag(creature) + " - created by " + IntToString(creator));
            }
        }
        n++;
        creature = GetNearestCreature(CREATURE_TYPE_IS_ALIVE, TRUE, enc, n);
    }
    SetLocalInt(enc, "NumSpawns", numSpawns);
    DeleteLocalInt(enc, "NumSurvivors");
    // the engine puts current up by +1
    SetEncounterSpawnsMax(0, enc); // disable until area is cleaned: 1 -> 0
    PrintString("[noc_enc_enter] encounter " + IntToString(self) + " created " + IntToString(numSpawns) + " creatures");
    PrintString("[noc_enc_enter] DONE");
}
