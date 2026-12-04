import { Plus } from 'lucide-react'
import { useState } from 'react'
import type { FormEvent } from 'react'
import { useSearchParams } from 'react-router-dom'
import { useCinema, useResource } from '../../app/cinema'
import { Badge, DateInput, Dialog, Empty, Field, Notice, Poster, ResourceView } from '../../components/ui'
import { addDays, formatDate, movieLabels } from '../../data/format'
import type { Movie, MovieInput } from '../../data/types'
import { AdminError, AdminHeading, DataTable, RowActions, useMutation } from './shared'

function MovieForm({ movie, onClose, onSaved }: { movie?: Movie; onClose: () => void; onSaved: (message: string) => void }) {
  const { client, today, mode } = useCinema()
  const { busy, error, run } = useMutation()

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = new FormData(event.currentTarget)
    const value = (name: string) => String(form.get(name) ?? '').trim()
    const optional = (name: string) => value(name) || null
    const input = {
      tenPhim: value('tenPhim'), thoiLuongPhut: Number(value('thoiLuongPhut')),
      ngayBatDauDuocChieu: value('ngayBatDauDuocChieu'), ngayKetThucDuocChieu: value('ngayKetThucDuocChieu'),
      trangThai: value('trangThai') as MovieInput['trangThai'], ngonNguGoc: optional('ngonNguGoc'),
      tuoiToiThieu: value('tuoiToiThieu') ? Number(value('tuoiToiThieu')) : null, tomTat: optional('tomTat'),
      ngayKhoiChieu: optional('ngayKhoiChieu'), posterUrl: optional('posterUrl'), trailerUrl: optional('trailerUrl'),
    }
    void run(() => movie ? client.updateMovie(movie.maPhim, input) : client.createMovie({ ...input, maPhim: value('maPhim') }),
      (result) => onSaved(`${movie ? 'Đã cập nhật' : 'Đã thêm'} phim ${result.tenPhim}.`))
  }

  return <Dialog title={movie ? `Sửa phim ${movie.maPhim}` : 'Thêm phim'} onClose={onClose} busy={busy}>
    <form className="dialog-form" onSubmit={submit}>
      <div className="form-grid">
        <Field label="Mã phim" error={error?.fields?.maPhim}><input name="maPhim" defaultValue={movie?.maPhim} readOnly={Boolean(movie)} required maxLength={20} /></Field>
        <Field label="Tên phim" error={error?.fields?.tenPhim}><input name="tenPhim" defaultValue={movie?.tenPhim} required maxLength={200} /></Field>
        <Field label="Thời lượng (phút)" error={error?.fields?.thoiLuongPhut}><input name="thoiLuongPhut" type="number"
          min={mode === 'api' ? 45 : 1} max={mode === 'api' ? 300 : undefined} defaultValue={movie?.thoiLuongPhut} required /></Field>
        <Field label="Trạng thái" error={error?.fields?.trangThai}><select name="trangThai" defaultValue={movie?.trangThai ?? 'SAP_CHIEU'}>
          {Object.entries(movieLabels).map(([key, name]) => <option key={key} value={key}>{name}</option>)}
        </select></Field>
        <Field label="Bắt đầu được chiếu" error={error?.fields?.ngayBatDauDuocChieu}>
          <DateInput name="ngayBatDauDuocChieu" defaultValue={movie?.ngayBatDauDuocChieu ?? today} required />
        </Field>
        <Field label="Kết thúc được chiếu" error={error?.fields?.ngayKetThucDuocChieu}>
          <DateInput name="ngayKetThucDuocChieu" defaultValue={movie?.ngayKetThucDuocChieu ?? addDays(today, 30)} required />
        </Field>
        <Field label="Ngày khởi chiếu" error={error?.fields?.ngayKhoiChieu}><DateInput name="ngayKhoiChieu" defaultValue={movie?.ngayKhoiChieu ?? ''} /></Field>
        <Field label="Tuổi tối thiểu" error={error?.fields?.tuoiToiThieu}>{mode === 'api'
          ? <select name="tuoiToiThieu" defaultValue={movie?.tuoiToiThieu ?? ''}>
            <option value="">Chưa phân loại</option><option value="0">Mọi lứa tuổi</option>
            {[13, 16, 18].map((age) => <option key={age} value={age}>{age}+</option>)}
          </select>
          : <input name="tuoiToiThieu" type="number" min="0" max="32767" defaultValue={movie?.tuoiToiThieu ?? ''} />}</Field>
        <Field label="Ngôn ngữ gốc" error={error?.fields?.ngonNguGoc}><input name="ngonNguGoc" maxLength={50} defaultValue={movie?.ngonNguGoc ?? ''} /></Field>
        <Field label="URL poster" error={error?.fields?.posterUrl}><input name="posterUrl" defaultValue={movie?.posterUrl ?? ''} placeholder="https://…" /></Field>
        <Field label="URL trailer" className="form-wide" error={error?.fields?.trailerUrl}><input name="trailerUrl" defaultValue={movie?.trailerUrl ?? ''} placeholder="https://…" /></Field>
        <Field label="Mô tả" className="form-wide" error={error?.fields?.tomTat}><textarea name="tomTat" rows={3} defaultValue={movie?.tomTat ?? ''} /></Field>
      </div>
      {error && <AdminError error={error} />}
      <div className="dialog-actions">
        <button type="button" className="button button--secondary" disabled={busy} onClick={onClose}>Đóng</button>
        <button type="submit" className="button button--primary" disabled={busy}>{busy ? 'Đang lưu…' : 'Lưu phim'}</button>
      </div>
    </form>
  </Dialog>
}

