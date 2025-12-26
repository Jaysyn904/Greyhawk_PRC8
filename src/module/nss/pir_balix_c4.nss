// condition 4: on pirate ship
const string AREA_TAG = "pir_seabattle";
int StartingConditional()
{
    object pc = GetPCSpeaker();
    return (GetTag(GetArea(pc)) == AREA_TAG);
}
