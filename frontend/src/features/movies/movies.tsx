import { ArrowLeft, CalendarDays, Clock3, Film, MapPin, Play, Search, Ticket } from 'lucide-react'
import { useEffect, useState } from 'react'
import type { FormEvent } from 'react'
import { Link, useLocation, useNavigate, useParams, useSearchParams } from 'react-router-dom'
import { useCinema, useResource } from '../../app/cinema'
import { Badge, DateInput, Empty, Field, Poster, ResourceView } from '../../components/ui'
import { addDays, ageLabel, dayLabel, formatDate, formatTime, isDate, movieLabels } from '../../data/format'
import type { Branch, Movie, MovieStatus, Showtime } from '../../data/types'

export function moviePath(id: string) { return `/phim/${encodeURIComponent(id)}` }

export function schedulePath(id: string, date?: string, branch?: string) {
  const filters = new URLSearchParams()
  if (date) filters.set('date', date)
  if (branch) filters.set('branch', branch)
  const query = filters.toString() ? `?${filters}` : ''
  return `${id ? moviePath(id) : '/lich-chieu'}${query}${id ? '#lich-chieu' : ''}`
}

function MovieMeta({ movie }: { movie: Movie }) {
  return <div className="movie-meta">
    <span className="age-tag">{ageLabel(movie.tuoiToiThieu)}</span>
    <span><Clock3 size={16} /> {movie.thoiLuongPhut} phút</span>
    {!!movie.theLoai.length && <span><Film size={16} /> {movie.theLoai.join(' · ')}</span>}
  </div>
}

function MovieCards({ movies, date, branch }: { movies: Movie[]; date?: string; branch?: string }) {
  if (!movies.length) return <Empty title="Không tìm thấy phim">Vui lòng chọn bộ lọc khác hoặc xem lại lịch chiếu.</Empty>
  return <div className="movie-grid">
    {movies.map((movie) => <article className="movie-card" key={movie.maPhim}>
      <Link className="movie-card-image" to={moviePath(movie.maPhim)} aria-label={`Chi tiết ${movie.tenPhim}`}>
        <Poster src={movie.posterUrl} alt={`Poster ${movie.tenPhim}`} />
        <span className="movie-card-age">{movie.tuoiToiThieu === 0 ? 'P' : ageLabel(movie.tuoiToiThieu)}</span>
      </Link>
      <div className="movie-card-body">
        <h3><Link to={moviePath(movie.maPhim)}>{movie.tenPhim}</Link></h3>
        <p className="muted">{[movie.theLoai[0], `${movie.thoiLuongPhut} phút`].filter(Boolean).join(' · ')}</p>
        <Link className="button button--secondary card-action" to={movie.trangThai === 'DANG_CHIEU'
          ? schedulePath(movie.maPhim, date, branch) : moviePath(movie.maPhim)}>
          <Ticket size={17} /> {movie.trangThai === 'DANG_CHIEU' ? 'Chọn suất' : 'Chi tiết phim'}
        </Link>
      </div>
    </article>)}
  </div>
}

function BranchOptions({ branches }: { branches: Branch[] }) {
  return <>
    <option value="">Tất cả chi nhánh</option>
    {branches.filter((item) => item.trangThai === 'HOAT_DONG').map((branch) => (
      <option key={branch.maChiNhanh} value={branch.maChiNhanh}>{branch.tenChiNhanh}</option>
    ))}
  </>
}

