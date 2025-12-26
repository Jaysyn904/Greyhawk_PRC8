// hcr3
// deathcorpse placeable
// sr6.1
// streamlined code.
// sr5
//hc_dc_close
// Called by the Death Corpse itself.
// Deletes the corpse if emptied.
#include "hc_inc_dcorpse"
#include "hc_inc"


void main()
{
    object oDC=OBJECT_SELF;
    object oPlayerCorpse = GetLocalObject(oDC,"PlayerCorpse");
    // If im empty, destroy me.
    if ( GetFirstItemInInventory(oDC) == OBJECT_INVALID )
    {
       // copy to fugue for later retrieval.
       CopyToFugue(oDC);
       DestroyObject(oDC, 0.5);
    }
}
