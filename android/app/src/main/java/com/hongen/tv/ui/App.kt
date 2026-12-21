package com.hongen.tv.ui

import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import androidx.tv.material3.LocalContentColor
import androidx.tv.material3.MaterialTheme
import com.hongen.tv.data.VideoSource
import com.hongen.tv.ui.screen.HomeScreen
import com.hongen.tv.ui.screen.LoginScreen
import com.hongen.tv.ui.screen.PlayerScreen
import com.hongen.tv.ui.screen.SettingsScreen
import com.hongen.tv.ui.screen.SplashScreen

/** 导航宿主 —— 照搬官方 JetStreamCompose/presentation/App.kt 的 NavHost 模式。 */
@Composable
fun App(onBackPressed: () -> Unit) {
    val navController = rememberNavController()
    var pendingVideo by remember { mutableStateOf<Pair<String, VideoSource>?>(null) }

    NavHost(
        navController = navController,
        startDestination = Screens.Splash(),
        modifier = Modifier.fillMaxSize().background(MaterialTheme.colorScheme.surface),
    ) {
        composable(route = Screens.Splash()) {
            SplashScreen(
                // 游客模式: 初始化完成后一律进首页,内容可直接浏览。
                // 登录是用户主动选择(首页"登录"入口),不是启动门槛。
                onReady = { _ ->
                    navController.navigate(Screens.Home()) {
                        popUpTo(Screens.Splash()) { inclusive = true }
                    }
                },
            )
        }
        composable(route = Screens.Login()) {
            LoginScreen(
                // 登录成功后回首页(账户态),不是把首页踢出栈。
                onLoggedIn = { navController.navigateUp() },
            )
        }
        composable(route = Screens.Home()) {
            HomeScreen(
                onPlay = { title, source ->
                    pendingVideo = title to source
                    navController.navigate(Screens.Player.withArgs("video"))
                },
                onSettings = { navController.navigate(Screens.Settings()) },
                onLogin = { navController.navigate(Screens.Login()) },
            )
        }
        composable(route = Screens.Settings()) {
            SettingsScreen(
                // 退出登录后回首页游客态,不强制跳登录页。
                onLoggedOut = {
                    navController.navigate(Screens.Home()) {
                        popUpTo(Screens.Home()) { inclusive = true }
                    }
                },
                onBack = { navController.navigateUp() }, // 官方模式: 详情/设置页 BackHandler 逐层返回
            )
        }
        composable(
            route = Screens.Player(),
            arguments = listOf(navArgument(Screens.VideoIdKey) { type = NavType.StringType }),
        ) {
            val video = pendingVideo
            if (video != null) {
                PlayerScreen(
                    title = video.first,
                    source = video.second,
                    onBack = { navController.navigateUp() },
                )
            }
        }
    }
}
