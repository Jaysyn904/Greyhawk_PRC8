// grant reward for using at level 1
#include "wog_xptoken_inc"
void main()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, TOKEN_TAG);
    if ( !GetIsObjectValid(token) )
    {
        SendMessageToPC(pc, "BUG: Failed to find Level Up Token - please report!");
        return;
    }
    int xp = GetXP(pc);
    if (xp < 1000)
    {
        GrantLevelOneReward(pc);
        RemoveToken(token);
    }
}
