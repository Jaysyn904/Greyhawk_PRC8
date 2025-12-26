// condition 6: on pirate island and did not attack ship
const string AREA_TAG = "pir_island";
int StartingConditional()
{
    object pc = GetPCSpeaker();
    int attacked = GetLocalInt(pc, "PirateShipAttacked");
    return (GetTag(GetArea(pc)) == AREA_TAG && !attacked);
}
