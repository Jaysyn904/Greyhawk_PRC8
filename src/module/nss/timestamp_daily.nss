///////////////////////////////////////////////////////////////////////////////
// timestamp_daily.nss
//
// Created by: The Krit
// Date: 6/24/07
///////////////////////////////////////////////////////////////////////////////
//
// This file defines a timestamp function that repeats values on a daily basis.
//
// (The idea is that if needed, there could be, for example, a timestamp_month
//  script that would define a timestamp that rolls over every month instead of
//  every day. Then one could change just which script is #included to get a
//  different timestamp capacity. The constant TIMESTAMP_ROLLOVER should be
//  used to make sure no code needs to be changed if a different timestamp
//  is used. Why not just make the roll over as big as possible? Efficiency.)
//
///////////////////////////////////////////////////////////////////////////////


// The number of hours before the timestamps repeat values.
// Don't change this value; it's for reference only.
const int TIMESTAMP_ROLLOVER = 24;



//-----------------------------------------------------------------------------
// PROTOTYPE
//-----------------------------------------------------------------------------


// Returns a positive integer to serve as a timestamp (seconds since midnight
// plus one).
int Timestamp();



//-----------------------------------------------------------------------------
// FUNCTION
//-----------------------------------------------------------------------------


///////////////////////////////////////////////////////////////////////////////
// Timestamp()
//
// Returns a positive integer to serve as a timestamp (seconds since midnight
// plus one).
//
int Timestamp()
{
    // Convert the current time to seconds since midnight and add 1.
    return FloatToInt(HoursToSeconds(GetTimeHour())) + 60*GetTimeMinute() +
           GetTimeSecond() + 1;
}

