/* User-defined event script to reset a secret item after a delay of
 * 60 seconds.
 */

#include "x0_i0_secret"

void main()
{
    float dt = GetLocalFloat(OBJECT_SELF, "TimeToReset");
    if (dt <= 0.0)
        dt = 60.0;
    if (GetUserDefinedEventNumber() == EVENT_SECRET_REVEALED) {
        DelayCommand(dt, ResetSecretItem());
    }
}
