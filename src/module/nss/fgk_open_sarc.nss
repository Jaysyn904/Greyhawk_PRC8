
#include "noc_loot_inc"

const string SKEL_COUNTER = "FGK_counter";
const string SKEL_RESREF = "fgk_skeleton";
const string SPAWN_TAG = "_ss_DoCleanup";
const int MAX_SKEL = 8;

void doSpawn(int num);
void resetCounter(object wp)
{
    DeleteLocalInt(wp, SKEL_COUNTER);
}

void main()
{
    object container = OBJECT_SELF;

    if ( GetLooted(container) )
       return;

    object oLastOpener = GetLastOpener();
    int max = GetLocalInt(container, "MAX_LEVEL");
    GenerateMediumTreasure(oLastOpener, container, max);

    SetLooted(container);
    ShoutDisturbed();

     // 9 sarcs, 66% chance to spawn and increment: on average they
     // spawn 5 or 6 if trying to open all sarcs... 2^5 = 16 skels
    if (d100() > 66)
        return;

    object wp = GetNearestObjectByTag(SKEL_COUNTER, container);
    int cur = GetLocalInt(wp, "CUR_COUNT");
    if (cur == 0)
    {
        cur = 1;
        // on first activation, prep a reset to settle down after 15 min
        DelayCommand(900.0,resetCounter(wp));
    }
    else
        cur *= 2;
    if (cur > MAX_SKEL)
        cur = MAX_SKEL;
    SetLocalInt(wp, "CUR_COUNT", cur);
    doSpawn(cur);
}

void doSpawn(int num)
{
    int i = 0;
    object sloc = GetNearestObjectByTag("FGK_skeleton");
    location loc = GetLocation(sloc);
    while ( i<num )
    {
        object creature = CreateObject(OBJECT_TYPE_CREATURE, SKEL_RESREF,
                  loc, TRUE, SPAWN_TAG);
        if ( GetIsObjectValid(creature) )
            PrintString("[fgk_open_sarc] created: " + SKEL_RESREF);
        else
            PrintString("[fgk_open_sarc] failed to create: " + SKEL_RESREF);
        i++;
    }
}
