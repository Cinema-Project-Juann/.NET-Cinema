import { test as base, expect, request, type APIRequestContext, type Browser, type Page } from '@playwright/test';

// Scenario tests for the demo, meant to be watched: a visible browser, slowed down.
//   npx playwright test e2e/demo-scenarios.spec.ts
// Needs the backend on :5000 and the customer site (Vite) on :5173.
// Set DEMO_HEADLESS=1 to run them without a window (CI), DEMO_SLOWMO=<ms> to change the pace.

const API = 'http://localhost:5000/api/v1';
const FE = 'http://localhost:5173';
const CONSOLE = 'http://localhost:5000';
const stamp = Date.now();
const headless = process.env.DEMO_HEADLESS === '1';

// Delay per action in a visible run (ms); e.g. DEMO_SLOWMO=1000 to follow every step.
const slowMo = headless ? 0 : Number(process.env.DEMO_SLOWMO ?? 350);

// Visible runs use a maximised window and let the page follow its size.
const win = headless ? { viewport: { width: 1280, height: 860 } } : { viewport: null, deviceScaleFactor: undefined };

// Every page, including the default one, is opened with `win` (the config's device preset
// sets a scale factor, which a null viewport does not accept).
const test = base.extend<{ page: Page }>({
  page: async ({ browser }, use) => {
    const ctx = await browser.newContext(win);
    await use(await ctx.newPage());
    await ctx.close();
  },
});

test.use({ headless, launchOptions: { slowMo, args: headless ? [] : ['--start-maximized'] } });
// A slower pace needs proportionally longer per-test budgets.
test.describe.configure({ mode: 'serial', timeout: 90_000 + slowMo * 250 });

// ---------- helpers ----------

type Seat = { label: string; showtime_seat_id?: string; status: string; is_gap: boolean; price: number };

async function apiLogin(api: APIRequestContext, email: string, password: string) {
  const r = await api.post(`${API}/auth/login`, { data: { email, password, device_id: `e2e-${stamp}` } });
  expect(r.ok(), await r.text()).toBeTruthy();
  return { Authorization: `Bearer ${(await r.json()).data.access_token}` };
}

async function registerCustomer(api: APIRequestContext, tag: string) {
  const email = `demo-${tag}-${stamp}@test.local`;
  const r = await api.post(`${API}/auth/register`, {
    data: { email, password: 'secret123', full_name: `Demo ${tag.toUpperCase()}` },
  });
  expect(r.ok(), await r.text()).toBeTruthy();
  return email;
}

const sellable = (s: Seat) => !s.is_gap && s.status === 'available' && !!s.showtime_seat_id && s.price > 0;

// An upcoming showtime with at least `need` free, priced seats (avoids depending on "the first one").
async function pickShowtime(api: APIRequestContext, auth: Record<string, string>, need: number) {
  const shows = (await (await api.get(`${API}/showtimes`)).json()).data as { id: string; start_at: string }[];
  const soon = Date.now() + 20 * 60_000;
  for (const s of shows.filter((x) => new Date(x.start_at).getTime() > soon)) {
    const map = await (await api.get(`${API}/shows/${s.id}/seats`, { headers: auth })).json();
    const free = (map.data.seats as Seat[]).filter(sellable);
    if (free.length >= need) return { showId: s.id, free };
  }
  throw new Error(`no upcoming showtime with ${need} free seats`);
}

async function uiLoginCustomer(page: Page, email: string) {
  await page.goto(`${FE}/customer-login`);
  await page.locator('input[placeholder="ban@email.com"]').fill(email);
  await page.locator('input[type="password"]').fill('secret123');
  await page.getByRole('button', { name: 'Đăng nhập' }).click();
  await page.waitForURL((u) => !u.pathname.includes('login'), { timeout: 15000 });
}

async function consoleLogin(page: Page, email = 'admin@cinema.local', password = 'admin123') {
  await page.goto(`${CONSOLE}/account/login`);
  await page.fill('#email', email);
  await page.fill('#password', password);
  await page.click('button[type="submit"]');
}

