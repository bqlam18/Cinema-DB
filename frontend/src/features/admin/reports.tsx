import { ArrowUpRight, ChartNoAxesColumnIncreasing, CircleDollarSign, ReceiptText, Search } from 'lucide-react'
import { useState } from 'react'
import type { FormEvent } from 'react'
import { useSearchParams } from 'react-router-dom'
import { useCinema, useResource } from '../../app/cinema'
import { Badge, DateInput, Empty, Field, ResourceView } from '../../components/ui'
import { addDays, formatDate, formatMoney } from '../../data/format'
import type { Branch, Revenue, RevenueFilters } from '../../data/types'
import { AdminHeading, DataTable } from './shared'

function ReportForm({ initial, branches, error, onSubmit }: {
  initial: RevenueFilters; branches: Branch[]; error?: string; onSubmit: (filters: RevenueFilters) => void
}) {
  const [draft, setDraft] = useState(initial)
  const [edited, setEdited] = useState(false)

  function edit(patch: Partial<RevenueFilters>) {
    setDraft((old) => ({ ...old, ...patch }))
    setEdited(true)
  }

  function submit(event: FormEvent) {
    event.preventDefault()
    setEdited(false)
    onSubmit(draft)
  }

  return <form className="panel admin-filters admin-filters--report" onSubmit={submit}>
    <Field label="Từ ngày"><DateInput required value={draft.tuNgay} onChange={(event) => edit({ tuNgay: event.target.value })} /></Field>
    <Field label="Đến hết ngày" error={edited ? undefined : error}>
      <DateInput required value={draft.denNgay} onChange={(event) => edit({ denNgay: event.target.value })} />
    </Field>
    <Field label="Chi nhánh"><select value={draft.maChiNhanh ?? ''} onChange={(event) => edit({ maChiNhanh: event.target.value })}>
      <option value="">Tất cả chi nhánh</option>
      {branches.filter((item) => item.trangThai === 'HOAT_DONG').map((item) => <option key={item.maChiNhanh} value={item.maChiNhanh}>{item.tenChiNhanh}</option>)}
    </select></Field>
    <button className="button button--primary" type="submit"><Search size={17} /> Xem thống kê</button>
  </form>
}

function ReportTable({ report }: { report: Revenue }) {
  const showAverage = report.binhQuanMoiRap !== null
  return <>
    <div className="revenue-metrics">
      <div className="panel metric metric--money"><span className="icon-square"><CircleDollarSign size={23} /></span>
        <div><span>Tổng khoản thu</span><strong>{formatMoney(report.tongThu)}</strong></div></div>
      <div className="panel metric"><span className="icon-square"><ReceiptText size={23} /></span>
        <div><span>Giao dịch thành công</span><strong>{report.soGiaoDich}</strong></div></div>
      {showAverage && report.binhQuanMoiRap !== null && <div className="panel metric"><span className="icon-square"><ChartNoAxesColumnIncreasing size={23} /></span>
        <div><span>Bình quân mỗi rạp</span><strong>{formatMoney(report.binhQuanMoiRap)}</strong></div></div>}
    </div>
    <section className="report-breakdown">
      <div className="section-heading"><h2>Khoản thu theo chi nhánh</h2><span className="muted">{formatDate(report.tuNgay)} – {formatDate(report.denNgay)}</span></div>
      {report.soGiaoDich === 0 && <Empty title="Không có khoản thu trong kỳ">Các chi nhánh trong phạm vi được hiển thị với giá trị 0 ₫.</Empty>}
      <DataTable title="Khoản thu theo chi nhánh">
        <thead><tr><th scope="col">Chi nhánh</th><th scope="col" className="numeric">Khoản thu</th>
          <th scope="col" className="numeric">Giao dịch</th>{showAverage && <th scope="col">So với bình quân</th>}</tr></thead>
        <tbody>{report.items.map((row) => <tr key={row.maChiNhanh}>
          <th scope="row">{row.tenChiNhanh}<small>{row.maChiNhanh}</small></th><td className="numeric"><strong>{formatMoney(row.tongThu)}</strong></td>
          <td className="numeric">{row.soGiaoDich}</td>
          {showAverage && <td>{row.vuotBinhQuan ? <Badge tone="good"><ArrowUpRight size={15} /> Vượt bình quân</Badge> : <span className="muted">—</span>}</td>}
        </tr>)}</tbody>
        <tfoot><tr><th scope="row">Tổng cộng</th><td className="numeric">{formatMoney(report.tongThu)}</td>
          <td className="numeric">{report.soGiaoDich}</td>{showAverage && <td />}</tr></tfoot>
      </DataTable>
    </section>
  </>
}

