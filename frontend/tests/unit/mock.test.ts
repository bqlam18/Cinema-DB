import { describe, expect, it } from 'vitest'
import { dateKey, formatMoney, formatTime, isDate } from '../../src/data/format'
import { MockCinemaClient } from '../../src/data/mock-client'
import type { CreateOrderInput, MovieInput, ShowtimeInput } from '../../src/data/types'

const november = { tuNgay: '2026-11-01', denNgay: '2026-11-30' }
const sampleMovie: MovieInput = {
  maPhim: 'PHDEMO01', tenPhim: 'Phim thử', thoiLuongPhut: 100, ngayBatDauDuocChieu: '2026-11-01',
  ngayKetThucDuocChieu: '2026-12-31', trangThai: 'SAP_CHIEU', ngonNguGoc: null,
  tuoiToiThieu: null, tomTat: null, ngayKhoiChieu: null, posterUrl: null, trailerUrl: null,
}
const newShow: ShowtimeInput = {
  maPhong: 'PC001', maPhim: 'PH001', thoiDiemBatDau: '2026-11-09T22:15:00+07:00',
  thoiLuongApDung: 120, dinhDang: '2D', longTieng: null, phuDe: ['Tiếng Anh'], trangThai: 'DA_LEN_LICH',
}
const booking: CreateOrderInput = { maSuat: 'SC004', ghe: ['A2'], sanPham: [], email: 'demo@example.com' }

function createMock() {
  const data = new Map<string, string>()
  const storage = { getItem: (key: string) => data.get(key) ?? null, setItem: (key: string, value: string) => { data.set(key, value) } }
  let wall = 1000
  const clock = () => wall
  return {
    client: new MockCinemaClient(storage, clock),
    reload: () => new MockCinemaClient(storage, clock),
    advance: (milliseconds: number) => { wall += milliseconds },
  }
}

describe('Định dạng và truy vấn', () => {
  it('dùng ngày và giờ Việt Nam quanh mốc nửa đêm', () => {
    expect(dateKey('2026-11-30T17:01:00Z')).toBe('2026-12-01')
    expect(formatTime('2026-11-30T17:01:00Z')).toBe('00:01')
    expect(isDate('2026-02-29')).toBe(false)
    expect(isDate('2028-02-29')).toBe(true)
  })

  it('định dạng tiền VND và giữ phần lẻ của bình quân', () => {
    expect(formatMoney('239000.00').replace(/\s/g, ' ')).toBe('239.000 ₫')
    expect(formatMoney('79666.67').replace(/\s/g, ' ')).toBe('79.666,67 ₫')
  })

  it('tìm không dấu và lọc theo suất bán tại chi nhánh/ngày', async () => {
    const { client } = createMock()
    const found = await client.getMovies({ search: 'hanh trinh', date: '2026-11-09', branch: 'CN003', genre: 'Phiêu lưu' })
    expect(found.items.map((item) => item.maPhim)).toEqual(['PH001'])
    await expect(client.getMovies({ date: '2026-11-30' })).resolves.toEqual({ items: [], total: 0 })
  })
})

