import { afterEach, expect, it, vi } from 'vitest'
import { HttpCinemaClient } from '../../src/data/http-client'

afterEach(() => vi.unstubAllGlobals())

it('gửi tham số đã mã hóa cùng phiên và dùng cùng DTO', async () => {
  const data = { items: [], total: 0 }
  const fetch = vi.fn().mockResolvedValue(new Response(JSON.stringify(data), { status: 200 }))
  vi.stubGlobal('fetch', fetch)
  const client = new HttpCinemaClient('/api/v1/')
  await expect(client.getMovies({ search: 'a & b', date: '2026-11-09', branch: '' })).resolves.toEqual(data)
  expect(fetch).toHaveBeenCalledWith('/api/v1/movies?search=a+%26+b&date=2026-11-09', expect.objectContaining({ credentials: 'include' }))
})

it('giữ mã, thông báo và lỗi trường của backend', async () => {
  const error = { code: '23P01', message: 'Trùng lịch.', fields: { thoiDiemBatDau: 'Phòng đã có suất.' } }
  vi.stubGlobal('fetch', vi.fn().mockResolvedValue(new Response(JSON.stringify({ error }), { status: 409 })))
  await expect(new HttpCinemaClient('/api/v1').getAdminShowtimes()).rejects.toMatchObject(error)
})

it('báo lỗi khi bị mất API mà không trả dữ liệu mẫu', async () => {
  vi.stubGlobal('fetch', vi.fn().mockRejectedValue(new TypeError('offline')))
  await expect(new HttpCinemaClient('/api/v1').getMovies()).rejects.toMatchObject({ code: 'API_UNAVAILABLE' })
})
