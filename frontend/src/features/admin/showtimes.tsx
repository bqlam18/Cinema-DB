import { Plus } from 'lucide-react'
import { useState } from 'react'
import type { FormEvent } from 'react'
import { useSearchParams } from 'react-router-dom'
import { useCinema, useResource } from '../../app/cinema'
import { Badge, DateInput, Dialog, Empty, Field, Notice, ResourceView } from '../../components/ui'
import { dateKey, formatDate, formatTime, showtimeLabels } from '../../data/format'
import type { Branch, Movie, Room, Showtime, ShowtimeInput } from '../../data/types'
import { AdminError, AdminHeading, DataTable, RowActions, useMutation } from './shared'

interface Lookups { branches: Branch[]; movies: Movie[]; rooms: Room[] }

function ShowtimeForm({ show, lookups, onClose, onSaved }: {
  show?: Showtime; lookups: Lookups; onClose: () => void; onSaved: (message: string) => void
}) {
  const { client, today, mode } = useCinema()
  const { busy, error, run } = useMutation()
  const [movieId, setMovieId] = useState(show?.maPhim ?? lookups.movies.find((item) => item.dinhDang.length)?.maPhim ?? '')
  const [branchId, setBranchId] = useState(show?.maChiNhanh ?? lookups.branches[0]?.maChiNhanh ?? '')
  const [roomId, setRoomId] = useState(show?.maPhong ?? '')
  const [format, setFormat] = useState(show?.dinhDang ?? '')
  const movie = lookups.movies.find((item) => item.maPhim === movieId)
  const roomOptions = lookups.rooms.filter((item) => item.maChiNhanh === branchId)
  const room = roomOptions.find((item) => item.maPhong === roomId) ?? roomOptions[0]
  const formatOptions = movie?.dinhDang.filter((item) => room?.dinhDang.includes(item)) ?? []
  const currentFormat = formatOptions.includes(format) ? format : formatOptions[0] ?? ''
  const [duration, setDuration] = useState(String(show?.thoiLuongApDung ?? movie?.thoiLuongPhut ?? ''))
  const start = show ? `${dateKey(show.thoiDiemBatDau)}T${formatTime(show.thoiDiemBatDau)}` : `${today}T${mode === 'mock' ? '22:15' : '18:00'}`

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    if (!room || !currentFormat) return
    const form = new FormData(event.currentTarget)
    const value = (name: string) => String(form.get(name) ?? '').trim()
    const input: ShowtimeInput = {
      maPhim: movieId, maPhong: room.maPhong, dinhDang: currentFormat,
      thoiDiemBatDau: `${value('thoiDiemBatDau')}:00+07:00`, thoiLuongApDung: Number(duration),
      longTieng: value('longTieng') || null, phuDe: value('phuDe').split(',').map((item) => item.trim()).filter(Boolean),
      trangThai: show ? value('trangThai') as ShowtimeInput['trangThai'] : 'DA_LEN_LICH',
    }
    void run(() => show ? client.updateShowtime(show.maSuat, input) : client.createShowtime(input),
      (result) => onSaved(`${show ? 'Đã cập nhật' : 'Đã thêm'} suất ${result.maSuat}.`))
  }

  return <Dialog title={show ? `Sửa suất ${show.maSuat}` : 'Thêm suất chiếu'} onClose={onClose} busy={busy}>
    <form onSubmit={submit} className="dialog-form">
      <div className="form-grid">
        <Field label="Phim" className="form-wide" error={error?.fields?.maPhim}>
          <select required value={movieId} onChange={(event) => {
            const choice = lookups.movies.find((item) => item.maPhim === event.target.value)
            setMovieId(event.target.value)
            setDuration(String(choice?.thoiLuongPhut ?? ''))
          }}>
            <option value="">Chọn phim</option>
            {lookups.movies.map((item) => <option value={item.maPhim} key={item.maPhim}>{item.maPhim} · {item.tenPhim}</option>)}
          </select>
        </Field>
        <Field label="Chi nhánh"><select required value={branchId} onChange={(event) => { setBranchId(event.target.value); setRoomId('') }}>
          <option value="">Chọn chi nhánh</option>
          {lookups.branches.map((item) => <option key={item.maChiNhanh} value={item.maChiNhanh}>{item.tenChiNhanh}</option>)}
        </select></Field>
        <Field label="Phòng chiếu" error={error?.fields?.maPhong}><select required value={room?.maPhong ?? ''} onChange={(event) => setRoomId(event.target.value)}>
          {!roomOptions.length && <option value="">Chưa có phòng</option>}
          {roomOptions.map((item) => <option key={item.maPhong} value={item.maPhong}>{item.maPhong} · {item.tenPhong}</option>)}
        </select></Field>
        <Field label="Thời điểm bắt đầu (giờ Việt Nam)" error={error?.fields?.thoiDiemBatDau}>
          <DateInput type="datetime-local" name="thoiDiemBatDau" defaultValue={start} required />
        </Field>
        <Field label="Thời lượng áp dụng (phút)" error={error?.fields?.thoiLuongApDung}>
          <input type="number" min="1" step="1" value={duration} onChange={(event) => setDuration(event.target.value)} required />
        </Field>
        <Field label="Định dạng" error={error?.fields?.dinhDang} hint={formatOptions.length ? undefined : 'Phim và phòng chưa có định dạng chung.'}>
          <select required value={currentFormat} onChange={(event) => setFormat(event.target.value)}>
            {!formatOptions.length && <option value="">Chưa có định dạng</option>}
            {formatOptions.map((item) => <option key={item}>{item}</option>)}
          </select>
        </Field>
        <Field label="Trạng thái" error={error?.fields?.trangThai}><select name="trangThai" defaultValue={show?.trangThai ?? 'DA_LEN_LICH'}>
          {(show ? Object.entries(showtimeLabels) : [['DA_LEN_LICH', 'Đã lên lịch']]).map(([key, value]) => <option key={key} value={key}>{value}</option>)}
        </select></Field>
        <Field label="Lồng tiếng" error={error?.fields?.longTieng} hint="Để trống nếu chiếu bản gốc.">
          <input name="longTieng" maxLength={50} defaultValue={show?.longTieng ?? ''} placeholder="Ví dụ Tiếng Việt" />
        </Field>
        <Field label="Phụ đề" error={error?.fields?.phuDe} hint="Ngăn cách các ngôn ngữ bằng dấu phẩy.">
          <input name="phuDe" defaultValue={show?.phuDe.join(', ') ?? ''} placeholder="Tiếng Việt, Tiếng Anh" />
        </Field>
      </div>
      {error && <AdminError error={error} />}
      <div className="dialog-actions">
        <button type="button" className="button button--secondary" disabled={busy} onClick={onClose}>Đóng</button>
        <button type="submit" className="button button--primary" disabled={busy || !currentFormat}>{busy ? 'Đang lưu…' : 'Lưu suất chiếu'}</button>
      </div>
    </form>
  </Dialog>
}

