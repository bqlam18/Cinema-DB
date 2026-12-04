import { cents, dateKey, decimal, foldText, formatMoney, isDate } from './format'
import { branches, demoStart, holdDuration, initialState, promotions, rooms, showtimeDto } from './fixtures'
import type { DemoState, StoredOrder, StoredShowtime } from './fixtures'
import { CinemaError } from './types'
import type {
  CinemaClient, ConfirmOrderInput, CreateOrderInput, Movie, MovieFilters, MovieInput, Order,
  Page, Product, Promotion, PromotionResult, Revenue, RevenueFilters, Seat, Showtime, ShowtimeFilters, ShowtimeInput,
} from './types'

type DemoStorage = Pick<Storage, 'getItem' | 'setItem'>
const storageKey = 'cinel09.mock.v1'
const hour = 60 * 60_000
const cleaningTime = 15 * 60_000

function page<T>(items: T[]): Page<T> {
  return { items, total: items.length }
}

function missing(label: string): never {
  throw new CinemaError('P0002', `Không tìm thấy ${label}.`)
}

function liveOrder(order: StoredOrder, now: number): Order {
  const { idempotencyKey: _key, maNhap: _code, ...dto } = order
  return {
    ...dto,
    serverNow: new Date(now).toISOString(),
    trangThai: dto.trangThai === 'CHO_THANH_TOAN' && Date.parse(dto.hanThanhToan) <= now ? 'HET_HAN' : dto.trangThai,
  }
}

function matchShowtime(item: Showtime, filters: ShowtimeFilters): boolean {
  return (!filters.maSuat || item.maSuat === filters.maSuat) &&
    (!filters.maPhim || item.maPhim === filters.maPhim) &&
    (!filters.maPhong || item.maPhong === filters.maPhong) &&
    (!filters.maChiNhanh || item.maChiNhanh === filters.maChiNhanh) &&
    (!filters.date || dateKey(item.thoiDiemBatDau) === filters.date)
}

function seatsFor(state: DemoState, show: Showtime, now: number, ignoreOrder?: string): Seat[] {
  const taken = new Map<string, Seat['trangThai']>()
  if (show.maSuat === 'SC004') {
    for (const seat of ['B4', 'B5', 'C7', 'D7', 'D8']) taken.set(seat, 'DA_BAN')
  }
  if (show.maSuat === 'SC001' || show.maSuat === 'SC008') {
    for (const seat of show.maSuat === 'SC001' ? ['A1', 'A2'] : ['A2', 'A3']) taken.set(seat, 'DA_BAN')
  }
  for (const order of state.orders) {
    if (order.maDon === ignoreOrder || order.suat?.maSuat !== show.maSuat) continue
    const status = liveOrder(order, now).trangThai
    if (status !== 'DA_XAC_NHAN' && status !== 'CHO_THANH_TOAN') continue
    for (const seat of order.ghe) taken.set(seat.soGhe, status === 'DA_XAC_NHAN' ? 'DA_BAN' : 'DANG_GIU')
  }

  return Array.from('ABCDEF').flatMap((hangGhe) => Array.from({ length: hangGhe === 'F' ? 8 : 10 }, (_, index) => {
    const viTriTrongHang = index + 1
    const soGhe = `${hangGhe}${viTriTrongHang}`
    const loaiGhe = hangGhe === 'F' || (show.maPhong === 'PC002' && soGhe === 'A3') ? 'DOI'
      : hangGhe === 'E' || (show.maPhong === 'PC002' && soGhe === 'A2') ? 'VIP' : 'THUONG'
    const maintenance = (show.maPhong === 'PC001' && soGhe === 'A3') || soGhe === 'E10'
    const base = show.dinhDang === '3D' ? 105000 : show.maChiNhanh === 'CN002' ? 85000 : 90000
    const amount = loaiGhe === 'DOI' ? base + 65000 : loaiGhe === 'VIP' ? base + 15000 : base
    return {
      soGhe, hangGhe, viTriTrongHang, loaiGhe,
      trangThai: maintenance ? 'BAO_TRI' : taken.get(soGhe) ?? 'TRONG',
      donGiaVe: maintenance ? null : decimal(amount * 100),
    }
  }))
}

