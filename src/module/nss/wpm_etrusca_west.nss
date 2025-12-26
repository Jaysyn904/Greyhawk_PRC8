void main()
{
    // use spawn waypoint as place to store state
    object wp = GetObjectByTag("SPAWN_Etrusca");
    SetLocalInt(wp, "RiddleEast", FALSE);
    SetLocalInt(wp, "RiddleNorth", FALSE);
    SetLocalInt(wp, "RiddleWest", TRUE);
}
