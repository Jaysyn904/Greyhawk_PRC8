// Action taken for SL_Bohdon: update plot to "found SL_Bohdon"

#include "x1_inc_plot"
#include "x0_i0_spawncond"

void main()
{
    // Update the plot variable.
    SetPlot("SL_BOHDON_MISSING", 50, GetPCSpeaker());
    // Set Bohdon to follow the speaker.
    SetLocalObject(OBJECT_SELF, "FOLLOWING", GetPCSpeaker());
    // Flag user-defined heartbeats.
    SetSpawnInCondition(NW_FLAG_HEARTBEAT_EVENT);
    // Keep AI level at "normal" level; needed if our rescuer has left our area.
    SetAILevel(OBJECT_SELF, AI_LEVEL_NORMAL);
}
