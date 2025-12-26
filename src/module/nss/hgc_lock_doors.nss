void main()
{
    object obj = GetObjectByTag("hgc_lootdoor"); // use a door for location
    int i=1;
    object door = GetNearestObjectByTag("hgc_lootdoor", obj, i);
    while (GetIsObjectValid(door))
    {
        PrintString("[hgc_lock_doors] initDoors: close/lock door " + IntToString(i));
        ActionCloseDoor(door);
        ActionLockObject(door);
        SetTrapActive(door, TRUE);
        i++;
        door = GetNearestObjectByTag("hgc_lootdoor", obj, i);
    }
}