async function holdInUi(page: Page, showId: string, seats: Seat[]) {
  await page.goto(`${FE}/select-seat/${showId}`);
  for (const s of seats) {
    const seat = page.locator(`button[aria-label="${s.label}"]`).first();
    await expect(async () => {
      if ((await seat.getAttribute('aria-pressed')) !== 'true') await seat.click({ timeout: 5000 });
      await expect(seat).toHaveAttribute('aria-pressed', 'true', { timeout: 1500 + slowMo * 2 });
    }).toPass({ timeout: 20000 + slowMo * 20 });
  }
  await page.getByRole('button', { name: /^Tiếp tục thanh toán/ }).filter({ visible: true }).first().click();
}

async function payWithGateway(page: Page, button: RegExp) {
  // Combo step: continue without combos.
  await page.getByRole('button', { name: /^(Bỏ qua|Tiếp tục)/ }).filter({ visible: true }).last().click({ timeout: 15000 });
  await page.getByRole('button', { name: /^Thanh toán ngay/ }).filter({ visible: true }).first().click({ timeout: 15000 });
  await page.waitForURL(/mock-gateway/, { timeout: 20000 });
  await page.getByRole('button', { name: button }).click();
}

async function twoWindows(browser: Browser) {
  // Two separate browser windows = two different customers.
  const a = await browser.newContext(win);
  const b = await browser.newContext(win);
  return { a, b, pa: await a.newPage(), pb: await b.newPage() };
}

let api: APIRequestContext;
const cleanups: (() => Promise<unknown>)[] = [];
test.beforeAll(async () => {
  api = await request.newContext();
});
test.afterEach(async () => {
  while (cleanups.length) await cleanups.pop()!().catch(() => undefined);
});
test.afterAll(async () => {
  await api.dispose();
});

// ---------- end-to-end business flow: admin -> customer -> staff ----------

// A hall + day (1..6 days ahead) with nothing scheduled around 23:00, so the new showtime never collides.
async function freeEveningSlot(api: APIRequestContext, admin: Record<string, string>) {
  const halls = (await (await api.get(`${API}/admin/halls?page_size=100`, { headers: admin })).json()).data;
  const hallList = (halls.items ?? halls) as { id: string; name: string; active?: boolean }[];
  for (let d = 1; d <= 6; d++) {
    const day = new Date(Date.now() + 7 * 3600_000 + d * 86400_000).toISOString().slice(0, 10); // VN date
    const start = new Date(`${day}T23:00:00+07:00`).getTime();
    for (const h of hallList.filter((x) => x.active !== false)) {
      const res = (await (await api.get(`${API}/admin/showtimes?hall_id=${h.id}&from=${day}&to=${day}&page_size=100`,
        { headers: admin })).json()).data;
      const busy = ((res.items ?? res) as { start_at: string; end_at: string; status: string }[]).some(
        (s) => s.status !== 'cancelled' && new Date(s.end_at).getTime() > start - 3600_000
          && new Date(s.start_at).getTime() < start + 4 * 3600_000);
      if (!busy) return { hall: h, day, local: `${day}T23:00` };
    }
  }
  throw new Error('no free evening slot in the next 6 days');
}

