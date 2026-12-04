import '@fontsource/be-vietnam-pro/400.css'
import '@fontsource/be-vietnam-pro/500.css'
import '@fontsource/be-vietnam-pro/600.css'
import '@fontsource/be-vietnam-pro/700.css'
import '@fontsource/be-vietnam-pro/800.css'
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom'
import { CinemaContext, createCinema } from './app/cinema'
import { AdminLayout, PublicLayout, ScrollToRoute } from './app/layouts'
import { AdminMoviesPage } from './features/admin/movies'
import { PromotionsPage, RevenuePage } from './features/admin/reports'
import { AdminShowtimesPage } from './features/admin/showtimes'
import { ProductsPage, SeatBookingPage } from './features/booking/booking'
import { CheckoutPage, OrderResultPage } from './features/booking/orders'
import { CatalogPage, HomePage, MovieDetailPage, NotFoundPage, SchedulePage } from './features/movies/movies'
import './styles/base.css'
import './styles/public.css'
import './styles/booking.css'
import './styles/admin.css'

const cinema = createCinema()

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <CinemaContext.Provider value={cinema}>
      <BrowserRouter>
        <ScrollToRoute />
        <Routes>
          <Route element={<PublicLayout />}>
            <Route index element={<HomePage />} />
            <Route path="phim" element={<CatalogPage />} />
            <Route path="phim/:maPhim" element={<MovieDetailPage />} />
            <Route path="lich-chieu" element={<SchedulePage />} />
            <Route path="dat-ve/:maSuat" element={<SeatBookingPage />} />
            <Route path="don-hang/:maDon" element={<CheckoutPage />} />
            <Route path="don-hang/:maDon/ket-qua" element={<OrderResultPage />} />
            <Route path="san-pham" element={<ProductsPage />} />
            <Route path="*" element={<NotFoundPage />} />
          </Route>
          <Route path="quan-tri" element={<AdminLayout />}>
            <Route index element={<Navigate to="phim" replace />} />
            <Route path="phim" element={<AdminMoviesPage />} />
            <Route path="suat-chieu" element={<AdminShowtimesPage />} />
            <Route path="thong-ke" element={<RevenuePage />} />
            <Route path="khuyen-mai" element={<PromotionsPage />} />
            <Route path="*" element={<NotFoundPage />} />
          </Route>
        </Routes>
      </BrowserRouter>
    </CinemaContext.Provider>
  </StrictMode>,
)