function QuickBooking({ movies, featuredId }: { movies: Movie[]; featuredId?: string }) {
  const { client, today } = useCinema()
  const branches = useResource('quick-branches', () => client.getBranches())
  const [branch, setBranch] = useState('')
  const [date, setDate] = useState(today)
  const [movie, setMovie] = useState<string>()
  const [showId, setShowId] = useState('')
  const navigate = useNavigate()
  const filmId = movie ?? featuredId ?? ''
  const shows = useResource(`quick-shows:${filmId}:${branch}:${date}`, () =>
    client.getShowtimes({ maPhim: filmId, maChiNhanh: branch, date: isDate(date) ? date : today }))
  const available = shows.status === 'ready' ? shows.data.items.filter((item) => item.dangBan) : []
  const choice = available.find((item) => item.maSuat === showId) ?? available[0]

  function submit(event: FormEvent) {
    event.preventDefault()
    navigate(choice ? `/dat-ve/${encodeURIComponent(choice.maSuat)}` : schedulePath(filmId, date, branch))
  }

  return <div className="container quick-wrap">
    <form className="quick-booking" onSubmit={submit} aria-labelledby="quick-booking-title">
      <h2 id="quick-booking-title"><Ticket size={20} aria-hidden="true" /> Đặt vé nhanh</h2>
      <div className="quick-controls">
        <Field label="Phim"><select value={filmId} onChange={(event) => { setMovie(event.target.value); setShowId('') }}>
          <option value="">Tất cả phim</option>
          {movies.map((item) => <option key={item.maPhim} value={item.maPhim}>{item.tenPhim}</option>)}
        </select></Field>
        <Field label="Chi nhánh">
          <select value={branch} onChange={(event) => { setBranch(event.target.value); setShowId('') }} aria-busy={branches.status === 'loading'}>
            <BranchOptions branches={branches.status === 'ready' ? branches.data.items : []} />
          </select>
        </Field>
        <Field label="Ngày chiếu"><DateInput required value={date} onChange={(event) => { setDate(event.target.value); setShowId('') }} /></Field>
        <fieldset className="quick-times">
          <legend>Suất chiếu</legend>
          {available.length > 0 ? <div className="quick-time-options">{available.map((show) => (
            <button type="button" key={show.maSuat} className="quick-time" aria-pressed={choice?.maSuat === show.maSuat}
              aria-label={`${formatTime(show.thoiDiemBatDau)}, ${show.tenPhim}, ${show.tenChiNhanh}, ${show.tenPhong}, ${show.dinhDang}`}
              title={`${show.tenPhim} · ${show.tenChiNhanh} · ${show.tenPhong} · ${show.dinhDang}`}
              onClick={() => setShowId(show.maSuat)}>
              <strong>{formatTime(show.thoiDiemBatDau)}</strong>
              {!filmId && <span>{show.tenPhim}</span>}
              <span>{branch ? show.tenPhong : show.tenChiNhanh}</span>
            </button>
          ))}</div> : <div className="quick-time-state" role="status">
            {shows.status === 'error' ? <button className="text-button" type="button" onClick={shows.retry}>Tải lại suất chiếu</button>
              : shows.status === 'loading' ? 'Đang tải suất chiếu…' : 'Không có suất đang bán'}
          </div>}
        </fieldset>
        <button className="button button--primary quick-submit" type="submit">
          {choice ? 'Chọn ghế' : 'Xem lịch chiếu'}
        </button>
      </div>
      {branches.status === 'error' && <div className="quick-error muted" role="status">
        {branches.error.message} <button className="text-button" type="button" onClick={branches.retry}>Thử lại</button>
      </div>}
    </form>
  </div>
}

export function HomePage() {
  const { client } = useCinema()
  const movies = useResource('home-now', () => client.getMovies({ status: 'DANG_CHIEU' }))
  const upcoming = useResource('home-next', () => client.getMovies({ status: 'SAP_CHIEU' }))
  const [tab, setTab] = useState<'now' | 'next'>('now')
  const navigate = useNavigate()
  const nowShowing = movies.status === 'ready' ? movies.data.items : []
  const featured = nowShowing.find((item) => item.backdropUrl) ?? nowShowing[0]

  function searchMovies(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const query = String(new FormData(event.currentTarget).get('search') ?? '').trim()
    navigate(query ? `/phim?${new URLSearchParams({ search: query })}` : '/phim')
  }

  return <>
    <ResourceView resource={movies} kind="hero">{() => {
      if (!featured) return <section className="container section-space"><Empty title="Chưa có phim nổi bật" /></section>
      return <section className="home-hero">
        {(featured.backdropUrl || featured.posterUrl) && <img className="hero-image"
          src={featured.backdropUrl ?? featured.posterUrl ?? undefined} alt="" fetchPriority="high" />}
        <div className="hero-shade" />
        <div className="container hero-inner">
          <div className="hero-copy">
            <div className="featured-label">Phim nổi bật</div>
            <h1>{featured.tenPhim}</h1>
            <MovieMeta movie={featured} />
            {featured.tomTat && <p>{featured.tomTat}</p>}
            <div className="hero-actions">
              <Link className="button button--primary" to={schedulePath(featured.maPhim)}><Ticket size={19} /> Xem suất chiếu</Link>
              <Link className="button button--secondary" to={moviePath(featured.maPhim)}>Chi tiết phim</Link>
            </div>
          </div>
          <div className="hero-poster"><Poster src={featured.posterUrl} alt="" priority /></div>
        </div>
      </section>
    }}</ResourceView>
    <QuickBooking movies={nowShowing} featuredId={featured?.maPhim} />
    <section className="container section-space home-movies" aria-labelledby="phim-tai-rap">
      <div className="section-heading">
        <h2 id="phim-tai-rap">Phim tại rạp</h2>
        <Link className="text-link" to="/phim">Tất cả phim</Link>
      </div>
      <div className="movie-toolbar">
          <div className="segmented" role="group" aria-label="Trạng thái phim">
            <button type="button" aria-pressed={tab === 'now'} onClick={() => setTab('now')}>Đang chiếu</button>
            <button type="button" aria-pressed={tab === 'next'} onClick={() => setTab('next')}>Sắp chiếu</button>
          </div>
        <form className="movie-search" role="search" onSubmit={searchMovies}>
          <input type="search" name="search" placeholder="Tìm tên phim" aria-label="Tìm tên phim" />
          <button type="submit" aria-label="Tìm phim"><Search size={18} /></button>
        </form>
      </div>
      <ResourceView resource={tab === 'now' ? movies : upcoming} kind="cards">{({ items }) => <MovieCards movies={items} />}</ResourceView>
    </section>
  </>
}

