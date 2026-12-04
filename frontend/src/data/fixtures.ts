import { cents, decimal } from './format'
import type { Branch, Movie, Order, Product, Promotion, Room, Showtime, ShowtimeInput } from './types'

export const demoDate = '2026-11-09'
export const demoStart = Date.parse(`${demoDate}T16:02:00+07:00`)

export type StoredShowtime = ShowtimeInput & { maSuat: string }
export type StoredOrder = Order & { maNhap?: string; idempotencyKey?: string }
export type Receipt = { branch: string; at: string; amount: string; status: 'THANH_CONG' | 'DA_HOAN_TIEN' | 'THAT_BAI' }

export interface DemoState {
  wallStart: number
  movies: Movie[]
  showtimes: StoredShowtime[]
  orders: StoredOrder[]
  products: Record<string, Product[]>
  receipts: Receipt[]
  nextOrder: number
  nextShowtime: number
}

export const branches: Branch[] = [
  { maChiNhanh: 'CN001', tenChiNhanh: 'Rạp Minh Họa 1', diaChi: '10 Đường Minh Họa, Phường A, TP. Hồ Chí Minh', trangThai: 'HOAT_DONG' },
  { maChiNhanh: 'CN002', tenChiNhanh: 'Rạp Minh Họa 2', diaChi: '20 Đường Minh Họa, Phường B, TP. Hồ Chí Minh', trangThai: 'HOAT_DONG' },
  { maChiNhanh: 'CN003', tenChiNhanh: 'Rạp Minh Họa 3 - chi nhánh mới', diaChi: 'TP. Hồ Chí Minh', trangThai: 'HOAT_DONG' },
]

export const rooms: Room[] = [
  { maPhong: 'PC001', tenPhong: 'Phòng 1', maChiNhanh: 'CN001', dinhDang: ['2D'], trangThai: 'HOAT_DONG' },
  { maPhong: 'PC002', tenPhong: 'Phòng 1', maChiNhanh: 'CN002', dinhDang: ['2D', '3D'], trangThai: 'HOAT_DONG' },
  { maPhong: 'PC003', tenPhong: 'Phòng 1', maChiNhanh: 'CN003', dinhDang: ['2D'], trangThai: 'HOAT_DONG' },
]

const baseMovie = {
  ngayKhoiChieu: '2026-10-01', ngayBatDauDuocChieu: '2026-10-01', ngayKetThucDuocChieu: '2026-12-31',
  trangThai: 'DANG_CHIEU', ngonNguGoc: 'Tiếng Việt', trailerUrl: null,
} as const

const movies: Movie[] = [
  {
    ...baseMovie, maPhim: 'PH001', tenPhim: 'Hành trình bình minh', thoiLuongPhut: 120, tuoiToiThieu: 13,
    tomTat: 'Hai người bạn lên đường qua những dãy núi phía Bắc để đón bình minh. Chuyến đi đưa họ tới những nơi xa lạ và buộc cả hai đối diện với lựa chọn đã né tránh từ lâu.',
    theLoai: ['Phiêu lưu', 'Gia đình'], dinhDang: ['2D', '3D'], posterUrl: '/images/ph001.webp', backdropUrl: '/images/hero.webp',
  },
  {
    ...baseMovie, maPhim: 'PH002', tenPhim: 'Thành phố tương lai', thoiLuongPhut: 105, tuoiToiThieu: 16, ngonNguGoc: 'Tiếng Anh',
    tomTat: 'Tại một thành phố nơi mọi quyết định đều do máy tính dự đoán, một nhà khoa học nhận được tín hiệu báo trước vụ mất điện. Cô chỉ còn một đêm để tìm ra người đã gửi tin.',
    theLoai: ['Khoa học viễn tưởng'], dinhDang: ['2D', '3D'], posterUrl: '/images/ph002.webp',
  },
  {
    ...baseMovie, maPhim: 'PH003', tenPhim: 'Ngày vui của chúng mình', thoiLuongPhut: 100, tuoiToiThieu: 0,
    tomTat: 'Một người cha đưa con về quê thăm ông bà. Từ chuyến đạp xe đầu tiên đến buổi thả diều bên sông, hai cha con dần tìm lại những khoảng thời gian đã bỏ lỡ.',
    theLoai: ['Gia đình'], dinhDang: ['2D'], posterUrl: '/images/ph003.webp',
  },
]

