import { createRouter, createWebHistory } from 'vue-router'
import { isAuthenticated } from '@/utils/auth'

const Apps = () => import('@/views/AppsView.vue')
const Login = () => import('@/views/LoginView.vue')
const Register = () => import('@/views/RegisterView.vue')
const Home = () => import('@/views/HomeView.vue')

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', redirect: '/home' },
    { path: '/login', name: 'login', component: Login, meta: { guest: true } },
    { path: '/register', name: 'register', component: Register, meta: { guest: true } },
    { path: '/home', name: 'home', component: Home, meta: { requiresAuth: true } },
    { path: '/apps', name: 'apps', component: Apps, meta: { requiresAuth: true } },
  ],
})

// 路由守卫
router.beforeEach((to, from, next) => {
  const authenticated = isAuthenticated()

  // 需要认证的页面
  if (to.meta.requiresAuth && !authenticated) {
    next('/login')
    return
  }

  // 已登录用户访问登录/注册页面，重定向到首页
  if (to.meta.guest && authenticated) {
    next('/home')
    return
  }

  next()
})

export default router
