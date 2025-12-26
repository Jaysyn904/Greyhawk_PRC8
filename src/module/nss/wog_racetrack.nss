#include "_mod_include"

void main()
{
    object racer = GetEnteringObject();

    int t = GetTime();

    int t1 = GetLocalInt(racer, "RT_START");
    if (t1 == 0) // starting
    {
        SendMessageToPC(racer, "Starting lap at " + IntToString(t));
        SetLocalInt(racer, "RT_START", t);
        return;
    }

    SendMessageToPC(racer, "Finished lap at " + IntToString(t));
    int tot = t - t1;
    SendMessageToPC(racer, "Your time for one lap is " + IntToString(tot) + " seconds");
    DeleteLocalInt(racer, "RT_START");
}
