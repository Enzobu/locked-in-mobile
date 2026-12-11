# R8 rules of the release build (#106).

# flutter_stripe: the push provisioning classes of the Stripe SDK are optional
# and not shipped; without this rule R8 fails on missing classes.
-dontwarn com.stripe.android.pushProvisioning.**
