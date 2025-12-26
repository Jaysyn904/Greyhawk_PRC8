// OnDeath script for the rope placeables.
// This ensures that the linked placeable is also destroyed.

#include "crp_inc_rope"

void main()
{
    DestroyObject(GetLocalObject(OBJECT_SELF, ROPE_LV_LINK));
}
