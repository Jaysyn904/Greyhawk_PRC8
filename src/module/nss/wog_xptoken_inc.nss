//void main() { }

const string TOKEN_TAG = "wog_xptoken";
const string TOKEN_CONV = "wog_xptoken";
const string RESREF_CLW = "nw_it_mpotion001";
const string RESREF_CMW = "nw_it_mpotion020";

// give 6 CLW
void GrantLevelOneReward(object pc);

// give 3 CMW
void GrantLevelTwoReward(object pc);


// destroy the level up token
void RemoveToken(object token);

void GrantLevelOneReward(object pc)
{
    int i = 0;
    while (i < 6)
    {
        CreateItemOnObject(RESREF_CLW, pc);
        i++;
    }
}

void GrantLevelTwoReward(object pc)
{
    int i = 0;
    while (i < 3)
    {
        CreateItemOnObject(RESREF_CMW, pc);
        i++;
    }
}

void RemoveToken(object token)
{
    SetPlotFlag(token, FALSE);
    AssignCommand(token, SetIsDestroyable(TRUE));
    DelayCommand(0.5, DestroyObject(token));
}
