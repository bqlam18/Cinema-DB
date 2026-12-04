import { ArrowLeft, ArrowUpRight, CalendarClock, ChartNoAxesColumnIncreasing, Database, Film, FlaskConical, Gift, LockKeyhole, LogOut, Menu, RotateCcw, Ticket, X } from 'lucide-react'
import { useEffect, useState } from 'react'
import type { FormEvent } from 'react'
import { Link, NavLink, Outlet, useLocation } from 'react-router-dom'
import { ConfirmDialog, Field, Notice, ResourceView } from '../components/ui'
import { asCinemaError, useCinema, useResource } from './cinema'
import type { CinemaContextValue } from './cinema'
import type { CinemaError } from '../data/types'

function Brand() {
  return <Link className="brand" to="/" aria-label="CineL09, trang chủ">
    <span className="brand-mark"><Ticket size={21} strokeWidth={2.3} aria-hidden="true" /></span>
    <span>Cine<span>L09</span></span>
  </Link>
}

function ModeTag() {
  return useCinema().mode === 'mock' ? <span className="mode-tag"><FlaskConical size={14} aria-hidden="true" /> Dữ liệu giả lập</span>
    : <span className="mode-tag"><Database size={14} aria-hidden="true" /> Chế độ API</span>
}

const publicNav = [
  { to: '/', name: 'Trang chủ' }, { to: '/phim', name: 'Phim' },
  { to: '/lich-chieu', name: 'Lịch chiếu' }, { to: '/san-pham', name: 'Bắp & nước' },
]

export function PublicLayout() {
  const [menu, setMenu] = useState(false)
  const { mode } = useCinema()

  return <>
    <a className="skip-link" href="#noi-dung">Đến nội dung</a>
    <header className="site-header">
      <div className="container header-inner">
        <Brand />
        <nav id="site-nav" className={`site-nav ${menu ? 'is-open' : ''}`} aria-label="Điều hướng chính">
          {publicNav.map(({ to, name }) => <NavLink end={to === '/'} key={to} to={to} onClick={() => setMenu(false)}>{name}</NavLink>)}
          <Link className="mobile-admin" to="/quan-tri/phim" onClick={() => setMenu(false)}>{mode === 'mock' ? 'Quản trị demo' : 'Quản trị'} <ArrowUpRight size={16} /></Link>
        </nav>
        <div className="header-actions">
          <ModeTag />
          <Link className="button button--secondary button--small admin-shortcut" to="/quan-tri/phim">{mode === 'mock' ? 'Quản trị demo' : 'Quản trị'} <ArrowUpRight size={15} /></Link>
          <button type="button" className="icon-button menu-toggle" aria-controls="site-nav" aria-expanded={menu}
            aria-label={menu ? 'Đóng menu' : 'Mở menu'} onClick={() => setMenu(!menu)}>{menu ? <X size={22} /> : <Menu size={22} />}</button>
        </div>
      </div>
    </header>
    <main id="noi-dung" tabIndex={-1}><Outlet /></main>
    <footer className="site-footer">
      <div className="container footer-inner">
        <Brand />
        <span>Hệ cơ sở dữ liệu · L09 Nhóm 8</span>
        <Link to="/lich-chieu">Xem lịch chiếu <ArrowUpRight size={14} /></Link>
      </div>
    </footer>
  </>
}

const adminNav = [
  { to: '/quan-tri/phim', name: 'Quản lý phim', icon: Film },
  { to: '/quan-tri/suat-chieu', name: 'Quản lý suất chiếu', icon: CalendarClock },
  { to: '/quan-tri/thong-ke', name: 'Thống kê khoản thu', icon: ChartNoAxesColumnIncreasing },
  { to: '/quan-tri/khuyen-mai', name: 'Phạm vi khuyến mãi', icon: Gift },
]

export function AdminLayout() {
  const { adminAccess } = useCinema()
  return adminAccess ? <AdminSession access={adminAccess} /> : <AdminShell />
}

