// OnEnter script for animating the Inverness bugbears.


#include "nw_i0_generic"


void main()
{
    object oPC = GetEnteringObject();

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;

    effect eVFX = EffectVisualEffect(VFX_IMP_BREACH);
    object oStatue;
    object oSpawn;
    location lTarget;

    // We need to find 4 statues to transform to bugbears.
    int nCount = 0;
    int nBugbear = 1;
    while ( nCount < 4  &&  nBugbear <= 16 )
    {
        // Try the next statue.
        oStatue = GetObjectByTag("PLC_Bugbear" + IntToString(nBugbear));
        if ( oStatue != OBJECT_INVALID )
        {
            lTarget = GetLocation(oStatue);

            // Spiffy effects as the statue disappears.
            ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVFX, lTarget);
            DestroyObject(oStatue);

            // Create a creature.
            if ( nBugbear == 5 )
                oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "nw_bugbearboss", lTarget);
            else
                oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "gt_bugbear", lTarget);
            // The creature attacks! Or tries to, at least.
            SetIsTemporaryEnemy(oPC, oSpawn);
            AssignCommand(oSpawn, ActionWait(1.0)); // Otherwise the computer is too fast for good appearances.
            AssignCommand(oSpawn, ActionMoveToObject(oPC, TRUE, 5.0));
            if ( GetObjectSeen(oPC, oSpawn) )   // If not true at the moment, then the AI shuld handle things adequately.
                AssignCommand(oSpawn, ActionDoCommand(DetermineCombatRound(oPC)));
            else
                AssignCommand(oSpawn, ActionDoCommand(SetActionMode(oSpawn, ACTION_MODE_DETECT, TRUE)));

            // Update the count.
            nCount++;
        }

        // Next bugbear.
        nBugbear++;
    }
}

