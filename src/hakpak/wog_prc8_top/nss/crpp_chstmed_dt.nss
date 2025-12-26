//C.R.A.P. Container on death script - medium treasure

#include "crpi_tk_treasure"

void main()
{
    CRP_CreateTreasure(TREASURE_TYPE_MED, GetLastKiller(), TRUE);
}

