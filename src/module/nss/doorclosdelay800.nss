void main()
{
      DelayCommand(800.0, ActionCloseDoor(OBJECT_SELF));
      DelayCommand(890.0f,SetLocked(OBJECT_SELF,TRUE));
}

