import { http } from '@/utils/http'

function normalize(app) {
  return {
    ...app,
    price: Number(app.price ?? 0),
    rating: Number(app.rating ?? 0),
    downloads: Number(app.downloads ?? 0),
    reviews: Number(app.reviews ?? 0),
    tags: app.tags || [],
    themeColor: app.themeColor || 'blue',
    systemPrompt: app.systemPrompt || ''
  }
}

// 获取应用列表 - 从数据库获取
export async function getApps() {
  const response = await http.get('/apps')
  const list = response.data.data
  return (Array.isArray(list) ? list : []).map(normalize)
}

// 根据 ID 获取单个应用 - 从数据库获取
export async function getAppById(id) {
  const response = await http.get(`/apps/${id}`)
  const app = response.data.data
  return app ? normalize(app) : null
}
