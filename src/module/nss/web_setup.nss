// setup script for demonweb portals; this script pseudo-randomly
// connects the portals

#include "_mod_include"

// tags for doors
const string OP1 = "web_outerP1";
const string OP2 = "web_outerP2";
const string OP3 = "web_outerP3";

const string IP1 = "web_innerP1";
const string IP2 = "web_innerP2";
const string IP3 = "web_innerP3";

const string TEMPLE = "desc_templePortal";
const string TEMPLEWP = "WP_desc_templePortal";
const string CORE = "web_corePortal";

const string ALT1 = "web_koboldExit";
const string ALT1WP = "WP_web_koboldExit";
const string ALT2 = "web_centaurExit";
const string ALT2WP = "WP_web_centaurExit";

void debug(object door);

void main()
{
    object area = OBJECT_SELF;
    object pc = GetEnteringObject();

    if (dbg) PrintString("[web_setup] " + GetName(area) + ": " + GetName(pc));

    // find all doors we need to config
    object temple = GetObjectByTag(TEMPLE);
    if ( GetIsObjectValid(GetLocalObject(temple, "dest")) )
    {
        PrintString("[web_setup] setup already done... exiting immediately");
        return;
    }
    object templeWP = GetObjectByTag(TEMPLEWP);
    object core  = GetObjectByTag(CORE);
    object op1 = GetObjectByTag(OP1);
    object op2 = GetObjectByTag(OP2);
    object op3 = GetObjectByTag(OP3);
    object ip1 = GetObjectByTag(IP1);
    object ip2  = GetObjectByTag(IP2);
    object ip3 = GetObjectByTag(IP3);
    object alt1 = GetObjectByTag(ALT1);
    object alt1wp = GetObjectByTag(ALT1WP);
    object alt2 = GetObjectByTag(ALT2);
    object alt2wp = GetObjectByTag(ALT2WP);

    // hook temple-outer
    int o2t = d3();
    object td;
    switch(o2t)
    {
        case 1:
            td = op1;
            break;
        case 2:
            td = op2;
            break;
        case 3:
            td = op3;
            break;
        default:
            PrintString("[web_setup] d3() = " + IntToString(o2t));
    }
    PrintString("[web_setup] hooking " + GetTag(temple) + " <-> " + GetTag(td));
    SetLocalObject(temple, "dest", td);
    SetLocalObject(td, "dest", templeWP);

    // hook core-inner
    object cd;
    int i2c = d3();
    switch(i2c)
    {
       case 1:
            cd = ip1;
            break;
        case 2:
            cd = ip2;
            break;
        case 3:
            cd = ip3;
            break;
        default:
            PrintString("[web_setup] d3() = " + IntToString(i2c));

    }
    PrintString("[web_setup] hooking " + GetTag(cd) + " <-> " + GetTag(core));
    SetLocalObject(core, "dest", cd);
    SetLocalObject(cd, "dest", core);

    // hook outer to inner
    int i2o = d3();
    while (i2o == i2c) // portal used above
        i2o = d3();
    int o2i = d3();;
    while (o2i == o2t) // portal used above
        o2i = d3();
    object innerP;
    object outerP;
    switch(i2o)
    {
        case 1:
            innerP = ip1;
            break;
        case 2:
            innerP = ip2;
            break;
        case 3:
            innerP = ip3;
            break;
        default:
            PrintString("[web_setup] d3() = " + IntToString(i2o));
    }
    switch(o2i)
    {
        case 1:
            outerP = op1;
            break;
        case 2:
            outerP = op2;
            break;
        case 3:
            outerP = op3;
            break;
        default:
            PrintString("[web_setup] d3() = " + IntToString(o2i));
    }
    PrintString("[web_setup] hooking " + GetTag(outerP) + " <-> " + GetTag(innerP));
    SetLocalObject(innerP, "dest", outerP);
    SetLocalObject(outerP, "dest", innerP);

    // find remaining unused portal from each web layer
    object a1p;
    object a2p;
    if ( !GetIsObjectValid(GetLocalObject(op1,"dest")) )
        a1p = op1;
    else if ( !GetIsObjectValid(GetLocalObject(op2,"dest")) )
        a1p = op2;
    else
        a1p = op3;
    if ( !GetIsObjectValid(GetLocalObject(ip1,"dest")) )
        a2p = ip1;
    else if ( !GetIsObjectValid(GetLocalObject(ip2,"dest")) )
        a2p = ip2;
    else
        a2p = ip3;

    if (d2() == 1) // randomly hook alt1 and alt2 to inner and outer portals
    {
        PrintString("[web_setup] hooking " + GetTag(alt1) + " <-> " + GetTag(a1p));
        SetLocalObject(alt1, "dest", a1p);
        SetLocalObject(a1p, "dest", alt1wp);
        PrintString("[web_setup] hooking " + GetTag(alt2) + " <-> " + GetTag(a2p));
        SetLocalObject(alt2, "dest", a2p);
        SetLocalObject(a2p, "dest", alt2wp);
    }
    else
    {
        PrintString("[web_setup] hooking " + GetTag(alt2) + " <-> " + GetTag(a1p));
        SetLocalObject(alt2, "dest", a1p);
        SetLocalObject(a1p, "dest", alt2wp);
        PrintString("[web_setup] hooking " + GetTag(alt1) + " <-> " + GetTag(a2p));
        SetLocalObject(alt1, "dest", a2p);
        SetLocalObject(a2p, "dest", alt1wp);
    }

    // print out established links
    debug( temple );
    debug( op1 );
    debug( op2 );
    debug( op3 );
    debug( ip1 );
    debug( ip2 );
    debug( ip3 );
    debug( alt1 );
    debug( alt2 );
    debug( core );
}

void debug(object door)
{
    string src = GetTag(door);
    string dest = GetTag( GetLocalObject(door, "dest") );
    PrintString("[desc_setup] " + src + " -> " + dest);

}
