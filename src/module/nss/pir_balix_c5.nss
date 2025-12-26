// condition 5: on pirate island
const string AREA_TAG = "pir_island";
int StartingConditional()
{
    object pc = GetPCSpeaker();
    return (GetTag(GetArea(pc)) == AREA_TAG);
}
