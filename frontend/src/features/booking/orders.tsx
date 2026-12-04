import { ArrowLeft, ArrowRight, CheckCircle2, Clock3, CreditCard, Gift, MapPin, Tag, Ticket } from 'lucide-react'
import { QRCodeSVG } from 'qrcode.react'
import { useEffect, useRef, useState } from 'react'
import type { FormEvent } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { asCinemaError, useCinema, useResource } from '../../app/cinema'
import { Badge, Empty, Field, Notice, ResourceView } from '../../components/ui'
import { ageLabel, cents, decimal, formatDate, formatMoney, formatTime, orderLabels } from '../../data/format'
import type { CinemaError, Order, PromotionResult } from '../../data/types'
import { BookingSteps, ShowtimeIdentity } from './booking'

function retryPath(order: Order) {
  return order.suat ? `/dat-ve/${encodeURIComponent(order.suat.maSuat)}` : `/san-pham?branch=${encodeURIComponent(order.maChiNhanh)}`
}

function OrderDetails({ order, preview }: { order: Order; preview?: PromotionResult }) {
  const discount = preview?.hopLe ? preview.tienGiamDeXuat ?? '0.00' : order.tienGiam
  const total = preview?.hopLe ? decimal(cents(order.tamTinh) - cents(discount)) : order.tongTien
  const gift = order.quaTang ? `${order.quaTang.soLuong} × ${order.quaTang.tenSanPham}`
    : preview?.hopLe && preview.maQuaTang ? `${preview.soLuongQuaTang} × ${preview.tenQuaTang ?? preview.maQuaTang}` : null
  return <aside className="panel checkout-summary">
    <h2>Chi tiết đơn</h2>
    {order.suat ? <ShowtimeIdentity show={order.suat} /> : <p className="location-line"><MapPin size={17} /> {order.tenChiNhanh}</p>}
    <dl className="price-list">
      {order.ghe.map((seat) => <div key={seat.soDong}><dt>Ghế {seat.soGhe}</dt><dd>{formatMoney(seat.donGiaVe)}</dd></div>)}
      {order.sanPham.map((item) => <div key={item.maSanPham}><dt>{item.soLuong} × {item.tenSanPham}</dt>
        <dd>{formatMoney(decimal(cents(item.donGiaTaiDat) * item.soLuong))}</dd></div>)}
    </dl>
    <dl className="price-list price-list--subtotal">
      <div><dt>Tạm tính</dt><dd>{formatMoney(order.tamTinh)}</dd></div>
      {cents(discount) > 0 && <div className="discount-line"><dt>Giảm giá voucher</dt><dd>−{formatMoney(discount)}</dd></div>}
      {gift && <div className="discount-line"><dt><Gift size={16} /> Quà coupon</dt><dd>{gift}</dd></div>}
    </dl>
    <div className="total-line"><span>Tổng cộng</span><strong>{formatMoney(total)}</strong></div>
  </aside>
}

function Countdown({ order, onExpire }: { order: Order; onExpire: () => void }) {
  const [deadline] = useState(() => Date.now() + Date.parse(order.hanThanhToan) - Date.parse(order.serverNow))
  const [remaining, setRemaining] = useState(() => Math.max(0, Math.ceil((deadline - Date.now()) / 1000)))
  const onExpireRef = useRef(onExpire)
  useEffect(() => { onExpireRef.current = onExpire }, [onExpire])

  useEffect(() => {
    const interval = window.setInterval(() => {
      const seconds = Math.max(0, Math.ceil((deadline - Date.now()) / 1000))
      setRemaining(seconds)
      if (!seconds) {
        window.clearInterval(interval)
        onExpireRef.current()
      }
    }, 250)
    return () => window.clearInterval(interval)
  }, [deadline])

  return <strong className="countdown" aria-label="Thời gian giữ chỗ còn lại">
    {String(Math.floor(remaining / 60)).padStart(2, '0')}:{String(remaining % 60).padStart(2, '0')}
  </strong>
}

