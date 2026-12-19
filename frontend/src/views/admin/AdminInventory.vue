<template>
  <div>
    <h1>Kho hàng</h1>
    <AdminLoader v-if="loading && !products.length" label="Đang tải tồn kho & lịch sử xuất nhập…" />
    <div v-else-if="loadErr && !products.length" class="card row between" style="border-left:4px solid var(--danger);gap:12px" role="alert">
      <div><b>Không tải được dữ liệu kho hàng</b><div class="small muted">{{ loadErr }}</div></div>
      <button class="btn btn-sm btn-primary" @click="load">Thử lại</button>
    </div>
    <template v-else>
    <div class="grid two">
      <div class="card">
        <h3>Điều chỉnh tồn kho</h3>
        <div v-if="err" class="alert alert-error">{{ err }}</div>
        <div v-if="ok" class="alert alert-success">{{ ok }}</div>
        <div class="field"><label>Sản phẩm</label>
          <select v-model="f.productId" class="input"><option v-for="p in products" :key="p.id" :value="p.id">#{{ p.id }} · {{ p.sku || '—' }} · {{ p.name }} (tồn {{ p.stock }})</option></select>
          <div v-if="selectedProduct" class="small muted row" style="gap:8px;margin-top:6px">
            <span>ID: <b class="mono">#{{ selectedProduct.id }}</b></span>
            <span>Mã SP (SKU): <code class="sku-pill">{{ selectedProduct.sku || 'Chưa có SKU' }}</code></span>
          </div>
        </div>
        <div v-if="vars.length" class="field"><label>Biến thể</label>
          <select v-model="f.variantId" class="input"><option v-for="v in vars" :key="v.id" :value="v.id">{{ v.name }} (tồn {{ v.stock }})</option></select></div>
        <div class="form-grid">
          <div class="field"><label>Số lượng (+ nhập / − xuất)</label><input v-model.number="f.delta" type="number" class="input" /></div>
          <div class="field"><label>Lý do</label><select v-model="f.reason" class="input"><option>Nhập hàng</option><option>Kiểm kê</option><option>Hàng lỗi / hỏng</option><option>Điều chỉnh kho</option></select></div>
        </div>
        <button class="btn" :disabled="!f.productId || !f.delta" @click="save">Lưu điều chỉnh</button>
      </div>
      <div class="card">
        <h3>Sắp hết hàng (≤ 5)</h3>
        <table class="table"><tbody>
          <tr v-for="p in low" :key="p.id"><td>{{ p.name }}<div class="small muted mono">#{{ p.id }} · {{ p.sku || '—' }}</div></td>
            <td><span :class="['badge', p.stock ? 'badge-PENDING' : 'badge-CANCELLED']">{{ p.stock }}</span></td>
            <td><button class="btn btn-sm btn-outline" @click="pick(p)">Nhập</button></td></tr>
          <tr v-if="!low.length"><td class="muted">Không có sản phẩm nào sắp hết.</td></tr>
        </tbody></table>
      </div>
    </div>
    <div class="card table-wrap" style="margin-top:24px">
      <div class="row between th">
        <h3>Danh sách tồn kho theo mã sản phẩm ({{ filteredProducts.length }})</h3>
        <input v-model.trim="q" class="input" style="max-width:300px" placeholder="Tìm theo ID (#12), mã SKU hoặc tên..." aria-label="Tìm theo ID, mã SKU hoặc tên sản phẩm" />
      </div>
      <table class="table">
        <thead><tr><th>ID</th><th>Mã SP (SKU)</th><th>Sản phẩm</th><th>Tồn kho</th><th /></tr></thead>
        <tbody>
          <tr v-for="p in filteredProducts" :key="p.id">
            <td class="mono small muted">#{{ p.id }}</td>
            <td><code class="sku-pill">{{ p.sku || '—' }}</code></td>
            <td><b>{{ p.name }}</b><div v-if="p.brand?.name" class="small muted">{{ p.brand.name }}</div></td>
            <td><span :class="['badge', p.stock > 5 ? 'badge-COMPLETED' : (p.stock > 0 ? 'badge-PENDING' : 'badge-CANCELLED')]">{{ p.stock }}</span></td>
            <td><button class="btn btn-sm btn-outline" @click="pick(p)">Điều chỉnh</button></td>
          </tr>
          <tr v-if="!filteredProducts.length"><td colspan="5" class="muted">Không tìm thấy sản phẩm khớp mã/tên.</td></tr>
        </tbody>
      </table>
    </div>
    <div class="card table-wrap" style="margin-top:24px">
      <h3>Lịch sử xuất nhập</h3>
      <table class="table">
        <thead><tr><th>Thời gian</th><th>ID</th><th>Mã SP (SKU)</th><th>Sản phẩm</th><th>Thay đổi</th><th>Tồn sau</th><th>Lý do</th><th>Người thực hiện</th></tr></thead>
        <tbody>
          <tr v-for="m in filteredMoves" :key="m.id">
            <td class="small">{{ dt(m.createdAt) }}</td>
            <td class="mono small muted">#{{ m.productId }}</td>
            <td><code class="sku-pill">{{ skuOf(m.productId) }}</code></td>
            <td>{{ m.productName }}</td>
            <td :style="{ color: m.delta > 0 ? 'var(--success, #2e7d32)' : 'var(--danger)', fontWeight: 700 }">{{ m.delta > 0 ? '+' : '' }}{{ m.delta }}</td>
            <td>{{ m.after }}</td><td class="small">{{ m.reason }}</td><td class="small muted">{{ m.byUser }}</td>
          </tr>
          <tr v-if="!filteredMoves.length"><td colspan="8" class="muted">Không có lịch sử xuất nhập khớp bộ lọc.</td></tr>
        </tbody>
      </table>
    </div>
    </template>
  </div>
