package com.hongen.tv

import android.app.Application
import com.hongen.tv.core.GeneralParams
import com.hongen.tv.core.IHClient
import com.hongen.tv.data.AppSession

/** 全局会话入口 —— 等价 Flutter AppSession.I 单例。 */
class HongenTvApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        AppSession.init(applicationContext)
    }
}