function PendingOrder({ order }: { order: Order }) {
  const { client, mode } = useCinema()
  const navigate = useNavigate()
  const [code, setCode] = useState('')
  const [preview, setPreview] = useState<PromotionResult>()
  const [promotionError, setPromotionError] = useState<CinemaError>()
  const [orderError, setOrderError] = useState<CinemaError>()
  const [busy, setBusy] = useState<'check' | 'pay'>()
  const [expired, setExpired] = useState(false)
  const [paymentKey] = useState(() => crypto.randomUUID())
  const codeValue = code.trim()
  const paymentDisabled = Boolean(busy) || expired || Boolean(codeValue && !preview?.hopLe)
  const paymentAction = <>{busy === 'pay' ? 'Đang thanh toán…' : 'Thanh toán demo'} <ArrowRight size={18} /></>
  const shownTotal = !expired && preview?.hopLe
    ? decimal(cents(order.tamTinh) - cents(preview.tienGiamDeXuat ?? '0')) : order.tongTien

  function editCode(value: string) {
    setCode(value)
    setPreview(undefined)
    setPromotionError(undefined)
  }

  async function check(event: FormEvent) {
    event.preventDefault()
    if (!codeValue || busy || expired) return
    setBusy('check')
    setPreview(undefined)
    setPromotionError(undefined)
    try {
      const result = await client.checkPromotion(order.maDon, codeValue)
      setPreview(result)
      if (result.maLyDo === 'NGOAI_HAN_DON') setExpired(true)
    } catch (error) {
      setPromotionError(asCinemaError(error))
    } finally { setBusy(undefined) }
  }

  async function confirm() {
    if (busy || expired || (codeValue && !preview?.hopLe)) return
    setBusy('pay')
    setOrderError(undefined)
    try {
      const confirmed = await client.confirmOrder(order.maDon, { maNhap: preview?.hopLe ? codeValue : undefined, phuongThuc: 'DEMO', idempotencyKey: paymentKey })
      navigate(`/don-hang/${encodeURIComponent(confirmed.maDon)}/ket-qua`)
    } catch (error) {
      const issue = asCinemaError(error)
      if (issue.fields?.maNhap) {
        setPromotionError(issue)
        setPreview(undefined)
      } else setOrderError(issue)
      if (issue.code === 'NGOAI_HAN_DON' || issue.code === 'ORDER_EXPIRED') setExpired(true)
    } finally { setBusy(undefined) }
  }

  return <>
    {order.suat && <BookingSteps current={2} />}
    <header className="page-heading"><span className="heading-icon"><CreditCard size={25} /></span><div>
      <h1>Thanh toán</h1><p className="muted">Đơn {order.maDon}</p>
    </div></header>
    <div className="booking-layout checkout-layout">
      <div className="booking-main">
        <div className={`hold-bar ${expired ? 'hold-bar--expired' : ''}`}>
          <Clock3 size={22} aria-hidden="true" />
          <div><strong>{expired ? 'Đã hết hạn giữ chỗ' : 'Đơn đang được giữ chỗ'}</strong>
            <small>{expired ? 'Tạo đơn mới để tiếp tục.' : `Hạn thanh toán ${formatTime(order.hanThanhToan)} · ${formatDate(order.hanThanhToan)}`}</small></div>
          {expired ? <Link to={retryPath(order)} className="text-link">Đặt lại <ArrowRight size={16} /></Link>
            : <Countdown order={order} onExpire={() => setExpired(true)} />}
        </div>
        <section className="panel booking-panel">
          <div className="panel-heading"><h2>Khuyến mãi</h2><Tag size={22} className="accent" /></div>
          <form onSubmit={check} className="promotion-form">
            <Field label="Mã khuyến mãi" error={promotionError?.message}>
              <input value={code} onChange={(event) => editCode(event.target.value)} type="text" placeholder="Nhập mã" maxLength={64}
                autoCapitalize="characters" spellCheck={false} disabled={Boolean(busy) || expired} />
            </Field>
            <button className="button button--secondary" type="submit" disabled={Boolean(busy) || !codeValue || expired}>
              {busy === 'check' ? 'Đang kiểm tra…' : 'Kiểm tra mã'}
            </button>
          </form>
          {!preview && !promotionError && <p className="field-help">Mã demo <code>{mode === 'mock' ? 'GIAM10' : 'WEBGIAM10'}</code>
            {' hoặc '}<code>{mode === 'mock' ? 'TANGNUOC' : 'WEBTANGNUOC'}</code>.</p>}
          {preview && <div className={`promotion-result ${preview.hopLe ? 'promotion-result--good' : 'promotion-result--bad'}`} role="status">
            <strong>{preview.hopLe && preview.maQuaTang ? 'Coupon tặng quà' : preview.hopLe ? 'Voucher giảm giá' : preview.thongBao}</strong>
            {preview.hopLe && <span>{preview.maQuaTang ? `${preview.soLuongQuaTang} × ${preview.tenQuaTang ?? preview.maQuaTang}` : `Giảm ${formatMoney(preview.tienGiamDeXuat ?? '0')}`}</span>}
            {!preview.hopLe && mode === 'mock' && <code>{preview.maLyDo}</code>}
          </div>}
          {code && <button className="text-button remove-code" type="button" onClick={() => editCode('')} disabled={Boolean(busy)}>Xóa mã</button>}
        </section>
        <section className="panel booking-panel">
          <div className="panel-heading"><h2>Thanh toán demo</h2><CreditCard size={22} className="accent" /></div>
          {order.suat && <p className="muted">Phân loại {ageLabel(order.suat.tuoiToiThieu)}. Nhân viên kiểm tra độ tuổi tại cổng soát vé.</p>}
          {orderError && <Notice error={orderError} />}
          {orderError?.code === '23P01' && <Link className="text-link" to={retryPath(order)}>Kiểm tra lại ghế <ArrowRight size={16} /></Link>}
          <button type="button" className="button button--primary payment-submit" disabled={paymentDisabled} onClick={confirm}>{paymentAction}</button>
        </section>
      </div>
      <OrderDetails order={order} preview={expired ? undefined : preview} />
      <div className="booking-dock">
        <div><small>Tổng cộng</small><strong>{formatMoney(shownTotal)}</strong></div>
        <button type="button" className="button button--primary" disabled={paymentDisabled} onClick={confirm}>{paymentAction}</button>
      </div>
    </div>
  </>
}

