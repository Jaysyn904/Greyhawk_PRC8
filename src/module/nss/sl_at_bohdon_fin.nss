// Action taken for SL_Bohdon: update plot to "finished".

#include "x1_inc_plot"

void main()
{
    // Update the plot variable.
    SetPlot("SL_BOHDON_MISSING", 100, GetPCSpeaker());
}