function show(
  maSuat: string, maPhim: string, maPhong: string, start: string, thoiLuongApDung: number,
  trangThai: ShowtimeInput['trangThai'] = 'DA_LEN_LICH', dinhDang = '2D',
  longTieng: string | null = null, phuDe: string[] = [],
): StoredShowtime {
  return { maSuat, maPhim, maPhong, thoiDiemBatDau: `${start}:00+07:00`, thoiLuongApDung, trangThai, dinhDang, longTieng, phuDe }
}

const showtimes: StoredShowtime[] = [
  show('SC001', 'PH001', 'PC001', '2026-11-02T18:00', 120, 'DA_KET_THUC'),
  show('SC002', 'PH003', 'PC001', '2026-11-02T20:15', 100, 'DA_KET_THUC'),
  show('SC003', 'PH002', 'PC002', '2026-11-02T18:30', 105, 'DA_KET_THUC', '2D', null, ['Tiếng Việt']),
  show('SC004', 'PH001', 'PC001', `${demoDate}T18:00`, 120),
  show('SC005', 'PH002', 'PC001', `${demoDate}T20:15`, 105, 'DA_LEN_LICH', '2D', 'Tiếng Việt', ['Tiếng Việt', 'Tiếng Anh']),
  show('SC006', 'PH001', 'PC003', `${demoDate}T18:00`, 120),
  show('SC007', 'PH003', 'PC001', '2026-11-10T18:00', 100),
  show('SC008', 'PH002', 'PC002', '2026-12-05T18:00', 105, 'DA_KET_THUC', '3D', null, ['Tiếng Việt']),
  show('SCDEMO01', 'PH001', 'PC002', `${demoDate}T19:30`, 120, 'DA_LEN_LICH', '3D'),
  show('SCDEMO02', 'PH003', 'PC002', `${demoDate}T17:00`, 100),
  show('SCDEMO03', 'PH002', 'PC002', '2026-11-10T20:00', 105, 'DA_LEN_LICH', '3D', null, ['Tiếng Việt']),
  show('SCDEMO04', 'PH001', 'PC001', '2026-11-11T19:30', 120),
]

const productDetails: Pick<Product, 'maSanPham' | 'tenSanPham' | 'loaiSanPham' | 'moTa'>[] = [
  { maSanPham: 'SP001', tenSanPham: 'Bắp rang nhỏ', loaiSanPham: 'BAP_RANG', moTa: 'Một phần bắp rang nhỏ.' },
  { maSanPham: 'SP002', tenSanPham: 'Nước uống nhỏ', loaiSanPham: 'NUOC_UONG', moTa: 'Một ly nước nhỏ.' },
  { maSanPham: 'SP003', tenSanPham: 'Combo một người', loaiSanPham: 'COMBO', moTa: 'Bắp rang và nước uống cho một người.' },
  { maSanPham: 'SP004', tenSanPham: 'Móc khóa phim', loaiSanPham: 'MERCHANDISE', moTa: 'Móc khóa lưu niệm.' },
]

const products: DemoState['products'] = {
  CN001: [[30000, 99], [25000, 100], [50000, 100], [80000, 30]].map(([price, stock], index) => product(index, price, stock)),
  CN002: [[32000, 100], [26000, 99], [50000, 99]].map(([price, stock], index) => product(index, price, stock)),
  CN003: [product(0, 30000, 80)],
}

function product(index: number, price: number, stock: number): Product {
  return { ...productDetails[index], giaBan: decimal(price * 100), soLuongTon: stock }
}

export interface MockPromotion extends Promotion {
  min: number
  limit: number | null
  benefit: { percent: number; cap: number } | { discount: number } | { product: string; count: number }
}

const campaign = { batDau: '2026-10-01T00:00:00+07:00', ketThuc: '2026-12-01T00:00:00+07:00' }
export const promotions: MockPromotion[] = [
  { ...campaign, maNhap: 'GIAM10', ten: 'Giảm 10 phần trăm', loai: 'VOUCHER', maPhim: ['PH001'], maChiNhanh: ['CN001'], min: 100000, limit: 100, benefit: { percent: 10, cap: 50000 } },
  { ...campaign, maNhap: 'TANGNUOC', ten: 'Tặng một nước nhỏ', loai: 'COUPON', maPhim: [], maChiNhanh: ['CN002'], min: 50000, limit: 100, benefit: { product: 'SP002', count: 1 } },
  { ...campaign, maNhap: 'HETLUOT', ten: 'Mã không còn lượt', loai: 'VOUCHER', maPhim: [], maChiNhanh: ['CN001'], min: 0, limit: 0, benefit: { discount: 10000 } },
  { ...campaign, ketThuc: '2026-11-01T00:00:00+07:00', maNhap: 'MAHETHAN', ten: 'Mã hết thời gian', loai: 'VOUCHER', maPhim: [], maChiNhanh: ['CN001'], min: 0, limit: 10, benefit: { discount: 10000 } },
  { ...campaign, maNhap: 'DON300K', ten: 'Mã dành cho đơn từ 300.000', loai: 'VOUCHER', maPhim: ['PH001'], maChiNhanh: ['CN001'], min: 300000, limit: 10, benefit: { discount: 10000 } },
  { ...campaign, maNhap: 'QUAHET', ten: 'Coupon yêu cầu nhiều quà hơn tồn', loai: 'COUPON', maPhim: [], maChiNhanh: ['CN002'], min: 0, limit: 10, benefit: { product: 'SP002', count: 1000 } },
  { ...campaign, maNhap: 'CHUACAUHINH', ten: 'Mã chưa chọn chi nhánh', loai: 'VOUCHER', maPhim: [], maChiNhanh: [], min: 0, limit: null, benefit: { discount: 10000 } },
]

