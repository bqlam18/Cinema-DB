import { CinemaError } from './types'
import type {
  Branch, CinemaClient, ConfirmOrderInput, CreateOrderInput, Movie, MovieFilters, MovieInput,
  Order, Page, Product, Promotion, PromotionResult, Revenue, RevenueFilters, Room, SeatMap,
  Showtime, ShowtimeFilters, ShowtimeInput,
} from './types'

const part = encodeURIComponent

export class HttpCinemaClient implements CinemaClient {
  constructor(private readonly baseUrl: string) {}

  private async request<T>(
    path: string,
    { method = 'GET', body, query }: { method?: string; body?: unknown; query?: object } = {},
  ): Promise<T> {
    const params = new URLSearchParams()
    for (const [key, value] of Object.entries(query ?? {})) {
      if (value !== '' && value !== undefined && value !== null) params.set(key, String(value))
    }

    let response: Response
    try {
      response = await fetch(`${this.baseUrl.replace(/\/+$/, '')}${path}${params.size ? `?${params}` : ''}`, {
        method,
        credentials: 'include',
        headers: body === undefined ? { Accept: 'application/json' } : {
          Accept: 'application/json', 'Content-Type': 'application/json',
        },
        body: body === undefined ? undefined : JSON.stringify(body),
      })
    } catch {
      throw new CinemaError('API_UNAVAILABLE', 'Không kết nối được API CineL09. Vui lòng thử lại.')
    }

    if (response.status === 204) return undefined as T
    const data = await response.json().catch(() => null)
    if (response.ok && data !== null) return data as T

    const error = data?.error
    if (typeof error?.code === 'string' && typeof error?.message === 'string') {
      throw new CinemaError(error.code, error.message, error.fields)
    }
    const messages: Record<number, string> = {
      401: 'Bạn cần đăng nhập để tiếp tục.',
      403: 'Bạn không có quyền thực hiện thao tác này.',
      404: 'Không tìm thấy dữ liệu yêu cầu từ API.',
    }
    throw new CinemaError(`HTTP_${response.status}`, messages[response.status] ?? 'API trả phản hồi không hợp lệ. Vui lòng thử lại.')
  }

  getMovies = (query?: MovieFilters) => this.request<Page<Movie>>('/movies', { query })
  getMovie = (id: string) => this.request<Movie>(`/movies/${part(id)}`)
  getBranches = () => this.request<Page<Branch>>('/branches')
  getRooms = (id: string) => this.request<Page<Room>>(`/branches/${part(id)}/rooms`)
  getShowtimes = (query?: ShowtimeFilters) => this.request<Page<Showtime>>('/showtimes', { query })
  getSeats = (id: string) => this.request<SeatMap>(`/showtimes/${part(id)}/seats`)
  getProducts = (id: string) => this.request<Page<Product>>(`/branches/${part(id)}/products`)
  createOrder = (body: CreateOrderInput) => this.request<Order>('/orders', { method: 'POST', body })
  getOrder = (id: string) => this.request<Order>(`/orders/${part(id)}`)
  checkPromotion = (id: string, maNhap: string) => this.request<PromotionResult>(
    `/orders/${part(id)}/promotion/check`, { method: 'POST', body: { maNhap } },
  )
  confirmOrder = (id: string, body: ConfirmOrderInput) => this.request<Order>(
    `/orders/${part(id)}/confirm`, { method: 'POST', body },
  )
  getAdminMovies = (query?: MovieFilters) => this.request<Page<Movie>>('/admin/movies', { query })
  createMovie = (body: MovieInput) => this.request<Movie>('/admin/movies', { method: 'POST', body })
  updateMovie = (id: string, body: Omit<MovieInput, 'maPhim'>) => this.request<Movie>(
    `/admin/movies/${part(id)}`, { method: 'PATCH', body },
  )
  deleteMovie = (id: string) => this.request<void>(`/admin/movies/${part(id)}`, { method: 'DELETE' })
  getAdminShowtimes = (query?: ShowtimeFilters) => this.request<Page<Showtime>>('/admin/showtimes', { query })
  createShowtime = (body: ShowtimeInput) => this.request<Showtime>('/admin/showtimes', { method: 'POST', body })
  updateShowtime = (id: string, body: ShowtimeInput) => this.request<Showtime>(
    `/admin/showtimes/${part(id)}`, { method: 'PATCH', body },
  )
  deleteShowtime = (id: string) => this.request<void>(`/admin/showtimes/${part(id)}`, { method: 'DELETE' })
  getRevenue = (query: RevenueFilters) => this.request<Revenue>('/admin/reports/revenue', { query })
  getPromotions = () => this.request<Page<Promotion>>('/admin/promotions')
  getAdminSession = () => this.request<{ authenticated: boolean }>('/auth/admin/session')
  loginAdmin = (password: string) => this.request<{ authenticated: boolean }>(
    '/auth/admin/login', { method: 'POST', body: { password } },
  )
  logoutAdmin = () => this.request<void>('/auth/admin/logout', { method: 'POST' })
}