export function CatalogPage() {
  const { client } = useCinema()
  const [params, setParams] = useSearchParams()
  const search = params.get('search') ?? ''
  const genre = params.get('genre') ?? ''
  const status = (params.get('status') ?? '') as MovieStatus | ''
  const branch = params.get('branch') ?? ''
  const date = params.get('date') ?? ''
  const metadata = useResource('catalog-options', async () => {
    const [movies, branches] = await Promise.all([client.getMovies(), client.getBranches()])
    return { genres: [...new Set(movies.items.flatMap((item) => item.theLoai))].sort((a, b) => a.localeCompare(b, 'vi')), branches: branches.items }
  })
  const result = useResource(`catalog:${params}`, () => client.getMovies({ search, genre, status: status || undefined, branch, date }))

  function setFilter(field: string, value: string) {
    const next = new URLSearchParams(params)
    if (value) next.set(field, value)
    else next.delete(field)
    setParams(next, { replace: true })
  }

  return <div className="container page-space">
    <header className="page-heading"><h1>Danh sách phim</h1></header>
    <ResourceView resource={metadata}>{({ genres, branches }) => <div className="panel filter-grid filter-grid--catalog">
      <Field label="Tìm theo tên phim"><input placeholder="Nhập tên phim" type="search" value={search}
        onChange={(event) => setFilter('search', event.target.value)} /></Field>
      <Field label="Thể loại"><select value={genre} onChange={(event) => setFilter('genre', event.target.value)}>
        <option value="">Tất cả thể loại</option>
        {genres.map((value) => <option key={value}>{value}</option>)}
      </select></Field>
      <Field label="Trạng thái"><select value={status} onChange={(event) => setFilter('status', event.target.value)}>
        <option value="">Tất cả trạng thái</option>
        <option value="DANG_CHIEU">Đang chiếu</option><option value="SAP_CHIEU">Sắp chiếu</option>
      </select></Field>
      <Field label="Chi nhánh"><select value={branch} onChange={(event) => setFilter('branch', event.target.value)}>
        <BranchOptions branches={branches} />
      </select></Field>
      <Field label="Ngày chiếu"><DateInput value={date} onChange={(event) => setFilter('date', event.target.value)} /></Field>
      {params.size > 0 && <button type="button" className="text-button clear-filters" onClick={() => setParams({}, { replace: true })}>Xóa bộ lọc</button>}
    </div>}</ResourceView>
    <ResourceView resource={result} kind="cards">{({ items, total }) => <>
      <p className="result-count" aria-live="polite">{total} phim</p>
      <MovieCards movies={items} date={date} branch={branch} />
    </>}</ResourceView>
  </div>
}

function ShowtimeList({ items, branches, showMovie }: { items: Showtime[]; branches: Branch[]; showMovie: boolean }) {
  if (!items.length) return <Empty title="Không có suất chiếu phù hợp">Thử đổi ngày hoặc chọn chi nhánh khác.</Empty>

  const groups = new Map<string, Showtime[]>()
  for (const item of items) groups.set(item.maChiNhanh, [...(groups.get(item.maChiNhanh) ?? []), item])
  return <div className="schedule-boards">
    {[...groups.entries()].map(([id, shows]) => {
      const branch = branches.find((item) => item.maChiNhanh === id)
      return <article className="panel schedule-board" key={id}>
        <header><span className="icon-square"><MapPin size={20} /></span><div>
          <h3>{shows[0].tenChiNhanh}</h3>
          {branch?.diaChi && <p className="muted">{branch.diaChi}</p>}
        </div></header>
        {shows.map((show) => <div className="show-row" key={show.maSuat}>
          <div className="show-row-info">
            <strong>{showMovie ? show.tenPhim : show.tenPhong}</strong>
            <div className="show-tags">
              {showMovie && <span>{show.tenPhong}</span>}
              <Badge>{show.dinhDang}</Badge>
              <span>{show.longTieng ? `Lồng tiếng ${show.longTieng}` : `Bản gốc${show.ngonNguGoc ? ` · ${show.ngonNguGoc}` : ''}`}</span>
              {!!show.phuDe.length && <span>Phụ đề {show.phuDe.join(', ')}</span>}
            </div>
          </div>
          {show.dangBan
            ? <Link className="show-time" to={`/dat-ve/${encodeURIComponent(show.maSuat)}`}
              aria-label={`Chọn suất ${formatTime(show.thoiDiemBatDau)} ${show.tenPhim} tại ${show.tenChiNhanh}`}>
              {formatTime(show.thoiDiemBatDau)}
            </Link>
            : <span className="show-closed">{formatTime(show.thoiDiemBatDau)} · Ngừng bán</span>}
        </div>)}
      </article>
    })}
  </div>
}