const invalidPromotion = (maLyDo: string, thongBao: string): PromotionResult => ({
  hopLe: false, maLyDo, thongBao, tienGiamDeXuat: null, maQuaTang: null, soLuongQuaTang: null,
})

function reviewPromotion(state: DemoState, order: StoredOrder, code: string, now: number): PromotionResult {
  const promo = promotions.find((item) => item.maNhap === code.trim())
  if (!promo) return invalidPromotion('KHONG_CO_MA', 'Không tìm thấy mã khuyến mãi.')
  if (order.trangThai !== 'CHO_THANH_TOAN') return invalidPromotion('DON_KHONG_CHO_THANH_TOAN', 'Đơn đã kết thúc.')
  if (liveOrder(order, now).trangThai === 'HET_HAN') return invalidPromotion('NGOAI_HAN_DON', 'Đơn đã hết hạn giữ chỗ.')
  if (now < Date.parse(promo.batDau) || now >= Date.parse(promo.ketThuc)) {
    return invalidPromotion('NGOAI_HIEU_LUC', 'Mã chưa bắt đầu hoặc đã hết hạn.')
  }
  if (order.suat && !showtimeDto(state.showtimes.find((item) => item.maSuat === order.suat?.maSuat)!, state.movies, now).dangBan) {
    return invalidPromotion('SUAT_KHONG_HOP_LE', 'Suất đã ngừng nhận đặt vé.')
  }
  if (!promo.maChiNhanh.length) return invalidPromotion('CHUA_CAU_HINH_CHI_NHANH', 'Mã chưa có chi nhánh áp dụng.')
  if (!promo.maChiNhanh.includes(order.maChiNhanh)) return invalidPromotion('SAI_CHI_NHANH', 'Mã chưa được cấp cho chi nhánh của đơn.')
  if (promo.maPhim.length && (!order.suat || !order.ghe.length)) return invalidPromotion('CAN_VE_PHIM', 'Mã yêu cầu đơn có vé phim còn hiệu lực.')
  if (promo.maPhim.length && order.suat && !promo.maPhim.includes(order.suat.maPhim)) {
    return invalidPromotion('SAI_PHIM', 'Mã không áp dụng cho phim trong đơn.')
  }
  const subtotal = cents(order.tamTinh)
  if (subtotal < promo.min * 100) return invalidPromotion('CHUA_DAT_TOI_THIEU', `Đơn cần đạt tối thiểu ${formatMoney(String(promo.min))}.`)
  const used = state.orders.filter((item) => item.maNhap === promo.maNhap && item.trangThai === 'DA_XAC_NHAN').length
  const seedUses = promo.maNhap === 'GIAM10' || promo.maNhap === 'TANGNUOC' ? 1 : 0
  if (promo.limit !== null && used + seedUses >= promo.limit) return invalidPromotion('HET_LUOT', 'Mã đã hết lượt sử dụng.')

  const accepted: PromotionResult = {
    hopLe: true, maLyDo: 'OK', thongBao: 'Khuyến mãi hợp lệ.',
    tienGiamDeXuat: '0.00', maQuaTang: null, soLuongQuaTang: null,
  }
  const benefit = promo.benefit
  if ('product' in benefit) {
    const gift = state.products[order.maChiNhanh]?.find((item) => item.maSanPham === benefit.product)
    const bought = order.sanPham.find((item) => item.maSanPham === benefit.product)?.soLuong ?? 0
    if (!gift || gift.soLuongTon < benefit.count + bought) return invalidPromotion('QUA_KHONG_KHA_DUNG', 'Số lượng quà tại chi nhánh không đủ.')
    return { ...accepted, maQuaTang: gift.maSanPham, tenQuaTang: gift.tenSanPham, soLuongQuaTang: benefit.count }
  }
  const reduction = 'percent' in benefit ? Math.min(subtotal * benefit.percent / 100, benefit.cap * 100) : benefit.discount * 100
  return { ...accepted, tienGiamDeXuat: decimal(Math.min(subtotal, Math.round(reduction))) }
}

