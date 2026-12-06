import { randomUUID } from 'node:crypto'
import { expect, test } from '@playwright/test'
import type { Page } from '@playwright/test'
import type { Page as DataPage, SeatMap, Showtime } from '../../src/data/types'

async function capture(page: Page, filename: string) {
  if (process.env.CINEL09_CAPTURE === '1') {
    await page.screenshot({ path: `../docs/anh/${filename}.png`, animations: 'disabled' })
  }
}

async function signIn(page: Page, path: string) {
  await page.goto(path)
  await expect(page.getByRole('heading', { name: 'Đăng nhập quản trị' })).toBeVisible()
  const password = process.env.CINEMA_ADMIN_PASSWORD
  expect(Boolean(password)).toBe(true)
  await page.getByLabel('Mật khẩu quản trị').fill(password!)
  await page.getByRole('button', { name: 'Đăng nhập', exact: true }).click()
}

test('quản trị gọi thủ tục thêm, sửa và xóa phim', async ({ page }) => {
  await signIn(page, '/quan-tri/phim')
  await expect(page.getByRole('row').filter({ hasText: 'PH001' })).toBeVisible()
  const code = `PHLIVE${randomUUID().slice(0, 8).toUpperCase()}`
  const film = page.getByRole('row').filter({ hasText: code })
  const dialog = page.getByRole('dialog')
  await page.getByRole('button', { name: 'Thêm phim' }).click()
  await dialog.getByLabel('Mã phim').fill(code)
  await dialog.getByLabel('Tên phim').fill('Phim thử Phần 3')
  await dialog.getByLabel('Thời lượng (phút)').fill('100')
  try {
    await dialog.getByRole('button', { name: 'Lưu phim' }).click()
    await expect(film).toContainText('100 phút')
    await page.getByRole('button', { name: `Sửa ${code}`, exact: true }).click()
    await dialog.getByLabel('Thời lượng (phút)').fill('105')
    await dialog.getByRole('button', { name: 'Lưu phim' }).click()
    await expect(film).toContainText('105 phút')
    await page.reload()
    await expect(film).toContainText('105 phút')
    await capture(page, 'p3_live_phim')
    await page.getByRole('button', { name: `Xóa ${code}`, exact: true }).click()
    await dialog.getByRole('button', { name: 'Xóa phim', exact: true }).click()
    await expect(page.getByRole('status').filter({ hasText: 'Đã xóa phim' })).toBeVisible()
    await expect(page.getByRole('row').filter({ hasText: 'PH001' })).toBeVisible()
    await expect(film).toHaveCount(0)
  } catch (error) {
    await page.request.delete(`/api/v1/admin/movies/${code}`)
    throw error
  }
})

test('quản trị đăng nhập, đọc thống kê và thấy lỗi trigger PostgreSQL', async ({ page }) => {
  await signIn(page, '/quan-tri/thong-ke?tuNgay=2026-11-01&denNgay=2026-11-30')
  await expect(page.locator('.metric--money')).toContainText('604.000 ₫')
  await expect(page.getByText('Chế độ API')).toBeVisible()
  await capture(page, 'p3_live_thong_ke')

  await page.getByRole('link', { name: 'Quản lý suất chiếu' }).click()
  await page.getByRole('button', { name: 'Sửa SC001', exact: true }).click()
  const dialog = page.getByRole('dialog')
  await dialog.getByLabel('Thời điểm bắt đầu (giờ Việt Nam)').fill('2026-11-29T18:05')
  await dialog.getByRole('button', { name: 'Lưu suất chiếu' }).click()
  await expect(dialog.getByText('P2001', { exact: true })).toBeVisible()
  await capture(page, 'p3_live_trigger')
  await dialog.getByRole('button', { name: 'Đóng', exact: true }).last().click()
  await expect(page.getByRole('row').filter({ hasText: 'SC001' })).toContainText('18:00')
  await page.getByRole('button', { name: 'Đăng xuất' }).click()
  await expect(page.getByRole('heading', { name: 'Đăng nhập quản trị' })).toBeVisible()
})

test('đặt vé bằng PostgreSQL, xác nhận và mở lại QR từ API', async ({ page }) => {
  const errors: string[] = []
  page.on('pageerror', (error) => errors.push(error.message))
  const list = await page.request.get('/api/v1/showtimes?maPhim=PH001&maChiNhanh=CN001')
  expect(list.ok()).toBe(true)
  const { items } = await list.json() as DataPage<Showtime>
  const show = items.find((item) => item.dangBan && item.maPhong.startsWith('PCW'))
  expect(Boolean(show)).toBe(true)
  const date = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Ho_Chi_Minh' }).format(new Date(show!.thoiDiemBatDau))

  await page.goto('/')
  await expect(page.getByRole('heading', { name: 'Running Man Việt Nam 2026: Về Nhà', level: 1 })).toBeVisible()
  await page.goto(`/phim/PH001?date=${date}&branch=CN001#lich-chieu`)
  await page.locator(`a[href="/dat-ve/${show!.maSuat}"]`).click()
  const seatResponse = await page.request.get(`/api/v1/showtimes/${show!.maSuat}/seats`)
  const { seats } = await seatResponse.json() as SeatMap
  const seat = seats.find((item) => item.trangThai === 'TRONG' && item.loaiGhe === 'THUONG' && item.donGiaVe)
  expect(Boolean(seat)).toBe(true)
  await page.getByRole('button', { name: new RegExp(`^Ghế ${seat!.soGhe},`) }).click()
  await page.getByRole('button', { name: 'Thêm Bắp rang bơ nhỏ' }).click()
  await page.getByLabel('Email hoặc số điện thoại').fill('live-demo@example.invalid')
  await page.getByRole('button', { name: 'Tiếp tục', exact: true }).click()
  await expect(page).toHaveURL(/\/don-hang\/DH[0-9A-F]{16}$/)
  await page.getByLabel('Mã khuyến mãi').fill('WEBGIAM10')
  await page.getByRole('button', { name: 'Kiểm tra mã' }).click()
  await expect(page.getByText('Voucher giảm giá', { exact: true })).toBeVisible()
  await page.getByRole('button', { name: 'Thanh toán demo' }).click()
  await expect(page.getByRole('heading', { name: 'Thanh toán thành công' })).toBeVisible()
  await page.reload()
  await expect(page.locator('.ticket-qr svg')).toBeVisible()
  await expect(page.getByText(`Ghế ${seat!.soGhe}`, { exact: true }).first()).toBeVisible()
  await capture(page, 'p3_live_ve')
  expect(errors).toEqual([])
})
