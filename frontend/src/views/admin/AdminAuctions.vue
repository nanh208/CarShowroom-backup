<template>
  <div>
    <div class="row between"><h1>Quản lý đấu giá</h1><button class="btn" @click="edit()">+ Tạo phiên đấu giá</button></div>
    <AdminLoader v-if="loading && !list.length" label="Đang tải các phiên đấu giá hàng hiếm…" />
    <div v-else class="card table-wrap">
      <table class="table">
        <thead><tr><th>ID</th><th>Xe</th><th>Khởi điểm / bước</th><th>Giá hiện tại</th><th>Lượt</th><th>Thời gian</th><th>Trạng thái</th><th>Người thắng</th><th /></tr></thead>
        <tbody><tr v-for="a in list" :key="a.id">
          <td>{{ a.id }}</td>
          <td style="min-width:260px">
            <div class="row" style="flex-wrap:nowrap">
              <img loading="lazy" decoding="async" v-if="a.images?.[0]" :src="a.images[0]" class="thumb" />
              <div>
                <b>{{ a.title }}</b>
                <div class="small muted">
                  <template v-if="a.productId">
                    <span class="mono">#{{ a.productId }}</span> · <code class="sku-pill">{{ a.sku || skuOf(a.productId) }}</code>
                    <span v-if="a.stockReserved" class="badge st-RESERVED">Đang giữ 1 sp</span>
                    <span v-else-if="a.orderCode" class="badge st-MOVED">Đã chuyển đơn</span>
                    <span v-else-if="a.cancelled || a.finalized" class="badge st-RELEASED">Đã hoàn kho</span>
                  </template>
                  <span v-else class="badge st-LEGACY">Chưa gắn kho</span>
                </div>
              </div>
            </div>
          </td>
          <td class="small" style="white-space:nowrap">{{ ty(a.startPrice) }}<br />+{{ ty(a.minIncrement) }}</td>
          <td class="price">{{ ty(a.currentPrice) }}</td><td>{{ a.bidCount }}</td>
          <td class="small" style="white-space:nowrap">{{ dt(a.startTime) }}<br />→ {{ dt(a.endTime) }}</td>
          <td><span :class="['badge', 'st-' + a.status]">{{ AUCTION_STATUS[a.status] }}</span></td>
          <td class="small">{{ a.winner?.fullName || '—' }}<br /><router-link v-if="a.orderCode" :to="`/orders/${a.orderCode}`">{{ a.orderCode }}</router-link></td>
          <td><div class="row" style="flex-wrap:nowrap;gap:6px">
            <button class="btn btn-sm btn-outline" @click="showBids(a)">Lượt đặt</button>
            <button v-if="!a.finalized && a.status !== 'CANCELLED'" class="btn btn-sm btn-outline" @click="edit(a)">Sửa</button>
            <button v-if="a.status === 'LIVE'" class="btn btn-sm" @click="act(a, 'close', 'Chốt phiên ngay và tạo đơn cho người thắng?')">Chốt</button>
            <button v-if="!a.finalized && a.status !== 'CANCELLED'" class="btn btn-sm btn-danger" @click="act(a, 'cancel', 'Huỷ phiên đấu giá và hoàn lại 1 sp về kho?')">Huỷ</button>
          </div></td>
        </tr></tbody>
      </table>
    </div>
    <div v-if="err" class="alert alert-error" style="margin-top:12px">{{ err }}</div>

    <div v-if="form" class="modal-bg" @click.self="form = null">
      <div class="modal">
        <h3>{{ form.id ? 'Sửa phiên #' + form.id : 'Tạo phiên đấu giá' }}</h3>
        <div class="alert alert-info small" style="margin-top:10px">
          Bắt buộc chọn <b>sản phẩm còn tồn kho (&ge; 1)</b>. Hệ thống sẽ tự động <b>giữ 1 sp trong kho</b> khi mở phiên và hoàn trả về kho nếu phiên bị huỷ hoặc kết thúc không có người đặt giá.
        </div>
        <div v-if="ferr" class="alert alert-error" style="margin-top:10px">{{ ferr }}</div>
        <div class="field" style="margin-top:12px">
          <label>Sản phẩm trong kho *</label>
          <select v-model="form.productId" class="input" :disabled="form.bidCount > 0" @change="onPickProduct">
            <option :value="null">— Chọn sản phẩm đang còn hàng trong kho —</option>
            <option
              v-for="p in products"
              :key="p.id"
              :value="p.id"
              :disabled="!isProductSelectable(p)"
            >
              #{{ p.id }} · {{ p.sku || '—' }} · {{ p.name }} — {{ p.active === false ? 'Đang ẩn' : (p.stock > 0 ? `tồn ${p.stock}` : 'HẾT HÀNG') }}{{ form.origProductId === p.id && form.stockReserved ? ' (đang giữ cho phiên này)' : '' }}
            </option>
          </select>
          <div v-if="selectedProduct && !isProductSelectable(selectedProduct)" class="small" style="color:var(--danger);margin-top:4px">
            Sản phẩm này hiện hết hàng hoặc đang ẩn — vui lòng nhập kho trước khi đưa lên đấu giá.
          </div>
        </div>
        <div v-if="selectedProduct?.hasVariants" class="field">
          <label>Biến thể trong kho *</label>
          <select v-model="form.variantId" class="input" :disabled="form.bidCount > 0">
            <option :value="null">— Chọn biến thể còn hàng —</option>
            <option
              v-for="v in selectedVariants"
              :key="v.id"
              :value="v.id"
              :disabled="!isVariantSelectable(v)"
            >
              {{ v.name }} — {{ v.stock > 0 ? `tồn ${v.stock}` : 'HẾT HÀNG' }}{{ form.origVariantId === v.id && form.stockReserved ? ' (đang giữ cho phiên này)' : '' }}
            </option>
          </select>
        </div>
        <div class="field"><label>Tên xe *</label><input v-model="form.title" class="input" placeholder="Ferrari F40 (1990)" /></div>
        <div class="form-grid">
          <div class="field"><label>Hãng</label><input v-model="form.brandName" class="input" /></div>
          <div class="field"><label>Năm phát hành</label><input v-model.number="form.year" type="number" class="input" /></div>
          <div class="field"><label>Phiên bản</label><input v-model="form.mileage" class="input" placeholder="Limited 1/500" /></div>
          <div class="field"><label>Giá khởi điểm (đ) *</label><input v-model.number="form.startPrice" type="number" class="input" :disabled="form.bidCount > 0" /></div>
          <div class="field"><label>Bước giá tối thiểu (đ) *</label><input v-model.number="form.minIncrement" type="number" class="input" /></div>
          <div></div>
          <div class="field"><label>Bắt đầu</label><input v-model="form.startTime" type="datetime-local" class="input" /></div>
          <div class="field"><label>Kết thúc *</label><input v-model="form.endTime" type="datetime-local" class="input" /></div>
        </div>
        <div class="field"><label>Mô tả</label><textarea v-model="form.description" rows="3" class="input" /></div>
        <div class="field"><label>Ảnh (mỗi dòng 1 URL)</label><textarea v-model="form.imagesText" rows="2" class="input" placeholder="/images/cars/f40.jpg" /></div>
        <div class="field"><label>Thông số (mỗi dòng "Tên: Giá trị")</label><textarea v-model="form.specsText" rows="4" class="input" /></div>
        <div class="row"><button class="btn" :disabled="!canSave" @click="save">Lưu</button><button class="btn btn-outline" @click="form = null">Huỷ</button></div>
      </div>
    </div>

    <div v-if="bidsOf" class="modal-bg" @click.self="bidsOf = null">
      <div class="modal">
        <h3>Lượt đặt giá — {{ bidsOf.title }}</h3>
        <div v-if="!bidList.length" class="muted" style="margin-top:12px">Chưa có lượt đặt.</div>
        <table v-else class="table" style="margin-top:12px"><tbody>
          <tr v-for="b in bidList" :key="b.id"><td>{{ b.name }}<div class="small muted">{{ b.email }}</div></td><td class="price">{{ vnd(b.amount) }}</td><td class="small">{{ dt(b.createdAt) }}</td></tr>
        </tbody></table>
        <button class="btn btn-outline" style="margin-top:12px" @click="bidsOf = null">Đóng</button>
      </div>
    </div>
  </div>