function validateMovie(input: MovieInput): MovieInput {
  const fields: Record<string, string> = {}
  const maPhim = input.maPhim.trim()
  const tenPhim = input.tenPhim.trim()
  if (!maPhim || maPhim.length > 20) fields.maPhim = 'Nhập mã phim, tối đa 20 ký tự.'
  if (!tenPhim || tenPhim.length > 200) fields.tenPhim = 'Nhập tên phim, tối đa 200 ký tự.'
  if (!Number.isInteger(input.thoiLuongPhut) || input.thoiLuongPhut < 1) fields.thoiLuongPhut = 'Nhập số phút nguyên dương.'
  if (!isDate(input.ngayBatDauDuocChieu)) fields.ngayBatDauDuocChieu = 'Chọn ngày bắt đầu.'
  if (!isDate(input.ngayKetThucDuocChieu) || input.ngayKetThucDuocChieu < input.ngayBatDauDuocChieu) {
    fields.ngayKetThucDuocChieu = 'Ngày kết thúc phải bằng hoặc sau ngày bắt đầu.'
  }
  if (input.tuoiToiThieu !== null && (!Number.isInteger(input.tuoiToiThieu) || input.tuoiToiThieu < 0 || input.tuoiToiThieu > 32767)) {
    fields.tuoiToiThieu = 'Tuổi phải là số nguyên từ 0 đến 32.767.'
  }
  if (input.ngayKhoiChieu && !isDate(input.ngayKhoiChieu)) fields.ngayKhoiChieu = 'Chọn ngày khởi chiếu hợp lệ.'
  if (Object.keys(fields).length) throw new CinemaError('22023', 'Kiểm tra lại thông tin phim.', fields)
  return { ...input, maPhim, tenPhim }
}

function validateShowtime(state: DemoState, input: ShowtimeInput, original?: StoredShowtime): ShowtimeInput {
  const starts = Date.parse(input.thoiDiemBatDau)
  const movie = state.movies.find((item) => item.maPhim === input.maPhim)
  const room = rooms.find((item) => item.maPhong === input.maPhong)
  const fields: Record<string, string> = {}
  if (!movie) fields.maPhim = 'Chọn phim hợp lệ.'
  if (!room || room.trangThai !== 'HOAT_DONG') fields.maPhong = 'Chọn phòng đang hoạt động.'
  if (!movie?.dinhDang.includes(input.dinhDang) || !room?.dinhDang.includes(input.dinhDang)) {
    fields.dinhDang = 'Định dạng cần được cả phim và phòng hỗ trợ.'
  }
  if (!Number.isFinite(starts) || !/(?:Z|[+-]\d\d:\d\d)$/.test(input.thoiDiemBatDau)) {
    fields.thoiDiemBatDau = 'Nhập thời điểm bắt đầu hợp lệ.'
  } else if (movie && (dateKey(starts) < movie.ngayBatDauDuocChieu || dateKey(starts) > movie.ngayKetThucDuocChieu)) {
    fields.thoiDiemBatDau = 'Suất phải nằm trong kỳ chiếu của phim.'
  }
  if (!Number.isInteger(input.thoiLuongApDung) || input.thoiLuongApDung <= 0) fields.thoiLuongApDung = 'Nhập số phút nguyên dương.'
  if (Object.keys(fields).length) throw new CinemaError('22023', 'Kiểm tra lại thông tin suất chiếu.', fields)

  if (input.trangThai !== 'DA_HUY') {
    const end = starts + input.thoiLuongApDung * 60_000 + cleaningTime
    const overlap = state.showtimes.find((item) => {
      if (item.maSuat === original?.maSuat || item.maPhong !== input.maPhong || item.trangThai === 'DA_HUY') return false
      const otherStart = Date.parse(item.thoiDiemBatDau)
      const otherEnd = otherStart + item.thoiLuongApDung * 60_000 + cleaningTime
      return starts < otherEnd && otherStart < end
    })
    if (overlap) throw new CinemaError('23P01', `Trùng lịch với ${overlap.maSuat}. Phòng cần 15 phút vệ sinh giữa hai suất.`, {
      thoiDiemBatDau: 'Chọn thời điểm còn trống cho phòng này.',
    })
  }
  return {
    ...input,
    longTieng: input.longTieng?.trim() || null,
    phuDe: [...new Set(input.phuDe.map((item) => item.trim()).filter(Boolean))],
  }
}