export function AdminShowtimesPage() {
  const { client } = useCinema()
  const [params, setParams] = useSearchParams()
  const maChiNhanh = params.get('branch') ?? ''
  const maPhong = params.get('room') ?? ''
  const date = params.get('date') ?? ''
  const lookups = useResource('admin-show-lookups', async (): Promise<Lookups> => {
    const [branches, movies] = await Promise.all([client.getBranches(), client.getAdminMovies()])
    const active = branches.items.filter((item) => item.trangThai === 'HOAT_DONG')
    const rooms = await Promise.all(active.map((item) => client.getRooms(item.maChiNhanh)))
    return { branches: active, movies: movies.items, rooms: rooms.flatMap((item) => item.items).filter((item) => item.trangThai === 'HOAT_DONG') }
  })
  const resource = useResource(`admin-shows:${params}`, () => client.getAdminShowtimes({ maChiNhanh, maPhong, date }))
  const [editor, setEditor] = useState<{ show?: Showtime }>()
  const [removing, setRemoving] = useState<Showtime>()
  const [notice, setNotice] = useState('')
  const deletion = useMutation()

  function setFilter(key: string, value: string) {
    const next = new URLSearchParams(params)
    if (value) next.set(key, value)
    else next.delete(key)
    if (key === 'branch') next.delete('room')
    setParams(next, { replace: true })
  }

  function refresh(message: string) {
    setNotice(message)
    setEditor(undefined)
    setRemoving(undefined)
    resource.retry()
  }

  return <>
    <AdminHeading title="Quản lý suất chiếu" action={<button type="button" className="button button--primary" disabled={lookups.status !== 'ready'}
      onClick={() => { setNotice(''); setEditor({}) }}><Plus size={19} /> Thêm suất chiếu</button>} />
    <ResourceView resource={lookups}>{({ branches, rooms }) => <div className="panel admin-filters admin-filters--showtimes">
      <Field label="Chi nhánh"><select value={maChiNhanh} onChange={(event) => setFilter('branch', event.target.value)}>
        <option value="">Tất cả chi nhánh</option>
        {branches.map((item) => <option key={item.maChiNhanh} value={item.maChiNhanh}>{item.tenChiNhanh}</option>)}
      </select></Field>
      <Field label="Phòng chiếu"><select value={maPhong} onChange={(event) => setFilter('room', event.target.value)}>
        <option value="">Tất cả phòng</option>
        {rooms.filter((item) => !maChiNhanh || item.maChiNhanh === maChiNhanh).map((item) => <option key={item.maPhong} value={item.maPhong}>
          {item.maPhong} · {item.tenPhong}
        </option>)}
      </select></Field>
      <Field label="Ngày chiếu"><DateInput value={date} onChange={(event) => setFilter('date', event.target.value)} /></Field>
      {params.size > 0 && <button className="text-button" type="button" onClick={() => setParams({}, { replace: true })}>Xóa bộ lọc</button>}
    </div>}</ResourceView>
    {notice && <Notice>{notice}</Notice>}
    <ResourceView resource={resource}>{({ items, total }) => <>
      <p className="result-count">{total} suất chiếu</p>
      {items.length ? <DataTable title="Danh sách suất chiếu quản trị">
        <thead><tr><th scope="col">Mã suất</th><th scope="col">Phim</th><th scope="col">Chi nhánh / phòng</th>
          <th scope="col">Bắt đầu</th><th scope="col">Định dạng</th><th scope="col">Trạng thái</th><th scope="col">Thao tác</th></tr></thead>
        <tbody>{items.map((item) => <tr key={item.maSuat}>
          <td><code className="table-code">{item.maSuat}</code></td><th scope="row">{item.tenPhim}</th>
          <td><strong>{item.tenChiNhanh}</strong><small>{item.maPhong} · {item.tenPhong}</small></td>
          <td className="nowrap"><strong>{formatTime(item.thoiDiemBatDau)}</strong><small>{formatDate(item.thoiDiemBatDau)}</small></td>
          <td><Badge>{item.dinhDang}</Badge><small>{item.thoiLuongApDung} phút</small></td>
          <td><Badge tone={item.trangThai === 'DA_LEN_LICH' ? 'good' : item.trangThai === 'DA_HUY' ? 'danger' : 'neutral'}>{showtimeLabels[item.trangThai]}</Badge></td>
          <td><RowActions label={item.maSuat} onEdit={() => { setNotice(''); setEditor({ show: item }) }}
            onDelete={() => { setNotice(''); deletion.clear(); setRemoving(item) }} /></td>
        </tr>)}</tbody>
      </DataTable> : <Empty title="Không tìm thấy suất chiếu" />}
    </>}</ResourceView>
    {editor && lookups.status === 'ready' && <ShowtimeForm lookups={lookups.data} show={editor.show} onClose={() => setEditor(undefined)} onSaved={refresh} />}
    {removing && <Dialog title={`Xóa suất ${removing.maSuat}`} busy={deletion.busy} onClose={() => setRemoving(undefined)}>
      <p>Xóa suất <strong>{removing.tenPhim}</strong> tại {removing.tenChiNhanh}, {formatTime(removing.thoiDiemBatDau)} ngày {formatDate(removing.thoiDiemBatDau)}?</p>
      {deletion.error && <AdminError error={deletion.error} />}
      <div className="dialog-actions">
        <button type="button" className="button button--secondary" disabled={deletion.busy} onClick={() => setRemoving(undefined)}>Quay lại</button>
        <button type="button" className="button button--danger" disabled={deletion.busy} onClick={() => void deletion.run(
          () => client.deleteShowtime(removing.maSuat), () => refresh(`Đã xóa suất ${removing.maSuat}.`),
        )}>{deletion.busy ? 'Đang xóa…' : 'Xóa suất chiếu'}</button>
      </div>
    </Dialog>}
  </>
}
