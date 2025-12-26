int GetIsPCInArea(object oArea = OBJECT_SELF)
{
  // this is a fast way to check for players without using a loop
  object o = GetFirstObjectInArea(oArea);
  if(!GetIsPC(o)) o = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR,PLAYER_CHAR_IS_PC,o);
  return GetIsPC(o);
}
void AreaMazeHeartBeat(object oArea)
{
//Quit if there isn't a PC in the area.
if(!GetIsPCInArea(oArea))
    return;
object oPC = GetFirstObjectInArea(oArea);
while(oPC != OBJECT_INVALID)
    {
    if(GetIsPC(oPC) == TRUE)
        {
        ExploreAreaForPlayer(oArea, oPC, FALSE);
        DelayCommand(2.0, ExploreAreaForPlayer(oArea, oPC, FALSE));
        DelayCommand(4.0, ExploreAreaForPlayer(oArea, oPC, FALSE));
         }
    oPC = GetNextObjectInArea(oArea);
    }
}
//
//
void main()
{
AreaMazeHeartBeat(OBJECT_SELF);
}

