// Adds variery to conversations between NPC's.
// PC's will not be affected, but NPC's will only have a
// 1 in 2 shot of using this response.

int StartingConditional()
{
    return GetIsPC(GetPCSpeaker())  ||  Random(2) == 0;
}
