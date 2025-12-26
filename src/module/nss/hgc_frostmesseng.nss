// custom on-spawn script for frost giant messenger

void main()
{
    object giant = OBJECT_SELF;

    object msg = CreateItemOnObject("hgc_message", giant);
    SetDroppableFlag(msg, TRUE);
}