test('LT1 - luồng xuyên suốt: admin tạo phim + suất chiếu -> khách đặt vé -> admin thấy đơn -> quầy giao vé', { tag: '@flow' }, async ({ browser }) => {
  const admin = await apiLogin(api, 'admin@cinema.local', 'admin123');
  const title = `Phim Demo ${String(stamp).slice(-5)}`;
  const adminCtx = await browser.newContext(win);
  const ap = await adminCtx.newPage();

  // 1. Admin creates the movie through the MVC form and puts it on sale ("Đang chiếu").
  await consoleLogin(ap);
  await ap.waitForURL('**/admin**');
  await ap.goto(`${CONSOLE}/admin/movies/create`);
  await ap.fill('#Title', title);
  await ap.fill('#Genre', 'Hành động');
  await ap.fill('#Duration', '100');
  await ap.fill('#Director', 'Đạo diễn Demo');
  await ap.selectOption('#Status', 'showing');
  await ap.click('#mv_save');
  await expect(ap.locator('#cp-messages')).toContainText('Đã lưu phim', { timeout: 15000 });
  const movies = (await (await api.get(`${API}/movies?search=${encodeURIComponent(title)}&page_size=5`,
    { headers: admin })).json()).data.items as { id: string; title: string }[];
  const movieId = movies.find((m) => m.title === title)!.id;

  // 2. Admin schedules a showtime for it.
  const slot = await freeEveningSlot(api, admin);
  await ap.goto(`${CONSOLE}/admin/catalog?tab=showtimes`);
  await ap.click('#st_new');
  await expect(ap.locator('#st_modal')).toBeVisible();
  await expect(ap.locator(`#st_f_movie option[value="${movieId}"]`)).toHaveCount(1, { timeout: 15000 });
  await ap.selectOption('#st_f_movie', movieId);
  await ap.selectOption('#st_f_hall', slot.hall.id);
  await ap.fill('#st_f_start', slot.local);
  await ap.click('#st_save');
  await expect(ap.locator('#cp-messages')).toContainText('thành công', { timeout: 15000 });
  const shows = (await (await api.get(`${API}/admin/showtimes?movie_id=${movieId}&page_size=5`, { headers: admin })).json()).data;
  const showId = ((shows.items ?? shows) as { id: string }[])[0].id;
  console.log(`  LT1: phim "${title}", suất ${slot.local.replace('T', ' ')} tại ${slot.hall.name}`);
  // Whatever happens next, cancel the demo showtime at the end so its slot is free for the next run.
  test.info().attach('showtime', { body: showId });
  cleanups.push(() => api.post(`${API}/admin/showtimes/${showId}/cancel`, { headers: admin }));

  // 3. A customer finds the new movie on the website, picks the day and the showtime.
  const email = await registerCustomer(api, 'lt1');
  const cust = await apiLogin(api, email, 'secret123');
  // The customer window opens only now, so it is not left idle while the admin works.
  const custCtx = await browser.newContext(win);
  const cp = await custCtx.newPage();
  await uiLoginCustomer(cp, email);
  await cp.goto(`${FE}/film/${movieId}`);
  await expect(cp.getByText(title).first()).toBeVisible({ timeout: 15000 });
  const [, m, d] = slot.day.split('-');
  await cp.getByRole('button', { name: new RegExp(`${d}/${m}`) }).first().click();
  await cp.getByRole('button', { name: /23:00/ }).first().click({ timeout: 15000 });
  await cp.waitForURL(/select-seat/, { timeout: 15000 });

  // 4. ... books two seats and pays.
  const map = await (await api.get(`${API}/shows/${showId}/seats`, { headers: cust })).json();
  const seats = (map.data.seats as Seat[]).filter(sellable).slice(0, 2);
  await holdInUi(cp, showId, seats);
  await payWithGateway(cp, /Pay now/);
  await cp.waitForURL(/booking-success/, { timeout: 30000 });
  await expect(cp.getByText('Thanh toán thành công')).toBeVisible({ timeout: 15000 });
  const bookingId = cp.url().split('/').pop()!;

  // 5. Back in the console: the order shows up in Bookings, confirmed.
  await ap.bringToFront();
  await ap.goto(`${CONSOLE}/admin/bookings`);
  await ap.fill('#bk_search', email);
  await ap.click('#bk_search_btn');
  const row = ap.locator('#bk_rows tr', { hasText: email }).first();
  await expect(row).toBeVisible({ timeout: 15000 });
  await expect(row).toContainText(title);
  await expect(row).toContainText('Đã xác nhận');
  await ap.waitForTimeout(1500);

  // 6. At the counter: look the order up and hand the tickets over.
  await ap.goto(`${CONSOLE}/admin/counter`);
  await ap.click('#ct_inner_tabs [data-tab="lookup"]');
  await ap.fill('#ct_lk_id', bookingId);
  await ap.click('#ct_lk_go');
  const collect = ap.locator('#ct_lk_result [data-lk="collect"]');
  await expect(collect).toBeVisible({ timeout: 15000 });
  await ap.waitForTimeout(1000);
  await collect.click();
  await expect(collect).toHaveCount(0, { timeout: 15000 });
  const after = (await (await api.get(`${API}/orders/${bookingId}`, { headers: cust })).json()).data;
  expect(after.collected_at).toBeTruthy();
  await ap.waitForTimeout(2000);

  await adminCtx.close();
  await custCtx.close();
});