export class MockCinemaClient implements CinemaClient {
  private memory: DemoState | undefined

  constructor(
    private readonly storage?: DemoStorage,
    private readonly wallNow = Date.now,
    private readonly locks?: LockManager,
  ) {}

  private save(state: DemoState) {
    this.memory = structuredClone(state)
    try { this.storage?.setItem(storageKey, JSON.stringify(state)) } catch { /* The demo still runs in memory. */ }
  }

  private snapshot() {
    let existing: DemoState | undefined
    try {
      const raw = this.storage?.getItem(storageKey)
      if (raw) {
        const parsed = JSON.parse(raw) as DemoState | null
        if (parsed && Array.isArray(parsed.movies) && Array.isArray(parsed.showtimes) && Array.isArray(parsed.orders) &&
            Number.isFinite(parsed.wallStart) && parsed.products && Array.isArray(parsed.receipts)) existing = parsed
      }
    } catch { /* A broken or blocked store can be recreated. */ }

    const wall = this.wallNow()
    const state = existing ?? (this.memory && structuredClone(this.memory)) ?? initialState(wall)
    if (!existing && !this.memory) this.save(state)
    const elapsed = Math.max(0, wall - state.wallStart)
    const now = demoStart + elapsed
    if (elapsed >= hour && !state.orders.some((order) => liveOrder(order, now).trangThai === 'CHO_THANH_TOAN')) {
      // Restart the sample schedule after a long idle period without reviving expired holds.
      for (const order of state.orders) order.trangThai = liveOrder(order, now).trangThai
      state.wallStart = wall
      return { state, now: demoStart }
    }
    return { state, now }
  }

  private async mutate<T>(update: (state: DemoState, now: number) => T): Promise<T> {
    const apply = () => {
      const { state, now } = this.snapshot()
      const result = update(state, now)
      this.save(state)
      return result
    }
    return this.locks ? this.locks.request(storageKey, apply) : apply()
  }

  async reset() {
    const reset = () => this.save(initialState(this.wallNow()))
    if (this.locks) await this.locks.request(storageKey, reset)
    else reset()
  }

  private movieList(filters: MovieFilters, admin: boolean): Page<Movie> {
    const { state, now } = this.snapshot()
    const keyword = foldText(filters.search ?? '')
    const items = state.movies.filter((movie) => {
      if (!admin && movie.trangThai === 'NGUNG_CHIEU' && !filters.status) return false
      if (keyword && !foldText(`${movie.tenPhim} ${movie.maPhim}`).includes(keyword)) return false
      if (filters.genre && !movie.theLoai.includes(filters.genre)) return false
      if (filters.status && filters.status !== movie.trangThai) return false
      if (!filters.branch && !filters.date) return true
      return state.showtimes.some((showtime) => {
        if (showtime.maPhim !== movie.maPhim || showtime.trangThai !== 'DA_LEN_LICH') return false
        const dto = showtimeDto(showtime, state.movies, now)
        return dto.dangBan && matchShowtime(dto, { maChiNhanh: filters.branch, date: filters.date })
      })
    })
    const size = filters.size ?? items.length
    const offset = ((filters.page ?? 1) - 1) * size
    return { items: items.slice(offset, offset + size), total: items.length }
  }

  async getMovies(filters: MovieFilters = {}) { return this.movieList(filters, false) }
  async getAdminMovies(filters: MovieFilters = {}) { return this.movieList(filters, true) }

