<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import AppCard from '@/components/AppCard.vue'
import { getApps } from '@/data/getApps'
import { ArrowLeft } from '@element-plus/icons-vue'

const router = useRouter()
const list = ref([])
const loading = ref(false)
const error = ref('')

// 加载数据
async function loadApps() {
  loading.value = true
  error.value = ''
  try {
    list.value = await getApps()
  } catch (e) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

// 返回首页
function goHome() {
  router.push('/home')
}

onMounted(() => {
  loadApps()
})
</script>

<template>
  <section class="min-h-dvh bg-gradient-to-br from-slate-900 via-slate-800 to-slate-900 text-white antialiased">
    <!-- 装饰性背景 -->
    <div class="absolute inset-0 overflow-hidden pointer-events-none">
      <div class="absolute -top-40 -right-40 w-80 h-80 bg-orange-500/10 rounded-full blur-3xl"></div>
      <div class="absolute -bottom-40 -left-40 w-80 h-80 bg-blue-500/10 rounded-full blur-3xl"></div>
      <div class="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-96 h-96 bg-purple-500/5 rounded-full blur-3xl"></div>
    </div>
    
    <div class="relative mx-auto max-w-5xl px-6 py-8 space-y-10">
      <!-- 顶部导航栏 -->
      <nav class="flex items-center justify-between">
        <button 
          @click="goHome"
          class="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 
                 text-slate-300 hover:bg-white/10 hover:text-white transition-all"
        >
          <el-icon :size="18"><ArrowLeft /></el-icon>
          <span>返回首页</span>
        </button>
      </nav>

      <!-- 页面标题区域 -->
      <header class="text-center space-y-4">
        <div class="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-white/5 border border-white/10 text-sm text-slate-300 backdrop-blur-sm">
          <span class="w-2 h-2 rounded-full bg-emerald-400 animate-pulse"></span>
          AI 智能体平台
        </div>
        <h1 class="text-4xl md:text-5xl font-bold bg-gradient-to-r from-white via-slate-200 to-slate-400 bg-clip-text text-transparent">
          选择你的 AI 助手
        </h1>
        <p class="text-lg text-slate-400 max-w-2xl mx-auto">
          每个智能体都拥有独特的专业能力，选择最适合你需求的助手，开启智能对话之旅
        </p>
      </header>

      <!-- 加载态 -->
      <div v-if="loading" class="flex justify-center py-20">
        <div class="flex items-center gap-3 text-slate-400">
          <svg class="animate-spin h-6 w-6" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
          </svg>
          <span>正在加载智能体...</span>
        </div>
      </div>

      <!-- 错误态 -->
      <div v-else-if="error" class="text-center py-20">
        <div class="inline-flex flex-col items-center gap-4 p-8 rounded-2xl bg-red-500/10 border border-red-500/20">
          <svg class="w-12 h-12 text-red-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z" />
          </svg>
          <p class="text-red-400">{{ error }}</p>
          <button @click="loadApps" class="px-4 py-2 rounded-lg bg-red-500/20 text-red-300 hover:bg-red-500/30 transition">
            重新加载
          </button>
        </div>
      </div>

      <!-- 空态 -->
      <div v-else-if="!list.length" class="text-center py-20">
        <div class="inline-flex flex-col items-center gap-4 text-slate-500">
          <svg class="w-16 h-16" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M20 13V6a2 2 0 00-2-2H6a2 2 0 00-2 2v7m16 0v5a2 2 0 01-2 2H6a2 2 0 01-2-2v-5m16 0h-2.586a1 1 0 00-.707.293l-2.414 2.414a1 1 0 01-.707.293h-3.172a1 1 0 01-.707-.293l-2.414-2.414A1 1 0 006.586 13H4" />
          </svg>
          <p>暂无可用的智能体</p>
        </div>
      </div>

      <!-- 应用卡片网格 -->
      <div v-else class="grid gap-8 md:grid-cols-2">
        <AppCard v-for="item in list" :key="item.id" :item="item" />
      </div>

      <!-- 底部装饰 -->
      <footer class="text-center pt-8">
        <p class="text-sm text-slate-500">
          更多智能体正在开发中，敬请期待...
        </p>
      </footer>
    </div>
  </section>
</template>
