// Actions taken -- pick up a rope.

#include "crp_inc_rope"

void main()
{
    object oRopeTop = OBJECT_SELF;
    object oPC = GetPCSpeaker();

    // Animate the picking up of the rope.
    AssignCommand(oPC, ActionMoveToObject(oRopeTop));
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 2.0));
    AssignCommand(oPC, ActionDoCommand(GatherRope(oRopeTop)));
}
