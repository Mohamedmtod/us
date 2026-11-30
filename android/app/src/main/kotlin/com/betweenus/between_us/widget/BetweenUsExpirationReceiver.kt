package com.betweenus.between_us.widget

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BetweenUsExpirationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        BetweenUsWidgetHelper.updateAllWidgets(context)
    }
}