// ---------- customer scenarios ----------

test('KB1 - khách đặt vé, thanh toán thành công, nhận vé', { tag: '@customer' }, async ({ page }) => {
  const email = await registerCustomer(api, 'kb1');
  const auth = await apiLogin(api, email, 'secret123');
  const { showId, free } = await pickShowtime(api, auth, 2);

  await uiLoginCustomer(page, email);
  await holdInUi(page, showId, free.slice(0, 2));
  await payWithGateway(page, /Pay now/);

  await page.waitForURL(/booking-success/, { timeout: 30000 });
  await expect(page.getByText('Thanh toán thành công')).toBeVisible({ timeout: 15000 });
  const bookingId = page.url().split('/').pop()!;
  const order = (await (await api.get(`${API}/orders/${bookingId}`, { headers: auth })).json()).data;
  expect(order.status).toBe('confirmed');
  expect(order.tickets).toHaveLength(2);

  await page.goto(`${FE}/account?tab=tickets`);
  await page.waitForTimeout(2500);
});

test('KB2 - realtime: khách A giữ ghế, màn hình khách B khoá ghế ngay (SSE)', { tag: '@customer' }, async ({ browser }) => {
  const emailA = await registerCustomer(api, 'kb2a');
  const emailB = await registerCustomer(api, 'kb2b');
  const authA = await apiLogin(api, emailA, 'secret123');
  const { showId, free } = await pickShowtime(api, authA, 2);
  const seats = free.slice(0, 2);

  const { a, b, pa, pb } = await twoWindows(browser);
  await uiLoginCustomer(pa, emailA);
  await uiLoginCustomer(pb, emailB);
  await pb.goto(`${FE}/select-seat/${showId}`);
  for (const s of seats) await expect(pb.locator(`button[aria-label="${s.label}"]`).first()).toBeEnabled();

  await pa.bringToFront();
  await holdInUi(pa, showId, seats);
  await pb.bringToFront();

  // B never reloads: the seats turn unavailable through the event stream.
  for (const s of seats) await expect(pb.locator(`button[aria-label="${s.label}"]`).first()).toBeDisabled({ timeout: 15000 });
  await pb.waitForTimeout(2000);

  // A cancels -> the seats come back on B's screen.
  const hold = (await (await api.get(`${API}/orders?page_size=1`, { headers: authA })).json()).data.items[0];
  await api.post(`${API}/orders/${hold.booking_id ?? hold.id}/cancel`, { headers: authA });
  for (const s of seats) await expect(pb.locator(`button[aria-label="${s.label}"]`).first()).toBeEnabled({ timeout: 15000 });
  await pb.waitForTimeout(1500);
  await a.close();
  await b.close();
});

test('KB3 - tranh ghế: 2 khách giữ cùng 1 ghế cùng lúc, chỉ 1 người thắng', { tag: '@customer' }, async () => {
  const authA = await apiLogin(api, await registerCustomer(api, 'kb3a'), 'secret123');
  const authB = await apiLogin(api, await registerCustomer(api, 'kb3b'), 'secret123');
  const { showId, free } = await pickShowtime(api, authA, 1);
  const seatId = free[0].showtime_seat_id;

  const [ra, rb] = await Promise.all([
    api.post(`${API}/orders/hold`, { headers: authA, data: { show_id: showId, seat_ids: [seatId] } }),
    api.post(`${API}/orders/hold`, { headers: authB, data: { show_id: showId, seat_ids: [seatId] } }),
  ]);
  const codes = [ra.status(), rb.status()].sort();
  console.log(`  KB3: hai yêu cầu giữ ghế ${free[0].label} cùng lúc -> HTTP ${codes.join(' và ')}`);
  expect(codes.filter((c) => c === 201 || c === 200)).toHaveLength(1);
  expect(codes.filter((c) => c === 409)).toHaveLength(1);

  for (const [r, auth] of [[ra, authA], [rb, authB]] as const)
    if (r.ok()) await api.post(`${API}/orders/${(await r.json()).data.booking_id}/cancel`, { headers: auth });
});