</template>
<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import api, { errMsg } from '../../api'
import AdminLoader from '../../components/admin/AdminLoader.vue'
const products = ref([]), allVars = ref([]), moves = ref([]), loading = ref(true), loadErr = ref(''), err = ref(''), ok = ref(''), q = ref('')
const f = ref({ productId: null, variantId: null, delta: 10, reason: 'Nhập hàng' })
const productMap = computed(() => { const m = new Map(); for (const p of products.value) m.set(p.id, p); return m })
const selectedProduct = computed(() => productMap.value.get(f.value.productId) || null)
const skuOf = id => productMap.value.get(id)?.sku || '—'
const matchesQuery = (p, kw) => !kw || `${p.id} #${p.id} ${p.sku || ''} ${p.name || ''} ${p.brand?.name || ''}`.toLowerCase().includes(kw)
const filteredProducts = computed(() => { const kw = q.value.toLowerCase(); return products.value.filter(p => matchesQuery(p, kw)) })
const filteredMoves = computed(() => {
  const kw = q.value.toLowerCase()
  if (!kw) return moves.value
  return moves.value.filter(m => {
    const p = productMap.value.get(m.productId)
    return `${m.productId} #${m.productId} ${p?.sku || ''} ${m.productName || ''}`.toLowerCase().includes(kw)
  })
})
const vars = computed(() => allVars.value.filter(v => v.productId === f.value.productId))
const low = computed(() => products.value.filter(p => p.active !== false && p.stock <= 5).sort((a, b) => a.stock - b.stock))
watch(() => f.value.productId, () => { f.value.variantId = vars.value[0]?.id || null })
const dt = s => s ? new Date(s).toLocaleString('vi-VN') : ''
const pick = p => { f.value.productId = p.id; f.value.delta = 10; f.value.reason = 'Nhập hàng'; window.scrollTo({ top: 0, behavior: 'smooth' }) }
const load = async () => {
  loading.value = true
  loadErr.value = ''
  try {
    const [a, b, c] = await Promise.all([api.get('/admin/products', { params: { size: 500 } }), api.get('/admin/inventory/variants'), api.get('/admin/inventory/movements')])
    products.value = a.data.content || a.data; allVars.value = b.data; moves.value = c.data
    if (!f.value.productId && products.value.length) f.value.productId = products.value[0].id
  } catch (e) { loadErr.value = errMsg(e, 'Không kết nối được máy chủ kho hàng') } finally { loading.value = false }
}
const save = async () => {
  err.value = ok.value = ''
  try { const r = (await api.post('/admin/inventory/adjust', f.value)).data; ok.value = `Đã cập nhật. Tồn mới: ${r.stock}`; load() } catch (e) { err.value = errMsg(e) }
}
onMounted(load)
</script>
<style scoped>.two { grid-template-columns: minmax(0, 1.2fr) minmax(0, 1fr); gap: 24px; } @media (max-width: 899px) { .two { grid-template-columns: 1fr; } } h3 { margin-bottom: 12px; } .th { gap: 12px; flex-wrap: wrap; margin-bottom: 12px; } .th h3 { margin-bottom: 0; } .mono { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; } .sku-pill { background: var(--surface-2, #f1f5f9); border: 1px solid var(--border, #e2e8f0); padding: 2px 6px; border-radius: 5px; font-size: .82rem; font-weight: 600; }</style>
