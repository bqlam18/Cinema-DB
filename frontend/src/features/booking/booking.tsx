import { CalendarDays, Check, Clock3, CupSoda, Gift, Mail, MapPin, Minus, Package, Plus, Popcorn, RotateCcw, Ticket, X } from 'lucide-react'
import { useId, useState } from 'react'
import type { FormEvent, ReactNode } from 'react'
import { Link, useNavigate, useParams, useSearchParams } from 'react-router-dom'
import { asCinemaError, useCinema, useResource } from '../../app/cinema'
import { Empty, Field, Notice, Poster, ResourceView } from '../../components/ui'
import { ageLabel, cents, dateKey, decimal, formatDate, formatMoney, formatTime, seatLabels, seatTypeLabels } from '../../data/format'
import { CinemaError } from '../../data/types'
import type { Product, ProductSelection, Seat, Showtime } from '../../data/types'
import { schedulePath } from '../movies/movies'

export function BookingSteps({ current }: { current: 1 | 2 | 3 }) {
  return <ol className="booking-steps" aria-label="Tiến trình đặt vé">
    {['Chọn ghế', 'Thanh toán', 'Kết quả'].map((label, index) => <li key={label} aria-current={index + 1 === current ? 'step' : undefined}
      className={index + 1 === current ? 'step-active' : index + 1 < current ? 'step-done' : ''}>
      <span>{index + 1 < current ? <Check size={14} /> : index + 1}</span>{label}
    </li>)}
  </ol>
}

export function ShowtimeIdentity({ show }: { show: Showtime }) {
  return <div className="show-identity">
    <div className="summary-poster"><Poster src={show.posterUrl} alt={`Poster ${show.tenPhim}`} /></div>
    <div>
      <h3>{show.tenPhim}</h3>
      <p><CalendarDays size={15} /> {formatTime(show.thoiDiemBatDau)} · {formatDate(show.thoiDiemBatDau)}</p>
      <p><MapPin size={15} /> {show.tenChiNhanh} · {show.tenPhong}</p>
      <p><Ticket size={15} /> {show.dinhDang} · {ageLabel(show.tuoiToiThieu)}</p>
    </div>
  </div>
}

function SeatGrid({ seats, selected, onChange }: { seats: Seat[]; selected: string[]; onChange: (seat: string) => void }) {
  if (!seats.length) return <Empty title="Phòng chưa có sơ đồ ghế" />
  const rows = new Map<string, Seat[]>()
  for (const seat of seats) rows.set(seat.hangGhe, [...(rows.get(seat.hangGhe) ?? []), seat])
  const symbols: Record<Seat['trangThai'], ReactNode> = { TRONG: null, DANG_GIU: <Clock3 size={13} />, DA_BAN: <X size={14} />, BAO_TRI: '·' }

  return <div className="seat-map">
    <div className="cinema-screen"><span>Màn chiếu</span></div>
    <div className="seat-scroll" tabIndex={0} aria-label="Sơ đồ ghế theo hàng">
      <div className="seat-rows">
        {[...rows.entries()].sort(([a], [b]) => a.localeCompare(b)).map(([row, entries]) => <div className="seat-row" key={row}>
          <span className="row-label" aria-hidden="true">{row}</span>
          {entries.sort((a, b) => a.viTriTrongHang - b.viTriTrongHang).map((seat, index) => {
            const active = selected.includes(seat.soGhe)
            const price = seat.donGiaVe ? `, ${formatMoney(seat.donGiaVe)}` : ''
            const acrossAisle = entries.length >= 6 && index === Math.ceil(entries.length / 2)
            return <span className={`seat-slot${acrossAisle ? ' seat-slot--aisle' : ''}`} key={seat.soGhe}><button type="button"
              className={`seat seat--${active ? 'selected' : seat.trangThai.toLowerCase()} seat--${seat.loaiGhe.toLowerCase()}`}
              disabled={seat.trangThai !== 'TRONG' || seat.donGiaVe === null} aria-pressed={active}
              aria-label={`Ghế ${seat.soGhe}, ${seatTypeLabels[seat.loaiGhe]}, ${active ? 'Đang chọn' : seatLabels[seat.trangThai]}${price}`}
              title={`${seat.soGhe} · ${seatTypeLabels[seat.loaiGhe]}${price}`} onClick={() => onChange(seat.soGhe)}>
              {active ? <Check size={15} /> : symbols[seat.trangThai] ?? seat.viTriTrongHang}
            </button></span>
          })}
          <span className="row-label" aria-hidden="true">{row}</span>
        </div>)}
      </div>
    </div>
    <ul className="seat-legend" aria-label="Chú giải trạng thái ghế">
      <li><span className="seat seat--trong">1</span> Trống</li>
      <li><span className="seat seat--selected"><Check size={13} /></span> Đang chọn</li>
      <li><span className="seat seat--dang_giu"><Clock3 size={13} /></span> Đang giữ</li>
      <li><span className="seat seat--da_ban"><X size={13} /></span> Đã bán</li>
      <li><span className="seat seat--bao_tri">·</span> Bảo trì</li>
      {seats.some((seat) => seat.loaiGhe === 'VIP') && <li><span className="seat seat--trong seat--vip" /> VIP</li>}
      {seats.some((seat) => seat.loaiGhe === 'DOI') && <li><span className="seat seat--trong seat--doi" /> Ghế đôi</li>}
    </ul>
  </div>
}