test('KB4 - bấm giữ ghế 2 lần (mạng chập chờn): idempotency trả lại cùng một đơn', { tag: '@customer' }, async () => {
  const auth = await apiLogin(api, await registerCustomer(api, 'kb4'), 'secret123');
  const { showId, free } = await pickShowtime(api, auth, 1);
  const body = { show_id: showId, seat_ids: [free[0].showtime_seat_id], idempotency_key: `demo-${stamp}` };
  const first = (await (await api.post(`${API}/orders/hold`, { headers: auth, data: body })).json()).data;
  const again = (await (await api.post(`${API}/orders/hold`, { headers: auth, data: body })).json()).data;
  console.log(`  KB4: lần 1 -> ${first.booking_id}, lần 2 -> ${again.booking_id}`);
  expect(again.booking_id).toBe(first.booking_id);
  await api.post(`${API}/orders/${first.booking_id}/cancel`, { headers: auth });
});

test('KB5 - thẻ bị từ chối: đơn không được xác nhận, ghế vẫn được giữ', { tag: '@customer' }, async ({ page }) => {
  const email = await registerCustomer(api, 'kb5');
  const auth = await apiLogin(api, email, 'secret123');
  const { showId, free } = await pickShowtime(api, auth, 1);

  await uiLoginCustomer(page, email);
  await holdInUi(page, showId, free.slice(0, 1));
  await payWithGateway(page, /Decline card/);
  await page.waitForURL((u) => !u.href.includes('mock-gateway'), { timeout: 30000 });
  await page.waitForTimeout(2500);

  const order = (await (await api.get(`${API}/orders?page_size=1`, { headers: auth })).json()).data.items[0];
  const id = order.booking_id ?? order.id;
  const status = (await (await api.get(`${API}/orders/${id}/status`, { headers: auth })).json()).data;
  console.log(`  KB5: sau khi thẻ bị từ chối, đơn ở trạng thái "${status.status}"`);
  expect(status.status).not.toBe('confirmed');
  await api.post(`${API}/orders/${id}/cancel`, { headers: auth });
});

// ---------- operator console (MVC + Razor) ----------

test('QT1 - quản lý phim (MVC): validate phía server, thêm, sửa, xoá', { tag: '@admin' }, async ({ page }) => {
  await consoleLogin(page);
  await page.waitForURL('**/admin**');
  await page.goto(`${CONSOLE}/admin/catalog?tab=movies`);
  await page.click('#mv_new');
  await page.waitForURL('**/admin/movies/create');

  // Empty title + invalid duration -> the server re-renders the form with field errors.
  await page.fill('#Title', '');
  await page.fill('#Duration', '0');
  await page.click('#mv_save');
  await expect(page.locator('.ant-form-item-explain').first()).toBeVisible();
  await page.waitForTimeout(1200);

  const title = `Demo Movie ${stamp}`;
  await page.fill('#Title', title);
  await page.fill('#Genre', 'Drama');
  await page.fill('#Duration', '115');
  await page.fill('#Director', 'Demo Director');
  await page.click('#mv_save');
  await expect(page.locator('#cp-messages')).toContainText('Đã lưu phim', { timeout: 15000 });

  await page.fill('#mv_search', title);
  await page.press('#mv_search', 'Enter');
  const row = page.locator('#mv_rows tr', { hasText: title });
  await expect(row).toHaveCount(1);
  await row.locator('a[href*="/edit"]').click();
  await page.fill('#Duration', '120');
  await page.click('#mv_save');
  await expect(page.locator('#cp-messages')).toContainText('Đã lưu phim', { timeout: 15000 });

  await page.fill('#mv_search', title);
  await page.press('#mv_search', 'Enter');
  await expect(page.locator('#mv_rows tr', { hasText: title })).toContainText('2h');
  await page.locator('#mv_rows tr', { hasText: title }).locator('.ant-btn-dangerous').click();
  await page.locator('.ant-modal-mask.open [data-x="ok"]').click({ timeout: 8000 });
  await expect(page.locator('#cp-messages')).toContainText('Đã xóa phim', { timeout: 15000 });
});

