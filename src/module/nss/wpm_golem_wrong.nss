// action taken after answering riddle
void main()
{
    // all golems go hostile and attack
    object pc = GetPCSpeaker();
    int n;
    string tag = "wpm_golem";
    for (n=1; n<=5; n++)
    {
        object golem = GetObjectByTag(tag + IntToString(n));
        if ( GetIsObjectValid(golem) )
        {
            ChangeToStandardFaction(golem, STANDARD_FACTION_HOSTILE);
            // pick nearest PC and attack
            object nearestPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, golem);
            AssignCommand(golem, ActionAttack(nearestPC));
        }
    }
}