function ShowtimeFacts({ show }: { show: Showtime }) {
  const [day, month, year] = formatDate(show.thoiDiemBatDau).split('/')
  return <aside className="showtime-facts" aria-label="Thông tin suất chiếu">
    <dl>
      <div className="showtime-facts-date"><dt>Ngày chiếu</dt><dd><time dateTime={`${year}-${month}-${day}`}>
        <strong>{day}</strong><span>Tháng {Number(month)}</span>
      </time></dd></div>
      <div><dt>Giờ chiếu</dt><dd>{formatTime(show.thoiDiemBatDau)}</dd></div>
      <div><dt>Định dạng</dt><dd>{show.dinhDang}</dd></div>
      <div><dt>Phòng</dt><dd>{show.tenPhong}</dd></div>
    </dl>
  </aside>
}

const productIcons = { BAP_RANG: Popcorn, NUOC_UONG: CupSoda, COMBO: Package, MERCHANDISE: Gift }

function ProductPicker({ products, selected, onChange }: {
  products: Product[]; selected: ProductSelection[]; onChange: (id: string, quantity: number) => void
}) {
  if (!products.length) return <Empty title="Chi nhánh chưa có sản phẩm" />
  return <div className="product-picker">
    {products.map((item) => {
      const current = selected.find((entry) => entry.maSanPham === item.maSanPham)?.soLuong ?? 0
      const Icon = productIcons[item.loaiSanPham]
      return <div className="product-row" key={item.maSanPham}>
        <span className="icon-square product-icon"><Icon size={23} /></span>
        <div className="product-name"><strong>{item.tenSanPham}</strong>{item.moTa && <small>{item.moTa}</small>}</div>
        <strong className="product-price">{formatMoney(item.giaBan)}</strong>
        <div className="quantity">
          <button type="button" className="icon-button" aria-label={`Bớt ${item.tenSanPham}`} disabled={!current}
            onClick={() => onChange(item.maSanPham, current - 1)}><Minus size={15} /></button>
          <output aria-label={`Số lượng ${item.tenSanPham}`}>{current}</output>
          <button type="button" className="icon-button" aria-label={`Thêm ${item.tenSanPham}`} disabled={current >= item.soLuongTon}
            onClick={() => onChange(item.maSanPham, current + 1)}><Plus size={15} /></button>
        </div>
      </div>
    })}
  </div>
}