</template>
<script setup>
import { ref, computed, onMounted } from 'vue'
import api, { errMsg } from '../../api'
import AdminLoader from '../../components/admin/AdminLoader.vue'
import { vnd, dt, ty, AUCTION_STATUS } from '../../format'
const list = ref([]), products = ref([]), allVars = ref([]), loading = ref(true), form = ref(null), err = ref(''), ferr = ref(''), bidsOf = ref(null), bidList = ref([])
const local = s => s ? s.slice(0, 16) : ''
const skuOf = id => products.value.find(p => p.id === id)?.sku || '—'
const selectedProduct = computed(() => products.value.find(p => p.id === form.value?.productId) || null)
const selectedVariants = computed(() => allVars.value.filter(v => v.productId === form.value?.productId))
function isProductSelectable(p) {
  if (!p) return false
  if (form.value?.origProductId === p.id && form.value?.stockReserved) return true
  return p.active !== false && p.stock > 0
}
function isVariantSelectable(v) {
  if (!v) return false
  if (form.value?.origVariantId === v.id && form.value?.stockReserved) return true
  return v.stock > 0
}
const canSave = computed(() => {
  if (!form.value) return false
  if (form.value.id && form.value.bidCount > 0) return true
  if (!form.value.productId || !selectedProduct.value || !isProductSelectable(selectedProduct.value)) return false
  if (selectedProduct.value.hasVariants) {
    const v = selectedVariants.value.find(x => x.id === form.value.variantId)
    if (!v || !isVariantSelectable(v)) return false
  }
  return true
})
async function load() {
  loading.value = true
  try {
    const [a, p, v] = await Promise.all([
      api.get('/admin/auctions'),
      api.get('/admin/products', { params: { size: 500 } }),
      api.get('/admin/inventory/variants'),
    ])
    list.value = a.data
    products.value = (p.data.content || p.data).sort((x, y) => (y.stock > 0 ? 1 : 0) - (x.stock > 0 ? 1 : 0) || y.id - x.id)
    allVars.value = v.data
  } finally { loading.value = false }
}
function onPickProduct() {
  const f = form.value, p = selectedProduct.value
  if (!f || !p) return
  f.variantId = p.hasVariants ? (selectedVariants.value.find(isVariantSelectable)?.id || null) : null
  if (!f.id) {
    f.title = p.name
    f.brandName = p.brand?.name || ''
    if (!f.startPrice || f.startPrice <= 0) f.startPrice = p.price
    f.description = p.description || ''
    f.imagesText = (p.images || []).join('\n')
    const specs = { ...(p.specs || {}) }
    if (p.sku) specs['Mã SKU'] = p.sku
    if (p.scale) specs['Tỷ lệ'] = p.scale
    if (p.material) specs['Chất liệu'] = p.material
    f.specsText = Object.entries(specs).map(([k, v]) => `${k}: ${v}`).join('\n')
  }
}
function edit(a) {
  ferr.value = ''
  const now = new Date(Date.now() - new Date().getTimezoneOffset() * 60000)
  const base = a || { productId: null, variantId: null, stockReserved: false, title: '', brandName: '', year: new Date().getFullYear(), mileage: '', startPrice: 0, minIncrement: 100000, images: [], specs: {}, bidCount: 0,
    startTime: now.toISOString(), endTime: new Date(now.getTime() + 3 * 86400000).toISOString() }
  form.value = {
    ...base,
    origProductId: base.productId || null,
    origVariantId: base.variantId || null,
    startTime: local(base.startTime),
    endTime: local(base.endTime),
    imagesText: (base.images || []).join('\n'),
    specsText: Object.entries(base.specs || {}).map(([k, v]) => `${k}: ${v}`).join('\n'),
  }
}
async function save() {
  ferr.value = ''
  const f = form.value, specs = {}
  f.specsText.split('\n').forEach(l => { const i = l.indexOf(':'); if (i > 0) specs[l.slice(0, i).trim()] = l.slice(i + 1).trim() })
  const body = {
    productId: f.productId, variantId: f.variantId,
    title: f.title, brandName: f.brandName, year: f.year, mileage: f.mileage, description: f.description, startPrice: f.startPrice,
    minIncrement: f.minIncrement, startTime: f.startTime ? f.startTime + ':00' : null, endTime: f.endTime ? f.endTime + ':00' : null,
    images: f.imagesText.split('\n').map(s => s.trim()).filter(Boolean), specs,
  }
  try { f.id ? await api.put(`/admin/auctions/${f.id}`, body) : await api.post('/admin/auctions', body); form.value = null; load() } catch (e) { ferr.value = errMsg(e) }
}
async function act(a, what, q) { err.value = ''; if (!confirm(q)) return; try { await api.post(`/admin/auctions/${a.id}/${what}`) } catch (e) { err.value = errMsg(e) } load() }
async function showBids(a) { bidsOf.value = a; bidList.value = (await api.get(`/admin/auctions/${a.id}/bids`)).data }
onMounted(load)
</script>
<style scoped>
.thumb { width: 64px; height: 40px; object-fit: cover; border-radius: 6px; }
.st-LIVE { background: var(--danger); color: var(--text); } .st-SCHEDULED { background: var(--primary); color: var(--text); } .st-ENDED, .st-CANCELLED { background: #475569; }
.st-RESERVED { background: #0f766e; color: #fff; margin-left: 6px; font-size: .7rem; }
.st-MOVED { background: #1d4ed8; color: #fff; margin-left: 6px; font-size: .7rem; }
.st-RELEASED { background: #64748b; color: #fff; margin-left: 6px; font-size: .7rem; }
.st-LEGACY { background: #f59e0b; color: #111827; margin-left: 6px; font-size: .7rem; }
.sku-pill { background: var(--surface-2, #f1f5f9); border: 1px solid var(--border, #e2e8f0); padding: 1px 5px; border-radius: 4px; font-size: .75rem; font-weight: 600; }
.mono { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; }
.modal { max-width: 760px; }
</style>
