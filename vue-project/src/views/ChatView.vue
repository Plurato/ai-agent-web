<script setup>
import { ref, onMounted, nextTick, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { getAppById } from '@/data/getApps'
import { http } from '@/utils/http'
import { ArrowLeft } from '@element-plus/icons-vue'

const route = useRoute()
const router = useRouter()

// 应用信息
const app = ref(null)
const loading = ref(true)
const error = ref('')

// 聊天状态
const messages = ref([])
const inputMessage = ref('')
const sending = ref(false)
const messagesContainer = ref(null)

// 主题色配置
const themeConfig = computed(() => {
  const themes = {
    orange: {
      primary: 'from-orange-500 to-amber-500',
      bg: 'bg-orange-500/10',
      border: 'border-orange-500/20',
      text: 'text-orange-400',
      button: 'bg-gradient-to-r from-orange-500 to-amber-500 hover:from-orange-600 hover:to-amber-600',
      userBubble: 'bg-gradient-to-r from-orange-500 to-amber-500'
    },
    blue: {
      primary: 'from-blue-500 to-cyan-500',
      bg: 'bg-blue-500/10',
      border: 'border-blue-500/20',
      text: 'text-blue-400',
      button: 'bg-gradient-to-r from-blue-500 to-cyan-500 hover:from-blue-600 hover:to-cyan-600',
      userBubble: 'bg-gradient-to-r from-blue-500 to-cyan-500'
    }
  }
  return themes[app.value?.themeColor] || themes.blue
})

// 加载应用信息
async function loadApp() {
  loading.value = true
  error.value = ''
  try {
    const appId = route.params.appId
    app.value = await getAppById(appId)
    if (!app.value) {
      error.value = '未找到该智能体'
    }
  } catch (e) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

// 滚动到底部
function scrollToBottom() {
  nextTick(() => {
    if (messagesContainer.value) {
      messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
    }
  })
}

// 发送消息
async function sendMessage() {
  if (!inputMessage.value.trim() || sending.value) return

  const userMessage = inputMessage.value.trim()
  inputMessage.value = ''

  // 添加用户消息
  messages.value.push({
    role: 'user',
    content: userMessage,
    timestamp: Date.now()
  })
  scrollToBottom()

  // 发送到后端
  sending.value = true
  
  // 添加一个空的助手消息用于显示加载状态
  const assistantMessageIndex = messages.value.length
  messages.value.push({
    role: 'assistant',
    content: '',
    loading: true,
    timestamp: Date.now()
  })
  scrollToBottom()

  try {
    const response = await http.post('/chat', {
      message: userMessage,
      systemPrompt: app.value.systemPrompt
    })
    
    // 更新助手消息
    messages.value[assistantMessageIndex] = {
      role: 'assistant',
      content: response.data.data.reply,
      loading: false,
      timestamp: Date.now()
    }
  } catch (e) {
    // 显示错误消息
    messages.value[assistantMessageIndex] = {
      role: 'assistant',
      content: `抱歉，发生了错误：${e?.message || '请求失败'}`,
      loading: false,
      error: true,
      timestamp: Date.now()
    }
  } finally {
    sending.value = false
    scrollToBottom()
  }
}

// 返回应用列表
function goBack() {
  router.push('/apps')
}

// 处理回车发送
function handleKeydown(e) {
  if (e.key === 'Enter' && !e.shiftKey) {
    e.preventDefault()
    sendMessage()
  }
}

// 格式化消息内容（简单的 Markdown 支持）
function formatContent(content) {
  if (!content) return ''
  
  // 转义 HTML
  let formatted = content
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
  
  // 代码块
  formatted = formatted.replace(/```(\w*)\n?([\s\S]*?)```/g, (match, lang, code) => {
    return `<pre class="bg-black/30 rounded-lg p-4 my-2 overflow-x-auto"><code class="text-sm">${code.trim()}</code></pre>`
  })
  
  // 行内代码
  formatted = formatted.replace(/`([^`]+)`/g, '<code class="bg-black/30 px-1.5 py-0.5 rounded text-sm">$1</code>')
  
  // 加粗
  formatted = formatted.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
  
  // 换行
  formatted = formatted.replace(/\n/g, '<br>')
  
  return formatted
}

onMounted(() => {
  loadApp()
})
</script>

<template>
  <div class="min-h-dvh bg-gradient-to-br from-slate-900 via-slate-800 to-slate-900 text-white flex flex-col">
    <!-- 装饰性背景 -->
    <div class="fixed inset-0 overflow-hidden pointer-events-none">
      <div class="absolute -top-40 -right-40 w-80 h-80 rounded-full blur-3xl opacity-20"
           :class="app?.themeColor === 'orange' ? 'bg-orange-500' : 'bg-blue-500'"></div>
      <div class="absolute -bottom-40 -left-40 w-80 h-80 rounded-full blur-3xl opacity-20"
           :class="app?.themeColor === 'orange' ? 'bg-amber-500' : 'bg-cyan-500'"></div>
    </div>

    <!-- 加载状态 -->
    <div v-if="loading" class="flex-1 flex items-center justify-center">
      <div class="flex items-center gap-3 text-slate-400">
        <svg class="animate-spin h-6 w-6" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        <span>正在加载...</span>
      </div>
    </div>

    <!-- 错误状态 -->
    <div v-else-if="error" class="flex-1 flex items-center justify-center">
      <div class="text-center space-y-4">
        <div class="text-red-400 text-lg">{{ error }}</div>
        <button @click="goBack" class="px-6 py-2 rounded-lg bg-white/10 hover:bg-white/20 transition">
          返回列表
        </button>
      </div>
    </div>

    <!-- 聊天界面 -->
    <template v-else>
      <!-- 顶部导航 -->
      <header class="relative flex-shrink-0 border-b border-white/10 bg-slate-900/80 backdrop-blur-xl">
        <div class="max-w-4xl mx-auto px-4 py-4 flex items-center gap-4">
          <button 
            @click="goBack"
            class="p-2 rounded-lg hover:bg-white/10 transition"
            title="返回"
          >
            <el-icon :size="20"><ArrowLeft /></el-icon>
          </button>
          
          <div class="flex items-center gap-3 flex-1 min-w-0">
            <div 
              class="w-10 h-10 rounded-xl flex items-center justify-center flex-shrink-0"
              :class="themeConfig.bg"
            >
              <img :src="app.avatar" :alt="app.name" class="w-6 h-6 rounded-lg" />
            </div>
            <div class="min-w-0">
              <h1 class="font-semibold truncate">{{ app.name }}</h1>
              <p class="text-xs text-slate-400 truncate">{{ app.description }}</p>
            </div>
          </div>

          <div class="flex-shrink-0 px-3 py-1 rounded-full text-xs" :class="[themeConfig.bg, themeConfig.text]">
            在线
          </div>
        </div>
      </header>

      <!-- 消息列表 -->
      <div 
        ref="messagesContainer"
        class="relative flex-1 overflow-y-auto"
      >
        <div class="max-w-4xl mx-auto px-4 py-6 space-y-6">
          <!-- 欢迎消息 -->
          <div v-if="messages.length === 0" class="text-center py-12 space-y-6">
            <div 
              class="w-20 h-20 mx-auto rounded-2xl flex items-center justify-center"
              :class="themeConfig.bg"
            >
              <img :src="app.avatar" :alt="app.name" class="w-12 h-12 rounded-xl" />
            </div>
            <div class="space-y-2">
              <h2 class="text-2xl font-bold">欢迎使用 {{ app.name }}</h2>
              <p class="text-slate-400 max-w-md mx-auto">{{ app.fullDescription }}</p>
            </div>
            <div class="flex flex-wrap justify-center gap-2">
              <span 
                v-for="tag in app.tags" 
                :key="tag"
                class="px-3 py-1 rounded-full text-xs border"
                :class="[themeConfig.bg, themeConfig.border, themeConfig.text]"
              >
                {{ tag }}
              </span>
            </div>
          </div>

          <!-- 消息列表 -->
          <template v-for="(msg, index) in messages" :key="index">
            <!-- 用户消息 -->
            <div v-if="msg.role === 'user'" class="flex justify-end">
              <div 
                class="max-w-[80%] px-4 py-3 rounded-2xl rounded-tr-sm text-white shadow-lg"
                :class="themeConfig.userBubble"
              >
                <p class="whitespace-pre-wrap">{{ msg.content }}</p>
              </div>
            </div>

            <!-- 助手消息 -->
            <div v-else class="flex justify-start gap-3">
              <div 
                class="flex-shrink-0 w-8 h-8 rounded-lg flex items-center justify-center"
                :class="themeConfig.bg"
              >
                <img :src="app.avatar" :alt="app.name" class="w-5 h-5 rounded" />
              </div>
              <div 
                class="max-w-[80%] px-4 py-3 rounded-2xl rounded-tl-sm bg-white/10 backdrop-blur-sm"
                :class="{ 'border border-red-500/30 bg-red-500/10': msg.error }"
              >
                <!-- 加载状态 -->
                <div v-if="msg.loading" class="flex items-center gap-2 text-slate-400">
                  <span class="flex gap-1">
                    <span class="w-2 h-2 rounded-full bg-current animate-bounce" style="animation-delay: 0ms"></span>
                    <span class="w-2 h-2 rounded-full bg-current animate-bounce" style="animation-delay: 150ms"></span>
                    <span class="w-2 h-2 rounded-full bg-current animate-bounce" style="animation-delay: 300ms"></span>
                  </span>
                  <span class="text-sm">正在思考...</span>
                </div>
                <!-- 消息内容 -->
                <div v-else class="prose prose-invert prose-sm max-w-none" v-html="formatContent(msg.content)"></div>
              </div>
            </div>
          </template>
        </div>
      </div>

      <!-- 输入区域 -->
      <div class="relative flex-shrink-0 border-t border-white/10 bg-slate-900/80 backdrop-blur-xl">
        <div class="max-w-4xl mx-auto px-4 py-4">
          <div class="flex gap-3">
            <div class="flex-1 relative">
              <textarea
                v-model="inputMessage"
                @keydown="handleKeydown"
                :disabled="sending"
                placeholder="输入你的问题..."
                rows="1"
                class="w-full px-4 py-3 rounded-xl bg-white/5 border border-white/10 
                       text-white placeholder-slate-500 resize-none
                       focus:outline-none focus:border-white/20 focus:bg-white/10
                       disabled:opacity-50 disabled:cursor-not-allowed
                       transition-all"
                style="min-height: 48px; max-height: 200px;"
              ></textarea>
            </div>
            <button
              @click="sendMessage"
              :disabled="!inputMessage.trim() || sending"
              class="flex-shrink-0 px-6 py-3 rounded-xl text-white font-medium
                     disabled:opacity-50 disabled:cursor-not-allowed
                     transition-all shadow-lg"
              :class="themeConfig.button"
            >
              <span v-if="sending" class="flex items-center gap-2">
                <svg class="animate-spin h-5 w-5" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
              </span>
              <span v-else class="flex items-center gap-2">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8" />
                </svg>
                发送
              </span>
            </button>
          </div>
          <p class="mt-2 text-xs text-slate-500 text-center">
            按 Enter 发送消息，Shift + Enter 换行
          </p>
        </div>
      </div>
    </template>
  </div>
</template>

<style scoped>
/* 自定义滚动条 */
::-webkit-scrollbar {
  width: 6px;
}
::-webkit-scrollbar-track {
  background: transparent;
}
::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 3px;
}
::-webkit-scrollbar-thumb:hover {
  background: rgba(255, 255, 255, 0.2);
}

/* 弹跳动画 */
@keyframes bounce {
  0%, 100% {
    transform: translateY(0);
  }
  50% {
    transform: translateY(-4px);
  }
}
.animate-bounce {
  animation: bounce 0.6s infinite;
}
</style>
