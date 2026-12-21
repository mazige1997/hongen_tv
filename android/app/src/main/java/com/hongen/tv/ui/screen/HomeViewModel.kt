package com.hongen.tv.ui.screen

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.hongen.tv.data.AppSession
import com.hongen.tv.data.ContentItem
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject

/** 首页 ViewModel —— 三路请求并行 (Future.wait 等价), 各自吞异常。 */
class HomeViewModel : ViewModel() {
    data class UiState(
        val loading: Boolean = false,
        val recommend: List<ContentItem> = emptyList(),
        val mall: List<ContentItem> = emptyList(),
        val messages: List<String> = emptyList(),
        val status: String = "",
    )

    private val _uiState = MutableStateFlow(UiState())
    val uiState: StateFlow<UiState> = _uiState

    private var loading = false

    fun load() {
        if (loading) return
        loading = true
        _uiState.value = UiState(loading = true)
        viewModelScope.launch {
            val user = AppSession.user
            val uid = user?.uid?.toString()
            val recD = async(Dispatchers.IO) {
                runCatching {
                    AppSession.content.getRecommendApp(uid).result
                }.getOrDefault(null)
            }
            val msgD = async(Dispatchers.IO) {
                runCatching { AppSession.content.getMessages(uid = uid).result }.getOrDefault(null)
            }
            val mallD = async(Dispatchers.IO) {
                if (AppSession.isLoggedIn && user != null) {
                    runCatching {
                        AppSession.content.getMall(user.uid.toInt(), user.accessToken).result
                    }.getOrDefault(null)
                } else null
            }

            val recResult = recD.await()
            val msgResult = msgD.await()
            val mallResult = mallD.await()

            val recommend = parseRecommend(recResult)
            val mall = parseMall(mallResult)
            val messages = parseMessages(msgResult)
            // 游客模式: 内置动画/视频始终可看,不显示误导性的"网络异常"红字;
            // 已登录但无数据才提示(此时可能是网络或服务端问题)。
            val status = if (AppSession.isLoggedIn && recommend.isEmpty() && mall.isEmpty()) {
                "暂无内容（网络异常或服务端无数据）"
            } else {
                ""
            }

            _uiState.value = UiState(
                recommend = recommend,
                mall = mall,
                messages = messages,
                status = status,
            )
            loading = false
        }
    }

    private fun parseRecommend(result: Any?): List<ContentItem> {
        val list = result as? JSONArray ?: return emptyList()
        return (0 until list.length()).mapNotNull { i ->
            val o = list.optJSONObject(i) ?: return@mapNotNull null
            val title = o.optString("name", o.optString("title", "内容"))
            ContentItem(title, o.optString("description", ""), o.optString("url", ""))
        }
    }

    private fun parseMall(result: Any?): List<ContentItem> {
        val o = result as? JSONObject ?: return emptyList()
        val banners = o.optJSONArray("banner") ?: return emptyList()
        return (0 until banners.length()).mapNotNull { i ->
            val b = banners.optJSONObject(i) ?: return@mapNotNull null
            ContentItem(
                b.optString("name", b.optString("title", "商品")),
                b.optString("price", ""),
                b.optString("url", ""),
            )
        }
    }

    private fun parseMessages(result: Any?): List<String> {
        val o = result as? JSONObject ?: return emptyList()
        val data = o.optJSONArray("data") ?: return emptyList()
        return (0 until data.length()).mapNotNull { i ->
            data.optJSONObject(i)?.let { it.optString("title", it.optString("content", "")) }
        }.filter { it.isNotBlank() }
    }
}
