import { createContext, useContext, useEffect, useEffectEvent, useState } from 'react'
import { demoDate } from '../data/fixtures'
import { dateKey } from '../data/format'
import { HttpCinemaClient } from '../data/http-client'
import { MockCinemaClient } from '../data/mock-client'
import { CinemaError } from '../data/types'
import type { CinemaClient } from '../data/types'

export interface CinemaContextValue {
  client: CinemaClient
  mode: 'mock' | 'api'
  today: string
  resetDemo?: () => Promise<void>
  adminAccess?: Pick<HttpCinemaClient, 'getAdminSession' | 'loginAdmin' | 'logoutAdmin'>
}

export const CinemaContext = createContext<CinemaContextValue | null>(null)

export function createCinema(): CinemaContextValue {
  if (import.meta.env.VITE_DATA_MODE === 'api') {
    const client = new HttpCinemaClient(import.meta.env.VITE_API_BASE_URL || '/api/v1')
    return {
      client, adminAccess: client, mode: 'api', today: dateKey(Date.now()),
    }
  }
  let storage: Storage | undefined
  try { storage = window.localStorage } catch { /* Storage may be disabled. */ }
  const client = new MockCinemaClient(storage, Date.now, navigator.locks)
  return { client, mode: 'mock', today: demoDate, resetDemo: () => client.reset() }
}

export function useCinema() {
  const context = useContext(CinemaContext)
  if (!context) throw new Error('CinemaContext is unavailable')
  return context
}

export type Resource<T> =
  | { status: 'loading'; retry: () => void }
  | { status: 'ready'; data: T; retry: () => void }
  | { status: 'error'; error: CinemaError; retry: () => void }

type Settled<T> = { request: string } & (
  { status: 'ready'; data: T } | { status: 'error'; error: CinemaError }
)

export function asCinemaError(error: unknown): CinemaError {
  return error instanceof CinemaError ? error : new CinemaError('UNEXPECTED', 'Thao tác chưa hoàn tất. Vui lòng thử lại.')
}

export function useResource<T>(key: string, load: () => Promise<T>): Resource<T> {
  const [version, setVersion] = useState(0)
  const [settled, setSettled] = useState<Settled<T>>()
  const request = JSON.stringify([key, version])
  const fetchResource = useEffectEvent(load)

  useEffect(() => {
    let active = true
    async function loadRequest() {
      try {
        const data = await fetchResource()
        if (active) setSettled({ request, status: 'ready', data })
      } catch (error) {
        if (active) setSettled({ request, status: 'error', error: asCinemaError(error) })
      }
    }
    void loadRequest()
    return () => { active = false }
  }, [request])

  const retry = () => setVersion((previous) => previous + 1)
  return settled?.request === request ? { ...settled, retry } : { status: 'loading', retry }
}
