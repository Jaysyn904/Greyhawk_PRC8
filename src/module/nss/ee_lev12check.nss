//make sure the PC is at least level 12 before continuing
int StartingConditional()
{
    // Restrict based on the player's level.
    return GetHitDice(GetPCSpeaker()) >= 12;
}