function OrderBuilder({ branch, branchName, show }: { branch: string; branchName: string; show?: Showtime }) {
  const { client, mode } = useCinema()
  const navigate = useNavigate()
  const formId = useId()
  const seatMap = useResource(`seats:${show?.maSuat ?? ''}`, async () => show ? client.getSeats(show.maSuat) : null)
  const products = useResource(`products:${branch}`, () => client.getProducts(branch))
  const [selectedSeats, setSelectedSeats] = useState<string[]>([])
  const [selectedProducts, setSelectedProducts] = useState<ProductSelection[]>([])
  const [contact, setContact] = useState('')
  const [error, setError] = useState<CinemaError>()
  const [busy, setBusy] = useState(false)

  const currentSeats = seatMap.status === 'ready'
    ? seatMap.data?.seats.filter((seat) => selectedSeats.includes(seat.soGhe) && seat.trangThai === 'TRONG' && seat.donGiaVe) ?? [] : []
  const catalog = products.status === 'ready' ? products.data.items : []
  const currentProducts = selectedProducts.flatMap((entry) => {
    const product = catalog.find((item) => item.maSanPham === entry.maSanPham)
    return product && product.soLuongTon >= entry.soLuong ? [{ ...entry, product }] : []
  })
  const ticketTotal = currentSeats.reduce((sum, item) => sum + cents(item.donGiaVe ?? '0'), 0)
  const productsTotal = currentProducts.reduce((sum, item) => sum + cents(item.product.giaBan) * item.soLuong, 0)
  const total = decimal(ticketTotal + productsTotal)
  const canSubmit = !busy && (show ? show.dangBan && currentSeats.length > 0 : currentProducts.length > 0) &&
    currentProducts.length === selectedProducts.length

  function toggleSeat(id: string) {
    setError(undefined)
    const ids = currentSeats.map((seat) => seat.soGhe)
    setSelectedSeats(ids.includes(id) ? ids.filter((seat) => seat !== id) : [...ids, id])
  }

  function productQuantity(id: string, count: number) {
    setError(undefined)
    const next = selectedProducts.filter((item) => item.maSanPham !== id)
    setSelectedProducts(count ? [...next, { maSanPham: id, soLuong: count }] : next)
  }

  async function submit(event: FormEvent) {
    event.preventDefault()
    if (!canSubmit) return
    setError(undefined)
    setBusy(true)
    try {
      const line = contact.trim()
      const order = await client.createOrder({
        maSuat: show?.maSuat ?? null,
        maChiNhanh: show ? undefined : branch,
        ghe: currentSeats.map((seat) => seat.soGhe),
        sanPham: currentProducts.map(({ maSanPham, soLuong }) => ({ maSanPham, soLuong })),
        ...(line.includes('@') ? { email: line } : { sdt: line }),
      })
      navigate(`/don-hang/${encodeURIComponent(order.maDon)}`)
    } catch (error) {
      const issue = asCinemaError(error)
      setError(issue)
      if (show && issue.code === '23P01') seatMap.retry()
      if (issue.code === 'SAN_PHAM_KHONG_KHA_DUNG') {
        setSelectedProducts([])
        products.retry()
      }
    } finally {
      setBusy(false)
    }
  }

  const action = busy ? 'Đang tạo đơn…' : 'Tiếp tục'
  return <div className={`booking-layout${show ? ' booking-layout--theater' : ''}`}>
    <form className="booking-main" id={formId} onSubmit={submit}>
      {show && <section className="panel booking-panel theater-panel">
        <div className="panel-heading"><h2>Chọn ghế</h2>
          <button type="button" className="icon-button" title="Tải lại ghế" aria-label="Tải lại ghế" onClick={seatMap.retry}><RotateCcw size={18} /></button></div>
        <ResourceView resource={seatMap}>
          {(map) => map && <SeatGrid seats={map.seats} selected={currentSeats.map((seat) => seat.soGhe)} onChange={toggleSeat} />}
        </ResourceView>
      </section>}
      <section className="panel booking-panel">
        <div className="panel-heading"><div><h2>Bắp & nước</h2><p className="muted">{branchName}{show ? ' · Tùy chọn' : ''}</p></div><Popcorn size={22} className="accent" /></div>
        <ResourceView resource={products}>{({ items }) => <ProductPicker products={items} selected={selectedProducts} onChange={productQuantity} />}</ResourceView>
      </section>
      <section className="panel booking-panel">
        <div className="panel-heading"><h2>Thông tin nhận {show ? 'vé' : 'đơn'}</h2><Mail size={22} className="accent" /></div>
        <Field label="Email hoặc số điện thoại" error={error?.fields?.contact ?? error?.fields?.email ?? error?.fields?.sdt}
          hint={mode === 'mock' ? 'Có thể dùng email mẫu như demo@example.com.' : undefined}>
          <input type="text" value={contact} onChange={(event) => { setContact(event.target.value); setError(undefined) }}
            autoCapitalize="none" maxLength={254} required placeholder="email@example.com hoặc 0900000000" />
        </Field>
      </section>
      {error && <Notice error={error} />}
    </form>
    <aside className={show ? 'ticket-rail' : 'product-rail'}>
      {show && <div className="booking-poster"><Poster src={show.posterUrl} alt={`Poster ${show.tenPhim}`} priority /></div>}
      <div className="panel booking-summary">
        <h2>{show ? 'Ghế đã chọn' : 'Tóm tắt đơn'}</h2>
        {!show && <p className="muted"><MapPin size={16} /> {branchName}</p>}
        {show && currentSeats.length === 0 && <p className="muted">Chưa chọn ghế</p>}
        {currentSeats.length > 0 && <ul className="chosen-seats">
          {currentSeats.map((seat) => <li key={seat.soGhe}>
            <strong>{seat.soGhe}</strong><span>{formatMoney(seat.donGiaVe ?? '0')}</span>
            <button type="button" className="icon-button" aria-label={`Bỏ chọn ghế ${seat.soGhe}`} onClick={() => toggleSeat(seat.soGhe)}><X size={15} /></button>
          </li>)}
        </ul>}
        <dl className="price-list">
          {show && <div><dt>Vé phim ({currentSeats.length})</dt><dd>{formatMoney(decimal(ticketTotal))}</dd></div>}
          <div><dt>Sản phẩm</dt><dd>{formatMoney(decimal(productsTotal))}</dd></div>
        </dl>
        <div className="total-line"><span>Tạm tính</span><strong>{formatMoney(total)}</strong></div>
        <button type="submit" form={formId} className="button button--primary button--wide" disabled={!canSubmit}>{action}</button>
      </div>
    </aside>
    {show && <ShowtimeFacts show={show} />}
    <div className="booking-dock">
      <div><small>Tạm tính</small><strong>{formatMoney(total)}</strong></div>
      <button form={formId} type="submit" className="button button--primary" disabled={!canSubmit}>{action}</button>
    </div>
  </div>
}