function monthRange(day: string) {
  const [year, month] = day.split('-').map(Number)
  const next = new Date(Date.UTC(year, month, 1)).toISOString().slice(0, 10)
  return { tuNgay: `${day.slice(0, 7)}-01`, denNgay: addDays(next, -1) }
}

export function RevenuePage() {
  const { client, today } = useCinema()
  const [params, setParams] = useSearchParams()
  const base = monthRange(today)
  const filters = {
    tuNgay: params.get('tuNgay') ?? base.tuNgay, denNgay: params.get('denNgay') ?? base.denNgay,
    maChiNhanh: params.get('maChiNhanh') || undefined,
  }
  const branches = useResource('revenue-branches', () => client.getBranches())
  const revenue = useResource(JSON.stringify(filters), () => client.getRevenue(filters))

  function report(next: RevenueFilters) {
    const query = new URLSearchParams({ tuNgay: next.tuNgay, denNgay: next.denNgay })
    if (next.maChiNhanh) query.set('maChiNhanh', next.maChiNhanh)
    if (query.toString() === params.toString()) revenue.retry()
    else setParams(query, { replace: true })
  }

  return <>
    <AdminHeading title="Thống kê khoản thu" />
    <p className="admin-description muted">Khoản thanh toán thành công chưa hoàn, theo ngày xác nhận tại Việt Nam.</p>
    <ResourceView resource={branches}>{({ items }) => <ReportForm key={params.toString()} initial={filters} branches={items}
      onSubmit={report} error={revenue.status === 'error' ? revenue.error.fields?.denNgay : undefined} />}</ResourceView>
    <ResourceView resource={revenue}>{(result) => <ReportTable report={result} />}</ResourceView>
  </>
}

export function PromotionsPage() {
  const { client } = useCinema()
  const resource = useResource('admin-promotions', async () => {
    const [promotions, movies, branches] = await Promise.all([client.getPromotions(), client.getAdminMovies(), client.getBranches()])
    return { promotions: promotions.items, movies: movies.items, branches: branches.items }
  })

  return <>
    <AdminHeading title="Phạm vi khuyến mãi" />
    <ResourceView resource={resource}>{({ promotions, movies, branches }) => promotions.length ? <DataTable title="Phạm vi theo mã">
      <thead><tr><th scope="col">Mã / chương trình</th><th scope="col">Loại</th><th scope="col">Hiệu lực</th>
        <th scope="col">Phim</th><th scope="col">Chi nhánh</th></tr></thead>
      <tbody>{promotions.map((promo) => <tr key={promo.maNhap}>
        <th scope="row"><code className="table-code">{promo.maNhap}</code><small>{promo.ten}</small></th>
        <td><Badge tone={promo.loai === 'VOUCHER' ? 'accent' : 'good'}>{promo.loai === 'VOUCHER' ? 'Voucher' : 'Coupon'}</Badge></td>
        <td className="nowrap">{formatDate(promo.batDau)}<small>Đến {formatDate(promo.ketThuc)}</small></td>
        <td>{promo.maPhim.length ? promo.maPhim.map((id) => movies.find((item) => item.maPhim === id)?.tenPhim ?? id).join(', ') : 'Không giới hạn phim'}</td>
        <td>{promo.maChiNhanh.length ? promo.maChiNhanh.map((id) => branches.find((item) => item.maChiNhanh === id)?.tenChiNhanh ?? id).join(', ')
          : <Badge tone="danger">Chưa cấu hình chi nhánh</Badge>}</td>
      </tr>)}</tbody>
    </DataTable> : <Empty title="Chưa có mã khuyến mãi" />}</ResourceView>
  </>
}
