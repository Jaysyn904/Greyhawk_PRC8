
void main()
{
    object deepWater = OBJECT_SELF;
    object creature = GetExitingObject();

    // check for PC or ally, TODO: flying familiars should not be effected
    if ( !GetIsPC( GetFactionLeader(creature) ) )
        return;

    if ( GetLocalInt(creature, "WPM_SLOWED") )
    {
        DeleteLocalInt(creature, "WPM_SLOWED");
        // try to find and remove effect
        effect e = GetFirstEffect(creature);
        while ( GetIsEffectValid(e) )
        {
            if ( deepWater == GetEffectCreator(e) )
            {
                RemoveEffect(creature, e);
                break;
            }
            e = GetNextEffect(creature);
        }
    }
}