function ShowtimeBooking({ show }: { show: Showtime }) {
  const { client } = useCinema()
  const movie = useResource(`booking-movie:${show.maPhim}`, () => client.getMovie(show.maPhim))
  const backdrop = movie.status === 'ready' ? movie.data.backdropUrl : undefined
  const cover = backdrop ?? show.posterUrl

  return <div className="booking-page seat-booking-page">
    <header className="booking-hero">
      {cover && <img className={`booking-backdrop${backdrop ? '' : ' booking-backdrop--poster'}`} src={cover} alt="" />}
      <div className="container booking-hero-copy">
        <Link className="back-link" to={schedulePath(show.maPhim, dateKey(show.thoiDiemBatDau), show.maChiNhanh)}>Đổi suất chiếu</Link>
        <h1>{show.tenPhim}</h1>
        <div className="movie-meta"><span className="age-tag">{ageLabel(show.tuoiToiThieu)}</span>
          <span><MapPin size={16} /> {show.tenChiNhanh}</span>
          <span><Clock3 size={16} /> {formatTime(show.thoiDiemBatDau)} · {formatDate(show.thoiDiemBatDau)}</span>
        </div>
      </div>
    </header>
    <div className="container seat-booking-content">
      <BookingSteps current={1} />
      {show.dangBan ? <OrderBuilder key={show.maSuat} show={show} branch={show.maChiNhanh} branchName={show.tenChiNhanh} />
        : <Empty title="Suất này đã ngừng bán"><Link className="text-link" to={schedulePath(show.maPhim)}>Chọn suất khác</Link></Empty>}
    </div>
  </div>
}

export function SeatBookingPage() {
  const { maSuat = '' } = useParams()
  const { client } = useCinema()
  const resource = useResource(`show:${maSuat}`, () => client.getShowtimes({ maSuat }))

  return <ResourceView resource={resource} kind="hero">{({ items }) => (
    items[0] ? <ShowtimeBooking show={items[0]} /> : <div className="container page-space">
      <Empty title="Không tìm thấy suất chiếu"><Link className="text-link" to="/lich-chieu">Xem lịch chiếu</Link></Empty>
    </div>
  )}</ResourceView>
}

export function ProductsPage() {
  const { client } = useCinema()
  const [params, setParams] = useSearchParams()
  const branches = useResource('product-branches', () => client.getBranches())
  const selected = params.get('branch') ?? ''
  return <div className="container page-space booking-page">
    <header className="page-heading"><span className="heading-icon"><Popcorn size={25} /></span><h1>Bắp & nước</h1></header>
    <ResourceView resource={branches}>{({ items }) => {
      const active = items.filter((item) => item.trangThai === 'HOAT_DONG')
      const branch = active.find((item) => item.maChiNhanh === selected) ?? active[0]
      if (!branch) return <Empty title="Chưa có chi nhánh hoạt động" />
      return <>
        <div className="product-branch">
          <Field label="Chi nhánh nhận sản phẩm"><select value={branch.maChiNhanh} onChange={(event) => setParams({ branch: event.target.value })}>
            {active.map((item) => <option key={item.maChiNhanh} value={item.maChiNhanh}>{item.tenChiNhanh}</option>)}
          </select></Field>
        </div>
        <OrderBuilder key={branch.maChiNhanh} branch={branch.maChiNhanh} branchName={branch.tenChiNhanh} />
      </>
    }}</ResourceView>
  </div>
}
