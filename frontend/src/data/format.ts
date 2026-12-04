import type { Money, MovieStatus, OrderStatus, SeatStatus, SeatType, ShowtimeStatus } from './types'

const zone = 'Asia/Ho_Chi_Minh'
const day = new Intl.DateTimeFormat('vi-VN', { timeZone: zone, day: '2-digit', month: '2-digit', year: 'numeric' })
const time = new Intl.DateTimeFormat('vi-VN', { timeZone: zone, hour: '2-digit', minute: '2-digit', hourCycle: 'h23' })
const weekday = new Intl.DateTimeFormat('vi-VN', { timeZone: zone, weekday: 'long' })
const currency = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND', maximumFractionDigits: 2 })

export function dateKey(iso: string | number): string {
  const [d, m, y] = day.format(new Date(iso)).split('/')
  return `${y}-${m}-${d}`
}

export function formatDate(iso: string): string {
  return day.format(new Date(iso))
}

export function formatTime(iso: string): string {
  return time.format(new Date(iso))
}

export function dayLabel(value: string): string {
  return weekday.format(new Date(value))
}

export function addDays(value: string, count: number): string {
  return dateKey(Date.parse(`${value}T12:00:00+07:00`) + count * 86_400_000)
}

export function isDate(value: string): boolean {
  return /^\d{4}-\d{2}-\d{2}$/.test(value) && Number.isFinite(Date.parse(value)) && dateKey(value) === value
}

export function formatMoney(value: Money): string {
  return currency.format(Number(value))
}

export function cents(value: Money): number {
  return Math.round(Number(value) * 100)
}

export function decimal(valueInCents: number): Money {
  return (valueInCents / 100).toFixed(2)
}

export function foldText(value: string): string {
  return value.toLowerCase().normalize('NFD').replace(/\p{Diacritic}/gu, '').replaceAll('đ', 'd').trim()
}

export function ageLabel(age: number | null): string {
  if (age === null) return 'Chưa phân loại'
  return age === 0 ? 'Mọi lứa tuổi' : `${age}+`
}

export const movieLabels: Record<MovieStatus, string> = {
  DANG_CHIEU: 'Đang chiếu', SAP_CHIEU: 'Sắp chiếu', NGUNG_CHIEU: 'Ngừng chiếu',
}

export const showtimeLabels: Record<ShowtimeStatus, string> = {
  DA_LEN_LICH: 'Đã lên lịch', DA_KET_THUC: 'Đã kết thúc', DA_HUY: 'Đã hủy',
}

export const orderLabels: Record<OrderStatus, string> = {
  CHO_THANH_TOAN: 'Chờ thanh toán', DA_XAC_NHAN: 'Đã xác nhận', HET_HAN: 'Hết hạn', DA_HUY: 'Đã hủy',
}

export const seatLabels: Record<SeatStatus, string> = {
  TRONG: 'Trống', DANG_GIU: 'Đang giữ', DA_BAN: 'Đã bán', BAO_TRI: 'Bảo trì',
}

export const seatTypeLabels: Record<SeatType, string> = {
  THUONG: 'Ghế thường', VIP: 'Ghế VIP', DOI: 'Ghế đôi',
}
