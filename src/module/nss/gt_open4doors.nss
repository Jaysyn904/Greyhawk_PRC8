#include "nw_i0_tool"

int StartingConditional()
{

    // Make sure the PC speaker has these items in their inventory
    if(!HasItem(GetPCSpeaker(), "StrangeKeyNE"))
        return FALSE;
    if(!HasItem(GetPCSpeaker(), "StrangeKeyNew"))
        return FALSE;
    if(!HasItem(GetPCSpeaker(), "StrangeKeySE"))
        return FALSE;
    if(!HasItem(GetPCSpeaker(), "StrangeKeySW"))
        return FALSE;

    return TRUE;
}
