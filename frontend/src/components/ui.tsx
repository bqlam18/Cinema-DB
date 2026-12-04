import { AlertCircle, CheckCircle2, Clapperboard, Inbox, RotateCcw, X } from 'lucide-react'
import { cloneElement, useEffect, useId, useRef, useState } from 'react'
import type { ComponentProps, ReactElement, ReactNode } from 'react'
import type { Resource } from '../app/cinema'
import { formatDate, isDate } from '../data/format'
import type { CinemaError } from '../data/types'

export function Badge({ children, tone = 'neutral' }: { children: ReactNode; tone?: 'neutral' | 'accent' | 'good' | 'danger' }) {
  return <span className={`badge badge--${tone}`}>{children}</span>
}

export function Field({ label, children, error, hint, className = '' }: {
  label: string
  children: ReactElement<{ id?: string; 'aria-describedby'?: string; 'aria-invalid'?: boolean }>
  error?: string
  hint?: string
  className?: string
}) {
  const generatedId = useId()
  const id = children.props.id ?? generatedId
  const note = error || hint
  return <div className={`field ${className}`}>
    <label htmlFor={id}>{label}</label>
    {cloneElement(children, { id, 'aria-describedby': note ? `${id}-note` : undefined, 'aria-invalid': Boolean(error) })}
    {note && <small id={`${id}-note`} className={error ? 'field-error' : 'muted'}>{note}</small>}
  </div>
}

export function DateInput({ type = 'date', value, defaultValue, onChange, ...props }: Omit<ComponentProps<'input'>, 'type'> & {
  type?: 'date' | 'datetime-local'
}) {
  const [editedValue, setEditedValue] = useState(String(defaultValue ?? ''))
  const [date, time] = String(value ?? editedValue).split('T')
  const readable = isDate(date) ? `${formatDate(date)}${time ? ` · ${time}` : ''}` : null
  return <span className={`date-input${readable ? ' date-input--filled' : ''}`}>
    <input {...props} type={type} lang="vi-VN" value={value} defaultValue={defaultValue} onChange={(event) => {
      if (value === undefined) setEditedValue(event.currentTarget.value)
      onChange?.(event)
    }} />
    {readable && <span className="date-input-value" aria-hidden="true">{readable}</span>}
  </span>
}

export function Notice({ error, children }: { error?: CinemaError; children?: ReactNode }) {
  const Icon = error ? AlertCircle : CheckCircle2
  return <div className={`notice ${error ? 'notice--error' : 'notice--success'}`} role={error ? 'alert' : 'status'}>
    <Icon size={18} aria-hidden="true" />
    <div>{error ? error.message : children}</div>
  </div>
}

export function Empty({ title, children }: { title: string; children?: ReactNode }) {
  return <div className="empty">
    <Inbox size={27} aria-hidden="true" />
    <h3>{title}</h3>
    {children && <div className="muted">{children}</div>}
  </div>
}

export function LoadError({ error, retry }: { error: CinemaError; retry: () => void }) {
  return <div className="load-error">
    <Notice error={error} />
    <button className="button button--secondary button--small" type="button" onClick={retry}><RotateCcw size={15} /> Thử lại</button>
  </div>
}

export function Skeleton({ kind = 'rows' }: { kind?: 'rows' | 'cards' | 'hero' }) {
  return <div className={`skeleton skeleton--${kind}`} role="status" aria-label="Đang tải dữ liệu">
    {(kind === 'hero' ? [0] : [0, 1, 2]).map((item) => <span key={item} />)}
  </div>
}

export function ResourceView<T>({ resource, kind, children }: {
  resource: Resource<T>; kind?: 'rows' | 'cards' | 'hero'; children: (data: T) => ReactNode
}) {
  if (resource.status === 'loading') return <Skeleton kind={kind} />
  if (resource.status === 'error') return <LoadError error={resource.error} retry={resource.retry} />
  return children(resource.data)
}

export function Poster({ src, alt, priority = false }: { src: string | null; alt: string; priority?: boolean }) {
  const [broken, setBroken] = useState<string>()
  return src && src !== broken
    ? <img className="poster" src={src} alt={alt} loading={priority ? 'eager' : 'lazy'} onError={() => setBroken(src)} />
    : <div className="poster poster--blank" role="img" aria-label={alt}><Clapperboard size={32} aria-hidden="true" /></div>
}

export function Dialog({ title, children, onClose, busy = false }: {
  title: string; children: ReactNode; onClose: () => void; busy?: boolean
}) {
  const ref = useRef<HTMLDialogElement>(null)
  const id = useId()
  useEffect(() => {
    const dialog = ref.current
    dialog?.showModal()
    return () => dialog?.close()
  }, [])

  return <dialog ref={ref} className="dialog" aria-labelledby={id} onCancel={(event) => {
    event.preventDefault()
    if (!busy) onClose()
  }}>
    <div className="dialog-header">
      <h2 id={id}>{title}</h2>
      <button className="icon-button" type="button" onClick={onClose} disabled={busy} aria-label="Đóng"><X size={19} /></button>
    </div>
    {children}
  </dialog>
}

export function ConfirmDialog({ title, description, label, error, busy, onClose, onConfirm }: {
  title: string; description: ReactNode; label: string; error?: CinemaError; busy: boolean; onClose: () => void; onConfirm: () => void
}) {
  return <Dialog title={title} onClose={onClose} busy={busy}>
    <p>{description}</p>
    {error && <Notice error={error} />}
    <div className="dialog-actions">
      <button type="button" className="button button--secondary" disabled={busy} onClick={onClose}>Quay lại</button>
      <button type="button" className="button button--danger" disabled={busy} onClick={onConfirm}>{busy ? 'Đang xử lý…' : label}</button>
    </div>
  </Dialog>
}
