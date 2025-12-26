void main()
{
    object pc = GetEnteringObject();
    if ( !GetIsPC(pc))
        return;
    ExploreAreaForPlayer(GetArea(pc), pc, FALSE);
}