describe('Đơn giả lập', () => {
  it.each([
    ['DHV801', 'GIAM10', 'OK', '12000.00'],
    ['DHV802', 'GIAM10', 'SAI_PHIM', null],
    ['DHV803', 'GIAM10', 'SAI_CHI_NHANH', null],
    ['DHV804', 'TANGNUOC', 'OK', '0.00'],
    ['DHV805', 'GIAM10', 'CAN_VE_PHIM', null],
  ])('%s + %s trả %s mà chưa thay đổi đơn', async (id, code, reason, reduction) => {
    const { client } = createMock()
    const promo = await client.checkPromotion(id, code)
    expect(promo.maLyDo).toBe(reason)
    expect(promo.tienGiamDeXuat).toBe(reduction)
    if (code === 'TANGNUOC') expect(promo).toMatchObject({ maQuaTang: 'SP002', soLuongQuaTang: 1 })
    await expect(client.getOrder(id)).resolves.toMatchObject({ trangThai: 'CHO_THANH_TOAN', tienGiam: '0.00' })
  })

  it('giữ ghế qua tải lại, báo xung đột, hết hạn rồi cho giữ lại', async () => {
    const { client, reload, advance } = createMock()
    const order = await client.createOrder(booking)
    const map = await reload().getSeats('SC004')
    expect(map.seats.find((item) => item.soGhe === 'A2')?.trangThai).toBe('DANG_GIU')
    await expect(reload().createOrder(booking)).rejects.toMatchObject({ code: '23P01' })
    advance(300_000)
    await expect(reload().getOrder(order.maDon)).resolves.toMatchObject({ trangThai: 'HET_HAN' })
    await expect(client.confirmOrder(order.maDon, { phuongThuc: 'DEMO', idempotencyKey: 'expired' })).rejects.toMatchObject({ code: 'NGOAI_HAN_DON' })
    await expect(client.createOrder(booking)).resolves.toMatchObject({ trangThai: 'CHO_THANH_TOAN' })
  })

  it('giới hạn giữ ghế theo mốc 5 phút trước giờ chiếu', async () => {
    const { client } = createMock()
    const show = await client.createShowtime({ ...newShow, maPhong: 'PC002', thoiDiemBatDau: '2026-11-09T16:10:00+07:00', thoiLuongApDung: 15 })
    const order = await client.createOrder({ ...booking, maSuat: show.maSuat })
    expect(Date.parse(order.hanThanhToan) - Date.parse(order.serverNow)).toBe(180_000)
  })

  it('xác nhận và phát vé đúng một lần với khóa gửi lặp', async () => {
    const { client, reload } = createMock()
    const order = await client.createOrder({ ...booking, sanPham: [{ maSanPham: 'SP001', soLuong: 1 }] })
    const payment = { phuongThuc: 'DEMO', maNhap: 'GIAM10', idempotencyKey: 'same-request' } as const
    const first = await client.confirmOrder(order.maDon, payment)
    const repeated = await reload().confirmOrder(order.maDon, payment)
    expect(first).toMatchObject({ tongTien: '108000.00', trangThai: 'DA_XAC_NHAN', ve: [{ soGhe: 'A2' }] })
    expect(repeated.ve).toEqual(first.ve)
    await expect(client.getRevenue(november)).resolves.toMatchObject({ tongThu: '347000.00', soGiaoDich: 3 })
  })

  it('chốt đơn sản phẩm với quà coupon và giữ nguyên số tiền', async () => {
    const { client } = createMock()
    const order = await client.confirmOrder('DHV804', { phuongThuc: 'DEMO', maNhap: 'TANGNUOC', idempotencyKey: 'coupon' })
    expect(order).toMatchObject({ suat: null, ve: [], tongTien: '50000.00', quaTang: { maSanPham: 'SP002', soLuong: 1 } })
    const products = await client.getProducts('CN002')
    expect(products.items.find((item) => item.maSanPham === 'SP002')?.soLuongTon).toBe(98)
  })
})

describe('Quản trị giả lập', () => {
  it('thêm, sửa, xóa phim mới và báo mã trùng/tham chiếu', async () => {
    const { client } = createMock()
    await client.createMovie(sampleMovie)
    await expect(client.createMovie(sampleMovie)).rejects.toMatchObject({ code: '23505' })
    await client.updateMovie(sampleMovie.maPhim, { ...sampleMovie, thoiLuongPhut: 105 })
    await expect(client.getMovie(sampleMovie.maPhim)).resolves.toMatchObject({ thoiLuongPhut: 105 })
    await client.deleteMovie(sampleMovie.maPhim)
    await expect(client.getMovie(sampleMovie.maPhim)).rejects.toMatchObject({ code: 'P0002' })
    await expect(client.deleteMovie('PH001')).rejects.toMatchObject({ code: '23503' })
  })

  it('bảo vệ lịch sử và áp dụng riêng biên 15 phút của ràng buộc lịch', async () => {
    const { client } = createMock()
    await expect(client.updateShowtime('SC001', newShow)).rejects.toMatchObject({ code: 'P2001' })
    await expect(client.createShowtime({ ...newShow, thoiDiemBatDau: '2026-11-09T22:14:00+07:00' })).rejects.toMatchObject({ code: '23P01' })
    const show = await client.createShowtime(newShow)
    await expect(client.updateShowtime(show.maSuat, { ...newShow, thoiDiemBatDau: '2026-11-09T22:20:00+07:00' }))
      .resolves.toMatchObject({ thoiDiemBatDau: '2026-11-09T22:20:00+07:00' })
    await client.deleteShowtime(show.maSuat)
    await expect(client.getAdminShowtimes({ maSuat: show.maSuat })).resolves.toMatchObject({ total: 0 })
  })

  it('bỏ khoản đã hoàn, giữ rạp 0 và bao gồm hết ngày cuối', async () => {
    const { client } = createMock()
    const report = await client.getRevenue(november)
    expect(report).toMatchObject({ tongThu: '239000.00', binhQuanMoiRap: '79666.67', soGiaoDich: 2 })
    expect(report.items.map((row) => [row.maChiNhanh, row.tongThu, row.vuotBinhQuan])).toEqual([
      ['CN001', '189000.00', true], ['CN002', '50000.00', false], ['CN003', '0.00', false],
    ])
    await expect(client.getRevenue({ tuNgay: '2026-11-02', denNgay: '2026-11-02' })).resolves.toMatchObject({ tongThu: '239000.00' })
    await expect(client.getRevenue({ ...november, maChiNhanh: 'CN003' })).resolves.toMatchObject({ tongThu: '0.00', binhQuanMoiRap: null })
    await expect(client.getRevenue({ ...november, tuNgay: '2026-12-01' })).rejects.toMatchObject({ code: '22023' })
  })
})
