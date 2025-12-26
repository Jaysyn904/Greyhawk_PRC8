// action 2: look for traps on the chest
#include "_mod_include"
void main()
{
    object pc = GetPCSpeaker();
    // fake skill check
    GetIsSkillSuccessful(pc, SKILL_SEARCH, 25);
}