export function CheckoutPage() {
  const { maDon = '' } = useParams()
  const { client } = useCinema()
  const resource = useResource(`checkout:${maDon}`, () => client.getOrder(maDon))

  return <div className="container page-space checkout-page">
    <ResourceView resource={resource}>{(order) => order.trangThai === 'CHO_THANH_TOAN'
      ? <PendingOrder key={order.maDon} order={order} />
      : <>
        <header className="page-heading"><h1>Đơn {order.maDon}</h1></header>
        <Empty title={orderLabels[order.trangThai]}><Link className="text-link" to={`/don-hang/${encodeURIComponent(order.maDon)}/ket-qua`}>Xem chi tiết đơn <ArrowRight size={17} /></Link></Empty>
      </>}</ResourceView>
  </div>
}

function ResultContent({ order }: { order: Order }) {
  const confirmed = order.trangThai === 'DA_XAC_NHAN'
  const pending = order.trangThai === 'CHO_THANH_TOAN'
  return <>
    {order.suat && <BookingSteps current={3} />}
    <div className={`order-result ${confirmed ? 'order-result--confirmed' : ''}`}>
      <span className="result-icon">{confirmed ? <CheckCircle2 size={31} /> : <Clock3 size={31} />}</span>
      <h1>{confirmed ? 'Thanh toán thành công' : orderLabels[order.trangThai]}</h1>
      <p className="muted">Đơn {order.maDon}</p>
      {order.thanhToan && <Badge tone="good">{order.thanhToan.maGiaoDich}</Badge>}
    </div>
    <div className="booking-layout result-layout">
      <div className="booking-main">
        {confirmed && order.suat && !!order.ve.length && <section className="panel booking-panel">
          <div className="panel-heading"><h2>Vé của đơn</h2><Ticket size={23} className="accent" /></div>
          <div className="ticket-list">{order.ve.map((ticket) => <article className="ticket-card" key={ticket.maVe}>
            <div><Badge tone="accent">Ghế {ticket.soGhe}</Badge><h3>{ticket.maVe}</h3>
              <p>{order.suat?.tenPhim}</p><p className="muted">{order.tenChiNhanh}</p>
              {order.suat && <p className="muted">{formatTime(order.suat.thoiDiemBatDau)} · {formatDate(order.suat.thoiDiemBatDau)}</p>}
            </div>
            <div className="ticket-qr"><QRCodeSVG value={ticket.maQr} size={88} marginSize={2} title={`QR demo ${ticket.maVe}`} /><small>QR demo</small></div>
          </article>)}</div>
        </section>}
        {confirmed && !order.suat && <section className="panel booking-panel"><h2>Nhận sản phẩm</h2>
          <p className="muted">Đưa mã đơn {order.maDon} tại quầy {order.tenChiNhanh} để nhận sản phẩm.</p></section>}
        {pending && <Link className="button button--primary" to={`/don-hang/${encodeURIComponent(order.maDon)}`}>Tiếp tục thanh toán <ArrowRight size={17} /></Link>}
        {!confirmed && !pending && <Link className="button button--primary" to={retryPath(order)}>Tạo đơn mới <ArrowRight size={17} /></Link>}
        <Link className="back-link" to="/"><ArrowLeft size={16} /> Về trang chủ</Link>
      </div>
      <OrderDetails order={order} />
    </div>
  </>
}

export function OrderResultPage() {
  const { maDon = '' } = useParams()
  const { client } = useCinema()
  const resource = useResource(`result:${maDon}`, () => client.getOrder(maDon))

  return <div className="container page-space checkout-page">
    <ResourceView resource={resource}>{(order) => <ResultContent order={order} />}</ResourceView>
  </div>
}
