// condition 3: spotted pirate ship
const string AREA_TAG = "pir_shipahoy";
int StartingConditional()
{
    object pc = GetPCSpeaker();
    return (GetTag(GetArea(pc)) == AREA_TAG);
}
