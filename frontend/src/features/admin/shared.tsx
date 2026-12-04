import { Pencil, Trash2 } from 'lucide-react'
import { useState } from 'react'
import type { ReactNode } from 'react'
import { asCinemaError, useCinema } from '../../app/cinema'
import { Notice } from '../../components/ui'
import type { CinemaError } from '../../data/types'

export function AdminHeading({ title, action }: { title: string; action?: ReactNode }) {
  return <header className="admin-heading"><h1>{title}</h1>{action}</header>
}

export function DataTable({ children, title }: { children: ReactNode; title: string }) {
  return <div className="admin-table-wrap" role="region" tabIndex={0} aria-label={title}><table><caption className="sr-only">{title}</caption>{children}</table></div>
}

export function RowActions({ label, onEdit, onDelete }: { label: string; onEdit: () => void; onDelete: () => void }) {
  return <div className="table-actions">
    <button type="button" className="icon-button" aria-label={`Sửa ${label}`} title={`Sửa ${label}`} onClick={onEdit}><Pencil size={16} /></button>
    <button type="button" className="icon-button icon-button--danger" aria-label={`Xóa ${label}`} title={`Xóa ${label}`} onClick={onDelete}><Trash2 size={16} /></button>
  </div>
}

export function AdminError({ error }: { error: CinemaError }) {
  const { mode } = useCinema()
  const businessCode = ['P2001', 'P2003', '23P01', '23505', '23503'].includes(error.code)
  return <div className="admin-error">
    <Notice error={error} />
    {(businessCode || mode === 'mock' && error.code !== 'UNEXPECTED') && <code>{error.code}</code>}
  </div>
}

export function useMutation() {
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<CinemaError>()

  async function run<T>(action: () => Promise<T>, done: (result: T) => void) {
    if (busy) return
    setBusy(true)
    setError(undefined)
    try { done(await action()) }
    catch (error) { setError(asCinemaError(error)) }
    finally { setBusy(false) }
  }

  return { busy, error, run, clear: () => setError(undefined) }
}