function Schedule({ maPhim, heading }: { maPhim?: string; heading: boolean }) {
  const { today, client } = useCinema()
  const [params] = useSearchParams()
  const { pathname, hash } = useLocation()
  const navigate = useNavigate()
  const rawDate = params.get('date') ?? ''
  const date = isDate(rawDate) ? rawDate : today
  const branch = params.get('branch') ?? ''
  const shows = useResource(`shows:${maPhim ?? ''}:${date}:${branch}`, () => client.getShowtimes({ maPhim, maChiNhanh: branch, date }))
  const branches = useResource('schedule-branches', () => client.getBranches())
  const setFilter = (key: 'branch' | 'date', value: string) => {
    const next = new URLSearchParams(params)
    if (value) next.set(key, value)
    else next.delete(key)
    navigate({ pathname, search: next.toString(), hash }, { replace: true, preventScrollReset: true })
  }
  const dates = Array.from({ length: 5 }, (_, index) => addDays(today, index))

  return <section id="lich-chieu" className="schedule">
    {heading && <h2>Lịch chiếu</h2>}
    <div className="schedule-controls">
      <div className="date-options" role="group" aria-label="Ngày chiếu gần nhất">
        {dates.map((value) => <button type="button" key={value} className="date-option" aria-pressed={date === value} onClick={() => setFilter('date', value)}>
          <span>{dayLabel(value)}</span><strong>{formatDate(value).slice(0, 5)}</strong>
        </button>)}
      </div>
      <div className="schedule-filters">
        <Field label="Ngày chiếu"><DateInput value={date} onChange={(event) => setFilter('date', event.target.value)} /></Field>
        <ResourceView resource={branches}>{({ items }) => <Field label="Chi nhánh">
          <select value={branch} onChange={(event) => setFilter('branch', event.target.value)}><BranchOptions branches={items} /></select>
        </Field>}</ResourceView>
      </div>
    </div>
    <ResourceView resource={shows}>{({ items }) => <ShowtimeList showMovie={!maPhim} items={items}
      branches={branches.status === 'ready' ? branches.data.items : []} />}</ResourceView>
  </section>
}

export function SchedulePage() {
  return <div className="container page-space"><header className="page-heading"><h1>Lịch chiếu</h1></header><Schedule heading={false} /></div>
}

export function MovieDetailPage() {
  const { maPhim = '' } = useParams()
  const { client } = useCinema()
  const { hash } = useLocation()
  const movie = useResource(`movie:${maPhim}`, () => client.getMovie(maPhim))

  useEffect(() => {
    if (movie.status === 'ready' && hash === '#lich-chieu') document.getElementById('lich-chieu')?.scrollIntoView()
  }, [movie.status, hash])

  return <ResourceView resource={movie} kind="hero">{(data) => <>
    <section className="movie-detail-hero">
      {(data.backdropUrl ?? data.posterUrl) && <img className="detail-background" src={data.backdropUrl ?? data.posterUrl ?? undefined} alt="" />}
      <div className="container detail-inner">
        <Link className="back-link" to="/phim"><ArrowLeft size={16} /> Danh sách phim</Link>
        <div className="detail-body">
          <div className="detail-poster"><Poster src={data.posterUrl} alt={`Poster ${data.tenPhim}`} priority /></div>
          <div className="detail-info">
            <Badge tone={data.trangThai === 'DANG_CHIEU' ? 'good' : 'accent'}>{movieLabels[data.trangThai]}</Badge>
            <h1>{data.tenPhim}</h1>
            <MovieMeta movie={data} />
            {data.tomTat && <p>{data.tomTat}</p>}
            {data.ngayKhoiChieu && <p className="detail-release"><CalendarDays size={16} /> Khởi chiếu {formatDate(data.ngayKhoiChieu)}</p>}
            {data.trailerUrl && /^https?:\/\//i.test(data.trailerUrl) && <a className="button button--secondary" href={data.trailerUrl}
              target="_blank" rel="noreferrer"><Play size={17} /> Xem trailer</a>}
          </div>
        </div>
      </div>
    </section>
    <div className="container section-space"><Schedule maPhim={maPhim} heading /></div>
  </>}</ResourceView>
}

export function NotFoundPage() {
  return <div className="container page-space"><Empty title="Không tìm thấy trang">
    <Link className="text-link" to="/"><ArrowLeft size={17} /> Về trang chủ</Link>
  </Empty></div>
}