function AdminSession({ access }: { access: NonNullable<CinemaContextValue['adminAccess']> }) {
  const session = useResource('admin-session', access.getAdminSession)
  const [password, setPassword] = useState('')
  const [error, setError] = useState<CinemaError>()
  const [busy, setBusy] = useState(false)

  async function signIn(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    setError(undefined)
    setBusy(true)
    try {
      await access.loginAdmin(password)
      setPassword('')
      session.retry()
    } catch (failure) {
      setError(asCinemaError(failure))
    } finally { setBusy(false) }
  }

  async function signOut() {
    setBusy(true)
    setError(undefined)
    try {
      await access.logoutAdmin()
      session.retry()
    } catch (failure) {
      setError(asCinemaError(failure))
    } finally { setBusy(false) }
  }

  if (session.status === 'ready' && session.data.authenticated) {
    return <AdminShell onSignOut={() => void signOut()} signingOut={busy} sessionError={error} />
  }

  return <div className="admin-shell">
    <header className="admin-topbar"><Brand /><ModeTag /></header>
    <main className="page-space container">
      <div className="panel admin-login">
        <div className="page-heading"><span className="heading-icon"><LockKeyhole size={22} /></span><h1>Đăng nhập quản trị</h1></div>
        <ResourceView resource={session}>{() => <form onSubmit={signIn}>
          <Field label="Mật khẩu quản trị" error={error?.code === 'INCORRECT_PASSWORD' ? error.message : undefined}>
            <input type="password" autoComplete="current-password" required maxLength={256} value={password}
              onChange={(event) => { setPassword(event.target.value); setError(undefined) }} />
          </Field>
          {error && error.code !== 'INCORRECT_PASSWORD' && <Notice error={error} />}
          <button type="submit" className="button button--primary" disabled={busy}>
            {busy ? 'Đang đăng nhập…' : 'Đăng nhập'}
          </button>
        </form>}</ResourceView>
        <Link className="back-link" to="/"><ArrowLeft size={15} /> Trang khách</Link>
      </div>
    </main>
  </div>
}

function AdminShell({ onSignOut, signingOut, sessionError }: {
  onSignOut?: () => void; signingOut?: boolean; sessionError?: CinemaError
}) {
  const { resetDemo } = useCinema()
  const [reset, setReset] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<CinemaError>()

  async function confirmReset() {
    if (!resetDemo) return
    setBusy(true)
    setError(undefined)
    try {
      await resetDemo()
      window.location.reload()
    } catch (error) {
      setError(asCinemaError(error))
      setBusy(false)
    }
  }

  return <div className="admin-shell">
    <a className="skip-link" href="#noi-dung">Đến nội dung</a>
    <header className="admin-topbar">
      <Brand />
      <span className="admin-topbar-title">Quản trị</span>
      <ModeTag />
      <Link className="button button--secondary button--small shop-shortcut" to="/"><ArrowLeft size={15} /> <span>Trang khách</span></Link>
    </header>
    <div className="admin-layout">
      <aside className="admin-sidebar">
        <nav aria-label="Điều hướng quản trị">
          {adminNav.map(({ to, name, icon: Icon }) => <NavLink to={to} key={to}><Icon size={19} aria-hidden="true" /> {name}</NavLink>)}
        </nav>
        {resetDemo && <button type="button" className="button button--ghost reset-demo" onClick={() => { setError(undefined); setReset(true) }}>
          <RotateCcw size={16} /> Khôi phục dữ liệu demo
        </button>}
        {onSignOut && <button type="button" className="button button--ghost reset-demo" disabled={signingOut} onClick={onSignOut}>
          <LogOut size={16} /> Đăng xuất
        </button>}
      </aside>
      <main id="noi-dung" tabIndex={-1} className="admin-main">{sessionError && <Notice error={sessionError} />}<Outlet /></main>
    </div>
    {reset && <ConfirmDialog title="Khôi phục dữ liệu demo" label="Khôi phục" busy={busy} error={error}
      description="Đơn đặt vé và thay đổi quản trị giả lập trong trình duyệt này sẽ được đặt lại về dữ liệu ban đầu."
      onClose={() => setReset(false)} onConfirm={confirmReset} />}
  </div>
}

export function ScrollToRoute() {
  const { pathname, hash } = useLocation()
  useEffect(() => {
    if (hash && document.getElementById(hash.slice(1))) document.getElementById(hash.slice(1))?.scrollIntoView()
    else window.scrollTo(0, 0)
  }, [pathname, hash])
  return null
}
