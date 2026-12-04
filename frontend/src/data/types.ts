export type Money = string
export type MovieStatus = 'DANG_CHIEU' | 'SAP_CHIEU' | 'NGUNG_CHIEU'
export type ShowtimeStatus = 'DA_LEN_LICH' | 'DA_KET_THUC' | 'DA_HUY'
export type LocationStatus = 'HOAT_DONG' | 'NGUNG_HOAT_DONG'
export type SeatStatus = 'TRONG' | 'DANG_GIU' | 'DA_BAN' | 'BAO_TRI'
export type SeatType = 'THUONG' | 'VIP' | 'DOI'
export type OrderStatus = 'CHO_THANH_TOAN' | 'DA_XAC_NHAN' | 'HET_HAN' | 'DA_HUY'

export interface Page<T> {
  items: T[]
  total: number
}

export interface MovieInput {
  maPhim: string
  tenPhim: string
  thoiLuongPhut: number
  ngayBatDauDuocChieu: string
  ngayKetThucDuocChieu: string
  trangThai: MovieStatus
  ngonNguGoc: string | null
  tuoiToiThieu: number | null
  tomTat: string | null
  ngayKhoiChieu: string | null
  posterUrl: string | null
  trailerUrl: string | null
}

export interface Movie extends MovieInput {
  theLoai: string[]
  dinhDang: string[]
  backdropUrl?: string | null
}

export interface MovieFilters {
  search?: string
  genre?: string
  status?: MovieStatus
  branch?: string
  date?: string
  page?: number
  size?: number
}

export interface Branch {
  maChiNhanh: string
  tenChiNhanh: string
  diaChi: string
  trangThai: LocationStatus
}

export interface Room {
  maPhong: string
  tenPhong: string
  maChiNhanh: string
  dinhDang: string[]
  trangThai: LocationStatus
}

export interface ShowtimeInput {
  maPhim: string
  maPhong: string
  thoiDiemBatDau: string
  thoiLuongApDung: number
  dinhDang: string
  longTieng: string | null
  phuDe: string[]
  trangThai: ShowtimeStatus
}

export interface Showtime extends ShowtimeInput {
  maSuat: string
  maChiNhanh: string
  tenChiNhanh: string
  tenPhong: string
  tenPhim: string
  posterUrl: string | null
  tuoiToiThieu: number | null
  ngonNguGoc: string | null
  dangBan: boolean
}

export interface ShowtimeFilters {
  maSuat?: string
  maPhim?: string
  maChiNhanh?: string
  maPhong?: string
  date?: string
}

export interface Seat {
  soGhe: string
  hangGhe: string
  viTriTrongHang: number
  loaiGhe: SeatType
  trangThai: SeatStatus
  donGiaVe: Money | null
}

export interface SeatMap {
  maPhong: string
  serverNow: string
  seats: Seat[]
}

export interface Product {
  maSanPham: string
  tenSanPham: string
  loaiSanPham: 'BAP_RANG' | 'NUOC_UONG' | 'COMBO' | 'MERCHANDISE'
  moTa: string | null
  giaBan: Money
  soLuongTon: number
}

export interface ProductSelection {
  maSanPham: string
  soLuong: number
}

export interface CreateOrderInput {
  maSuat: string | null
  maChiNhanh?: string
  ghe: string[]
  sanPham: ProductSelection[]
  email?: string
  sdt?: string
}

export interface OrderProduct extends ProductSelection {
  tenSanPham: string
  donGiaTaiDat: Money
}

export interface OrderSeat {
  soDong: number
  soGhe: string
  loaiGhe: SeatType
  donGiaVe: Money
}

export interface Ticket {
  maVe: string
  maQr: string
  soGhe: string
}

export interface Order {
  maDon: string
  maChiNhanh: string
  tenChiNhanh: string
  trangThai: OrderStatus
  thoiDiemTao: string
  hanThanhToan: string
  serverNow: string
  suat: Showtime | null
  ghe: OrderSeat[]
  sanPham: OrderProduct[]
  quaTang: OrderProduct | null
  tamTinh: Money
  tienGiam: Money
  tongTien: Money
  ve: Ticket[]
  thanhToan: { maGiaoDich: string; thoiDiemXacNhan: string; soTien: Money } | null
}

export interface PromotionResult {
  hopLe: boolean
  maLyDo: string
  thongBao: string
  tienGiamDeXuat: Money | null
  maQuaTang: string | null
  soLuongQuaTang: number | null
  tenQuaTang?: string | null
}

export interface ConfirmOrderInput {
  maNhap?: string
  phuongThuc: 'DEMO'
  idempotencyKey: string
}

export interface Promotion {
  maNhap: string
  ten: string
  loai: 'VOUCHER' | 'COUPON'
  batDau: string
  ketThuc: string
  maPhim: string[]
  maChiNhanh: string[]
}

export interface RevenueFilters {
  tuNgay: string
  denNgay: string
  maChiNhanh?: string
}

export interface RevenueItem {
  maChiNhanh: string
  tenChiNhanh: string
  tongThu: Money
  soGiaoDich: number
  vuotBinhQuan: boolean | null
}

export interface Revenue extends Omit<RevenueFilters, 'maChiNhanh'> {
  tongThu: Money
  soGiaoDich: number
  binhQuanMoiRap: Money | null
  items: RevenueItem[]
}

export class CinemaError extends Error {
  constructor(
    public readonly code: string,
    message: string,
    public readonly fields?: Record<string, string>,
  ) {
    super(message)
    this.name = 'CinemaError'
  }
}

export interface CinemaClient {
  getMovies(filters?: MovieFilters): Promise<Page<Movie>>
  getMovie(maPhim: string): Promise<Movie>
  getBranches(): Promise<Page<Branch>>
  getRooms(maChiNhanh: string): Promise<Page<Room>>
  getShowtimes(filters?: ShowtimeFilters): Promise<Page<Showtime>>
  getSeats(maSuat: string): Promise<SeatMap>
  getProducts(maChiNhanh: string): Promise<Page<Product>>
  createOrder(input: CreateOrderInput): Promise<Order>
  getOrder(maDon: string): Promise<Order>
  checkPromotion(maDon: string, maNhap: string): Promise<PromotionResult>
  confirmOrder(maDon: string, input: ConfirmOrderInput): Promise<Order>
  getAdminMovies(filters?: MovieFilters): Promise<Page<Movie>>
  createMovie(input: MovieInput): Promise<Movie>
  updateMovie(maPhim: string, input: Omit<MovieInput, 'maPhim'>): Promise<Movie>
  deleteMovie(maPhim: string): Promise<void>
  getAdminShowtimes(filters?: ShowtimeFilters): Promise<Page<Showtime>>
  createShowtime(input: ShowtimeInput): Promise<Showtime>
  updateShowtime(maSuat: string, input: ShowtimeInput): Promise<Showtime>
  deleteShowtime(maSuat: string): Promise<void>
  getRevenue(filters: RevenueFilters): Promise<Revenue>
  getPromotions(): Promise<Page<Promotion>>
}
