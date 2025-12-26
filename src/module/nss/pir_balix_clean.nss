// area cleanup that moves Balix back to Ruskis if there
// are no PCs in the area(s) he is in
#include "_mod_include"

// areas Balix can be found
const string SHIPAHOY = "pir_shipahoy";
const string SEABATTLE = "pir_seabattle";
const string ISLAND = "pir_island";

// related areas
const string MPIKE = "pir_malevpike";
const string CAVERN = "pir_caverns";
const string BARROW = "pir_barrow1";
const string SCAVE = "pir_small_cave";

// currently not used
void main()
{
    object curArea = OBJECT_SELF;
    if (GetTag(curArea) == SHIPAHOY)
    {
        // PCs could be in curArea only
    }
    else if (GetTag(curArea) == SEABATTLE)
    {
        // PCs could be in curArea or MPIKE
    }
    else if (GetTag(curArea) == ISLAND)
    {
        // PCs could be in curArea, CAVERN, BARROW, or SCAVE
    }
}