test('QT2 - suất chiếu xếp theo giờ chiếu gần nhất trước', { tag: '@admin' }, async ({ page }) => {
  await consoleLogin(page);
  await page.waitForURL('**/admin**');
  await page.goto(`${CONSOLE}/admin/catalog?tab=showtimes`);
  const cells = page.locator('#st_rows tr td:nth-child(3)');
  await expect(cells.first()).toBeVisible({ timeout: 15000 });
  const toTime = (s: string) => {
    const [d, t] = s.trim().split(' ');
    const [dd, mm, yy] = d.split('/').map(Number);
    return new Date(yy, mm - 1, dd, ...(t.split(':').map(Number) as [number, number])).getTime();
  };
  const times = (await cells.allInnerTexts()).map(toTime);
  expect(times).toEqual([...times].sort((x, y) => x - y));
  await page.waitForTimeout(1500);
});

test('QT3 - gắn / gỡ mã giảm giá vào chiến dịch', { tag: '@admin' }, async ({ page }) => {
  const admin = await apiLogin(api, 'admin@cinema.local', 'admin123');
  const code = `DEMO${String(stamp).slice(-6)}`;
  const dc = await api.post(`${API}/admin/discounts`, {
    headers: admin, data: { code, kind: 'percent', value: 10, min_order: 0, active: true },
  });
  expect(dc.ok(), await dc.text()).toBeTruthy();
  const cm = await api.post(`${API}/admin/campaigns`, {
    headers: admin,
    data: { name: `Demo Campaign ${stamp}`, starts_at: '2026-12-01T00:00:00Z', ends_at: '2027-01-31T00:00:00Z' },
  });
  expect(cm.ok(), await cm.text()).toBeTruthy();
  const campaignId = (await cm.json()).data.id;

  await consoleLogin(page);
  await page.waitForURL('**/admin**');
  await page.goto(`${CONSOLE}/admin/promotions`);
  await page.click('#pm_tabs .ant-tabs-tab[data-tab="campaigns"]');
  await page.fill('#cm_search', `Demo Campaign ${stamp}`);
  await page.press('#cm_search', 'Enter');
  await page.click(`#cm_rows tr[data-id="${campaignId}"] [data-act="links"]`);
  await expect(page.locator('#cm_links.open')).toBeVisible({ timeout: 15000 });

  await page.locator('#cm_links select').first().selectOption({ label: code });
  await page.click('#cm_lk_code_add');
  await expect(page.locator('#cm_lk_codes')).toContainText(code, { timeout: 15000 });
  await page.waitForTimeout(1200);
  await page.locator('#cm_lk_codes [data-unlink-kind]').first().click();
  await expect(page.locator('#cm_lk_codes')).not.toContainText(code, { timeout: 15000 });
  await page.waitForTimeout(1000);

  await api.delete(`${API}/admin/campaigns/${campaignId}`, { headers: admin });
  await api.delete(`${API}/admin/discounts/${(await dc.json()).data.id}`, { headers: admin });
});

// ---------- counter staff ----------