  async getMovie(id: string) {
    return this.snapshot().state.movies.find((movie) => movie.maPhim === id) ?? missing('phim')
  }

  async getBranches() { return page(structuredClone(branches)) }

  async getRooms(id: string) {
    if (!branches.some((item) => item.maChiNhanh === id)) missing('chi nhánh')
    return page(structuredClone(rooms.filter((room) => room.maChiNhanh === id)))
  }

  private showtimeList(filters: ShowtimeFilters, admin: boolean): Page<Showtime> {
    const { state, now } = this.snapshot()
    const items = state.showtimes
      .filter((item) => admin || filters.maSuat || item.trangThai === 'DA_LEN_LICH')
      .map((item) => showtimeDto(item, state.movies, now))
      .filter((item) => matchShowtime(item, filters))
      .sort((a, b) => Date.parse(a.thoiDiemBatDau) - Date.parse(b.thoiDiemBatDau) || a.maSuat.localeCompare(b.maSuat))
    return page(items)
  }

  async getShowtimes(filters: ShowtimeFilters = {}) { return this.showtimeList(filters, false) }
  async getAdminShowtimes(filters: ShowtimeFilters = {}) { return this.showtimeList(filters, true) }

  async getSeats(id: string) {
    const { state, now } = this.snapshot()
    const show = state.showtimes.find((item) => item.maSuat === id) ?? missing('suất chiếu')
    return { maPhong: show.maPhong, serverNow: new Date(now).toISOString(), seats: seatsFor(state, showtimeDto(show, state.movies, now), now) }
  }

  async getProducts(id: string): Promise<Page<Product>> {
    if (!branches.some((item) => item.maChiNhanh === id)) missing('chi nhánh')
    return page(this.snapshot().state.products[id] ?? [])
  }

  async createOrder(input: CreateOrderInput) {
    return this.mutate((state, now) => {
      const email = input.email?.trim() ?? ''
      const phone = input.sdt?.trim() ?? ''
      if (!(email || phone) || (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) ||
          (phone && !/^(?:0|\+84)\d{9}$/.test(phone))) {
        throw new CinemaError('22023', 'Nhập email hoặc số điện thoại hợp lệ để nhận vé hay cập nhật đơn.', { contact: 'Kiểm tra email hoặc số điện thoại.' })
      }

      const stored = input.maSuat ? state.showtimes.find((item) => item.maSuat === input.maSuat) ?? missing('suất chiếu') : null
      const showtime = stored ? showtimeDto(stored, state.movies, now) : null
      if (showtime && !showtime.dangBan) throw new CinemaError('SUAT_NGUNG_BAN', 'Suất đã ngừng nhận đặt vé. Vui lòng chọn suất khác.')
      const branch = branches.find((item) => item.maChiNhanh === (showtime?.maChiNhanh ?? input.maChiNhanh)) ?? missing('chi nhánh')

      if ((showtime && !input.ghe.length) || (!showtime && (input.ghe.length || !input.sanPham.length))) {
        throw new CinemaError('22023', showtime ? 'Chọn ít nhất một ghế.' : 'Chọn ít nhất một sản phẩm.')
      }
      if (new Set(input.ghe).size !== input.ghe.length) throw new CinemaError('22023', 'Danh sách ghế có mã trùng.')
      const seats = showtime ? seatsFor(state, showtime, now) : []
      const selected = input.ghe.map((code, index) => {
        const seat = seats.find((item) => item.soGhe === code)
        if (!seat || seat.trangThai !== 'TRONG' || seat.donGiaVe === null) {
          throw new CinemaError('23P01', `Ghế ${code} không còn trống. Vui lòng chọn lại.`)
        }
        return { soDong: index + 1, soGhe: code, loaiGhe: seat.loaiGhe, donGiaVe: seat.donGiaVe }
      })

      if (new Set(input.sanPham.map((item) => item.maSanPham)).size !== input.sanPham.length) {
        throw new CinemaError('22023', 'Danh sách sản phẩm có mã trùng.')
      }
      const products = input.sanPham.map((item) => {
        const product = state.products[branch.maChiNhanh]?.find((entry) => entry.maSanPham === item.maSanPham)
        if (!product || !Number.isInteger(item.soLuong) || item.soLuong < 1 || item.soLuong > product.soLuongTon) {
          throw new CinemaError('SAN_PHAM_KHONG_KHA_DUNG', 'Sản phẩm đã hết hoặc số lượng vượt tồn kho tại chi nhánh.')
        }
        return { ...item, tenSanPham: product.tenSanPham, donGiaTaiDat: product.giaBan }
      })

      const tamTinh = decimal(selected.reduce((sum, item) => sum + cents(item.donGiaVe), 0) +
        products.reduce((sum, item) => sum + cents(item.donGiaTaiDat) * item.soLuong, 0))
      const deadline = showtime ? Math.min(now + holdDuration, Date.parse(showtime.thoiDiemBatDau) - holdDuration) : now + holdDuration
      const order: StoredOrder = {
        maDon: `DHD${String(state.nextOrder++).padStart(4, '0')}`, maChiNhanh: branch.maChiNhanh, tenChiNhanh: branch.tenChiNhanh,
        thoiDiemTao: new Date(now).toISOString(), hanThanhToan: new Date(deadline).toISOString(), serverNow: new Date(now).toISOString(),
        trangThai: 'CHO_THANH_TOAN', suat: showtime, ghe: selected, sanPham: products,
        quaTang: null, tamTinh, tienGiam: '0.00', tongTien: tamTinh, ve: [], thanhToan: null,
      }
      state.orders.push(order)
      return liveOrder(order, now)
    })
  }

