package com.hongen.tv.ui

/** 路由表 —— 照搬官方 JetStreamCompose/presentation/screens/Screens.kt 的 enum + invoke/withArgs 模式。 */
enum class Screens(
    private val args: List<String>? = null,
) {
    Splash,
    Login,
    Home,
    Settings,
    Player(listOf("videoId"));

    operator fun invoke(): String {
        val argList = StringBuilder()
        args?.forEach { arg -> argList.append("/{$arg}") }
        return name + argList
    }

    fun withArgs(vararg args: Any): String {
        val destination = StringBuilder()
        args.forEach { arg -> destination.append("/$arg") }
        return name + destination
    }

    companion object {
        const val VideoIdKey = "videoId"
    }
}