test('NV1 - nhân viên quầy: menu giới hạn, không vào được trang quản trị, tra cứu đơn và giao vé', { tag: '@staff' }, async ({ page }) => {
  // A customer has already paid online (prepared through the API).
  const auth = await apiLogin(api, await registerCustomer(api, 'nv1'), 'secret123');
  const { showId, free } = await pickShowtime(api, auth, 1);
  const hold = (await (await api.post(`${API}/orders/hold`, {
    headers: auth, data: { show_id: showId, seat_ids: [free[0].showtime_seat_id] },
  })).json()).data;
  const pay = (await (await api.post(`${API}/orders/${hold.booking_id}/pay`, { headers: auth, data: { provider: 'mock' } })).json()).data;
  await api.post(`${CONSOLE}/mock-gateway/pay?ref=${pay.txn_ref}`, { maxRedirects: 0 });
  await expect.poll(async () => (await (await api.get(`${API}/orders/${hold.booking_id}/status`, { headers: auth })).json()).data.status,
    { timeout: 15000 }).toBe('confirmed');

  // Staff signs in: the menu has no "Management" group (users, promotions, pricing, monitoring).
  await consoleLogin(page, 'staff@cinema.local', 'staff123');
  await page.waitForURL('**/admin**');
  await expect(page.locator('a.cp-menu-item[href="/admin/counter"]')).toBeVisible();
  await expect(page.locator('a.cp-menu-item[href="/admin/users"]')).toHaveCount(0);
  await page.waitForTimeout(1500);

  // Typing an admin-only address directly is refused.
  await page.goto(`${CONSOLE}/admin/users`);
  await expect(page).toHaveURL(/account\/denied/);
  await page.waitForTimeout(1500);

  // At the counter: look the order up and hand the ticket over.
  await page.goto(`${CONSOLE}/admin/counter`);
  await page.click('#ct_inner_tabs [data-tab="lookup"]');
  await page.fill('#ct_lk_id', hold.booking_id);
  await page.click('#ct_lk_go');
  const collect = page.locator('#ct_lk_result [data-lk="collect"]');
  await expect(collect).toBeVisible({ timeout: 15000 });
  await page.waitForTimeout(1000);
  await collect.click();
  await expect(collect).toHaveCount(0, { timeout: 15000 });
  const order = (await (await api.get(`${API}/orders/${hold.booking_id}`, { headers: auth })).json()).data;
  expect(order.collected_at).toBeTruthy();
  await page.waitForTimeout(1500);
});

// ---------- security ----------

test('BM1 - tài khoản khách hàng không vào được console quản trị', { tag: '@security' }, async ({ page }) => {
  await consoleLogin(page, 'customer@cinema.local', 'customer123');
  await expect(page).toHaveURL(/account\/login/);
  await page.goto(`${CONSOLE}/admin/users`);
  await expect(page).toHaveURL(/account\/login/);
  await page.waitForTimeout(1000);
});

test('BM2 - sai mật khẩu 5 lần thì bị khoá đăng nhập', { tag: '@security' }, async ({ page }) => {
  const email = `nobody-${stamp}@test.local`;
  for (let i = 1; i <= 5; i++) {
    await consoleLogin(page, email, `wrong-${i}`);
    await expect(page.locator('#login_alert')).toContainText('invalid email or password', { timeout: 15000 });
  }
  await consoleLogin(page, email, 'wrong-6');
  await expect(page.locator('#login_alert')).toContainText('locked', { timeout: 15000 });
  await page.waitForTimeout(1500);
});

test('BM3 - CSRF: request ghi chỉ có cookie, không có token thì bị chặn (403)', { tag: '@security' }, async ({ page }) => {
  await consoleLogin(page);
  await page.waitForURL('**/admin**');
  // Same browser session (console cookie), but no X-CSRF-TOKEN header: what a forged cross-site request looks like.
  const forged = await page.request.post(`${API}/movies`, { data: { title: 'forged' } });
  expect(forged.status()).toBe(403);
  expect((await forged.json()).reason).toBe('csrf_failed');
  // With the token from the page it passes CSRF and reaches normal validation (400).
  const token = await page.locator('meta[name="csrf-token"]').getAttribute('content');
  const real = await page.request.post(`${API}/movies`, { data: { title: '' }, headers: { 'X-CSRF-TOKEN': token! } });
  expect(real.status()).toBe(400);
  console.log(`  BM3: không token -> ${forged.status()} csrf_failed; có token -> ${real.status()} (validate dữ liệu)`);
});
