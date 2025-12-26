//C.R.A.P. Container on death script - high treasure

#include "crpi_tk_treasure"

void main()
{
    CRP_CreateTreasure(TREASURE_TYPE_HIGH, GetLastKiller(), TRUE);
}