const receipts: Receipt[] = [
  { branch: 'CN001', at: '2026-11-02T17:52:00+07:00', amount: '189000.00', status: 'THANH_CONG' },
  { branch: 'CN001', at: '2026-11-02T17:50:30+07:00', amount: '189000.00', status: 'THAT_BAI' },
  { branch: 'CN002', at: '2026-11-02T16:02:00+07:00', amount: '50000.00', status: 'THANH_CONG' },
  { branch: 'CN002', at: '2026-11-08T16:02:00+07:00', amount: '50000.00', status: 'DA_HOAN_TIEN' },
  { branch: 'CN002', at: '2026-12-05T17:47:00+07:00', amount: '290000.00', status: 'THANH_CONG' },
]

export const holdDuration = 5 * 60_000

export function showtimeDto(showtime: StoredShowtime, catalog: Movie[], now: number): Showtime {
  const movie = catalog.find((item) => item.maPhim === showtime.maPhim)!
  const room = rooms.find((item) => item.maPhong === showtime.maPhong)!
  const branch = branches.find((item) => item.maChiNhanh === room.maChiNhanh)!
  return {
    ...showtime,
    maChiNhanh: branch.maChiNhanh, tenChiNhanh: branch.tenChiNhanh, tenPhong: room.tenPhong,
    tenPhim: movie.tenPhim, posterUrl: movie.posterUrl, tuoiToiThieu: movie.tuoiToiThieu, ngonNguGoc: movie.ngonNguGoc,
    dangBan: showtime.trangThai === 'DA_LEN_LICH' && movie.trangThai === 'DANG_CHIEU' &&
      now < Date.parse(showtime.thoiDiemBatDau) - holdDuration,
  }
}

function sampleOrder(id: string, branch: string, showtimeId: string | null, productIndex: number, quantity: number): Order {
  const showtime = showtimes.find((item) => item.maSuat === showtimeId)
  const item = products[branch][productIndex]
  const tamTinh = decimal((showtime ? 9_000_000 : 0) + cents(item.giaBan) * quantity)
  return {
    maDon: id, maChiNhanh: branch, tenChiNhanh: branches.find((item) => item.maChiNhanh === branch)!.tenChiNhanh,
    trangThai: 'CHO_THANH_TOAN', thoiDiemTao: `${demoDate}T16:00:00+07:00`,
    hanThanhToan: `${demoDate}T16:05:00+07:00`, serverNow: new Date(demoStart).toISOString(),
    suat: showtime ? showtimeDto(showtime, movies, demoStart) : null,
    ghe: showtime ? [{ soDong: 1, soGhe: 'A1', loaiGhe: 'THUONG', donGiaVe: '90000.00' }] : [],
    sanPham: [{ maSanPham: item.maSanPham, tenSanPham: item.tenSanPham, soLuong: quantity, donGiaTaiDat: item.giaBan }],
    tamTinh, tongTien: tamTinh, tienGiam: '0.00', ve: [], quaTang: null, thanhToan: null,
  }
}

export function initialState(wallStart: number): DemoState {
  return structuredClone({
    wallStart, movies, showtimes, products, receipts, nextOrder: 1, nextShowtime: 1,
    orders: [
      sampleOrder('DHV801', 'CN001', 'SC004', 0, 1),
      sampleOrder('DHV802', 'CN001', 'SC005', 0, 1),
      sampleOrder('DHV803', 'CN003', 'SC006', 0, 1),
      sampleOrder('DHV804', 'CN002', null, 2, 1),
      sampleOrder('DHV805', 'CN001', null, 2, 2),
    ],
  })
}