  async getOrder(id: string) {
    const { state, now } = this.snapshot()
    return liveOrder(state.orders.find((item) => item.maDon === id) ?? missing('đơn hàng'), now)
  }

  async checkPromotion(id: string, code: string) {
    const { state, now } = this.snapshot()
    return reviewPromotion(state, state.orders.find((item) => item.maDon === id) ?? missing('đơn hàng'), code, now)
  }

  async confirmOrder(id: string, input: ConfirmOrderInput) {
    return this.mutate((state, now) => {
      const order = state.orders.find((item) => item.maDon === id) ?? missing('đơn hàng')
      if (input.phuongThuc !== 'DEMO' || !input.idempotencyKey) throw new CinemaError('22023', 'Yêu cầu thanh toán demo không hợp lệ.')
      if (order.trangThai === 'DA_XAC_NHAN' && order.idempotencyKey === input.idempotencyKey) return liveOrder(order, now)
      const status = liveOrder(order, now).trangThai
      if (status === 'HET_HAN') throw new CinemaError('NGOAI_HAN_DON', 'Đơn đã hết hạn. Vui lòng tạo đơn mới.')
      if (status !== 'CHO_THANH_TOAN') throw new CinemaError('P2002', 'Đơn không còn chờ thanh toán.')

      if (order.suat) {
        const stored = state.showtimes.find((item) => item.maSuat === order.suat?.maSuat) ?? missing('suất chiếu')
        const show = showtimeDto(stored, state.movies, now)
        const availability = seatsFor(state, show, now, order.maDon)
        if (!show.dangBan || order.ghe.some((seat) => availability.find((entry) => entry.soGhe === seat.soGhe)?.trangThai !== 'TRONG')) {
          throw new CinemaError('23P01', 'Suất chiếu hoặc ghế đã chọn không còn khả dụng.')
        }
      }

      const internalCode = input.maNhap?.trim()
      const promotion = internalCode ? reviewPromotion(state, order, internalCode, now) : null
      if (promotion && !promotion.hopLe) throw new CinemaError(promotion.maLyDo, promotion.thongBao, { maNhap: promotion.thongBao })
      const catalog = state.products[order.maChiNhanh] ?? []
      const gift = promotion?.maQuaTang ? catalog.find((item) => item.maSanPham === promotion.maQuaTang) : undefined
      const quantities = new Map(order.sanPham.map((item) => [item.maSanPham, item.soLuong]))
      const giftCount = promotion?.soLuongQuaTang ?? 0
      if (gift) quantities.set(gift.maSanPham, (quantities.get(gift.maSanPham) ?? 0) + giftCount)
      for (const [code, count] of quantities) {
        const product = catalog.find((item) => item.maSanPham === code)
        if (!product || product.soLuongTon < count) throw new CinemaError('SAN_PHAM_KHONG_KHA_DUNG', 'Sản phẩm không còn đủ số lượng tại rạp.')
        product.soLuongTon -= count
      }

      order.trangThai = 'DA_XAC_NHAN'
      order.maNhap = internalCode
      order.idempotencyKey = input.idempotencyKey
      order.tienGiam = promotion?.tienGiamDeXuat ?? '0.00'
      order.tongTien = decimal(cents(order.tamTinh) - cents(order.tienGiam))
      order.quaTang = gift ? { maSanPham: gift.maSanPham, tenSanPham: gift.tenSanPham, soLuong: giftCount, donGiaTaiDat: '0.00' } : null
      order.thanhToan = { maGiaoDich: `GD-${id}`, thoiDiemXacNhan: new Date(now).toISOString(), soTien: order.tongTien }
      order.ve = order.ghe.map(({ soDong, soGhe }) => ({ maVe: `VE-${id}-${soDong}`, maQr: `CINEL09-DEMO:${id}:${soDong}`, soGhe }))
      state.receipts.push({ branch: order.maChiNhanh, at: order.thanhToan.thoiDiemXacNhan, amount: order.tongTien, status: 'THANH_CONG' })
      return liveOrder(order, now)
    })
  }

