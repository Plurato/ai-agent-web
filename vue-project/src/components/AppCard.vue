<script setup>
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { Star, ChatLineSquare } from '@element-plus/icons-vue'

const props = defineProps({ item: { type: Object, required: true } })
const router = useRouter()

const isFree = computed(() => Number(props.item.price) === 0)

// 根据主题色返回对应的渐变类
const themeClasses = computed(() => {
  const themes = {
    orange: {
      gradient: 'from-orange-500 to-amber-500',
      glow: 'group-hover:shadow-orange-500/25',
      iconBg: 'bg-orange-500/20',
      tagBg: 'bg-orange-500/10 text-orange-300 border-orange-500/20',
      button: 'bg-gradient-to-r from-orange-500 to-amber-500 hover:from-orange-600 hover:to-amber-600'
    },
    blue: {
      gradient: 'from-blue-500 to-cyan-500',
      glow: 'group-hover:shadow-blue-500/25',
      iconBg: 'bg-blue-500/20',
      tagBg: 'bg-blue-500/10 text-blue-300 border-blue-500/20',
      button: 'bg-gradient-to-r from-blue-500 to-cyan-500 hover:from-blue-600 hover:to-cyan-600'
    }
  }
  return themes[props.item.themeColor] || themes.blue
})

// 点击卡片跳转到聊天页面
function handleClick() {
  router.push(`/chat/${props.item.id}`)
}
</script>

<template>
  <article
    @click="handleClick"
    class="group relative rounded-3xl bg-white/5 backdrop-blur-sm border border-white/10 p-8
           hover:bg-white/10 hover:border-white/20 hover:shadow-2xl
           transition-all duration-300 cursor-pointer overflow-hidden"
    :class="themeClasses.glow"
    role="button"
    tabindex="0"
    :aria-label="`打开 ${item.name} 聊天`"
    @keydown.enter="handleClick"
  >
    <!-- 装饰性渐变背景 -->
    <div 
      class="absolute -top-20 -right-20 w-40 h-40 rounded-full blur-3xl opacity-20 group-hover:opacity-40 transition-opacity duration-500"
      :class="`bg-gradient-to-br ${themeClasses.gradient}`"
    ></div>

    <div class="relative space-y-6">
      <!-- 头部：图标和标题 -->
      <div class="flex items-start gap-5">
        <!-- 应用图标 -->
        <div 
          class="flex-shrink-0 w-16 h-16 rounded-2xl flex items-center justify-center"
          :class="themeClasses.iconBg"
        >
          <img 
            :src="item.avatar" 
            :alt="item.name" 
            class="w-10 h-10 rounded-xl"
          />
        </div>

        <!-- 标题和描述 -->
        <div class="flex-1 min-w-0 space-y-2">
          <div class="flex items-center gap-3">
            <h3 class="text-xl font-bold text-white truncate">{{ item.name }}</h3>
            <span 
              v-if="isFree"
              class="flex-shrink-0 px-2.5 py-0.5 text-xs font-medium rounded-full bg-emerald-500/20 text-emerald-300 border border-emerald-500/30"
            >
              免费
            </span>
          </div>
          <p class="text-slate-400 text-sm line-clamp-2">{{ item.description }}</p>
        </div>
      </div>

      <!-- 评分和统计 -->
      <div class="flex items-center gap-6 text-sm">
        <div class="flex items-center gap-1.5 text-amber-400">
          <el-icon :size="16"><Star /></el-icon>
          <span class="font-medium">{{ item.rating }}</span>
        </div>
        <div class="flex items-center gap-1.5 text-slate-400">
          <el-icon :size="16"><ChatLineSquare /></el-icon>
          <span>{{ item.reviews }} 评价</span>
        </div>
        <div class="text-slate-500">
          {{ item.downloads.toLocaleString() }} 次使用
        </div>
      </div>

      <!-- 标签 -->
      <div class="flex flex-wrap gap-2">
        <span 
          v-for="tag in item.tags" 
          :key="tag"
          class="px-3 py-1 text-xs rounded-full border"
          :class="themeClasses.tagBg"
        >
          {{ tag }}
        </span>
      </div>

      <!-- 开始对话按钮 -->
      <button
        class="w-full py-3.5 rounded-xl text-white font-medium shadow-lg
               transform group-hover:scale-[1.02] transition-all duration-300"
        :class="themeClasses.button"
      >
        <span class="flex items-center justify-center gap-2">
          <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z" />
          </svg>
          开始对话
        </span>
      </button>
    </div>
  </article>
</template>

<style scoped>
.line-clamp-2 {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
</style>