export function AdminMoviesPage() {
  const { client } = useCinema()
  const [params, setParams] = useSearchParams()
  const search = params.get('search') ?? ''
  const resource = useResource(`admin-movies:${search}`, () => client.getAdminMovies({ search }))
  const [editor, setEditor] = useState<{ movie?: Movie }>()
  const [removing, setRemoving] = useState<Movie>()
  const [notice, setNotice] = useState('')
  const deletion = useMutation()

  function refresh(message: string) {
    setEditor(undefined)
    setRemoving(undefined)
    setNotice(message)
    resource.retry()
  }

  return <>
    <AdminHeading title="Quản lý phim" action={<button type="button" className="button button--primary" onClick={() => { setNotice(''); setEditor({}) }}>
      <Plus size={19} /> Thêm phim
    </button>} />
    <div className="panel admin-filters"><Field label="Tìm phim"><input type="search" value={search} placeholder="Nhập tên hoặc mã phim"
      onChange={(event) => setParams(event.target.value ? { search: event.target.value } : {}, { replace: true })} /></Field></div>
    {notice && <Notice>{notice}</Notice>}
    <ResourceView resource={resource}>{({ items, total }) => <>
      <p className="result-count">{total} phim</p>
      {items.length ? <DataTable title="Danh sách phim quản trị">
        <thead><tr><th scope="col">Mã phim</th><th scope="col">Tên phim</th><th scope="col">Thời lượng</th>
          <th scope="col">Kỳ chiếu</th><th scope="col">Trạng thái</th><th scope="col">Thao tác</th></tr></thead>
        <tbody>{items.map((movie) => <tr key={movie.maPhim}>
          <td><code className="table-code">{movie.maPhim}</code></td>
          <th scope="row"><div className="table-film"><div><Poster src={movie.posterUrl} alt="" /></div><strong>{movie.tenPhim}</strong></div></th>
          <td className="nowrap">{movie.thoiLuongPhut} phút</td>
          <td className="nowrap">{formatDate(movie.ngayBatDauDuocChieu)} – {formatDate(movie.ngayKetThucDuocChieu)}</td>
          <td><Badge tone={movie.trangThai === 'DANG_CHIEU' ? 'good' : movie.trangThai === 'SAP_CHIEU' ? 'accent' : 'neutral'}>{movieLabels[movie.trangThai]}</Badge></td>
          <td><RowActions label={movie.maPhim} onEdit={() => { setNotice(''); setEditor({ movie }) }}
            onDelete={() => { setNotice(''); deletion.clear(); setRemoving(movie) }} /></td>
        </tr>)}</tbody>
      </DataTable> : <Empty title="Không tìm thấy phim" />}
    </>}</ResourceView>
    {editor && <MovieForm movie={editor.movie} onClose={() => setEditor(undefined)} onSaved={refresh} />}
    {removing && <Dialog title="Xóa phim" busy={deletion.busy} onClose={() => setRemoving(undefined)}>
      <p>Bạn muốn xóa phim <strong>{removing.tenPhim}</strong> ({removing.maPhim})?</p>
      {deletion.error && <AdminError error={deletion.error} />}
      <div className="dialog-actions">
        <button type="button" className="button button--secondary" disabled={deletion.busy} onClick={() => setRemoving(undefined)}>Quay lại</button>
        <button type="button" className="button button--danger" disabled={deletion.busy} onClick={() => void deletion.run(
          () => client.deleteMovie(removing.maPhim), () => refresh(`Đã xóa phim ${removing.tenPhim}.`),
        )}>{deletion.busy ? 'Đang xóa…' : 'Xóa phim'}</button>
      </div>
    </Dialog>}
  </>
}