  async createMovie(input: MovieInput) {
    return this.mutate((state) => {
      const dto = validateMovie(input)
      if (state.movies.some((item) => item.maPhim === dto.maPhim)) {
        throw new CinemaError('23505', 'Mã phim đã tồn tại.', { maPhim: 'Dùng một mã phim khác.' })
      }
      const movie = { ...dto, theLoai: [], dinhDang: [] }
      state.movies.push(movie)
      return movie
    })
  }

  async updateMovie(id: string, input: Omit<MovieInput, 'maPhim'>) {
    return this.mutate((state) => {
      const existing = state.movies.find((item) => item.maPhim === id) ?? missing('phim')
      const dto = validateMovie({ ...input, maPhim: id })
      if (state.showtimes.some((item) => item.maPhim === id && item.trangThai !== 'DA_HUY' &&
        (dateKey(item.thoiDiemBatDau) < dto.ngayBatDauDuocChieu || dateKey(item.thoiDiemBatDau) > dto.ngayKetThucDuocChieu))) {
        throw new CinemaError('P2003', 'Khoảng ngày mới loại một suất của phim đã có.')
      }
      Object.assign(existing, dto)
      return existing
    })
  }

  async deleteMovie(id: string) {
    return this.mutate((state) => {
      const movie = state.movies.find((item) => item.maPhim === id) ?? missing('phim')
      if (movie.theLoai.length || movie.dinhDang.length || state.showtimes.some((item) => item.maPhim === id) ||
          promotions.some((item) => item.maPhim.includes(id))) {
        throw new CinemaError('23503', 'Phim đã có dữ liệu tham chiếu, không thể xóa.')
      }
      state.movies = state.movies.filter((item) => item.maPhim !== id)
    })
  }

  async createShowtime(input: ShowtimeInput) {
    return this.mutate((state, now) => {
      if (input.trangThai !== 'DA_LEN_LICH') throw new CinemaError('P2001', 'Suất mới phải ở trạng thái đã lên lịch.')
      const item = { ...validateShowtime(state, input), maSuat: `SCWEB${String(state.nextShowtime++).padStart(3, '0')}` }
      state.showtimes.push(item)
      return showtimeDto(item, state.movies, now)
    })
  }

