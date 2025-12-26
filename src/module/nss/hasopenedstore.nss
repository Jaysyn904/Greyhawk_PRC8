// HasOpenedStore.nss
//
// This dialog conditional checks whether a PC has opened a store using the
// NPC speaker before. It works by checking whether an appraise check has
// been done before (see gplotAppraiseOpenStore in nw_i0_plot), so there are
// some caveats.
//
// It will return FALSE if the PC has spoken to the NPC speaker but not done
// an appraise check. Also, if a new (respawned) instance of the NPC is
// speaking, then the previous appraise check will not be found and FALSE
// will be returned. This can happen when, for instance, an NPC merchant is
// spawned in the area each time PCs show up and despawned when they leave.

int StartingConditional()
{
    // The unique hex string that the NPC speaker has
    string sHexTag = ObjectToString(OBJECT_SELF);
    object oPC = GetPCSpeaker();
    return ( GetLocalInt(oPC, "X0_APPRAISEVISITED"+sHexTag) != 0 );
}
