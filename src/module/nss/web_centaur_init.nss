// setup the thorn walls whenever someone enters, if rogan has also
// spawned

const string WP1 = "WP_thorns1";
const string WP2 = "WP_thorns2";
const string TAG1 = "web_centaur_w1";
const string TAG2 = "web_centaur_w2";

void createWall(string tag, string resref, string wpTag);

void main()
{
    object w1 = GetObjectByTag(TAG1);
    object w2 = GetObjectByTag(TAG2);

    object rogan = GetObjectByTag("web_centaur");
    if ( GetIsObjectValid(rogan) )
    {
        if ( !GetIsObjectValid(w1) )
            createWall(TAG1, "web_thornwall", WP1);
        if ( !GetIsObjectValid(w2) )
            createWall(TAG2, "web_thornwall", WP2);
    }
}

void createWall(string tag, string resref, string wpTag)
{
    object wp = GetObjectByTag(wpTag);
    location loc = GetLocation(wp);
    CreateObject(OBJECT_TYPE_PLACEABLE, resref, loc, FALSE, tag);
}