  async updateShowtime(id: string, input: ShowtimeInput) {
    return this.mutate((state, now) => {
      const original = state.showtimes.find((item) => item.maSuat === id) ?? missing('suất chiếu')
      if (original.trangThai !== 'DA_LEN_LICH') throw new CinemaError('P2001', 'Không sửa suất đã kết thúc hoặc đã hủy.')
      const confirmedOrHeld = state.orders.some((order) => order.suat?.maSuat === id &&
        ['CHO_THANH_TOAN', 'DA_XAC_NHAN'].includes(liveOrder(order, now).trangThai))
      const historySeats = id === 'SC004'
      const modifiesSchedule = input.maPhim !== original.maPhim || input.maPhong !== original.maPhong ||
        Date.parse(input.thoiDiemBatDau) !== Date.parse(original.thoiDiemBatDau) || input.thoiLuongApDung !== original.thoiLuongApDung ||
        input.dinhDang !== original.dinhDang || input.trangThai === 'DA_HUY'
      if (modifiesSchedule && (confirmedOrHeld || historySeats)) {
        throw new CinemaError('SUAT_CO_DON', 'Suất đã có vé hoặc đang giữ chỗ. Không thể đổi lịch, phòng, phim, định dạng hoặc hủy.')
      }
      Object.assign(original, validateShowtime(state, input, original))
      return showtimeDto(original, state.movies, now)
    })
  }

  async deleteShowtime(id: string) {
    return this.mutate((state) => {
      const original = state.showtimes.find((item) => item.maSuat === id) ?? missing('suất chiếu')
      if (original.trangThai !== 'DA_LEN_LICH') throw new CinemaError('P2001', 'Không xóa suất đã kết thúc hoặc đã hủy.')
      if (state.orders.some((order) => order.suat?.maSuat === id)) throw new CinemaError('23503', 'Suất đã có đơn tham chiếu, không thể xóa.')
      state.showtimes = state.showtimes.filter((item) => item.maSuat !== id)
    })
  }

  async getRevenue({ tuNgay, denNgay, maChiNhanh }: RevenueFilters): Promise<Revenue> {
    if (!isDate(tuNgay) || !isDate(denNgay) || denNgay < tuNgay) {
      throw new CinemaError('22023', 'Khoảng ngày thống kê không hợp lệ.', { denNgay: 'Ngày kết thúc phải bằng hoặc sau ngày bắt đầu.' })
    }
    if (maChiNhanh && !branches.some((item) => item.maChiNhanh === maChiNhanh && item.trangThai === 'HOAT_DONG')) missing('chi nhánh thống kê')
    const receipts = this.snapshot().state.receipts.filter((item) => item.status === 'THANH_CONG' &&
      dateKey(item.at) >= tuNgay && dateKey(item.at) <= denNgay)
    const branchesInScope = branches.filter((item) => item.trangThai === 'HOAT_DONG' && (!maChiNhanh || item.maChiNhanh === maChiNhanh))
    const rows = branchesInScope.map(({ maChiNhanh, tenChiNhanh }) => {
      const transactions = receipts.filter((item) => item.branch === maChiNhanh)
      return { maChiNhanh, tenChiNhanh, total: transactions.reduce((sum, item) => sum + cents(item.amount), 0), soGiaoDich: transactions.length }
    })
    const total = rows.reduce((sum, item) => sum + item.total, 0)
    const average = maChiNhanh ? null : total / rows.length
    return {
      tuNgay, denNgay, tongThu: decimal(total), soGiaoDich: rows.reduce((sum, row) => sum + row.soGiaoDich, 0),
      binhQuanMoiRap: average === null ? null : decimal(Math.round(average)),
      items: rows.map(({ total, ...row }) => ({ ...row, tongThu: decimal(total), vuotBinhQuan: average === null ? null : total > average })),
    }
  }

  async getPromotions(): Promise<Page<Promotion>> {
    return page(structuredClone(promotions.map(({ maNhap, ten, loai, batDau, ketThuc, maPhim, maChiNhanh }) => (
      { maNhap, ten, loai, batDau, ketThuc, maPhim, maChiNhanh }
    ))))
  }
}
