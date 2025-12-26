void main()
{
    object trig = OBJECT_SELF;
    object pc = GetEnteringObject();
    if ( !GetIsPC(pc) )
        return;

    string msg = GetLocalString(trig, "Message");
    FloatingTextStringOnCreature(msg, pc, FALSE);
}
