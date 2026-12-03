--
-- PostgreSQL database dump
--

\restrict Prw6dAXejG9WxIId9CGYMeyDEuUGvy5V6535WQmyK8Bn0huyXtIPHMipPc12X9O

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: __EFMigrationsHistory; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."__EFMigrationsHistory" (
    "MigrationId" character varying(150) NOT NULL,
    "ProductVersion" character varying(32) NOT NULL
);


--
-- Name: articles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.articles (
    id uuid NOT NULL,
    title text NOT NULL,
    slug text NOT NULL,
    summary text,
    thumbnail_url text,
    content text NOT NULL,
    author_id uuid NOT NULL,
    type text DEFAULT 'news'::text NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    views bigint DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    id uuid NOT NULL,
    actor_id uuid,
    actor_role text,
    action text NOT NULL,
    resource_type text NOT NULL,
    resource_id text,
    booking_id uuid,
    before_json jsonb,
    after_json jsonb,
    ip text,
    user_agent text,
    outcome text DEFAULT 'success'::text NOT NULL,
    error_message text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: batch_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.batch_jobs (
    id uuid NOT NULL,
    job_name text NOT NULL,
    triggered_by text DEFAULT 'cron'::text NOT NULL,
    status text DEFAULT 'running'::text NOT NULL,
    processed_rows integer DEFAULT 0 NOT NULL,
    skipped_rows integer DEFAULT 0 NOT NULL,
    error_message text,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: booking_seats; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.booking_seats (
    id uuid NOT NULL,
    booking_id uuid NOT NULL,
    showtime_seat_id uuid NOT NULL,
    seat_type text NOT NULL,
    price bigint NOT NULL,
    hold_version bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: bookings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bookings (
    id uuid NOT NULL,
    user_id uuid,
    showtime_id uuid NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    status_reason text,
    total_amount bigint DEFAULT 0 NOT NULL,
    discount_code_id uuid,
    discount_amount bigint DEFAULT 0 NOT NULL,
    expires_at timestamp with time zone,
    idempotency_key text,
    payment_id uuid,
    paid_at timestamp with time zone,
    sold_via text DEFAULT 'online'::text NOT NULL,
    customer_name text,
    customer_phone text,
    finalize_attempts integer DEFAULT 0 NOT NULL,
    next_finalize_at timestamp with time zone,
    email_sent_at timestamp with time zone,
    email_attempts integer DEFAULT 0 NOT NULL,
    email_claimed_until timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    collected_at timestamp with time zone
);


--
-- Name: campaign_articles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.campaign_articles (
    campaign_id uuid NOT NULL,
    article_id uuid NOT NULL
);


--
-- Name: campaign_combos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.campaign_combos (
    campaign_id uuid NOT NULL,
    combo_id uuid NOT NULL,
    promo_price integer
);


--
-- Name: campaigns; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.campaigns (
    id uuid NOT NULL,
    name text NOT NULL,
    description text,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    active boolean NOT NULL,
    per_user_limit integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: combo_order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.combo_order_items (
    id uuid NOT NULL,
    combo_order_id uuid NOT NULL,
    combo_id uuid NOT NULL,
    combo_name text NOT NULL,
    quantity integer NOT NULL,
    unit_price bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: combo_orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.combo_orders (
    id uuid NOT NULL,
    user_id uuid,
    booking_id uuid,
    status text DEFAULT 'confirmed'::text NOT NULL,
    total bigint DEFAULT 0 NOT NULL,
    sold_channel text DEFAULT 'online'::text NOT NULL,
    pay_method text,
    customer_name text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: concession_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.concession_items (
    id uuid NOT NULL,
    name text NOT NULL,
    description text,
    price bigint NOT NULL,
    image_url text,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: daily_aggregates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daily_aggregates (
    id uuid NOT NULL,
    report_date date NOT NULL,
    total_revenue bigint DEFAULT 0 NOT NULL,
    tickets_sold integer DEFAULT 0 NOT NULL,
    seats_sold integer DEFAULT 0 NOT NULL,
    capacity integer DEFAULT 0 NOT NULL,
    occupancy_rate numeric NOT NULL,
    breakdown jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: discount_codes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.discount_codes (
    id uuid NOT NULL,
    code text NOT NULL,
    description text,
    kind text NOT NULL,
    value bigint NOT NULL,
    max_discount bigint,
    min_order bigint DEFAULT 0 NOT NULL,
    starts_at timestamp with time zone,
    ends_at timestamp with time zone,
    max_uses integer,
    used_count integer DEFAULT 0 NOT NULL,
    active boolean DEFAULT true NOT NULL,
    campaign_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: discount_redemptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.discount_redemptions (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    discount_code_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: halls; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.halls (
    id uuid NOT NULL,
    name text NOT NULL,
    rows integer NOT NULL,
    seats_per_row integer NOT NULL,
    screen_position text DEFAULT 'front'::text NOT NULL,
    aisle_after_cols jsonb DEFAULT '[]'::jsonb NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: movies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.movies (
    id uuid NOT NULL,
    title text NOT NULL,
    genre text NOT NULL,
    duration integer NOT NULL,
    director text NOT NULL,
    description text,
    poster_url text,
    backdrop_url text,
    trailer_url text,
    cast_members text,
    age_rating text DEFAULT 'P'::text NOT NULL,
    release_date date NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: notification_preferences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notification_preferences (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    booking_reminders boolean DEFAULT true NOT NULL,
    promo_offers boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.password_reset_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token_hash text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id uuid NOT NULL,
    booking_id uuid NOT NULL,
    provider text NOT NULL,
    txn_ref text NOT NULL,
    amount bigint NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    status_reason text,
    redirect_url text,
    provider_txn_id text,
    provider_data jsonb DEFAULT '{}'::jsonb NOT NULL,
    paid_amount bigint,
    paid_at timestamp with time zone,
    refunded_at timestamp with time zone,
    expires_at timestamp with time zone,
    checked_at timestamp with time zone,
    refund_attempts integer DEFAULT 0 NOT NULL,
    next_retry_at timestamp with time zone,
    last_error text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: pricing_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pricing_rules (
    id uuid NOT NULL,
    name text NOT NULL,
    day_of_week smallint,
    start_time time without time zone,
    end_time time without time zone,
    specific_date date,
    adjust_kind text NOT NULL,
    adjust_value integer NOT NULL,
    priority integer DEFAULT 0 NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    family_id uuid NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    revoked_at timestamp with time zone,
    device_id text DEFAULT ''::text NOT NULL,
    user_agent text,
    last_used_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: seat_base_prices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.seat_base_prices (
    seat_type text NOT NULL,
    price integer NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: seats; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.seats (
    id uuid NOT NULL,
    hall_id uuid NOT NULL,
    row_index integer NOT NULL,
    row_label text NOT NULL,
    col_number integer NOT NULL,
    seat_type text DEFAULT 'standard'::text NOT NULL,
    is_gap boolean DEFAULT false NOT NULL,
    col_span smallint DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: showtime_seats; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.showtime_seats (
    id uuid NOT NULL,
    showtime_id uuid NOT NULL,
    seat_id uuid NOT NULL,
    status text DEFAULT 'available'::text NOT NULL,
    held_by uuid,
    held_until timestamp with time zone,
    version bigint DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: showtimes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.showtimes (
    id uuid NOT NULL,
    movie_id uuid NOT NULL,
    hall_id uuid NOT NULL,
    start_at timestamp with time zone NOT NULL,
    end_at timestamp with time zone NOT NULL,
    status text DEFAULT 'open'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: tickets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tickets (
    id uuid NOT NULL,
    booking_id uuid NOT NULL,
    showtime_seat_id uuid NOT NULL,
    price bigint NOT NULL,
    code text NOT NULL,
    status text DEFAULT 'issued'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    email text NOT NULL,
    password text NOT NULL,
    full_name text NOT NULL,
    phone text,
    role text DEFAULT 'customer'::text NOT NULL,
    active boolean DEFAULT true NOT NULL,
    accepted_terms_version integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Data for Name: __EFMigrationsHistory; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."__EFMigrationsHistory" ("MigrationId", "ProductVersion") FROM stdin;
20261016155725_InitialCreate	8.0.4
20261203074958_AddEntityRelationships	8.0.4
20261203080741_RestoreColumnDefaults	8.0.4
20261203081331_SeedSeatBasePrices	8.0.4
\.


--
-- Data for Name: articles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.articles (id, title, slug, summary, thumbnail_url, content, author_id, type, status, views, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_logs (id, actor_id, actor_role, action, resource_type, resource_id, booking_id, before_json, after_json, ip, user_agent, outcome, error_message, created_at) FROM stdin;
\.


--
-- Data for Name: batch_jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.batch_jobs (id, job_name, triggered_by, status, processed_rows, skipped_rows, error_message, started_at, finished_at, created_at) FROM stdin;
aafb4b86-3cc1-4b4d-b9a4-c3d276bb023b	sweepExpiredHolds	cron	success	0	0	\N	2026-12-03 15:43:00.078453+07	2026-12-03 15:43:00.316722+07	2026-12-03 15:43:00.078453+07
86b98a9c-8aa3-40f1-907b-b73299a9b52f	closeDay	cron	success	2	0	\N	2026-12-03 15:43:00.336662+07	2026-12-03 15:43:00.6113+07	2026-12-03 15:43:00.336662+07
3f5ce1a1-f807-4f50-929a-f15275042b63	cleanup	cron	success	0	0	\N	2026-12-03 15:43:00.644295+07	2026-12-03 15:43:00.684137+07	2026-12-03 15:43:00.644295+07
\.


--
-- Data for Name: booking_seats; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.booking_seats (id, booking_id, showtime_seat_id, seat_type, price, hold_version, created_at) FROM stdin;
\.


--
-- Data for Name: bookings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.bookings (id, user_id, showtime_id, status, status_reason, total_amount, discount_code_id, discount_amount, expires_at, idempotency_key, payment_id, paid_at, sold_via, customer_name, customer_phone, finalize_attempts, next_finalize_at, email_sent_at, email_attempts, email_claimed_until, created_at, updated_at, collected_at) FROM stdin;
\.


--
-- Data for Name: campaign_articles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.campaign_articles (campaign_id, article_id) FROM stdin;
\.


--
-- Data for Name: campaign_combos; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.campaign_combos (campaign_id, combo_id, promo_price) FROM stdin;
\.


--
-- Data for Name: campaigns; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.campaigns (id, name, description, starts_at, ends_at, active, per_user_limit, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: combo_order_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.combo_order_items (id, combo_order_id, combo_id, combo_name, quantity, unit_price, created_at) FROM stdin;
\.


--
-- Data for Name: combo_orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.combo_orders (id, user_id, booking_id, status, total, sold_channel, pay_method, customer_name, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: concession_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.concession_items (id, name, description, price, image_url, active, created_at, updated_at, deleted_at) FROM stdin;
30000000-0000-0000-0000-000000000001	Combo 1 - Bap ngot + 1 Coca	Mot bap rang bo vi ngot (60oz) va mot Coca-Cola 32oz.	89000	https://images.unsplash.com/photo-1505686994434-e3cc5abf1330?w=600&q=70&fm=jpg&fit=crop	t	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000002	Combo 2 - Bap ngot + 2 Coca	Mot bap rang bo vi ngot (60oz) va hai Coca-Cola 32oz. Vua doi.	119000	https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=600&q=70&fm=jpg&fit=crop	t	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000003	Combo Gia dinh	Hai bap rang bo (60oz), bon nuoc ngot 32oz va mot khoai tay chien.	219000	https://images.unsplash.com/photo-1585647347483-22b66260dfff?w=600&q=70&fm=jpg&fit=crop	t	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000004	Bap rang bo (60oz)	Mot bap rang bo co lon, chon vi ngot hoac vi pho mai tai quay.	59000	https://images.unsplash.com/photo-1578849278619-e73505e9610f?w=600&q=70&fm=jpg&fit=crop	t	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000005	Coca-Cola 32oz	Mot ly Coca-Cola co lon kem da.	35000	https://images.unsplash.com/photo-1554866585-cd94860890b7?w=600&q=70&fm=jpg&fit=crop	t	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000006	Nuoc suoi Dasani 500ml	Mot chai nuoc suoi 500ml.	20000	https://images.unsplash.com/photo-1523362628745-0c100150b504?w=600&q=70&fm=jpg&fit=crop	t	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000007	Combo Tet (ngung ban)	Combo theo mua, da het thoi gian ban. Giu lai de thu lai khi can.	149000	https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=600&q=70&fm=jpg&fit=crop	f	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
\.


--
-- Data for Name: daily_aggregates; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.daily_aggregates (id, report_date, total_revenue, tickets_sold, seats_sold, capacity, occupancy_rate, breakdown, created_at, updated_at) FROM stdin;
502fd7ed-f4a6-4ab0-a4a3-f7c3bb4a49b9	2026-12-02	0	0	0	0	0	{"showtimes": []}	2026-12-03 15:43:00.498883+07	2026-12-03 15:43:00.498883+07
79673cb0-85a1-4a55-935f-37c12b1bb51f	2026-12-03	0	0	0	376	0	{"showtimes": [{"hall": "Hall 1 (Small)", "movie": "The Dark Horizon", "revenue": 0, "capacity": 60, "start_at": "2026-12-03T09:00:00Z", "checked_in": 0, "seats_sold": 0, "showtime_id": "30000000-0000-0000-0000-000000000001"}, {"hall": "Hall 2 (Medium)", "movie": "Code: Midnight", "revenue": 0, "capacity": 120, "start_at": "2026-12-03T09:30:00Z", "checked_in": 0, "seats_sold": 0, "showtime_id": "30000000-0000-0000-0000-000000000002"}, {"hall": "Hall 3 (Large)", "movie": "Golden Drift", "revenue": 0, "capacity": 196, "start_at": "2026-12-03T10:00:00Z", "checked_in": 0, "seats_sold": 0, "showtime_id": "30000000-0000-0000-0000-000000000003"}]}	2026-12-03 15:43:00.564503+07	2026-12-03 15:43:00.564503+07
\.


--
-- Data for Name: discount_codes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.discount_codes (id, code, description, kind, value, max_discount, min_order, starts_at, ends_at, max_uses, used_count, active, campaign_id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: discount_redemptions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.discount_redemptions (id, user_id, discount_code_id, created_at) FROM stdin;
\.


--
-- Data for Name: halls; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.halls (id, name, rows, seats_per_row, screen_position, aisle_after_cols, active, created_at, updated_at, deleted_at) FROM stdin;
20000000-0000-0000-0000-000000000001	Hall 1 (Small)	6	10	front	[]	t	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
20000000-0000-0000-0000-000000000002	Hall 2 (Medium)	10	12	front	[]	t	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
20000000-0000-0000-0000-000000000003	Hall 3 (Large)	14	14	front	[]	t	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
\.


--
-- Data for Name: movies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.movies (id, title, genre, duration, director, description, poster_url, backdrop_url, trailer_url, cast_members, age_rating, release_date, status, created_at, updated_at, deleted_at) FROM stdin;
10000000-0000-0000-0000-000000000001	The Dark Horizon	Sci-Fi	128	Ava Lane	A crew routes humanity's last colony ship through an uncharted nebula.	https://picsum.photos/seed/dark-horizon/500/750	https://picsum.photos/seed/dark-horizon-bd/1280/720	https://www.youtube.com/watch?v=YoHD9XEInc0	\N	P	2026-01-15	showing	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
10000000-0000-0000-0000-000000000002	Golden Drift	Drama	112	Tian Lu	Two estranged siblings reopen their late father's highland tea farm.	https://picsum.photos/seed/golden-drift/500/750	https://picsum.photos/seed/golden-drift-bd/1280/720	https://www.youtube.com/watch?v=YoHD9XEInc0	\N	P	2026-03-05	showing	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
10000000-0000-0000-0000-000000000003	City of Echoes	Mystery	105	Dan Okafor	A sound engineer uncovers a crime hidden in archival recordings.	https://picsum.photos/seed/city-of-echoes/500/750	https://picsum.photos/seed/city-of-echoes-bd/1280/720	https://www.youtube.com/watch?v=YoHD9XEInc0	\N	P	2026-04-10	showing	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
10000000-0000-0000-0000-000000000004	Last Ticket Home	Romance	98	Yuki Mori	A cancelled flight strands two strangers in the same terminal.	https://picsum.photos/seed/last-ticket-home/500/750	https://picsum.photos/seed/last-ticket-home-bd/1280/720	https://www.youtube.com/watch?v=YoHD9XEInc0	\N	P	2026-05-20	showing	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
10000000-0000-0000-0000-000000000005	Code: Midnight	Action	121	R. Vasquez	A night-shift coder becomes the only witness to a digital heist.	https://picsum.photos/seed/code-midnight/500/750	https://picsum.photos/seed/code-midnight-bd/1280/720	https://www.youtube.com/watch?v=YoHD9XEInc0	\N	P	2026-06-30	showing	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
10000000-0000-0000-0000-000000000006	Silent Frequency	Thriller	115	Nadia Cross	A radio host starts receiving broadcasts from a station that went dark decades ago.	https://picsum.photos/seed/silent-frequency/500/750	https://picsum.photos/seed/silent-frequency-bd/1280/720	https://www.youtube.com/watch?v=YoHD9XEInc0	\N	P	2026-11-01	coming_soon	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
10000000-0000-0000-0000-000000000007	Paper Lanterns	Family	100	Minh Tran	A grandmother teaches her grandchildren the lantern-making craft of a fading village.	https://picsum.photos/seed/paper-lanterns/500/750	https://picsum.photos/seed/paper-lanterns-bd/1280/720	https://www.youtube.com/watch?v=YoHD9XEInc0	\N	P	2026-12-20	coming_soon	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
\.


--
-- Data for Name: notification_preferences; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notification_preferences (id, user_id, booking_reminders, promo_offers, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.password_reset_tokens (id, user_id, token_hash, expires_at, used_at, created_at) FROM stdin;
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, booking_id, provider, txn_ref, amount, status, status_reason, redirect_url, provider_txn_id, provider_data, paid_amount, paid_at, refunded_at, expires_at, checked_at, refund_attempts, next_retry_at, last_error, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: pricing_rules; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pricing_rules (id, name, day_of_week, start_time, end_time, specific_date, adjust_kind, adjust_value, priority, active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.refresh_tokens (id, user_id, family_id, expires_at, used_at, revoked_at, device_id, user_agent, last_used_at, created_at) FROM stdin;
\.


--
-- Data for Name: seat_base_prices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.seat_base_prices (seat_type, price, updated_at) FROM stdin;
standard	70000	2026-12-03 15:42:29.517694+07
vip	100000	2026-12-03 15:42:29.517694+07
couple	160000	2026-12-03 15:42:29.517694+07
recliner	130000	2026-12-03 15:42:29.517694+07
\.


--
-- Data for Name: seats; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.seats (id, hall_id, row_index, row_label, col_number, seat_type, is_gap, col_span, created_at, updated_at) FROM stdin;
1dfd3eff-be13-4f70-8c7a-cd1af27c8037	20000000-0000-0000-0000-000000000001	1	A	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ff67c8a1-76aa-4687-a007-7003f76fd144	20000000-0000-0000-0000-000000000001	1	A	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b733dab-8a0e-4f6d-9ba0-e0bae6a6553d	20000000-0000-0000-0000-000000000001	1	A	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fdea5024-311e-40dc-88e6-8bccbc8ae6af	20000000-0000-0000-0000-000000000001	1	A	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
90927dc1-64f8-41b7-b877-7211298092c4	20000000-0000-0000-0000-000000000001	1	A	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4606b3d2-030c-4810-805c-379d148240a4	20000000-0000-0000-0000-000000000001	1	A	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
38a850ea-80b6-4fe9-b888-1ac37a8ac5db	20000000-0000-0000-0000-000000000001	1	A	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b26e89d5-1001-438d-adc0-d7a97b86305c	20000000-0000-0000-0000-000000000001	1	A	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ac83c6cf-3220-406f-99a6-92dd9f648514	20000000-0000-0000-0000-000000000001	1	A	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0b83b662-b65f-44e9-9eba-64538e665a5a	20000000-0000-0000-0000-000000000001	1	A	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50808d4f-7933-49d2-9e83-ed524328a8c2	20000000-0000-0000-0000-000000000001	2	B	1	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7ca350f1-7ac3-4474-9470-a277dffc47ec	20000000-0000-0000-0000-000000000001	2	B	2	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e6cd84fc-4a57-4cc5-9394-50e22d01c959	20000000-0000-0000-0000-000000000001	2	B	3	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2aac81c1-727c-4245-ad00-10892e43045d	20000000-0000-0000-0000-000000000001	2	B	4	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5d7f4915-a05b-467b-9ac2-fe71738ab66c	20000000-0000-0000-0000-000000000001	2	B	5	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8f195f1f-b117-4619-b969-bb1dcd51be5b	20000000-0000-0000-0000-000000000001	2	B	6	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fdfa1ae4-257d-489e-94e0-0ebbed596df7	20000000-0000-0000-0000-000000000001	2	B	7	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
84440902-fb3f-43e9-a2c6-a49745ff0eff	20000000-0000-0000-0000-000000000001	2	B	8	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d809d2a-b4b9-4982-bc74-d26958953cb1	20000000-0000-0000-0000-000000000001	2	B	9	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1e6e632b-58bf-475f-8b13-9d4ea841543b	20000000-0000-0000-0000-000000000001	2	B	10	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50d875cc-0766-42de-aa79-8cc49d22bc77	20000000-0000-0000-0000-000000000001	3	C	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80b00bee-9a22-4ffd-82ca-36f903f2d6c1	20000000-0000-0000-0000-000000000001	3	C	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f58d2ce1-544f-43ac-9286-fb85253f3973	20000000-0000-0000-0000-000000000001	3	C	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
daea3f3d-fefe-49b9-94a4-87892f0b95f5	20000000-0000-0000-0000-000000000001	3	C	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef9d1cff-2aac-4fd5-a6a0-62b13d074cd8	20000000-0000-0000-0000-000000000001	3	C	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f7844d48-1909-4ef5-baea-a7adcc3286a4	20000000-0000-0000-0000-000000000001	3	C	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f733b8eb-eabf-4ba8-ac4e-fa1f907dffa1	20000000-0000-0000-0000-000000000001	3	C	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e21ee367-dacf-4f9e-987c-4a81de5abd07	20000000-0000-0000-0000-000000000001	3	C	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e0abf01-9dd4-4284-82ac-ac8b3c865739	20000000-0000-0000-0000-000000000001	3	C	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a338ba85-97d4-4adb-8c31-584846a04bbe	20000000-0000-0000-0000-000000000001	3	C	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
302e3d9a-4da7-4805-91ab-c919ba836b5c	20000000-0000-0000-0000-000000000001	4	D	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
be0f8965-792f-4475-bde7-aca5be60dc5c	20000000-0000-0000-0000-000000000001	4	D	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5537f669-2960-49e6-bd0a-58cec5f5c438	20000000-0000-0000-0000-000000000001	4	D	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7cce18d-0050-4469-b382-2b497a07f17a	20000000-0000-0000-0000-000000000001	4	D	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d90635c8-184d-41f6-b36f-e14f3c4482e6	20000000-0000-0000-0000-000000000001	4	D	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bef2652d-b676-4107-99ed-890b6ba4dbd3	20000000-0000-0000-0000-000000000001	4	D	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
58640232-ffb2-4951-bdbb-0a20c44a1153	20000000-0000-0000-0000-000000000001	4	D	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8b19a79-2098-4933-b80c-99d96fed6200	20000000-0000-0000-0000-000000000001	4	D	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4148ca13-91ce-4603-b583-224c2db140b2	20000000-0000-0000-0000-000000000001	4	D	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aca2624a-d8b6-4ad5-b04e-d99b776d237f	20000000-0000-0000-0000-000000000001	4	D	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
47ea2e78-da0f-4c4d-8604-686734c1cdc9	20000000-0000-0000-0000-000000000001	5	E	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9c1137c8-afae-4589-8699-e9b548f58960	20000000-0000-0000-0000-000000000001	5	E	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
195b701b-a3f6-4c34-ab79-6fb600d7f845	20000000-0000-0000-0000-000000000001	5	E	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d1b0fbd-c91c-40bb-9fb7-8ac0ac3bc22d	20000000-0000-0000-0000-000000000001	5	E	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
92256e03-b3af-4554-aaec-1c3c234481e1	20000000-0000-0000-0000-000000000001	5	E	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4b1a0e53-39be-4a85-bc03-35bc6fd74449	20000000-0000-0000-0000-000000000001	5	E	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5d6efb90-cc5b-4dfa-9a1a-3119287d79b4	20000000-0000-0000-0000-000000000001	5	E	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
66e70aae-bd49-4f1e-80a9-081c5c55a845	20000000-0000-0000-0000-000000000001	5	E	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5a53418c-777a-4cf5-be1a-9a31979f37ea	20000000-0000-0000-0000-000000000001	5	E	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
782c1d4b-3534-45af-8d88-b0e70f1e0c10	20000000-0000-0000-0000-000000000001	5	E	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
02ae9f7c-5022-4b93-8c06-3d72ce00e69d	20000000-0000-0000-0000-000000000001	6	F	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
31f9da8d-d722-435c-8a74-a3f017d06124	20000000-0000-0000-0000-000000000001	6	F	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b82c6b1f-bec5-44a5-a6d7-ec7dd623d291	20000000-0000-0000-0000-000000000001	6	F	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
218cb2fb-1ae0-47ac-b1c1-edf425174fd5	20000000-0000-0000-0000-000000000001	6	F	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d607755-dcf2-440e-9c15-66b7dd65ceea	20000000-0000-0000-0000-000000000001	6	F	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
92a35c95-ff26-442e-a13b-3f22818c1229	20000000-0000-0000-0000-000000000001	6	F	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a18a55ae-a517-462e-ae7e-e5ace2cea465	20000000-0000-0000-0000-000000000001	6	F	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
70b14609-966e-4554-b7ea-55752a7c3868	20000000-0000-0000-0000-000000000001	6	F	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
18123067-11a2-4dfe-bb7c-b351f5f0c624	20000000-0000-0000-0000-000000000001	6	F	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e360eb45-6c93-4e40-a24a-f86ab50cb39f	20000000-0000-0000-0000-000000000001	6	F	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3ffcc179-ff24-45cd-a4bc-991d2f1287e4	20000000-0000-0000-0000-000000000002	1	A	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e53437a4-e7ef-411d-8251-43f489f575a4	20000000-0000-0000-0000-000000000002	1	A	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6bb3c7e5-28ce-47bd-ba7d-3370090cefd5	20000000-0000-0000-0000-000000000002	1	A	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c195fc84-20e1-45a4-bf68-def616d0207f	20000000-0000-0000-0000-000000000002	1	A	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8ce54a11-1755-4f39-8ca7-04f83bd84265	20000000-0000-0000-0000-000000000002	1	A	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9c5c817e-a04b-48eb-ae17-1e308c68a14d	20000000-0000-0000-0000-000000000002	1	A	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
af4ad231-7cca-4d61-a235-17ad9894ad02	20000000-0000-0000-0000-000000000002	1	A	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
95068381-4e19-4c10-b3c5-233e22b4f7d9	20000000-0000-0000-0000-000000000002	1	A	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b2e04fe8-478c-4879-ade1-6dab6cfac790	20000000-0000-0000-0000-000000000002	1	A	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4be69cb8-b634-4e2f-b9a4-e1e9ae6cd95a	20000000-0000-0000-0000-000000000002	1	A	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
138d4d06-8ae9-45f6-8226-8b417572ea93	20000000-0000-0000-0000-000000000002	1	A	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1803b8b8-82f6-4b97-a5e4-b0ce437f365a	20000000-0000-0000-0000-000000000002	1	A	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b4b2b075-c9e2-4074-ba96-ba9c7f3638a8	20000000-0000-0000-0000-000000000002	2	B	1	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
20ae9a9f-ee42-436a-934b-8516149729ae	20000000-0000-0000-0000-000000000002	2	B	2	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
34e14855-d5c4-4162-a644-10efa0132ff0	20000000-0000-0000-0000-000000000002	2	B	3	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1c94e78-140c-457b-bef5-9fd6df2a8753	20000000-0000-0000-0000-000000000002	2	B	4	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9b5c47dd-7f70-4e94-a581-b4306f5f862f	20000000-0000-0000-0000-000000000002	2	B	5	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d3909da0-aa9c-4868-937d-949f42252fd7	20000000-0000-0000-0000-000000000002	2	B	6	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
adb8a4b8-3481-4cac-b773-2a5a3308771a	20000000-0000-0000-0000-000000000002	2	B	7	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f2ef6483-83df-4025-b90d-eba8d8b175d1	20000000-0000-0000-0000-000000000002	2	B	8	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
920c5bf6-b5bd-4f97-bb9e-7a0ee3e57694	20000000-0000-0000-0000-000000000002	2	B	9	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f9d7ac36-ecc9-4d15-bf72-e1efa7922817	20000000-0000-0000-0000-000000000002	2	B	10	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
90855f40-4011-4dff-a46c-381abe12274d	20000000-0000-0000-0000-000000000002	2	B	11	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
119fc8a9-492d-47ce-977a-8979c9599d26	20000000-0000-0000-0000-000000000002	2	B	12	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
46e3ba0b-a4a0-486e-8dfe-66c59ed542be	20000000-0000-0000-0000-000000000002	3	C	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
34313ddb-d69e-4798-9ecb-9b76d08bc839	20000000-0000-0000-0000-000000000002	3	C	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
53c08293-db4f-47b8-a449-ffaff73dca6e	20000000-0000-0000-0000-000000000002	3	C	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de901f20-c347-4102-9647-d8e025c2e4bf	20000000-0000-0000-0000-000000000002	3	C	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
85d45489-bdb7-4b98-858f-1b1a049379e3	20000000-0000-0000-0000-000000000002	3	C	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
251bdfe8-e55d-4a2c-b6e3-ec55ce134102	20000000-0000-0000-0000-000000000002	3	C	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7c9dd17e-ad76-4fee-8847-d8d6b205ce57	20000000-0000-0000-0000-000000000002	3	C	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
28f7dbf7-1fbc-4805-b28a-0926d9ac3a9b	20000000-0000-0000-0000-000000000002	3	C	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6f8dd6ff-de08-4ae2-8aa5-df69c410d678	20000000-0000-0000-0000-000000000002	3	C	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
258fae16-20fe-49d9-a5ff-a53efe6e1320	20000000-0000-0000-0000-000000000002	3	C	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
234a9613-4ebb-4c4d-9905-8a163a1597e8	20000000-0000-0000-0000-000000000002	3	C	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6c245f9f-c548-469c-9dca-6aaec5b19434	20000000-0000-0000-0000-000000000002	3	C	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a2116e8f-ac8a-43b2-92bd-05d0cbe89ef0	20000000-0000-0000-0000-000000000002	4	D	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5f7c6f67-7dd8-489b-b647-88c68792f34e	20000000-0000-0000-0000-000000000002	4	D	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6bb95167-2364-4716-bb61-edc96db90e07	20000000-0000-0000-0000-000000000002	4	D	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
97b9c609-a6ad-44f3-8125-9c0487e130a9	20000000-0000-0000-0000-000000000002	4	D	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
24b61867-da10-402e-aa82-926241060272	20000000-0000-0000-0000-000000000002	4	D	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4553590-4fba-4702-bb4b-8db6d67171bf	20000000-0000-0000-0000-000000000002	4	D	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2a98a290-8f2a-467c-85e5-8b656afd87a9	20000000-0000-0000-0000-000000000002	4	D	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ec3bd3e-1088-49b3-b4ba-04dea087d54d	20000000-0000-0000-0000-000000000002	4	D	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
99c73884-aa5b-4f56-b953-a00d96c2b83b	20000000-0000-0000-0000-000000000002	4	D	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ca6eafbe-c342-45a3-8fef-40ba38fd537c	20000000-0000-0000-0000-000000000002	4	D	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2db619fb-2b25-4148-9ae0-8c3d2af4996c	20000000-0000-0000-0000-000000000002	4	D	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d9235e38-3843-4046-aec2-9e913e1831cd	20000000-0000-0000-0000-000000000002	4	D	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4e6f4c7f-6cae-420c-9744-97c649dcda23	20000000-0000-0000-0000-000000000002	5	E	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08803c3d-9b76-46bd-9649-760146da03ea	20000000-0000-0000-0000-000000000002	5	E	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
474ccf83-322e-46d9-a515-5e9e84fc9140	20000000-0000-0000-0000-000000000002	5	E	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6c20cfe5-e445-492e-ba9a-6334288bceb2	20000000-0000-0000-0000-000000000002	5	E	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
03e9a9a6-60ef-467b-b7e0-ae9f781ad9ef	20000000-0000-0000-0000-000000000002	5	E	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a196ebf-86b3-4d80-b83c-f2c8897767f5	20000000-0000-0000-0000-000000000002	5	E	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a1cf2b3-2b9a-4384-ae5d-5f417f019978	20000000-0000-0000-0000-000000000002	5	E	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fb4b6aba-4790-4ce9-945c-5f6f1874518c	20000000-0000-0000-0000-000000000002	5	E	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a067aa3a-26c2-4e1f-8828-22f50168f2c1	20000000-0000-0000-0000-000000000002	5	E	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0afc5593-2baa-409a-a7ad-5bf85acff13e	20000000-0000-0000-0000-000000000002	5	E	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a6de538-26cf-417b-8d86-088d6f81573c	20000000-0000-0000-0000-000000000002	5	E	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
02d1d341-7a91-4e9e-b0b1-0898544bc7be	20000000-0000-0000-0000-000000000002	5	E	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ba000ce1-4863-4d16-bf44-43bbcb021580	20000000-0000-0000-0000-000000000002	6	F	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d259f00b-65df-46a1-bcce-71dfe151001f	20000000-0000-0000-0000-000000000002	6	F	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bedd6bce-33ff-4238-aebf-2dbe36b08e42	20000000-0000-0000-0000-000000000002	6	F	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
295c4e3e-bf8e-4ccd-b574-14aaf193dded	20000000-0000-0000-0000-000000000002	6	F	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80d540ed-13a2-44e0-98b4-6260fc742d5a	20000000-0000-0000-0000-000000000002	6	F	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4fae621f-7946-4f34-8bc7-221584dc08f1	20000000-0000-0000-0000-000000000002	6	F	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5194c8d1-8638-4eb9-a8b4-b9dd2db366d8	20000000-0000-0000-0000-000000000002	6	F	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8756e7f9-db2e-4596-bc2b-2ee8319f7558	20000000-0000-0000-0000-000000000002	6	F	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
343314b0-2992-4232-99ad-2a03c7e41fb9	20000000-0000-0000-0000-000000000002	6	F	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5de9fc4b-2cd8-4be0-ab83-3779d913771e	20000000-0000-0000-0000-000000000002	6	F	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d3ce67fb-3f88-4d44-b7cd-92cb932824f5	20000000-0000-0000-0000-000000000002	6	F	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3f8dce1e-841e-4640-9014-5901fc3e6f01	20000000-0000-0000-0000-000000000002	6	F	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec2c1424-a3e5-457f-9ca9-4fb22bf8bc44	20000000-0000-0000-0000-000000000002	7	G	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
485b2453-9f21-42d5-9f78-fb949bc872cf	20000000-0000-0000-0000-000000000002	7	G	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
262694cc-b22c-435b-bc52-b444fca67950	20000000-0000-0000-0000-000000000002	7	G	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
04a59630-6ca9-4058-979c-2bfc3b4471f9	20000000-0000-0000-0000-000000000002	7	G	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8ce8e295-b850-449e-887e-7fd80655058e	20000000-0000-0000-0000-000000000002	7	G	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
922244c4-34b0-4e79-badf-b6e8bb8a3316	20000000-0000-0000-0000-000000000002	7	G	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
161037cb-d471-433f-8c1c-c19314a812ef	20000000-0000-0000-0000-000000000002	7	G	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a172dfa-faea-4f00-9128-26e157f56e07	20000000-0000-0000-0000-000000000002	7	G	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bd1a5b81-9779-4890-b9b1-44c432675a47	20000000-0000-0000-0000-000000000002	7	G	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
27379736-55af-4d05-b9ff-2b8ff67dfa84	20000000-0000-0000-0000-000000000002	7	G	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bcd101fa-37c8-4ba7-94c8-c511fa31b56c	20000000-0000-0000-0000-000000000002	7	G	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d074cf71-7e9d-48cf-87c7-07eb28e9e124	20000000-0000-0000-0000-000000000002	7	G	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b1e8c126-2c03-46aa-900c-9794ea153d6c	20000000-0000-0000-0000-000000000002	8	H	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bcf7b7de-ce16-4342-93d8-58c5068beeaf	20000000-0000-0000-0000-000000000002	8	H	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f5315472-ecff-4c38-bd94-51f971af0398	20000000-0000-0000-0000-000000000002	8	H	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bee811b4-ad9c-410f-8fe7-10aac5b6c27f	20000000-0000-0000-0000-000000000002	8	H	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c005fd5b-06d8-40f9-8428-dfcec60cb279	20000000-0000-0000-0000-000000000002	8	H	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8183fb8b-bed0-4721-86c6-23abc366fd28	20000000-0000-0000-0000-000000000002	8	H	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
82cab270-4fe2-4600-848f-baf8e1a34485	20000000-0000-0000-0000-000000000002	8	H	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d401b2ec-ba3d-46fb-b56d-e06f41683b0b	20000000-0000-0000-0000-000000000002	8	H	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc793451-4f37-48fe-93df-b8ab20324a34	20000000-0000-0000-0000-000000000002	8	H	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3b2769c3-1576-4363-b248-1b87088226fb	20000000-0000-0000-0000-000000000002	8	H	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1dbd4c7d-fa41-4a29-af19-08de245b5340	20000000-0000-0000-0000-000000000002	8	H	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fd4f04fe-a712-4cb7-9182-c88d40263918	20000000-0000-0000-0000-000000000002	8	H	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fe7993cc-a476-4fb0-b505-aabdc7e627f8	20000000-0000-0000-0000-000000000002	9	I	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c2dbe9ad-d0b7-4b09-9764-c3ecb3e6fa61	20000000-0000-0000-0000-000000000002	9	I	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee48c1f2-80b7-4c11-953d-cf4753e461bd	20000000-0000-0000-0000-000000000002	9	I	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5fbee42f-2267-4e03-a882-afaa6ebb4f76	20000000-0000-0000-0000-000000000002	9	I	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3e6a929f-2b28-4172-83d4-848ab739714c	20000000-0000-0000-0000-000000000002	9	I	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d88b9031-3b98-4703-89c5-31cdffdc2ec9	20000000-0000-0000-0000-000000000002	9	I	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
27fb4d51-5e1a-43d8-8a7b-af9b561646cd	20000000-0000-0000-0000-000000000002	9	I	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a85a7bd-a510-4c20-ab6c-a3adab937683	20000000-0000-0000-0000-000000000002	9	I	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
da8c2758-f868-4a73-8cb1-855ec1fd5581	20000000-0000-0000-0000-000000000002	9	I	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8a9a82aa-c515-4a65-8ace-a2109199c688	20000000-0000-0000-0000-000000000002	9	I	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc0e8fd3-97e3-421b-9203-4ecc2b549b03	20000000-0000-0000-0000-000000000002	9	I	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7c2d145-094d-4a91-9608-ca2c6be4bc3d	20000000-0000-0000-0000-000000000002	9	I	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
47c36e1c-6a00-4ec1-988a-155e23d8d15c	20000000-0000-0000-0000-000000000002	10	J	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8ca4ed15-430d-43d9-a8fc-b66b5c63c640	20000000-0000-0000-0000-000000000002	10	J	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
320d14f5-b1ca-4924-aa66-f8a0cc32b617	20000000-0000-0000-0000-000000000002	10	J	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
01add805-8a8e-4b63-95ca-061ccbf48322	20000000-0000-0000-0000-000000000002	10	J	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8a7f128d-ca02-4840-b654-d545c92aaa2f	20000000-0000-0000-0000-000000000002	10	J	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d28d6af1-7f66-43bd-a869-2d7d7bad33cb	20000000-0000-0000-0000-000000000002	10	J	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
45a7ed8a-af67-4503-b50b-c3cc43674a2a	20000000-0000-0000-0000-000000000002	10	J	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1410e2d-684d-41e5-bef2-e7ecc945fc86	20000000-0000-0000-0000-000000000002	10	J	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef5eb0b6-41fe-4335-8644-6105ee32f33b	20000000-0000-0000-0000-000000000002	10	J	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ee23e40-97ef-4b59-bc4a-84eb60968fde	20000000-0000-0000-0000-000000000002	10	J	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c882f3ea-b797-4225-ac87-6d49da6ece5f	20000000-0000-0000-0000-000000000002	10	J	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e4e17e88-b255-42cd-b3e2-a48866298df5	20000000-0000-0000-0000-000000000002	10	J	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f52add5b-57a5-4e73-8216-3729d3322315	20000000-0000-0000-0000-000000000003	1	A	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
babe9ea2-3ee3-4a61-81d7-7259079b441f	20000000-0000-0000-0000-000000000003	1	A	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fd947925-54e8-4dd6-acba-20d2e7dfa067	20000000-0000-0000-0000-000000000003	1	A	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a64e461f-7237-4074-9eee-b68ba7cb82ee	20000000-0000-0000-0000-000000000003	1	A	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f17718f9-5716-44f0-87dc-ad037c68f166	20000000-0000-0000-0000-000000000003	1	A	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e48d461f-ddef-4a17-bd93-466de7caed23	20000000-0000-0000-0000-000000000003	1	A	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
68103054-3055-4297-9cfb-ebe7b5099d8f	20000000-0000-0000-0000-000000000003	1	A	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
070900e4-7f56-4a11-a3d3-ca7c67b7a96c	20000000-0000-0000-0000-000000000003	1	A	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3612a7f5-a4b1-4f70-8834-33698557471c	20000000-0000-0000-0000-000000000003	1	A	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
68bba9a3-b542-4a30-8aba-1e37be020ecf	20000000-0000-0000-0000-000000000003	1	A	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bea1330d-6bab-4841-a6e4-9397ce7d5110	20000000-0000-0000-0000-000000000003	1	A	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7edaeb8a-3436-4ef4-a13c-29e8826c140a	20000000-0000-0000-0000-000000000003	1	A	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ea925bae-201c-4f4c-899e-32ccaa1106b3	20000000-0000-0000-0000-000000000003	1	A	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5cac084c-73a9-4bd2-8237-64b0132327e5	20000000-0000-0000-0000-000000000003	1	A	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d7265537-b064-4b06-960d-70daae9182e1	20000000-0000-0000-0000-000000000003	2	B	1	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
634a066c-42bf-415c-977a-82376cfb11ba	20000000-0000-0000-0000-000000000003	2	B	2	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
456134a1-fa6e-4e2f-8d0e-a09797091ba8	20000000-0000-0000-0000-000000000003	2	B	3	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7551f6b1-f9fb-4c4b-9088-d3d7cad5c272	20000000-0000-0000-0000-000000000003	2	B	4	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec93c974-86ec-432b-91ab-82d32d41f87e	20000000-0000-0000-0000-000000000003	2	B	5	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1843e3d7-72eb-4071-97f3-fc728f613433	20000000-0000-0000-0000-000000000003	2	B	6	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e9883f4-fef9-4801-aaeb-9847c127a70e	20000000-0000-0000-0000-000000000003	2	B	7	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de1baec3-a343-4cdc-8367-d8d6dbaa78eb	20000000-0000-0000-0000-000000000003	2	B	8	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
feaebaf0-d05e-443b-9862-aa6143714411	20000000-0000-0000-0000-000000000003	2	B	9	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b9ec1f9e-af93-425f-837a-40949cf77b70	20000000-0000-0000-0000-000000000003	2	B	10	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
600a4c18-4a87-4040-8fa0-1f9b3d2fcb62	20000000-0000-0000-0000-000000000003	2	B	11	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d82b57d6-7c41-4518-9e7d-7230979936ce	20000000-0000-0000-0000-000000000003	2	B	12	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5fe88897-2f3d-4ef4-a478-f5054c3e2d7b	20000000-0000-0000-0000-000000000003	2	B	13	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4343711d-adf5-49d4-a227-7ef966e02423	20000000-0000-0000-0000-000000000003	2	B	14	vip	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
632955da-9cd5-4d0f-bcd1-f6e4096787f1	20000000-0000-0000-0000-000000000003	3	C	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0309b085-7150-4fdb-9de7-ad4cd26748d3	20000000-0000-0000-0000-000000000003	3	C	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d4df240-a256-4609-b816-4828510605ca	20000000-0000-0000-0000-000000000003	3	C	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a11a5cec-67a6-4cc8-b558-b79b572b6cef	20000000-0000-0000-0000-000000000003	3	C	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7500fd86-5c31-42da-950d-8d1e93930d48	20000000-0000-0000-0000-000000000003	3	C	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6e726600-4a51-4bdb-9e4f-e3be763a195d	20000000-0000-0000-0000-000000000003	3	C	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
11a0861a-7699-4845-a42c-3b1367ee6a10	20000000-0000-0000-0000-000000000003	3	C	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c86536fc-1ff4-4ea8-880c-b10005328721	20000000-0000-0000-0000-000000000003	3	C	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7ce9a3e-14a2-43f8-a9cf-d5104d1c03e0	20000000-0000-0000-0000-000000000003	3	C	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3e204619-4af6-483e-abcc-43b97b42becd	20000000-0000-0000-0000-000000000003	3	C	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
abe24d30-8fef-40af-91b9-4bd5b376870a	20000000-0000-0000-0000-000000000003	3	C	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cb041012-bf12-4fc5-9b99-c35cb36130e4	20000000-0000-0000-0000-000000000003	3	C	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
743f330d-5d55-4882-9830-0eef26ddc6ee	20000000-0000-0000-0000-000000000003	3	C	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
55aa870e-0553-4357-825b-5698faaaaf8c	20000000-0000-0000-0000-000000000003	3	C	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
858b4d04-ef7d-423d-8497-a2ec0dfd8442	20000000-0000-0000-0000-000000000003	4	D	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a8e2895d-258b-4254-a10e-831fe2e714ee	20000000-0000-0000-0000-000000000003	4	D	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
000624b9-a3a7-4443-a28d-42b2444b00f5	20000000-0000-0000-0000-000000000003	4	D	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
45bcebe4-a08b-4d6b-8eb0-ed691406a2f8	20000000-0000-0000-0000-000000000003	4	D	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6d08aad8-3704-4a0e-be38-0e38078235cf	20000000-0000-0000-0000-000000000003	4	D	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a8032821-088b-4314-8459-612f42c1f487	20000000-0000-0000-0000-000000000003	4	D	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c3174d70-183c-4fcb-99d9-1bfcfe8c5ecf	20000000-0000-0000-0000-000000000003	4	D	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4d4f04fb-90f9-4275-88c3-ac7e766fe97f	20000000-0000-0000-0000-000000000003	4	D	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
527a65aa-ce07-4aee-a46d-ad0f74866d6d	20000000-0000-0000-0000-000000000003	4	D	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6aee0a3c-a1dd-44df-be43-95f7b5c47ace	20000000-0000-0000-0000-000000000003	4	D	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc978377-e26b-479d-a949-1ff2d548523e	20000000-0000-0000-0000-000000000003	4	D	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7166f4b6-24a0-4e0b-92db-f25f3438e3ef	20000000-0000-0000-0000-000000000003	4	D	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
962bd56e-d8ff-41aa-9c46-a5316af59693	20000000-0000-0000-0000-000000000003	4	D	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
85b37984-47a5-471c-bf9e-0408075180e7	20000000-0000-0000-0000-000000000003	4	D	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
42937b54-635f-4581-8029-5ed0bb16ec44	20000000-0000-0000-0000-000000000003	5	E	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dbefc636-5eaa-4161-a097-c619ddac3a86	20000000-0000-0000-0000-000000000003	5	E	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f62030aa-6e84-4b31-b086-30a0b7c4eb6b	20000000-0000-0000-0000-000000000003	5	E	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5227df64-0d80-417b-9ebc-c14c0c04d128	20000000-0000-0000-0000-000000000003	5	E	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
20ab1b8f-674a-485a-8590-73e7d5ae292b	20000000-0000-0000-0000-000000000003	5	E	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
38787e85-eb8a-425e-b1b5-a5ade5c01bd3	20000000-0000-0000-0000-000000000003	5	E	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
91f5a6d3-19ca-43cf-b7ba-8e14965abb1c	20000000-0000-0000-0000-000000000003	5	E	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
05acdd4f-5c80-471f-a34c-07bd5e02d0d8	20000000-0000-0000-0000-000000000003	5	E	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
025d9732-7986-4d78-846f-76be8c90d0b3	20000000-0000-0000-0000-000000000003	5	E	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
14466e5f-3545-4b45-8be9-f26579da79ed	20000000-0000-0000-0000-000000000003	5	E	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
40b70920-5584-4eb4-b0b9-50119e922276	20000000-0000-0000-0000-000000000003	5	E	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e6de2b73-7e9a-4d2d-b9da-8de2f3cd5e33	20000000-0000-0000-0000-000000000003	5	E	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1a551a81-b67d-4b22-826d-19b2e6bf2810	20000000-0000-0000-0000-000000000003	5	E	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d494f6d5-d19f-4d8e-9266-3e5d4d67f828	20000000-0000-0000-0000-000000000003	5	E	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5bf1c10a-60b0-48f6-a37a-681acf92e2a1	20000000-0000-0000-0000-000000000003	6	F	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a414f562-2b3b-445a-b0fc-afea7d7cbfcc	20000000-0000-0000-0000-000000000003	6	F	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0aa4022a-1732-4330-897b-53453b75e115	20000000-0000-0000-0000-000000000003	6	F	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae8e38e4-2f9a-4d41-ad7a-5ad643adeb6d	20000000-0000-0000-0000-000000000003	6	F	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0ca94e61-7f33-496a-a49f-fa184ff7d1b3	20000000-0000-0000-0000-000000000003	6	F	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
93dcca17-ffa9-4284-8e39-e3fa24c291d0	20000000-0000-0000-0000-000000000003	6	F	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
68231644-ad44-4aad-bd85-f0d480778e43	20000000-0000-0000-0000-000000000003	6	F	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5697928c-b0fb-4e50-b13e-b20e97ccb19e	20000000-0000-0000-0000-000000000003	6	F	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae99d29a-8674-4d6a-939b-48917ec20165	20000000-0000-0000-0000-000000000003	6	F	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
71ac72a3-b543-4caa-b218-bf8de4d7df91	20000000-0000-0000-0000-000000000003	6	F	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b593be1b-8a46-4f14-860f-b4ce7517c027	20000000-0000-0000-0000-000000000003	6	F	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e17e8dd5-44f0-410e-b016-45a038847a8d	20000000-0000-0000-0000-000000000003	6	F	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86ff66f1-d058-4002-bfe4-21d679c46e05	20000000-0000-0000-0000-000000000003	6	F	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
047d7341-7b43-4ba1-bc88-fadc3b329e52	20000000-0000-0000-0000-000000000003	6	F	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd27e8f1-921b-4dab-838b-0ddc201f9127	20000000-0000-0000-0000-000000000003	7	G	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5f9d8bac-21c6-4473-84bc-2d2d0f6536f8	20000000-0000-0000-0000-000000000003	7	G	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
04df5331-112d-4d6c-9a56-7275aee8ab64	20000000-0000-0000-0000-000000000003	7	G	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
129cb3fb-2386-43a4-b74a-2c81c400ef43	20000000-0000-0000-0000-000000000003	7	G	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5f6cd5f-cecc-46f3-bb4a-659c20974b27	20000000-0000-0000-0000-000000000003	7	G	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
74b84b1b-81a3-44be-9c41-2b180cdc6642	20000000-0000-0000-0000-000000000003	7	G	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
51529f89-5613-4592-8a09-ee4bf902eb0f	20000000-0000-0000-0000-000000000003	7	G	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c0994526-32f7-40bd-a0b7-1a7c67420b82	20000000-0000-0000-0000-000000000003	7	G	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b8b760c4-6e5b-45d7-9845-c015dfcc489a	20000000-0000-0000-0000-000000000003	7	G	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ac3d3f5c-5153-4dc8-8840-035bba54c16b	20000000-0000-0000-0000-000000000003	7	G	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7ed746b0-3759-4264-b503-c932dd6d33f1	20000000-0000-0000-0000-000000000003	7	G	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
54873e28-fa11-49b5-8fc4-3f2d30f5df84	20000000-0000-0000-0000-000000000003	7	G	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c60a119-5c80-4e0a-b6c0-c0a8d339a9d5	20000000-0000-0000-0000-000000000003	7	G	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
47187efc-a9e1-4ada-bf93-8b524f3e1f57	20000000-0000-0000-0000-000000000003	7	G	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2664f781-a30c-4b6b-9aae-3793341e55ec	20000000-0000-0000-0000-000000000003	8	H	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ffac4eb6-849b-4324-b14c-f6687f23729c	20000000-0000-0000-0000-000000000003	8	H	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a43b4c8a-3fa9-4961-83e4-b0e9c7d62e90	20000000-0000-0000-0000-000000000003	8	H	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b2e3a40d-742e-4d61-9cb3-efc5f73b3c35	20000000-0000-0000-0000-000000000003	8	H	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a8d6c4c6-81a2-40fa-8752-07e79509a77c	20000000-0000-0000-0000-000000000003	8	H	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
adf62f84-c00d-4dcf-9b8b-e63331afcbe3	20000000-0000-0000-0000-000000000003	8	H	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a1373e81-05e6-42c9-a760-a0bfb9587b9f	20000000-0000-0000-0000-000000000003	8	H	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9b93d58b-d85c-428a-a2b1-58b0354a9dc1	20000000-0000-0000-0000-000000000003	8	H	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3fe3d59d-c14c-4c39-83ac-7c86eb14b369	20000000-0000-0000-0000-000000000003	8	H	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec9b1851-fb1b-4ec7-8c72-e5ca2a02b17b	20000000-0000-0000-0000-000000000003	8	H	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
71d4413f-d6bf-453c-bfd0-ca224d6710f2	20000000-0000-0000-0000-000000000003	8	H	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0bf5b833-19ea-4d78-91e9-0894f75b6ce1	20000000-0000-0000-0000-000000000003	8	H	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ac4482ec-0777-4a02-8445-09b9d13e1c7b	20000000-0000-0000-0000-000000000003	8	H	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c3efa356-206d-461f-9baa-ddcfbbc5c151	20000000-0000-0000-0000-000000000003	8	H	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
43f2017b-a7b4-4528-8917-e47ce7ba3ff1	20000000-0000-0000-0000-000000000003	9	I	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5d7be33b-cce0-4614-98cd-9fb3db7c6ffe	20000000-0000-0000-0000-000000000003	9	I	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5a3d559b-6237-4471-b7ea-fc323896703c	20000000-0000-0000-0000-000000000003	9	I	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
794f18b5-990e-4d6f-8953-83e9f915a233	20000000-0000-0000-0000-000000000003	9	I	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
97e168ce-ebe5-4e00-b2b7-af293cbe6709	20000000-0000-0000-0000-000000000003	9	I	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
99da9f53-01e3-412b-ab02-c6b05f210969	20000000-0000-0000-0000-000000000003	9	I	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d05f732-2592-4a06-b0b1-ab5820aa5d7c	20000000-0000-0000-0000-000000000003	9	I	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa717406-01b2-4be5-95ab-74a97c09966c	20000000-0000-0000-0000-000000000003	9	I	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1e21dcc4-f8b9-4e8e-b96b-1f3695ef4d5c	20000000-0000-0000-0000-000000000003	9	I	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bfd414b1-62e4-42ec-97f6-1de971893a27	20000000-0000-0000-0000-000000000003	9	I	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ab8c4925-5f86-4308-9509-012b7525be32	20000000-0000-0000-0000-000000000003	9	I	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
36b4aeb5-b6a0-4d74-bfbb-94c6854bc1f6	20000000-0000-0000-0000-000000000003	9	I	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f7c417a4-dbdd-4022-9cd1-6a30e304a82b	20000000-0000-0000-0000-000000000003	9	I	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3b4b5204-c3b8-4891-bc94-4dd09a35bed3	20000000-0000-0000-0000-000000000003	9	I	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
507a9dd5-8db8-4c2b-83ab-1c7b528711e4	20000000-0000-0000-0000-000000000003	10	J	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b605856a-d738-4dfd-a22e-8436c3bb8bae	20000000-0000-0000-0000-000000000003	10	J	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dbcc9104-ae55-411b-b938-dda042dfbe0e	20000000-0000-0000-0000-000000000003	10	J	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
18d8badd-1df5-4c2f-9968-abe9b4e6eeb2	20000000-0000-0000-0000-000000000003	10	J	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80bf8598-5f04-4054-b79b-ef163f349aa2	20000000-0000-0000-0000-000000000003	10	J	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aeae6e54-d3c0-4446-bc12-42fe777d6cf5	20000000-0000-0000-0000-000000000003	10	J	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f0ce63a3-be21-40fa-b339-845707017413	20000000-0000-0000-0000-000000000003	10	J	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b79aa573-a1d6-42f1-937a-a66e7fa5e988	20000000-0000-0000-0000-000000000003	10	J	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f0c19083-0882-4547-9cab-b99d326afa98	20000000-0000-0000-0000-000000000003	10	J	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
36c3931d-52e4-4ff9-abe5-5a8357fc9f1c	20000000-0000-0000-0000-000000000003	10	J	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ca8ec87-6867-48f5-86da-f955278edaf0	20000000-0000-0000-0000-000000000003	10	J	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
930e32f1-d5a7-43d8-824a-7b889f9ee59f	20000000-0000-0000-0000-000000000003	10	J	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8b3b1738-9d8f-461d-b206-8ff4930e471c	20000000-0000-0000-0000-000000000003	10	J	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9238bfcb-8009-41cc-bbce-8efc44b909f4	20000000-0000-0000-0000-000000000003	10	J	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c151e12f-1830-45e8-9e5c-6d6b7fc7d1c5	20000000-0000-0000-0000-000000000003	11	K	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
13147579-efd2-4305-9feb-7710b5be7c9e	20000000-0000-0000-0000-000000000003	11	K	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6a4f14eb-e623-4702-aefd-e9ef01100579	20000000-0000-0000-0000-000000000003	11	K	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
146bac6a-0f6f-43d7-b347-4e523fd0ad82	20000000-0000-0000-0000-000000000003	11	K	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
20fc3f33-3ee3-4f93-94b0-ec413116623b	20000000-0000-0000-0000-000000000003	11	K	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4885a1bc-c56a-4b34-b1d0-bd82a4701b5b	20000000-0000-0000-0000-000000000003	11	K	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5e54fe8-029a-4ff0-bf9f-b4b0ead8db71	20000000-0000-0000-0000-000000000003	11	K	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4718ebfc-3a17-4a2c-997a-f7867af5d20b	20000000-0000-0000-0000-000000000003	11	K	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2b8af564-b416-4640-ae39-41dfcecccecd	20000000-0000-0000-0000-000000000003	11	K	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7c4c2bcd-b9e1-46d6-86f8-a6709071f42e	20000000-0000-0000-0000-000000000003	11	K	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
587cdf5d-3aa6-49e8-9057-65486c7336c1	20000000-0000-0000-0000-000000000003	11	K	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
22efdb31-1e45-44ff-9f59-767eca7cf65a	20000000-0000-0000-0000-000000000003	11	K	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3487115f-c518-4dd8-89e0-cf155c3e48c9	20000000-0000-0000-0000-000000000003	11	K	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
69569a5f-01bc-4ed7-aac7-812bc1dfecd8	20000000-0000-0000-0000-000000000003	11	K	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d4823a7-baa8-41b3-898d-ffb8ca2b21ff	20000000-0000-0000-0000-000000000003	12	L	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d636de8f-c3ac-4b74-b8ef-7692f6e8a0c6	20000000-0000-0000-0000-000000000003	12	L	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
450b8a49-9926-4857-b2cf-c5579612bef9	20000000-0000-0000-0000-000000000003	12	L	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ff225bee-30b4-422b-9ced-f5b64ce80633	20000000-0000-0000-0000-000000000003	12	L	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80c4f6e7-44dd-4c45-98c3-5389fd3e24ef	20000000-0000-0000-0000-000000000003	12	L	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
951657e5-27c1-4f6a-98a1-7bdbcef1ffbb	20000000-0000-0000-0000-000000000003	12	L	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6232079a-2202-4ed6-a2ef-bce302635917	20000000-0000-0000-0000-000000000003	12	L	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c618ca05-0282-4ee8-8deb-0451ccd633e2	20000000-0000-0000-0000-000000000003	12	L	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2a2ba21a-1bbb-45d0-b90e-b233271102b5	20000000-0000-0000-0000-000000000003	12	L	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
84d0ae41-80a2-44d9-bdd7-9badfe2cf9da	20000000-0000-0000-0000-000000000003	12	L	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d72292a-0ff8-43f6-b3cb-dd1b3efd0961	20000000-0000-0000-0000-000000000003	12	L	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6874bcb6-7251-4a56-afaf-4a5e310be0dd	20000000-0000-0000-0000-000000000003	12	L	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aebd8f03-95ab-4c17-ac51-9c7e9f3c96e6	20000000-0000-0000-0000-000000000003	12	L	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d3b5f581-e820-4fd9-9aef-8573ca8b0040	20000000-0000-0000-0000-000000000003	12	L	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
281af0e1-953c-444a-a81d-f55c31e32157	20000000-0000-0000-0000-000000000003	13	M	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4ecf5f3f-06a3-40c0-b9a2-df988b10697e	20000000-0000-0000-0000-000000000003	13	M	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c9a7807-2405-4860-97cd-496d6a0bb711	20000000-0000-0000-0000-000000000003	13	M	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a2f91a4-2741-4d30-8683-1a1458d65c75	20000000-0000-0000-0000-000000000003	13	M	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e7acf0c9-5335-4f9f-a9ee-60dd05de6855	20000000-0000-0000-0000-000000000003	13	M	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9450b4b5-5da6-46f2-9b41-c459d7544c49	20000000-0000-0000-0000-000000000003	13	M	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9f78189c-9ac2-45e6-baa6-0a3bd4d83002	20000000-0000-0000-0000-000000000003	13	M	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
737320f4-5f74-4d8f-90cb-c40ba20225f6	20000000-0000-0000-0000-000000000003	13	M	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
124dc60e-d42a-48d6-a673-a6506b797782	20000000-0000-0000-0000-000000000003	13	M	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
22185dcc-ed86-48f6-8af3-d37511d5289e	20000000-0000-0000-0000-000000000003	13	M	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5f5c4a2-8b82-4d50-be27-5a9ede9e0012	20000000-0000-0000-0000-000000000003	13	M	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec0babf2-7c8e-4da4-8269-839eb8cecc6f	20000000-0000-0000-0000-000000000003	13	M	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b33d4419-1dbe-4b25-924e-a3c5abfde407	20000000-0000-0000-0000-000000000003	13	M	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d650375-1778-4c88-a6f7-c28a33534c8d	20000000-0000-0000-0000-000000000003	13	M	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e8ba3409-cec0-4c0b-bfe0-311426fdce37	20000000-0000-0000-0000-000000000003	14	N	1	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ab003347-c5a0-4e5a-ae73-9398be2077a9	20000000-0000-0000-0000-000000000003	14	N	2	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
18b00f71-49ee-4043-8f62-09279422ab11	20000000-0000-0000-0000-000000000003	14	N	3	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1f91dc0-98c4-49ce-b371-8ef4dcd0f85e	20000000-0000-0000-0000-000000000003	14	N	4	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c19a5f28-d85c-4107-93b0-2d0f4292ac86	20000000-0000-0000-0000-000000000003	14	N	5	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0ea5bed8-3f62-47ec-9731-ba3759814e18	20000000-0000-0000-0000-000000000003	14	N	6	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
35e6b080-3a95-444f-80a0-4eebbad3f8f6	20000000-0000-0000-0000-000000000003	14	N	7	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b04178b8-7b5d-4371-8843-2e147331b74c	20000000-0000-0000-0000-000000000003	14	N	8	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
89b87564-64d7-4bf8-9261-14d4a7c0da87	20000000-0000-0000-0000-000000000003	14	N	9	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
66991c98-69c1-4cca-8284-8ca2658c978d	20000000-0000-0000-0000-000000000003	14	N	10	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f3ef20d7-367c-466b-bd81-ee1cf0b4f2a0	20000000-0000-0000-0000-000000000003	14	N	11	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
96530780-06fb-4909-b7d5-7e87b8570c4d	20000000-0000-0000-0000-000000000003	14	N	12	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a3e7bd6-0d56-4dff-9f46-1c7e94ba21a9	20000000-0000-0000-0000-000000000003	14	N	13	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d788d186-635b-4256-9d8b-166b6d3af7b3	20000000-0000-0000-0000-000000000003	14	N	14	standard	f	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
\.


--
-- Data for Name: showtime_seats; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.showtime_seats (id, showtime_id, seat_id, status, held_by, held_until, version, created_at, updated_at) FROM stdin;
29dfa932-faee-4ed6-915c-57f305455296	30000000-0000-0000-0000-000000000001	1dfd3eff-be13-4f70-8c7a-cd1af27c8037	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
49941e47-cb08-4a48-9d3d-f1d0254d33ad	30000000-0000-0000-0000-000000000001	ff67c8a1-76aa-4687-a007-7003f76fd144	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
94a23978-2d09-43fa-96c3-a441164f0d30	30000000-0000-0000-0000-000000000001	6b733dab-8a0e-4f6d-9ba0-e0bae6a6553d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
833eb268-dd02-40f2-acd2-e4911436e291	30000000-0000-0000-0000-000000000001	fdea5024-311e-40dc-88e6-8bccbc8ae6af	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae087aa5-1aa2-4159-9771-07e66ef6f5a3	30000000-0000-0000-0000-000000000001	90927dc1-64f8-41b7-b877-7211298092c4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1356be6-4d00-42fc-bed4-326f7650f93d	30000000-0000-0000-0000-000000000001	4606b3d2-030c-4810-805c-379d148240a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1535072-1403-4d27-823b-a0647e82a1de	30000000-0000-0000-0000-000000000001	38a850ea-80b6-4fe9-b888-1ac37a8ac5db	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
94a019f9-4044-4d4b-a0c1-372052c0a9d3	30000000-0000-0000-0000-000000000001	b26e89d5-1001-438d-adc0-d7a97b86305c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2a974f87-f3be-4061-bd36-a156dc4947eb	30000000-0000-0000-0000-000000000001	ac83c6cf-3220-406f-99a6-92dd9f648514	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2a265a2b-ab4e-4184-a02c-33c76f467e24	30000000-0000-0000-0000-000000000001	0b83b662-b65f-44e9-9eba-64538e665a5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8f93b455-2015-4c6a-8a18-322b12bcdb02	30000000-0000-0000-0000-000000000001	50808d4f-7933-49d2-9e83-ed524328a8c2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec104bbe-03c7-48ba-bf9f-2b4fd6f40492	30000000-0000-0000-0000-000000000001	7ca350f1-7ac3-4474-9470-a277dffc47ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc548354-e978-4d62-a057-605eac1e32ec	30000000-0000-0000-0000-000000000001	e6cd84fc-4a57-4cc5-9394-50e22d01c959	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
10b2d286-320e-418c-95ab-875f6f138834	30000000-0000-0000-0000-000000000001	2aac81c1-727c-4245-ad00-10892e43045d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f356efc6-5a85-4691-baae-ab589d3c6fcf	30000000-0000-0000-0000-000000000001	5d7f4915-a05b-467b-9ac2-fe71738ab66c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
463db280-794d-401c-83e7-e94d0434a880	30000000-0000-0000-0000-000000000001	8f195f1f-b117-4619-b969-bb1dcd51be5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4547f3b5-2868-429d-ab2c-b0023dc9980b	30000000-0000-0000-0000-000000000001	fdfa1ae4-257d-489e-94e0-0ebbed596df7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7a192277-8863-478f-9421-29c74ee27835	30000000-0000-0000-0000-000000000001	84440902-fb3f-43e9-a2c6-a49745ff0eff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e67ab6c4-fe98-4673-ac57-c243cddbd6b4	30000000-0000-0000-0000-000000000001	7d809d2a-b4b9-4982-bc74-d26958953cb1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7b490e2-ddf5-4f55-b84b-7a4b1949a6ac	30000000-0000-0000-0000-000000000001	1e6e632b-58bf-475f-8b13-9d4ea841543b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f3fa2f20-32b5-4f02-88e1-fed990852812	30000000-0000-0000-0000-000000000001	50d875cc-0766-42de-aa79-8cc49d22bc77	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1bc51244-bb9e-4980-936f-7a2d106bbfdc	30000000-0000-0000-0000-000000000001	80b00bee-9a22-4ffd-82ca-36f903f2d6c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e9e9182a-11b5-4b56-9a5b-593876562784	30000000-0000-0000-0000-000000000001	f58d2ce1-544f-43ac-9286-fb85253f3973	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
25de0b37-0fe6-44cd-aa22-ec0037b4cd45	30000000-0000-0000-0000-000000000001	daea3f3d-fefe-49b9-94a4-87892f0b95f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
886ae1e9-ade9-4f1a-9196-137c74f9ca5a	30000000-0000-0000-0000-000000000001	ef9d1cff-2aac-4fd5-a6a0-62b13d074cd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
40f306e9-10ea-4002-85af-f6c7763b2eb9	30000000-0000-0000-0000-000000000001	f7844d48-1909-4ef5-baea-a7adcc3286a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ffe8f5f4-0e1e-496d-b1e6-80d06b9efb4b	30000000-0000-0000-0000-000000000001	f733b8eb-eabf-4ba8-ac4e-fa1f907dffa1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c768190b-7295-4b6f-a64c-9c184eccd0c2	30000000-0000-0000-0000-000000000001	e21ee367-dacf-4f9e-987c-4a81de5abd07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
32416b35-3e56-448e-ab13-01d558c230ee	30000000-0000-0000-0000-000000000001	5e0abf01-9dd4-4284-82ac-ac8b3c865739	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
95c46ad0-a76e-46fd-b1c3-9895b4207173	30000000-0000-0000-0000-000000000001	a338ba85-97d4-4adb-8c31-584846a04bbe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
43266b5e-56c3-46bf-9400-0e80d3bee7de	30000000-0000-0000-0000-000000000001	302e3d9a-4da7-4805-91ab-c919ba836b5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0620af7c-bde4-4970-9e1b-3955c9527c2a	30000000-0000-0000-0000-000000000001	be0f8965-792f-4475-bde7-aca5be60dc5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1cdb0167-7014-4372-ba8a-557adf7b2ef4	30000000-0000-0000-0000-000000000001	5537f669-2960-49e6-bd0a-58cec5f5c438	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
83ed9ace-029b-4770-bfff-7b34b5298856	30000000-0000-0000-0000-000000000001	b7cce18d-0050-4469-b382-2b497a07f17a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
256a84eb-b0bd-4792-b7c1-dcbc3f6fce6a	30000000-0000-0000-0000-000000000001	d90635c8-184d-41f6-b36f-e14f3c4482e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd69e253-3d98-4e3b-a7f2-6dde55383207	30000000-0000-0000-0000-000000000001	bef2652d-b676-4107-99ed-890b6ba4dbd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
34de440c-18ce-43dd-806d-1348d40242bd	30000000-0000-0000-0000-000000000001	58640232-ffb2-4951-bdbb-0a20c44a1153	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9414acc3-4daa-4bed-bcda-25fd8b382b29	30000000-0000-0000-0000-000000000001	d8b19a79-2098-4933-b80c-99d96fed6200	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6536c80e-831b-4b70-80a5-0a53bbb97d4e	30000000-0000-0000-0000-000000000001	4148ca13-91ce-4603-b583-224c2db140b2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
38662abb-85b1-4f58-a92d-814ec5857f20	30000000-0000-0000-0000-000000000001	aca2624a-d8b6-4ad5-b04e-d99b776d237f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1fe94141-8ec4-4f6c-839c-0951685f1f26	30000000-0000-0000-0000-000000000001	47ea2e78-da0f-4c4d-8604-686734c1cdc9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
38dc1dc1-dec8-4ad7-bf84-e45f5a9a7954	30000000-0000-0000-0000-000000000001	9c1137c8-afae-4589-8699-e9b548f58960	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4b551920-ce4c-45af-8cb1-892e944e221f	30000000-0000-0000-0000-000000000001	195b701b-a3f6-4c34-ab79-6fb600d7f845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4eca9bf6-0914-4693-a7a1-14773d8ba869	30000000-0000-0000-0000-000000000001	7d1b0fbd-c91c-40bb-9fb7-8ac0ac3bc22d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e19cdaed-b948-4389-96e1-96e9d8e0c325	30000000-0000-0000-0000-000000000001	92256e03-b3af-4554-aaec-1c3c234481e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08dfda16-422e-4ea5-ba9d-59fa9261f6b3	30000000-0000-0000-0000-000000000001	4b1a0e53-39be-4a85-bc03-35bc6fd74449	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9ad1e1c8-c1ab-462a-beb6-3bf8d9a83b0f	30000000-0000-0000-0000-000000000001	5d6efb90-cc5b-4dfa-9a1a-3119287d79b4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7dd6d3ad-13f3-4623-bf82-262eba3eba17	30000000-0000-0000-0000-000000000001	66e70aae-bd49-4f1e-80a9-081c5c55a845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7a55eecb-381d-4576-9b5c-b97b1613552a	30000000-0000-0000-0000-000000000001	5a53418c-777a-4cf5-be1a-9a31979f37ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6599c74e-f4e8-4fcd-930c-242741807379	30000000-0000-0000-0000-000000000001	782c1d4b-3534-45af-8d88-b0e70f1e0c10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b4f6a64a-b393-4915-a396-9cfb5cab2dfd	30000000-0000-0000-0000-000000000001	02ae9f7c-5022-4b93-8c06-3d72ce00e69d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1b5c3107-fdad-4fcb-bf07-ed638369c9d9	30000000-0000-0000-0000-000000000001	31f9da8d-d722-435c-8a74-a3f017d06124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd782eec-6969-4957-b0f9-e5fe822cb826	30000000-0000-0000-0000-000000000001	b82c6b1f-bec5-44a5-a6d7-ec7dd623d291	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0658ace8-70eb-4cf7-a6d9-2e40e60a12cf	30000000-0000-0000-0000-000000000001	218cb2fb-1ae0-47ac-b1c1-edf425174fd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5fbc38e9-9c03-4688-b924-73c37d368844	30000000-0000-0000-0000-000000000001	2d607755-dcf2-440e-9c15-66b7dd65ceea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6c153b25-ed5a-4e9f-a342-08cef27a80e0	30000000-0000-0000-0000-000000000001	92a35c95-ff26-442e-a13b-3f22818c1229	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8e1b7923-ecf6-4144-a07c-5c6e2c177d5f	30000000-0000-0000-0000-000000000001	a18a55ae-a517-462e-ae7e-e5ace2cea465	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
74d09b4b-e935-40d6-ab6a-c6f19898c3d9	30000000-0000-0000-0000-000000000001	70b14609-966e-4554-b7ea-55752a7c3868	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c56714a1-3918-4919-91c6-0f908096b98b	30000000-0000-0000-0000-000000000001	18123067-11a2-4dfe-bb7c-b351f5f0c624	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6e70048c-bc45-4eee-bb15-c5fd11d4d3e2	30000000-0000-0000-0000-000000000001	e360eb45-6c93-4e40-a24a-f86ab50cb39f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e6b9b998-9214-4353-8cd8-801cfd134859	30000000-0000-0000-0000-000000000002	3ffcc179-ff24-45cd-a4bc-991d2f1287e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5359245c-a65d-42d9-840f-f1ff6ebb52b0	30000000-0000-0000-0000-000000000002	e53437a4-e7ef-411d-8251-43f489f575a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
15fb4520-1a71-4b6a-8151-31854f1b94f2	30000000-0000-0000-0000-000000000002	6bb3c7e5-28ce-47bd-ba7d-3370090cefd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d33db837-9fb8-4dfe-acc0-c4e7cb377e8a	30000000-0000-0000-0000-000000000002	c195fc84-20e1-45a4-bf68-def616d0207f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
79a16fcf-0d5e-41a9-8403-55b8581ed4f7	30000000-0000-0000-0000-000000000002	8ce54a11-1755-4f39-8ca7-04f83bd84265	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5a12d5b8-3866-45f1-b4f8-c4b67bda1ce4	30000000-0000-0000-0000-000000000002	9c5c817e-a04b-48eb-ae17-1e308c68a14d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
64c666d6-c79f-434a-948a-cb65e42f60ee	30000000-0000-0000-0000-000000000002	af4ad231-7cca-4d61-a235-17ad9894ad02	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ccf6e5e3-decf-4287-842c-3e6aa270ec6e	30000000-0000-0000-0000-000000000002	95068381-4e19-4c10-b3c5-233e22b4f7d9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
02222d13-34bc-4dde-87b6-89eb0ca9bf5a	30000000-0000-0000-0000-000000000002	b2e04fe8-478c-4879-ade1-6dab6cfac790	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08c0ae34-cf2c-4a16-898d-01cb9ca56d08	30000000-0000-0000-0000-000000000002	4be69cb8-b634-4e2f-b9a4-e1e9ae6cd95a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d870b43a-6971-425e-a275-9eac3c385f0a	30000000-0000-0000-0000-000000000002	138d4d06-8ae9-45f6-8226-8b417572ea93	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1fb4a901-3f7e-47bb-9c3d-d77bcb75e3b0	30000000-0000-0000-0000-000000000002	1803b8b8-82f6-4b97-a5e4-b0ce437f365a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d77ba63a-b18a-4433-8294-eecef661e457	30000000-0000-0000-0000-000000000002	b4b2b075-c9e2-4074-ba96-ba9c7f3638a8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b03ad0ba-d658-4d09-870f-6833ea68933e	30000000-0000-0000-0000-000000000002	20ae9a9f-ee42-436a-934b-8516149729ae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b1bdd8fd-3b45-44ca-8679-36349786943e	30000000-0000-0000-0000-000000000002	34e14855-d5c4-4162-a644-10efa0132ff0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
633645de-c99b-4ec1-a1bb-2e98ee880a6a	30000000-0000-0000-0000-000000000002	c1c94e78-140c-457b-bef5-9fd6df2a8753	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9637ce55-85d0-401e-a1a5-635c9d27e651	30000000-0000-0000-0000-000000000002	9b5c47dd-7f70-4e94-a581-b4306f5f862f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d105352c-0408-40da-98b3-c3049455a615	30000000-0000-0000-0000-000000000002	d3909da0-aa9c-4868-937d-949f42252fd7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0de107f2-4bac-4cda-bead-484ebaafd5f2	30000000-0000-0000-0000-000000000002	adb8a4b8-3481-4cac-b773-2a5a3308771a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d3026cc-e68d-4c3d-849e-b71821c7e463	30000000-0000-0000-0000-000000000002	f2ef6483-83df-4025-b90d-eba8d8b175d1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c11058af-fc97-454c-8a6e-2956b07bd45a	30000000-0000-0000-0000-000000000002	920c5bf6-b5bd-4f97-bb9e-7a0ee3e57694	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
afa68ba4-d57b-41a4-9267-0cc5873d67c1	30000000-0000-0000-0000-000000000002	f9d7ac36-ecc9-4d15-bf72-e1efa7922817	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4aa7d3d6-7cd5-4f6a-a3c2-4801464fd51f	30000000-0000-0000-0000-000000000002	90855f40-4011-4dff-a46c-381abe12274d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9b97cc14-36f5-480f-98bc-41496b402b4b	30000000-0000-0000-0000-000000000002	119fc8a9-492d-47ce-977a-8979c9599d26	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f32b6c6f-2e07-4f38-bcb6-f9969a4d3c18	30000000-0000-0000-0000-000000000002	46e3ba0b-a4a0-486e-8dfe-66c59ed542be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a8eaea28-4279-46fa-b56a-3194874bd614	30000000-0000-0000-0000-000000000002	34313ddb-d69e-4798-9ecb-9b76d08bc839	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ad5407a6-3573-447a-b298-123d84bedfe1	30000000-0000-0000-0000-000000000002	53c08293-db4f-47b8-a449-ffaff73dca6e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d3855ab0-e784-4a74-b2be-399bfe4566c1	30000000-0000-0000-0000-000000000002	de901f20-c347-4102-9647-d8e025c2e4bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56570f57-3d3e-4324-8d07-1e2878a49719	30000000-0000-0000-0000-000000000002	85d45489-bdb7-4b98-858f-1b1a049379e3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c2c76792-f862-4eaa-bbee-bce11c15bf07	30000000-0000-0000-0000-000000000002	251bdfe8-e55d-4a2c-b6e3-ec55ce134102	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c6b3677e-0209-4997-b231-7eb9a8287eb7	30000000-0000-0000-0000-000000000002	7c9dd17e-ad76-4fee-8847-d8d6b205ce57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4d3a2c44-a236-46ba-88f2-641854a099b1	30000000-0000-0000-0000-000000000002	28f7dbf7-1fbc-4805-b28a-0926d9ac3a9b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1c6cc9e0-8344-4ef9-9a6c-0dc1ddb2b143	30000000-0000-0000-0000-000000000002	6f8dd6ff-de08-4ae2-8aa5-df69c410d678	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
524f9a00-da65-40a9-bdcc-af2008f1214e	30000000-0000-0000-0000-000000000002	258fae16-20fe-49d9-a5ff-a53efe6e1320	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c0b56a93-9c43-425c-9647-48d8a416886a	30000000-0000-0000-0000-000000000002	234a9613-4ebb-4c4d-9905-8a163a1597e8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c8253f1c-d62f-49ea-92f8-caa4f7203a84	30000000-0000-0000-0000-000000000002	6c245f9f-c548-469c-9dca-6aaec5b19434	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
494f01b8-38dc-4a16-a058-ba43f4e5bc23	30000000-0000-0000-0000-000000000002	a2116e8f-ac8a-43b2-92bd-05d0cbe89ef0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0bcf9807-2a28-41bc-b550-06b7ccab8b6f	30000000-0000-0000-0000-000000000002	5f7c6f67-7dd8-489b-b647-88c68792f34e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
26e8efb5-c351-4c89-8430-eef723321467	30000000-0000-0000-0000-000000000002	6bb95167-2364-4716-bb61-edc96db90e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
842ea84a-a20d-41dd-8cf5-82f84165b4e0	30000000-0000-0000-0000-000000000002	97b9c609-a6ad-44f3-8125-9c0487e130a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d7cf88ff-ce5b-4278-ac64-6c5fc34d9128	30000000-0000-0000-0000-000000000002	24b61867-da10-402e-aa82-926241060272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b529f206-ca48-4061-b8af-fc29e4b9d17a	30000000-0000-0000-0000-000000000002	f4553590-4fba-4702-bb4b-8db6d67171bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
766db181-c4f1-4f2c-912e-cb72a07fbca1	30000000-0000-0000-0000-000000000002	2a98a290-8f2a-467c-85e5-8b656afd87a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
81c6e8a3-ee67-4cad-bfa5-39706e65fdc1	30000000-0000-0000-0000-000000000002	2ec3bd3e-1088-49b3-b4ba-04dea087d54d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
57378ef4-3f22-466d-8388-f18d5e936745	30000000-0000-0000-0000-000000000002	99c73884-aa5b-4f56-b953-a00d96c2b83b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
366a59f7-9272-40e9-9276-530e56c3bd95	30000000-0000-0000-0000-000000000002	ca6eafbe-c342-45a3-8fef-40ba38fd537c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8c9f8cd8-801d-4aba-b871-068198ac4243	30000000-0000-0000-0000-000000000002	2db619fb-2b25-4148-9ae0-8c3d2af4996c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
00955455-f720-435e-b9f0-5a015d5db6cd	30000000-0000-0000-0000-000000000002	d9235e38-3843-4046-aec2-9e913e1831cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
509ca7f2-d312-4c38-a89f-d20331d12bed	30000000-0000-0000-0000-000000000002	4e6f4c7f-6cae-420c-9744-97c649dcda23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1f0cb94c-6de4-468f-a940-2402ace7d2b9	30000000-0000-0000-0000-000000000002	08803c3d-9b76-46bd-9649-760146da03ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc8a94d4-8c80-42c6-bb47-7dddffb13fe7	30000000-0000-0000-0000-000000000002	474ccf83-322e-46d9-a515-5e9e84fc9140	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d30f2b85-9d83-4e5c-82b5-9e5a162670d7	30000000-0000-0000-0000-000000000002	6c20cfe5-e445-492e-ba9a-6334288bceb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d13abee-f87f-4729-8650-af5ee70c25bb	30000000-0000-0000-0000-000000000002	03e9a9a6-60ef-467b-b7e0-ae9f781ad9ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1628a95a-ed71-4c25-a6fa-76850d4274d8	30000000-0000-0000-0000-000000000002	3a196ebf-86b3-4d80-b83c-f2c8897767f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ba53a1ef-da40-4857-9f32-15bb2c07efb2	30000000-0000-0000-0000-000000000002	3a1cf2b3-2b9a-4384-ae5d-5f417f019978	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
746b63d5-c3b1-46cd-951f-d04f2b72ae03	30000000-0000-0000-0000-000000000002	fb4b6aba-4790-4ce9-945c-5f6f1874518c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7de1d27c-68a7-4d73-b28b-fb95e59edbb7	30000000-0000-0000-0000-000000000002	a067aa3a-26c2-4e1f-8828-22f50168f2c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cdea1b6e-d9f8-41d7-a3de-3f2cf84ca672	30000000-0000-0000-0000-000000000002	0afc5593-2baa-409a-a7ad-5bf85acff13e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fc3a5b46-1584-42dd-a4b7-8a153ee06ce8	30000000-0000-0000-0000-000000000002	3a6de538-26cf-417b-8d86-088d6f81573c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0b39b7c5-57b7-47ed-b206-bfd924c6026d	30000000-0000-0000-0000-000000000002	02d1d341-7a91-4e9e-b0b1-0898544bc7be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5fa49295-92a4-4694-a9f5-5264d558bc03	30000000-0000-0000-0000-000000000002	ba000ce1-4863-4d16-bf44-43bbcb021580	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
23037908-104b-44bb-a61f-e0a3f3f83c6e	30000000-0000-0000-0000-000000000002	d259f00b-65df-46a1-bcce-71dfe151001f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aec25887-709f-45ed-a85d-23dbb2f1bbcc	30000000-0000-0000-0000-000000000002	bedd6bce-33ff-4238-aebf-2dbe36b08e42	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
97c27c85-d1c2-4d05-a2a5-4a82eeee900a	30000000-0000-0000-0000-000000000002	295c4e3e-bf8e-4ccd-b574-14aaf193dded	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
027f2166-8505-4624-82af-1eb854c3c1c5	30000000-0000-0000-0000-000000000002	80d540ed-13a2-44e0-98b4-6260fc742d5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
17d4d6e7-5ffc-413f-8299-a12fd40415e1	30000000-0000-0000-0000-000000000002	4fae621f-7946-4f34-8bc7-221584dc08f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8edf2fdd-c55b-469a-a47b-db43819cc8ee	30000000-0000-0000-0000-000000000002	5194c8d1-8638-4eb9-a8b4-b9dd2db366d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9f305ea0-a35b-4181-ad86-258a680b106b	30000000-0000-0000-0000-000000000002	8756e7f9-db2e-4596-bc2b-2ee8319f7558	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f6ed560f-d185-4908-b998-a3d8452e3026	30000000-0000-0000-0000-000000000002	343314b0-2992-4232-99ad-2a03c7e41fb9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
48df850e-688b-45ee-84ab-f6196b430faf	30000000-0000-0000-0000-000000000002	5de9fc4b-2cd8-4be0-ab83-3779d913771e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
17c8f173-8b1a-4fcc-805e-cb9d25e58687	30000000-0000-0000-0000-000000000002	d3ce67fb-3f88-4d44-b7cd-92cb932824f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
225518af-abdf-42f5-9df1-2e8ceaede75c	30000000-0000-0000-0000-000000000002	3f8dce1e-841e-4640-9014-5901fc3e6f01	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
517c9d8b-dfb2-4d28-941c-a47f5aff0788	30000000-0000-0000-0000-000000000002	ec2c1424-a3e5-457f-9ca9-4fb22bf8bc44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4ce80724-f561-4a3e-b713-138715fb2b5f	30000000-0000-0000-0000-000000000002	485b2453-9f21-42d5-9f78-fb949bc872cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f67739da-35a0-48b5-9d32-079d07f089c8	30000000-0000-0000-0000-000000000002	262694cc-b22c-435b-bc52-b444fca67950	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
07e898d9-9cc1-47f2-84f5-068cbee7e854	30000000-0000-0000-0000-000000000002	04a59630-6ca9-4058-979c-2bfc3b4471f9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7aa02a4-6121-4030-874c-bef633def889	30000000-0000-0000-0000-000000000002	8ce8e295-b850-449e-887e-7fd80655058e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3e43d9a7-527e-4e19-8c70-ecd27fd8a545	30000000-0000-0000-0000-000000000002	922244c4-34b0-4e79-badf-b6e8bb8a3316	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b9dc23fd-e727-4f68-a7f7-2f1be39095b3	30000000-0000-0000-0000-000000000002	161037cb-d471-433f-8c1c-c19314a812ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e551c373-7a66-4481-9766-f96ed444f9ca	30000000-0000-0000-0000-000000000002	9a172dfa-faea-4f00-9128-26e157f56e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9af8222e-7a57-4159-bb89-ac410d8c4c91	30000000-0000-0000-0000-000000000002	bd1a5b81-9779-4890-b9b1-44c432675a47	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
36b395ae-364f-48c3-8f2a-f4c865c8315c	30000000-0000-0000-0000-000000000002	27379736-55af-4d05-b9ff-2b8ff67dfa84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
66e54599-f53e-4c48-870d-0e50c6653385	30000000-0000-0000-0000-000000000002	bcd101fa-37c8-4ba7-94c8-c511fa31b56c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4a061293-499b-4061-896d-d470d5357388	30000000-0000-0000-0000-000000000002	d074cf71-7e9d-48cf-87c7-07eb28e9e124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
91fe8f1b-935f-4c25-8654-00bbb44cf9fd	30000000-0000-0000-0000-000000000002	b1e8c126-2c03-46aa-900c-9794ea153d6c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0a75b23e-cee1-412a-a03a-ff4b3e311c04	30000000-0000-0000-0000-000000000002	bcf7b7de-ce16-4342-93d8-58c5068beeaf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56bdd7f8-0563-430d-9ebb-8469493fa2a1	30000000-0000-0000-0000-000000000002	f5315472-ecff-4c38-bd94-51f971af0398	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
31f3573c-5dad-42cf-b8ed-bb3d1233c4fd	30000000-0000-0000-0000-000000000002	bee811b4-ad9c-410f-8fe7-10aac5b6c27f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6edf1613-b323-4714-b6e5-054cca01d662	30000000-0000-0000-0000-000000000002	c005fd5b-06d8-40f9-8428-dfcec60cb279	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f389f096-c068-4953-93f8-40930c64dd63	30000000-0000-0000-0000-000000000002	8183fb8b-bed0-4721-86c6-23abc366fd28	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
022fcac1-60de-4ee7-ab2c-b4925720b02c	30000000-0000-0000-0000-000000000002	82cab270-4fe2-4600-848f-baf8e1a34485	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
be32908d-06aa-48b5-9622-4d7ebcc78dbd	30000000-0000-0000-0000-000000000002	d401b2ec-ba3d-46fb-b56d-e06f41683b0b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
904afe56-a5fa-41c7-a59a-8d767ba6aa9c	30000000-0000-0000-0000-000000000002	cc793451-4f37-48fe-93df-b8ab20324a34	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2c331f7c-d9c9-42fa-8f33-f1c98eeb4822	30000000-0000-0000-0000-000000000002	3b2769c3-1576-4363-b248-1b87088226fb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a968a4b6-bca3-4ad9-81a0-d30f9522aa54	30000000-0000-0000-0000-000000000002	1dbd4c7d-fa41-4a29-af19-08de245b5340	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
39659d86-1447-4bed-92cf-c77061312d93	30000000-0000-0000-0000-000000000002	fd4f04fe-a712-4cb7-9182-c88d40263918	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f7533056-6fa2-4a01-858d-c0547747981c	30000000-0000-0000-0000-000000000002	fe7993cc-a476-4fb0-b505-aabdc7e627f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
47a4c515-00c3-4c6a-9ed4-caa2ba62d984	30000000-0000-0000-0000-000000000002	c2dbe9ad-d0b7-4b09-9764-c3ecb3e6fa61	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
498475b6-e50a-4531-bd82-3c746230a886	30000000-0000-0000-0000-000000000002	ee48c1f2-80b7-4c11-953d-cf4753e461bd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ce512ab9-8c0f-42c7-873b-9bbfd42fce6b	30000000-0000-0000-0000-000000000002	5fbee42f-2267-4e03-a882-afaa6ebb4f76	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
92ebd125-e2b2-4c45-8b72-11de0c664011	30000000-0000-0000-0000-000000000002	3e6a929f-2b28-4172-83d4-848ab739714c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a5574376-c78a-4ca7-830e-c67c8627db98	30000000-0000-0000-0000-000000000002	d88b9031-3b98-4703-89c5-31cdffdc2ec9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ac33a99-4261-4a01-9c17-5b914a92ecfe	30000000-0000-0000-0000-000000000002	27fb4d51-5e1a-43d8-8a7b-af9b561646cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6cc860ab-ce14-414a-a77b-47deb9bd5ad7	30000000-0000-0000-0000-000000000002	9a85a7bd-a510-4c20-ab6c-a3adab937683	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
92998b3f-6200-4f0d-9ea0-2ece7eef142d	30000000-0000-0000-0000-000000000002	da8c2758-f868-4a73-8cb1-855ec1fd5581	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
452348ba-0b7d-4c43-ba20-e20fe47e7503	30000000-0000-0000-0000-000000000002	8a9a82aa-c515-4a65-8ace-a2109199c688	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4f2f7c06-3e23-40fb-8c43-bfa42c14b531	30000000-0000-0000-0000-000000000002	dc0e8fd3-97e3-421b-9203-4ecc2b549b03	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6a033bb9-e593-4ded-8697-d593fb819e1d	30000000-0000-0000-0000-000000000002	a7c2d145-094d-4a91-9608-ca2c6be4bc3d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a9922936-7b46-4a25-af8f-4aad40130618	30000000-0000-0000-0000-000000000002	47c36e1c-6a00-4ec1-988a-155e23d8d15c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
48aa2027-3e42-4da0-af07-e18927ccd013	30000000-0000-0000-0000-000000000002	8ca4ed15-430d-43d9-a8fc-b66b5c63c640	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
607a487a-622f-43ac-9432-1f1b64fabd1b	30000000-0000-0000-0000-000000000002	320d14f5-b1ca-4924-aa66-f8a0cc32b617	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
455e7a26-cb84-48f9-bf5c-0ce80364d083	30000000-0000-0000-0000-000000000002	01add805-8a8e-4b63-95ca-061ccbf48322	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0e82ed86-bcea-474e-a53b-19347c9c0337	30000000-0000-0000-0000-000000000002	8a7f128d-ca02-4840-b654-d545c92aaa2f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
511b9b6a-37ec-44a0-ac25-e818a8289a10	30000000-0000-0000-0000-000000000002	d28d6af1-7f66-43bd-a869-2d7d7bad33cb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
95df2a88-3528-4404-8e54-fc25555fd90e	30000000-0000-0000-0000-000000000002	45a7ed8a-af67-4503-b50b-c3cc43674a2a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f835bf6c-cdaf-4acf-bd25-35ce440197b7	30000000-0000-0000-0000-000000000002	d1410e2d-684d-41e5-bef2-e7ecc945fc86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4565780-0b3a-4b27-93d3-2d00fdf3cf19	30000000-0000-0000-0000-000000000002	ef5eb0b6-41fe-4335-8644-6105ee32f33b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e8f4e6a2-3cd2-4956-b624-6bba683177bb	30000000-0000-0000-0000-000000000002	5ee23e40-97ef-4b59-bc4a-84eb60968fde	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
07d852f6-992f-4da5-83af-9b2c9b61564c	30000000-0000-0000-0000-000000000002	c882f3ea-b797-4225-ac87-6d49da6ece5f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e3c8894d-23ad-4d5f-88ea-5696134a03e5	30000000-0000-0000-0000-000000000002	e4e17e88-b255-42cd-b3e2-a48866298df5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5cd154c8-6fd4-443a-931c-2ede5d6d1fec	30000000-0000-0000-0000-000000000003	f52add5b-57a5-4e73-8216-3729d3322315	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a01db24c-9b70-40d7-be22-822355776197	30000000-0000-0000-0000-000000000003	babe9ea2-3ee3-4a61-81d7-7259079b441f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9f90edca-5c42-4989-9cc6-38a6b329cddd	30000000-0000-0000-0000-000000000003	fd947925-54e8-4dd6-acba-20d2e7dfa067	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
11dd3d1d-5fa2-4579-8376-4a0cc1eaffa5	30000000-0000-0000-0000-000000000003	a64e461f-7237-4074-9eee-b68ba7cb82ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8c8e6554-b374-4d64-905e-ab28dcd0e3e3	30000000-0000-0000-0000-000000000003	f17718f9-5716-44f0-87dc-ad037c68f166	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9ad92b61-8278-42ef-aa33-cc0e9075ec74	30000000-0000-0000-0000-000000000003	e48d461f-ddef-4a17-bd93-466de7caed23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8eaaaa3a-1ceb-48ea-a2cc-38b6845d7083	30000000-0000-0000-0000-000000000003	68103054-3055-4297-9cfb-ebe7b5099d8f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a670fb54-41e3-4a7c-ba26-d288d5887c6b	30000000-0000-0000-0000-000000000003	070900e4-7f56-4a11-a3d3-ca7c67b7a96c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e30918f1-f2e2-4ee0-a56a-5afe7e8971cd	30000000-0000-0000-0000-000000000003	3612a7f5-a4b1-4f70-8834-33698557471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c6332d33-80ef-401d-a7f5-1959b24f2889	30000000-0000-0000-0000-000000000003	68bba9a3-b542-4a30-8aba-1e37be020ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b5305a45-efed-42e3-8dd0-23f6286bad21	30000000-0000-0000-0000-000000000003	bea1330d-6bab-4841-a6e4-9397ce7d5110	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72dee34a-3129-4c95-96bf-9c29bd40987c	30000000-0000-0000-0000-000000000003	7edaeb8a-3436-4ef4-a13c-29e8826c140a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8b71f9f2-74cb-4e36-ba55-ef90fce6925d	30000000-0000-0000-0000-000000000003	ea925bae-201c-4f4c-899e-32ccaa1106b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4d88e49-ef17-472b-bdb2-b3aadf02c4b3	30000000-0000-0000-0000-000000000003	5cac084c-73a9-4bd2-8237-64b0132327e5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f5109a60-9c87-41c0-8b70-2a135ecb6612	30000000-0000-0000-0000-000000000003	d7265537-b064-4b06-960d-70daae9182e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e63434fd-176e-4ef1-bd0e-3559540ffe7d	30000000-0000-0000-0000-000000000003	634a066c-42bf-415c-977a-82376cfb11ba	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b97af399-8908-4bc4-bf34-43b91e159e8a	30000000-0000-0000-0000-000000000003	456134a1-fa6e-4e2f-8d0e-a09797091ba8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5d08139c-07d0-46e0-a5b2-1e232b226eca	30000000-0000-0000-0000-000000000003	7551f6b1-f9fb-4c4b-9088-d3d7cad5c272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
afdd61af-cff1-422c-bd62-5162966b5464	30000000-0000-0000-0000-000000000003	ec93c974-86ec-432b-91ab-82d32d41f87e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3eda2bec-25bf-433d-86d4-163089b5cd6f	30000000-0000-0000-0000-000000000003	1843e3d7-72eb-4071-97f3-fc728f613433	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0254f8b3-d3bf-4d75-8930-0d91ba2344f5	30000000-0000-0000-0000-000000000003	2e9883f4-fef9-4801-aaeb-9847c127a70e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
28c6dc76-1a40-4b79-bbd5-4a07652e4a4b	30000000-0000-0000-0000-000000000003	de1baec3-a343-4cdc-8367-d8d6dbaa78eb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
658e98ab-f38d-45ee-a9ce-4136ea58f8be	30000000-0000-0000-0000-000000000003	feaebaf0-d05e-443b-9862-aa6143714411	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7210885b-bb04-4bb1-be4e-8dce23ab7fff	30000000-0000-0000-0000-000000000003	b9ec1f9e-af93-425f-837a-40949cf77b70	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
334edda8-195c-485c-a955-ccff5d7ad309	30000000-0000-0000-0000-000000000003	600a4c18-4a87-4040-8fa0-1f9b3d2fcb62	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
78ca63c2-2aeb-48f9-ab9a-11169c07115d	30000000-0000-0000-0000-000000000003	d82b57d6-7c41-4518-9e7d-7230979936ce	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0efd6f8b-9afc-4f28-ac75-538e897f4a1d	30000000-0000-0000-0000-000000000003	5fe88897-2f3d-4ef4-a478-f5054c3e2d7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
953827ab-87f1-42c4-a873-31e1e6c84d9a	30000000-0000-0000-0000-000000000003	4343711d-adf5-49d4-a227-7ef966e02423	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1a95e62a-6cbe-4e58-8a49-a9e70d4a50c0	30000000-0000-0000-0000-000000000003	632955da-9cd5-4d0f-bcd1-f6e4096787f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b55387aa-e500-4371-8c2d-a121792c7d17	30000000-0000-0000-0000-000000000003	0309b085-7150-4fdb-9de7-ad4cd26748d3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
261dfdfc-585f-4b13-a6df-134fc1046d64	30000000-0000-0000-0000-000000000003	2d4df240-a256-4609-b816-4828510605ca	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7399f92-26f7-44a1-afdf-2c9039ed0384	30000000-0000-0000-0000-000000000003	a11a5cec-67a6-4cc8-b558-b79b572b6cef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
814e5fc0-c5c3-4ceb-83ef-24574dc35bff	30000000-0000-0000-0000-000000000003	7500fd86-5c31-42da-950d-8d1e93930d48	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
85a139b2-77ce-42af-808e-b24df0a255e3	30000000-0000-0000-0000-000000000003	6e726600-4a51-4bdb-9e4f-e3be763a195d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
74cd5f74-eec9-4b95-bf80-6ead2d7b5e5d	30000000-0000-0000-0000-000000000003	11a0861a-7699-4845-a42c-3b1367ee6a10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
319462a1-0c8f-48d1-a40b-60daa68feb8b	30000000-0000-0000-0000-000000000003	c86536fc-1ff4-4ea8-880c-b10005328721	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae29da29-9054-4df0-baaf-06f70110ace8	30000000-0000-0000-0000-000000000003	b7ce9a3e-14a2-43f8-a9cf-d5104d1c03e0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
29e35da5-a29b-487c-b844-408711e2dc99	30000000-0000-0000-0000-000000000003	3e204619-4af6-483e-abcc-43b97b42becd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1036b781-fd9e-4e29-92a4-09800439ec7a	30000000-0000-0000-0000-000000000003	abe24d30-8fef-40af-91b9-4bd5b376870a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
109f4ef0-7690-47d1-80aa-1e6306b25767	30000000-0000-0000-0000-000000000003	cb041012-bf12-4fc5-9b99-c35cb36130e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
664c8913-bbb0-4067-98e4-791b58a568a3	30000000-0000-0000-0000-000000000003	743f330d-5d55-4882-9830-0eef26ddc6ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ffd2eaa4-eb72-4cc3-a3a5-d86859087b62	30000000-0000-0000-0000-000000000003	55aa870e-0553-4357-825b-5698faaaaf8c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6aa6ec03-ce10-4781-a1d2-dbc97cc25935	30000000-0000-0000-0000-000000000003	858b4d04-ef7d-423d-8497-a2ec0dfd8442	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5de69df6-6fa7-47f6-a763-4db8fd53ce57	30000000-0000-0000-0000-000000000003	a8e2895d-258b-4254-a10e-831fe2e714ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ccb7a9f7-65d5-463b-9578-beb70ecf1abd	30000000-0000-0000-0000-000000000003	000624b9-a3a7-4443-a28d-42b2444b00f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4f603188-67b5-4db4-bcd5-81e8316d7ed3	30000000-0000-0000-0000-000000000003	45bcebe4-a08b-4d6b-8eb0-ed691406a2f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1c0f2e84-3123-4e6e-bc70-be1285d08229	30000000-0000-0000-0000-000000000003	6d08aad8-3704-4a0e-be38-0e38078235cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7b620f6-7399-460f-b3a2-f2497df24e2c	30000000-0000-0000-0000-000000000003	a8032821-088b-4314-8459-612f42c1f487	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
653680c3-4686-4c19-8763-39e8bc54607b	30000000-0000-0000-0000-000000000003	c3174d70-183c-4fcb-99d9-1bfcfe8c5ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e961fc50-33e2-4a03-a52b-8bb155daad80	30000000-0000-0000-0000-000000000003	4d4f04fb-90f9-4275-88c3-ac7e766fe97f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c79658e8-8fa2-4c6c-9e7c-a4df6747dc40	30000000-0000-0000-0000-000000000003	527a65aa-ce07-4aee-a46d-ad0f74866d6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c9ab1879-dfc3-472d-8296-5164c4da5b57	30000000-0000-0000-0000-000000000003	6aee0a3c-a1dd-44df-be43-95f7b5c47ace	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
98ac806a-c26f-4294-bfb9-8ccfe01d0e7c	30000000-0000-0000-0000-000000000003	cc978377-e26b-479d-a949-1ff2d548523e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6423741a-24eb-4ac7-85b0-6e9403023804	30000000-0000-0000-0000-000000000003	7166f4b6-24a0-4e0b-92db-f25f3438e3ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c30e1ce-12ba-414a-a3e8-0d6b467614bf	30000000-0000-0000-0000-000000000003	962bd56e-d8ff-41aa-9c46-a5316af59693	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8c7dd90e-9882-4637-ba79-32c1de173c65	30000000-0000-0000-0000-000000000003	85b37984-47a5-471c-bf9e-0408075180e7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1def0ae9-0f62-4573-9216-b2107035a224	30000000-0000-0000-0000-000000000003	42937b54-635f-4581-8029-5ed0bb16ec44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cbb2df91-484d-4fb5-92cb-18e1a9784859	30000000-0000-0000-0000-000000000003	dbefc636-5eaa-4161-a097-c619ddac3a86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0d1b5a83-71b3-4a5f-bac5-7a9febb611aa	30000000-0000-0000-0000-000000000003	f62030aa-6e84-4b31-b086-30a0b7c4eb6b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c57b5c6f-c152-4801-ad72-03b8437b6112	30000000-0000-0000-0000-000000000003	5227df64-0d80-417b-9ebc-c14c0c04d128	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a60229d9-3f69-425e-a41a-37c5b66bf427	30000000-0000-0000-0000-000000000003	20ab1b8f-674a-485a-8590-73e7d5ae292b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
afc2bee6-c248-4a87-a035-a1096a6542be	30000000-0000-0000-0000-000000000003	38787e85-eb8a-425e-b1b5-a5ade5c01bd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1420255e-013e-48e0-b17b-bb7e4c1060f4	30000000-0000-0000-0000-000000000003	91f5a6d3-19ca-43cf-b7ba-8e14965abb1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f9a6eff-a188-4200-a5c2-4f9a31fcbcb5	30000000-0000-0000-0000-000000000003	05acdd4f-5c80-471f-a34c-07bd5e02d0d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72885e85-290e-406f-b5d5-4b201c775cad	30000000-0000-0000-0000-000000000003	025d9732-7986-4d78-846f-76be8c90d0b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
84c073a9-3d02-4916-b29a-bbd22bbdeaa9	30000000-0000-0000-0000-000000000003	14466e5f-3545-4b45-8be9-f26579da79ed	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa6a6708-4801-4f20-95d0-2d13391d6767	30000000-0000-0000-0000-000000000003	40b70920-5584-4eb4-b0b9-50119e922276	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
65585a4c-9dc9-4466-826b-a0d6366e4c34	30000000-0000-0000-0000-000000000003	e6de2b73-7e9a-4d2d-b9da-8de2f3cd5e33	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
16494cb0-30c3-487b-b196-d2ad54a3c7d5	30000000-0000-0000-0000-000000000003	1a551a81-b67d-4b22-826d-19b2e6bf2810	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd5b4f22-795a-40f9-a294-d6ed0203c39d	30000000-0000-0000-0000-000000000003	d494f6d5-d19f-4d8e-9266-3e5d4d67f828	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a102cec7-6c32-41b9-8927-02bff2d9a2c6	30000000-0000-0000-0000-000000000003	5bf1c10a-60b0-48f6-a37a-681acf92e2a1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a5a03333-c0cf-424a-a238-7c7bd64bde83	30000000-0000-0000-0000-000000000003	a414f562-2b3b-445a-b0fc-afea7d7cbfcc	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5cdf1389-92f1-40c2-8df8-241ee2abf832	30000000-0000-0000-0000-000000000003	0aa4022a-1732-4330-897b-53453b75e115	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0b7f2822-8e81-44b2-99d4-b5612f182b6a	30000000-0000-0000-0000-000000000003	ae8e38e4-2f9a-4d41-ad7a-5ad643adeb6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a8e9cd34-b5ac-4bab-9283-11765693f357	30000000-0000-0000-0000-000000000003	0ca94e61-7f33-496a-a49f-fa184ff7d1b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c64fcc90-a3ea-410c-8c84-87fae7dcb735	30000000-0000-0000-0000-000000000003	93dcca17-ffa9-4284-8e39-e3fa24c291d0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9e0790dc-0cfd-4149-aae9-0756add075b0	30000000-0000-0000-0000-000000000003	68231644-ad44-4aad-bd85-f0d480778e43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc351ee3-3d14-490b-bff1-50075f061551	30000000-0000-0000-0000-000000000003	5697928c-b0fb-4e50-b13e-b20e97ccb19e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a67d62a-d18a-49e6-bb4b-e56b6a8ac596	30000000-0000-0000-0000-000000000003	ae99d29a-8674-4d6a-939b-48917ec20165	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e58edd40-25c1-4497-a986-5b7e480e1c99	30000000-0000-0000-0000-000000000003	71ac72a3-b543-4caa-b218-bf8de4d7df91	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
29093fda-8d89-402a-b2a5-cc41c2dca7c1	30000000-0000-0000-0000-000000000003	b593be1b-8a46-4f14-860f-b4ce7517c027	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e25af11e-a859-42ea-a517-a0c4f5554089	30000000-0000-0000-0000-000000000003	e17e8dd5-44f0-410e-b016-45a038847a8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2749cb41-579d-40a8-8fac-fcafcf36fd08	30000000-0000-0000-0000-000000000003	86ff66f1-d058-4002-bfe4-21d679c46e05	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b5cfea9-1a6e-498e-87dd-1a4dd0b861ad	30000000-0000-0000-0000-000000000003	047d7341-7b43-4ba1-bc88-fadc3b329e52	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ea2f4a7f-9e7c-4265-bb26-0096e6d3847f	30000000-0000-0000-0000-000000000003	cd27e8f1-921b-4dab-838b-0ddc201f9127	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
733e017d-276a-4138-9a29-cc2acd88831c	30000000-0000-0000-0000-000000000003	5f9d8bac-21c6-4473-84bc-2d2d0f6536f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2fb34d85-26d6-4abb-81bb-b99bfa312d43	30000000-0000-0000-0000-000000000003	04df5331-112d-4d6c-9a56-7275aee8ab64	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4a25472e-7e8f-4ce7-99e8-175662c67091	30000000-0000-0000-0000-000000000003	129cb3fb-2386-43a4-b74a-2c81c400ef43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f7d3820f-e798-4c0e-b48a-82d0941fe70b	30000000-0000-0000-0000-000000000003	c5f6cd5f-cecc-46f3-bb4a-659c20974b27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
926639fc-f4e4-4b59-927d-a7c3b220fd7c	30000000-0000-0000-0000-000000000003	74b84b1b-81a3-44be-9c41-2b180cdc6642	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0b4ad50-823d-4fc2-9417-c0efd36cb76b	30000000-0000-0000-0000-000000000003	51529f89-5613-4592-8a09-ee4bf902eb0f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d00b6dab-cb33-4b6d-9ea9-1eff187b046d	30000000-0000-0000-0000-000000000003	c0994526-32f7-40bd-a0b7-1a7c67420b82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
97fb201f-6654-4694-9a52-9842bea61ca9	30000000-0000-0000-0000-000000000003	b8b760c4-6e5b-45d7-9845-c015dfcc489a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e2deb399-0945-42a2-a098-1e0aae2e9ae3	30000000-0000-0000-0000-000000000003	ac3d3f5c-5153-4dc8-8840-035bba54c16b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
762fa3cd-15af-4e88-b9c3-12ff31635140	30000000-0000-0000-0000-000000000003	7ed746b0-3759-4264-b503-c932dd6d33f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0bb2d7ab-a7bc-4a06-9ec3-6b0f1ce85c60	30000000-0000-0000-0000-000000000003	54873e28-fa11-49b5-8fc4-3f2d30f5df84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
766e2304-0358-4118-a2d4-622d5fe39be4	30000000-0000-0000-0000-000000000003	5c60a119-5c80-4e0a-b6c0-c0a8d339a9d5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
404d7ff8-25ac-45ee-b0f1-5bde9475080a	30000000-0000-0000-0000-000000000003	47187efc-a9e1-4ada-bf93-8b524f3e1f57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
71b2d290-857a-45a2-b613-804395eb78ed	30000000-0000-0000-0000-000000000003	2664f781-a30c-4b6b-9aae-3793341e55ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f5842e5b-1c04-4ebf-9a72-c89ed0b0fd02	30000000-0000-0000-0000-000000000003	ffac4eb6-849b-4324-b14c-f6687f23729c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec6fe0d6-18a6-4a6b-bf47-33c61a10b8d4	30000000-0000-0000-0000-000000000003	a43b4c8a-3fa9-4961-83e4-b0e9c7d62e90	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
df64f56c-d1f9-4b4a-876e-06160c8da4bb	30000000-0000-0000-0000-000000000003	b2e3a40d-742e-4d61-9cb3-efc5f73b3c35	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1ad5ca81-39f4-4492-8a9a-7180a73a5dc8	30000000-0000-0000-0000-000000000003	a8d6c4c6-81a2-40fa-8752-07e79509a77c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cb89392e-a84f-4b9d-a2d9-b7632ac28181	30000000-0000-0000-0000-000000000003	adf62f84-c00d-4dcf-9b8b-e63331afcbe3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e10b708-2302-45be-ab26-10d920302aaf	30000000-0000-0000-0000-000000000003	a1373e81-05e6-42c9-a760-a0bfb9587b9f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8050aa76-ae32-4a5b-86fa-e97f9eb273e9	30000000-0000-0000-0000-000000000003	9b93d58b-d85c-428a-a2b1-58b0354a9dc1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ebf151e-4005-47ac-b7aa-f17a6c879884	30000000-0000-0000-0000-000000000003	3fe3d59d-c14c-4c39-83ac-7c86eb14b369	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b86b028f-ca82-4513-8653-8b554978cb17	30000000-0000-0000-0000-000000000003	ec9b1851-fb1b-4ec7-8c72-e5ca2a02b17b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4d97180a-0864-4748-a205-d9f715feead8	30000000-0000-0000-0000-000000000003	71d4413f-d6bf-453c-bfd0-ca224d6710f2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
99662ad9-ab75-4639-b1e8-cf61e0d2930c	30000000-0000-0000-0000-000000000003	0bf5b833-19ea-4d78-91e9-0894f75b6ce1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
327fb26f-697c-4ba3-9a62-674da4a8917f	30000000-0000-0000-0000-000000000003	ac4482ec-0777-4a02-8445-09b9d13e1c7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e302ff6c-f73c-427f-869e-c097e6880ded	30000000-0000-0000-0000-000000000003	c3efa356-206d-461f-9baa-ddcfbbc5c151	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6632b62e-4ca8-42e5-ac65-7becfd113bb9	30000000-0000-0000-0000-000000000003	43f2017b-a7b4-4528-8917-e47ce7ba3ff1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80073d4f-a724-4965-a42e-97e67f2d6162	30000000-0000-0000-0000-000000000003	5d7be33b-cce0-4614-98cd-9fb3db7c6ffe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9f3d5049-7af0-4e51-a312-62f96c4e6441	30000000-0000-0000-0000-000000000003	5a3d559b-6237-4471-b7ea-fc323896703c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d7700378-0381-4106-9879-2c23fe2a4e35	30000000-0000-0000-0000-000000000003	794f18b5-990e-4d6f-8953-83e9f915a233	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6293dd17-31d2-4506-b739-9dcb5ef7eae6	30000000-0000-0000-0000-000000000003	97e168ce-ebe5-4e00-b2b7-af293cbe6709	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8edd3b22-285c-4145-bba0-73cc6c7e25b5	30000000-0000-0000-0000-000000000003	99da9f53-01e3-412b-ab02-c6b05f210969	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
df4d9276-d24c-48a5-bd46-9381f05b1d62	30000000-0000-0000-0000-000000000003	2d05f732-2592-4a06-b0b1-ab5820aa5d7c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fbc7d018-9a2a-4bfa-a04c-b8a30536d04d	30000000-0000-0000-0000-000000000003	aa717406-01b2-4be5-95ab-74a97c09966c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
41cd0a7c-1e8c-430d-be14-6c71459323b3	30000000-0000-0000-0000-000000000003	1e21dcc4-f8b9-4e8e-b96b-1f3695ef4d5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a696248b-90c6-45ad-9e8f-a535c60be002	30000000-0000-0000-0000-000000000003	bfd414b1-62e4-42ec-97f6-1de971893a27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
883b1b64-015f-4def-a8cf-370999dc297c	30000000-0000-0000-0000-000000000003	ab8c4925-5f86-4308-9509-012b7525be32	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9b5d9f48-7a52-4f81-b013-575a7542c6ed	30000000-0000-0000-0000-000000000003	36b4aeb5-b6a0-4d74-bfbb-94c6854bc1f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4845391e-a32c-4599-8a12-94e50b7f4087	30000000-0000-0000-0000-000000000003	f7c417a4-dbdd-4022-9cd1-6a30e304a82b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef675b97-a79f-4f3c-9a1f-22c95e427219	30000000-0000-0000-0000-000000000003	3b4b5204-c3b8-4891-bc94-4dd09a35bed3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cdd0bc2d-8c35-4b24-9239-7784972925cb	30000000-0000-0000-0000-000000000003	507a9dd5-8db8-4c2b-83ab-1c7b528711e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d041499d-f343-4720-8535-2b02d9d09a5f	30000000-0000-0000-0000-000000000003	b605856a-d738-4dfd-a22e-8436c3bb8bae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6a497a18-6e56-4081-ac68-cc8f37c37818	30000000-0000-0000-0000-000000000003	dbcc9104-ae55-411b-b938-dda042dfbe0e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a160f933-101f-4eab-b0bb-bbd5e7abb1a6	30000000-0000-0000-0000-000000000003	18d8badd-1df5-4c2f-9968-abe9b4e6eeb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9ae22a92-9a05-4fe4-82af-30e9a04ff22e	30000000-0000-0000-0000-000000000003	80bf8598-5f04-4054-b79b-ef163f349aa2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4c175c29-888a-40ef-8103-15887b277447	30000000-0000-0000-0000-000000000003	aeae6e54-d3c0-4446-bc12-42fe777d6cf5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4b4a8d09-5f7f-4eda-9e3c-f762b1cce5a7	30000000-0000-0000-0000-000000000003	f0ce63a3-be21-40fa-b339-845707017413	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0b1fe675-011b-4062-ad2d-444792248a35	30000000-0000-0000-0000-000000000003	b79aa573-a1d6-42f1-937a-a66e7fa5e988	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
813f2efc-344c-4ec3-913c-9648c60c9ad0	30000000-0000-0000-0000-000000000003	f0c19083-0882-4547-9cab-b99d326afa98	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
416a12d9-8ac5-405f-9a52-baeab4496583	30000000-0000-0000-0000-000000000003	36c3931d-52e4-4ff9-abe5-5a8357fc9f1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
53ae03a7-fe2a-4631-bb6c-261f8966aea1	30000000-0000-0000-0000-000000000003	2ca8ec87-6867-48f5-86da-f955278edaf0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
390cf5af-8a85-42b3-9c5c-276ef8edc2bc	30000000-0000-0000-0000-000000000003	930e32f1-d5a7-43d8-824a-7b889f9ee59f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4030e4a6-9ae5-4ee4-a552-bfdb95676891	30000000-0000-0000-0000-000000000003	8b3b1738-9d8f-461d-b206-8ff4930e471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
19bb6116-4a7b-4705-ba68-9794c6babf6d	30000000-0000-0000-0000-000000000003	9238bfcb-8009-41cc-bbce-8efc44b909f4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1ecb42e6-0a86-4370-8aa7-af19354837f6	30000000-0000-0000-0000-000000000003	c151e12f-1830-45e8-9e5c-6d6b7fc7d1c5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0440e288-0caf-47ca-8050-7552d8d44a79	30000000-0000-0000-0000-000000000003	13147579-efd2-4305-9feb-7710b5be7c9e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
28138265-7c26-479e-a40c-8d5e0c9af860	30000000-0000-0000-0000-000000000003	6a4f14eb-e623-4702-aefd-e9ef01100579	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b64f627-1934-4ac3-b32c-df75c1ca6eba	30000000-0000-0000-0000-000000000003	146bac6a-0f6f-43d7-b347-4e523fd0ad82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6109e387-1ecf-4ada-8ab1-ad25068d9979	30000000-0000-0000-0000-000000000003	20fc3f33-3ee3-4f93-94b0-ec413116623b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fd4490ac-d0d0-491b-abd6-2479a41b0a71	30000000-0000-0000-0000-000000000003	4885a1bc-c56a-4b34-b1d0-bd82a4701b5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33fe19d5-7b89-482e-b86f-42e1d9254429	30000000-0000-0000-0000-000000000003	c5e54fe8-029a-4ff0-bf9f-b4b0ead8db71	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6d0cd501-1a03-4526-933c-92caebb27ab5	30000000-0000-0000-0000-000000000003	4718ebfc-3a17-4a2c-997a-f7867af5d20b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
19ba65c8-d81a-4ac1-a910-8110c5a45716	30000000-0000-0000-0000-000000000003	2b8af564-b416-4640-ae39-41dfcecccecd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ff875fc8-d28e-491e-b109-e228dee198e4	30000000-0000-0000-0000-000000000003	7c4c2bcd-b9e1-46d6-86f8-a6709071f42e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8a5c3417-ffef-45a0-adef-099b976bd4bc	30000000-0000-0000-0000-000000000003	587cdf5d-3aa6-49e8-9057-65486c7336c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f6b05c7e-b3ef-45d3-a220-a9b15c12273b	30000000-0000-0000-0000-000000000003	22efdb31-1e45-44ff-9f59-767eca7cf65a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
625e180b-2e15-47cc-9948-bece16d0dd13	30000000-0000-0000-0000-000000000003	3487115f-c518-4dd8-89e0-cf155c3e48c9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c656ce99-5b84-4583-9381-372864e5a6c2	30000000-0000-0000-0000-000000000003	69569a5f-01bc-4ed7-aac7-812bc1dfecd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1a5b56b8-8e2b-4905-b0d8-18d1291e8c8a	30000000-0000-0000-0000-000000000003	2d4823a7-baa8-41b3-898d-ffb8ca2b21ff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
574fd509-4ede-4262-84a9-646f4dd507a2	30000000-0000-0000-0000-000000000003	d636de8f-c3ac-4b74-b8ef-7692f6e8a0c6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f9cc183-3075-4b3f-aade-d3870642f80c	30000000-0000-0000-0000-000000000003	450b8a49-9926-4857-b2cf-c5579612bef9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
122893fa-ae03-4e5d-8d83-34bce8defefb	30000000-0000-0000-0000-000000000003	ff225bee-30b4-422b-9ced-f5b64ce80633	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c374041b-dcdf-4fa7-a26c-6413a4142c42	30000000-0000-0000-0000-000000000003	80c4f6e7-44dd-4c45-98c3-5389fd3e24ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3d3e9a16-e126-49c7-8500-d3bab55d180d	30000000-0000-0000-0000-000000000003	951657e5-27c1-4f6a-98a1-7bdbcef1ffbb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
02009cd0-2749-4343-8283-35a115c7ab0e	30000000-0000-0000-0000-000000000003	6232079a-2202-4ed6-a2ef-bce302635917	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
62270ec7-6536-4523-9608-a49ed8ba3b98	30000000-0000-0000-0000-000000000003	c618ca05-0282-4ee8-8deb-0451ccd633e2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
58e6b1ba-afe2-4164-b013-f6add843b097	30000000-0000-0000-0000-000000000003	2a2ba21a-1bbb-45d0-b90e-b233271102b5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f9da832a-ae03-4625-972f-cfde294c5279	30000000-0000-0000-0000-000000000003	84d0ae41-80a2-44d9-bdd7-9badfe2cf9da	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3beaa5eb-e023-44bf-bb2d-733f4042c944	30000000-0000-0000-0000-000000000003	7d72292a-0ff8-43f6-b3cb-dd1b3efd0961	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
902e1ecf-f30a-4e4f-8d93-d6f816de0ce8	30000000-0000-0000-0000-000000000003	6874bcb6-7251-4a56-afaf-4a5e310be0dd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3cdad1a9-a0ea-4359-b4c9-d1df79de6804	30000000-0000-0000-0000-000000000003	aebd8f03-95ab-4c17-ac51-9c7e9f3c96e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
00f0f7a9-326d-4eb0-b4a9-fc938b4ee30d	30000000-0000-0000-0000-000000000003	d3b5f581-e820-4fd9-9aef-8573ca8b0040	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9e1506c3-9a54-4364-ace4-62f382d0ccae	30000000-0000-0000-0000-000000000003	281af0e1-953c-444a-a81d-f55c31e32157	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
afee9c81-e8f4-4861-b3dc-be176b71bc5c	30000000-0000-0000-0000-000000000003	4ecf5f3f-06a3-40c0-b9a2-df988b10697e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef401c0e-59f4-45ec-ae7a-1702991abe63	30000000-0000-0000-0000-000000000003	5c9a7807-2405-4860-97cd-496d6a0bb711	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
55f41872-77fa-4839-ab74-05953aa9d784	30000000-0000-0000-0000-000000000003	9a2f91a4-2741-4d30-8683-1a1458d65c75	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1902c8e3-fbb5-45d6-8a47-79293a1b60cf	30000000-0000-0000-0000-000000000003	e7acf0c9-5335-4f9f-a9ee-60dd05de6855	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7580f424-c091-4aed-a0b9-f287562b3dc4	30000000-0000-0000-0000-000000000003	9450b4b5-5da6-46f2-9b41-c459d7544c49	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cef91f5c-05a5-4f24-9b1f-85846459bb61	30000000-0000-0000-0000-000000000003	9f78189c-9ac2-45e6-baa6-0a3bd4d83002	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a805bed-6e04-49e3-90fd-56b7a02c4cc2	30000000-0000-0000-0000-000000000003	737320f4-5f74-4d8f-90cb-c40ba20225f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5260a0e4-8206-41dc-9086-17a8664fa1c2	30000000-0000-0000-0000-000000000003	124dc60e-d42a-48d6-a673-a6506b797782	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1c89746b-2157-4b53-a675-0b0102be1cc4	30000000-0000-0000-0000-000000000003	22185dcc-ed86-48f6-8af3-d37511d5289e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
02cb345d-1833-488a-a6cd-f284581c568e	30000000-0000-0000-0000-000000000003	c5f5c4a2-8b82-4d50-be27-5a9ede9e0012	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ba679f1b-1016-455b-8908-b9366a7af646	30000000-0000-0000-0000-000000000003	ec0babf2-7c8e-4da4-8269-839eb8cecc6f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3e8ace05-3a3b-407d-ac3e-5eb7affb627f	30000000-0000-0000-0000-000000000003	b33d4419-1dbe-4b25-924e-a3c5abfde407	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
139d593d-c63a-493d-9857-76196a1d5a13	30000000-0000-0000-0000-000000000003	7d650375-1778-4c88-a6f7-c28a33534c8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c5c89c0-0a9c-4e33-aec0-3a23a98b5a3d	30000000-0000-0000-0000-000000000003	e8ba3409-cec0-4c0b-bfe0-311426fdce37	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ed0a0f7-26df-48cd-ad9d-f05f93dc624a	30000000-0000-0000-0000-000000000003	ab003347-c5a0-4e5a-ae73-9398be2077a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
45603445-9eaa-4faf-9e6f-6a05874faf80	30000000-0000-0000-0000-000000000003	18b00f71-49ee-4043-8f62-09279422ab11	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cb458999-be17-4348-bb70-e9f92e09451e	30000000-0000-0000-0000-000000000003	f1f91dc0-98c4-49ce-b371-8ef4dcd0f85e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
773c3f1e-eacc-4b25-bb85-7e8e6f6e1289	30000000-0000-0000-0000-000000000003	c19a5f28-d85c-4107-93b0-2d0f4292ac86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
58d4b3ff-cbe5-4470-9d3c-eead01f5b013	30000000-0000-0000-0000-000000000003	0ea5bed8-3f62-47ec-9731-ba3759814e18	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ea47ec69-204d-4587-b7a8-98dc3aebdb42	30000000-0000-0000-0000-000000000003	35e6b080-3a95-444f-80a0-4eebbad3f8f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
42d9ee04-9b2c-4d6c-a558-49a7a59d6811	30000000-0000-0000-0000-000000000003	b04178b8-7b5d-4371-8843-2e147331b74c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7405982e-7b2a-4ceb-9e83-e7b096d0eff8	30000000-0000-0000-0000-000000000003	89b87564-64d7-4bf8-9261-14d4a7c0da87	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c8877435-7cf7-4132-94be-75da325f9fd4	30000000-0000-0000-0000-000000000003	66991c98-69c1-4cca-8284-8ca2658c978d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eaadb6ca-0331-4fb3-9f2d-b6593b48f347	30000000-0000-0000-0000-000000000003	f3ef20d7-367c-466b-bd81-ee1cf0b4f2a0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
74ac1c0f-238f-4aa5-8a5c-6b3156a125d8	30000000-0000-0000-0000-000000000003	96530780-06fb-4909-b7d5-7e87b8570c4d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50f893ac-f2f8-4cd4-b212-d9f9d39aabb9	30000000-0000-0000-0000-000000000003	3a3e7bd6-0d56-4dff-9f46-1c7e94ba21a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
88f1204e-cdde-40fa-b63a-ba0eea7a7b96	30000000-0000-0000-0000-000000000003	d788d186-635b-4256-9d8b-166b6d3af7b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8fc02a8a-c1a5-45e1-ae87-709e7501f7bd	30000000-0000-0000-0000-000000000045	f52add5b-57a5-4e73-8216-3729d3322315	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fcde6a74-c7d5-49cc-81d4-c0c567435d4b	30000000-0000-0000-0000-000000000045	babe9ea2-3ee3-4a61-81d7-7259079b441f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fdfb6625-fe8f-41e1-bd24-1f5423eb5831	30000000-0000-0000-0000-000000000045	fd947925-54e8-4dd6-acba-20d2e7dfa067	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
47dca23c-fad0-4fb6-accc-bebbefefe638	30000000-0000-0000-0000-000000000045	a64e461f-7237-4074-9eee-b68ba7cb82ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
10c003d9-496b-4d63-ac61-7880983f54c0	30000000-0000-0000-0000-000000000045	f17718f9-5716-44f0-87dc-ad037c68f166	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
989f7940-a7c0-4a9a-b89f-3013b663dff0	30000000-0000-0000-0000-000000000045	e48d461f-ddef-4a17-bd93-466de7caed23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f248a9d2-b91a-499e-816a-d8a8504fcf1e	30000000-0000-0000-0000-000000000045	68103054-3055-4297-9cfb-ebe7b5099d8f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2cc337ea-2266-4c8e-acc0-4c661519f6da	30000000-0000-0000-0000-000000000045	070900e4-7f56-4a11-a3d3-ca7c67b7a96c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
42d6f8a3-43f2-49d9-8b25-b5055f11dd56	30000000-0000-0000-0000-000000000045	3612a7f5-a4b1-4f70-8834-33698557471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
acbed83d-79a4-4bff-a6f7-d88f54e62eb3	30000000-0000-0000-0000-000000000045	68bba9a3-b542-4a30-8aba-1e37be020ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b67b9850-1dae-4ab6-813a-b7d07c8cccc4	30000000-0000-0000-0000-000000000045	bea1330d-6bab-4841-a6e4-9397ce7d5110	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e026ef75-c03b-47ab-8922-48c6b2999a76	30000000-0000-0000-0000-000000000045	7edaeb8a-3436-4ef4-a13c-29e8826c140a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d9ae697c-c45a-4dd6-adf2-20c14e5f82ec	30000000-0000-0000-0000-000000000045	ea925bae-201c-4f4c-899e-32ccaa1106b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56af327d-721e-4aba-b9ea-db18e30a5e0f	30000000-0000-0000-0000-000000000045	5cac084c-73a9-4bd2-8237-64b0132327e5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4a27095-d66c-4c3e-aa1e-c90dadbfec6b	30000000-0000-0000-0000-000000000045	d7265537-b064-4b06-960d-70daae9182e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9eb062fd-8a0a-48dc-9e26-5aea33e38d3a	30000000-0000-0000-0000-000000000045	634a066c-42bf-415c-977a-82376cfb11ba	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ad9a79db-9691-4363-81ac-c8f97222f9fa	30000000-0000-0000-0000-000000000045	456134a1-fa6e-4e2f-8d0e-a09797091ba8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
45aab782-7f59-454e-8851-2e11be69b1b4	30000000-0000-0000-0000-000000000045	7551f6b1-f9fb-4c4b-9088-d3d7cad5c272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
135c2790-3c8d-4d66-8de7-4c4847c1ecdb	30000000-0000-0000-0000-000000000045	ec93c974-86ec-432b-91ab-82d32d41f87e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d56c42b-22a3-48ba-8412-9cdb68a876e7	30000000-0000-0000-0000-000000000045	1843e3d7-72eb-4071-97f3-fc728f613433	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b5d737bb-9438-4644-aa0d-36a59c63f94b	30000000-0000-0000-0000-000000000045	2e9883f4-fef9-4801-aaeb-9847c127a70e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee0b8bbc-3489-4ec7-a3d3-65a0609a5386	30000000-0000-0000-0000-000000000045	de1baec3-a343-4cdc-8367-d8d6dbaa78eb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1815143a-76fe-455e-bfd8-b5e0cc218a48	30000000-0000-0000-0000-000000000045	feaebaf0-d05e-443b-9862-aa6143714411	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
24bcb1ea-e6b4-42a5-bd07-9d2c0f5b28be	30000000-0000-0000-0000-000000000045	b9ec1f9e-af93-425f-837a-40949cf77b70	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ba80ca8e-7331-4296-a13e-f63579d6d66d	30000000-0000-0000-0000-000000000045	600a4c18-4a87-4040-8fa0-1f9b3d2fcb62	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
39b41eba-1bc1-4323-88f9-e66197662852	30000000-0000-0000-0000-000000000045	d82b57d6-7c41-4518-9e7d-7230979936ce	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7faacc12-fea9-41be-aa63-f6a6a035f434	30000000-0000-0000-0000-000000000045	5fe88897-2f3d-4ef4-a478-f5054c3e2d7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b65dcf65-a2cf-4527-8565-b79519abbefb	30000000-0000-0000-0000-000000000045	4343711d-adf5-49d4-a227-7ef966e02423	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
64fe0cb6-5f53-4a62-8337-50e97789b09d	30000000-0000-0000-0000-000000000045	632955da-9cd5-4d0f-bcd1-f6e4096787f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fd4db33d-cdfa-4d17-b95e-572f4ff6df15	30000000-0000-0000-0000-000000000045	0309b085-7150-4fdb-9de7-ad4cd26748d3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
677274a4-854b-4028-a792-f1b29c22836d	30000000-0000-0000-0000-000000000045	2d4df240-a256-4609-b816-4828510605ca	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e8b2827-9ee0-4264-af0b-3c1c8eb0cb99	30000000-0000-0000-0000-000000000045	a11a5cec-67a6-4cc8-b558-b79b572b6cef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1a7a955d-fe75-4719-b737-0999bb54f5e6	30000000-0000-0000-0000-000000000045	7500fd86-5c31-42da-950d-8d1e93930d48	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc1b8a8b-0ba5-4b9e-a879-7e3b53b749c7	30000000-0000-0000-0000-000000000045	6e726600-4a51-4bdb-9e4f-e3be763a195d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d5a80d2f-69bd-42fc-b6fc-72341620ee8c	30000000-0000-0000-0000-000000000045	11a0861a-7699-4845-a42c-3b1367ee6a10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
46bb7cac-fddd-48c4-a7bf-fc555ff3a4f2	30000000-0000-0000-0000-000000000045	c86536fc-1ff4-4ea8-880c-b10005328721	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8ccd13de-5fa1-4395-876b-0d170f05cea8	30000000-0000-0000-0000-000000000045	b7ce9a3e-14a2-43f8-a9cf-d5104d1c03e0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd8218a3-b65c-4b5f-b5df-9f2177e4372b	30000000-0000-0000-0000-000000000045	3e204619-4af6-483e-abcc-43b97b42becd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4eb5ac4c-7c31-4433-93e7-9527c30cf587	30000000-0000-0000-0000-000000000045	abe24d30-8fef-40af-91b9-4bd5b376870a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
12e74a55-a18b-4353-abbc-9f843f0512b8	30000000-0000-0000-0000-000000000045	cb041012-bf12-4fc5-9b99-c35cb36130e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a0e79630-112b-463b-9d88-440d7fe9bd25	30000000-0000-0000-0000-000000000045	743f330d-5d55-4882-9830-0eef26ddc6ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c3e4c53f-e48d-4bd4-84a8-cd385d2ae9bc	30000000-0000-0000-0000-000000000045	55aa870e-0553-4357-825b-5698faaaaf8c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
af2cd34a-039d-4cef-bc2e-92206b7967dd	30000000-0000-0000-0000-000000000045	858b4d04-ef7d-423d-8497-a2ec0dfd8442	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae295ff3-743e-425a-af59-ff10dcf2ca2f	30000000-0000-0000-0000-000000000045	a8e2895d-258b-4254-a10e-831fe2e714ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
835968c5-df75-4f97-983b-bfe7dbdb6c01	30000000-0000-0000-0000-000000000045	000624b9-a3a7-4443-a28d-42b2444b00f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
239531dd-128e-49c7-a29b-2b10a4b70a79	30000000-0000-0000-0000-000000000045	45bcebe4-a08b-4d6b-8eb0-ed691406a2f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f96fccbb-92b3-4103-8e23-000b692099e0	30000000-0000-0000-0000-000000000045	6d08aad8-3704-4a0e-be38-0e38078235cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8001bc8-d6cf-447c-9f9d-96fd557a86dd	30000000-0000-0000-0000-000000000045	a8032821-088b-4314-8459-612f42c1f487	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b0cd9483-6590-42c2-8239-352c0a722888	30000000-0000-0000-0000-000000000045	c3174d70-183c-4fcb-99d9-1bfcfe8c5ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cb64b6ba-afaf-4933-9a43-6cf340147fa7	30000000-0000-0000-0000-000000000045	4d4f04fb-90f9-4275-88c3-ac7e766fe97f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1a90e337-5616-48e7-b7c7-ea911bbea912	30000000-0000-0000-0000-000000000045	527a65aa-ce07-4aee-a46d-ad0f74866d6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
269c68cd-c910-429f-a207-572456ab237f	30000000-0000-0000-0000-000000000045	6aee0a3c-a1dd-44df-be43-95f7b5c47ace	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aefefcbe-862a-42f4-8c05-fca4fb3a08d6	30000000-0000-0000-0000-000000000045	cc978377-e26b-479d-a949-1ff2d548523e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fac42f21-b4eb-417b-b7c5-1e0f0bb5b385	30000000-0000-0000-0000-000000000045	7166f4b6-24a0-4e0b-92db-f25f3438e3ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a2255e0-b337-467f-927b-3cd86f44ef46	30000000-0000-0000-0000-000000000045	962bd56e-d8ff-41aa-9c46-a5316af59693	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
09660238-8d1a-479f-991e-c035e9d57aca	30000000-0000-0000-0000-000000000045	85b37984-47a5-471c-bf9e-0408075180e7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4334e6dc-efa5-41a6-8744-d2fdcba0abe5	30000000-0000-0000-0000-000000000045	42937b54-635f-4581-8029-5ed0bb16ec44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
58811c18-22df-4891-a47d-53436975af90	30000000-0000-0000-0000-000000000045	dbefc636-5eaa-4161-a097-c619ddac3a86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
87af9a4f-4281-4e4f-8ae1-7db29e8d82b6	30000000-0000-0000-0000-000000000045	f62030aa-6e84-4b31-b086-30a0b7c4eb6b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
76c873db-d0ee-41c6-8433-add1036e0221	30000000-0000-0000-0000-000000000045	5227df64-0d80-417b-9ebc-c14c0c04d128	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c75209e-a16d-4814-9dd6-afac344af4c2	30000000-0000-0000-0000-000000000045	20ab1b8f-674a-485a-8590-73e7d5ae292b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de9b2702-e375-4390-b6eb-d5fdfc4519ac	30000000-0000-0000-0000-000000000045	38787e85-eb8a-425e-b1b5-a5ade5c01bd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b97dd552-19b7-452c-905a-8a982031e4e0	30000000-0000-0000-0000-000000000045	91f5a6d3-19ca-43cf-b7ba-8e14965abb1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50fc1360-865c-4bcb-bf40-1054d7584707	30000000-0000-0000-0000-000000000045	05acdd4f-5c80-471f-a34c-07bd5e02d0d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
63019c3b-996e-4843-abe6-699035333ae8	30000000-0000-0000-0000-000000000045	025d9732-7986-4d78-846f-76be8c90d0b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c3c16da6-0f8f-443c-af7f-646900d256d2	30000000-0000-0000-0000-000000000045	14466e5f-3545-4b45-8be9-f26579da79ed	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eb017caa-9304-4e65-b4fb-a0e6c7ed745e	30000000-0000-0000-0000-000000000045	40b70920-5584-4eb4-b0b9-50119e922276	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2103a759-1b59-4ef7-8b31-64ed37d1b551	30000000-0000-0000-0000-000000000045	e6de2b73-7e9a-4d2d-b9da-8de2f3cd5e33	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5456b276-6d7a-4075-ac59-d1d939e238a4	30000000-0000-0000-0000-000000000045	1a551a81-b67d-4b22-826d-19b2e6bf2810	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56797c7f-ee12-433d-b16f-221531f0946e	30000000-0000-0000-0000-000000000045	d494f6d5-d19f-4d8e-9266-3e5d4d67f828	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9effdbc1-7a44-4a02-9fe6-f49fdf47dcb0	30000000-0000-0000-0000-000000000045	5bf1c10a-60b0-48f6-a37a-681acf92e2a1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8afd884d-e6b8-47c9-b699-21042dc28316	30000000-0000-0000-0000-000000000045	a414f562-2b3b-445a-b0fc-afea7d7cbfcc	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
005d2596-a6b9-4e00-b29f-059585eb08ba	30000000-0000-0000-0000-000000000045	0aa4022a-1732-4330-897b-53453b75e115	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4812f3f4-ffea-4d57-9f3a-5457c572c9d3	30000000-0000-0000-0000-000000000045	ae8e38e4-2f9a-4d41-ad7a-5ad643adeb6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
690e4ed0-6f83-4ad4-b926-d52d2e18fe20	30000000-0000-0000-0000-000000000045	0ca94e61-7f33-496a-a49f-fa184ff7d1b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd77d9e1-a26b-45bf-96df-57a6b5040306	30000000-0000-0000-0000-000000000045	93dcca17-ffa9-4284-8e39-e3fa24c291d0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ecc5c6d5-d4af-4380-ade5-18de5186077c	30000000-0000-0000-0000-000000000045	68231644-ad44-4aad-bd85-f0d480778e43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d711106a-3244-44ca-817d-969f2dda7649	30000000-0000-0000-0000-000000000045	5697928c-b0fb-4e50-b13e-b20e97ccb19e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
30986ac2-fbb1-41b2-9275-e443f9c00147	30000000-0000-0000-0000-000000000045	ae99d29a-8674-4d6a-939b-48917ec20165	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec9fa37c-9156-467d-a5ac-e34c7b1c6a4d	30000000-0000-0000-0000-000000000045	71ac72a3-b543-4caa-b218-bf8de4d7df91	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33918ed2-b5ec-437b-8c6b-c3c1ceb86b78	30000000-0000-0000-0000-000000000045	b593be1b-8a46-4f14-860f-b4ce7517c027	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bf56cf73-dac3-4341-916b-747b9ef1ab1f	30000000-0000-0000-0000-000000000045	e17e8dd5-44f0-410e-b016-45a038847a8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f528a12d-82cc-4621-bf50-450d0a33ea91	30000000-0000-0000-0000-000000000045	86ff66f1-d058-4002-bfe4-21d679c46e05	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
75afbd46-5643-43b9-a17e-cbc1730aeacc	30000000-0000-0000-0000-000000000045	047d7341-7b43-4ba1-bc88-fadc3b329e52	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8f347016-a950-4c5b-9b51-571098a1d15e	30000000-0000-0000-0000-000000000045	cd27e8f1-921b-4dab-838b-0ddc201f9127	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
53934066-b00c-4c80-a860-da08f4cf0833	30000000-0000-0000-0000-000000000045	5f9d8bac-21c6-4473-84bc-2d2d0f6536f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5f228ddf-fe94-46ac-b5ce-52401050e6bb	30000000-0000-0000-0000-000000000045	04df5331-112d-4d6c-9a56-7275aee8ab64	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c0c7a723-f4a1-497f-a1bf-2a11ab393eb5	30000000-0000-0000-0000-000000000045	129cb3fb-2386-43a4-b74a-2c81c400ef43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef9086ae-ad3e-45da-8ad5-844952947ae9	30000000-0000-0000-0000-000000000045	c5f6cd5f-cecc-46f3-bb4a-659c20974b27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d99ca6a9-4bdc-4059-8cc3-612aa483026f	30000000-0000-0000-0000-000000000045	74b84b1b-81a3-44be-9c41-2b180cdc6642	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
25e8cff0-bfd4-4bc0-9bf8-f89a9bd91213	30000000-0000-0000-0000-000000000045	51529f89-5613-4592-8a09-ee4bf902eb0f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c34867c7-3cc8-4fc9-89da-249d8134f49e	30000000-0000-0000-0000-000000000045	c0994526-32f7-40bd-a0b7-1a7c67420b82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1a0cd417-867e-4b25-b2f0-c0ed448121aa	30000000-0000-0000-0000-000000000045	b8b760c4-6e5b-45d7-9845-c015dfcc489a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
305ea593-2d30-4e41-8a8d-c92f5ab2a030	30000000-0000-0000-0000-000000000045	ac3d3f5c-5153-4dc8-8840-035bba54c16b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c930ab4e-1d17-4bf5-a8b5-183e848efaa2	30000000-0000-0000-0000-000000000045	7ed746b0-3759-4264-b503-c932dd6d33f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
072ce6de-f1b5-4b37-8007-a2d806475f4c	30000000-0000-0000-0000-000000000045	54873e28-fa11-49b5-8fc4-3f2d30f5df84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6a889507-dca4-4249-8475-24e5e35f82d4	30000000-0000-0000-0000-000000000045	5c60a119-5c80-4e0a-b6c0-c0a8d339a9d5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ccc1f15f-6aed-47d8-92a2-4b3c3318eac5	30000000-0000-0000-0000-000000000045	47187efc-a9e1-4ada-bf93-8b524f3e1f57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e35049a7-b436-4e24-9970-6922c6e912c8	30000000-0000-0000-0000-000000000045	2664f781-a30c-4b6b-9aae-3793341e55ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
31a7d553-d97e-4ffa-9f05-32c8964e2cfd	30000000-0000-0000-0000-000000000045	ffac4eb6-849b-4324-b14c-f6687f23729c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eef7a707-d4b4-4276-9ab5-917c310da051	30000000-0000-0000-0000-000000000045	a43b4c8a-3fa9-4961-83e4-b0e9c7d62e90	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4a1daf1-d065-4396-bdb0-52b4a131e468	30000000-0000-0000-0000-000000000045	b2e3a40d-742e-4d61-9cb3-efc5f73b3c35	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86577587-2deb-4a64-87ff-8ddd8e18832d	30000000-0000-0000-0000-000000000045	a8d6c4c6-81a2-40fa-8752-07e79509a77c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fdcca9ac-e151-4aaa-85ab-cca912e7de64	30000000-0000-0000-0000-000000000045	adf62f84-c00d-4dcf-9b8b-e63331afcbe3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e9c0c192-8026-42a6-8b5a-ea0f75a170c1	30000000-0000-0000-0000-000000000045	a1373e81-05e6-42c9-a760-a0bfb9587b9f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7e3ea0b4-5c3e-45a3-b105-2eab448aaf5a	30000000-0000-0000-0000-000000000045	9b93d58b-d85c-428a-a2b1-58b0354a9dc1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1beba614-9ae6-49d6-8829-7a01447600a6	30000000-0000-0000-0000-000000000045	3fe3d59d-c14c-4c39-83ac-7c86eb14b369	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0a479cba-be49-43c7-8481-e425092159d0	30000000-0000-0000-0000-000000000045	ec9b1851-fb1b-4ec7-8c72-e5ca2a02b17b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
97983ba8-82be-43b3-b4f1-a555a3e1cd29	30000000-0000-0000-0000-000000000045	71d4413f-d6bf-453c-bfd0-ca224d6710f2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
81e51329-776f-412c-8eba-c4338e4946b4	30000000-0000-0000-0000-000000000045	0bf5b833-19ea-4d78-91e9-0894f75b6ce1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
87da936e-d5d7-4faf-ae4c-f93778a787e6	30000000-0000-0000-0000-000000000045	ac4482ec-0777-4a02-8445-09b9d13e1c7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1d8a71d2-c0af-4de7-97a2-078703d7924d	30000000-0000-0000-0000-000000000045	c3efa356-206d-461f-9baa-ddcfbbc5c151	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b10e2c1-2665-4a69-a4a9-c63a3b76dc3e	30000000-0000-0000-0000-000000000045	43f2017b-a7b4-4528-8917-e47ce7ba3ff1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
91008e78-cc27-4757-a988-9b5ea06e5832	30000000-0000-0000-0000-000000000045	5d7be33b-cce0-4614-98cd-9fb3db7c6ffe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c4cd7c89-631d-425c-8fad-b140ba3a14c9	30000000-0000-0000-0000-000000000045	5a3d559b-6237-4471-b7ea-fc323896703c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56aa85e4-4f99-4a6a-8346-7847293f323c	30000000-0000-0000-0000-000000000045	794f18b5-990e-4d6f-8953-83e9f915a233	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ff38e294-c292-43da-b648-26d158a1facd	30000000-0000-0000-0000-000000000045	97e168ce-ebe5-4e00-b2b7-af293cbe6709	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
65c37bfd-7731-492f-aaf2-a0b6ae290da1	30000000-0000-0000-0000-000000000045	99da9f53-01e3-412b-ab02-c6b05f210969	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b030607-251c-4b35-8547-66974552841b	30000000-0000-0000-0000-000000000045	2d05f732-2592-4a06-b0b1-ab5820aa5d7c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b4d1d310-42a1-477a-b497-d31228cb91d9	30000000-0000-0000-0000-000000000045	aa717406-01b2-4be5-95ab-74a97c09966c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bef8ddbb-bdfa-4bc9-90b7-a1ea5ee8f9c4	30000000-0000-0000-0000-000000000045	1e21dcc4-f8b9-4e8e-b96b-1f3695ef4d5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d57894a8-d971-4535-afe3-191cb4fc6da9	30000000-0000-0000-0000-000000000045	bfd414b1-62e4-42ec-97f6-1de971893a27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a96042d7-7461-42f6-a202-ff1fb40a3a6a	30000000-0000-0000-0000-000000000045	ab8c4925-5f86-4308-9509-012b7525be32	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e64df8d1-60a7-404a-a27c-a39214008988	30000000-0000-0000-0000-000000000045	36b4aeb5-b6a0-4d74-bfbb-94c6854bc1f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d857746c-295d-408f-ad3f-d0c76ed7c935	30000000-0000-0000-0000-000000000045	f7c417a4-dbdd-4022-9cd1-6a30e304a82b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c11f3f26-bc99-456b-8e8e-64c8f5df1249	30000000-0000-0000-0000-000000000045	3b4b5204-c3b8-4891-bc94-4dd09a35bed3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eeccce15-96a4-4c5d-9332-378ad400f30f	30000000-0000-0000-0000-000000000045	507a9dd5-8db8-4c2b-83ab-1c7b528711e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b8310498-917e-4126-b917-94d414d425af	30000000-0000-0000-0000-000000000045	b605856a-d738-4dfd-a22e-8436c3bb8bae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d93b82a-0acd-4dd2-91a7-19216118685a	30000000-0000-0000-0000-000000000045	dbcc9104-ae55-411b-b938-dda042dfbe0e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f12ff6d4-afc8-43a6-8cad-85b2b6cd8a15	30000000-0000-0000-0000-000000000045	18d8badd-1df5-4c2f-9968-abe9b4e6eeb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3b379414-a041-4551-8b16-93d56def0d59	30000000-0000-0000-0000-000000000045	80bf8598-5f04-4054-b79b-ef163f349aa2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c8fbc130-149a-4d72-abdb-5eebdbbf41ae	30000000-0000-0000-0000-000000000045	aeae6e54-d3c0-4446-bc12-42fe777d6cf5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c68ebce9-54a6-4958-96c3-81ebf695c70a	30000000-0000-0000-0000-000000000045	f0ce63a3-be21-40fa-b339-845707017413	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
77df9e9e-db5a-4b35-8cb2-2d7527de4232	30000000-0000-0000-0000-000000000045	b79aa573-a1d6-42f1-937a-a66e7fa5e988	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7cdb4e21-60da-49a6-9857-f6cbcd5c89fa	30000000-0000-0000-0000-000000000045	f0c19083-0882-4547-9cab-b99d326afa98	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c9ead05c-7271-41f7-aa35-faa95bf43baa	30000000-0000-0000-0000-000000000045	36c3931d-52e4-4ff9-abe5-5a8357fc9f1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a8cf2280-2c1d-4709-b093-5cc0a3d505d0	30000000-0000-0000-0000-000000000045	2ca8ec87-6867-48f5-86da-f955278edaf0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
71620e94-2266-492d-8dbe-c23f8cf3911e	30000000-0000-0000-0000-000000000045	930e32f1-d5a7-43d8-824a-7b889f9ee59f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
31f0d0b7-e39a-4bfb-ac26-d2db1eca8bb0	30000000-0000-0000-0000-000000000045	8b3b1738-9d8f-461d-b206-8ff4930e471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f784297a-153c-4781-9614-461214da566b	30000000-0000-0000-0000-000000000045	9238bfcb-8009-41cc-bbce-8efc44b909f4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
43eb61d2-09cb-448f-9b8a-64ed66d464e0	30000000-0000-0000-0000-000000000045	c151e12f-1830-45e8-9e5c-6d6b7fc7d1c5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d9855ae-4e5e-4550-9b9c-84ce9ae66ae5	30000000-0000-0000-0000-000000000045	13147579-efd2-4305-9feb-7710b5be7c9e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e41b092b-6bf0-468a-98bf-2f3bd2be95c4	30000000-0000-0000-0000-000000000045	6a4f14eb-e623-4702-aefd-e9ef01100579	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b1a16963-a500-41f8-94c7-4f93aedc7a05	30000000-0000-0000-0000-000000000045	146bac6a-0f6f-43d7-b347-4e523fd0ad82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa640a63-8001-4553-9ea5-4a6f0b47ddf5	30000000-0000-0000-0000-000000000045	20fc3f33-3ee3-4f93-94b0-ec413116623b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cadcb2f7-57ff-42ea-9ae6-6263b6b3a853	30000000-0000-0000-0000-000000000045	4885a1bc-c56a-4b34-b1d0-bd82a4701b5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d6f634d2-a034-4a98-8c26-38e68867c084	30000000-0000-0000-0000-000000000045	c5e54fe8-029a-4ff0-bf9f-b4b0ead8db71	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eb852218-f038-4aec-b20f-97ec8ae4b43f	30000000-0000-0000-0000-000000000045	4718ebfc-3a17-4a2c-997a-f7867af5d20b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
26fe9aa9-f93d-4996-a980-6cc96397a044	30000000-0000-0000-0000-000000000045	2b8af564-b416-4640-ae39-41dfcecccecd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
03025c75-2ecb-418a-bbc5-f5eb97134e00	30000000-0000-0000-0000-000000000045	7c4c2bcd-b9e1-46d6-86f8-a6709071f42e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
48775f17-0cdb-449f-91fc-ca3b0938fbad	30000000-0000-0000-0000-000000000045	587cdf5d-3aa6-49e8-9057-65486c7336c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c45b0f3-5670-4d6e-a584-40a2123119a2	30000000-0000-0000-0000-000000000045	22efdb31-1e45-44ff-9f59-767eca7cf65a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
58ea539e-b93e-4b38-8912-b21fc81e7f13	30000000-0000-0000-0000-000000000045	3487115f-c518-4dd8-89e0-cf155c3e48c9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6f7ad6d7-89e4-430e-826a-4fd01f4653e0	30000000-0000-0000-0000-000000000045	69569a5f-01bc-4ed7-aac7-812bc1dfecd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9f4db90b-358c-4b72-8ab7-3f3548f9a8db	30000000-0000-0000-0000-000000000045	2d4823a7-baa8-41b3-898d-ffb8ca2b21ff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c4dcb21b-6c68-4ff6-9058-97254ccc4302	30000000-0000-0000-0000-000000000045	d636de8f-c3ac-4b74-b8ef-7692f6e8a0c6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d10c347-c2d5-42a2-b942-7d6af2304638	30000000-0000-0000-0000-000000000045	450b8a49-9926-4857-b2cf-c5579612bef9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b9c745ac-0df0-471b-b7fa-22947b315c7a	30000000-0000-0000-0000-000000000045	ff225bee-30b4-422b-9ced-f5b64ce80633	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ccc15bd-e2b1-4fb0-bd11-fe9fc8703304	30000000-0000-0000-0000-000000000045	80c4f6e7-44dd-4c45-98c3-5389fd3e24ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0a6bf651-0171-4205-a977-47177a3bd6a8	30000000-0000-0000-0000-000000000045	951657e5-27c1-4f6a-98a1-7bdbcef1ffbb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
229547e8-dd4b-4584-8602-8ea18dec273c	30000000-0000-0000-0000-000000000045	6232079a-2202-4ed6-a2ef-bce302635917	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6fd041ac-01bb-4637-a7b3-bf7f6e48e67f	30000000-0000-0000-0000-000000000045	c618ca05-0282-4ee8-8deb-0451ccd633e2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
25e12fcf-8356-4009-93a2-f5998f533e21	30000000-0000-0000-0000-000000000045	2a2ba21a-1bbb-45d0-b90e-b233271102b5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7c0ba13-6e40-4ddb-9d37-8c6179c5ea4b	30000000-0000-0000-0000-000000000045	84d0ae41-80a2-44d9-bdd7-9badfe2cf9da	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3d08d4b1-f5b2-4e75-9aee-544c7fef8ec4	30000000-0000-0000-0000-000000000045	7d72292a-0ff8-43f6-b3cb-dd1b3efd0961	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
03bbecc2-a2dc-42fa-8c2f-065b081c6a0e	30000000-0000-0000-0000-000000000045	6874bcb6-7251-4a56-afaf-4a5e310be0dd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f38924bb-f783-4764-98f4-8af33d946451	30000000-0000-0000-0000-000000000045	aebd8f03-95ab-4c17-ac51-9c7e9f3c96e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3fb3ae28-ca63-4baf-8bbc-bd84fa83632b	30000000-0000-0000-0000-000000000045	d3b5f581-e820-4fd9-9aef-8573ca8b0040	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2a47f41d-c2a2-4b11-805e-d5d2a6b33a64	30000000-0000-0000-0000-000000000045	281af0e1-953c-444a-a81d-f55c31e32157	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c6cf413d-fd55-47d3-bc84-13300a35eeb2	30000000-0000-0000-0000-000000000045	4ecf5f3f-06a3-40c0-b9a2-df988b10697e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ecab9465-16e1-4b0d-9b6c-660d399def83	30000000-0000-0000-0000-000000000045	5c9a7807-2405-4860-97cd-496d6a0bb711	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0b0626de-d4cf-4a82-a54e-c044978946c2	30000000-0000-0000-0000-000000000045	9a2f91a4-2741-4d30-8683-1a1458d65c75	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b13f911-9d5d-46fb-8ee6-6adce93365fb	30000000-0000-0000-0000-000000000045	e7acf0c9-5335-4f9f-a9ee-60dd05de6855	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b46ca294-821a-4279-968d-b8a35f373d9a	30000000-0000-0000-0000-000000000045	9450b4b5-5da6-46f2-9b41-c459d7544c49	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fc613ecf-4cae-4cfa-b454-56d550be0ef3	30000000-0000-0000-0000-000000000045	9f78189c-9ac2-45e6-baa6-0a3bd4d83002	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0f3f5e9f-29b2-4e39-967c-105cd0b44889	30000000-0000-0000-0000-000000000045	737320f4-5f74-4d8f-90cb-c40ba20225f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5d3c1ec-0438-4bb2-9d2b-291dec9f1713	30000000-0000-0000-0000-000000000045	124dc60e-d42a-48d6-a673-a6506b797782	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
62752869-411e-47d2-8e86-a5dce36854eb	30000000-0000-0000-0000-000000000045	22185dcc-ed86-48f6-8af3-d37511d5289e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
24fa4f74-6b58-4b60-bdad-a70579115d22	30000000-0000-0000-0000-000000000045	c5f5c4a2-8b82-4d50-be27-5a9ede9e0012	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
627b886c-0862-406b-bac1-081414da104d	30000000-0000-0000-0000-000000000045	ec0babf2-7c8e-4da4-8269-839eb8cecc6f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
157332f6-2539-4f79-9d3a-69d701d92224	30000000-0000-0000-0000-000000000045	b33d4419-1dbe-4b25-924e-a3c5abfde407	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e072ddd9-c727-4f70-a19d-3de5cdbafbf2	30000000-0000-0000-0000-000000000045	7d650375-1778-4c88-a6f7-c28a33534c8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
05d6756f-d09c-492e-80f7-b70fd59352b1	30000000-0000-0000-0000-000000000045	e8ba3409-cec0-4c0b-bfe0-311426fdce37	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d667eac-943c-4fcb-b415-1d005ae0110c	30000000-0000-0000-0000-000000000045	ab003347-c5a0-4e5a-ae73-9398be2077a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
83ea0642-7858-469f-8ad2-7d08d1861c4c	30000000-0000-0000-0000-000000000045	18b00f71-49ee-4043-8f62-09279422ab11	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7cdb0965-559c-4a4a-b0ad-0df69b1d85b6	30000000-0000-0000-0000-000000000045	f1f91dc0-98c4-49ce-b371-8ef4dcd0f85e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5e8c6c3-eedf-4873-8f0a-bfaf6e882852	30000000-0000-0000-0000-000000000045	c19a5f28-d85c-4107-93b0-2d0f4292ac86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
26a1f6cd-d43a-4a2b-8cdc-0e22d406e75b	30000000-0000-0000-0000-000000000045	0ea5bed8-3f62-47ec-9731-ba3759814e18	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ad50ed36-1586-434c-a6e0-8b9719c88418	30000000-0000-0000-0000-000000000045	35e6b080-3a95-444f-80a0-4eebbad3f8f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f2e5decc-c7a6-45d4-8a4d-150e1f912d50	30000000-0000-0000-0000-000000000045	b04178b8-7b5d-4371-8843-2e147331b74c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cbcdc2c1-8a96-454f-97c8-12ef00e9ff2f	30000000-0000-0000-0000-000000000045	89b87564-64d7-4bf8-9261-14d4a7c0da87	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
418648af-1ed6-4806-934c-c8c14269321f	30000000-0000-0000-0000-000000000045	66991c98-69c1-4cca-8284-8ca2658c978d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
41c634ed-33dc-4096-8c2d-82dcdf49d276	30000000-0000-0000-0000-000000000045	f3ef20d7-367c-466b-bd81-ee1cf0b4f2a0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fee0b9d7-2681-40e4-bfef-bd882bc4e0ed	30000000-0000-0000-0000-000000000045	96530780-06fb-4909-b7d5-7e87b8570c4d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4fcb66e1-d8c4-4305-9692-7f813512fa4c	30000000-0000-0000-0000-000000000045	3a3e7bd6-0d56-4dff-9f46-1c7e94ba21a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bbf96fa9-877d-4d3b-8228-a17647c78cd7	30000000-0000-0000-0000-000000000045	d788d186-635b-4256-9d8b-166b6d3af7b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
db628452-1d14-49b3-848c-e768609fa519	30000000-0000-0000-0000-000000000035	f52add5b-57a5-4e73-8216-3729d3322315	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e685a4ef-c32c-43db-9f9e-555779909d99	30000000-0000-0000-0000-000000000035	babe9ea2-3ee3-4a61-81d7-7259079b441f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1c8b5fdd-683b-4ca4-b440-bc92035317c8	30000000-0000-0000-0000-000000000035	fd947925-54e8-4dd6-acba-20d2e7dfa067	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fbba5941-e6f1-4bfc-a47c-4daf22a8f956	30000000-0000-0000-0000-000000000035	a64e461f-7237-4074-9eee-b68ba7cb82ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
658d5994-1773-44f4-a6d4-4a52d6a178be	30000000-0000-0000-0000-000000000035	f17718f9-5716-44f0-87dc-ad037c68f166	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de8f5d1d-a66e-4b61-b884-0d545c8017f5	30000000-0000-0000-0000-000000000035	e48d461f-ddef-4a17-bd93-466de7caed23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f829ce32-0835-4fe2-940d-cd65f78fab87	30000000-0000-0000-0000-000000000035	68103054-3055-4297-9cfb-ebe7b5099d8f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4037556d-b1d6-49e5-880c-413ab84023b2	30000000-0000-0000-0000-000000000035	070900e4-7f56-4a11-a3d3-ca7c67b7a96c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d5b50a52-1a0d-4d6c-ad04-d98b3c2a46ae	30000000-0000-0000-0000-000000000035	3612a7f5-a4b1-4f70-8834-33698557471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
31a3ebf2-072c-49e0-a3e7-a3990cb28d60	30000000-0000-0000-0000-000000000035	68bba9a3-b542-4a30-8aba-1e37be020ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8604c7fe-db3a-45a1-abcd-ebbb43f4a7e5	30000000-0000-0000-0000-000000000035	bea1330d-6bab-4841-a6e4-9397ce7d5110	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1184c035-744d-4813-bb77-a15a84091d1e	30000000-0000-0000-0000-000000000035	7edaeb8a-3436-4ef4-a13c-29e8826c140a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e93b37b3-709c-48d4-ba28-4cbada2b3ea7	30000000-0000-0000-0000-000000000035	ea925bae-201c-4f4c-899e-32ccaa1106b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
19352cfd-f458-4c3b-ba7d-4d732d727ed2	30000000-0000-0000-0000-000000000035	5cac084c-73a9-4bd2-8237-64b0132327e5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0ee3a950-b519-4d59-82c0-2982b68cd547	30000000-0000-0000-0000-000000000035	d7265537-b064-4b06-960d-70daae9182e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3cd9d28f-271a-4e8f-a5fb-45558b320521	30000000-0000-0000-0000-000000000035	634a066c-42bf-415c-977a-82376cfb11ba	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7d61dca-c04d-4c88-bcb5-b27c4c93bd88	30000000-0000-0000-0000-000000000035	456134a1-fa6e-4e2f-8d0e-a09797091ba8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b1a7a230-9b72-4b8d-a791-8b1035e0ec70	30000000-0000-0000-0000-000000000035	7551f6b1-f9fb-4c4b-9088-d3d7cad5c272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2db3be20-ca36-4547-ac1b-2ed3cec49b78	30000000-0000-0000-0000-000000000035	ec93c974-86ec-432b-91ab-82d32d41f87e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa98dcff-62a4-4ac5-aba1-6fb6be245b28	30000000-0000-0000-0000-000000000035	1843e3d7-72eb-4071-97f3-fc728f613433	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
927f2bd0-b011-4abe-9b36-d8c4ed60cefe	30000000-0000-0000-0000-000000000035	2e9883f4-fef9-4801-aaeb-9847c127a70e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5fb3b681-ef89-426c-9b4a-e53a11b6cb4f	30000000-0000-0000-0000-000000000035	de1baec3-a343-4cdc-8367-d8d6dbaa78eb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bb9634e0-565d-4eed-9d05-f9afd515b162	30000000-0000-0000-0000-000000000035	feaebaf0-d05e-443b-9862-aa6143714411	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
937dea09-9023-4be2-9d48-461b69999b7d	30000000-0000-0000-0000-000000000035	b9ec1f9e-af93-425f-837a-40949cf77b70	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c505bfd2-4a62-46d8-a30d-8e80d9c36fae	30000000-0000-0000-0000-000000000035	600a4c18-4a87-4040-8fa0-1f9b3d2fcb62	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4626ec95-774f-42d2-aed9-5b474db31af0	30000000-0000-0000-0000-000000000035	d82b57d6-7c41-4518-9e7d-7230979936ce	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c9c6c42e-0d0d-42f1-862e-2c2ac8f83ea0	30000000-0000-0000-0000-000000000035	5fe88897-2f3d-4ef4-a478-f5054c3e2d7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b3e1f77-91e0-49bb-ae8b-cc40e119c3ae	30000000-0000-0000-0000-000000000035	4343711d-adf5-49d4-a227-7ef966e02423	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0e9b633c-7e6b-460b-bebe-b7bbf62c210b	30000000-0000-0000-0000-000000000035	632955da-9cd5-4d0f-bcd1-f6e4096787f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
10519ab6-7d43-47c4-8091-93668ab2ecb9	30000000-0000-0000-0000-000000000035	0309b085-7150-4fdb-9de7-ad4cd26748d3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
309b024b-4751-4848-88ad-5af4e13118c8	30000000-0000-0000-0000-000000000035	2d4df240-a256-4609-b816-4828510605ca	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8b1f8800-10ba-4d36-88ce-acd8fe7286ed	30000000-0000-0000-0000-000000000035	a11a5cec-67a6-4cc8-b558-b79b572b6cef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd874c4b-8c08-45e5-b6ae-4a89d371baee	30000000-0000-0000-0000-000000000035	7500fd86-5c31-42da-950d-8d1e93930d48	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dfa406f6-d483-4c4c-b11f-59a845167a63	30000000-0000-0000-0000-000000000035	6e726600-4a51-4bdb-9e4f-e3be763a195d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9b07368a-ee21-4a5b-a5b7-30627ee72093	30000000-0000-0000-0000-000000000035	11a0861a-7699-4845-a42c-3b1367ee6a10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
848bd9d3-9c41-45bd-a733-2a81d5642794	30000000-0000-0000-0000-000000000035	c86536fc-1ff4-4ea8-880c-b10005328721	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef32df8e-b305-456e-9e37-e6c8804a7a97	30000000-0000-0000-0000-000000000035	b7ce9a3e-14a2-43f8-a9cf-d5104d1c03e0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
850db235-5ed4-4e65-9ed9-8f0cb5a893e6	30000000-0000-0000-0000-000000000035	3e204619-4af6-483e-abcc-43b97b42becd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6ac460f7-4977-4dbc-ae1d-939474c2a45e	30000000-0000-0000-0000-000000000035	abe24d30-8fef-40af-91b9-4bd5b376870a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6691836f-6601-4a38-bd4c-2031695f3bcc	30000000-0000-0000-0000-000000000035	cb041012-bf12-4fc5-9b99-c35cb36130e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a2eecf90-fdca-4f08-b7dc-880e87a28d70	30000000-0000-0000-0000-000000000035	743f330d-5d55-4882-9830-0eef26ddc6ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
65308287-1690-4a14-8588-f8f2ebbe1c1a	30000000-0000-0000-0000-000000000035	55aa870e-0553-4357-825b-5698faaaaf8c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2564a70b-b7d1-43d0-8241-2c1595293c10	30000000-0000-0000-0000-000000000035	858b4d04-ef7d-423d-8497-a2ec0dfd8442	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
090e1c96-9a90-48e7-94c0-32aabded0913	30000000-0000-0000-0000-000000000035	a8e2895d-258b-4254-a10e-831fe2e714ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a27884af-54ec-4c3e-bdb5-ea34a28be495	30000000-0000-0000-0000-000000000035	000624b9-a3a7-4443-a28d-42b2444b00f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9633dd80-69ec-4ee9-9dbd-ca1a6d4a2031	30000000-0000-0000-0000-000000000035	45bcebe4-a08b-4d6b-8eb0-ed691406a2f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
113c96cd-9692-4c35-9cc7-b37cb4df90c9	30000000-0000-0000-0000-000000000035	6d08aad8-3704-4a0e-be38-0e38078235cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4dbcff4c-7e20-4b63-9c4f-0ae9980252ec	30000000-0000-0000-0000-000000000035	a8032821-088b-4314-8459-612f42c1f487	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bf243c70-0c51-4cb1-ae1e-ce7bccf58359	30000000-0000-0000-0000-000000000035	c3174d70-183c-4fcb-99d9-1bfcfe8c5ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
919ccc35-13e6-43ee-b2d5-3e199d052cef	30000000-0000-0000-0000-000000000035	4d4f04fb-90f9-4275-88c3-ac7e766fe97f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e6be9ca-f056-4b98-a70f-e790e584ecff	30000000-0000-0000-0000-000000000035	527a65aa-ce07-4aee-a46d-ad0f74866d6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
101f03f7-6bfb-487f-bb05-8ca141202ad1	30000000-0000-0000-0000-000000000035	6aee0a3c-a1dd-44df-be43-95f7b5c47ace	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
301c6f52-3819-4a95-9c55-c712ed1104cc	30000000-0000-0000-0000-000000000035	cc978377-e26b-479d-a949-1ff2d548523e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee077f34-0d4d-4d89-821a-115e48d47e0c	30000000-0000-0000-0000-000000000035	7166f4b6-24a0-4e0b-92db-f25f3438e3ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1f297f5c-0e55-4bb3-9950-49907a5d18d0	30000000-0000-0000-0000-000000000035	962bd56e-d8ff-41aa-9c46-a5316af59693	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4ab8441-3580-4304-8f13-f08433acf450	30000000-0000-0000-0000-000000000035	85b37984-47a5-471c-bf9e-0408075180e7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e6138fef-e6bf-4923-8a5c-fbdfda2b2e81	30000000-0000-0000-0000-000000000035	42937b54-635f-4581-8029-5ed0bb16ec44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3653f902-4bad-4e19-98a0-a316e787634e	30000000-0000-0000-0000-000000000035	dbefc636-5eaa-4161-a097-c619ddac3a86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5af7a237-aa93-464b-9b43-935c89e5095e	30000000-0000-0000-0000-000000000035	f62030aa-6e84-4b31-b086-30a0b7c4eb6b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b2feb01b-bef4-4054-a096-bf46a66a9b49	30000000-0000-0000-0000-000000000035	5227df64-0d80-417b-9ebc-c14c0c04d128	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e400df0c-5b54-4f59-8233-69f6e73966be	30000000-0000-0000-0000-000000000035	20ab1b8f-674a-485a-8590-73e7d5ae292b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ac27c0ce-d53b-481e-93b1-fa2b1a0629ad	30000000-0000-0000-0000-000000000035	38787e85-eb8a-425e-b1b5-a5ade5c01bd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2b32952a-ca19-4898-93a0-80418533a2ce	30000000-0000-0000-0000-000000000035	91f5a6d3-19ca-43cf-b7ba-8e14965abb1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3d19db10-8848-46f0-b795-fcc838b56ae5	30000000-0000-0000-0000-000000000035	05acdd4f-5c80-471f-a34c-07bd5e02d0d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9b552c7c-66f2-4e12-a810-e40005d836da	30000000-0000-0000-0000-000000000035	025d9732-7986-4d78-846f-76be8c90d0b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4e14c4d6-19c4-45fc-a2ad-914ea079eb13	30000000-0000-0000-0000-000000000035	14466e5f-3545-4b45-8be9-f26579da79ed	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
04527d5e-b433-4a9f-aa29-777d6a5ff545	30000000-0000-0000-0000-000000000035	40b70920-5584-4eb4-b0b9-50119e922276	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e785e5bd-de91-434c-a85a-780e448d9fd2	30000000-0000-0000-0000-000000000035	e6de2b73-7e9a-4d2d-b9da-8de2f3cd5e33	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e899d4cb-63fd-455a-ae93-c6e205842cf2	30000000-0000-0000-0000-000000000035	1a551a81-b67d-4b22-826d-19b2e6bf2810	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eef34128-7dd4-4773-9076-776b261f1f46	30000000-0000-0000-0000-000000000035	d494f6d5-d19f-4d8e-9266-3e5d4d67f828	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2b3976e6-9c17-4592-8089-239d5cc7287a	30000000-0000-0000-0000-000000000035	5bf1c10a-60b0-48f6-a37a-681acf92e2a1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f64c94fa-85a3-409e-9880-d9c2cd97c2e8	30000000-0000-0000-0000-000000000035	a414f562-2b3b-445a-b0fc-afea7d7cbfcc	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d74e13ed-c133-495e-9c38-63384350a5c5	30000000-0000-0000-0000-000000000035	0aa4022a-1732-4330-897b-53453b75e115	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a61edb6b-7fe4-4480-8d87-bf8cfd2bb777	30000000-0000-0000-0000-000000000035	ae8e38e4-2f9a-4d41-ad7a-5ad643adeb6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e54ad26d-4423-42d9-b92a-ecd0035398f7	30000000-0000-0000-0000-000000000035	0ca94e61-7f33-496a-a49f-fa184ff7d1b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1024d876-adcb-4143-8c80-aca747de638a	30000000-0000-0000-0000-000000000035	93dcca17-ffa9-4284-8e39-e3fa24c291d0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1015c39-e211-4679-a695-dc2959d545c7	30000000-0000-0000-0000-000000000035	68231644-ad44-4aad-bd85-f0d480778e43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c3dc6b07-876e-4ddb-a465-3ba486a5c494	30000000-0000-0000-0000-000000000035	5697928c-b0fb-4e50-b13e-b20e97ccb19e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b0c20d2d-e778-4add-89f0-8e3db3fbfa7f	30000000-0000-0000-0000-000000000035	ae99d29a-8674-4d6a-939b-48917ec20165	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4cf6b8b1-814c-4028-a1bd-bc7680f5a1a6	30000000-0000-0000-0000-000000000035	71ac72a3-b543-4caa-b218-bf8de4d7df91	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fb5cbfff-fc2b-4aea-8d39-dc792a9a81f3	30000000-0000-0000-0000-000000000035	b593be1b-8a46-4f14-860f-b4ce7517c027	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7466c7d-6e6f-4089-8df8-34c306ae9df9	30000000-0000-0000-0000-000000000035	e17e8dd5-44f0-410e-b016-45a038847a8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4b843950-0d0b-40cf-80e3-7c58a187687f	30000000-0000-0000-0000-000000000035	86ff66f1-d058-4002-bfe4-21d679c46e05	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
06061a57-23b3-42a9-8338-751161064500	30000000-0000-0000-0000-000000000035	047d7341-7b43-4ba1-bc88-fadc3b329e52	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e4e7a816-46a1-49e0-8299-f73978153641	30000000-0000-0000-0000-000000000035	cd27e8f1-921b-4dab-838b-0ddc201f9127	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
83dce50e-2bbb-491f-b775-e0940ea629e2	30000000-0000-0000-0000-000000000035	5f9d8bac-21c6-4473-84bc-2d2d0f6536f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b3bde7fc-ab20-4499-8b0c-e0d3eaaabd93	30000000-0000-0000-0000-000000000035	04df5331-112d-4d6c-9a56-7275aee8ab64	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0273ec2a-f4b0-49c7-9b26-c852de99b4e5	30000000-0000-0000-0000-000000000035	129cb3fb-2386-43a4-b74a-2c81c400ef43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
03919a5b-88dd-430d-a745-0d1af0b0a9da	30000000-0000-0000-0000-000000000035	c5f6cd5f-cecc-46f3-bb4a-659c20974b27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cf9417f8-4d67-4bea-be3e-c3029a47ef5e	30000000-0000-0000-0000-000000000035	74b84b1b-81a3-44be-9c41-2b180cdc6642	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b4f2d00f-d738-4d48-8c86-abf37d0feec3	30000000-0000-0000-0000-000000000035	51529f89-5613-4592-8a09-ee4bf902eb0f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
010b67fa-d082-48e5-9f6d-40e7a15d45f7	30000000-0000-0000-0000-000000000035	c0994526-32f7-40bd-a0b7-1a7c67420b82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a37c7d4e-45d5-4f54-b759-efc1589e5135	30000000-0000-0000-0000-000000000035	b8b760c4-6e5b-45d7-9845-c015dfcc489a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c790e4a5-838a-4ba2-bdd1-7f0a3d2543b1	30000000-0000-0000-0000-000000000035	ac3d3f5c-5153-4dc8-8840-035bba54c16b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8bd6c18d-bb66-42c7-a8d7-d80c10cb6085	30000000-0000-0000-0000-000000000035	7ed746b0-3759-4264-b503-c932dd6d33f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b6828f78-12bc-41b8-b447-1e90afa1de19	30000000-0000-0000-0000-000000000035	54873e28-fa11-49b5-8fc4-3f2d30f5df84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
92a9ad1d-d24f-4b9a-a800-9c63271b575f	30000000-0000-0000-0000-000000000035	5c60a119-5c80-4e0a-b6c0-c0a8d339a9d5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4c2ad052-4505-4810-a687-9d23ad50b5a0	30000000-0000-0000-0000-000000000035	47187efc-a9e1-4ada-bf93-8b524f3e1f57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9e8d13ec-2c00-4391-b738-6dce8c6b4d67	30000000-0000-0000-0000-000000000035	2664f781-a30c-4b6b-9aae-3793341e55ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa9f986a-ecf8-436d-b17c-2d0f88fd73f6	30000000-0000-0000-0000-000000000035	ffac4eb6-849b-4324-b14c-f6687f23729c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2c040f16-5423-47c1-8009-b70c25879884	30000000-0000-0000-0000-000000000035	a43b4c8a-3fa9-4961-83e4-b0e9c7d62e90	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
582d09e5-73f7-41ed-9b49-2db178038503	30000000-0000-0000-0000-000000000035	b2e3a40d-742e-4d61-9cb3-efc5f73b3c35	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a48bb08-6441-4109-9900-71fd6b4b018e	30000000-0000-0000-0000-000000000035	a8d6c4c6-81a2-40fa-8752-07e79509a77c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f46b341c-4787-466f-8575-2cbf5ddcc9a0	30000000-0000-0000-0000-000000000035	adf62f84-c00d-4dcf-9b8b-e63331afcbe3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
be62f0ab-d9d0-40a2-8f7e-1767bca819fa	30000000-0000-0000-0000-000000000035	a1373e81-05e6-42c9-a760-a0bfb9587b9f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
db1b7c81-e133-40de-8fd2-4c87999374c7	30000000-0000-0000-0000-000000000035	9b93d58b-d85c-428a-a2b1-58b0354a9dc1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
53c21d8d-4e71-4906-a79b-654be0b351a5	30000000-0000-0000-0000-000000000035	3fe3d59d-c14c-4c39-83ac-7c86eb14b369	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
48865112-f850-4091-955a-70a429a9d26b	30000000-0000-0000-0000-000000000035	ec9b1851-fb1b-4ec7-8c72-e5ca2a02b17b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d7237bc7-2776-4750-a95e-79dbada887f5	30000000-0000-0000-0000-000000000035	71d4413f-d6bf-453c-bfd0-ca224d6710f2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6dbeca39-4159-4dd4-8451-b756159f968a	30000000-0000-0000-0000-000000000035	0bf5b833-19ea-4d78-91e9-0894f75b6ce1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
332fa0d6-69d7-4f9c-ad75-f1c8f61e5a99	30000000-0000-0000-0000-000000000035	ac4482ec-0777-4a02-8445-09b9d13e1c7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9eb35117-c91e-4ad2-85ec-a16e5f50c768	30000000-0000-0000-0000-000000000035	c3efa356-206d-461f-9baa-ddcfbbc5c151	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bfd9601b-a871-4e3a-aefb-e282d5b16cff	30000000-0000-0000-0000-000000000035	43f2017b-a7b4-4528-8917-e47ce7ba3ff1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
38d5e02d-a5cc-4cdb-9ab0-412b5f9771c5	30000000-0000-0000-0000-000000000035	5d7be33b-cce0-4614-98cd-9fb3db7c6ffe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ce6c8f56-dc33-45fd-9e49-1310ed16dacc	30000000-0000-0000-0000-000000000035	5a3d559b-6237-4471-b7ea-fc323896703c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d7e64e7-31c6-4ba0-b5b6-c6d9a627924c	30000000-0000-0000-0000-000000000035	794f18b5-990e-4d6f-8953-83e9f915a233	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bd956cd3-4fd3-42c0-b819-c3854de865c0	30000000-0000-0000-0000-000000000035	97e168ce-ebe5-4e00-b2b7-af293cbe6709	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a506346-99de-4a8d-b596-4ec97142d5bf	30000000-0000-0000-0000-000000000035	99da9f53-01e3-412b-ab02-c6b05f210969	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c18d3059-755e-405b-9632-1d6aad2668f9	30000000-0000-0000-0000-000000000035	2d05f732-2592-4a06-b0b1-ab5820aa5d7c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ed6378f4-cfb0-4b2e-a236-59100c67e5ac	30000000-0000-0000-0000-000000000035	aa717406-01b2-4be5-95ab-74a97c09966c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0483988c-e220-4129-a5c2-4fbb418f3867	30000000-0000-0000-0000-000000000035	1e21dcc4-f8b9-4e8e-b96b-1f3695ef4d5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1256e12c-1d1b-49af-8f6a-06a156406bac	30000000-0000-0000-0000-000000000035	bfd414b1-62e4-42ec-97f6-1de971893a27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5009ab2c-c9ec-4f84-bfd2-fe4f4e96f2b5	30000000-0000-0000-0000-000000000035	ab8c4925-5f86-4308-9509-012b7525be32	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
517cd57f-40c1-4324-afd7-7b57fe248375	30000000-0000-0000-0000-000000000035	36b4aeb5-b6a0-4d74-bfbb-94c6854bc1f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7ae393af-5c7b-419d-9171-0a386f52daf9	30000000-0000-0000-0000-000000000035	f7c417a4-dbdd-4022-9cd1-6a30e304a82b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4c95625a-6a49-423c-a66b-4347723bb2fc	30000000-0000-0000-0000-000000000035	3b4b5204-c3b8-4891-bc94-4dd09a35bed3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a1e251ae-f1d1-4951-aced-4f4af2609af3	30000000-0000-0000-0000-000000000035	507a9dd5-8db8-4c2b-83ab-1c7b528711e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a0e20791-679e-4f5e-ac33-a58332d1c649	30000000-0000-0000-0000-000000000035	b605856a-d738-4dfd-a22e-8436c3bb8bae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dbc91346-2e9c-40b5-9961-d05a8ae9c994	30000000-0000-0000-0000-000000000035	dbcc9104-ae55-411b-b938-dda042dfbe0e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
722e1f62-96f5-4c27-a8fa-ace2179aea30	30000000-0000-0000-0000-000000000035	18d8badd-1df5-4c2f-9968-abe9b4e6eeb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4930878c-d4c8-477a-bed5-c82836828eb9	30000000-0000-0000-0000-000000000035	80bf8598-5f04-4054-b79b-ef163f349aa2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e17667bd-12c6-4f24-9cfb-d76e5ee0d5c2	30000000-0000-0000-0000-000000000035	aeae6e54-d3c0-4446-bc12-42fe777d6cf5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6ec81a55-0fe2-4ce5-ae70-788921079376	30000000-0000-0000-0000-000000000035	f0ce63a3-be21-40fa-b339-845707017413	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
444fe5a5-8f24-4c02-9dd6-a5e8410b28ac	30000000-0000-0000-0000-000000000035	b79aa573-a1d6-42f1-937a-a66e7fa5e988	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
036e85c3-771c-4db4-be4b-5a9467f00fb7	30000000-0000-0000-0000-000000000035	f0c19083-0882-4547-9cab-b99d326afa98	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
32d581a1-9bb0-4516-8515-9774b90803c3	30000000-0000-0000-0000-000000000035	36c3931d-52e4-4ff9-abe5-5a8357fc9f1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
07ef2766-e4fa-4581-803b-bf17cd953e6e	30000000-0000-0000-0000-000000000035	2ca8ec87-6867-48f5-86da-f955278edaf0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
561496db-679e-4df5-8cce-552c0f6aa9b2	30000000-0000-0000-0000-000000000035	930e32f1-d5a7-43d8-824a-7b889f9ee59f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
83699cfd-ce01-4503-913a-cfa8f2191f9f	30000000-0000-0000-0000-000000000035	8b3b1738-9d8f-461d-b206-8ff4930e471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
55235b94-d940-40b5-8bf6-de5fcb437b0f	30000000-0000-0000-0000-000000000035	9238bfcb-8009-41cc-bbce-8efc44b909f4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
98b1edad-b134-4e90-95ce-a470157c128c	30000000-0000-0000-0000-000000000035	c151e12f-1830-45e8-9e5c-6d6b7fc7d1c5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9941b578-165d-4590-9c42-8434d0d7b964	30000000-0000-0000-0000-000000000035	13147579-efd2-4305-9feb-7710b5be7c9e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
905880cf-a195-4bfa-babd-d4d11ef9acd2	30000000-0000-0000-0000-000000000035	6a4f14eb-e623-4702-aefd-e9ef01100579	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dbc85d64-a246-41c4-bd83-d0369ea154b2	30000000-0000-0000-0000-000000000035	146bac6a-0f6f-43d7-b347-4e523fd0ad82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cebb65fd-4bc3-43c4-9205-3534b74502a6	30000000-0000-0000-0000-000000000035	20fc3f33-3ee3-4f93-94b0-ec413116623b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4b844fc1-2bb9-4736-96b6-28d6a6ee1517	30000000-0000-0000-0000-000000000035	4885a1bc-c56a-4b34-b1d0-bd82a4701b5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
da841ae8-a615-4100-b478-e729cd30b0a3	30000000-0000-0000-0000-000000000035	c5e54fe8-029a-4ff0-bf9f-b4b0ead8db71	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0f0dd365-5a81-45a8-adca-31c187aa476b	30000000-0000-0000-0000-000000000035	4718ebfc-3a17-4a2c-997a-f7867af5d20b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8f790edf-d029-45f5-be09-437fd7555b73	30000000-0000-0000-0000-000000000035	2b8af564-b416-4640-ae39-41dfcecccecd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a065462a-15eb-48ec-ba73-362c8aacdba6	30000000-0000-0000-0000-000000000035	7c4c2bcd-b9e1-46d6-86f8-a6709071f42e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b35ff376-f2c9-4f09-85a7-71b01747557a	30000000-0000-0000-0000-000000000035	587cdf5d-3aa6-49e8-9057-65486c7336c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7233d896-aed9-4db9-9787-e194e20d8c62	30000000-0000-0000-0000-000000000035	22efdb31-1e45-44ff-9f59-767eca7cf65a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
38dd031b-d50f-44cc-8346-e1d607dd72dc	30000000-0000-0000-0000-000000000035	3487115f-c518-4dd8-89e0-cf155c3e48c9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4d6cb3a-1347-46cd-be85-29471d442cbe	30000000-0000-0000-0000-000000000035	69569a5f-01bc-4ed7-aac7-812bc1dfecd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
09a5d035-21c5-4174-bf1b-201d61f9f4a9	30000000-0000-0000-0000-000000000035	2d4823a7-baa8-41b3-898d-ffb8ca2b21ff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7b2eb21c-f63b-46b3-a703-bcbdd93262f5	30000000-0000-0000-0000-000000000035	d636de8f-c3ac-4b74-b8ef-7692f6e8a0c6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a326d24b-12f8-4a29-ad3c-ead3d961d8aa	30000000-0000-0000-0000-000000000035	450b8a49-9926-4857-b2cf-c5579612bef9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
66aef9bc-4c72-4c1b-bc0a-b7ed21b9fce8	30000000-0000-0000-0000-000000000035	ff225bee-30b4-422b-9ced-f5b64ce80633	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
57e025cd-b8bf-487a-afc7-7d0310ea3d07	30000000-0000-0000-0000-000000000035	80c4f6e7-44dd-4c45-98c3-5389fd3e24ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c3dd322-9a06-4a26-beec-94deb48af42d	30000000-0000-0000-0000-000000000035	951657e5-27c1-4f6a-98a1-7bdbcef1ffbb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ca3183a-46ef-4e21-bbda-99f6a78bb6ce	30000000-0000-0000-0000-000000000035	6232079a-2202-4ed6-a2ef-bce302635917	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4259824c-f856-4a9f-bdd4-2a0028790363	30000000-0000-0000-0000-000000000035	c618ca05-0282-4ee8-8deb-0451ccd633e2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
168bbf67-8f2b-4000-ab49-d0b2f35b5668	30000000-0000-0000-0000-000000000035	2a2ba21a-1bbb-45d0-b90e-b233271102b5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ceecc9d-598f-4573-a32d-02fdd7483264	30000000-0000-0000-0000-000000000035	84d0ae41-80a2-44d9-bdd7-9badfe2cf9da	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
00810820-9f31-4fda-8361-36bcdcb16568	30000000-0000-0000-0000-000000000035	7d72292a-0ff8-43f6-b3cb-dd1b3efd0961	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ff6ac79b-6cf9-4408-95bd-47ad0b0af54f	30000000-0000-0000-0000-000000000035	6874bcb6-7251-4a56-afaf-4a5e310be0dd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
12b6724d-dc69-4a2a-aa13-b43951f3c722	30000000-0000-0000-0000-000000000035	aebd8f03-95ab-4c17-ac51-9c7e9f3c96e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8e1fa03-cecf-4ca3-8638-8da3bc33e0e6	30000000-0000-0000-0000-000000000035	d3b5f581-e820-4fd9-9aef-8573ca8b0040	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86b3c720-448c-46ee-8248-b4dac00b6e58	30000000-0000-0000-0000-000000000035	281af0e1-953c-444a-a81d-f55c31e32157	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bc5f130f-dde4-458b-8c24-403958e84707	30000000-0000-0000-0000-000000000035	4ecf5f3f-06a3-40c0-b9a2-df988b10697e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
18cec38f-3cfa-447b-b7e6-8552c8dc47d0	30000000-0000-0000-0000-000000000035	5c9a7807-2405-4860-97cd-496d6a0bb711	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ea3cada5-e2f8-432f-a369-4c4eb360645b	30000000-0000-0000-0000-000000000035	9a2f91a4-2741-4d30-8683-1a1458d65c75	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e5d42908-5a28-426e-bc89-82c313b21d0d	30000000-0000-0000-0000-000000000035	e7acf0c9-5335-4f9f-a9ee-60dd05de6855	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ff136b60-7616-403e-bee1-d282c3853231	30000000-0000-0000-0000-000000000035	9450b4b5-5da6-46f2-9b41-c459d7544c49	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa9c17d3-b693-46c1-8655-914ae278d5c7	30000000-0000-0000-0000-000000000035	9f78189c-9ac2-45e6-baa6-0a3bd4d83002	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a0a6632a-88d0-4722-abb3-8907702f4161	30000000-0000-0000-0000-000000000035	737320f4-5f74-4d8f-90cb-c40ba20225f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f6ddff07-fc76-406a-a6e6-67bb62283289	30000000-0000-0000-0000-000000000035	124dc60e-d42a-48d6-a673-a6506b797782	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9484bc3a-89c4-4ed7-bc57-2c37052fc45d	30000000-0000-0000-0000-000000000035	22185dcc-ed86-48f6-8af3-d37511d5289e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
360b28cc-ab6b-465e-bb21-beb3a477323f	30000000-0000-0000-0000-000000000035	c5f5c4a2-8b82-4d50-be27-5a9ede9e0012	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50f96857-6ce0-45fd-a2af-c646c528d02b	30000000-0000-0000-0000-000000000035	ec0babf2-7c8e-4da4-8269-839eb8cecc6f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e396118f-7d46-4e89-bc60-601e08bf2b32	30000000-0000-0000-0000-000000000035	b33d4419-1dbe-4b25-924e-a3c5abfde407	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7e516c7a-88ee-4145-8237-b1d58c5cd683	30000000-0000-0000-0000-000000000035	7d650375-1778-4c88-a6f7-c28a33534c8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6f84261f-d8bf-4b6b-8889-4cb61982aaf7	30000000-0000-0000-0000-000000000035	e8ba3409-cec0-4c0b-bfe0-311426fdce37	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33601b2b-0a0b-485c-834b-003d5f72fff7	30000000-0000-0000-0000-000000000035	ab003347-c5a0-4e5a-ae73-9398be2077a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa9ac80a-a359-4224-ace8-2cc28c691bfa	30000000-0000-0000-0000-000000000035	18b00f71-49ee-4043-8f62-09279422ab11	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e8467e0e-6044-4bbc-a015-b53ac75c1cf6	30000000-0000-0000-0000-000000000035	f1f91dc0-98c4-49ce-b371-8ef4dcd0f85e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
465ebd26-fd67-4807-95ef-18cb40dbea65	30000000-0000-0000-0000-000000000035	c19a5f28-d85c-4107-93b0-2d0f4292ac86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa8d4769-b78f-498c-b701-a9a7aeca5f95	30000000-0000-0000-0000-000000000035	0ea5bed8-3f62-47ec-9731-ba3759814e18	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4eb342a-642d-46d4-bba5-86b340bdfb42	30000000-0000-0000-0000-000000000035	35e6b080-3a95-444f-80a0-4eebbad3f8f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
042f0c94-5689-4c94-b0a1-1c598ac450b9	30000000-0000-0000-0000-000000000035	b04178b8-7b5d-4371-8843-2e147331b74c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9453c115-836d-42bc-bbd7-3b930974b82b	30000000-0000-0000-0000-000000000035	89b87564-64d7-4bf8-9261-14d4a7c0da87	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80f1eb32-e9b8-4392-9487-d483c0ddcd8a	30000000-0000-0000-0000-000000000035	66991c98-69c1-4cca-8284-8ca2658c978d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a5115015-2e6d-45d7-8812-aa1ffce31f99	30000000-0000-0000-0000-000000000035	f3ef20d7-367c-466b-bd81-ee1cf0b4f2a0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7170af2f-5a4e-4a45-b35c-21190d6fe615	30000000-0000-0000-0000-000000000035	96530780-06fb-4909-b7d5-7e87b8570c4d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a882903c-c768-4707-bf99-09d620757690	30000000-0000-0000-0000-000000000035	3a3e7bd6-0d56-4dff-9f46-1c7e94ba21a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f94473cf-31c6-475d-9617-537c3aea438e	30000000-0000-0000-0000-000000000035	d788d186-635b-4256-9d8b-166b6d3af7b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7504f085-b2c3-490d-8289-f69c76b8f5e5	30000000-0000-0000-0000-000000000025	f52add5b-57a5-4e73-8216-3729d3322315	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
839b56cd-16bc-4a48-bdf5-47d74afa6bce	30000000-0000-0000-0000-000000000025	babe9ea2-3ee3-4a61-81d7-7259079b441f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
66e18d4e-c211-41f4-bb41-6e73118cb504	30000000-0000-0000-0000-000000000025	fd947925-54e8-4dd6-acba-20d2e7dfa067	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0c46dc56-03f3-463a-863a-6138f942d678	30000000-0000-0000-0000-000000000025	a64e461f-7237-4074-9eee-b68ba7cb82ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ff92ab4-d1ee-4b0e-9efd-15e940b3528e	30000000-0000-0000-0000-000000000025	f17718f9-5716-44f0-87dc-ad037c68f166	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
afff2aa7-4831-4ed3-95b9-506405b90b9c	30000000-0000-0000-0000-000000000025	e48d461f-ddef-4a17-bd93-466de7caed23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
681d1b69-27a6-41b3-b5e8-dcc200aaa560	30000000-0000-0000-0000-000000000025	68103054-3055-4297-9cfb-ebe7b5099d8f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ed24544b-b893-4f57-84b6-f10fd10bc0d7	30000000-0000-0000-0000-000000000025	070900e4-7f56-4a11-a3d3-ca7c67b7a96c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1390c520-8b8e-49f2-acab-c0b6a0f30714	30000000-0000-0000-0000-000000000025	3612a7f5-a4b1-4f70-8834-33698557471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aedbb6f0-c52b-4c21-813d-39f891673ecb	30000000-0000-0000-0000-000000000025	68bba9a3-b542-4a30-8aba-1e37be020ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
643192e1-efb6-4dfd-980f-9b1edf6ea280	30000000-0000-0000-0000-000000000025	bea1330d-6bab-4841-a6e4-9397ce7d5110	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bb7c75ad-ef77-4cd5-a83b-cc4bf6990f35	30000000-0000-0000-0000-000000000025	7edaeb8a-3436-4ef4-a13c-29e8826c140a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c0cd1ed9-3d6c-49f6-a694-832a86e89c5c	30000000-0000-0000-0000-000000000025	ea925bae-201c-4f4c-899e-32ccaa1106b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bfaba009-3e81-4a31-86f8-3df81aa7aab7	30000000-0000-0000-0000-000000000025	5cac084c-73a9-4bd2-8237-64b0132327e5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
df090a69-30a1-4266-84fa-13579e528d9c	30000000-0000-0000-0000-000000000025	d7265537-b064-4b06-960d-70daae9182e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50e71d38-7f96-4e1d-8324-f7b9e69973d0	30000000-0000-0000-0000-000000000025	634a066c-42bf-415c-977a-82376cfb11ba	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4a1934c2-918d-4a47-9f77-1a660b01a32a	30000000-0000-0000-0000-000000000025	456134a1-fa6e-4e2f-8d0e-a09797091ba8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eab9488c-026f-4f45-a4e7-fcf5fdfc37a2	30000000-0000-0000-0000-000000000025	7551f6b1-f9fb-4c4b-9088-d3d7cad5c272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0ba88c8a-8ad3-4e69-b4c4-45e463834149	30000000-0000-0000-0000-000000000025	ec93c974-86ec-432b-91ab-82d32d41f87e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08ad3ba7-ab2a-40b2-b1ad-5fd74d16137b	30000000-0000-0000-0000-000000000025	1843e3d7-72eb-4071-97f3-fc728f613433	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
273f8f8d-1615-4c02-8a88-9ed58d14e6c0	30000000-0000-0000-0000-000000000025	2e9883f4-fef9-4801-aaeb-9847c127a70e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3108d7d1-7dc5-43b4-bb5c-3d7c29dd078e	30000000-0000-0000-0000-000000000025	de1baec3-a343-4cdc-8367-d8d6dbaa78eb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a39ac0e4-547c-4b17-abbe-5c4013681e7b	30000000-0000-0000-0000-000000000025	feaebaf0-d05e-443b-9862-aa6143714411	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56558d09-6836-44db-a8bf-dde85eda022e	30000000-0000-0000-0000-000000000025	b9ec1f9e-af93-425f-837a-40949cf77b70	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c0c4d8e1-cdad-4bbd-a792-f04e43982cfa	30000000-0000-0000-0000-000000000025	600a4c18-4a87-4040-8fa0-1f9b3d2fcb62	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
415658a4-cef9-4981-91aa-3efcad93999d	30000000-0000-0000-0000-000000000025	d82b57d6-7c41-4518-9e7d-7230979936ce	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1af9737f-673f-458b-a736-7ab25eb2cfad	30000000-0000-0000-0000-000000000025	5fe88897-2f3d-4ef4-a478-f5054c3e2d7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ee2866f-9b33-450f-8bb0-04b6647ef845	30000000-0000-0000-0000-000000000025	4343711d-adf5-49d4-a227-7ef966e02423	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
13a8c6cc-a2e3-40be-b6e5-d9e43b50efc1	30000000-0000-0000-0000-000000000025	632955da-9cd5-4d0f-bcd1-f6e4096787f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4775def0-290c-4ae4-ad57-dc30fe48ff2e	30000000-0000-0000-0000-000000000025	0309b085-7150-4fdb-9de7-ad4cd26748d3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9e8818b6-9939-46ea-8bc7-91260347abe7	30000000-0000-0000-0000-000000000025	2d4df240-a256-4609-b816-4828510605ca	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae477ac5-aad2-429b-b362-5c6704f194c4	30000000-0000-0000-0000-000000000025	a11a5cec-67a6-4cc8-b558-b79b572b6cef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bd956a5b-7005-4c10-97a0-8cfcf9b85123	30000000-0000-0000-0000-000000000025	7500fd86-5c31-42da-950d-8d1e93930d48	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1fff9767-ebc5-4911-8478-5d9cbb9fcde1	30000000-0000-0000-0000-000000000025	6e726600-4a51-4bdb-9e4f-e3be763a195d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aeed7858-d432-4912-bf2a-cb515fe317fd	30000000-0000-0000-0000-000000000025	11a0861a-7699-4845-a42c-3b1367ee6a10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a7d7667-4c13-48ea-adcb-8e5477242bad	30000000-0000-0000-0000-000000000025	c86536fc-1ff4-4ea8-880c-b10005328721	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
97bcd67f-2c12-4e12-a04f-dc2503a29b1c	30000000-0000-0000-0000-000000000025	b7ce9a3e-14a2-43f8-a9cf-d5104d1c03e0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
13b5b9aa-4466-4fc7-a955-8831fdd9bee8	30000000-0000-0000-0000-000000000025	3e204619-4af6-483e-abcc-43b97b42becd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
994408e2-8ebd-47f7-95d4-bb188f732b36	30000000-0000-0000-0000-000000000025	abe24d30-8fef-40af-91b9-4bd5b376870a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
69c83924-4ac9-4696-a348-179bb046c116	30000000-0000-0000-0000-000000000025	cb041012-bf12-4fc5-9b99-c35cb36130e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b89f8754-7d3c-4576-ba4f-3afbef5d26dc	30000000-0000-0000-0000-000000000025	743f330d-5d55-4882-9830-0eef26ddc6ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f9c5dc92-df80-49d0-85df-76250aff65f9	30000000-0000-0000-0000-000000000025	55aa870e-0553-4357-825b-5698faaaaf8c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1ab9da8-2e96-47ed-9564-76778f236fe7	30000000-0000-0000-0000-000000000025	858b4d04-ef7d-423d-8497-a2ec0dfd8442	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9d1d0a56-7326-462a-a11b-a3b0f3deb80f	30000000-0000-0000-0000-000000000025	a8e2895d-258b-4254-a10e-831fe2e714ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4fff1589-f89e-419a-bc62-d97e0f8bed2b	30000000-0000-0000-0000-000000000025	000624b9-a3a7-4443-a28d-42b2444b00f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
427b6814-32d9-4c0d-9dd9-39b038d10b0e	30000000-0000-0000-0000-000000000025	45bcebe4-a08b-4d6b-8eb0-ed691406a2f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
027c2753-49e9-4ca1-8eca-16585babfa04	30000000-0000-0000-0000-000000000025	6d08aad8-3704-4a0e-be38-0e38078235cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3aa5f224-f721-4f12-87ba-fffa9fb89f6a	30000000-0000-0000-0000-000000000025	a8032821-088b-4314-8459-612f42c1f487	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e92077fe-7343-4b5f-94ad-7024f0ceb298	30000000-0000-0000-0000-000000000025	c3174d70-183c-4fcb-99d9-1bfcfe8c5ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
233f21ca-e1e5-44a0-8935-182f295796a5	30000000-0000-0000-0000-000000000025	4d4f04fb-90f9-4275-88c3-ac7e766fe97f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aec9cd5f-6144-4596-a119-b8c66b6e795b	30000000-0000-0000-0000-000000000025	527a65aa-ce07-4aee-a46d-ad0f74866d6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
217de9bc-1fb7-4088-b698-3538ed738167	30000000-0000-0000-0000-000000000025	6aee0a3c-a1dd-44df-be43-95f7b5c47ace	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd87146a-ad41-408c-8843-778ae2e2b8b7	30000000-0000-0000-0000-000000000025	cc978377-e26b-479d-a949-1ff2d548523e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e5c7b85f-c086-4cbf-a242-916ea3727b68	30000000-0000-0000-0000-000000000025	7166f4b6-24a0-4e0b-92db-f25f3438e3ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
12a5f648-419d-4390-ae8a-c9fa6511acb8	30000000-0000-0000-0000-000000000025	962bd56e-d8ff-41aa-9c46-a5316af59693	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
57cca5b8-a7c9-45e4-8962-b9c325d1d7c9	30000000-0000-0000-0000-000000000025	85b37984-47a5-471c-bf9e-0408075180e7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c8dbbb35-3ab8-450a-8b3f-6b9a331ae4ec	30000000-0000-0000-0000-000000000025	42937b54-635f-4581-8029-5ed0bb16ec44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
404dcb21-1cd1-47f8-90d7-f90998e978bb	30000000-0000-0000-0000-000000000025	dbefc636-5eaa-4161-a097-c619ddac3a86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8bcff6b0-bf87-426d-8357-a647c0b4d743	30000000-0000-0000-0000-000000000025	f62030aa-6e84-4b31-b086-30a0b7c4eb6b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4618838-052a-4e32-babd-3d98b0ee0095	30000000-0000-0000-0000-000000000025	5227df64-0d80-417b-9ebc-c14c0c04d128	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d476fe7-5828-425f-bc96-af3a31508b57	30000000-0000-0000-0000-000000000025	20ab1b8f-674a-485a-8590-73e7d5ae292b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a008414f-ab98-4c22-a617-d75bc93beb27	30000000-0000-0000-0000-000000000025	38787e85-eb8a-425e-b1b5-a5ade5c01bd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c9ff9dbe-3099-43d3-a2ab-83810478f1fc	30000000-0000-0000-0000-000000000025	91f5a6d3-19ca-43cf-b7ba-8e14965abb1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eb802af4-1f82-4382-9ded-5fb395637865	30000000-0000-0000-0000-000000000025	05acdd4f-5c80-471f-a34c-07bd5e02d0d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d0f85f90-3567-4776-bf56-2219b2c204f9	30000000-0000-0000-0000-000000000025	025d9732-7986-4d78-846f-76be8c90d0b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9ff4a026-090f-44da-a3ea-f9000dcabaf5	30000000-0000-0000-0000-000000000025	14466e5f-3545-4b45-8be9-f26579da79ed	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
04b4b8d3-cd3b-49af-824d-ca1c65aba40f	30000000-0000-0000-0000-000000000025	40b70920-5584-4eb4-b0b9-50119e922276	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6bde0b5b-e75d-4c19-acad-97fd81361b1c	30000000-0000-0000-0000-000000000025	e6de2b73-7e9a-4d2d-b9da-8de2f3cd5e33	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
447182f2-efbb-4116-b0b2-cac8aaee0014	30000000-0000-0000-0000-000000000025	1a551a81-b67d-4b22-826d-19b2e6bf2810	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0b5fbe95-647e-409c-b731-0240577bff60	30000000-0000-0000-0000-000000000025	d494f6d5-d19f-4d8e-9266-3e5d4d67f828	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f689cfed-9299-4a6d-8573-b67f330ee164	30000000-0000-0000-0000-000000000025	5bf1c10a-60b0-48f6-a37a-681acf92e2a1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
60e6e837-98c7-425a-a9d2-09ce26ba45c6	30000000-0000-0000-0000-000000000025	a414f562-2b3b-445a-b0fc-afea7d7cbfcc	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c3f4a636-f45a-4fb5-9ebe-a942d67ff94b	30000000-0000-0000-0000-000000000025	0aa4022a-1732-4330-897b-53453b75e115	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c6bd6d8b-daff-4710-a3bf-8f93b402d36e	30000000-0000-0000-0000-000000000025	ae8e38e4-2f9a-4d41-ad7a-5ad643adeb6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d815dba5-66dc-474c-8714-3fc4fec73b35	30000000-0000-0000-0000-000000000025	0ca94e61-7f33-496a-a49f-fa184ff7d1b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ac5d9dab-6205-471c-8915-f4f010ceff8a	30000000-0000-0000-0000-000000000025	93dcca17-ffa9-4284-8e39-e3fa24c291d0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4880ccfc-edab-4492-885f-4f32d97964be	30000000-0000-0000-0000-000000000025	68231644-ad44-4aad-bd85-f0d480778e43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4712d20e-b5c2-4d0d-b2d9-50d24e30d520	30000000-0000-0000-0000-000000000025	5697928c-b0fb-4e50-b13e-b20e97ccb19e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3178be42-db95-4f89-a9a0-1a8b806e40a3	30000000-0000-0000-0000-000000000025	ae99d29a-8674-4d6a-939b-48917ec20165	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
21e1b750-997c-46db-bbfa-0edc735efacc	30000000-0000-0000-0000-000000000025	71ac72a3-b543-4caa-b218-bf8de4d7df91	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ea392a1-5754-40fc-ac25-caaaaceccf9b	30000000-0000-0000-0000-000000000025	b593be1b-8a46-4f14-860f-b4ce7517c027	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fb5be9f5-f34a-4ac9-aa86-5f141d74f89b	30000000-0000-0000-0000-000000000025	e17e8dd5-44f0-410e-b016-45a038847a8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86348dfa-d452-44c7-b9dd-a00b79bdaff1	30000000-0000-0000-0000-000000000025	86ff66f1-d058-4002-bfe4-21d679c46e05	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
79c43693-7ac5-462d-992a-bc02be31570e	30000000-0000-0000-0000-000000000025	047d7341-7b43-4ba1-bc88-fadc3b329e52	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1e51dcb5-5f70-469f-9121-bb73cd959dd2	30000000-0000-0000-0000-000000000025	cd27e8f1-921b-4dab-838b-0ddc201f9127	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fdfd4c14-e662-4a29-b38b-49d03d86fead	30000000-0000-0000-0000-000000000025	5f9d8bac-21c6-4473-84bc-2d2d0f6536f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
89dd4b12-2943-4e4d-8f80-67684dee7f4f	30000000-0000-0000-0000-000000000025	04df5331-112d-4d6c-9a56-7275aee8ab64	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5342e6b5-7768-4b0e-a7c8-1318acd83253	30000000-0000-0000-0000-000000000025	129cb3fb-2386-43a4-b74a-2c81c400ef43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
05f51481-2a71-40a5-9225-ebe7c5660081	30000000-0000-0000-0000-000000000025	c5f6cd5f-cecc-46f3-bb4a-659c20974b27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
044ef38a-9cb0-4c26-8cbb-b104e7a64f24	30000000-0000-0000-0000-000000000025	74b84b1b-81a3-44be-9c41-2b180cdc6642	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
76cfdeb8-9dba-41e5-ae7c-d71e78c69899	30000000-0000-0000-0000-000000000025	51529f89-5613-4592-8a09-ee4bf902eb0f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
97da9f6c-9dc0-4b71-ba6e-90e9470107bc	30000000-0000-0000-0000-000000000025	c0994526-32f7-40bd-a0b7-1a7c67420b82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b76f749e-6f45-4c15-8544-bef18215bc4e	30000000-0000-0000-0000-000000000025	b8b760c4-6e5b-45d7-9845-c015dfcc489a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7a771082-633c-4902-8507-4536436f2fe0	30000000-0000-0000-0000-000000000025	ac3d3f5c-5153-4dc8-8840-035bba54c16b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3dc19cac-a233-4ab6-a63a-90bee85147d6	30000000-0000-0000-0000-000000000025	7ed746b0-3759-4264-b503-c932dd6d33f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
68d514af-d108-4430-b6db-8375477fbd25	30000000-0000-0000-0000-000000000025	54873e28-fa11-49b5-8fc4-3f2d30f5df84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0c715e95-da9a-4ede-9f68-7896b66de2e0	30000000-0000-0000-0000-000000000025	5c60a119-5c80-4e0a-b6c0-c0a8d339a9d5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
993da336-4c49-4242-9cee-3e51ab5e09fe	30000000-0000-0000-0000-000000000025	47187efc-a9e1-4ada-bf93-8b524f3e1f57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e8c0ab2-303b-41f0-a3ab-c1543afaf37a	30000000-0000-0000-0000-000000000025	2664f781-a30c-4b6b-9aae-3793341e55ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3951f39c-61df-4a47-9ef0-de857213b1c7	30000000-0000-0000-0000-000000000025	ffac4eb6-849b-4324-b14c-f6687f23729c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e97e6055-ebbe-46ff-887c-716e08236bed	30000000-0000-0000-0000-000000000025	a43b4c8a-3fa9-4961-83e4-b0e9c7d62e90	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7c54610-9bde-4cdb-9356-721be4adb996	30000000-0000-0000-0000-000000000025	b2e3a40d-742e-4d61-9cb3-efc5f73b3c35	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
790e12dc-a7ca-4d40-959e-505410c4eb75	30000000-0000-0000-0000-000000000025	a8d6c4c6-81a2-40fa-8752-07e79509a77c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4171d559-8c5f-4a5c-b500-d348205898ad	30000000-0000-0000-0000-000000000025	adf62f84-c00d-4dcf-9b8b-e63331afcbe3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0fae1b44-7e61-4947-880f-96e3b3016928	30000000-0000-0000-0000-000000000025	a1373e81-05e6-42c9-a760-a0bfb9587b9f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a245f634-5af3-4799-bb41-9274f4feae20	30000000-0000-0000-0000-000000000025	9b93d58b-d85c-428a-a2b1-58b0354a9dc1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
307f3709-e9d4-4891-96ad-8de0e980ce39	30000000-0000-0000-0000-000000000025	3fe3d59d-c14c-4c39-83ac-7c86eb14b369	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56cd61e4-f7fa-40d2-9a3d-b91b089d70f2	30000000-0000-0000-0000-000000000025	ec9b1851-fb1b-4ec7-8c72-e5ca2a02b17b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d6904af3-cb3b-4e1c-ba2b-071277e1fc83	30000000-0000-0000-0000-000000000025	71d4413f-d6bf-453c-bfd0-ca224d6710f2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1274341c-62d9-45ca-9814-2a77eca4d4b9	30000000-0000-0000-0000-000000000025	0bf5b833-19ea-4d78-91e9-0894f75b6ce1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0286438-132e-4479-ae3c-e95e30ff2e25	30000000-0000-0000-0000-000000000025	ac4482ec-0777-4a02-8445-09b9d13e1c7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
59af8da8-9c84-4a3e-9993-753aa3a85633	30000000-0000-0000-0000-000000000025	c3efa356-206d-461f-9baa-ddcfbbc5c151	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5d6701b7-5c8d-46fb-aba0-b2e6fe720608	30000000-0000-0000-0000-000000000025	43f2017b-a7b4-4528-8917-e47ce7ba3ff1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0e9a549-2e87-421f-bd2c-ebf6db481566	30000000-0000-0000-0000-000000000025	5d7be33b-cce0-4614-98cd-9fb3db7c6ffe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a5fa4e3b-d37d-401e-9041-21e1ef6293cd	30000000-0000-0000-0000-000000000025	5a3d559b-6237-4471-b7ea-fc323896703c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
473d9446-756e-454b-91e1-f341f78ae9d2	30000000-0000-0000-0000-000000000025	794f18b5-990e-4d6f-8953-83e9f915a233	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5efdef6e-5e9b-42ed-8bc0-b697dd22a839	30000000-0000-0000-0000-000000000025	97e168ce-ebe5-4e00-b2b7-af293cbe6709	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c4c1e7bb-38e8-48d8-b077-b062f5059819	30000000-0000-0000-0000-000000000025	99da9f53-01e3-412b-ab02-c6b05f210969	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
781aed3d-5cf0-49b3-b8fe-bde6a4933c9f	30000000-0000-0000-0000-000000000025	2d05f732-2592-4a06-b0b1-ab5820aa5d7c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c453b09a-f4a8-492a-919d-811a03d0d34e	30000000-0000-0000-0000-000000000025	aa717406-01b2-4be5-95ab-74a97c09966c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
081af92d-cf16-4efe-85ec-5550bbd9151a	30000000-0000-0000-0000-000000000025	1e21dcc4-f8b9-4e8e-b96b-1f3695ef4d5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
39a88456-8838-428f-a8c8-f9075b9c20c2	30000000-0000-0000-0000-000000000025	bfd414b1-62e4-42ec-97f6-1de971893a27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4741af5-eb2f-4aad-9782-e7dbff6a2568	30000000-0000-0000-0000-000000000025	ab8c4925-5f86-4308-9509-012b7525be32	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ed1e355f-3dbe-4821-a11f-7cd55a3aee0e	30000000-0000-0000-0000-000000000025	36b4aeb5-b6a0-4d74-bfbb-94c6854bc1f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f39e6fcb-7862-4186-93b4-8ad9f8026692	30000000-0000-0000-0000-000000000025	f7c417a4-dbdd-4022-9cd1-6a30e304a82b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
af2cabb3-5dfe-4c6b-894b-9cf56ddedf28	30000000-0000-0000-0000-000000000025	3b4b5204-c3b8-4891-bc94-4dd09a35bed3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
20a6222f-645a-4861-b30a-93e860d3dcf2	30000000-0000-0000-0000-000000000025	507a9dd5-8db8-4c2b-83ab-1c7b528711e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa910970-ec50-4c1a-bff3-21acae96db06	30000000-0000-0000-0000-000000000025	b605856a-d738-4dfd-a22e-8436c3bb8bae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0b9df5c4-672c-4587-b3bc-4f38eb0a8d7f	30000000-0000-0000-0000-000000000025	dbcc9104-ae55-411b-b938-dda042dfbe0e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0042b9fd-eb84-47ca-a579-e722d32a4af4	30000000-0000-0000-0000-000000000025	18d8badd-1df5-4c2f-9968-abe9b4e6eeb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ebc48296-35a4-428c-ab78-98677a8ece64	30000000-0000-0000-0000-000000000025	80bf8598-5f04-4054-b79b-ef163f349aa2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
95e47bb4-e959-4fe9-8409-a37f651cf903	30000000-0000-0000-0000-000000000025	aeae6e54-d3c0-4446-bc12-42fe777d6cf5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b191d63-5c3f-47e8-9986-a4049bc622df	30000000-0000-0000-0000-000000000025	f0ce63a3-be21-40fa-b339-845707017413	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b0f1a41b-5076-46f9-9170-b307db7b8d89	30000000-0000-0000-0000-000000000025	b79aa573-a1d6-42f1-937a-a66e7fa5e988	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9776dbfb-ca4c-4ce1-84df-e22d9014281b	30000000-0000-0000-0000-000000000025	f0c19083-0882-4547-9cab-b99d326afa98	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d3f439da-f4c3-4b89-9efa-7b14998cc5e7	30000000-0000-0000-0000-000000000025	36c3931d-52e4-4ff9-abe5-5a8357fc9f1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d190c1ec-3be8-4d65-9af3-3ef82811484e	30000000-0000-0000-0000-000000000025	2ca8ec87-6867-48f5-86da-f955278edaf0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1b80879c-b85c-4082-96a5-e338a9e97e1c	30000000-0000-0000-0000-000000000025	930e32f1-d5a7-43d8-824a-7b889f9ee59f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1d30822-ded3-4d4c-916f-c26e95795416	30000000-0000-0000-0000-000000000025	8b3b1738-9d8f-461d-b206-8ff4930e471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0b6a2da-0d54-4a0b-9f7a-e3994b66c20e	30000000-0000-0000-0000-000000000025	9238bfcb-8009-41cc-bbce-8efc44b909f4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
13c9cd8c-f571-4659-a648-6ca958ad8f7a	30000000-0000-0000-0000-000000000025	c151e12f-1830-45e8-9e5c-6d6b7fc7d1c5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
90ea5753-af38-40c3-9eb6-bd3cdb55991d	30000000-0000-0000-0000-000000000025	13147579-efd2-4305-9feb-7710b5be7c9e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
229f1b34-7a26-4eb3-ba1b-fa0d3f43aca5	30000000-0000-0000-0000-000000000025	6a4f14eb-e623-4702-aefd-e9ef01100579	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ad945ecc-0149-4570-a1bb-07fb943723d4	30000000-0000-0000-0000-000000000025	146bac6a-0f6f-43d7-b347-4e523fd0ad82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8840f770-9806-4ddc-8fd3-363462eb2ae1	30000000-0000-0000-0000-000000000025	20fc3f33-3ee3-4f93-94b0-ec413116623b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cf40f2b6-d411-4ef3-8b49-baa9214f58fb	30000000-0000-0000-0000-000000000025	4885a1bc-c56a-4b34-b1d0-bd82a4701b5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cedb170a-f730-4c77-a92a-c0b578409376	30000000-0000-0000-0000-000000000025	c5e54fe8-029a-4ff0-bf9f-b4b0ead8db71	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1fc0b0d7-3d8e-4b60-8615-505c62f3a6b4	30000000-0000-0000-0000-000000000025	4718ebfc-3a17-4a2c-997a-f7867af5d20b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa27c014-8799-491f-a7e3-14a07705e3c4	30000000-0000-0000-0000-000000000025	2b8af564-b416-4640-ae39-41dfcecccecd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
441d3d4d-fbee-4f72-b9d2-8972410c6474	30000000-0000-0000-0000-000000000025	7c4c2bcd-b9e1-46d6-86f8-a6709071f42e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0307fb81-b95f-4df6-9982-f0f296e04e7a	30000000-0000-0000-0000-000000000025	587cdf5d-3aa6-49e8-9057-65486c7336c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0817a14a-75c8-4e45-95ca-093f7c459f2a	30000000-0000-0000-0000-000000000025	22efdb31-1e45-44ff-9f59-767eca7cf65a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e9d0962-3ccf-468e-bf18-36639065bb07	30000000-0000-0000-0000-000000000025	3487115f-c518-4dd8-89e0-cf155c3e48c9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
71659040-58ae-4c46-8108-a186cf0173e9	30000000-0000-0000-0000-000000000025	69569a5f-01bc-4ed7-aac7-812bc1dfecd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e81f1d4a-a46f-4a17-b731-7e2261b48ba3	30000000-0000-0000-0000-000000000025	2d4823a7-baa8-41b3-898d-ffb8ca2b21ff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
40c84379-5ed7-4ab9-ac25-7e768d99ca3d	30000000-0000-0000-0000-000000000025	d636de8f-c3ac-4b74-b8ef-7692f6e8a0c6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7d5f8cf-02f3-418f-b7d9-7e9cf98e6c4d	30000000-0000-0000-0000-000000000025	450b8a49-9926-4857-b2cf-c5579612bef9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d665c855-90a5-481f-aaf1-de2aca5a2972	30000000-0000-0000-0000-000000000025	ff225bee-30b4-422b-9ced-f5b64ce80633	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0edf4275-870c-4406-b7bb-8c5d42f75d32	30000000-0000-0000-0000-000000000025	80c4f6e7-44dd-4c45-98c3-5389fd3e24ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fdccc25c-ff0a-41e1-8d14-ea563f2c4713	30000000-0000-0000-0000-000000000025	951657e5-27c1-4f6a-98a1-7bdbcef1ffbb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f03f32e5-7089-4451-a643-53cd408cdc75	30000000-0000-0000-0000-000000000025	6232079a-2202-4ed6-a2ef-bce302635917	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4d6798da-3cde-4d38-8596-98567741579f	30000000-0000-0000-0000-000000000025	c618ca05-0282-4ee8-8deb-0451ccd633e2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
54e6f285-fc2a-43cb-85f5-6a2fc0cee79d	30000000-0000-0000-0000-000000000025	2a2ba21a-1bbb-45d0-b90e-b233271102b5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1dcf02e8-9598-4256-b841-f0aa12e2e3cd	30000000-0000-0000-0000-000000000025	84d0ae41-80a2-44d9-bdd7-9badfe2cf9da	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3259670c-a02d-4571-9ed3-8bcb8c4b106d	30000000-0000-0000-0000-000000000025	7d72292a-0ff8-43f6-b3cb-dd1b3efd0961	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d2b89292-8b72-48ca-9a54-507e35eeb8b0	30000000-0000-0000-0000-000000000025	6874bcb6-7251-4a56-afaf-4a5e310be0dd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
809a9e0d-5977-46cc-a546-af5060b8af05	30000000-0000-0000-0000-000000000025	aebd8f03-95ab-4c17-ac51-9c7e9f3c96e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1121e51f-9ccc-4a05-870b-c576e9f7fec4	30000000-0000-0000-0000-000000000025	d3b5f581-e820-4fd9-9aef-8573ca8b0040	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3b2010f3-7f8f-4ae7-bd17-1bffa2289dd7	30000000-0000-0000-0000-000000000025	281af0e1-953c-444a-a81d-f55c31e32157	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8726f3f2-9bb6-489d-9618-a28930c37253	30000000-0000-0000-0000-000000000025	4ecf5f3f-06a3-40c0-b9a2-df988b10697e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5c7092a-2d5c-4d42-a027-c3055555663c	30000000-0000-0000-0000-000000000025	5c9a7807-2405-4860-97cd-496d6a0bb711	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dcbdeef0-ed3e-4213-8c36-d2514b6b5cc1	30000000-0000-0000-0000-000000000025	9a2f91a4-2741-4d30-8683-1a1458d65c75	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d15efd3-a306-4b3e-a658-0795ccb0af47	30000000-0000-0000-0000-000000000025	e7acf0c9-5335-4f9f-a9ee-60dd05de6855	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
81ee3f16-4df9-49d3-a89e-7ed3d406ed58	30000000-0000-0000-0000-000000000025	9450b4b5-5da6-46f2-9b41-c459d7544c49	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6511c202-0ccc-4d5f-9dc8-4c40cd663606	30000000-0000-0000-0000-000000000025	9f78189c-9ac2-45e6-baa6-0a3bd4d83002	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5eab5ed4-800c-4bce-9efe-1858c7adb77b	30000000-0000-0000-0000-000000000025	737320f4-5f74-4d8f-90cb-c40ba20225f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c3ac7f58-6c55-4e2f-821f-e26f01e2f305	30000000-0000-0000-0000-000000000025	124dc60e-d42a-48d6-a673-a6506b797782	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
782f90a8-5fc2-4db1-b1e2-8dde6b26b846	30000000-0000-0000-0000-000000000025	22185dcc-ed86-48f6-8af3-d37511d5289e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ba839353-c8bc-4298-8ad0-84a857fc18b9	30000000-0000-0000-0000-000000000025	c5f5c4a2-8b82-4d50-be27-5a9ede9e0012	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
60efef03-0f81-4438-848b-448059d554c5	30000000-0000-0000-0000-000000000025	ec0babf2-7c8e-4da4-8269-839eb8cecc6f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c24274d1-ab76-4f04-9e1c-66d655a2f8af	30000000-0000-0000-0000-000000000025	b33d4419-1dbe-4b25-924e-a3c5abfde407	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1038151f-39ba-4663-8a27-466ee831a705	30000000-0000-0000-0000-000000000025	7d650375-1778-4c88-a6f7-c28a33534c8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bcc52e29-1d2f-42c9-8c7c-0f17111584bb	30000000-0000-0000-0000-000000000025	e8ba3409-cec0-4c0b-bfe0-311426fdce37	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ac252b7a-2c49-4316-bc54-06e5ae11f985	30000000-0000-0000-0000-000000000025	ab003347-c5a0-4e5a-ae73-9398be2077a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3cc2e7d0-395d-42ef-87d8-8c100af1ac3e	30000000-0000-0000-0000-000000000025	18b00f71-49ee-4043-8f62-09279422ab11	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa7f1291-a38e-4171-9bed-cafee4998dac	30000000-0000-0000-0000-000000000025	f1f91dc0-98c4-49ce-b371-8ef4dcd0f85e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2bb3c0fa-6483-4614-be7b-c6213cde2226	30000000-0000-0000-0000-000000000025	c19a5f28-d85c-4107-93b0-2d0f4292ac86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
904c381c-b0f4-4d74-a5f3-44401cb312dc	30000000-0000-0000-0000-000000000025	0ea5bed8-3f62-47ec-9731-ba3759814e18	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
114f612c-7c4c-4f6f-abde-550d169fc43b	30000000-0000-0000-0000-000000000025	35e6b080-3a95-444f-80a0-4eebbad3f8f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1b51d93-38b3-4bd4-a25f-7ec4165cd0dd	30000000-0000-0000-0000-000000000025	b04178b8-7b5d-4371-8843-2e147331b74c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c265415a-d079-4495-808f-178abed0a504	30000000-0000-0000-0000-000000000025	89b87564-64d7-4bf8-9261-14d4a7c0da87	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ed9df7d4-362e-42e9-800b-06e5462af5f5	30000000-0000-0000-0000-000000000025	66991c98-69c1-4cca-8284-8ca2658c978d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f2dbd75f-7b5f-4a60-97d9-cecc12c00c47	30000000-0000-0000-0000-000000000025	f3ef20d7-367c-466b-bd81-ee1cf0b4f2a0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08ee7bec-6934-4cfc-b7d6-7c250da3c084	30000000-0000-0000-0000-000000000025	96530780-06fb-4909-b7d5-7e87b8570c4d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8541078a-1c27-4b63-941f-8e2f15ffadcf	30000000-0000-0000-0000-000000000025	3a3e7bd6-0d56-4dff-9f46-1c7e94ba21a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4a20d2c-3477-46f7-af5a-47fadfbea5f6	30000000-0000-0000-0000-000000000025	d788d186-635b-4256-9d8b-166b6d3af7b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8f50c54a-c801-40d9-8f04-a89948df3dc9	30000000-0000-0000-0000-000000000046	f52add5b-57a5-4e73-8216-3729d3322315	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
41f844a7-26dc-4066-b114-924d33da2693	30000000-0000-0000-0000-000000000046	babe9ea2-3ee3-4a61-81d7-7259079b441f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1de4640e-d2ac-4505-84ab-81bdd5b3be81	30000000-0000-0000-0000-000000000046	fd947925-54e8-4dd6-acba-20d2e7dfa067	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b983ab6e-da8b-4d1d-ab2f-7e0ecd99d2d5	30000000-0000-0000-0000-000000000046	a64e461f-7237-4074-9eee-b68ba7cb82ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
74b7e356-1f8f-4e86-9dbe-63d445c06230	30000000-0000-0000-0000-000000000046	f17718f9-5716-44f0-87dc-ad037c68f166	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
35a3d6d5-5978-492a-9a09-3911624632ac	30000000-0000-0000-0000-000000000046	e48d461f-ddef-4a17-bd93-466de7caed23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
afcc46ba-2c5e-4699-bb3a-50659e06eccb	30000000-0000-0000-0000-000000000046	68103054-3055-4297-9cfb-ebe7b5099d8f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d6360a77-0327-46f9-8407-92bf67ef07f3	30000000-0000-0000-0000-000000000046	070900e4-7f56-4a11-a3d3-ca7c67b7a96c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a996cd1-6a35-45bf-8821-e0394945ad22	30000000-0000-0000-0000-000000000046	3612a7f5-a4b1-4f70-8834-33698557471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6aedb6b1-db7c-4d97-b474-0339cc24ce86	30000000-0000-0000-0000-000000000046	68bba9a3-b542-4a30-8aba-1e37be020ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ea312b1-c611-469d-afe5-1596f12d8010	30000000-0000-0000-0000-000000000046	bea1330d-6bab-4841-a6e4-9397ce7d5110	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
47c69e93-6a03-41e3-ad4f-2be5ab4be0e7	30000000-0000-0000-0000-000000000046	7edaeb8a-3436-4ef4-a13c-29e8826c140a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f7aff692-bfd2-45f2-af24-cfd71a71df05	30000000-0000-0000-0000-000000000046	ea925bae-201c-4f4c-899e-32ccaa1106b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
38039931-448b-415c-9a00-93fc57f78659	30000000-0000-0000-0000-000000000046	5cac084c-73a9-4bd2-8237-64b0132327e5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e96ba24b-d0c3-4cec-bd0a-c5ae06f07715	30000000-0000-0000-0000-000000000046	d7265537-b064-4b06-960d-70daae9182e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7b99ffe2-a18d-4fa0-85b9-5fe213c8e1f3	30000000-0000-0000-0000-000000000046	634a066c-42bf-415c-977a-82376cfb11ba	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8e2bc2c6-5da8-46ce-bbf6-04f0e8c570ea	30000000-0000-0000-0000-000000000046	456134a1-fa6e-4e2f-8d0e-a09797091ba8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
87af6fd2-d01e-4324-b801-a7aa6a34f0e4	30000000-0000-0000-0000-000000000046	7551f6b1-f9fb-4c4b-9088-d3d7cad5c272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a55ac103-ec9f-4483-aac7-809ae534faa7	30000000-0000-0000-0000-000000000046	ec93c974-86ec-432b-91ab-82d32d41f87e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fc88e3c3-4536-472c-a8ff-fa2bba641181	30000000-0000-0000-0000-000000000046	1843e3d7-72eb-4071-97f3-fc728f613433	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
74951e6f-f688-4ba3-a8bf-7d0e8da976d4	30000000-0000-0000-0000-000000000046	2e9883f4-fef9-4801-aaeb-9847c127a70e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f3802d05-0d37-45f5-8806-468dfcf6ca6e	30000000-0000-0000-0000-000000000046	de1baec3-a343-4cdc-8367-d8d6dbaa78eb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0cd01647-ccfd-4e64-8fd6-c6543a1c79d6	30000000-0000-0000-0000-000000000046	feaebaf0-d05e-443b-9862-aa6143714411	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
37bb11ad-9c88-47ba-a2c7-9c2b999e5555	30000000-0000-0000-0000-000000000046	b9ec1f9e-af93-425f-837a-40949cf77b70	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a90fb67a-d086-4d09-a7f2-f7024b3f30bc	30000000-0000-0000-0000-000000000046	600a4c18-4a87-4040-8fa0-1f9b3d2fcb62	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5a07700a-f6d1-4db2-93e2-c95b721ca576	30000000-0000-0000-0000-000000000046	d82b57d6-7c41-4518-9e7d-7230979936ce	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
322bc013-383b-40cd-ac08-a14fb2087920	30000000-0000-0000-0000-000000000046	5fe88897-2f3d-4ef4-a478-f5054c3e2d7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0acb5a3d-9fb0-48ab-b8d4-4c4ac94383c5	30000000-0000-0000-0000-000000000046	4343711d-adf5-49d4-a227-7ef966e02423	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2abfe789-faa8-4562-8e76-e4c561c4e446	30000000-0000-0000-0000-000000000046	632955da-9cd5-4d0f-bcd1-f6e4096787f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b1d3f2af-9d06-453c-a66f-ce6bc1d73a12	30000000-0000-0000-0000-000000000046	0309b085-7150-4fdb-9de7-ad4cd26748d3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b3ac7b22-070f-4bf2-8e66-d90d4275cb94	30000000-0000-0000-0000-000000000046	2d4df240-a256-4609-b816-4828510605ca	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f21c972f-57f7-4a01-a643-805acb63e9fa	30000000-0000-0000-0000-000000000046	a11a5cec-67a6-4cc8-b558-b79b572b6cef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bf5f7284-f63b-4f1a-bd68-dcf4d4781420	30000000-0000-0000-0000-000000000046	7500fd86-5c31-42da-950d-8d1e93930d48	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2a8a0ca9-0373-4342-8b5d-0ad3540e584a	30000000-0000-0000-0000-000000000046	6e726600-4a51-4bdb-9e4f-e3be763a195d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
659e5666-31ff-4200-a702-e234e98ed09d	30000000-0000-0000-0000-000000000046	11a0861a-7699-4845-a42c-3b1367ee6a10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de48ea2d-e0cf-4637-b996-3cffb250f84b	30000000-0000-0000-0000-000000000046	c86536fc-1ff4-4ea8-880c-b10005328721	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
01905352-31c5-4b08-bbeb-5c810bdef826	30000000-0000-0000-0000-000000000046	b7ce9a3e-14a2-43f8-a9cf-d5104d1c03e0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
683916f4-67ad-49a3-ae45-ae488f51a026	30000000-0000-0000-0000-000000000046	3e204619-4af6-483e-abcc-43b97b42becd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f46c1f0f-587f-448e-86b5-1c08ee8a604e	30000000-0000-0000-0000-000000000046	abe24d30-8fef-40af-91b9-4bd5b376870a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
349473c6-8c0f-4020-8157-0a5e08dc4ca9	30000000-0000-0000-0000-000000000046	cb041012-bf12-4fc5-9b99-c35cb36130e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b6f09b47-1c91-47d1-9740-8a5a71d93f95	30000000-0000-0000-0000-000000000046	743f330d-5d55-4882-9830-0eef26ddc6ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
454ca898-ef73-4f18-b9c6-fd3348ad106d	30000000-0000-0000-0000-000000000046	55aa870e-0553-4357-825b-5698faaaaf8c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
40386825-25aa-4800-aca5-95e61fc39b3d	30000000-0000-0000-0000-000000000046	858b4d04-ef7d-423d-8497-a2ec0dfd8442	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c805cced-ad80-49bd-aa45-fc1ba5f3b9a3	30000000-0000-0000-0000-000000000046	a8e2895d-258b-4254-a10e-831fe2e714ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
26d2b1d3-89c5-4b14-90d3-669f7d837218	30000000-0000-0000-0000-000000000046	000624b9-a3a7-4443-a28d-42b2444b00f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86e2e47f-cfd9-4eda-91cf-871174062903	30000000-0000-0000-0000-000000000046	45bcebe4-a08b-4d6b-8eb0-ed691406a2f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
12d6ffbc-910d-4eb0-aba3-7c498f772f51	30000000-0000-0000-0000-000000000046	6d08aad8-3704-4a0e-be38-0e38078235cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f9f44483-dfbb-465b-8978-e237e85dbe89	30000000-0000-0000-0000-000000000046	a8032821-088b-4314-8459-612f42c1f487	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
63f25be4-27b3-4b30-b7f4-6ee40e3c936a	30000000-0000-0000-0000-000000000046	c3174d70-183c-4fcb-99d9-1bfcfe8c5ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9b12a181-65cd-4a40-8b23-3a7dcfde700b	30000000-0000-0000-0000-000000000046	4d4f04fb-90f9-4275-88c3-ac7e766fe97f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
776aa6e2-3c85-4461-a990-528f4850df7a	30000000-0000-0000-0000-000000000046	527a65aa-ce07-4aee-a46d-ad0f74866d6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4e82f883-0297-4424-b888-b3917253b11d	30000000-0000-0000-0000-000000000046	6aee0a3c-a1dd-44df-be43-95f7b5c47ace	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
db2de7de-b8ae-49eb-8248-49e452d1ab2e	30000000-0000-0000-0000-000000000046	cc978377-e26b-479d-a949-1ff2d548523e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cded825d-9fc8-4da2-9adc-b845f2b3efa3	30000000-0000-0000-0000-000000000046	7166f4b6-24a0-4e0b-92db-f25f3438e3ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
772e038f-c98a-4acd-880d-9afe64d265d8	30000000-0000-0000-0000-000000000046	962bd56e-d8ff-41aa-9c46-a5316af59693	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a858ab70-e528-462a-b289-c0165ba3747d	30000000-0000-0000-0000-000000000046	85b37984-47a5-471c-bf9e-0408075180e7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56c182fc-dbf5-48b4-bb98-dca40ba03684	30000000-0000-0000-0000-000000000046	42937b54-635f-4581-8029-5ed0bb16ec44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1203a2d4-3cf1-4bc3-9457-5b4e77c0b616	30000000-0000-0000-0000-000000000046	dbefc636-5eaa-4161-a097-c619ddac3a86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1f46da11-cc3b-4f1a-a32a-b5e7be080ffb	30000000-0000-0000-0000-000000000046	f62030aa-6e84-4b31-b086-30a0b7c4eb6b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
983679a9-bf03-4b90-915b-e834bc91b227	30000000-0000-0000-0000-000000000046	5227df64-0d80-417b-9ebc-c14c0c04d128	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d055094-2b5a-478c-9c67-9d7595e0de44	30000000-0000-0000-0000-000000000046	20ab1b8f-674a-485a-8590-73e7d5ae292b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
75aeb5ba-6f93-414f-a218-d7f019024a0f	30000000-0000-0000-0000-000000000046	38787e85-eb8a-425e-b1b5-a5ade5c01bd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ab048f03-18b3-4c84-9052-c8043db344f0	30000000-0000-0000-0000-000000000046	91f5a6d3-19ca-43cf-b7ba-8e14965abb1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
06f52157-3141-47d8-9a04-a7e6995c4a25	30000000-0000-0000-0000-000000000046	05acdd4f-5c80-471f-a34c-07bd5e02d0d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fd4a5697-bacc-4a2f-8dee-0a01cd151b0b	30000000-0000-0000-0000-000000000046	025d9732-7986-4d78-846f-76be8c90d0b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de4615ed-9706-46d4-8360-646cc0de06ce	30000000-0000-0000-0000-000000000046	14466e5f-3545-4b45-8be9-f26579da79ed	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
38156491-4181-451d-bd7f-b3b4653e2865	30000000-0000-0000-0000-000000000046	40b70920-5584-4eb4-b0b9-50119e922276	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
64a575da-42f3-48ff-9aed-5a94e6124bbf	30000000-0000-0000-0000-000000000046	e6de2b73-7e9a-4d2d-b9da-8de2f3cd5e33	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
16a75637-215f-4425-a284-d9b9f647f0a2	30000000-0000-0000-0000-000000000046	1a551a81-b67d-4b22-826d-19b2e6bf2810	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c9600a96-3f1f-4710-9c40-0fa2d9d828b5	30000000-0000-0000-0000-000000000046	d494f6d5-d19f-4d8e-9266-3e5d4d67f828	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8e7f31c-bc12-49f5-b085-cdffaaac2013	30000000-0000-0000-0000-000000000046	5bf1c10a-60b0-48f6-a37a-681acf92e2a1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
99ab5cd6-a09d-4033-a87d-3bf223919b0c	30000000-0000-0000-0000-000000000046	a414f562-2b3b-445a-b0fc-afea7d7cbfcc	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
37321469-393f-4e66-ba2e-5d975991b0fe	30000000-0000-0000-0000-000000000046	0aa4022a-1732-4330-897b-53453b75e115	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e1aa5fdc-8ee9-41d2-a972-5fc8a20a6b53	30000000-0000-0000-0000-000000000046	ae8e38e4-2f9a-4d41-ad7a-5ad643adeb6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
60dd8f8d-d511-475c-bf90-f515e0072b24	30000000-0000-0000-0000-000000000046	0ca94e61-7f33-496a-a49f-fa184ff7d1b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
51807f84-66db-419c-9645-f5b1dc0789d3	30000000-0000-0000-0000-000000000046	93dcca17-ffa9-4284-8e39-e3fa24c291d0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ac963917-5f04-4dab-8035-0eb499178757	30000000-0000-0000-0000-000000000046	68231644-ad44-4aad-bd85-f0d480778e43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec5421c1-150c-4aba-8e9f-6c43116fbd35	30000000-0000-0000-0000-000000000046	5697928c-b0fb-4e50-b13e-b20e97ccb19e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8aeaf63f-ab6d-410a-b7e8-f1547f5ea960	30000000-0000-0000-0000-000000000046	ae99d29a-8674-4d6a-939b-48917ec20165	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7206d43c-bf39-4ef5-b40e-c7d6d9ddc8be	30000000-0000-0000-0000-000000000046	71ac72a3-b543-4caa-b218-bf8de4d7df91	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7668fd5e-093f-4061-ad7f-ba3e90c3ec6a	30000000-0000-0000-0000-000000000046	b593be1b-8a46-4f14-860f-b4ce7517c027	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
828f8b6c-5c93-47f3-9a36-b924a56f1539	30000000-0000-0000-0000-000000000046	e17e8dd5-44f0-410e-b016-45a038847a8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e2221b1d-1ac9-49c8-bd19-df03f202a30c	30000000-0000-0000-0000-000000000046	86ff66f1-d058-4002-bfe4-21d679c46e05	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
04c7504e-2524-4200-8379-d8334b0857e2	30000000-0000-0000-0000-000000000046	047d7341-7b43-4ba1-bc88-fadc3b329e52	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ca5175e1-5950-40a7-8646-5f2b7e29a51f	30000000-0000-0000-0000-000000000046	cd27e8f1-921b-4dab-838b-0ddc201f9127	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a61b3a62-44cc-41ff-9d2c-eb78a76af3d6	30000000-0000-0000-0000-000000000046	5f9d8bac-21c6-4473-84bc-2d2d0f6536f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9ebdc39a-c716-45af-92cd-25a5622230f0	30000000-0000-0000-0000-000000000046	04df5331-112d-4d6c-9a56-7275aee8ab64	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4df0a446-7459-4925-8c3a-ba6c3acbf88c	30000000-0000-0000-0000-000000000046	129cb3fb-2386-43a4-b74a-2c81c400ef43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e326dc0f-a57a-46e5-a0cd-46c3adf27027	30000000-0000-0000-0000-000000000046	c5f6cd5f-cecc-46f3-bb4a-659c20974b27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa2007fb-c12f-479d-bcdf-3586117b0d76	30000000-0000-0000-0000-000000000046	74b84b1b-81a3-44be-9c41-2b180cdc6642	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5f25c80f-87cf-4400-856f-f499f75aa27c	30000000-0000-0000-0000-000000000046	51529f89-5613-4592-8a09-ee4bf902eb0f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8a562016-4de6-4211-b6a3-f79f0f3ab691	30000000-0000-0000-0000-000000000046	c0994526-32f7-40bd-a0b7-1a7c67420b82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
94ee1c8e-7179-44dd-ab3a-cdca799015ea	30000000-0000-0000-0000-000000000046	b8b760c4-6e5b-45d7-9845-c015dfcc489a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c0a65546-b022-4dfe-8928-d2ff1de21e8b	30000000-0000-0000-0000-000000000046	ac3d3f5c-5153-4dc8-8840-035bba54c16b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
395c6d13-5282-4d6f-b97e-112e6b7e604e	30000000-0000-0000-0000-000000000046	7ed746b0-3759-4264-b503-c932dd6d33f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef45a284-9844-4d01-9864-9e6984870007	30000000-0000-0000-0000-000000000046	54873e28-fa11-49b5-8fc4-3f2d30f5df84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9c0302c6-21ed-40f9-8027-094bf591d3c8	30000000-0000-0000-0000-000000000046	5c60a119-5c80-4e0a-b6c0-c0a8d339a9d5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6e4946b9-6f85-48aa-83de-669836be0be7	30000000-0000-0000-0000-000000000046	47187efc-a9e1-4ada-bf93-8b524f3e1f57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c668af90-8cc5-47e3-9490-91e6bc7d5ce6	30000000-0000-0000-0000-000000000046	2664f781-a30c-4b6b-9aae-3793341e55ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f8bcc49-01c4-43e9-8975-f1015c360f68	30000000-0000-0000-0000-000000000046	ffac4eb6-849b-4324-b14c-f6687f23729c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c31408f6-8428-4ec6-8c86-980c179d9959	30000000-0000-0000-0000-000000000046	a43b4c8a-3fa9-4961-83e4-b0e9c7d62e90	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b8698f23-935d-4253-be55-484d5aaa7a05	30000000-0000-0000-0000-000000000046	b2e3a40d-742e-4d61-9cb3-efc5f73b3c35	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fe4557cf-aad0-414d-88f5-a74ea7dfba85	30000000-0000-0000-0000-000000000046	a8d6c4c6-81a2-40fa-8752-07e79509a77c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7e209d2a-6a65-4f13-b1f3-17a0b64bdd4c	30000000-0000-0000-0000-000000000046	adf62f84-c00d-4dcf-9b8b-e63331afcbe3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f7d18106-4d70-4d7c-bed4-d36d5fff904b	30000000-0000-0000-0000-000000000046	a1373e81-05e6-42c9-a760-a0bfb9587b9f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c27149cc-e382-4cf7-9791-473ff08c8776	30000000-0000-0000-0000-000000000046	9b93d58b-d85c-428a-a2b1-58b0354a9dc1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
63418bb9-de0a-48db-99eb-d8290d58f121	30000000-0000-0000-0000-000000000046	3fe3d59d-c14c-4c39-83ac-7c86eb14b369	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1811f8c8-08e4-4448-81e4-b43eb64a98e0	30000000-0000-0000-0000-000000000046	ec9b1851-fb1b-4ec7-8c72-e5ca2a02b17b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e3a8aa8e-7e22-4d8d-889a-577ce672710e	30000000-0000-0000-0000-000000000046	71d4413f-d6bf-453c-bfd0-ca224d6710f2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c08ff94d-1cbf-4ca1-9b7a-f5a886277731	30000000-0000-0000-0000-000000000046	0bf5b833-19ea-4d78-91e9-0894f75b6ce1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ae09eec-ced1-4996-88aa-6e8e73602c61	30000000-0000-0000-0000-000000000046	ac4482ec-0777-4a02-8445-09b9d13e1c7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d0520f08-2040-46e9-81e8-8b8610860896	30000000-0000-0000-0000-000000000046	c3efa356-206d-461f-9baa-ddcfbbc5c151	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
46149d98-a269-426d-a4f5-29ba16a5af43	30000000-0000-0000-0000-000000000046	43f2017b-a7b4-4528-8917-e47ce7ba3ff1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b3b17d54-2b78-4c46-880c-056dea2351fe	30000000-0000-0000-0000-000000000046	5d7be33b-cce0-4614-98cd-9fb3db7c6ffe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b2da130-8f64-427f-bb3e-0adfd96747b9	30000000-0000-0000-0000-000000000046	5a3d559b-6237-4471-b7ea-fc323896703c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef026fee-6ed4-4bd2-9e3e-ae823e9a3e93	30000000-0000-0000-0000-000000000046	794f18b5-990e-4d6f-8953-83e9f915a233	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a3c9b3fd-f176-4a62-bc78-95fd64fcd97d	30000000-0000-0000-0000-000000000046	97e168ce-ebe5-4e00-b2b7-af293cbe6709	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c3cb5c7-91b6-404c-96ef-44f49a079424	30000000-0000-0000-0000-000000000046	99da9f53-01e3-412b-ab02-c6b05f210969	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
40120713-3bc7-44d1-a011-e9699e8ca6cf	30000000-0000-0000-0000-000000000046	2d05f732-2592-4a06-b0b1-ab5820aa5d7c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ce49e072-8c74-40cf-b82e-f0214de575ff	30000000-0000-0000-0000-000000000046	aa717406-01b2-4be5-95ab-74a97c09966c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d4568df-5311-4650-bca1-635b897ebe32	30000000-0000-0000-0000-000000000046	1e21dcc4-f8b9-4e8e-b96b-1f3695ef4d5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
821bdda0-7e65-49af-b38e-9d0f9cc4e768	30000000-0000-0000-0000-000000000046	bfd414b1-62e4-42ec-97f6-1de971893a27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d8f190c-65dc-45a2-bce6-b9642771fb93	30000000-0000-0000-0000-000000000046	ab8c4925-5f86-4308-9509-012b7525be32	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e9d1a994-b02a-4f88-a784-fc2113329b82	30000000-0000-0000-0000-000000000046	36b4aeb5-b6a0-4d74-bfbb-94c6854bc1f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7ff7167d-3648-44e7-97d2-d5ee8db738af	30000000-0000-0000-0000-000000000046	f7c417a4-dbdd-4022-9cd1-6a30e304a82b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6f56531d-0548-4389-9312-dae58b6ee789	30000000-0000-0000-0000-000000000046	3b4b5204-c3b8-4891-bc94-4dd09a35bed3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6d31212c-05f4-4d28-86d0-602c2f2a5802	30000000-0000-0000-0000-000000000046	507a9dd5-8db8-4c2b-83ab-1c7b528711e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ed7c49ae-dd51-446f-b423-0541514ac4f3	30000000-0000-0000-0000-000000000046	b605856a-d738-4dfd-a22e-8436c3bb8bae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c419bf8-ecfa-4757-8371-1bf089a55bb6	30000000-0000-0000-0000-000000000046	dbcc9104-ae55-411b-b938-dda042dfbe0e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
371256ed-a216-4c92-951c-72c019156907	30000000-0000-0000-0000-000000000046	18d8badd-1df5-4c2f-9968-abe9b4e6eeb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d29e0d0-0e43-491e-9063-188a3b6e8d9d	30000000-0000-0000-0000-000000000046	80bf8598-5f04-4054-b79b-ef163f349aa2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
af6eae45-7f9f-453e-babe-49eb3725fcc8	30000000-0000-0000-0000-000000000046	aeae6e54-d3c0-4446-bc12-42fe777d6cf5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
335081a4-e5c1-4d46-b649-c4e1cf5b9b10	30000000-0000-0000-0000-000000000046	f0ce63a3-be21-40fa-b339-845707017413	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
17cfb166-58e2-4450-b544-2c64156b7996	30000000-0000-0000-0000-000000000046	b79aa573-a1d6-42f1-937a-a66e7fa5e988	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e3e4b539-0863-483c-b5d1-0ffc33d13f68	30000000-0000-0000-0000-000000000046	f0c19083-0882-4547-9cab-b99d326afa98	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aecbd192-dd67-48ab-a7a2-8a5d3041c31a	30000000-0000-0000-0000-000000000046	36c3931d-52e4-4ff9-abe5-5a8357fc9f1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9285bfee-7024-4152-87c4-1832d88df0c3	30000000-0000-0000-0000-000000000046	2ca8ec87-6867-48f5-86da-f955278edaf0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
500ca019-d1a8-43c9-9324-53aa8585e0fe	30000000-0000-0000-0000-000000000046	930e32f1-d5a7-43d8-824a-7b889f9ee59f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
02b75c09-e203-41bd-9c57-d3722c085ee5	30000000-0000-0000-0000-000000000046	8b3b1738-9d8f-461d-b206-8ff4930e471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
06b2275f-c309-4813-8a14-d70e4146155f	30000000-0000-0000-0000-000000000046	9238bfcb-8009-41cc-bbce-8efc44b909f4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6efcd8b0-d9f9-460d-a213-d3fd23646457	30000000-0000-0000-0000-000000000046	c151e12f-1830-45e8-9e5c-6d6b7fc7d1c5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
218b3155-7111-4f8f-b6bd-852c2404ae29	30000000-0000-0000-0000-000000000046	13147579-efd2-4305-9feb-7710b5be7c9e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0aaddba-6f0a-4091-b483-01b2bd802561	30000000-0000-0000-0000-000000000046	6a4f14eb-e623-4702-aefd-e9ef01100579	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a772c745-3e49-49a7-9213-7fdb3249e79d	30000000-0000-0000-0000-000000000046	146bac6a-0f6f-43d7-b347-4e523fd0ad82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9820c65d-1aa5-46b2-adfe-c9083bec951a	30000000-0000-0000-0000-000000000046	20fc3f33-3ee3-4f93-94b0-ec413116623b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
586363df-cd3a-42fe-b302-bdea715d1084	30000000-0000-0000-0000-000000000046	4885a1bc-c56a-4b34-b1d0-bd82a4701b5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bd19721f-f6b9-49aa-9bea-ca0e3a4f01f9	30000000-0000-0000-0000-000000000046	c5e54fe8-029a-4ff0-bf9f-b4b0ead8db71	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f28a21ff-6053-4ba7-9cc1-1ace755f9b0d	30000000-0000-0000-0000-000000000046	4718ebfc-3a17-4a2c-997a-f7867af5d20b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
973952f5-9c65-417d-93a0-242ac9137900	30000000-0000-0000-0000-000000000046	2b8af564-b416-4640-ae39-41dfcecccecd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7b77561d-bca1-4b2c-b205-d3627169f43c	30000000-0000-0000-0000-000000000046	7c4c2bcd-b9e1-46d6-86f8-a6709071f42e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
92357f68-0bc6-4a1a-ac42-2153218b6540	30000000-0000-0000-0000-000000000046	587cdf5d-3aa6-49e8-9057-65486c7336c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fbcf1cab-f6b9-4e90-b7ae-16983ec116be	30000000-0000-0000-0000-000000000046	22efdb31-1e45-44ff-9f59-767eca7cf65a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8ac01f0a-a2e2-42d2-b798-1a4f94b3f268	30000000-0000-0000-0000-000000000046	3487115f-c518-4dd8-89e0-cf155c3e48c9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
573821a3-619b-44f4-8d51-b738576b21b4	30000000-0000-0000-0000-000000000046	69569a5f-01bc-4ed7-aac7-812bc1dfecd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
98cddb78-63ef-4999-a44a-4d27dc9d90ac	30000000-0000-0000-0000-000000000046	2d4823a7-baa8-41b3-898d-ffb8ca2b21ff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
43227d7a-a3b1-4e9a-b0d8-1673ad7d2e5c	30000000-0000-0000-0000-000000000046	d636de8f-c3ac-4b74-b8ef-7692f6e8a0c6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72c20020-a58f-48ff-8336-04f24efd5bfa	30000000-0000-0000-0000-000000000046	450b8a49-9926-4857-b2cf-c5579612bef9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f7344ec3-6cdd-43ec-9a7e-0779cd490e59	30000000-0000-0000-0000-000000000046	ff225bee-30b4-422b-9ced-f5b64ce80633	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a320f48b-8603-48fc-86b2-b52d7dde24f7	30000000-0000-0000-0000-000000000046	80c4f6e7-44dd-4c45-98c3-5389fd3e24ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e26a336c-939a-4a7b-b386-574d04ccaafb	30000000-0000-0000-0000-000000000046	951657e5-27c1-4f6a-98a1-7bdbcef1ffbb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c9790c34-d7d2-4af9-b133-af3f3bdc8848	30000000-0000-0000-0000-000000000046	6232079a-2202-4ed6-a2ef-bce302635917	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
551db76a-ada4-4fb5-994c-f2ae634fc36d	30000000-0000-0000-0000-000000000046	c618ca05-0282-4ee8-8deb-0451ccd633e2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a59195a8-0788-4e7a-b9bf-87d92872c7fd	30000000-0000-0000-0000-000000000046	2a2ba21a-1bbb-45d0-b90e-b233271102b5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a631b93-be86-4176-9364-469eb223da47	30000000-0000-0000-0000-000000000046	84d0ae41-80a2-44d9-bdd7-9badfe2cf9da	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de51d6e6-7b73-4275-8f50-623ea3f51535	30000000-0000-0000-0000-000000000046	7d72292a-0ff8-43f6-b3cb-dd1b3efd0961	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2c1d160e-6da2-4c26-ad1b-c2f19cb36f89	30000000-0000-0000-0000-000000000046	6874bcb6-7251-4a56-afaf-4a5e310be0dd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4f97371-aca7-4dc4-85e7-ef70732b3ccd	30000000-0000-0000-0000-000000000046	aebd8f03-95ab-4c17-ac51-9c7e9f3c96e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3d2aded8-ee39-4d85-bd36-73634849a6d6	30000000-0000-0000-0000-000000000046	d3b5f581-e820-4fd9-9aef-8573ca8b0040	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc8df661-bcec-4c3a-981c-146ba3077027	30000000-0000-0000-0000-000000000046	281af0e1-953c-444a-a81d-f55c31e32157	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5a95d233-0cbf-4048-b6bc-db9de8347c35	30000000-0000-0000-0000-000000000046	4ecf5f3f-06a3-40c0-b9a2-df988b10697e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e57e9179-d832-4e5a-a15d-e4f2406d730d	30000000-0000-0000-0000-000000000046	5c9a7807-2405-4860-97cd-496d6a0bb711	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
067277c8-b70c-4334-b235-b32049bea2c8	30000000-0000-0000-0000-000000000046	9a2f91a4-2741-4d30-8683-1a1458d65c75	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a5701332-5000-45cc-9d4b-eb45b039a7ee	30000000-0000-0000-0000-000000000046	e7acf0c9-5335-4f9f-a9ee-60dd05de6855	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5654d1ef-9fe8-458c-a411-45ee8ad80a91	30000000-0000-0000-0000-000000000046	9450b4b5-5da6-46f2-9b41-c459d7544c49	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b71f9b50-57da-4a2e-8c14-67f9f0ae61fc	30000000-0000-0000-0000-000000000046	9f78189c-9ac2-45e6-baa6-0a3bd4d83002	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
58f0b3d2-771b-46ba-811c-aebf1f9f058c	30000000-0000-0000-0000-000000000046	737320f4-5f74-4d8f-90cb-c40ba20225f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5702668b-e24e-408f-93ee-2dacc04bd8df	30000000-0000-0000-0000-000000000046	124dc60e-d42a-48d6-a673-a6506b797782	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f55bd8ea-2e3e-4985-a376-c7bc15ba8fb0	30000000-0000-0000-0000-000000000046	22185dcc-ed86-48f6-8af3-d37511d5289e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e6374ef2-aa42-4042-ac57-c71ef28def9a	30000000-0000-0000-0000-000000000046	c5f5c4a2-8b82-4d50-be27-5a9ede9e0012	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e8bb309e-5f70-4361-af9c-15a4e78ffcf5	30000000-0000-0000-0000-000000000046	ec0babf2-7c8e-4da4-8269-839eb8cecc6f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a507bd6b-c8ba-4030-a978-ccd0ab60d065	30000000-0000-0000-0000-000000000046	b33d4419-1dbe-4b25-924e-a3c5abfde407	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fafe8d31-e637-4380-9d2a-3379959d1e31	30000000-0000-0000-0000-000000000046	7d650375-1778-4c88-a6f7-c28a33534c8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
62a424be-4033-4d5a-a363-e0767c5e7fa5	30000000-0000-0000-0000-000000000046	e8ba3409-cec0-4c0b-bfe0-311426fdce37	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7c08658-8412-4f05-b4a4-4fda7dcdd88a	30000000-0000-0000-0000-000000000046	ab003347-c5a0-4e5a-ae73-9398be2077a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6e78d399-79ba-483f-b4ef-c895acfd3c7d	30000000-0000-0000-0000-000000000046	18b00f71-49ee-4043-8f62-09279422ab11	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
59b15338-f827-4331-b972-7e9435e85c70	30000000-0000-0000-0000-000000000046	f1f91dc0-98c4-49ce-b371-8ef4dcd0f85e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dfb662a5-7c98-4721-b914-06b2ed15abbd	30000000-0000-0000-0000-000000000046	c19a5f28-d85c-4107-93b0-2d0f4292ac86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d24b10a9-8131-442c-9a9e-a7d5934ef96c	30000000-0000-0000-0000-000000000046	0ea5bed8-3f62-47ec-9731-ba3759814e18	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
507ecdb8-1094-4be7-b4c9-737a505c14f2	30000000-0000-0000-0000-000000000046	35e6b080-3a95-444f-80a0-4eebbad3f8f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
38fba3b8-e941-48d4-b898-ac22dfd39998	30000000-0000-0000-0000-000000000046	b04178b8-7b5d-4371-8843-2e147331b74c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
485b8077-f205-4a49-8449-2858c16c7845	30000000-0000-0000-0000-000000000046	89b87564-64d7-4bf8-9261-14d4a7c0da87	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
401b4b45-25bf-4538-8774-d2e7e1701589	30000000-0000-0000-0000-000000000046	66991c98-69c1-4cca-8284-8ca2658c978d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e1af7f0b-fbab-4a91-9b2d-0551074b2318	30000000-0000-0000-0000-000000000046	f3ef20d7-367c-466b-bd81-ee1cf0b4f2a0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
77f5eb98-7080-4b27-b6ab-5a8afdaab7a2	30000000-0000-0000-0000-000000000046	96530780-06fb-4909-b7d5-7e87b8570c4d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cff572e2-9b48-4cee-871e-78d492b7171f	30000000-0000-0000-0000-000000000046	3a3e7bd6-0d56-4dff-9f46-1c7e94ba21a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
141093b7-73f5-4a9c-9ac3-6db1ea6def10	30000000-0000-0000-0000-000000000046	d788d186-635b-4256-9d8b-166b6d3af7b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
91baea68-3926-4e26-99a1-e4f58db02674	30000000-0000-0000-0000-000000000036	f52add5b-57a5-4e73-8216-3729d3322315	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
41c37443-6309-4ff6-974a-d74796d50e48	30000000-0000-0000-0000-000000000036	babe9ea2-3ee3-4a61-81d7-7259079b441f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fe007adb-a711-410f-9d40-5548cbcbba6a	30000000-0000-0000-0000-000000000036	fd947925-54e8-4dd6-acba-20d2e7dfa067	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4669f96-ecb4-4448-a477-14373e3a27e8	30000000-0000-0000-0000-000000000036	a64e461f-7237-4074-9eee-b68ba7cb82ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
064b4d8e-57b7-49fc-bc70-9a001969f4b7	30000000-0000-0000-0000-000000000036	f17718f9-5716-44f0-87dc-ad037c68f166	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4ac6f270-b6d1-478f-afc9-02459f3fcbb0	30000000-0000-0000-0000-000000000036	e48d461f-ddef-4a17-bd93-466de7caed23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
90bedc92-669a-43ff-ab46-06003519bfb2	30000000-0000-0000-0000-000000000036	68103054-3055-4297-9cfb-ebe7b5099d8f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c5a48c3-9651-45d9-902d-d1a32c34cff8	30000000-0000-0000-0000-000000000036	070900e4-7f56-4a11-a3d3-ca7c67b7a96c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
34d9a320-ac63-4a84-8360-fc0d412c1f35	30000000-0000-0000-0000-000000000036	3612a7f5-a4b1-4f70-8834-33698557471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cbfaa4bc-a870-4803-9d1d-2fc66b57b8c6	30000000-0000-0000-0000-000000000036	68bba9a3-b542-4a30-8aba-1e37be020ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a0aa7fda-4f6d-4927-80be-b461ec72e1d0	30000000-0000-0000-0000-000000000036	bea1330d-6bab-4841-a6e4-9397ce7d5110	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7f609325-6fda-4a86-8f9a-64eedbd8ba5f	30000000-0000-0000-0000-000000000036	7edaeb8a-3436-4ef4-a13c-29e8826c140a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
82391a3f-b34b-4070-b727-f60b1d8bd97b	30000000-0000-0000-0000-000000000036	ea925bae-201c-4f4c-899e-32ccaa1106b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3e9ee8bc-7b8e-421f-8657-c0b2a9087bdb	30000000-0000-0000-0000-000000000036	5cac084c-73a9-4bd2-8237-64b0132327e5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d44f54ff-04bf-4722-a709-caf6c3649cf3	30000000-0000-0000-0000-000000000036	d7265537-b064-4b06-960d-70daae9182e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d6862ed4-d9a0-4012-b528-9433c1e1c617	30000000-0000-0000-0000-000000000036	634a066c-42bf-415c-977a-82376cfb11ba	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72a63972-6fdc-4076-9026-cd4e93a7902b	30000000-0000-0000-0000-000000000036	456134a1-fa6e-4e2f-8d0e-a09797091ba8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fde69788-ebc4-4898-9a99-39b5becb723c	30000000-0000-0000-0000-000000000036	7551f6b1-f9fb-4c4b-9088-d3d7cad5c272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
83fb20f9-bce5-4d1d-b05e-b6ff2e6502c7	30000000-0000-0000-0000-000000000036	ec93c974-86ec-432b-91ab-82d32d41f87e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
01b52cb6-5c07-4556-a689-192b9cc851c9	30000000-0000-0000-0000-000000000036	1843e3d7-72eb-4071-97f3-fc728f613433	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6e6d6ef1-2ce3-4372-a768-e6f0376af383	30000000-0000-0000-0000-000000000036	2e9883f4-fef9-4801-aaeb-9847c127a70e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aec0f64e-970f-49f6-ba19-dd63129adc2f	30000000-0000-0000-0000-000000000036	de1baec3-a343-4cdc-8367-d8d6dbaa78eb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ade0de16-7a8d-4e28-bbf2-1e700753a8d0	30000000-0000-0000-0000-000000000036	feaebaf0-d05e-443b-9862-aa6143714411	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e5ab7fb7-b860-490c-a7dd-1ec940e35095	30000000-0000-0000-0000-000000000036	b9ec1f9e-af93-425f-837a-40949cf77b70	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d0e7cc51-3b56-42d0-9c1b-72004aee9612	30000000-0000-0000-0000-000000000036	600a4c18-4a87-4040-8fa0-1f9b3d2fcb62	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5bfb0f51-e5a3-4d3c-8df5-fdaa09c2f354	30000000-0000-0000-0000-000000000036	d82b57d6-7c41-4518-9e7d-7230979936ce	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
54037d3a-6a9e-4cca-9978-15cf39dbd065	30000000-0000-0000-0000-000000000036	5fe88897-2f3d-4ef4-a478-f5054c3e2d7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
32fa800f-5f51-4cf9-a099-b4afb67302b6	30000000-0000-0000-0000-000000000036	4343711d-adf5-49d4-a227-7ef966e02423	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a59132ae-38d3-4ff1-8d04-9a1aa87b4a66	30000000-0000-0000-0000-000000000036	632955da-9cd5-4d0f-bcd1-f6e4096787f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e077ff58-ee55-4fa6-8ce6-62c62402ac95	30000000-0000-0000-0000-000000000036	0309b085-7150-4fdb-9de7-ad4cd26748d3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
915d3963-a058-4764-8824-ec9e52889bb1	30000000-0000-0000-0000-000000000036	2d4df240-a256-4609-b816-4828510605ca	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c9e22c0d-68e6-4e28-aee9-f239f9e1cb88	30000000-0000-0000-0000-000000000036	a11a5cec-67a6-4cc8-b558-b79b572b6cef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
55c0cb2d-6da0-428f-8a51-2dcc23d71fdd	30000000-0000-0000-0000-000000000036	7500fd86-5c31-42da-950d-8d1e93930d48	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
273cbf08-6502-409e-b333-9140d14c4fcd	30000000-0000-0000-0000-000000000036	6e726600-4a51-4bdb-9e4f-e3be763a195d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1f9186b-f68a-4891-9fe2-d7690baa757a	30000000-0000-0000-0000-000000000036	11a0861a-7699-4845-a42c-3b1367ee6a10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aca566c0-44cf-418b-8910-0a3745697838	30000000-0000-0000-0000-000000000036	c86536fc-1ff4-4ea8-880c-b10005328721	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d514bfa5-5a3b-41c8-8333-581c6918905e	30000000-0000-0000-0000-000000000036	b7ce9a3e-14a2-43f8-a9cf-d5104d1c03e0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d766a6f-35a7-4983-8031-226a389cf8d5	30000000-0000-0000-0000-000000000036	3e204619-4af6-483e-abcc-43b97b42becd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8384f525-c358-490f-ac87-a032714a41dd	30000000-0000-0000-0000-000000000036	abe24d30-8fef-40af-91b9-4bd5b376870a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
95410598-b37b-4e66-a80b-9b488deff75a	30000000-0000-0000-0000-000000000036	cb041012-bf12-4fc5-9b99-c35cb36130e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e498298-17fb-4306-8c91-430f8ed23f13	30000000-0000-0000-0000-000000000036	743f330d-5d55-4882-9830-0eef26ddc6ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b918129b-7b7a-4153-b10a-3062c58e5133	30000000-0000-0000-0000-000000000036	55aa870e-0553-4357-825b-5698faaaaf8c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7e88b13-f6e3-412d-9ae4-2080539a1be0	30000000-0000-0000-0000-000000000036	858b4d04-ef7d-423d-8497-a2ec0dfd8442	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e7891aae-47b2-4794-8d9a-33bd0bf7e9ef	30000000-0000-0000-0000-000000000036	a8e2895d-258b-4254-a10e-831fe2e714ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8488b5a8-04f0-4c84-8890-343f69763c9f	30000000-0000-0000-0000-000000000036	000624b9-a3a7-4443-a28d-42b2444b00f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80805025-68dc-416d-8d0e-d85a38524a1e	30000000-0000-0000-0000-000000000036	45bcebe4-a08b-4d6b-8eb0-ed691406a2f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fd1ee74f-f935-4a28-927b-f3bc9f33e6f0	30000000-0000-0000-0000-000000000036	6d08aad8-3704-4a0e-be38-0e38078235cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
61ebb405-08e5-4dc4-b433-73ef9a2ae43a	30000000-0000-0000-0000-000000000036	a8032821-088b-4314-8459-612f42c1f487	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
708cb171-f646-4542-a656-aa341446ca01	30000000-0000-0000-0000-000000000036	c3174d70-183c-4fcb-99d9-1bfcfe8c5ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b07c8cf5-e45c-4517-abd7-36f57146f1c9	30000000-0000-0000-0000-000000000036	4d4f04fb-90f9-4275-88c3-ac7e766fe97f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f06de6ea-12c1-4215-bd05-da9e797eb290	30000000-0000-0000-0000-000000000036	527a65aa-ce07-4aee-a46d-ad0f74866d6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd2d2da0-8bb1-4c96-95ee-e9d5aa91d3df	30000000-0000-0000-0000-000000000036	6aee0a3c-a1dd-44df-be43-95f7b5c47ace	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
40276241-0c3e-4dae-8247-34a696e9c772	30000000-0000-0000-0000-000000000036	cc978377-e26b-479d-a949-1ff2d548523e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4e715ed9-ab42-4e08-84d5-b14aec2b7405	30000000-0000-0000-0000-000000000036	7166f4b6-24a0-4e0b-92db-f25f3438e3ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9536227d-835e-443e-b2b3-dc13e0775b12	30000000-0000-0000-0000-000000000036	962bd56e-d8ff-41aa-9c46-a5316af59693	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d3d506af-68f2-488f-b7bd-8739928d942f	30000000-0000-0000-0000-000000000036	85b37984-47a5-471c-bf9e-0408075180e7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
34f461c2-ab08-494c-86f8-16e2af9cf1a8	30000000-0000-0000-0000-000000000036	42937b54-635f-4581-8029-5ed0bb16ec44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5fd73290-d9ba-401d-a20a-00e12c588516	30000000-0000-0000-0000-000000000036	dbefc636-5eaa-4161-a097-c619ddac3a86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ea2f7e0-26d1-4da7-bf10-0092bedcc927	30000000-0000-0000-0000-000000000036	f62030aa-6e84-4b31-b086-30a0b7c4eb6b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7d57878-bbf7-4a15-bc44-bc3dc78943e6	30000000-0000-0000-0000-000000000036	5227df64-0d80-417b-9ebc-c14c0c04d128	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08ddac54-2bf9-4669-b9af-dc3fd85ae4f5	30000000-0000-0000-0000-000000000036	20ab1b8f-674a-485a-8590-73e7d5ae292b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
920b2f9c-9e2b-4317-b8eb-70a21133bcb0	30000000-0000-0000-0000-000000000036	38787e85-eb8a-425e-b1b5-a5ade5c01bd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
13403899-0ad8-4338-808a-de0bf67dd298	30000000-0000-0000-0000-000000000036	91f5a6d3-19ca-43cf-b7ba-8e14965abb1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7cc3e99a-df73-4f9c-b8f9-6d14a5d119e8	30000000-0000-0000-0000-000000000036	05acdd4f-5c80-471f-a34c-07bd5e02d0d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
346d5f6b-616f-41d7-b3f1-514750499e69	30000000-0000-0000-0000-000000000036	025d9732-7986-4d78-846f-76be8c90d0b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
940ec61e-80da-4c09-a4b0-468b7e20d273	30000000-0000-0000-0000-000000000036	14466e5f-3545-4b45-8be9-f26579da79ed	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bcc44087-17e9-4017-ba12-0783b3edbc93	30000000-0000-0000-0000-000000000036	40b70920-5584-4eb4-b0b9-50119e922276	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b79f133d-b537-4347-bf3b-16d2c35b433f	30000000-0000-0000-0000-000000000036	e6de2b73-7e9a-4d2d-b9da-8de2f3cd5e33	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
030db820-9108-4a71-ab6d-a79033501eae	30000000-0000-0000-0000-000000000036	1a551a81-b67d-4b22-826d-19b2e6bf2810	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
16b3e759-7718-49f7-a44b-6db4ec521d83	30000000-0000-0000-0000-000000000036	d494f6d5-d19f-4d8e-9266-3e5d4d67f828	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1369e687-e17d-45c2-b697-ee57626979e0	30000000-0000-0000-0000-000000000036	5bf1c10a-60b0-48f6-a37a-681acf92e2a1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c091a364-bf32-4467-be43-ca2b90a5bc49	30000000-0000-0000-0000-000000000036	a414f562-2b3b-445a-b0fc-afea7d7cbfcc	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d0d3785-3491-4db9-9972-216c9f7b40b5	30000000-0000-0000-0000-000000000036	0aa4022a-1732-4330-897b-53453b75e115	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0080f373-fd47-4ed0-ba9a-7c32e0aa584e	30000000-0000-0000-0000-000000000036	ae8e38e4-2f9a-4d41-ad7a-5ad643adeb6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bd35b030-9105-47c5-bd86-eab5dca06bdf	30000000-0000-0000-0000-000000000036	0ca94e61-7f33-496a-a49f-fa184ff7d1b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1c2b5c6-2e5c-479b-aa92-399bafcf6d67	30000000-0000-0000-0000-000000000036	93dcca17-ffa9-4284-8e39-e3fa24c291d0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
68d3ee36-6a13-4671-9fd3-30d49d7bd235	30000000-0000-0000-0000-000000000036	68231644-ad44-4aad-bd85-f0d480778e43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5afee05d-a534-4f56-90c2-81b4e8704219	30000000-0000-0000-0000-000000000036	5697928c-b0fb-4e50-b13e-b20e97ccb19e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
497315cb-30c7-4541-be7b-0e14efdc4886	30000000-0000-0000-0000-000000000036	ae99d29a-8674-4d6a-939b-48917ec20165	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
520dab75-9563-436e-90a6-888d0a57b17f	30000000-0000-0000-0000-000000000036	71ac72a3-b543-4caa-b218-bf8de4d7df91	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0831fa7-2d9c-4e15-9f09-1b37b30e67a9	30000000-0000-0000-0000-000000000036	b593be1b-8a46-4f14-860f-b4ce7517c027	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0c2572d0-b655-420d-9867-b4e8f1d97d4d	30000000-0000-0000-0000-000000000036	e17e8dd5-44f0-410e-b016-45a038847a8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
77dbffa5-91e0-49cf-9acd-75fa7c2a79b1	30000000-0000-0000-0000-000000000036	86ff66f1-d058-4002-bfe4-21d679c46e05	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a995795b-4b6c-46a8-b2df-f4512484c210	30000000-0000-0000-0000-000000000036	047d7341-7b43-4ba1-bc88-fadc3b329e52	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0e4ba526-7a9c-42c4-aa8f-b65b61d6d910	30000000-0000-0000-0000-000000000036	cd27e8f1-921b-4dab-838b-0ddc201f9127	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f37bb084-a7a3-43ea-ba8f-9113fa34c489	30000000-0000-0000-0000-000000000036	5f9d8bac-21c6-4473-84bc-2d2d0f6536f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
93db3a3f-e7c0-4b7f-bff2-257aac9a1796	30000000-0000-0000-0000-000000000036	04df5331-112d-4d6c-9a56-7275aee8ab64	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f196d26-18e8-40dc-9c87-ee4da5b47894	30000000-0000-0000-0000-000000000036	129cb3fb-2386-43a4-b74a-2c81c400ef43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd06a30e-4179-4f6c-9ff1-b4cf4cec13bd	30000000-0000-0000-0000-000000000036	c5f6cd5f-cecc-46f3-bb4a-659c20974b27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5f29b854-7b73-477c-8d15-f94174288c2d	30000000-0000-0000-0000-000000000036	74b84b1b-81a3-44be-9c41-2b180cdc6642	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1ada82f0-8ef2-4d7d-97a4-856412bde350	30000000-0000-0000-0000-000000000036	51529f89-5613-4592-8a09-ee4bf902eb0f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4b6265c-04f1-4082-b847-c58a7769b5ab	30000000-0000-0000-0000-000000000036	c0994526-32f7-40bd-a0b7-1a7c67420b82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33889496-7458-49b4-ae9a-dc7d6e56754d	30000000-0000-0000-0000-000000000036	b8b760c4-6e5b-45d7-9845-c015dfcc489a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ed4d8b7f-7853-4f55-b7cf-f65a2778a369	30000000-0000-0000-0000-000000000036	ac3d3f5c-5153-4dc8-8840-035bba54c16b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5710711-8673-4c4e-b1a1-cb6c7c37558d	30000000-0000-0000-0000-000000000036	7ed746b0-3759-4264-b503-c932dd6d33f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
93a64c92-0751-4f52-96f0-96b48a5f1f24	30000000-0000-0000-0000-000000000036	54873e28-fa11-49b5-8fc4-3f2d30f5df84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a1d1f3ac-6af2-4e19-aa33-f5c67d3d92f4	30000000-0000-0000-0000-000000000036	5c60a119-5c80-4e0a-b6c0-c0a8d339a9d5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7e22c2ad-2e1f-4dcb-8d91-fdde95739a0c	30000000-0000-0000-0000-000000000036	47187efc-a9e1-4ada-bf93-8b524f3e1f57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1fdaa066-e4f9-410f-b1ad-75d4c54e7663	30000000-0000-0000-0000-000000000036	2664f781-a30c-4b6b-9aae-3793341e55ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e5a17133-fb82-4ba8-a640-362106955a4e	30000000-0000-0000-0000-000000000036	ffac4eb6-849b-4324-b14c-f6687f23729c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
42fe8955-7b16-4975-a65b-63216995b1fd	30000000-0000-0000-0000-000000000036	a43b4c8a-3fa9-4961-83e4-b0e9c7d62e90	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
62f3a52f-06ca-48bd-860a-09cd4b418e36	30000000-0000-0000-0000-000000000036	b2e3a40d-742e-4d61-9cb3-efc5f73b3c35	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fe4bded7-1d6e-4843-9010-cb847fd7ed5e	30000000-0000-0000-0000-000000000036	a8d6c4c6-81a2-40fa-8752-07e79509a77c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08d9d3a3-b4e7-458b-82ba-ef20de1bf06f	30000000-0000-0000-0000-000000000036	adf62f84-c00d-4dcf-9b8b-e63331afcbe3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
665d46aa-ce23-4507-b834-8b546b57c76b	30000000-0000-0000-0000-000000000036	a1373e81-05e6-42c9-a760-a0bfb9587b9f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33201f2c-606f-47c7-8ff5-9515282e925b	30000000-0000-0000-0000-000000000036	9b93d58b-d85c-428a-a2b1-58b0354a9dc1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8aaed617-f5f1-4bab-8440-416d000824ce	30000000-0000-0000-0000-000000000036	3fe3d59d-c14c-4c39-83ac-7c86eb14b369	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
966485c8-c8e6-4f83-86a0-96dbf8c3c0ce	30000000-0000-0000-0000-000000000036	ec9b1851-fb1b-4ec7-8c72-e5ca2a02b17b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa41f90a-4f7c-459c-aa7d-e4637e8b2768	30000000-0000-0000-0000-000000000036	71d4413f-d6bf-453c-bfd0-ca224d6710f2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08dbc7ec-7ba1-4e22-ab42-328aa2943216	30000000-0000-0000-0000-000000000036	0bf5b833-19ea-4d78-91e9-0894f75b6ce1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ba4aa94c-a01b-4e3f-ae89-64256b21fcfc	30000000-0000-0000-0000-000000000036	ac4482ec-0777-4a02-8445-09b9d13e1c7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e4177404-6b4f-4002-9b88-2e9a484ef7dd	30000000-0000-0000-0000-000000000036	c3efa356-206d-461f-9baa-ddcfbbc5c151	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
88664ccd-c36f-48c6-b4d1-146fa6fc3e0c	30000000-0000-0000-0000-000000000036	43f2017b-a7b4-4528-8917-e47ce7ba3ff1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f9034dbc-13ba-4076-bf65-3a308d2f27fe	30000000-0000-0000-0000-000000000036	5d7be33b-cce0-4614-98cd-9fb3db7c6ffe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b194aea8-60a9-43a4-a2ef-d66bfc4debf6	30000000-0000-0000-0000-000000000036	5a3d559b-6237-4471-b7ea-fc323896703c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1d8baf33-24e8-4a64-8de5-f63fb456c9c5	30000000-0000-0000-0000-000000000036	794f18b5-990e-4d6f-8953-83e9f915a233	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
602084f9-6446-4f40-b921-b902ff80557e	30000000-0000-0000-0000-000000000036	97e168ce-ebe5-4e00-b2b7-af293cbe6709	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e3af80ec-cda6-4686-8165-9fe0eadd2388	30000000-0000-0000-0000-000000000036	99da9f53-01e3-412b-ab02-c6b05f210969	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4c63fee2-d0e5-4481-b90c-f966c504f23b	30000000-0000-0000-0000-000000000036	2d05f732-2592-4a06-b0b1-ab5820aa5d7c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8ddbb59c-2d28-4bc3-af87-0f9c79300bf8	30000000-0000-0000-0000-000000000036	aa717406-01b2-4be5-95ab-74a97c09966c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f3be4c5-3844-46aa-bde4-634553101eaf	30000000-0000-0000-0000-000000000036	1e21dcc4-f8b9-4e8e-b96b-1f3695ef4d5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a8929214-c05d-484b-b77a-89b430bcf88c	30000000-0000-0000-0000-000000000036	bfd414b1-62e4-42ec-97f6-1de971893a27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4d9d190-8b34-4002-a6fc-a0d86b9bf4be	30000000-0000-0000-0000-000000000036	ab8c4925-5f86-4308-9509-012b7525be32	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4823856-7f20-4a4f-ad21-71ccea854c61	30000000-0000-0000-0000-000000000036	36b4aeb5-b6a0-4d74-bfbb-94c6854bc1f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a95a18b-773a-4880-a3df-705bda6a32e8	30000000-0000-0000-0000-000000000036	f7c417a4-dbdd-4022-9cd1-6a30e304a82b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0fab9cc5-eba9-487b-8bd8-b5476af8800c	30000000-0000-0000-0000-000000000036	3b4b5204-c3b8-4891-bc94-4dd09a35bed3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
523866f1-34f1-434b-a8e1-837aef644879	30000000-0000-0000-0000-000000000036	507a9dd5-8db8-4c2b-83ab-1c7b528711e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa55df22-e376-4c72-8bb8-75412a47d7d7	30000000-0000-0000-0000-000000000036	b605856a-d738-4dfd-a22e-8436c3bb8bae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef88b963-217c-4615-934e-5a1dbcd0f333	30000000-0000-0000-0000-000000000036	dbcc9104-ae55-411b-b938-dda042dfbe0e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9daa072f-1d63-4132-9b6e-ed5f41ca2566	30000000-0000-0000-0000-000000000036	18d8badd-1df5-4c2f-9968-abe9b4e6eeb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7a66b41d-1388-4117-aa9e-3aa8ee22facf	30000000-0000-0000-0000-000000000036	80bf8598-5f04-4054-b79b-ef163f349aa2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
45fd231a-c08d-430b-ba9a-e7628d7b4279	30000000-0000-0000-0000-000000000036	aeae6e54-d3c0-4446-bc12-42fe777d6cf5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0d2818a0-a745-45e4-8333-c893a8f9e93f	30000000-0000-0000-0000-000000000036	f0ce63a3-be21-40fa-b339-845707017413	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3da19186-7c62-4e39-ad44-500ccdba448c	30000000-0000-0000-0000-000000000036	b79aa573-a1d6-42f1-937a-a66e7fa5e988	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa4e28fb-0593-455a-9651-3c0fc1e51846	30000000-0000-0000-0000-000000000036	f0c19083-0882-4547-9cab-b99d326afa98	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc71a2f9-670c-443e-a40a-9d99f7fb8634	30000000-0000-0000-0000-000000000036	36c3931d-52e4-4ff9-abe5-5a8357fc9f1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1a1d3b86-eb83-4ab9-8c83-9b279f7765eb	30000000-0000-0000-0000-000000000036	2ca8ec87-6867-48f5-86da-f955278edaf0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4da607b4-6dd8-4f87-b452-7b02ae805415	30000000-0000-0000-0000-000000000036	930e32f1-d5a7-43d8-824a-7b889f9ee59f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3f712499-eec0-426d-a4e3-5df75907e0f1	30000000-0000-0000-0000-000000000036	8b3b1738-9d8f-461d-b206-8ff4930e471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1ca190bf-da62-42fe-82ea-e04b9c8cb846	30000000-0000-0000-0000-000000000036	9238bfcb-8009-41cc-bbce-8efc44b909f4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7ee4d4fb-a0f5-4bc4-ac4b-a9f329bd8d01	30000000-0000-0000-0000-000000000036	c151e12f-1830-45e8-9e5c-6d6b7fc7d1c5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a3347019-9659-4978-8a4b-83dac57712fd	30000000-0000-0000-0000-000000000036	13147579-efd2-4305-9feb-7710b5be7c9e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
545cc662-3692-4f84-9b09-94648933fd55	30000000-0000-0000-0000-000000000036	6a4f14eb-e623-4702-aefd-e9ef01100579	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3f145e58-c30a-49c7-963c-5e17844c1944	30000000-0000-0000-0000-000000000036	146bac6a-0f6f-43d7-b347-4e523fd0ad82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bd30f591-21b5-4a11-baf2-c503ac4b3231	30000000-0000-0000-0000-000000000036	20fc3f33-3ee3-4f93-94b0-ec413116623b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
85b6ebec-dda8-4127-9dee-17fd85b67e3f	30000000-0000-0000-0000-000000000036	4885a1bc-c56a-4b34-b1d0-bd82a4701b5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
83062551-bfbd-48da-b08c-af5cc7145929	30000000-0000-0000-0000-000000000036	c5e54fe8-029a-4ff0-bf9f-b4b0ead8db71	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c56074c7-f302-466b-ac9d-81eae8d276b0	30000000-0000-0000-0000-000000000036	4718ebfc-3a17-4a2c-997a-f7867af5d20b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ebd3884e-26bc-44d0-bed8-2778b7618568	30000000-0000-0000-0000-000000000036	2b8af564-b416-4640-ae39-41dfcecccecd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2debb0b6-321a-4d95-b269-25919fab8197	30000000-0000-0000-0000-000000000036	7c4c2bcd-b9e1-46d6-86f8-a6709071f42e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b2c2e96-17de-4d45-b2dc-d9a3d6740394	30000000-0000-0000-0000-000000000036	587cdf5d-3aa6-49e8-9057-65486c7336c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8f5b8b31-c69b-4c4b-b664-ec2d01c15755	30000000-0000-0000-0000-000000000036	22efdb31-1e45-44ff-9f59-767eca7cf65a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
422a956f-3c55-4f19-af87-7a816faa72c2	30000000-0000-0000-0000-000000000036	3487115f-c518-4dd8-89e0-cf155c3e48c9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4930b9c-70a8-4ffa-84de-37e8a2c5c839	30000000-0000-0000-0000-000000000036	69569a5f-01bc-4ed7-aac7-812bc1dfecd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa7e0b60-ad02-42ba-a11f-161ec994163b	30000000-0000-0000-0000-000000000036	2d4823a7-baa8-41b3-898d-ffb8ca2b21ff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
88ddc400-4ac2-4b80-a3c9-05caae440fa5	30000000-0000-0000-0000-000000000036	d636de8f-c3ac-4b74-b8ef-7692f6e8a0c6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5cdfc5d1-24ec-4d91-8d93-213d4bc6b1e3	30000000-0000-0000-0000-000000000036	450b8a49-9926-4857-b2cf-c5579612bef9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8850c35-8f60-475c-8f6c-31efd6f3c4d5	30000000-0000-0000-0000-000000000036	ff225bee-30b4-422b-9ced-f5b64ce80633	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1fc175ad-6b6e-4661-a333-f4127f154764	30000000-0000-0000-0000-000000000036	80c4f6e7-44dd-4c45-98c3-5389fd3e24ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72a925bb-8af2-4c55-8c81-40e1998dbbcf	30000000-0000-0000-0000-000000000036	951657e5-27c1-4f6a-98a1-7bdbcef1ffbb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
79036ccc-ba63-4cc0-8828-24ae0ca30b22	30000000-0000-0000-0000-000000000036	6232079a-2202-4ed6-a2ef-bce302635917	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dbdcd230-148c-4dde-afc1-6f4d0334770c	30000000-0000-0000-0000-000000000036	c618ca05-0282-4ee8-8deb-0451ccd633e2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1de0d22-d6e8-40fd-aca2-89ede9e36dc5	30000000-0000-0000-0000-000000000036	2a2ba21a-1bbb-45d0-b90e-b233271102b5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d89672e1-e059-4ded-ae29-b9b7fdf9e5ba	30000000-0000-0000-0000-000000000036	84d0ae41-80a2-44d9-bdd7-9badfe2cf9da	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
813bf2a9-67f1-4fc6-aaf1-47f6e9768b78	30000000-0000-0000-0000-000000000036	7d72292a-0ff8-43f6-b3cb-dd1b3efd0961	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6bd018b0-0e93-4c76-a459-081c5f453f6f	30000000-0000-0000-0000-000000000036	6874bcb6-7251-4a56-afaf-4a5e310be0dd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86b3b728-7af2-484f-8f3a-5a6491be75bd	30000000-0000-0000-0000-000000000036	aebd8f03-95ab-4c17-ac51-9c7e9f3c96e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
323c4520-931f-4bd6-a0e5-ca0b4dc88c41	30000000-0000-0000-0000-000000000036	d3b5f581-e820-4fd9-9aef-8573ca8b0040	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
380700cc-0e5f-4321-877e-ef86a8b20b87	30000000-0000-0000-0000-000000000036	281af0e1-953c-444a-a81d-f55c31e32157	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eba49d7c-6e5e-4b61-bf84-998ff6838403	30000000-0000-0000-0000-000000000036	4ecf5f3f-06a3-40c0-b9a2-df988b10697e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
342f1719-a0a9-415f-b974-e580e77f96e0	30000000-0000-0000-0000-000000000036	5c9a7807-2405-4860-97cd-496d6a0bb711	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1e3455c6-d4b7-4562-9343-d7d579a63c96	30000000-0000-0000-0000-000000000036	9a2f91a4-2741-4d30-8683-1a1458d65c75	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33a97220-c6e9-4301-9c69-c60ea4382461	30000000-0000-0000-0000-000000000036	e7acf0c9-5335-4f9f-a9ee-60dd05de6855	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e72a96d9-f710-4988-824c-eb9b488281de	30000000-0000-0000-0000-000000000036	9450b4b5-5da6-46f2-9b41-c459d7544c49	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
413c5636-d29f-495e-839b-3ddd539b8b5b	30000000-0000-0000-0000-000000000036	9f78189c-9ac2-45e6-baa6-0a3bd4d83002	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1846efbd-a6c2-4465-9abd-c61783b805e5	30000000-0000-0000-0000-000000000036	737320f4-5f74-4d8f-90cb-c40ba20225f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
af38b940-4f5c-405e-838f-ece41186bc30	30000000-0000-0000-0000-000000000036	124dc60e-d42a-48d6-a673-a6506b797782	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6261ad1a-19ff-4362-b06a-7d08bb929476	30000000-0000-0000-0000-000000000036	22185dcc-ed86-48f6-8af3-d37511d5289e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
70b5816a-aa16-4a31-85fc-84145436ee3f	30000000-0000-0000-0000-000000000036	c5f5c4a2-8b82-4d50-be27-5a9ede9e0012	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
db819155-33eb-41bd-b347-c01bdd1041b7	30000000-0000-0000-0000-000000000036	ec0babf2-7c8e-4da4-8269-839eb8cecc6f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7be80528-56f3-438a-a2d2-e4152c9d2cbf	30000000-0000-0000-0000-000000000036	b33d4419-1dbe-4b25-924e-a3c5abfde407	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
75d73589-3bae-49d7-b66f-89870e1024ad	30000000-0000-0000-0000-000000000036	7d650375-1778-4c88-a6f7-c28a33534c8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e672473-77dc-4d48-8c15-7f818542f5e2	30000000-0000-0000-0000-000000000036	e8ba3409-cec0-4c0b-bfe0-311426fdce37	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8048acb-08e9-46bb-81b4-8aee687f9ce2	30000000-0000-0000-0000-000000000036	ab003347-c5a0-4e5a-ae73-9398be2077a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc8c08ee-3985-4a06-9eb1-ffe3970cfb9f	30000000-0000-0000-0000-000000000036	18b00f71-49ee-4043-8f62-09279422ab11	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd98df83-3e3c-42a1-b51e-46e9fbe69c72	30000000-0000-0000-0000-000000000036	f1f91dc0-98c4-49ce-b371-8ef4dcd0f85e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
30046f67-4491-4cf6-bf92-3b52485aa83b	30000000-0000-0000-0000-000000000036	c19a5f28-d85c-4107-93b0-2d0f4292ac86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec191a27-56a3-4a93-b059-0ded52a29626	30000000-0000-0000-0000-000000000036	0ea5bed8-3f62-47ec-9731-ba3759814e18	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef0b533f-bc9c-46d5-8342-f964ecad459d	30000000-0000-0000-0000-000000000036	35e6b080-3a95-444f-80a0-4eebbad3f8f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e931322c-c572-4f01-a631-f1ea1a1b523c	30000000-0000-0000-0000-000000000036	b04178b8-7b5d-4371-8843-2e147331b74c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a28ce2f0-a6d3-4ece-9df8-b85010590105	30000000-0000-0000-0000-000000000036	89b87564-64d7-4bf8-9261-14d4a7c0da87	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a1ab020f-0d57-4dd9-88ea-c144d78737d6	30000000-0000-0000-0000-000000000036	66991c98-69c1-4cca-8284-8ca2658c978d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f84db74b-7e6c-4d67-bd7a-b41e471c163d	30000000-0000-0000-0000-000000000036	f3ef20d7-367c-466b-bd81-ee1cf0b4f2a0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e3060f7-c068-4e61-a6f8-b964377cf8a5	30000000-0000-0000-0000-000000000036	96530780-06fb-4909-b7d5-7e87b8570c4d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa878fa3-04f0-4ca5-8689-d4af59e6757c	30000000-0000-0000-0000-000000000036	3a3e7bd6-0d56-4dff-9f46-1c7e94ba21a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
359f190f-f50b-40a3-bf1d-acd9b616e753	30000000-0000-0000-0000-000000000036	d788d186-635b-4256-9d8b-166b6d3af7b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0e7251ff-189b-4c57-a7e7-d6c92418d9a0	30000000-0000-0000-0000-000000000026	f52add5b-57a5-4e73-8216-3729d3322315	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d7c61a10-94ef-49c3-8f81-e8a09128a270	30000000-0000-0000-0000-000000000026	babe9ea2-3ee3-4a61-81d7-7259079b441f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
09d1d8bd-f3ed-4c7a-b2a1-970474d3bf60	30000000-0000-0000-0000-000000000026	fd947925-54e8-4dd6-acba-20d2e7dfa067	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e2177be-5353-4228-909b-807e0485d216	30000000-0000-0000-0000-000000000026	a64e461f-7237-4074-9eee-b68ba7cb82ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c8ec04ba-bb31-44f0-9ba2-f5088cf356d2	30000000-0000-0000-0000-000000000026	f17718f9-5716-44f0-87dc-ad037c68f166	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5249d568-dbd7-4a73-a6c0-80b1cdd3cf65	30000000-0000-0000-0000-000000000026	e48d461f-ddef-4a17-bd93-466de7caed23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef2e5579-0ab2-4c77-a468-f6cd3e1354f8	30000000-0000-0000-0000-000000000026	68103054-3055-4297-9cfb-ebe7b5099d8f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
74d77133-6668-45f2-997a-5a0e878c9b28	30000000-0000-0000-0000-000000000026	070900e4-7f56-4a11-a3d3-ca7c67b7a96c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4abbca70-8544-4361-b9fd-b7c6f67431c7	30000000-0000-0000-0000-000000000026	3612a7f5-a4b1-4f70-8834-33698557471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bffb167a-8654-4d6b-a613-60ab0f50c936	30000000-0000-0000-0000-000000000026	68bba9a3-b542-4a30-8aba-1e37be020ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
26c61e25-900d-4563-8732-af5bcb0a451b	30000000-0000-0000-0000-000000000026	bea1330d-6bab-4841-a6e4-9397ce7d5110	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f8bf6e1-9166-4fd7-981b-3eea6d4393b6	30000000-0000-0000-0000-000000000026	7edaeb8a-3436-4ef4-a13c-29e8826c140a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1165645b-be85-4e14-af59-0f1a6f20383b	30000000-0000-0000-0000-000000000026	ea925bae-201c-4f4c-899e-32ccaa1106b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
68ca0b8a-7a96-47f8-9dd9-4301835c4ca1	30000000-0000-0000-0000-000000000026	5cac084c-73a9-4bd2-8237-64b0132327e5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6113ac50-57bc-451e-8ca1-71da3560ab60	30000000-0000-0000-0000-000000000026	d7265537-b064-4b06-960d-70daae9182e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2626280b-6c36-4355-88b6-e9812cd38c79	30000000-0000-0000-0000-000000000026	634a066c-42bf-415c-977a-82376cfb11ba	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
07d33eb6-72aa-474d-aff0-61c3555b7526	30000000-0000-0000-0000-000000000026	456134a1-fa6e-4e2f-8d0e-a09797091ba8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33b431ac-d264-40a2-816b-9ac6cec1a872	30000000-0000-0000-0000-000000000026	7551f6b1-f9fb-4c4b-9088-d3d7cad5c272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f43e6bf9-6823-48c4-980f-f8852b9b7cea	30000000-0000-0000-0000-000000000026	ec93c974-86ec-432b-91ab-82d32d41f87e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8bc2edfa-637f-4d49-8a0d-4232d9c8dc8e	30000000-0000-0000-0000-000000000026	1843e3d7-72eb-4071-97f3-fc728f613433	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
857572dc-b776-469c-ac0b-3882b34ec1f1	30000000-0000-0000-0000-000000000026	2e9883f4-fef9-4801-aaeb-9847c127a70e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ada14c35-8c99-4be8-96d7-9a2f61cd45c2	30000000-0000-0000-0000-000000000026	de1baec3-a343-4cdc-8367-d8d6dbaa78eb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1904865f-f8e8-4d44-9f54-bed873ca4ba1	30000000-0000-0000-0000-000000000026	feaebaf0-d05e-443b-9862-aa6143714411	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
853e8840-702a-4754-934d-5eb9b0104b4e	30000000-0000-0000-0000-000000000026	b9ec1f9e-af93-425f-837a-40949cf77b70	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5c796ec-fe9e-4833-8f0a-fb8dd92b4e98	30000000-0000-0000-0000-000000000026	600a4c18-4a87-4040-8fa0-1f9b3d2fcb62	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
69b8c1f5-19ec-4c7e-ab0b-20e52c099eab	30000000-0000-0000-0000-000000000026	d82b57d6-7c41-4518-9e7d-7230979936ce	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b023d4f9-3d89-4c71-9177-b7085b728edf	30000000-0000-0000-0000-000000000026	5fe88897-2f3d-4ef4-a478-f5054c3e2d7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
739101f5-26a6-48ec-bdfb-b80d4c0b07fd	30000000-0000-0000-0000-000000000026	4343711d-adf5-49d4-a227-7ef966e02423	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e6870bd1-8842-4e16-a6a1-29adf193834c	30000000-0000-0000-0000-000000000026	632955da-9cd5-4d0f-bcd1-f6e4096787f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
613113cd-6f40-4ff5-a0c8-0a2dbb1f0361	30000000-0000-0000-0000-000000000026	0309b085-7150-4fdb-9de7-ad4cd26748d3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4881635-5ea8-4b31-b77b-f7b44ec8c856	30000000-0000-0000-0000-000000000026	2d4df240-a256-4609-b816-4828510605ca	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
60f6577d-240c-4c74-a62e-ecbcbae0ea5c	30000000-0000-0000-0000-000000000026	a11a5cec-67a6-4cc8-b558-b79b572b6cef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b11ae0b9-d147-4911-9117-8092df57ba15	30000000-0000-0000-0000-000000000026	7500fd86-5c31-42da-950d-8d1e93930d48	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8708af0a-bdd7-47e5-9056-22a313c1c283	30000000-0000-0000-0000-000000000026	6e726600-4a51-4bdb-9e4f-e3be763a195d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
45e5f37c-7564-41c3-aee8-d64b72a1e922	30000000-0000-0000-0000-000000000026	11a0861a-7699-4845-a42c-3b1367ee6a10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dae24d95-02e9-4f77-bf50-8b65cdac5b62	30000000-0000-0000-0000-000000000026	c86536fc-1ff4-4ea8-880c-b10005328721	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0161d4e0-a6ed-493d-8ad0-0924577ceda7	30000000-0000-0000-0000-000000000026	b7ce9a3e-14a2-43f8-a9cf-d5104d1c03e0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e68c047a-6d86-427e-824c-d1599bd02fed	30000000-0000-0000-0000-000000000026	3e204619-4af6-483e-abcc-43b97b42becd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
af9b8384-1abc-4d98-bded-9fd48aaf3943	30000000-0000-0000-0000-000000000026	abe24d30-8fef-40af-91b9-4bd5b376870a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08b0b63b-88b3-4ab5-b7fb-04e3c95e8552	30000000-0000-0000-0000-000000000026	cb041012-bf12-4fc5-9b99-c35cb36130e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c0eaf130-8044-4cdd-8437-0a59f6f0dc95	30000000-0000-0000-0000-000000000026	743f330d-5d55-4882-9830-0eef26ddc6ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0966e245-c87a-4cd4-91ed-24f582135998	30000000-0000-0000-0000-000000000026	55aa870e-0553-4357-825b-5698faaaaf8c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
75a7e5d9-9146-4994-b300-1d02850e8ed6	30000000-0000-0000-0000-000000000026	858b4d04-ef7d-423d-8497-a2ec0dfd8442	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bc41638a-1a80-4918-9379-9d8866c8d1af	30000000-0000-0000-0000-000000000026	a8e2895d-258b-4254-a10e-831fe2e714ee	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b5031e69-8af6-4aa8-8af0-d231b5dad6dd	30000000-0000-0000-0000-000000000026	000624b9-a3a7-4443-a28d-42b2444b00f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
45d17d7b-d646-4b68-a3d2-d1f7a25a2270	30000000-0000-0000-0000-000000000026	45bcebe4-a08b-4d6b-8eb0-ed691406a2f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5d9766a0-e895-4e1b-bbc8-9d208b69908f	30000000-0000-0000-0000-000000000026	6d08aad8-3704-4a0e-be38-0e38078235cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b21ae641-79a4-41d8-8822-2d3648421173	30000000-0000-0000-0000-000000000026	a8032821-088b-4314-8459-612f42c1f487	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c9b9e472-4501-4475-a14c-caa77a0fe9a0	30000000-0000-0000-0000-000000000026	c3174d70-183c-4fcb-99d9-1bfcfe8c5ecf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
85e2c26a-03c1-4023-a855-a0f092029610	30000000-0000-0000-0000-000000000026	4d4f04fb-90f9-4275-88c3-ac7e766fe97f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9cd1c947-cab5-4f19-a1a3-a8e667876b24	30000000-0000-0000-0000-000000000026	527a65aa-ce07-4aee-a46d-ad0f74866d6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d6ff92b9-e05c-4772-bb3d-c0008de547fd	30000000-0000-0000-0000-000000000026	6aee0a3c-a1dd-44df-be43-95f7b5c47ace	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
435b7ff1-e27a-43b1-9fda-589f92616672	30000000-0000-0000-0000-000000000026	cc978377-e26b-479d-a949-1ff2d548523e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0a3908b4-ce62-4850-9317-0f6c4c05c513	30000000-0000-0000-0000-000000000026	7166f4b6-24a0-4e0b-92db-f25f3438e3ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
65d2c046-8c44-4604-a38c-7965a0fd6c77	30000000-0000-0000-0000-000000000026	962bd56e-d8ff-41aa-9c46-a5316af59693	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4df8a8d2-3ffe-47e6-9c30-6558aa6d3ce7	30000000-0000-0000-0000-000000000026	85b37984-47a5-471c-bf9e-0408075180e7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2021338b-32d7-4280-8eee-a28d9f56faa8	30000000-0000-0000-0000-000000000026	42937b54-635f-4581-8029-5ed0bb16ec44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eaa3468e-b70e-4bf4-8bf0-c6f2183a7070	30000000-0000-0000-0000-000000000026	dbefc636-5eaa-4161-a097-c619ddac3a86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5fcffe60-7af3-4e27-ba6f-ce8bbbe0239f	30000000-0000-0000-0000-000000000026	f62030aa-6e84-4b31-b086-30a0b7c4eb6b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c733c75-8729-4157-88fb-342255e79294	30000000-0000-0000-0000-000000000026	5227df64-0d80-417b-9ebc-c14c0c04d128	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b15b9673-bbae-4e78-ac58-f9b3b154116f	30000000-0000-0000-0000-000000000026	20ab1b8f-674a-485a-8590-73e7d5ae292b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e6a2be2-0690-477b-be6b-ea7ed8e2e7c0	30000000-0000-0000-0000-000000000026	38787e85-eb8a-425e-b1b5-a5ade5c01bd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b00d461-ecd5-4717-8f25-99a07988f5f7	30000000-0000-0000-0000-000000000026	91f5a6d3-19ca-43cf-b7ba-8e14965abb1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b241c18-5468-4273-8632-a80b3bb4a2fb	30000000-0000-0000-0000-000000000026	05acdd4f-5c80-471f-a34c-07bd5e02d0d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
396e1957-5362-43a2-9b88-db24db3fffcc	30000000-0000-0000-0000-000000000026	025d9732-7986-4d78-846f-76be8c90d0b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3ebb21c5-c5db-4d3e-a24d-fcdb3c52b9bd	30000000-0000-0000-0000-000000000026	14466e5f-3545-4b45-8be9-f26579da79ed	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
decace47-7a40-4863-be62-15542d56a53e	30000000-0000-0000-0000-000000000026	40b70920-5584-4eb4-b0b9-50119e922276	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d71a32f1-c85f-4c3f-b2e9-9f46937f742d	30000000-0000-0000-0000-000000000026	e6de2b73-7e9a-4d2d-b9da-8de2f3cd5e33	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9571f3dc-4e9c-4c6d-8c93-c2863512e992	30000000-0000-0000-0000-000000000026	1a551a81-b67d-4b22-826d-19b2e6bf2810	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b9318317-c953-4065-9318-b0b2cb4ecfab	30000000-0000-0000-0000-000000000026	d494f6d5-d19f-4d8e-9266-3e5d4d67f828	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7cc34d2c-0139-4eb6-8e88-15902f9d34db	30000000-0000-0000-0000-000000000026	5bf1c10a-60b0-48f6-a37a-681acf92e2a1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c4ae32f9-2d6e-4d99-bcc2-0ef31252c0be	30000000-0000-0000-0000-000000000026	a414f562-2b3b-445a-b0fc-afea7d7cbfcc	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae74e83b-3c19-422c-9633-b059904d869d	30000000-0000-0000-0000-000000000026	0aa4022a-1732-4330-897b-53453b75e115	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4dcb79c0-8cab-49de-a837-64ccac0b6601	30000000-0000-0000-0000-000000000026	ae8e38e4-2f9a-4d41-ad7a-5ad643adeb6d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5d86027e-8fde-4ead-ade4-510dea222285	30000000-0000-0000-0000-000000000026	0ca94e61-7f33-496a-a49f-fa184ff7d1b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f669cdcb-058d-4f25-8c9a-42faef2d0f4f	30000000-0000-0000-0000-000000000026	93dcca17-ffa9-4284-8e39-e3fa24c291d0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f0858a74-a8c4-4acc-acba-e720307d232b	30000000-0000-0000-0000-000000000026	68231644-ad44-4aad-bd85-f0d480778e43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9857217a-2879-4b47-ba92-ee2af93f6210	30000000-0000-0000-0000-000000000026	5697928c-b0fb-4e50-b13e-b20e97ccb19e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dbb134d1-4483-4417-9e68-ee24452b31f7	30000000-0000-0000-0000-000000000026	ae99d29a-8674-4d6a-939b-48917ec20165	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0db581a9-a849-4adb-abed-2496c2d59a18	30000000-0000-0000-0000-000000000026	71ac72a3-b543-4caa-b218-bf8de4d7df91	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
27f7209c-f891-4fdb-b9e3-0197dcd2b2d9	30000000-0000-0000-0000-000000000026	b593be1b-8a46-4f14-860f-b4ce7517c027	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0bce51d1-fd11-4d0d-ada0-9f798eb3f901	30000000-0000-0000-0000-000000000026	e17e8dd5-44f0-410e-b016-45a038847a8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8ece5d5-9c2e-4210-b5c8-982cf67eaf4a	30000000-0000-0000-0000-000000000026	86ff66f1-d058-4002-bfe4-21d679c46e05	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
350cda90-2a93-4c3d-b5e2-fb6c69d4d637	30000000-0000-0000-0000-000000000026	047d7341-7b43-4ba1-bc88-fadc3b329e52	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a21cc62-0571-42f6-8ab2-7897642cd45a	30000000-0000-0000-0000-000000000026	cd27e8f1-921b-4dab-838b-0ddc201f9127	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86cdf2ae-4455-4a4f-8544-1cb16b5c8d0b	30000000-0000-0000-0000-000000000026	5f9d8bac-21c6-4473-84bc-2d2d0f6536f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ebe7e27b-e7b0-4b26-92f1-80219c73281a	30000000-0000-0000-0000-000000000026	04df5331-112d-4d6c-9a56-7275aee8ab64	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
34baac95-b8db-4c73-a6e6-813efea1dd37	30000000-0000-0000-0000-000000000026	129cb3fb-2386-43a4-b74a-2c81c400ef43	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
91e420ef-8dd9-4434-9580-9443af809971	30000000-0000-0000-0000-000000000026	c5f6cd5f-cecc-46f3-bb4a-659c20974b27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0de9afdc-510e-4a06-afc0-ae3b092c0b2f	30000000-0000-0000-0000-000000000026	74b84b1b-81a3-44be-9c41-2b180cdc6642	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1cd15a2f-f19b-4f05-a76d-7406c8bee8ea	30000000-0000-0000-0000-000000000026	51529f89-5613-4592-8a09-ee4bf902eb0f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
156521a1-0e76-4fb6-8759-a7563f611863	30000000-0000-0000-0000-000000000026	c0994526-32f7-40bd-a0b7-1a7c67420b82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ac32dc31-4bb1-4a9e-a266-a3eb8ee1c01a	30000000-0000-0000-0000-000000000026	b8b760c4-6e5b-45d7-9845-c015dfcc489a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
af40bff7-cf2d-405d-b048-b6fc91aeb3ef	30000000-0000-0000-0000-000000000026	ac3d3f5c-5153-4dc8-8840-035bba54c16b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9eb83611-e0f4-412f-9462-e8609e0a3e35	30000000-0000-0000-0000-000000000026	7ed746b0-3759-4264-b503-c932dd6d33f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f2eb04ae-09bc-4c0b-8a2d-5394fc919fb3	30000000-0000-0000-0000-000000000026	54873e28-fa11-49b5-8fc4-3f2d30f5df84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
58328769-020e-42bc-bea4-d77c440eb691	30000000-0000-0000-0000-000000000026	5c60a119-5c80-4e0a-b6c0-c0a8d339a9d5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4965efe6-f0f4-4dee-9376-99a9388548d7	30000000-0000-0000-0000-000000000026	47187efc-a9e1-4ada-bf93-8b524f3e1f57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b5f8076-5f3a-4383-ab01-40cf25b65e61	30000000-0000-0000-0000-000000000026	2664f781-a30c-4b6b-9aae-3793341e55ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1fbf7f0c-4cd3-4575-9102-a21660d393cd	30000000-0000-0000-0000-000000000026	ffac4eb6-849b-4324-b14c-f6687f23729c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a851b8a5-5eb0-498e-bffc-07ecc2f02971	30000000-0000-0000-0000-000000000026	a43b4c8a-3fa9-4961-83e4-b0e9c7d62e90	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ecdc7f9-14dc-4ca6-826c-cbdde20c08d9	30000000-0000-0000-0000-000000000026	b2e3a40d-742e-4d61-9cb3-efc5f73b3c35	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6fe77ee3-ff3d-4ce6-9431-3bc16a803a2b	30000000-0000-0000-0000-000000000026	a8d6c4c6-81a2-40fa-8752-07e79509a77c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0ff9c87b-137b-467d-ab64-a3458e9512fa	30000000-0000-0000-0000-000000000026	adf62f84-c00d-4dcf-9b8b-e63331afcbe3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6194b98a-d5ce-4cd0-9659-958ea5157cb0	30000000-0000-0000-0000-000000000026	a1373e81-05e6-42c9-a760-a0bfb9587b9f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
710109ef-6438-4045-a5bf-b309fa31a8cf	30000000-0000-0000-0000-000000000026	9b93d58b-d85c-428a-a2b1-58b0354a9dc1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9d7839f6-3840-4e1f-9c5f-2d58a4df7c16	30000000-0000-0000-0000-000000000026	3fe3d59d-c14c-4c39-83ac-7c86eb14b369	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc37ecc0-958c-4861-858c-3e38b197d02f	30000000-0000-0000-0000-000000000026	ec9b1851-fb1b-4ec7-8c72-e5ca2a02b17b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee81aff7-03d1-4217-adcc-53dddc823775	30000000-0000-0000-0000-000000000026	71d4413f-d6bf-453c-bfd0-ca224d6710f2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ba480629-5237-4e46-90bd-26532238482f	30000000-0000-0000-0000-000000000026	0bf5b833-19ea-4d78-91e9-0894f75b6ce1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
def2b61b-bb4a-4b5c-909e-54698b9db2ab	30000000-0000-0000-0000-000000000026	ac4482ec-0777-4a02-8445-09b9d13e1c7b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c3a6c1d-93a1-470b-b40c-ab42f3b41597	30000000-0000-0000-0000-000000000026	c3efa356-206d-461f-9baa-ddcfbbc5c151	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cee7171c-6451-47c0-9319-9d0c134a36f6	30000000-0000-0000-0000-000000000026	43f2017b-a7b4-4528-8917-e47ce7ba3ff1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
954efda0-abb2-4f16-88cc-1b288f24acb3	30000000-0000-0000-0000-000000000026	5d7be33b-cce0-4614-98cd-9fb3db7c6ffe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d23ea6c-c907-4eba-8c14-116ac620ee8d	30000000-0000-0000-0000-000000000026	5a3d559b-6237-4471-b7ea-fc323896703c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2455bfb8-e1f1-4e53-bb75-bc028fe9f0ae	30000000-0000-0000-0000-000000000026	794f18b5-990e-4d6f-8953-83e9f915a233	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1c5b07e-8253-43b6-a87e-f2687bfa819e	30000000-0000-0000-0000-000000000026	97e168ce-ebe5-4e00-b2b7-af293cbe6709	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
00ba6bb0-7183-4e93-8c92-a7c6455edc6c	30000000-0000-0000-0000-000000000026	99da9f53-01e3-412b-ab02-c6b05f210969	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cdfa782c-7781-465c-bd84-cb6b24fb08c2	30000000-0000-0000-0000-000000000026	2d05f732-2592-4a06-b0b1-ab5820aa5d7c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0fe2ac89-a9eb-45d3-91c5-305df6491d9c	30000000-0000-0000-0000-000000000026	aa717406-01b2-4be5-95ab-74a97c09966c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e71d20e0-1571-4a45-a35f-d65a08f1c650	30000000-0000-0000-0000-000000000026	1e21dcc4-f8b9-4e8e-b96b-1f3695ef4d5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
898bd366-0ee8-4e54-99da-1ca3fbaa7552	30000000-0000-0000-0000-000000000026	bfd414b1-62e4-42ec-97f6-1de971893a27	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bbdfc6c8-e0d3-47b9-82d2-74e63991be38	30000000-0000-0000-0000-000000000026	ab8c4925-5f86-4308-9509-012b7525be32	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
617e678a-e307-4b3b-a40a-1aa904eadc1a	30000000-0000-0000-0000-000000000026	36b4aeb5-b6a0-4d74-bfbb-94c6854bc1f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3f409319-3af2-4ea3-b2e6-6af910b458a0	30000000-0000-0000-0000-000000000026	f7c417a4-dbdd-4022-9cd1-6a30e304a82b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c4f1ade4-c5f5-432d-9b59-36b66d05f8fb	30000000-0000-0000-0000-000000000026	3b4b5204-c3b8-4891-bc94-4dd09a35bed3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
81c2c1b4-958e-4a1b-92fa-38ff61dfd7c3	30000000-0000-0000-0000-000000000026	507a9dd5-8db8-4c2b-83ab-1c7b528711e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
955a34e5-6736-46a3-90be-14747f5fc0a3	30000000-0000-0000-0000-000000000026	b605856a-d738-4dfd-a22e-8436c3bb8bae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c53295ca-3f89-44d1-9a83-4277266c2210	30000000-0000-0000-0000-000000000026	dbcc9104-ae55-411b-b938-dda042dfbe0e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c69b04f0-2c71-463e-8b0f-1d0f357fb8e4	30000000-0000-0000-0000-000000000026	18d8badd-1df5-4c2f-9968-abe9b4e6eeb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a274bb50-62cb-4dc9-87e5-775239bdc06d	30000000-0000-0000-0000-000000000026	80bf8598-5f04-4054-b79b-ef163f349aa2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
84f5b439-dd41-4bb1-8d88-e8941f2f55dd	30000000-0000-0000-0000-000000000026	aeae6e54-d3c0-4446-bc12-42fe777d6cf5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c4a793a0-16b8-4f85-9da3-f79ac7318e13	30000000-0000-0000-0000-000000000026	f0ce63a3-be21-40fa-b339-845707017413	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f012aec1-a399-477d-9a37-c1e6a8862f35	30000000-0000-0000-0000-000000000026	b79aa573-a1d6-42f1-937a-a66e7fa5e988	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72a5c0aa-da85-4795-a484-ee5074883a8d	30000000-0000-0000-0000-000000000026	f0c19083-0882-4547-9cab-b99d326afa98	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
98860bf5-75e0-49d3-a8f1-b85fb585437f	30000000-0000-0000-0000-000000000026	36c3931d-52e4-4ff9-abe5-5a8357fc9f1c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ebb93222-e454-4a81-b7ee-5062bb593585	30000000-0000-0000-0000-000000000026	2ca8ec87-6867-48f5-86da-f955278edaf0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d23eac8e-a2bf-4ecf-adf5-e14117e5ca0e	30000000-0000-0000-0000-000000000026	930e32f1-d5a7-43d8-824a-7b889f9ee59f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
003ab5a5-3f4d-4065-b4af-0a56a3c98bf8	30000000-0000-0000-0000-000000000026	8b3b1738-9d8f-461d-b206-8ff4930e471c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0fc93a72-f163-4747-aec6-8cebc84bf235	30000000-0000-0000-0000-000000000026	9238bfcb-8009-41cc-bbce-8efc44b909f4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc9675d3-045f-4bfc-915b-7c70a4121ca1	30000000-0000-0000-0000-000000000026	c151e12f-1830-45e8-9e5c-6d6b7fc7d1c5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b19fbeeb-0d2b-486a-9b81-0bdcf0df983d	30000000-0000-0000-0000-000000000026	13147579-efd2-4305-9feb-7710b5be7c9e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2b91ce11-79fd-4b34-ad63-16a6be1b40c4	30000000-0000-0000-0000-000000000026	6a4f14eb-e623-4702-aefd-e9ef01100579	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f5bfa388-01af-4528-90cf-255309780d62	30000000-0000-0000-0000-000000000026	146bac6a-0f6f-43d7-b347-4e523fd0ad82	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e262ce5b-74d1-4331-a83d-c57252ee5cae	30000000-0000-0000-0000-000000000026	20fc3f33-3ee3-4f93-94b0-ec413116623b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e1564794-3b5a-42c3-b4dd-4b4de059b202	30000000-0000-0000-0000-000000000026	4885a1bc-c56a-4b34-b1d0-bd82a4701b5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4bb41fa7-046e-4b4f-8f5a-05d704919240	30000000-0000-0000-0000-000000000026	c5e54fe8-029a-4ff0-bf9f-b4b0ead8db71	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56cd82b8-b608-4bbd-a45d-0f1e30554764	30000000-0000-0000-0000-000000000026	4718ebfc-3a17-4a2c-997a-f7867af5d20b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
19acfc85-0be7-4ec5-8a10-bd2dcd411d18	30000000-0000-0000-0000-000000000026	2b8af564-b416-4640-ae39-41dfcecccecd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cb764251-971d-4024-a96e-af075a43d369	30000000-0000-0000-0000-000000000026	7c4c2bcd-b9e1-46d6-86f8-a6709071f42e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3e8feea0-d14c-4ef4-997d-702f66323654	30000000-0000-0000-0000-000000000026	587cdf5d-3aa6-49e8-9057-65486c7336c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3d751054-e8b6-4e92-b886-42334d57d6d3	30000000-0000-0000-0000-000000000026	22efdb31-1e45-44ff-9f59-767eca7cf65a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6e3ad3e2-aa4d-42d0-aa53-ffd16d2efe05	30000000-0000-0000-0000-000000000026	3487115f-c518-4dd8-89e0-cf155c3e48c9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
479716c8-7674-4bde-a57c-a91a1e21b3df	30000000-0000-0000-0000-000000000026	69569a5f-01bc-4ed7-aac7-812bc1dfecd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa553a61-6d9e-41dd-b47a-e2512a53dd8c	30000000-0000-0000-0000-000000000026	2d4823a7-baa8-41b3-898d-ffb8ca2b21ff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc67f0f2-2d40-41fe-af34-0a5124c6e44f	30000000-0000-0000-0000-000000000026	d636de8f-c3ac-4b74-b8ef-7692f6e8a0c6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33d3e9b0-00ae-4fe4-8038-662cffefe5c0	30000000-0000-0000-0000-000000000026	450b8a49-9926-4857-b2cf-c5579612bef9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b1709bde-e548-4d8c-8f90-36dc395eb68d	30000000-0000-0000-0000-000000000026	ff225bee-30b4-422b-9ced-f5b64ce80633	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1b9e1a6-a1a0-4db8-832e-375ecb555074	30000000-0000-0000-0000-000000000026	80c4f6e7-44dd-4c45-98c3-5389fd3e24ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5ac4762-3840-4f22-b2e7-9f3991f238da	30000000-0000-0000-0000-000000000026	951657e5-27c1-4f6a-98a1-7bdbcef1ffbb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b33405bc-4dd2-41d6-a853-c7b770d1b806	30000000-0000-0000-0000-000000000026	6232079a-2202-4ed6-a2ef-bce302635917	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d440ee47-173b-49c0-a876-9b1993574ce0	30000000-0000-0000-0000-000000000026	c618ca05-0282-4ee8-8deb-0451ccd633e2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4b60ddb6-8897-44fa-9482-da70d35e6789	30000000-0000-0000-0000-000000000026	2a2ba21a-1bbb-45d0-b90e-b233271102b5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0f255b44-312b-4758-90a1-bea1b320fe87	30000000-0000-0000-0000-000000000026	84d0ae41-80a2-44d9-bdd7-9badfe2cf9da	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
31f061c1-108a-41c8-9649-9410208e70d0	30000000-0000-0000-0000-000000000026	7d72292a-0ff8-43f6-b3cb-dd1b3efd0961	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
39340876-dbd4-47be-875c-2ae759a6e008	30000000-0000-0000-0000-000000000026	6874bcb6-7251-4a56-afaf-4a5e310be0dd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ddbb1fe5-2444-4370-bd02-a1eeed6cfcbe	30000000-0000-0000-0000-000000000026	aebd8f03-95ab-4c17-ac51-9c7e9f3c96e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c6a4bb1-9e1d-42db-9e6c-2e35bd25c186	30000000-0000-0000-0000-000000000026	d3b5f581-e820-4fd9-9aef-8573ca8b0040	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e4d8a40-4f6b-497a-87eb-42e94177a87d	30000000-0000-0000-0000-000000000026	281af0e1-953c-444a-a81d-f55c31e32157	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1719b352-bc63-4fb4-afc6-2943273d4bff	30000000-0000-0000-0000-000000000026	4ecf5f3f-06a3-40c0-b9a2-df988b10697e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b57196c6-5b3d-41ea-9038-d1d733f71edc	30000000-0000-0000-0000-000000000026	5c9a7807-2405-4860-97cd-496d6a0bb711	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a0e33322-7b08-444c-a197-b71053a7aeb2	30000000-0000-0000-0000-000000000026	9a2f91a4-2741-4d30-8683-1a1458d65c75	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aee767f9-349a-4d97-bdbc-a0b837969cf5	30000000-0000-0000-0000-000000000026	e7acf0c9-5335-4f9f-a9ee-60dd05de6855	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
09e2c23f-2596-4415-8d51-06eae514d1fb	30000000-0000-0000-0000-000000000026	9450b4b5-5da6-46f2-9b41-c459d7544c49	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
37a0ae59-7fa2-4428-8500-efecee7d6b48	30000000-0000-0000-0000-000000000026	9f78189c-9ac2-45e6-baa6-0a3bd4d83002	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f8b1e7da-7cbd-4242-9d4e-56ee7076ceba	30000000-0000-0000-0000-000000000026	737320f4-5f74-4d8f-90cb-c40ba20225f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a46e0b4f-a98c-4434-8dea-b9059f856360	30000000-0000-0000-0000-000000000026	124dc60e-d42a-48d6-a673-a6506b797782	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c39a9514-442a-4b70-ab83-2981a991301f	30000000-0000-0000-0000-000000000026	22185dcc-ed86-48f6-8af3-d37511d5289e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
97e1b54e-90ca-4213-98c5-4d9521d4421a	30000000-0000-0000-0000-000000000026	c5f5c4a2-8b82-4d50-be27-5a9ede9e0012	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
107c8a7e-a610-4bb4-9292-81a11aa4c628	30000000-0000-0000-0000-000000000026	ec0babf2-7c8e-4da4-8269-839eb8cecc6f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6588a4de-87ce-4e3c-8f0a-910018cee24d	30000000-0000-0000-0000-000000000026	b33d4419-1dbe-4b25-924e-a3c5abfde407	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
05facdaf-90b7-4d97-b156-8bda6e131025	30000000-0000-0000-0000-000000000026	7d650375-1778-4c88-a6f7-c28a33534c8d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4c39f28-c77a-4e83-a017-85f395066e8e	30000000-0000-0000-0000-000000000026	e8ba3409-cec0-4c0b-bfe0-311426fdce37	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0c666393-f786-4da9-9938-6b8e83c78c01	30000000-0000-0000-0000-000000000026	ab003347-c5a0-4e5a-ae73-9398be2077a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
44441c11-e470-4dd0-8714-c4d6cf56c807	30000000-0000-0000-0000-000000000026	18b00f71-49ee-4043-8f62-09279422ab11	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c738635-dc45-4bd0-85d4-19a76d546781	30000000-0000-0000-0000-000000000026	f1f91dc0-98c4-49ce-b371-8ef4dcd0f85e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
279c41ef-bbe9-44a8-936f-2bada0794d8f	30000000-0000-0000-0000-000000000026	c19a5f28-d85c-4107-93b0-2d0f4292ac86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4692a451-c660-4806-b967-51d14f069db9	30000000-0000-0000-0000-000000000026	0ea5bed8-3f62-47ec-9731-ba3759814e18	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee574d87-9a76-4ade-9c90-cf4a602dc092	30000000-0000-0000-0000-000000000026	35e6b080-3a95-444f-80a0-4eebbad3f8f6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7489f426-c0bb-4945-a4c5-0c6b706d7394	30000000-0000-0000-0000-000000000026	b04178b8-7b5d-4371-8843-2e147331b74c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
55107688-8397-480e-9dac-ab29cf023ed4	30000000-0000-0000-0000-000000000026	89b87564-64d7-4bf8-9261-14d4a7c0da87	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
06f70bc5-0534-43cc-ac32-a1502bf23dbc	30000000-0000-0000-0000-000000000026	66991c98-69c1-4cca-8284-8ca2658c978d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4e788df8-8d8c-4b18-b019-0947dd11fc72	30000000-0000-0000-0000-000000000026	f3ef20d7-367c-466b-bd81-ee1cf0b4f2a0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6f36d9f6-bf93-42b1-b130-721ffa113eb1	30000000-0000-0000-0000-000000000026	96530780-06fb-4909-b7d5-7e87b8570c4d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5f1559b3-75e4-4fb6-b552-30828979dafb	30000000-0000-0000-0000-000000000026	3a3e7bd6-0d56-4dff-9f46-1c7e94ba21a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
99ec1c14-7d3f-457f-a28f-d0424ac10c40	30000000-0000-0000-0000-000000000026	d788d186-635b-4256-9d8b-166b6d3af7b3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5cb80b37-9047-41cb-bbd3-e6a3136e46a0	30000000-0000-0000-0000-000000000044	3ffcc179-ff24-45cd-a4bc-991d2f1287e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
51509813-1559-4dfd-94ac-f8fea09f48e0	30000000-0000-0000-0000-000000000044	e53437a4-e7ef-411d-8251-43f489f575a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b8a05a0-7642-4602-a526-35530eb4d24b	30000000-0000-0000-0000-000000000044	6bb3c7e5-28ce-47bd-ba7d-3370090cefd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
39d98a98-c012-495c-b14c-55f52a7da961	30000000-0000-0000-0000-000000000044	c195fc84-20e1-45a4-bf68-def616d0207f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d60069ab-bc90-4591-9dc8-a187f63bf65a	30000000-0000-0000-0000-000000000044	8ce54a11-1755-4f39-8ca7-04f83bd84265	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a16f05db-51f1-4524-bb27-d3fe4397ac88	30000000-0000-0000-0000-000000000044	9c5c817e-a04b-48eb-ae17-1e308c68a14d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
04cd81d7-54da-4176-b143-897217ebda5a	30000000-0000-0000-0000-000000000044	af4ad231-7cca-4d61-a235-17ad9894ad02	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f8395ecb-25b6-4a64-b7d7-19a0739225f4	30000000-0000-0000-0000-000000000044	95068381-4e19-4c10-b3c5-233e22b4f7d9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4ab0f4d7-95be-4f60-afd3-08891956ae67	30000000-0000-0000-0000-000000000044	b2e04fe8-478c-4879-ade1-6dab6cfac790	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b656a3d0-8a14-445c-a6fe-333e478a9cdd	30000000-0000-0000-0000-000000000044	4be69cb8-b634-4e2f-b9a4-e1e9ae6cd95a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
12f0467a-8cf8-4543-859c-751eeafec276	30000000-0000-0000-0000-000000000044	138d4d06-8ae9-45f6-8226-8b417572ea93	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c3cb4ca2-3f69-4245-bcf2-90c5c2d5fdcc	30000000-0000-0000-0000-000000000044	1803b8b8-82f6-4b97-a5e4-b0ce437f365a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b4def75b-a5be-4724-a340-9262487174aa	30000000-0000-0000-0000-000000000044	b4b2b075-c9e2-4074-ba96-ba9c7f3638a8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a3e63290-e750-4b88-b643-699e050115b6	30000000-0000-0000-0000-000000000044	20ae9a9f-ee42-436a-934b-8516149729ae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
223935e3-bf28-4c03-8c49-7e59d13673cf	30000000-0000-0000-0000-000000000044	34e14855-d5c4-4162-a644-10efa0132ff0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6c8e2860-aba6-48ee-9ede-b959805cb698	30000000-0000-0000-0000-000000000044	c1c94e78-140c-457b-bef5-9fd6df2a8753	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b6f37083-4165-418b-8ffa-44187d79c45e	30000000-0000-0000-0000-000000000044	9b5c47dd-7f70-4e94-a581-b4306f5f862f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1278c05-51ca-473c-b26e-7509fd1ddae2	30000000-0000-0000-0000-000000000044	d3909da0-aa9c-4868-937d-949f42252fd7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d17eb867-7e08-4ee5-ad5b-c02dda53475f	30000000-0000-0000-0000-000000000044	adb8a4b8-3481-4cac-b773-2a5a3308771a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
53b27392-9fd2-4d01-ac2d-50e227d06219	30000000-0000-0000-0000-000000000044	f2ef6483-83df-4025-b90d-eba8d8b175d1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f16e555a-1aec-4eee-b8df-a1e3bcaed35f	30000000-0000-0000-0000-000000000044	920c5bf6-b5bd-4f97-bb9e-7a0ee3e57694	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4b6e5aef-1a89-4953-b31b-2c42344eaa83	30000000-0000-0000-0000-000000000044	f9d7ac36-ecc9-4d15-bf72-e1efa7922817	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a52eb743-22b4-4407-937e-e078a28551f5	30000000-0000-0000-0000-000000000044	90855f40-4011-4dff-a46c-381abe12274d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1fcda40b-41b4-4929-a575-3b382a856cc9	30000000-0000-0000-0000-000000000044	119fc8a9-492d-47ce-977a-8979c9599d26	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3549f3a0-a6c4-4b82-b52d-331f7bba0ede	30000000-0000-0000-0000-000000000044	46e3ba0b-a4a0-486e-8dfe-66c59ed542be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5a9aac56-9822-4c96-902b-6e9622a96bfc	30000000-0000-0000-0000-000000000044	34313ddb-d69e-4798-9ecb-9b76d08bc839	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
27112452-f412-4203-9bd0-f1df008ca442	30000000-0000-0000-0000-000000000044	53c08293-db4f-47b8-a449-ffaff73dca6e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
15a56f7e-bf9b-44ea-979e-6ec1da8def63	30000000-0000-0000-0000-000000000044	de901f20-c347-4102-9647-d8e025c2e4bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
af3aad4f-5542-4fcd-930b-83e06b44b6f8	30000000-0000-0000-0000-000000000044	85d45489-bdb7-4b98-858f-1b1a049379e3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b5298dcd-53c6-47c4-a3b6-789d3f0ee7eb	30000000-0000-0000-0000-000000000044	251bdfe8-e55d-4a2c-b6e3-ec55ce134102	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
485545f0-fae9-48ff-85ec-25b7417313d7	30000000-0000-0000-0000-000000000044	7c9dd17e-ad76-4fee-8847-d8d6b205ce57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c7fabe5-3cfd-477f-9027-44e3475e311b	30000000-0000-0000-0000-000000000044	28f7dbf7-1fbc-4805-b28a-0926d9ac3a9b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4711014-b72e-4d2e-8fc2-6cdfacc80bf9	30000000-0000-0000-0000-000000000044	6f8dd6ff-de08-4ae2-8aa5-df69c410d678	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e8d5013d-51a7-41cf-b7af-35cc6dc67f3f	30000000-0000-0000-0000-000000000044	258fae16-20fe-49d9-a5ff-a53efe6e1320	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cbd0e799-03f7-40dd-a2d5-1cd6ebcb64d5	30000000-0000-0000-0000-000000000044	234a9613-4ebb-4c4d-9905-8a163a1597e8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cce436ea-dd7c-453b-901d-c1069c9f4ec9	30000000-0000-0000-0000-000000000044	6c245f9f-c548-469c-9dca-6aaec5b19434	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d3afb4e0-5bd8-490c-a5c0-569b86cd1fcd	30000000-0000-0000-0000-000000000044	a2116e8f-ac8a-43b2-92bd-05d0cbe89ef0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4389ea03-1427-4850-8e8e-c7ae97ab6ba9	30000000-0000-0000-0000-000000000044	5f7c6f67-7dd8-489b-b647-88c68792f34e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8614943-f03a-4a9b-8936-24316d76399c	30000000-0000-0000-0000-000000000044	6bb95167-2364-4716-bb61-edc96db90e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
23c1c338-4746-4d32-8891-c1496b87fd93	30000000-0000-0000-0000-000000000044	97b9c609-a6ad-44f3-8125-9c0487e130a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e33e0109-3274-4f1f-9d9c-921ce3efcfbd	30000000-0000-0000-0000-000000000044	24b61867-da10-402e-aa82-926241060272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e06d96f6-1387-4bfd-a8fd-80a50aec7790	30000000-0000-0000-0000-000000000044	f4553590-4fba-4702-bb4b-8db6d67171bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4047cd84-aa45-4ca4-8780-426ee3993067	30000000-0000-0000-0000-000000000044	2a98a290-8f2a-467c-85e5-8b656afd87a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
caf78d8b-9621-4820-8e2f-8ac6baa829a1	30000000-0000-0000-0000-000000000044	2ec3bd3e-1088-49b3-b4ba-04dea087d54d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7cd05a34-ab4d-4905-9efd-514c19104f83	30000000-0000-0000-0000-000000000044	99c73884-aa5b-4f56-b953-a00d96c2b83b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fb9e69fc-6296-43e3-b023-cbb81f6b4e36	30000000-0000-0000-0000-000000000044	ca6eafbe-c342-45a3-8fef-40ba38fd537c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4896fbc5-b581-4865-8f23-0cb5aa0ac6e1	30000000-0000-0000-0000-000000000044	2db619fb-2b25-4148-9ae0-8c3d2af4996c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0dbcb42d-0f96-4779-a80d-27ba7acf4214	30000000-0000-0000-0000-000000000044	d9235e38-3843-4046-aec2-9e913e1831cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bdf5bd35-d699-42f2-b42e-164cd842870b	30000000-0000-0000-0000-000000000044	4e6f4c7f-6cae-420c-9744-97c649dcda23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae7e472e-1d78-48d2-9aaa-b2aa71a57ddc	30000000-0000-0000-0000-000000000044	08803c3d-9b76-46bd-9649-760146da03ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a6e8156-a253-4090-9856-641d7d4a4499	30000000-0000-0000-0000-000000000044	474ccf83-322e-46d9-a515-5e9e84fc9140	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
46f9aa10-c8c1-42ca-8be0-f0db8aa7060a	30000000-0000-0000-0000-000000000044	6c20cfe5-e445-492e-ba9a-6334288bceb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bc326f2d-dd17-419f-9b54-02ad17ff6fc9	30000000-0000-0000-0000-000000000044	03e9a9a6-60ef-467b-b7e0-ae9f781ad9ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2022e96b-4de8-428b-84b5-220a26ebee02	30000000-0000-0000-0000-000000000044	3a196ebf-86b3-4d80-b83c-f2c8897767f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
db4fe379-f240-4afd-80c3-bb0521565026	30000000-0000-0000-0000-000000000044	3a1cf2b3-2b9a-4384-ae5d-5f417f019978	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f9021f9-f6ac-4967-a96a-e2769f65e4a2	30000000-0000-0000-0000-000000000044	fb4b6aba-4790-4ce9-945c-5f6f1874518c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b037d2a6-57ea-4ce1-8a60-e008f7bf7459	30000000-0000-0000-0000-000000000044	a067aa3a-26c2-4e1f-8828-22f50168f2c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6ff4cdfc-188c-4eb3-9bf5-3b47c7de950d	30000000-0000-0000-0000-000000000044	0afc5593-2baa-409a-a7ad-5bf85acff13e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
097eb63e-0893-4852-abd9-6dd6c1a0c0bf	30000000-0000-0000-0000-000000000044	3a6de538-26cf-417b-8d86-088d6f81573c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6579b2f6-d365-4a6a-bc58-b47f5cd95bb2	30000000-0000-0000-0000-000000000044	02d1d341-7a91-4e9e-b0b1-0898544bc7be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
27b38d1d-83ec-4240-b7a2-d61df44ff0d3	30000000-0000-0000-0000-000000000044	ba000ce1-4863-4d16-bf44-43bbcb021580	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b4053850-15e7-447b-a386-38fc56283553	30000000-0000-0000-0000-000000000044	d259f00b-65df-46a1-bcce-71dfe151001f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3d7fe5e0-2f72-4a6d-bd4f-e4d5dfe1c5b8	30000000-0000-0000-0000-000000000044	bedd6bce-33ff-4238-aebf-2dbe36b08e42	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d56fa7a0-2bc4-40c3-a737-cd65de6a72de	30000000-0000-0000-0000-000000000044	295c4e3e-bf8e-4ccd-b574-14aaf193dded	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4e09acdb-845a-412a-97ea-4f7b68a1746d	30000000-0000-0000-0000-000000000044	80d540ed-13a2-44e0-98b4-6260fc742d5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c8b4d0d8-67f0-4010-8844-d2bb1467b0f2	30000000-0000-0000-0000-000000000044	4fae621f-7946-4f34-8bc7-221584dc08f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd5c9f56-815d-4323-a198-9cd3b097b1a2	30000000-0000-0000-0000-000000000044	5194c8d1-8638-4eb9-a8b4-b9dd2db366d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1b69e90e-7c78-43ac-8155-e7372f51191b	30000000-0000-0000-0000-000000000044	8756e7f9-db2e-4596-bc2b-2ee8319f7558	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ea5c7f4f-ad14-46ce-a673-9b74c0c8a592	30000000-0000-0000-0000-000000000044	343314b0-2992-4232-99ad-2a03c7e41fb9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2163010b-45b5-47f6-b930-36a614030abe	30000000-0000-0000-0000-000000000044	5de9fc4b-2cd8-4be0-ab83-3779d913771e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7d6c9fd-741e-444b-b653-14b5f2d0e9e4	30000000-0000-0000-0000-000000000044	d3ce67fb-3f88-4d44-b7cd-92cb932824f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
45ab7d65-7916-4c8f-99b2-28f3d6bd725f	30000000-0000-0000-0000-000000000044	3f8dce1e-841e-4640-9014-5901fc3e6f01	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
640f8556-a53f-4626-87b1-0d7bff742be5	30000000-0000-0000-0000-000000000044	ec2c1424-a3e5-457f-9ca9-4fb22bf8bc44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0751eb9-0095-4fd1-9d2b-b1737718093e	30000000-0000-0000-0000-000000000044	485b2453-9f21-42d5-9f78-fb949bc872cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b5edd382-ddff-4751-80e5-feebae862216	30000000-0000-0000-0000-000000000044	262694cc-b22c-435b-bc52-b444fca67950	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7e2f5686-af56-4488-bbaf-346505a18c9b	30000000-0000-0000-0000-000000000044	04a59630-6ca9-4058-979c-2bfc3b4471f9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
22adbf3f-0d14-429e-9916-6ea720861a98	30000000-0000-0000-0000-000000000044	8ce8e295-b850-449e-887e-7fd80655058e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
26b95692-06bd-450a-9667-0829afbc7886	30000000-0000-0000-0000-000000000044	922244c4-34b0-4e79-badf-b6e8bb8a3316	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7727848-1622-44dd-a334-b9fdd805351c	30000000-0000-0000-0000-000000000044	161037cb-d471-433f-8c1c-c19314a812ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
52a1a2c2-b128-4fe3-967c-70b623898a28	30000000-0000-0000-0000-000000000044	9a172dfa-faea-4f00-9128-26e157f56e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
30c82fa1-a52b-4b08-bb2c-19103be074f4	30000000-0000-0000-0000-000000000044	bd1a5b81-9779-4890-b9b1-44c432675a47	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ad287102-b005-44ff-8af6-2b753741514f	30000000-0000-0000-0000-000000000044	27379736-55af-4d05-b9ff-2b8ff67dfa84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
26718a73-0fca-4f81-a094-86e98757b41c	30000000-0000-0000-0000-000000000044	bcd101fa-37c8-4ba7-94c8-c511fa31b56c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
deeffc37-7d70-42da-a424-3d6431edf7ae	30000000-0000-0000-0000-000000000044	d074cf71-7e9d-48cf-87c7-07eb28e9e124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c062ce89-ba2b-419a-a1e6-8f88ada331b5	30000000-0000-0000-0000-000000000044	b1e8c126-2c03-46aa-900c-9794ea153d6c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d19f981-7822-4292-887f-801006effcd4	30000000-0000-0000-0000-000000000044	bcf7b7de-ce16-4342-93d8-58c5068beeaf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a1a549a4-4f14-4752-901e-1e1b23c1b64e	30000000-0000-0000-0000-000000000044	f5315472-ecff-4c38-bd94-51f971af0398	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa44d4de-ba00-46fa-81bf-ee2d5fa8b36c	30000000-0000-0000-0000-000000000044	bee811b4-ad9c-410f-8fe7-10aac5b6c27f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
95dc922d-a838-4a73-8a5d-e3f33bd7923d	30000000-0000-0000-0000-000000000044	c005fd5b-06d8-40f9-8428-dfcec60cb279	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ab4a9126-915c-45e6-8ef1-0f8e51133440	30000000-0000-0000-0000-000000000044	8183fb8b-bed0-4721-86c6-23abc366fd28	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
889035ef-3943-4c29-a017-546e6125d6d3	30000000-0000-0000-0000-000000000044	82cab270-4fe2-4600-848f-baf8e1a34485	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c655fcad-d5c7-4009-af2d-9613a1ce3f28	30000000-0000-0000-0000-000000000044	d401b2ec-ba3d-46fb-b56d-e06f41683b0b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4cb3a690-cb11-41c8-a74d-bc339fa03a49	30000000-0000-0000-0000-000000000044	cc793451-4f37-48fe-93df-b8ab20324a34	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
93191310-7078-4472-b9cc-0845bd5fa75b	30000000-0000-0000-0000-000000000044	3b2769c3-1576-4363-b248-1b87088226fb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
54986bd5-b6cc-41d0-8069-77b604c1c6f5	30000000-0000-0000-0000-000000000044	1dbd4c7d-fa41-4a29-af19-08de245b5340	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
201465f0-98f9-455c-9bc3-422712e2bd1c	30000000-0000-0000-0000-000000000044	fd4f04fe-a712-4cb7-9182-c88d40263918	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5cdfb829-5abd-4e6b-943a-28ce9b8f8b1f	30000000-0000-0000-0000-000000000044	fe7993cc-a476-4fb0-b505-aabdc7e627f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86ce4f0c-49f1-4203-93ed-1f2f310833a4	30000000-0000-0000-0000-000000000044	c2dbe9ad-d0b7-4b09-9764-c3ecb3e6fa61	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
713010dd-ef23-4b8d-92f7-54942b1dc6be	30000000-0000-0000-0000-000000000044	ee48c1f2-80b7-4c11-953d-cf4753e461bd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bf8390af-7ba7-402b-9e87-24cf7f1437af	30000000-0000-0000-0000-000000000044	5fbee42f-2267-4e03-a882-afaa6ebb4f76	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b382eb68-112c-46aa-9e88-0d26bbdc2570	30000000-0000-0000-0000-000000000044	3e6a929f-2b28-4172-83d4-848ab739714c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d630413f-5485-4c4a-b6d0-86dcad5f982a	30000000-0000-0000-0000-000000000044	d88b9031-3b98-4703-89c5-31cdffdc2ec9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f67048e-65c6-480a-9b4b-39d1b77e0329	30000000-0000-0000-0000-000000000044	27fb4d51-5e1a-43d8-8a7b-af9b561646cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0f7b5c27-b846-48ed-85b6-ad74a9ea5a6b	30000000-0000-0000-0000-000000000044	9a85a7bd-a510-4c20-ab6c-a3adab937683	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
66542ce4-af03-4788-bbc6-ce1ec6eb3aef	30000000-0000-0000-0000-000000000044	da8c2758-f868-4a73-8cb1-855ec1fd5581	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
15d9e624-97a8-49e4-9f81-6889c7219a3f	30000000-0000-0000-0000-000000000044	8a9a82aa-c515-4a65-8ace-a2109199c688	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
07930ad2-3a46-4329-bb3c-9a7edcf9ce8f	30000000-0000-0000-0000-000000000044	dc0e8fd3-97e3-421b-9203-4ecc2b549b03	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9deda680-df5c-4ffe-aa1f-630d442f23cb	30000000-0000-0000-0000-000000000044	a7c2d145-094d-4a91-9608-ca2c6be4bc3d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc8ba53e-d8a3-4a24-b280-36395b9ff64e	30000000-0000-0000-0000-000000000044	47c36e1c-6a00-4ec1-988a-155e23d8d15c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bdf43855-a92b-4a0a-88d5-f41cdff0f384	30000000-0000-0000-0000-000000000044	8ca4ed15-430d-43d9-a8fc-b66b5c63c640	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c4512bd6-b5e6-46d7-9e47-3d7110f131f4	30000000-0000-0000-0000-000000000044	320d14f5-b1ca-4924-aa66-f8a0cc32b617	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a809cce8-54a1-4691-8d54-205d8f579af9	30000000-0000-0000-0000-000000000044	01add805-8a8e-4b63-95ca-061ccbf48322	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3affe872-07d8-4036-9a2f-fd815c3d5bc1	30000000-0000-0000-0000-000000000044	8a7f128d-ca02-4840-b654-d545c92aaa2f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
01d78536-8d69-4ec4-8c2c-a2ad8f9a5c08	30000000-0000-0000-0000-000000000044	d28d6af1-7f66-43bd-a869-2d7d7bad33cb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
51849909-43bf-43bb-b06a-1d7fd9701c6e	30000000-0000-0000-0000-000000000044	45a7ed8a-af67-4503-b50b-c3cc43674a2a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a1459b7a-4281-4708-a840-0919c7cd7f0d	30000000-0000-0000-0000-000000000044	d1410e2d-684d-41e5-bef2-e7ecc945fc86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
06e722f2-abbe-4a27-8397-a97eac03e8d6	30000000-0000-0000-0000-000000000044	ef5eb0b6-41fe-4335-8644-6105ee32f33b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
22ea407d-cb58-4403-a3a6-0c36dab4f7fe	30000000-0000-0000-0000-000000000044	5ee23e40-97ef-4b59-bc4a-84eb60968fde	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1968bb7b-0e18-40e4-ad4c-8b2df47c2257	30000000-0000-0000-0000-000000000044	c882f3ea-b797-4225-ac87-6d49da6ece5f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
127bed26-0b94-4ee9-828f-949ea95de600	30000000-0000-0000-0000-000000000044	e4e17e88-b255-42cd-b3e2-a48866298df5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6449f0db-efeb-4042-8006-677492b3f130	30000000-0000-0000-0000-000000000034	3ffcc179-ff24-45cd-a4bc-991d2f1287e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c4c0313f-7995-47c3-b6e1-c07e9d46eb25	30000000-0000-0000-0000-000000000034	e53437a4-e7ef-411d-8251-43f489f575a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
312ec47a-e9dc-4226-8e0e-4fd5c8be59c3	30000000-0000-0000-0000-000000000034	6bb3c7e5-28ce-47bd-ba7d-3370090cefd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b6a7b94-8d9f-4587-9591-9a7d786474d0	30000000-0000-0000-0000-000000000034	c195fc84-20e1-45a4-bf68-def616d0207f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
96953c85-4ac8-42a4-b331-59b3512799de	30000000-0000-0000-0000-000000000034	8ce54a11-1755-4f39-8ca7-04f83bd84265	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c6892a4-cc1f-415a-b36d-da1af26ef08c	30000000-0000-0000-0000-000000000034	9c5c817e-a04b-48eb-ae17-1e308c68a14d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4a473276-77d3-4151-b1aa-65d0cd60d10e	30000000-0000-0000-0000-000000000034	af4ad231-7cca-4d61-a235-17ad9894ad02	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d0d475f0-0faa-42b0-8c31-4d80d366253e	30000000-0000-0000-0000-000000000034	95068381-4e19-4c10-b3c5-233e22b4f7d9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
731e2668-81f2-4362-b4a1-3786569c7d8e	30000000-0000-0000-0000-000000000034	b2e04fe8-478c-4879-ade1-6dab6cfac790	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7cd3c9d6-d8ab-49ea-9a79-9dad142af8b2	30000000-0000-0000-0000-000000000034	4be69cb8-b634-4e2f-b9a4-e1e9ae6cd95a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa027f63-3a3d-46ae-b861-13ba0da572b5	30000000-0000-0000-0000-000000000034	138d4d06-8ae9-45f6-8226-8b417572ea93	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bbc9178b-dd71-46e5-9afd-a8ea54858731	30000000-0000-0000-0000-000000000034	1803b8b8-82f6-4b97-a5e4-b0ce437f365a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd2c4748-0be5-42a6-8e4b-a13170bcadd0	30000000-0000-0000-0000-000000000034	b4b2b075-c9e2-4074-ba96-ba9c7f3638a8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f2fdc02b-f6ab-4922-9f9a-8209238c4f9e	30000000-0000-0000-0000-000000000034	20ae9a9f-ee42-436a-934b-8516149729ae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c674726c-eb45-44ea-b3fa-407e6ca9ccd4	30000000-0000-0000-0000-000000000034	34e14855-d5c4-4162-a644-10efa0132ff0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
90f0265b-dd75-4294-a3af-eab66c045269	30000000-0000-0000-0000-000000000034	c1c94e78-140c-457b-bef5-9fd6df2a8753	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
122f9ae9-99fb-4af6-b9c6-235d9317f332	30000000-0000-0000-0000-000000000034	9b5c47dd-7f70-4e94-a581-b4306f5f862f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4050b2d-1898-4a1f-a6f7-9ace6e6fc53e	30000000-0000-0000-0000-000000000034	d3909da0-aa9c-4868-937d-949f42252fd7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1bbf274-e735-49ed-bbb8-b636283a7cb9	30000000-0000-0000-0000-000000000034	adb8a4b8-3481-4cac-b773-2a5a3308771a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4163c34-a73e-462f-84af-001dcb868e78	30000000-0000-0000-0000-000000000034	f2ef6483-83df-4025-b90d-eba8d8b175d1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7300ea42-3914-4b15-993f-db0f4b26f2dd	30000000-0000-0000-0000-000000000034	920c5bf6-b5bd-4f97-bb9e-7a0ee3e57694	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
20ce9261-cb00-4260-8d33-6c8a75e06e53	30000000-0000-0000-0000-000000000034	f9d7ac36-ecc9-4d15-bf72-e1efa7922817	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3b1ab0e4-376b-4d68-8ffa-21a19e8e8e96	30000000-0000-0000-0000-000000000034	90855f40-4011-4dff-a46c-381abe12274d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56e219ce-289f-49ed-9f23-d6993f70f0a6	30000000-0000-0000-0000-000000000034	119fc8a9-492d-47ce-977a-8979c9599d26	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f5c4af1f-9399-4005-8891-c1f78e52e1b6	30000000-0000-0000-0000-000000000034	46e3ba0b-a4a0-486e-8dfe-66c59ed542be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a9275073-7632-4b1e-a455-842325a25b07	30000000-0000-0000-0000-000000000034	34313ddb-d69e-4798-9ecb-9b76d08bc839	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a6f144ea-e821-4759-9d5b-5afb2e868c0d	30000000-0000-0000-0000-000000000034	53c08293-db4f-47b8-a449-ffaff73dca6e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bafbdecc-0e43-4f27-bd93-e822cd31c4f9	30000000-0000-0000-0000-000000000034	de901f20-c347-4102-9647-d8e025c2e4bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8dcca3c2-0e5f-4a9e-8c34-1a1f44ffec86	30000000-0000-0000-0000-000000000034	85d45489-bdb7-4b98-858f-1b1a049379e3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
73b0388b-6576-4f5e-869f-78092eb9b0e7	30000000-0000-0000-0000-000000000034	251bdfe8-e55d-4a2c-b6e3-ec55ce134102	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1ba57604-4cfe-41ed-8e29-87c002fb6c82	30000000-0000-0000-0000-000000000034	7c9dd17e-ad76-4fee-8847-d8d6b205ce57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
95b16c05-2bf9-4158-b37d-41727cdba755	30000000-0000-0000-0000-000000000034	28f7dbf7-1fbc-4805-b28a-0926d9ac3a9b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
31b55853-8179-444d-8fec-9989ec00eec5	30000000-0000-0000-0000-000000000034	6f8dd6ff-de08-4ae2-8aa5-df69c410d678	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d11d89b-441b-43cd-a1c7-09e4badb7fbf	30000000-0000-0000-0000-000000000034	258fae16-20fe-49d9-a5ff-a53efe6e1320	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
27af0d87-5cbd-49ef-9403-1098d65112f4	30000000-0000-0000-0000-000000000034	234a9613-4ebb-4c4d-9905-8a163a1597e8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3d66c693-859b-4cb6-9d15-ec1b385e31a9	30000000-0000-0000-0000-000000000034	6c245f9f-c548-469c-9dca-6aaec5b19434	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
045843cc-5b32-4bcc-871e-fd51e30b1d1c	30000000-0000-0000-0000-000000000034	a2116e8f-ac8a-43b2-92bd-05d0cbe89ef0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ce9b2034-3e3e-4a14-b487-4d6a20289a40	30000000-0000-0000-0000-000000000034	5f7c6f67-7dd8-489b-b647-88c68792f34e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9c19877b-4afa-4472-a558-65bb10ae41ce	30000000-0000-0000-0000-000000000034	6bb95167-2364-4716-bb61-edc96db90e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e545200b-c8ac-463f-8b6c-0fa407efa54d	30000000-0000-0000-0000-000000000034	97b9c609-a6ad-44f3-8125-9c0487e130a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4fe6635-a7d0-4ade-a56c-5451b433e57a	30000000-0000-0000-0000-000000000034	24b61867-da10-402e-aa82-926241060272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
79a7d2de-1218-473c-a8f5-045ad679dcb7	30000000-0000-0000-0000-000000000034	f4553590-4fba-4702-bb4b-8db6d67171bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d453d7f8-77bb-496f-a2e7-88be918774c9	30000000-0000-0000-0000-000000000034	2a98a290-8f2a-467c-85e5-8b656afd87a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
babb350d-ba97-4957-9bbd-1d05e45744ee	30000000-0000-0000-0000-000000000034	2ec3bd3e-1088-49b3-b4ba-04dea087d54d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4b32dd5-dafe-45cb-8024-e3450bfee37c	30000000-0000-0000-0000-000000000034	99c73884-aa5b-4f56-b953-a00d96c2b83b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6c37bb88-f1b6-4218-8d38-17db36f31015	30000000-0000-0000-0000-000000000034	ca6eafbe-c342-45a3-8fef-40ba38fd537c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1e97a4e0-f0c6-49ac-82e4-b0f3ff7762aa	30000000-0000-0000-0000-000000000034	2db619fb-2b25-4148-9ae0-8c3d2af4996c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
40683180-f6f1-46f0-96f8-c677f676cf66	30000000-0000-0000-0000-000000000034	d9235e38-3843-4046-aec2-9e913e1831cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4151fcf-46e8-4294-a95f-73f8cfa7b903	30000000-0000-0000-0000-000000000034	4e6f4c7f-6cae-420c-9744-97c649dcda23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
66049c1f-fd09-4551-b71c-b5e9e690a2b7	30000000-0000-0000-0000-000000000034	08803c3d-9b76-46bd-9649-760146da03ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ad57e8e2-1103-4437-af26-50eb0c57a122	30000000-0000-0000-0000-000000000034	474ccf83-322e-46d9-a515-5e9e84fc9140	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b9a1740c-5db1-4dec-9ccb-c17a490e3641	30000000-0000-0000-0000-000000000034	6c20cfe5-e445-492e-ba9a-6334288bceb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a564bd72-dbde-4df4-8f22-3a48067fc8b0	30000000-0000-0000-0000-000000000034	03e9a9a6-60ef-467b-b7e0-ae9f781ad9ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e82ae04a-47a4-4a13-96d1-59ddbb116ba5	30000000-0000-0000-0000-000000000034	3a196ebf-86b3-4d80-b83c-f2c8897767f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4bf56742-2c2b-462f-a4a9-8af001eaf82e	30000000-0000-0000-0000-000000000034	3a1cf2b3-2b9a-4384-ae5d-5f417f019978	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ed536f01-d727-47b9-b748-0241f55f1472	30000000-0000-0000-0000-000000000034	fb4b6aba-4790-4ce9-945c-5f6f1874518c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d89e05b7-6777-469e-8b64-84c8eea90eaa	30000000-0000-0000-0000-000000000034	a067aa3a-26c2-4e1f-8828-22f50168f2c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f033553-1be4-4f2c-8e7a-1b1477402638	30000000-0000-0000-0000-000000000034	0afc5593-2baa-409a-a7ad-5bf85acff13e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7e16c91a-a3ef-4bf8-9ff4-f525b86b5efe	30000000-0000-0000-0000-000000000034	3a6de538-26cf-417b-8d86-088d6f81573c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
155b1ca3-5f16-4ee1-9049-adbb8f436f67	30000000-0000-0000-0000-000000000034	02d1d341-7a91-4e9e-b0b1-0898544bc7be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fba3febd-8e81-422a-a3d4-c7468c2c6b76	30000000-0000-0000-0000-000000000034	ba000ce1-4863-4d16-bf44-43bbcb021580	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
90a8075f-69dc-43b9-bbf8-4a11a7a0a408	30000000-0000-0000-0000-000000000034	d259f00b-65df-46a1-bcce-71dfe151001f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
db42d1df-7163-4d84-9d5a-1d1c09335095	30000000-0000-0000-0000-000000000034	bedd6bce-33ff-4238-aebf-2dbe36b08e42	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
24fa0f87-ee23-4aed-b4ce-0c6cfa83d4f1	30000000-0000-0000-0000-000000000034	295c4e3e-bf8e-4ccd-b574-14aaf193dded	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d044f57e-42ae-4147-88c9-72e44df9a242	30000000-0000-0000-0000-000000000034	80d540ed-13a2-44e0-98b4-6260fc742d5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
02030c1d-5eac-4486-bd28-4cc2fc6b9654	30000000-0000-0000-0000-000000000034	4fae621f-7946-4f34-8bc7-221584dc08f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
591e5b9b-cb4a-4f59-8160-dbefc1c7911c	30000000-0000-0000-0000-000000000034	5194c8d1-8638-4eb9-a8b4-b9dd2db366d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ce8a0195-a828-49a8-9882-94d83b3b4868	30000000-0000-0000-0000-000000000034	8756e7f9-db2e-4596-bc2b-2ee8319f7558	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4bb8c768-2761-4f7f-a741-dd5c9ab789bb	30000000-0000-0000-0000-000000000034	343314b0-2992-4232-99ad-2a03c7e41fb9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3b5f8c45-780e-42de-92d2-2b9ae53673d9	30000000-0000-0000-0000-000000000034	5de9fc4b-2cd8-4be0-ab83-3779d913771e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ceacaf85-4df0-4923-ad25-26b9f18d94b3	30000000-0000-0000-0000-000000000034	d3ce67fb-3f88-4d44-b7cd-92cb932824f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7707406-28d4-4156-9648-d7283d89b7e4	30000000-0000-0000-0000-000000000034	3f8dce1e-841e-4640-9014-5901fc3e6f01	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e1c263aa-d79f-42b7-ae2b-e71da3288b40	30000000-0000-0000-0000-000000000034	ec2c1424-a3e5-457f-9ca9-4fb22bf8bc44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5af9cdae-140f-4f46-8307-881f6f2f63ae	30000000-0000-0000-0000-000000000034	485b2453-9f21-42d5-9f78-fb949bc872cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
114bb985-1b51-4180-a3ea-4597fd678d42	30000000-0000-0000-0000-000000000034	262694cc-b22c-435b-bc52-b444fca67950	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
be26cf84-fd69-4814-9bfa-c611d7e80191	30000000-0000-0000-0000-000000000034	04a59630-6ca9-4058-979c-2bfc3b4471f9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
881272b8-da89-463e-a83e-84562403f741	30000000-0000-0000-0000-000000000034	8ce8e295-b850-449e-887e-7fd80655058e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8e8f5c4d-2b7e-4091-b6c6-e2af8912c401	30000000-0000-0000-0000-000000000034	922244c4-34b0-4e79-badf-b6e8bb8a3316	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e4fcc8c-8ea4-46cf-8ee1-97f78857d896	30000000-0000-0000-0000-000000000034	161037cb-d471-433f-8c1c-c19314a812ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d12264a4-cf73-45a4-b210-f067afc9b2ff	30000000-0000-0000-0000-000000000034	9a172dfa-faea-4f00-9128-26e157f56e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a540af3-f119-4e4f-8054-349cd2ff73ac	30000000-0000-0000-0000-000000000034	bd1a5b81-9779-4890-b9b1-44c432675a47	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08d6f490-2718-4540-b945-4c17d91982ce	30000000-0000-0000-0000-000000000034	27379736-55af-4d05-b9ff-2b8ff67dfa84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd3f779a-ca3f-4b1a-aa5c-8cfa65ae4932	30000000-0000-0000-0000-000000000034	bcd101fa-37c8-4ba7-94c8-c511fa31b56c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
67a790bd-79b8-40f3-a328-7f9d8b61cf95	30000000-0000-0000-0000-000000000034	d074cf71-7e9d-48cf-87c7-07eb28e9e124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80a2e37e-aac5-4960-a5ac-c1afb294331c	30000000-0000-0000-0000-000000000034	b1e8c126-2c03-46aa-900c-9794ea153d6c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cdc654d3-4a58-42af-8069-f3cc0827a879	30000000-0000-0000-0000-000000000034	bcf7b7de-ce16-4342-93d8-58c5068beeaf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
22c01ca8-206e-4820-a2a3-cfb2f7afb85c	30000000-0000-0000-0000-000000000034	f5315472-ecff-4c38-bd94-51f971af0398	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc06b84b-a4ac-4c15-b34c-5dae3713239e	30000000-0000-0000-0000-000000000034	bee811b4-ad9c-410f-8fe7-10aac5b6c27f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
879a71da-c015-47e4-85da-3128b8f53405	30000000-0000-0000-0000-000000000034	c005fd5b-06d8-40f9-8428-dfcec60cb279	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
57c6ad66-32cb-4409-8d38-972eab6733ea	30000000-0000-0000-0000-000000000034	8183fb8b-bed0-4721-86c6-23abc366fd28	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
87e4453f-f85b-4ff6-a491-1589cae334d9	30000000-0000-0000-0000-000000000034	82cab270-4fe2-4600-848f-baf8e1a34485	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
44233e75-d59c-410e-b4d7-06cab591872a	30000000-0000-0000-0000-000000000034	d401b2ec-ba3d-46fb-b56d-e06f41683b0b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4e4bf3ec-6326-42d3-9a88-16ba328aa8c3	30000000-0000-0000-0000-000000000034	cc793451-4f37-48fe-93df-b8ab20324a34	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
927f86a9-efae-4d5f-b365-77a5c424ba31	30000000-0000-0000-0000-000000000034	3b2769c3-1576-4363-b248-1b87088226fb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1a91f16-4935-41ce-8238-c888af5aa7bc	30000000-0000-0000-0000-000000000034	1dbd4c7d-fa41-4a29-af19-08de245b5340	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e66c8fc-5a7e-4584-bdb4-81e70aacca68	30000000-0000-0000-0000-000000000034	fd4f04fe-a712-4cb7-9182-c88d40263918	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
41129bf2-b0f1-4121-a7bc-19b30625822c	30000000-0000-0000-0000-000000000034	fe7993cc-a476-4fb0-b505-aabdc7e627f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6a61934b-3d67-4591-808b-3b6d0ea46bad	30000000-0000-0000-0000-000000000034	c2dbe9ad-d0b7-4b09-9764-c3ecb3e6fa61	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7417a8f2-068c-42fe-866d-6e9d5415419c	30000000-0000-0000-0000-000000000034	ee48c1f2-80b7-4c11-953d-cf4753e461bd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b25b9485-e5bd-4b87-9bd2-f4d2c12b6354	30000000-0000-0000-0000-000000000034	5fbee42f-2267-4e03-a882-afaa6ebb4f76	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a3a71eac-7df5-4f9c-8144-f0bd94054662	30000000-0000-0000-0000-000000000034	3e6a929f-2b28-4172-83d4-848ab739714c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
17913142-e5df-485d-8bf7-f1ba61651452	30000000-0000-0000-0000-000000000034	d88b9031-3b98-4703-89c5-31cdffdc2ec9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
db8996fb-6591-4a10-944e-9d909e42e83a	30000000-0000-0000-0000-000000000034	27fb4d51-5e1a-43d8-8a7b-af9b561646cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9541f799-236b-417a-b830-36aadae33073	30000000-0000-0000-0000-000000000034	9a85a7bd-a510-4c20-ab6c-a3adab937683	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
01bb84b0-2d7f-47cd-b125-bb085098098f	30000000-0000-0000-0000-000000000034	da8c2758-f868-4a73-8cb1-855ec1fd5581	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
20170b58-e7d7-4cf1-9184-d2f68e474da4	30000000-0000-0000-0000-000000000034	8a9a82aa-c515-4a65-8ace-a2109199c688	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4f9a0bd0-d83f-43be-bc2d-3b1b35f95318	30000000-0000-0000-0000-000000000034	dc0e8fd3-97e3-421b-9203-4ecc2b549b03	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
76f22554-1305-4eeb-a684-e3c4c207ba7e	30000000-0000-0000-0000-000000000034	a7c2d145-094d-4a91-9608-ca2c6be4bc3d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd8f43f0-7456-48f8-82c7-f6fcf2629eb3	30000000-0000-0000-0000-000000000034	47c36e1c-6a00-4ec1-988a-155e23d8d15c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0c97d22-aaf9-401c-a1f5-ca85d1891073	30000000-0000-0000-0000-000000000034	8ca4ed15-430d-43d9-a8fc-b66b5c63c640	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c0d18a0-482c-441e-b666-35b12f9d62c6	30000000-0000-0000-0000-000000000034	320d14f5-b1ca-4924-aa66-f8a0cc32b617	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2fd68884-cce1-4e31-b895-1ef39b531814	30000000-0000-0000-0000-000000000034	01add805-8a8e-4b63-95ca-061ccbf48322	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7b4d871f-05ef-4e11-b3c2-d1cc6bd8ec19	30000000-0000-0000-0000-000000000034	8a7f128d-ca02-4840-b654-d545c92aaa2f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
930f8292-f643-4481-be5a-b49e75508dff	30000000-0000-0000-0000-000000000034	d28d6af1-7f66-43bd-a869-2d7d7bad33cb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc3dd1c5-b597-4157-bb1f-ff5634c54d39	30000000-0000-0000-0000-000000000034	45a7ed8a-af67-4503-b50b-c3cc43674a2a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2af5f6d5-24c6-41b2-bdda-aa343d349085	30000000-0000-0000-0000-000000000034	d1410e2d-684d-41e5-bef2-e7ecc945fc86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
61af7c6d-b25c-47e3-8113-f938fe570709	30000000-0000-0000-0000-000000000034	ef5eb0b6-41fe-4335-8644-6105ee32f33b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6305abd4-08f0-461e-ba9f-cddc883a9884	30000000-0000-0000-0000-000000000034	5ee23e40-97ef-4b59-bc4a-84eb60968fde	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c39f32e7-4d43-4f29-8f34-cf478fadfde6	30000000-0000-0000-0000-000000000034	c882f3ea-b797-4225-ac87-6d49da6ece5f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4d8c4343-b6b2-46f4-83f4-6f39ad37497d	30000000-0000-0000-0000-000000000034	e4e17e88-b255-42cd-b3e2-a48866298df5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dee85c18-0cab-437e-ae92-61e97481d6c6	30000000-0000-0000-0000-000000000024	3ffcc179-ff24-45cd-a4bc-991d2f1287e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1e39542-c833-4c4f-87dd-27d2e15ff83e	30000000-0000-0000-0000-000000000024	e53437a4-e7ef-411d-8251-43f489f575a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
93f70112-532b-402e-b926-451f273d9d70	30000000-0000-0000-0000-000000000024	6bb3c7e5-28ce-47bd-ba7d-3370090cefd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
abae8cf2-63ef-4473-aea6-7a090dd91608	30000000-0000-0000-0000-000000000024	c195fc84-20e1-45a4-bf68-def616d0207f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
34ea4629-2378-43d7-a2a6-f5bbd6e7475f	30000000-0000-0000-0000-000000000024	8ce54a11-1755-4f39-8ca7-04f83bd84265	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
854652d8-5868-4f98-9e83-4195815d7daa	30000000-0000-0000-0000-000000000024	9c5c817e-a04b-48eb-ae17-1e308c68a14d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
31d3815e-350c-493a-a63f-7979d2dfe65c	30000000-0000-0000-0000-000000000024	af4ad231-7cca-4d61-a235-17ad9894ad02	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
25626d87-b892-4a0b-b321-193503c4ebf8	30000000-0000-0000-0000-000000000024	95068381-4e19-4c10-b3c5-233e22b4f7d9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7a43ddb5-7e03-4981-ae02-d4824ccdc7b7	30000000-0000-0000-0000-000000000024	b2e04fe8-478c-4879-ade1-6dab6cfac790	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f1682fb-2540-48ff-ab81-21d1877f1bc9	30000000-0000-0000-0000-000000000024	4be69cb8-b634-4e2f-b9a4-e1e9ae6cd95a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
18bec796-3617-4f36-9072-5ba0dad0d860	30000000-0000-0000-0000-000000000024	138d4d06-8ae9-45f6-8226-8b417572ea93	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e4dc022a-ddd1-450e-adff-86b8b91750d6	30000000-0000-0000-0000-000000000024	1803b8b8-82f6-4b97-a5e4-b0ce437f365a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a06c1c5e-3080-4540-943b-7679a63cf084	30000000-0000-0000-0000-000000000024	b4b2b075-c9e2-4074-ba96-ba9c7f3638a8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c15b2aee-2914-4dbe-acd4-d8179b7d7e6b	30000000-0000-0000-0000-000000000024	20ae9a9f-ee42-436a-934b-8516149729ae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9ffcba68-8561-4f73-b7fd-ed3350b7be38	30000000-0000-0000-0000-000000000024	34e14855-d5c4-4162-a644-10efa0132ff0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9bbed7da-2655-4a64-b991-55c18109117d	30000000-0000-0000-0000-000000000024	c1c94e78-140c-457b-bef5-9fd6df2a8753	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d34fe3d-4952-49cb-a124-6ec7f2281a60	30000000-0000-0000-0000-000000000024	9b5c47dd-7f70-4e94-a581-b4306f5f862f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e8b34585-6ddc-40a3-a1ea-2a70b2f98710	30000000-0000-0000-0000-000000000024	d3909da0-aa9c-4868-937d-949f42252fd7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
011c957a-30fb-4c11-ae7b-a95bc650aef9	30000000-0000-0000-0000-000000000024	adb8a4b8-3481-4cac-b773-2a5a3308771a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ce39659-39b5-49c6-93e5-ca34821e47f1	30000000-0000-0000-0000-000000000024	f2ef6483-83df-4025-b90d-eba8d8b175d1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3e26d64a-e0b5-43b5-854f-80fa7290255a	30000000-0000-0000-0000-000000000024	920c5bf6-b5bd-4f97-bb9e-7a0ee3e57694	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
206b8638-1289-4bf1-bec9-6af2381f3ade	30000000-0000-0000-0000-000000000024	f9d7ac36-ecc9-4d15-bf72-e1efa7922817	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9f236a12-ec0d-4737-b8b1-ffb97b8a0984	30000000-0000-0000-0000-000000000024	90855f40-4011-4dff-a46c-381abe12274d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
35b52d56-0df2-4dd1-9bde-b25d733991a7	30000000-0000-0000-0000-000000000024	119fc8a9-492d-47ce-977a-8979c9599d26	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
29f06052-30ee-49d1-a8f2-ed36d5e5aff6	30000000-0000-0000-0000-000000000024	46e3ba0b-a4a0-486e-8dfe-66c59ed542be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd2ab582-5639-4c1a-a39d-4aee288c3d23	30000000-0000-0000-0000-000000000024	34313ddb-d69e-4798-9ecb-9b76d08bc839	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33a51f1a-1801-43fb-8cd4-8f203832881a	30000000-0000-0000-0000-000000000024	53c08293-db4f-47b8-a449-ffaff73dca6e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e74c861-8d70-4e7d-a877-c91d2cd42311	30000000-0000-0000-0000-000000000024	de901f20-c347-4102-9647-d8e025c2e4bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d40e6e71-a0fc-4d72-bd55-597dddd31979	30000000-0000-0000-0000-000000000024	85d45489-bdb7-4b98-858f-1b1a049379e3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b2aec6e5-7cc0-47b5-b6fa-62d461376d2f	30000000-0000-0000-0000-000000000024	251bdfe8-e55d-4a2c-b6e3-ec55ce134102	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dcf713ba-d340-4b36-9340-f210657a6f2b	30000000-0000-0000-0000-000000000024	7c9dd17e-ad76-4fee-8847-d8d6b205ce57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6434720e-5620-4f98-bca6-94895001480f	30000000-0000-0000-0000-000000000024	28f7dbf7-1fbc-4805-b28a-0926d9ac3a9b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e02165d-bb5f-4166-8574-5a928679049a	30000000-0000-0000-0000-000000000024	6f8dd6ff-de08-4ae2-8aa5-df69c410d678	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
761f5a26-1190-4d57-920b-ec8877dc3b20	30000000-0000-0000-0000-000000000024	258fae16-20fe-49d9-a5ff-a53efe6e1320	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4f1139ff-463d-41a7-bdf1-566e341599ad	30000000-0000-0000-0000-000000000024	234a9613-4ebb-4c4d-9905-8a163a1597e8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
157a75d3-1489-4dad-bed4-52e6d43f37f5	30000000-0000-0000-0000-000000000024	6c245f9f-c548-469c-9dca-6aaec5b19434	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1710baf7-dfe0-4d43-b047-45c798aeac3e	30000000-0000-0000-0000-000000000024	a2116e8f-ac8a-43b2-92bd-05d0cbe89ef0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2facf727-7801-4f11-a598-682bb12c2025	30000000-0000-0000-0000-000000000024	5f7c6f67-7dd8-489b-b647-88c68792f34e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cdb331c8-1e28-4448-b81e-3cd543e48757	30000000-0000-0000-0000-000000000024	6bb95167-2364-4716-bb61-edc96db90e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8a11308c-391a-4e97-ac4e-a6e737c1982d	30000000-0000-0000-0000-000000000024	97b9c609-a6ad-44f3-8125-9c0487e130a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8e03cc83-c852-4b21-9626-721e9cee7762	30000000-0000-0000-0000-000000000024	24b61867-da10-402e-aa82-926241060272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
83546ccd-a1ba-4afb-80a8-392162cf0cc1	30000000-0000-0000-0000-000000000024	f4553590-4fba-4702-bb4b-8db6d67171bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
49b14a79-a995-401c-8a52-4dbfc072bfd9	30000000-0000-0000-0000-000000000024	2a98a290-8f2a-467c-85e5-8b656afd87a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9dc281e5-d273-4dcb-9003-ed391773d7ac	30000000-0000-0000-0000-000000000024	2ec3bd3e-1088-49b3-b4ba-04dea087d54d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aaf3e88d-1288-4214-b267-7846154a10f4	30000000-0000-0000-0000-000000000024	99c73884-aa5b-4f56-b953-a00d96c2b83b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8a6852b4-8f2d-41be-96df-ba6cb528fbcf	30000000-0000-0000-0000-000000000024	ca6eafbe-c342-45a3-8fef-40ba38fd537c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
087a9a1b-ff74-4422-b164-8cc4132165a2	30000000-0000-0000-0000-000000000024	2db619fb-2b25-4148-9ae0-8c3d2af4996c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
631cb28b-63ba-4a57-bbbe-736792247e37	30000000-0000-0000-0000-000000000024	d9235e38-3843-4046-aec2-9e913e1831cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
953a6dd5-0225-428f-96aa-ccee25c6516b	30000000-0000-0000-0000-000000000024	4e6f4c7f-6cae-420c-9744-97c649dcda23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6387c593-f51e-4da7-95a2-7abb7475ce50	30000000-0000-0000-0000-000000000024	08803c3d-9b76-46bd-9649-760146da03ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6d2f7376-e584-497f-ba0a-fcd86ac607bc	30000000-0000-0000-0000-000000000024	474ccf83-322e-46d9-a515-5e9e84fc9140	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0f18fc52-c171-40ad-95f6-7f9d63a06ca6	30000000-0000-0000-0000-000000000024	6c20cfe5-e445-492e-ba9a-6334288bceb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
546f28d2-c78a-43bc-a8eb-81971b0688dd	30000000-0000-0000-0000-000000000024	03e9a9a6-60ef-467b-b7e0-ae9f781ad9ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae9664f3-91f1-44f5-8f28-86920dc2d51c	30000000-0000-0000-0000-000000000024	3a196ebf-86b3-4d80-b83c-f2c8897767f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e26298d5-d51d-43b7-925b-efb30817eaee	30000000-0000-0000-0000-000000000024	3a1cf2b3-2b9a-4384-ae5d-5f417f019978	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8c930a75-283f-4b4e-8e47-ee36d6150acb	30000000-0000-0000-0000-000000000024	fb4b6aba-4790-4ce9-945c-5f6f1874518c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
78e53371-3fd5-4ea7-93b0-4fe20cc9facc	30000000-0000-0000-0000-000000000024	a067aa3a-26c2-4e1f-8828-22f50168f2c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ef523d75-4164-4f18-9a6f-872a8e8c2a76	30000000-0000-0000-0000-000000000024	0afc5593-2baa-409a-a7ad-5bf85acff13e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c432eaf5-44b5-481b-a034-447c628f2933	30000000-0000-0000-0000-000000000024	3a6de538-26cf-417b-8d86-088d6f81573c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8c41d674-23e0-489f-a70d-08cc63cd2d85	30000000-0000-0000-0000-000000000024	02d1d341-7a91-4e9e-b0b1-0898544bc7be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
36df7161-f0f7-4a51-a163-3cbf79f427fe	30000000-0000-0000-0000-000000000024	ba000ce1-4863-4d16-bf44-43bbcb021580	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6958ba6f-01be-4978-bc65-0885737b22f9	30000000-0000-0000-0000-000000000024	d259f00b-65df-46a1-bcce-71dfe151001f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7843a7d8-5d2c-4ec1-a8f5-4b6f8d8490aa	30000000-0000-0000-0000-000000000024	bedd6bce-33ff-4238-aebf-2dbe36b08e42	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
93a6e3e4-bb85-40b6-a15c-f6aff246d5c6	30000000-0000-0000-0000-000000000024	295c4e3e-bf8e-4ccd-b574-14aaf193dded	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4f4a8383-13a4-4262-a077-1bd6cf4494c5	30000000-0000-0000-0000-000000000024	80d540ed-13a2-44e0-98b4-6260fc742d5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c35f9c4f-0aa4-4812-99a9-c23c3735e1bd	30000000-0000-0000-0000-000000000024	4fae621f-7946-4f34-8bc7-221584dc08f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72b44323-eba1-4f94-ac34-23a2d5228a70	30000000-0000-0000-0000-000000000024	5194c8d1-8638-4eb9-a8b4-b9dd2db366d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a52e61d6-47c9-4add-999b-43f4799d6adb	30000000-0000-0000-0000-000000000024	8756e7f9-db2e-4596-bc2b-2ee8319f7558	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
029ffcc2-3e71-46b1-b5c6-fd0b679f1e67	30000000-0000-0000-0000-000000000024	343314b0-2992-4232-99ad-2a03c7e41fb9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cde37ed1-e7ce-484e-b79a-49938a60c8ae	30000000-0000-0000-0000-000000000024	5de9fc4b-2cd8-4be0-ab83-3779d913771e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e49bed67-b46a-44a8-bba6-d52e3dc05f2a	30000000-0000-0000-0000-000000000024	d3ce67fb-3f88-4d44-b7cd-92cb932824f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ea4173c0-a8c8-43ca-9c55-38e75c427817	30000000-0000-0000-0000-000000000024	3f8dce1e-841e-4640-9014-5901fc3e6f01	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e44e5b91-067a-4aff-a386-1708a55d6ca0	30000000-0000-0000-0000-000000000024	ec2c1424-a3e5-457f-9ca9-4fb22bf8bc44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
75f62131-108d-4860-bddf-c6871f4a569b	30000000-0000-0000-0000-000000000024	485b2453-9f21-42d5-9f78-fb949bc872cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3cefb799-7c6a-4b7e-bea8-5f07b30da413	30000000-0000-0000-0000-000000000024	262694cc-b22c-435b-bc52-b444fca67950	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f7349460-8606-4699-8ca8-91dfcba1bb54	30000000-0000-0000-0000-000000000024	04a59630-6ca9-4058-979c-2bfc3b4471f9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9f5c8c0c-74c2-4660-b158-d85005f347f4	30000000-0000-0000-0000-000000000024	8ce8e295-b850-449e-887e-7fd80655058e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
563e80f8-8f99-4879-897f-6afbfbdf915b	30000000-0000-0000-0000-000000000024	922244c4-34b0-4e79-badf-b6e8bb8a3316	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
68235c48-c6a5-48c8-99bd-8865dc4e144f	30000000-0000-0000-0000-000000000024	161037cb-d471-433f-8c1c-c19314a812ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
da5dc02b-1543-4cb3-baf7-63a019f4f6b9	30000000-0000-0000-0000-000000000024	9a172dfa-faea-4f00-9128-26e157f56e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fe22b7ec-a169-4700-9854-260f2eb83b13	30000000-0000-0000-0000-000000000024	bd1a5b81-9779-4890-b9b1-44c432675a47	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee40c38b-6818-4e25-ad6d-6c4319002452	30000000-0000-0000-0000-000000000024	27379736-55af-4d05-b9ff-2b8ff67dfa84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
974e6037-977c-4492-bb8b-b3f422847e67	30000000-0000-0000-0000-000000000024	bcd101fa-37c8-4ba7-94c8-c511fa31b56c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ada9951f-212c-4029-b139-aa0050765fb9	30000000-0000-0000-0000-000000000024	d074cf71-7e9d-48cf-87c7-07eb28e9e124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
55958b44-2383-4a03-b76e-58b9982022ed	30000000-0000-0000-0000-000000000024	b1e8c126-2c03-46aa-900c-9794ea153d6c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d887dbe6-4bed-468f-b49f-177ebaf16276	30000000-0000-0000-0000-000000000024	bcf7b7de-ce16-4342-93d8-58c5068beeaf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
48445c0c-b3d0-44bb-9a89-c8a5c4ba831c	30000000-0000-0000-0000-000000000024	f5315472-ecff-4c38-bd94-51f971af0398	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
24f94ab8-2919-4d0a-b7c7-3b2814d7a552	30000000-0000-0000-0000-000000000024	bee811b4-ad9c-410f-8fe7-10aac5b6c27f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
39bc4e42-ce12-4d8d-8d4d-5b8de0861b23	30000000-0000-0000-0000-000000000024	c005fd5b-06d8-40f9-8428-dfcec60cb279	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4ddec885-31a7-488f-b70c-7fa86989be56	30000000-0000-0000-0000-000000000024	8183fb8b-bed0-4721-86c6-23abc366fd28	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6a5d2dc0-8466-4d7b-a7b2-194882ed3911	30000000-0000-0000-0000-000000000024	82cab270-4fe2-4600-848f-baf8e1a34485	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
026f5954-6a0c-41d9-aea3-77639ad3a59b	30000000-0000-0000-0000-000000000024	d401b2ec-ba3d-46fb-b56d-e06f41683b0b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fa6da567-9d11-42c1-9125-3f6862a28646	30000000-0000-0000-0000-000000000024	cc793451-4f37-48fe-93df-b8ab20324a34	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
32fe9a35-0c6e-46f1-b28e-7ab9989f2c00	30000000-0000-0000-0000-000000000024	3b2769c3-1576-4363-b248-1b87088226fb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2c4fc8ce-e965-4826-a9f4-75cdbc036221	30000000-0000-0000-0000-000000000024	1dbd4c7d-fa41-4a29-af19-08de245b5340	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eb982d95-990e-419e-84e0-947b3373a26b	30000000-0000-0000-0000-000000000024	fd4f04fe-a712-4cb7-9182-c88d40263918	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b9cc724a-ebc8-451f-98ab-729508cc1734	30000000-0000-0000-0000-000000000024	fe7993cc-a476-4fb0-b505-aabdc7e627f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bdadbc79-a1eb-475e-b90a-948f45abab6e	30000000-0000-0000-0000-000000000024	c2dbe9ad-d0b7-4b09-9764-c3ecb3e6fa61	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8e21f167-508a-42e4-be6a-4e5c46183cfb	30000000-0000-0000-0000-000000000024	ee48c1f2-80b7-4c11-953d-cf4753e461bd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
151ebf94-e43f-47ae-af4f-4640f6af466d	30000000-0000-0000-0000-000000000024	5fbee42f-2267-4e03-a882-afaa6ebb4f76	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
44e4c980-a1d3-4f9a-8f10-28a09c110cd9	30000000-0000-0000-0000-000000000024	3e6a929f-2b28-4172-83d4-848ab739714c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e50f3f1d-041c-4652-a8b7-30d4be2171e0	30000000-0000-0000-0000-000000000024	d88b9031-3b98-4703-89c5-31cdffdc2ec9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a569e57-bef8-4d2d-bc2c-0df7fab69593	30000000-0000-0000-0000-000000000024	27fb4d51-5e1a-43d8-8a7b-af9b561646cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f90288d-4a7d-41ec-960d-8ce86c7af841	30000000-0000-0000-0000-000000000024	9a85a7bd-a510-4c20-ab6c-a3adab937683	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4887f933-607a-4a37-be5f-f42e8b94ba0d	30000000-0000-0000-0000-000000000024	da8c2758-f868-4a73-8cb1-855ec1fd5581	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
227da3be-291e-4bf6-92f9-6e3af854a433	30000000-0000-0000-0000-000000000024	8a9a82aa-c515-4a65-8ace-a2109199c688	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1f14e86-6014-4bf0-9072-f2577d636468	30000000-0000-0000-0000-000000000024	dc0e8fd3-97e3-421b-9203-4ecc2b549b03	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
79f608b3-a690-4b9f-86ca-36adbf494935	30000000-0000-0000-0000-000000000024	a7c2d145-094d-4a91-9608-ca2c6be4bc3d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
810cefcb-b381-4eff-b164-e7de81cf243e	30000000-0000-0000-0000-000000000024	47c36e1c-6a00-4ec1-988a-155e23d8d15c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4c23e963-68ad-45b0-9eda-f85f2ee6d9fd	30000000-0000-0000-0000-000000000024	8ca4ed15-430d-43d9-a8fc-b66b5c63c640	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
39f69d9a-cf92-4a8c-a578-c964d4d42046	30000000-0000-0000-0000-000000000024	320d14f5-b1ca-4924-aa66-f8a0cc32b617	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b298869-a416-460a-a522-5c04f8f967ff	30000000-0000-0000-0000-000000000024	01add805-8a8e-4b63-95ca-061ccbf48322	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bfc9634c-17c0-45cd-88f4-a135eb5a0cfe	30000000-0000-0000-0000-000000000024	8a7f128d-ca02-4840-b654-d545c92aaa2f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d2829c2a-104b-4b29-b483-53d541d61da6	30000000-0000-0000-0000-000000000024	d28d6af1-7f66-43bd-a869-2d7d7bad33cb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3bd7cd8b-a57e-44ea-aa83-fd2a086817e9	30000000-0000-0000-0000-000000000024	45a7ed8a-af67-4503-b50b-c3cc43674a2a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
298e2de8-d7e1-4801-9b9c-6a887af2b316	30000000-0000-0000-0000-000000000024	d1410e2d-684d-41e5-bef2-e7ecc945fc86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1ab64e3e-64ef-4c59-931b-e91b805b4a5b	30000000-0000-0000-0000-000000000024	ef5eb0b6-41fe-4335-8644-6105ee32f33b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
74d08835-a2b0-4c5c-9dda-93b6170c92a3	30000000-0000-0000-0000-000000000024	5ee23e40-97ef-4b59-bc4a-84eb60968fde	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
da171a47-8bc7-444f-8180-93a5de0c6dd3	30000000-0000-0000-0000-000000000024	c882f3ea-b797-4225-ac87-6d49da6ece5f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b20add8f-d6b3-4e5b-91f1-7c9cb71f91d4	30000000-0000-0000-0000-000000000024	e4e17e88-b255-42cd-b3e2-a48866298df5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b33fddb-4d44-40ac-92ae-605eedfa5fa8	30000000-0000-0000-0000-000000000043	3ffcc179-ff24-45cd-a4bc-991d2f1287e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
07afaf8e-81c5-484f-b09c-8a1bd50294da	30000000-0000-0000-0000-000000000043	e53437a4-e7ef-411d-8251-43f489f575a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7c180169-2b82-4a6e-8d77-24f9e375000a	30000000-0000-0000-0000-000000000043	6bb3c7e5-28ce-47bd-ba7d-3370090cefd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6cf1b9b6-7d0f-48d3-974d-5a9dfcd3494c	30000000-0000-0000-0000-000000000043	c195fc84-20e1-45a4-bf68-def616d0207f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
19039f78-26d2-47d4-b41e-e22ca2981d5a	30000000-0000-0000-0000-000000000043	8ce54a11-1755-4f39-8ca7-04f83bd84265	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
73b8af01-a1eb-483e-b095-ecfbea6214d0	30000000-0000-0000-0000-000000000043	9c5c817e-a04b-48eb-ae17-1e308c68a14d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
155cc9b6-9b24-42f7-af81-ec40e439f199	30000000-0000-0000-0000-000000000043	af4ad231-7cca-4d61-a235-17ad9894ad02	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
893c3c40-ae32-4903-be92-17bc121afe36	30000000-0000-0000-0000-000000000043	95068381-4e19-4c10-b3c5-233e22b4f7d9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6f5f4c06-be89-42f0-bef5-6dc91a8d3561	30000000-0000-0000-0000-000000000043	b2e04fe8-478c-4879-ade1-6dab6cfac790	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7d1c9c89-f972-4764-84ac-bd48892d59b2	30000000-0000-0000-0000-000000000043	4be69cb8-b634-4e2f-b9a4-e1e9ae6cd95a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d458a98-3125-49db-ba63-4c680db35dd0	30000000-0000-0000-0000-000000000043	138d4d06-8ae9-45f6-8226-8b417572ea93	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
abcae462-5315-4da5-9b34-c96ffc27c8b2	30000000-0000-0000-0000-000000000043	1803b8b8-82f6-4b97-a5e4-b0ce437f365a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4c07ccc8-d135-4002-af68-30bb88db7ad1	30000000-0000-0000-0000-000000000043	b4b2b075-c9e2-4074-ba96-ba9c7f3638a8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2dbc76e1-1f32-4ccd-801e-f935acded21d	30000000-0000-0000-0000-000000000043	20ae9a9f-ee42-436a-934b-8516149729ae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
39c45f1b-161f-4c8b-93a0-772bf64c7767	30000000-0000-0000-0000-000000000043	34e14855-d5c4-4162-a644-10efa0132ff0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3fa5a20c-61db-456c-9bc8-bf795710b41a	30000000-0000-0000-0000-000000000043	c1c94e78-140c-457b-bef5-9fd6df2a8753	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
31b615b7-e337-4ab5-80ca-6e6417c80f51	30000000-0000-0000-0000-000000000043	9b5c47dd-7f70-4e94-a581-b4306f5f862f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
17fdf308-d6a9-4128-a04f-654772cfb945	30000000-0000-0000-0000-000000000043	d3909da0-aa9c-4868-937d-949f42252fd7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
233d0a83-4cb6-4de6-bdd0-0bcd9893a6fc	30000000-0000-0000-0000-000000000043	adb8a4b8-3481-4cac-b773-2a5a3308771a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
88bc30a2-825f-4fbc-9f07-20fa456f0dab	30000000-0000-0000-0000-000000000043	f2ef6483-83df-4025-b90d-eba8d8b175d1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d35c0df-d9c2-4534-bb83-070c02d91bdd	30000000-0000-0000-0000-000000000043	920c5bf6-b5bd-4f97-bb9e-7a0ee3e57694	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ed49a49e-4659-4da9-b82d-f822e5eda96a	30000000-0000-0000-0000-000000000043	f9d7ac36-ecc9-4d15-bf72-e1efa7922817	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
580edb3a-f7db-436e-b6e3-5594cb0f81b0	30000000-0000-0000-0000-000000000043	90855f40-4011-4dff-a46c-381abe12274d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c14af129-e183-4481-93bb-ffa47c3e0788	30000000-0000-0000-0000-000000000043	119fc8a9-492d-47ce-977a-8979c9599d26	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f7ee7b2e-74d9-41aa-938d-cea3e35179b2	30000000-0000-0000-0000-000000000043	46e3ba0b-a4a0-486e-8dfe-66c59ed542be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
73b27e61-3dac-44fe-a25d-ebb5ee00cca7	30000000-0000-0000-0000-000000000043	34313ddb-d69e-4798-9ecb-9b76d08bc839	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6a9d2fa3-ef5b-46ed-a6f6-cc854f0baee6	30000000-0000-0000-0000-000000000043	53c08293-db4f-47b8-a449-ffaff73dca6e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec0b3dea-0253-4c8a-9d15-efa122d90d5e	30000000-0000-0000-0000-000000000043	de901f20-c347-4102-9647-d8e025c2e4bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
73eae55a-966e-4864-ad46-4f9bedb39e19	30000000-0000-0000-0000-000000000043	85d45489-bdb7-4b98-858f-1b1a049379e3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6ff75d1f-401c-4553-9f17-725ea0cef52a	30000000-0000-0000-0000-000000000043	251bdfe8-e55d-4a2c-b6e3-ec55ce134102	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ebc5a0ff-c115-4769-baa4-cfe67fb73c59	30000000-0000-0000-0000-000000000043	7c9dd17e-ad76-4fee-8847-d8d6b205ce57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ab76e21d-3d21-4f40-945b-ef5af97555e8	30000000-0000-0000-0000-000000000043	28f7dbf7-1fbc-4805-b28a-0926d9ac3a9b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2395fe67-9879-4374-a321-8750f2621d35	30000000-0000-0000-0000-000000000043	6f8dd6ff-de08-4ae2-8aa5-df69c410d678	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
79558935-15f6-4704-b1ae-052e71829859	30000000-0000-0000-0000-000000000043	258fae16-20fe-49d9-a5ff-a53efe6e1320	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e9c659ed-ac74-40d6-a10d-52a2f1df5305	30000000-0000-0000-0000-000000000043	234a9613-4ebb-4c4d-9905-8a163a1597e8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d09ee04-c68f-45a4-ae74-2c03c10f524d	30000000-0000-0000-0000-000000000043	6c245f9f-c548-469c-9dca-6aaec5b19434	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f2f8c39d-42da-4d7a-867f-aee64da7627f	30000000-0000-0000-0000-000000000043	a2116e8f-ac8a-43b2-92bd-05d0cbe89ef0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c2c524ef-1736-4375-b93d-725e2c8d91c5	30000000-0000-0000-0000-000000000043	5f7c6f67-7dd8-489b-b647-88c68792f34e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
499c233d-1a29-4eb1-b860-bc46986ddb95	30000000-0000-0000-0000-000000000043	6bb95167-2364-4716-bb61-edc96db90e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c11a5f27-4645-4496-8f9a-3f3ff504b663	30000000-0000-0000-0000-000000000043	97b9c609-a6ad-44f3-8125-9c0487e130a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3f1b2425-f7fc-41b5-9f79-fcdf0faa7783	30000000-0000-0000-0000-000000000043	24b61867-da10-402e-aa82-926241060272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ce7c2dbd-3380-4772-b6ff-bca1551f6c4d	30000000-0000-0000-0000-000000000043	f4553590-4fba-4702-bb4b-8db6d67171bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b09b576b-35cf-4254-a11d-db76d0827df1	30000000-0000-0000-0000-000000000043	2a98a290-8f2a-467c-85e5-8b656afd87a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a417bfae-318e-4c58-b049-ab0f659c077b	30000000-0000-0000-0000-000000000043	2ec3bd3e-1088-49b3-b4ba-04dea087d54d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d31774e-bc6c-4edb-83af-649ceb81ba59	30000000-0000-0000-0000-000000000043	99c73884-aa5b-4f56-b953-a00d96c2b83b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
29e5979d-f9af-4d86-a2b6-4d5eeef43c11	30000000-0000-0000-0000-000000000043	ca6eafbe-c342-45a3-8fef-40ba38fd537c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
49285ef0-b2b4-4cdf-914c-b7ed55d6c126	30000000-0000-0000-0000-000000000043	2db619fb-2b25-4148-9ae0-8c3d2af4996c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b8971cf3-7547-4df7-a536-0f3762099833	30000000-0000-0000-0000-000000000043	d9235e38-3843-4046-aec2-9e913e1831cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d72e47e9-d469-44d1-946b-30db44544a2e	30000000-0000-0000-0000-000000000043	4e6f4c7f-6cae-420c-9744-97c649dcda23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
445d2358-2c02-4c7d-a520-9dd91c835c91	30000000-0000-0000-0000-000000000043	08803c3d-9b76-46bd-9649-760146da03ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a934743a-9c40-478c-8931-b3b7648d7b2b	30000000-0000-0000-0000-000000000043	474ccf83-322e-46d9-a515-5e9e84fc9140	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1827004a-103d-4562-89f9-2e29aaed50d8	30000000-0000-0000-0000-000000000043	6c20cfe5-e445-492e-ba9a-6334288bceb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
16f8f387-0264-42ea-90d3-41a256be5805	30000000-0000-0000-0000-000000000043	03e9a9a6-60ef-467b-b7e0-ae9f781ad9ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3ea373fa-a399-42f9-bef2-6f0d30b7354d	30000000-0000-0000-0000-000000000043	3a196ebf-86b3-4d80-b83c-f2c8897767f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ab163936-bc1c-41cb-a442-bc9a75672ee0	30000000-0000-0000-0000-000000000043	3a1cf2b3-2b9a-4384-ae5d-5f417f019978	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80c8e953-0b0e-4319-98c5-e1f14fb9e90b	30000000-0000-0000-0000-000000000043	fb4b6aba-4790-4ce9-945c-5f6f1874518c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
253d4514-24e2-4709-acf2-4ca714dcd2a9	30000000-0000-0000-0000-000000000043	a067aa3a-26c2-4e1f-8828-22f50168f2c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7ceab81-1847-4c14-8e3e-1b0a60e18a73	30000000-0000-0000-0000-000000000043	0afc5593-2baa-409a-a7ad-5bf85acff13e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
42dc638c-89fb-4c26-a753-ec3284fc796e	30000000-0000-0000-0000-000000000043	3a6de538-26cf-417b-8d86-088d6f81573c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
adc69cae-7db1-4748-9efe-6592c3f04859	30000000-0000-0000-0000-000000000043	02d1d341-7a91-4e9e-b0b1-0898544bc7be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1c51bc7d-eeac-4d79-b26b-f0e44d24701b	30000000-0000-0000-0000-000000000043	ba000ce1-4863-4d16-bf44-43bbcb021580	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee35c2f5-32ad-4fe5-88a6-840e620383b2	30000000-0000-0000-0000-000000000043	d259f00b-65df-46a1-bcce-71dfe151001f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ffcbc04a-9e2e-42a6-9224-6ec2bda73e25	30000000-0000-0000-0000-000000000043	bedd6bce-33ff-4238-aebf-2dbe36b08e42	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
765b58e4-fa18-470c-86c0-41eddb4ff89a	30000000-0000-0000-0000-000000000043	295c4e3e-bf8e-4ccd-b574-14aaf193dded	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
09c44bcd-3440-4334-b324-ce00ed3d40db	30000000-0000-0000-0000-000000000043	80d540ed-13a2-44e0-98b4-6260fc742d5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0f002868-561a-4c60-8738-a9918938091c	30000000-0000-0000-0000-000000000043	4fae621f-7946-4f34-8bc7-221584dc08f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
def6ffb6-b9a5-4d3f-a765-69a5546a5001	30000000-0000-0000-0000-000000000043	5194c8d1-8638-4eb9-a8b4-b9dd2db366d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
761e11e8-488e-486f-9cce-9d78c703dc08	30000000-0000-0000-0000-000000000043	8756e7f9-db2e-4596-bc2b-2ee8319f7558	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f3f2bf97-2094-48c1-9dc6-33a7eb975a06	30000000-0000-0000-0000-000000000043	343314b0-2992-4232-99ad-2a03c7e41fb9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f0c141a3-7794-4ff5-a2dd-0c513d9579ca	30000000-0000-0000-0000-000000000043	5de9fc4b-2cd8-4be0-ab83-3779d913771e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b9172099-127d-40bc-988d-4959aa30883e	30000000-0000-0000-0000-000000000043	d3ce67fb-3f88-4d44-b7cd-92cb932824f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
866e55a0-8288-40a8-91bc-c3686ea0347a	30000000-0000-0000-0000-000000000043	3f8dce1e-841e-4640-9014-5901fc3e6f01	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7774c41-8a83-43fd-bd12-1a2e934963bf	30000000-0000-0000-0000-000000000043	ec2c1424-a3e5-457f-9ca9-4fb22bf8bc44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1555174c-49cd-47cc-9030-a962fd1a295d	30000000-0000-0000-0000-000000000043	485b2453-9f21-42d5-9f78-fb949bc872cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
39212f70-e801-41e0-a4ee-724a274fe84c	30000000-0000-0000-0000-000000000043	262694cc-b22c-435b-bc52-b444fca67950	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1af913f3-7655-4f54-a41a-b84c158eb267	30000000-0000-0000-0000-000000000043	04a59630-6ca9-4058-979c-2bfc3b4471f9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0a19632b-b491-4d7a-8544-b92c2dbb35a1	30000000-0000-0000-0000-000000000043	8ce8e295-b850-449e-887e-7fd80655058e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
73a804f8-c787-4792-ab4f-e1e3094c0463	30000000-0000-0000-0000-000000000043	922244c4-34b0-4e79-badf-b6e8bb8a3316	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e3b02335-27f7-4f7e-8552-353a1bfbdb70	30000000-0000-0000-0000-000000000043	161037cb-d471-433f-8c1c-c19314a812ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a61c44cf-1250-4634-a934-658f7158fe76	30000000-0000-0000-0000-000000000043	9a172dfa-faea-4f00-9128-26e157f56e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
40f255ee-a335-4d02-aee6-a4509379ea4b	30000000-0000-0000-0000-000000000043	bd1a5b81-9779-4890-b9b1-44c432675a47	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fb00c580-faf2-46fb-b442-4eb8992e53c2	30000000-0000-0000-0000-000000000043	27379736-55af-4d05-b9ff-2b8ff67dfa84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9f3c772d-597d-457f-a324-b8512dbbeee1	30000000-0000-0000-0000-000000000043	bcd101fa-37c8-4ba7-94c8-c511fa31b56c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b600b386-3d99-46df-b48b-e1db7325ac08	30000000-0000-0000-0000-000000000043	d074cf71-7e9d-48cf-87c7-07eb28e9e124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bf1fd4a8-820b-471d-8a23-85119501d87b	30000000-0000-0000-0000-000000000043	b1e8c126-2c03-46aa-900c-9794ea153d6c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
60f4723f-6c4b-4178-b94b-11db392ecb86	30000000-0000-0000-0000-000000000043	bcf7b7de-ce16-4342-93d8-58c5068beeaf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
76ca01e4-b0ef-421a-881b-7a1660560b92	30000000-0000-0000-0000-000000000043	f5315472-ecff-4c38-bd94-51f971af0398	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1372f89b-b92d-49ff-ba1a-3c0d73ad1d18	30000000-0000-0000-0000-000000000043	bee811b4-ad9c-410f-8fe7-10aac5b6c27f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a136ada4-3447-4a8a-9bbf-9b72ef78f4cb	30000000-0000-0000-0000-000000000043	c005fd5b-06d8-40f9-8428-dfcec60cb279	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
17f6b454-0fe4-433e-ad8b-6ebd4ed1e7d8	30000000-0000-0000-0000-000000000043	8183fb8b-bed0-4721-86c6-23abc366fd28	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0c90cee-6c68-4d90-ad8d-4ea2a4bc2f1b	30000000-0000-0000-0000-000000000043	82cab270-4fe2-4600-848f-baf8e1a34485	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3af9f809-e7fe-4c63-8182-675c858ea173	30000000-0000-0000-0000-000000000043	d401b2ec-ba3d-46fb-b56d-e06f41683b0b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2b8972c2-5fb2-4b85-bbc6-932d46967c24	30000000-0000-0000-0000-000000000043	cc793451-4f37-48fe-93df-b8ab20324a34	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a46c1ee-e1f1-4ffe-ad7f-752a4cce7564	30000000-0000-0000-0000-000000000043	3b2769c3-1576-4363-b248-1b87088226fb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fe175bec-0224-48e9-b881-ef35ebb4dead	30000000-0000-0000-0000-000000000043	1dbd4c7d-fa41-4a29-af19-08de245b5340	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7857d948-f3cc-4ca6-81b7-249543f2588e	30000000-0000-0000-0000-000000000043	fd4f04fe-a712-4cb7-9182-c88d40263918	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d7c51372-d8bf-4e48-bb6f-d17367d6a020	30000000-0000-0000-0000-000000000043	fe7993cc-a476-4fb0-b505-aabdc7e627f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5639e2f-9a59-41a9-b120-f096ba17b2ae	30000000-0000-0000-0000-000000000043	c2dbe9ad-d0b7-4b09-9764-c3ecb3e6fa61	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c8c7e9b-b595-40ee-8865-7fdc7521ad91	30000000-0000-0000-0000-000000000043	ee48c1f2-80b7-4c11-953d-cf4753e461bd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1dad0c2-dd97-4c6c-9dbe-62844a1d82d8	30000000-0000-0000-0000-000000000043	5fbee42f-2267-4e03-a882-afaa6ebb4f76	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a405b95-238f-4e6d-90a9-fb9ee2317ba0	30000000-0000-0000-0000-000000000043	3e6a929f-2b28-4172-83d4-848ab739714c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c0b43243-edaf-4699-8224-78eb4dc4ff14	30000000-0000-0000-0000-000000000043	d88b9031-3b98-4703-89c5-31cdffdc2ec9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
48f77854-d69e-4a52-a1ee-380d1acf78fb	30000000-0000-0000-0000-000000000043	27fb4d51-5e1a-43d8-8a7b-af9b561646cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
589d0ec5-11b3-4402-85b3-b258ebbee968	30000000-0000-0000-0000-000000000043	9a85a7bd-a510-4c20-ab6c-a3adab937683	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86ff4ad1-a13b-4a0c-8047-dab3e3115064	30000000-0000-0000-0000-000000000043	da8c2758-f868-4a73-8cb1-855ec1fd5581	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d3fabae-1410-42a6-a946-39b1a86c5c2f	30000000-0000-0000-0000-000000000043	8a9a82aa-c515-4a65-8ace-a2109199c688	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c6432d5f-8a20-4ab9-8e9d-0d1e6a044a69	30000000-0000-0000-0000-000000000043	dc0e8fd3-97e3-421b-9203-4ecc2b549b03	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
950bbe6c-fcfe-40f1-b1a3-71e44d89a27c	30000000-0000-0000-0000-000000000043	a7c2d145-094d-4a91-9608-ca2c6be4bc3d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
614ecd13-2c3f-4a33-b829-4d19282b14a9	30000000-0000-0000-0000-000000000043	47c36e1c-6a00-4ec1-988a-155e23d8d15c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
930d15e2-3921-41bc-a026-4bbf7469ec63	30000000-0000-0000-0000-000000000043	8ca4ed15-430d-43d9-a8fc-b66b5c63c640	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
99c000f4-c981-4413-9615-de61b3825fab	30000000-0000-0000-0000-000000000043	320d14f5-b1ca-4924-aa66-f8a0cc32b617	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3427e7f1-c016-42e9-9713-097fb721de7c	30000000-0000-0000-0000-000000000043	01add805-8a8e-4b63-95ca-061ccbf48322	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
406ff78c-528c-4a7e-8a34-a3489d960cfc	30000000-0000-0000-0000-000000000043	8a7f128d-ca02-4840-b654-d545c92aaa2f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ee4e3e1-fbd9-4012-af4b-f4b38db0d90f	30000000-0000-0000-0000-000000000043	d28d6af1-7f66-43bd-a869-2d7d7bad33cb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d7afdaf2-b923-4a87-aa27-ca961e5bdfb0	30000000-0000-0000-0000-000000000043	45a7ed8a-af67-4503-b50b-c3cc43674a2a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
359d8f93-b54f-430d-955b-2a1b48229b06	30000000-0000-0000-0000-000000000043	d1410e2d-684d-41e5-bef2-e7ecc945fc86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
958f8e62-03f4-4187-9aae-b699b0d7cea4	30000000-0000-0000-0000-000000000043	ef5eb0b6-41fe-4335-8644-6105ee32f33b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9c211652-1f57-40c0-892d-404687778c96	30000000-0000-0000-0000-000000000043	5ee23e40-97ef-4b59-bc4a-84eb60968fde	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a2357b7f-b818-4391-848b-aeef7e580a68	30000000-0000-0000-0000-000000000043	c882f3ea-b797-4225-ac87-6d49da6ece5f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
714ca2e8-7162-4e98-b3e7-e45379e7107f	30000000-0000-0000-0000-000000000043	e4e17e88-b255-42cd-b3e2-a48866298df5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7b558902-dd0a-4fe6-88ec-a4d6c5108f02	30000000-0000-0000-0000-000000000033	3ffcc179-ff24-45cd-a4bc-991d2f1287e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd882777-d7d3-49fe-a920-b56d698fbc27	30000000-0000-0000-0000-000000000033	e53437a4-e7ef-411d-8251-43f489f575a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
637e3874-f193-4b6d-ab13-c04eb18c9bf7	30000000-0000-0000-0000-000000000033	6bb3c7e5-28ce-47bd-ba7d-3370090cefd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ce81dc46-2714-4eac-89e9-fd22bd9e9c55	30000000-0000-0000-0000-000000000033	c195fc84-20e1-45a4-bf68-def616d0207f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
52feb643-7f2a-464e-aa98-f6679d4cb2fa	30000000-0000-0000-0000-000000000033	8ce54a11-1755-4f39-8ca7-04f83bd84265	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
51eddfa6-2569-4df7-ad9c-5d7972e32e49	30000000-0000-0000-0000-000000000033	9c5c817e-a04b-48eb-ae17-1e308c68a14d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de62c978-a349-455b-9edc-c5a9da2e549f	30000000-0000-0000-0000-000000000033	af4ad231-7cca-4d61-a235-17ad9894ad02	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
01a912d0-75f4-47a0-9b7e-9adba2908b20	30000000-0000-0000-0000-000000000033	95068381-4e19-4c10-b3c5-233e22b4f7d9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
17ac9b42-2fca-4be4-8895-8497500d3f4c	30000000-0000-0000-0000-000000000033	b2e04fe8-478c-4879-ade1-6dab6cfac790	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4ed90f84-3bcd-467c-982a-5ac74e62a3f4	30000000-0000-0000-0000-000000000033	4be69cb8-b634-4e2f-b9a4-e1e9ae6cd95a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
62066376-2a66-40a3-be13-dbae12fd3796	30000000-0000-0000-0000-000000000033	138d4d06-8ae9-45f6-8226-8b417572ea93	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a0f41658-ce9a-4f6a-b9d2-7aee93840ce4	30000000-0000-0000-0000-000000000033	1803b8b8-82f6-4b97-a5e4-b0ce437f365a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e251bfda-18fa-4efc-9a9f-dc08845bbe42	30000000-0000-0000-0000-000000000033	b4b2b075-c9e2-4074-ba96-ba9c7f3638a8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9b70c65e-32e7-47e2-a0db-b738a480b7fa	30000000-0000-0000-0000-000000000033	20ae9a9f-ee42-436a-934b-8516149729ae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ceca1bb1-b1bb-405e-b99e-29f7c6449dd0	30000000-0000-0000-0000-000000000033	34e14855-d5c4-4162-a644-10efa0132ff0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c22ecb50-61e1-4b6c-a2cc-8d3b243cf268	30000000-0000-0000-0000-000000000033	c1c94e78-140c-457b-bef5-9fd6df2a8753	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
14204b5a-1ed8-40ba-919f-4a4780069fc8	30000000-0000-0000-0000-000000000033	9b5c47dd-7f70-4e94-a581-b4306f5f862f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a86a7de6-cd95-4677-94fe-4517578edad1	30000000-0000-0000-0000-000000000033	d3909da0-aa9c-4868-937d-949f42252fd7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
67f8282b-6d4a-46bd-aca8-90f7baf28f49	30000000-0000-0000-0000-000000000033	adb8a4b8-3481-4cac-b773-2a5a3308771a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
70676370-f110-4c10-9620-591678e72a38	30000000-0000-0000-0000-000000000033	f2ef6483-83df-4025-b90d-eba8d8b175d1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0dd3702f-0e40-4211-a254-f42c07205e23	30000000-0000-0000-0000-000000000033	920c5bf6-b5bd-4f97-bb9e-7a0ee3e57694	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
519338c3-f2b8-4367-97aa-9f6f15d13453	30000000-0000-0000-0000-000000000033	f9d7ac36-ecc9-4d15-bf72-e1efa7922817	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1b3b2cad-72ab-499d-a68c-86dade968f67	30000000-0000-0000-0000-000000000033	90855f40-4011-4dff-a46c-381abe12274d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7ddf3a20-2935-44bc-a9b0-24613ab354ce	30000000-0000-0000-0000-000000000033	119fc8a9-492d-47ce-977a-8979c9599d26	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0d75ec4-163d-4e69-a18d-eea24d87fef9	30000000-0000-0000-0000-000000000033	46e3ba0b-a4a0-486e-8dfe-66c59ed542be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
493e228d-a8ce-4fbc-96aa-0721107602c8	30000000-0000-0000-0000-000000000033	34313ddb-d69e-4798-9ecb-9b76d08bc839	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4758f0c5-4266-48ea-a786-d45ffed6fc17	30000000-0000-0000-0000-000000000033	53c08293-db4f-47b8-a449-ffaff73dca6e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
05dd954c-1b47-4121-bf93-1625808ba800	30000000-0000-0000-0000-000000000033	de901f20-c347-4102-9647-d8e025c2e4bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f162cb8b-c348-4ee5-b9d9-dbf6645e21b2	30000000-0000-0000-0000-000000000033	85d45489-bdb7-4b98-858f-1b1a049379e3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eee34621-c227-4330-a31a-c42e5e457b19	30000000-0000-0000-0000-000000000033	251bdfe8-e55d-4a2c-b6e3-ec55ce134102	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee67e180-1cb6-4c0d-88c0-de9012004a4a	30000000-0000-0000-0000-000000000033	7c9dd17e-ad76-4fee-8847-d8d6b205ce57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1ef3842d-07a4-423a-a792-ead8e63e483e	30000000-0000-0000-0000-000000000033	28f7dbf7-1fbc-4805-b28a-0926d9ac3a9b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0baebb21-6f9d-4d70-9891-447833f9c1db	30000000-0000-0000-0000-000000000033	6f8dd6ff-de08-4ae2-8aa5-df69c410d678	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
20a883df-a21f-4449-b8c8-8df3bacf3735	30000000-0000-0000-0000-000000000033	258fae16-20fe-49d9-a5ff-a53efe6e1320	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cdae0c27-b6e2-48bb-a9da-b6289ca9b455	30000000-0000-0000-0000-000000000033	234a9613-4ebb-4c4d-9905-8a163a1597e8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c8ea2af2-9f5f-4589-9788-e02cd753cd1b	30000000-0000-0000-0000-000000000033	6c245f9f-c548-469c-9dca-6aaec5b19434	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5dbabeb0-0fc5-43f2-a7c1-cfd873309e5a	30000000-0000-0000-0000-000000000033	a2116e8f-ac8a-43b2-92bd-05d0cbe89ef0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0e3f49eb-0d12-4ba7-b75f-667dd55dadbd	30000000-0000-0000-0000-000000000033	5f7c6f67-7dd8-489b-b647-88c68792f34e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0adc0be3-d95d-46e4-baa0-0474564af4ca	30000000-0000-0000-0000-000000000033	6bb95167-2364-4716-bb61-edc96db90e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
56b84200-9191-4251-bb41-6d049fb17b8e	30000000-0000-0000-0000-000000000033	97b9c609-a6ad-44f3-8125-9c0487e130a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6248c165-c31a-484c-8c16-6a388bfd73fa	30000000-0000-0000-0000-000000000033	24b61867-da10-402e-aa82-926241060272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d7346208-c2a4-4b49-b11f-c9f514184b0a	30000000-0000-0000-0000-000000000033	f4553590-4fba-4702-bb4b-8db6d67171bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3d6130c2-dc44-497d-8994-05c49f46f4b5	30000000-0000-0000-0000-000000000033	2a98a290-8f2a-467c-85e5-8b656afd87a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1d6ca844-37dd-4904-af57-694031fb432c	30000000-0000-0000-0000-000000000033	2ec3bd3e-1088-49b3-b4ba-04dea087d54d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7b55258-5ad9-4a0a-a200-a3e81138ab16	30000000-0000-0000-0000-000000000033	99c73884-aa5b-4f56-b953-a00d96c2b83b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e624fc0-070d-4e92-94a1-7254a468dab3	30000000-0000-0000-0000-000000000033	ca6eafbe-c342-45a3-8fef-40ba38fd537c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
664182f0-b7a8-41f7-87df-50cd393116e9	30000000-0000-0000-0000-000000000033	2db619fb-2b25-4148-9ae0-8c3d2af4996c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a5ff2d3-4110-4596-9e52-67e54799cba7	30000000-0000-0000-0000-000000000033	d9235e38-3843-4046-aec2-9e913e1831cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
06ad32a1-05a5-421c-b4aa-21b7a8714677	30000000-0000-0000-0000-000000000033	4e6f4c7f-6cae-420c-9744-97c649dcda23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cbab765a-e7fc-42d3-8598-c9667f1cc977	30000000-0000-0000-0000-000000000033	08803c3d-9b76-46bd-9649-760146da03ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d85d4446-1c66-4eee-9e21-b49451bcfd16	30000000-0000-0000-0000-000000000033	474ccf83-322e-46d9-a515-5e9e84fc9140	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7dfd9fe3-a2b1-4a01-a431-03b22932fc0c	30000000-0000-0000-0000-000000000033	6c20cfe5-e445-492e-ba9a-6334288bceb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2a32049b-d8a2-4fdd-882f-1f05159644a7	30000000-0000-0000-0000-000000000033	03e9a9a6-60ef-467b-b7e0-ae9f781ad9ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6c53e71b-aab2-47c1-9459-1731c5f1e98e	30000000-0000-0000-0000-000000000033	3a196ebf-86b3-4d80-b83c-f2c8897767f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c605d14-9748-4385-9b9d-3725b9a777b6	30000000-0000-0000-0000-000000000033	3a1cf2b3-2b9a-4384-ae5d-5f417f019978	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4399b56a-ddff-4e0f-9807-a6ccfe029523	30000000-0000-0000-0000-000000000033	fb4b6aba-4790-4ce9-945c-5f6f1874518c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4c1133d-afdd-47e1-bd2f-2acaaed122a5	30000000-0000-0000-0000-000000000033	a067aa3a-26c2-4e1f-8828-22f50168f2c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dac04522-dddf-4f3d-8cbb-ab87410e0200	30000000-0000-0000-0000-000000000033	0afc5593-2baa-409a-a7ad-5bf85acff13e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bd5f61bd-d339-499f-9e12-85a3ec74a2b6	30000000-0000-0000-0000-000000000033	3a6de538-26cf-417b-8d86-088d6f81573c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec8f75e2-fb99-407e-b716-57330c94817b	30000000-0000-0000-0000-000000000033	02d1d341-7a91-4e9e-b0b1-0898544bc7be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a64e361a-efdd-4684-862c-db83d190a8d3	30000000-0000-0000-0000-000000000033	ba000ce1-4863-4d16-bf44-43bbcb021580	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50313d28-7d49-4fdd-b9f9-fc6d0d87940d	30000000-0000-0000-0000-000000000033	d259f00b-65df-46a1-bcce-71dfe151001f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50b2d2eb-2fb2-4443-a789-10f58f0f9acf	30000000-0000-0000-0000-000000000033	bedd6bce-33ff-4238-aebf-2dbe36b08e42	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
671ce11f-288d-4afe-b5b9-85a93448e901	30000000-0000-0000-0000-000000000033	295c4e3e-bf8e-4ccd-b574-14aaf193dded	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7e17bc30-7c69-4f54-9aa7-70662545cb7a	30000000-0000-0000-0000-000000000033	80d540ed-13a2-44e0-98b4-6260fc742d5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1d1b945-d158-4301-b329-ef3634e54d5f	30000000-0000-0000-0000-000000000033	4fae621f-7946-4f34-8bc7-221584dc08f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
691d882e-2cf7-4add-a58c-67998070ad98	30000000-0000-0000-0000-000000000033	5194c8d1-8638-4eb9-a8b4-b9dd2db366d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5efae78f-3a49-44ec-a906-1f2146b02e41	30000000-0000-0000-0000-000000000033	8756e7f9-db2e-4596-bc2b-2ee8319f7558	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
870e4897-5e2f-4f93-8404-d918c2a386f3	30000000-0000-0000-0000-000000000033	343314b0-2992-4232-99ad-2a03c7e41fb9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
687d22f9-4ce9-4842-a3d5-962a59746ccf	30000000-0000-0000-0000-000000000033	5de9fc4b-2cd8-4be0-ab83-3779d913771e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aaa5a376-6306-43a0-97f6-4c3be4bb459c	30000000-0000-0000-0000-000000000033	d3ce67fb-3f88-4d44-b7cd-92cb932824f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3b59f441-780d-4b02-b654-56d1f206f09e	30000000-0000-0000-0000-000000000033	3f8dce1e-841e-4640-9014-5901fc3e6f01	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ad1d056-c7f2-473f-8ff8-c6c5b3d487d0	30000000-0000-0000-0000-000000000033	ec2c1424-a3e5-457f-9ca9-4fb22bf8bc44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
768f82cd-66f0-4bfd-9fac-47a1380409aa	30000000-0000-0000-0000-000000000033	485b2453-9f21-42d5-9f78-fb949bc872cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1ced5f3-bd32-4340-980a-ca14e8ef3b0e	30000000-0000-0000-0000-000000000033	262694cc-b22c-435b-bc52-b444fca67950	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2a90048c-6962-4e97-956d-a947de8d9d51	30000000-0000-0000-0000-000000000033	04a59630-6ca9-4058-979c-2bfc3b4471f9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
db9ffcd1-4066-4d2d-b44c-106dc8586b70	30000000-0000-0000-0000-000000000033	8ce8e295-b850-449e-887e-7fd80655058e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c494b377-1cff-4076-97bc-653044f7d58a	30000000-0000-0000-0000-000000000033	922244c4-34b0-4e79-badf-b6e8bb8a3316	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7ef86052-ea1e-466e-b206-58d399a3f4ee	30000000-0000-0000-0000-000000000033	161037cb-d471-433f-8c1c-c19314a812ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cfbfa1d3-0841-4395-97ef-8b586ad86b5f	30000000-0000-0000-0000-000000000033	9a172dfa-faea-4f00-9128-26e157f56e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
81d14fdd-846a-427f-b1c4-017020e9ca12	30000000-0000-0000-0000-000000000033	bd1a5b81-9779-4890-b9b1-44c432675a47	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a0c4302-8886-4734-b729-8e00afcd3fe4	30000000-0000-0000-0000-000000000033	27379736-55af-4d05-b9ff-2b8ff67dfa84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a38073cc-15c4-43b0-997e-527c46c7d4bc	30000000-0000-0000-0000-000000000033	bcd101fa-37c8-4ba7-94c8-c511fa31b56c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7070f93c-311f-42dc-84f2-63899a281b0d	30000000-0000-0000-0000-000000000033	d074cf71-7e9d-48cf-87c7-07eb28e9e124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc3037f2-4abf-41dc-b553-c0e3be691df3	30000000-0000-0000-0000-000000000033	b1e8c126-2c03-46aa-900c-9794ea153d6c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8109c539-12ba-49ec-8c9e-878367f7b770	30000000-0000-0000-0000-000000000033	bcf7b7de-ce16-4342-93d8-58c5068beeaf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8b5a80a6-4326-44d8-b65a-c85a73f6ecb2	30000000-0000-0000-0000-000000000033	f5315472-ecff-4c38-bd94-51f971af0398	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
33cc0954-a94c-4c0d-afd2-da58dddf9501	30000000-0000-0000-0000-000000000033	bee811b4-ad9c-410f-8fe7-10aac5b6c27f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e053c6de-124b-4764-b083-2a2ee536145d	30000000-0000-0000-0000-000000000033	c005fd5b-06d8-40f9-8428-dfcec60cb279	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7dd8924-fd01-4143-808a-9ab6549f333a	30000000-0000-0000-0000-000000000033	8183fb8b-bed0-4721-86c6-23abc366fd28	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa69624f-c76a-413e-805a-f79e142b8585	30000000-0000-0000-0000-000000000033	82cab270-4fe2-4600-848f-baf8e1a34485	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e8b671b3-4dd3-4d4e-b8a1-f27066bb0c3e	30000000-0000-0000-0000-000000000033	d401b2ec-ba3d-46fb-b56d-e06f41683b0b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cf9e4e8f-f3b0-449c-a14b-438003fb02bb	30000000-0000-0000-0000-000000000033	cc793451-4f37-48fe-93df-b8ab20324a34	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b87f21f6-3ef4-46b7-b90e-9e6d50fb3692	30000000-0000-0000-0000-000000000033	3b2769c3-1576-4363-b248-1b87088226fb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3c1aab6e-d1da-4c75-b262-43449fad27e0	30000000-0000-0000-0000-000000000033	1dbd4c7d-fa41-4a29-af19-08de245b5340	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a2fde961-732b-4418-8fc6-c95c5b5f5e5a	30000000-0000-0000-0000-000000000033	fd4f04fe-a712-4cb7-9182-c88d40263918	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa01f7c9-039c-444e-bdd8-ed1acea5ca87	30000000-0000-0000-0000-000000000033	fe7993cc-a476-4fb0-b505-aabdc7e627f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bc9c3f39-6e24-4a2d-baf3-b15f8fa61ad8	30000000-0000-0000-0000-000000000033	c2dbe9ad-d0b7-4b09-9764-c3ecb3e6fa61	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f3f2b8fc-cfe1-47c1-b7cf-7140c31b1ca8	30000000-0000-0000-0000-000000000033	ee48c1f2-80b7-4c11-953d-cf4753e461bd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
08829257-2a63-4825-9ac3-24075480f213	30000000-0000-0000-0000-000000000033	5fbee42f-2267-4e03-a882-afaa6ebb4f76	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1bcbe6a-07f2-4e67-93a0-42f0b1fd692b	30000000-0000-0000-0000-000000000033	3e6a929f-2b28-4172-83d4-848ab739714c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
afce42b4-73e5-4275-8645-409bf2d2567f	30000000-0000-0000-0000-000000000033	d88b9031-3b98-4703-89c5-31cdffdc2ec9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c0fc66e3-6460-409b-9381-13fb26e231a2	30000000-0000-0000-0000-000000000033	27fb4d51-5e1a-43d8-8a7b-af9b561646cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d13584f4-8f52-4c64-85e2-d94074851206	30000000-0000-0000-0000-000000000033	9a85a7bd-a510-4c20-ab6c-a3adab937683	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a04e8151-0a26-47dc-aa4a-a7dc4707a671	30000000-0000-0000-0000-000000000033	da8c2758-f868-4a73-8cb1-855ec1fd5581	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ff9f76af-f7a8-4bff-8de4-cddd3e562fd1	30000000-0000-0000-0000-000000000033	8a9a82aa-c515-4a65-8ace-a2109199c688	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f40c445b-3c2f-4c4f-a146-5b3f7c7c55a2	30000000-0000-0000-0000-000000000033	dc0e8fd3-97e3-421b-9203-4ecc2b549b03	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
558dee12-63ab-4f13-b121-3ea9da3064a8	30000000-0000-0000-0000-000000000033	a7c2d145-094d-4a91-9608-ca2c6be4bc3d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1285751f-da53-4803-b31b-ba5a494a3100	30000000-0000-0000-0000-000000000033	47c36e1c-6a00-4ec1-988a-155e23d8d15c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd74fa01-ccc9-4ea8-b0b8-e46aced212f0	30000000-0000-0000-0000-000000000033	8ca4ed15-430d-43d9-a8fc-b66b5c63c640	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b309ad62-9c3d-4d46-b41e-1f248da50ef1	30000000-0000-0000-0000-000000000033	320d14f5-b1ca-4924-aa66-f8a0cc32b617	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
419ba591-1b3c-482d-9abb-c27eb3ed4448	30000000-0000-0000-0000-000000000033	01add805-8a8e-4b63-95ca-061ccbf48322	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bcc79a04-5388-430d-b216-8282cd0e1e70	30000000-0000-0000-0000-000000000033	8a7f128d-ca02-4840-b654-d545c92aaa2f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
669baf21-8fdb-4a9d-9fca-20551b086401	30000000-0000-0000-0000-000000000033	d28d6af1-7f66-43bd-a869-2d7d7bad33cb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
afb861c3-9f5c-44f5-8e75-5b64c24721a1	30000000-0000-0000-0000-000000000033	45a7ed8a-af67-4503-b50b-c3cc43674a2a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3760203f-328f-4959-b258-620f78a57c22	30000000-0000-0000-0000-000000000033	d1410e2d-684d-41e5-bef2-e7ecc945fc86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
01f012eb-aadc-4094-9709-6189cb407c99	30000000-0000-0000-0000-000000000033	ef5eb0b6-41fe-4335-8644-6105ee32f33b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
249f077f-5088-4c81-953f-77bb2ef06c29	30000000-0000-0000-0000-000000000033	5ee23e40-97ef-4b59-bc4a-84eb60968fde	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fed21dc8-1259-4e1f-b940-9e139150d942	30000000-0000-0000-0000-000000000033	c882f3ea-b797-4225-ac87-6d49da6ece5f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
32fa3672-d3ff-462f-83f8-6af5ca7d4957	30000000-0000-0000-0000-000000000033	e4e17e88-b255-42cd-b3e2-a48866298df5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7cf445a1-b194-4cb9-8d3f-dbded91d66de	30000000-0000-0000-0000-000000000023	3ffcc179-ff24-45cd-a4bc-991d2f1287e4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72dda133-bbf2-4f7d-a488-c2cac1482ba9	30000000-0000-0000-0000-000000000023	e53437a4-e7ef-411d-8251-43f489f575a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7235a04-b327-4629-b3c0-0998c2664386	30000000-0000-0000-0000-000000000023	6bb3c7e5-28ce-47bd-ba7d-3370090cefd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f9f533b5-57d3-4184-a8bd-cfd84d732d97	30000000-0000-0000-0000-000000000023	c195fc84-20e1-45a4-bf68-def616d0207f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2c3fc99a-f1e4-435f-b332-d281efe48e13	30000000-0000-0000-0000-000000000023	8ce54a11-1755-4f39-8ca7-04f83bd84265	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8c1557cc-d55b-48e1-a878-ad0ba7707c56	30000000-0000-0000-0000-000000000023	9c5c817e-a04b-48eb-ae17-1e308c68a14d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4ca490d-6cff-4883-9746-3ee09199d2f0	30000000-0000-0000-0000-000000000023	af4ad231-7cca-4d61-a235-17ad9894ad02	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50554156-bf5e-41d5-945e-b0f85738ec8e	30000000-0000-0000-0000-000000000023	95068381-4e19-4c10-b3c5-233e22b4f7d9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
98ab5dca-c087-4035-bccd-211e9e296caa	30000000-0000-0000-0000-000000000023	b2e04fe8-478c-4879-ade1-6dab6cfac790	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
76cfe24b-f3f8-4c81-ab8d-fe7a770c86fc	30000000-0000-0000-0000-000000000023	4be69cb8-b634-4e2f-b9a4-e1e9ae6cd95a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a6ad85aa-1a72-4127-a81c-cae3cc8b3821	30000000-0000-0000-0000-000000000023	138d4d06-8ae9-45f6-8226-8b417572ea93	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b9b9e35-7db6-485c-b03e-22d1f742e044	30000000-0000-0000-0000-000000000023	1803b8b8-82f6-4b97-a5e4-b0ce437f365a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4f7a5498-5bdd-4466-9c73-af73da33eb4d	30000000-0000-0000-0000-000000000023	b4b2b075-c9e2-4074-ba96-ba9c7f3638a8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2160f29b-4c81-4ee4-8ee1-5cd42653b861	30000000-0000-0000-0000-000000000023	20ae9a9f-ee42-436a-934b-8516149729ae	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9ca57ff0-2748-441b-90eb-e841061f33e2	30000000-0000-0000-0000-000000000023	34e14855-d5c4-4162-a644-10efa0132ff0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b0df2847-e646-497a-b965-a6d5cfb4cf89	30000000-0000-0000-0000-000000000023	c1c94e78-140c-457b-bef5-9fd6df2a8753	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e0cfa5c2-e40c-4081-93c3-e51f469692c2	30000000-0000-0000-0000-000000000023	9b5c47dd-7f70-4e94-a581-b4306f5f862f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
516bb42a-cd0d-4bc0-aaab-16a6364d2ad3	30000000-0000-0000-0000-000000000023	d3909da0-aa9c-4868-937d-949f42252fd7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
820e340e-5d7d-4c29-acce-d1b89ee4416d	30000000-0000-0000-0000-000000000023	adb8a4b8-3481-4cac-b773-2a5a3308771a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b95aa7d-7a27-437a-ad35-557c9d879431	30000000-0000-0000-0000-000000000023	f2ef6483-83df-4025-b90d-eba8d8b175d1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c549b8b3-c9e7-49e7-ac4d-e1a03b1ab1aa	30000000-0000-0000-0000-000000000023	920c5bf6-b5bd-4f97-bb9e-7a0ee3e57694	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
faa4e368-d5d2-42d4-b64a-0b672c638270	30000000-0000-0000-0000-000000000023	f9d7ac36-ecc9-4d15-bf72-e1efa7922817	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bbead5b1-1b1a-4b9f-b405-1aa9116b1a69	30000000-0000-0000-0000-000000000023	90855f40-4011-4dff-a46c-381abe12274d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d32706c1-5ceb-44b2-91b4-604b47708a96	30000000-0000-0000-0000-000000000023	119fc8a9-492d-47ce-977a-8979c9599d26	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
233d9acb-1b2b-47f2-95ef-d9891f0209cc	30000000-0000-0000-0000-000000000023	46e3ba0b-a4a0-486e-8dfe-66c59ed542be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dbae65c1-7065-4d94-8206-bf1c76d9f12f	30000000-0000-0000-0000-000000000023	34313ddb-d69e-4798-9ecb-9b76d08bc839	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
000b3162-c556-4222-bd75-2e3050b3c1bf	30000000-0000-0000-0000-000000000023	53c08293-db4f-47b8-a449-ffaff73dca6e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ac124dd5-0925-4267-aa5f-f941c41d4a0b	30000000-0000-0000-0000-000000000023	de901f20-c347-4102-9647-d8e025c2e4bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
895f7b9f-10af-431c-8e83-d73a806bf5b3	30000000-0000-0000-0000-000000000023	85d45489-bdb7-4b98-858f-1b1a049379e3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
037d1136-9458-4001-a5fb-f529c2d75496	30000000-0000-0000-0000-000000000023	251bdfe8-e55d-4a2c-b6e3-ec55ce134102	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c5a08a58-3721-44ab-bc53-455973ddead1	30000000-0000-0000-0000-000000000023	7c9dd17e-ad76-4fee-8847-d8d6b205ce57	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b1f7ca27-0564-4a1c-97ff-8a67f7685791	30000000-0000-0000-0000-000000000023	28f7dbf7-1fbc-4805-b28a-0926d9ac3a9b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0a9fa295-b142-4e82-a85e-63d093d8e0a3	30000000-0000-0000-0000-000000000023	6f8dd6ff-de08-4ae2-8aa5-df69c410d678	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6fc38eca-da63-47c0-a634-2a0f5201fb11	30000000-0000-0000-0000-000000000023	258fae16-20fe-49d9-a5ff-a53efe6e1320	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e3fea066-5ba0-4f34-8b48-3366921d41d9	30000000-0000-0000-0000-000000000023	234a9613-4ebb-4c4d-9905-8a163a1597e8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b3fa9322-62b4-46f9-b1fc-e66eab3f9a59	30000000-0000-0000-0000-000000000023	6c245f9f-c548-469c-9dca-6aaec5b19434	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
320cf769-1a17-46b6-9997-d33ac35b4e02	30000000-0000-0000-0000-000000000023	a2116e8f-ac8a-43b2-92bd-05d0cbe89ef0	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
662c96bb-f04c-45fa-821d-7b38b4748366	30000000-0000-0000-0000-000000000023	5f7c6f67-7dd8-489b-b647-88c68792f34e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dbdd369f-4d93-4268-a825-54257e6c6b64	30000000-0000-0000-0000-000000000023	6bb95167-2364-4716-bb61-edc96db90e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e117acc-d957-46e6-b2b5-46c92e89c5dc	30000000-0000-0000-0000-000000000023	97b9c609-a6ad-44f3-8125-9c0487e130a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
baa0033c-5c35-4e45-b5de-c961cd7869a3	30000000-0000-0000-0000-000000000023	24b61867-da10-402e-aa82-926241060272	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0a860222-7f02-4c19-bc30-5d36ddc4d1c8	30000000-0000-0000-0000-000000000023	f4553590-4fba-4702-bb4b-8db6d67171bf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
51fff21f-150e-4ec7-8a19-6e7912a9a6e1	30000000-0000-0000-0000-000000000023	2a98a290-8f2a-467c-85e5-8b656afd87a9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f508fc33-811f-40b8-99db-acdc087951a7	30000000-0000-0000-0000-000000000023	2ec3bd3e-1088-49b3-b4ba-04dea087d54d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e4605711-69a8-415a-b914-b70a0e39c7bd	30000000-0000-0000-0000-000000000023	99c73884-aa5b-4f56-b953-a00d96c2b83b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4c9afe0a-65a1-461e-b2d0-f341324f174e	30000000-0000-0000-0000-000000000023	ca6eafbe-c342-45a3-8fef-40ba38fd537c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
216310d6-bec0-4f46-871e-2ab61d7dee59	30000000-0000-0000-0000-000000000023	2db619fb-2b25-4148-9ae0-8c3d2af4996c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fcb5a392-9c03-4833-a13f-07f636be3bef	30000000-0000-0000-0000-000000000023	d9235e38-3843-4046-aec2-9e913e1831cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d9fbcf37-ad32-4d9b-bc99-98c02825ea6f	30000000-0000-0000-0000-000000000023	4e6f4c7f-6cae-420c-9744-97c649dcda23	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f4c7afa-dd97-43cd-92f9-bff7bb6c3f91	30000000-0000-0000-0000-000000000023	08803c3d-9b76-46bd-9649-760146da03ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
76e686b1-8a00-4021-ab1e-de3632bd0e00	30000000-0000-0000-0000-000000000023	474ccf83-322e-46d9-a515-5e9e84fc9140	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7900c625-e969-4c6e-b5d9-6dbd28e863c5	30000000-0000-0000-0000-000000000023	6c20cfe5-e445-492e-ba9a-6334288bceb2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
692a9cee-317f-4a11-aff0-bc9a9bd6de9d	30000000-0000-0000-0000-000000000023	03e9a9a6-60ef-467b-b7e0-ae9f781ad9ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a9a30a37-ced5-49ee-a6d5-cd18117d4bd8	30000000-0000-0000-0000-000000000023	3a196ebf-86b3-4d80-b83c-f2c8897767f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e637ea4d-495b-4e27-8d39-761b3295d53f	30000000-0000-0000-0000-000000000023	3a1cf2b3-2b9a-4384-ae5d-5f417f019978	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
12a40d9a-eafe-49fc-b90b-a1fe4603e67a	30000000-0000-0000-0000-000000000023	fb4b6aba-4790-4ce9-945c-5f6f1874518c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
32a1cef5-c278-4ba3-b87b-529c8b3a0423	30000000-0000-0000-0000-000000000023	a067aa3a-26c2-4e1f-8828-22f50168f2c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c6eaa724-cb82-4898-8c99-8ce77e2a7aad	30000000-0000-0000-0000-000000000023	0afc5593-2baa-409a-a7ad-5bf85acff13e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0a3eee9e-e94d-4324-b04b-9bf80461f1b3	30000000-0000-0000-0000-000000000023	3a6de538-26cf-417b-8d86-088d6f81573c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
942dfeda-8111-45e9-9a8a-2f5b91554f7f	30000000-0000-0000-0000-000000000023	02d1d341-7a91-4e9e-b0b1-0898544bc7be	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d723fd7b-df31-46ef-aa46-eceeb4b1e997	30000000-0000-0000-0000-000000000023	ba000ce1-4863-4d16-bf44-43bbcb021580	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4f8998b8-d328-4446-b57d-c1125be949e9	30000000-0000-0000-0000-000000000023	d259f00b-65df-46a1-bcce-71dfe151001f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50379054-a003-4d25-9366-5f0c92d90509	30000000-0000-0000-0000-000000000023	bedd6bce-33ff-4238-aebf-2dbe36b08e42	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7a333198-333c-4d27-9be1-d17c9563c27f	30000000-0000-0000-0000-000000000023	295c4e3e-bf8e-4ccd-b574-14aaf193dded	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4d44218b-2032-4746-b8e6-85b60afc0255	30000000-0000-0000-0000-000000000023	80d540ed-13a2-44e0-98b4-6260fc742d5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
15826a27-2253-4258-91d6-ebd835986357	30000000-0000-0000-0000-000000000023	4fae621f-7946-4f34-8bc7-221584dc08f1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
766d785a-da1e-494b-9987-733cd02feba2	30000000-0000-0000-0000-000000000023	5194c8d1-8638-4eb9-a8b4-b9dd2db366d8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
96542a09-c834-497a-8742-cafb88d60097	30000000-0000-0000-0000-000000000023	8756e7f9-db2e-4596-bc2b-2ee8319f7558	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc20c103-e7be-4be4-a8a7-64bc8afb27b3	30000000-0000-0000-0000-000000000023	343314b0-2992-4232-99ad-2a03c7e41fb9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1f376ce-2b70-440a-aad6-8d18e304b044	30000000-0000-0000-0000-000000000023	5de9fc4b-2cd8-4be0-ab83-3779d913771e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
18043cd8-e67d-49f8-a35f-5af6ea7678cf	30000000-0000-0000-0000-000000000023	d3ce67fb-3f88-4d44-b7cd-92cb932824f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4b17c966-4d26-43b3-9a61-bd965911c51a	30000000-0000-0000-0000-000000000023	3f8dce1e-841e-4640-9014-5901fc3e6f01	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
52f1d590-e641-4425-883d-b319fc761e49	30000000-0000-0000-0000-000000000023	ec2c1424-a3e5-457f-9ca9-4fb22bf8bc44	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f79218d6-e8f9-41aa-8726-e573565c296e	30000000-0000-0000-0000-000000000023	485b2453-9f21-42d5-9f78-fb949bc872cf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
22b511e2-1b9e-43b0-9add-09f64d44fdac	30000000-0000-0000-0000-000000000023	262694cc-b22c-435b-bc52-b444fca67950	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ed78ef81-1841-413f-86af-540d1dd18341	30000000-0000-0000-0000-000000000023	04a59630-6ca9-4058-979c-2bfc3b4471f9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0e7bd756-38da-4592-808d-fa0ebeeb1f7c	30000000-0000-0000-0000-000000000023	8ce8e295-b850-449e-887e-7fd80655058e	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
43f746d3-16b6-4910-a10d-d3ecc727b1ba	30000000-0000-0000-0000-000000000023	922244c4-34b0-4e79-badf-b6e8bb8a3316	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
312611c9-e299-489b-8f1d-183bdb66f928	30000000-0000-0000-0000-000000000023	161037cb-d471-433f-8c1c-c19314a812ef	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ec1bae2b-f43c-40a3-bc10-80555188f495	30000000-0000-0000-0000-000000000023	9a172dfa-faea-4f00-9128-26e157f56e07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
24a73f4f-ec97-417c-a238-4b80d450c235	30000000-0000-0000-0000-000000000023	bd1a5b81-9779-4890-b9b1-44c432675a47	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
71e0c49b-198c-4977-b01d-8cfcd1657e9f	30000000-0000-0000-0000-000000000023	27379736-55af-4d05-b9ff-2b8ff67dfa84	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
47a93032-09f6-4d94-8e9b-0d38e8c60e97	30000000-0000-0000-0000-000000000023	bcd101fa-37c8-4ba7-94c8-c511fa31b56c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eab0f504-16ad-4491-9da9-6d7a9c68c172	30000000-0000-0000-0000-000000000023	d074cf71-7e9d-48cf-87c7-07eb28e9e124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
05767992-9046-4712-aef6-d74a210c58db	30000000-0000-0000-0000-000000000023	b1e8c126-2c03-46aa-900c-9794ea153d6c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7a03b49-99c8-4993-af0f-9653fcd57945	30000000-0000-0000-0000-000000000023	bcf7b7de-ce16-4342-93d8-58c5068beeaf	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
68966c0b-4e82-4c76-a605-6190d127c908	30000000-0000-0000-0000-000000000023	f5315472-ecff-4c38-bd94-51f971af0398	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
05ae67ed-a742-406f-9115-e8ff686722e8	30000000-0000-0000-0000-000000000023	bee811b4-ad9c-410f-8fe7-10aac5b6c27f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9bfcc270-cb3d-4d9f-b1a5-ed65ccfeaa67	30000000-0000-0000-0000-000000000023	c005fd5b-06d8-40f9-8428-dfcec60cb279	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f3d323e4-3b36-4cf6-ad99-7c8f8b341d9a	30000000-0000-0000-0000-000000000023	8183fb8b-bed0-4721-86c6-23abc366fd28	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9a199059-cd89-4e3f-a832-2d62fe6ccd65	30000000-0000-0000-0000-000000000023	82cab270-4fe2-4600-848f-baf8e1a34485	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7e29620-4088-49e4-9c8c-e492eec0cc1e	30000000-0000-0000-0000-000000000023	d401b2ec-ba3d-46fb-b56d-e06f41683b0b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4d1c0d90-48f2-4c95-99ca-5b86d6967f51	30000000-0000-0000-0000-000000000023	cc793451-4f37-48fe-93df-b8ab20324a34	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e1e5c04b-2cd2-4efb-a7fb-03dd65b84c53	30000000-0000-0000-0000-000000000023	3b2769c3-1576-4363-b248-1b87088226fb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f926d327-8e94-443e-9c55-45caad9f8a01	30000000-0000-0000-0000-000000000023	1dbd4c7d-fa41-4a29-af19-08de245b5340	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
136cc2d7-5abc-4ddf-a81e-b37c8dc05149	30000000-0000-0000-0000-000000000023	fd4f04fe-a712-4cb7-9182-c88d40263918	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3b1be658-bb81-486c-992b-81cf549df3b0	30000000-0000-0000-0000-000000000023	fe7993cc-a476-4fb0-b505-aabdc7e627f8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0248c2da-e67b-420b-95d2-656dbabb9128	30000000-0000-0000-0000-000000000023	c2dbe9ad-d0b7-4b09-9764-c3ecb3e6fa61	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fd7d7170-51f3-403e-af42-854998cfec36	30000000-0000-0000-0000-000000000023	ee48c1f2-80b7-4c11-953d-cf4753e461bd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
26bc861e-7f2e-482c-b221-d2ff38d7200e	30000000-0000-0000-0000-000000000023	5fbee42f-2267-4e03-a882-afaa6ebb4f76	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0a47b9c1-656e-49aa-9c43-2a1437bebefb	30000000-0000-0000-0000-000000000023	3e6a929f-2b28-4172-83d4-848ab739714c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b6477aa7-0614-44c6-973a-21b5114749c5	30000000-0000-0000-0000-000000000023	d88b9031-3b98-4703-89c5-31cdffdc2ec9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e71be6f7-10bd-4427-9503-a487519ee860	30000000-0000-0000-0000-000000000023	27fb4d51-5e1a-43d8-8a7b-af9b561646cd	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1320aeab-35b0-4270-855e-69da81b938a8	30000000-0000-0000-0000-000000000023	9a85a7bd-a510-4c20-ab6c-a3adab937683	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
74de6b84-f9ef-43dc-8f8a-c53d877cffad	30000000-0000-0000-0000-000000000023	da8c2758-f868-4a73-8cb1-855ec1fd5581	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4ba091e-a49c-4814-aeac-c2e603f24153	30000000-0000-0000-0000-000000000023	8a9a82aa-c515-4a65-8ace-a2109199c688	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b81f975c-d2cc-4065-b3a5-b74530de8f4d	30000000-0000-0000-0000-000000000023	dc0e8fd3-97e3-421b-9203-4ecc2b549b03	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1d0704c-de47-4140-9b5c-e6ea85637ee7	30000000-0000-0000-0000-000000000023	a7c2d145-094d-4a91-9608-ca2c6be4bc3d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
532c5ba8-4e7a-4856-9c67-da3b3ee49634	30000000-0000-0000-0000-000000000023	47c36e1c-6a00-4ec1-988a-155e23d8d15c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
52d6cda8-6ab8-490c-a816-6d286635c8a9	30000000-0000-0000-0000-000000000023	8ca4ed15-430d-43d9-a8fc-b66b5c63c640	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
78433713-40b7-4d8c-8791-2d099ff8a18d	30000000-0000-0000-0000-000000000023	320d14f5-b1ca-4924-aa66-f8a0cc32b617	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7392b15a-bbc2-4ff5-948f-49c05c00c2e2	30000000-0000-0000-0000-000000000023	01add805-8a8e-4b63-95ca-061ccbf48322	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8c1098cc-7965-453e-bea1-791e3bc86edc	30000000-0000-0000-0000-000000000023	8a7f128d-ca02-4840-b654-d545c92aaa2f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
542deaf7-80f8-4fd4-a202-f13f35e3ce16	30000000-0000-0000-0000-000000000023	d28d6af1-7f66-43bd-a869-2d7d7bad33cb	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d7422011-d65d-43ef-ac73-50254b7cfee8	30000000-0000-0000-0000-000000000023	45a7ed8a-af67-4503-b50b-c3cc43674a2a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aaff54e8-1846-4a12-9d91-9f212b226ad8	30000000-0000-0000-0000-000000000023	d1410e2d-684d-41e5-bef2-e7ecc945fc86	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
41d73bae-213f-4b88-a473-48d626d71c71	30000000-0000-0000-0000-000000000023	ef5eb0b6-41fe-4335-8644-6105ee32f33b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e28fad11-650b-492c-b0e8-5c296738e4a2	30000000-0000-0000-0000-000000000023	5ee23e40-97ef-4b59-bc4a-84eb60968fde	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
092e082a-76b6-489e-91c7-406c5c9c4ea5	30000000-0000-0000-0000-000000000023	c882f3ea-b797-4225-ac87-6d49da6ece5f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1bbd9d71-97ff-41ef-89c0-10a312018c3d	30000000-0000-0000-0000-000000000023	e4e17e88-b255-42cd-b3e2-a48866298df5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
823fc597-edae-40bf-a28e-25523f4b448e	30000000-0000-0000-0000-000000000041	1dfd3eff-be13-4f70-8c7a-cd1af27c8037	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c50f5ae9-023e-49aa-8d06-32a9695a27a4	30000000-0000-0000-0000-000000000041	ff67c8a1-76aa-4687-a007-7003f76fd144	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
35aef029-88d0-4663-8cf1-ab7dad71601b	30000000-0000-0000-0000-000000000041	6b733dab-8a0e-4f6d-9ba0-e0bae6a6553d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72dc9338-0d11-4a6b-89a1-e7cf533e18e6	30000000-0000-0000-0000-000000000041	fdea5024-311e-40dc-88e6-8bccbc8ae6af	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
03db5d7c-9c28-48e0-a4fb-8efd2c4af56a	30000000-0000-0000-0000-000000000041	90927dc1-64f8-41b7-b877-7211298092c4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
723a95ea-a682-4ec4-becd-1540f2036e37	30000000-0000-0000-0000-000000000041	4606b3d2-030c-4810-805c-379d148240a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
999d64a1-0273-45da-8a03-837dea61b40b	30000000-0000-0000-0000-000000000041	38a850ea-80b6-4fe9-b888-1ac37a8ac5db	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
63e20a46-703c-4675-9aff-64300acf1e1c	30000000-0000-0000-0000-000000000041	b26e89d5-1001-438d-adc0-d7a97b86305c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f6fd144b-d446-4206-9e36-c292b20068ad	30000000-0000-0000-0000-000000000041	ac83c6cf-3220-406f-99a6-92dd9f648514	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ce09b8a6-58ce-4ab2-8cd4-e490da5d024d	30000000-0000-0000-0000-000000000041	0b83b662-b65f-44e9-9eba-64538e665a5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3356d72e-de15-4266-a19a-cf01c44def59	30000000-0000-0000-0000-000000000041	50808d4f-7933-49d2-9e83-ed524328a8c2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
942c8db1-9b09-41ff-ac13-572fbc10d066	30000000-0000-0000-0000-000000000041	7ca350f1-7ac3-4474-9470-a277dffc47ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3f1cbf50-72f3-4555-8165-70a555caabe0	30000000-0000-0000-0000-000000000041	e6cd84fc-4a57-4cc5-9394-50e22d01c959	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8eb3acca-3d2c-493f-878f-f6f9de054360	30000000-0000-0000-0000-000000000041	2aac81c1-727c-4245-ad00-10892e43045d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee63ec36-57e4-4b6c-a06e-284adb9ba287	30000000-0000-0000-0000-000000000041	5d7f4915-a05b-467b-9ac2-fe71738ab66c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ced7c1d-258c-454e-9966-03b7a3311bb8	30000000-0000-0000-0000-000000000041	8f195f1f-b117-4619-b969-bb1dcd51be5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b5fbfc29-eef1-43ac-b0e7-f92d43f35333	30000000-0000-0000-0000-000000000041	fdfa1ae4-257d-489e-94e0-0ebbed596df7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6515a4e5-2cc6-4f6a-9c55-4b2aafbd5cde	30000000-0000-0000-0000-000000000041	84440902-fb3f-43e9-a2c6-a49745ff0eff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e375cc4f-b40a-43d1-9097-28420ccac5fb	30000000-0000-0000-0000-000000000041	7d809d2a-b4b9-4982-bc74-d26958953cb1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3584dd85-7b86-44d9-835c-ab832a5ecd06	30000000-0000-0000-0000-000000000041	1e6e632b-58bf-475f-8b13-9d4ea841543b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
553ec548-549c-4b0f-88da-6b88cfe0313a	30000000-0000-0000-0000-000000000041	50d875cc-0766-42de-aa79-8cc49d22bc77	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b2bc0d1f-a594-4715-a427-f08f3f97fbbc	30000000-0000-0000-0000-000000000041	80b00bee-9a22-4ffd-82ca-36f903f2d6c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c260b0a8-4145-47ba-babf-db1c8f39c79e	30000000-0000-0000-0000-000000000041	f58d2ce1-544f-43ac-9286-fb85253f3973	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8b101407-b7f8-4342-8e1b-85ae09c1ce38	30000000-0000-0000-0000-000000000041	daea3f3d-fefe-49b9-94a4-87892f0b95f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1217bb2a-8f5f-4f72-846b-7286a5f32517	30000000-0000-0000-0000-000000000041	ef9d1cff-2aac-4fd5-a6a0-62b13d074cd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6c917881-dbac-433a-814c-08dc5bc7bc98	30000000-0000-0000-0000-000000000041	f7844d48-1909-4ef5-baea-a7adcc3286a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
418c1ae2-6930-491c-8250-9b4400439b97	30000000-0000-0000-0000-000000000041	f733b8eb-eabf-4ba8-ac4e-fa1f907dffa1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
744412ae-c7cd-497e-a584-0c6a90f3e03b	30000000-0000-0000-0000-000000000041	e21ee367-dacf-4f9e-987c-4a81de5abd07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fd88a95d-fbd1-4d39-95fd-3464c32dc164	30000000-0000-0000-0000-000000000041	5e0abf01-9dd4-4284-82ac-ac8b3c865739	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3351607a-efa6-49c9-937f-9bb66e210832	30000000-0000-0000-0000-000000000041	a338ba85-97d4-4adb-8c31-584846a04bbe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
386d5271-5591-4b10-ae87-cb0f0699e407	30000000-0000-0000-0000-000000000041	302e3d9a-4da7-4805-91ab-c919ba836b5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b2c0cb7d-3ebf-4d36-9f9d-47f078d35f3f	30000000-0000-0000-0000-000000000041	be0f8965-792f-4475-bde7-aca5be60dc5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fbfaf632-699e-4625-aaaf-c444bd161dd8	30000000-0000-0000-0000-000000000041	5537f669-2960-49e6-bd0a-58cec5f5c438	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc1ac122-1b96-4174-be61-c1b593037398	30000000-0000-0000-0000-000000000041	b7cce18d-0050-4469-b382-2b497a07f17a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
42c3ab57-bdf5-4dac-be6c-018d09a20e04	30000000-0000-0000-0000-000000000041	d90635c8-184d-41f6-b36f-e14f3c4482e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80e009aa-e853-406c-b3da-2d4cc2a536c9	30000000-0000-0000-0000-000000000041	bef2652d-b676-4107-99ed-890b6ba4dbd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a781e958-2dd5-43b9-b813-a0c97b4613a8	30000000-0000-0000-0000-000000000041	58640232-ffb2-4951-bdbb-0a20c44a1153	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
55d81353-beae-4bce-9731-3b02f3de064d	30000000-0000-0000-0000-000000000041	d8b19a79-2098-4933-b80c-99d96fed6200	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de92b7de-cf37-4039-8284-85aa7f53eacc	30000000-0000-0000-0000-000000000041	4148ca13-91ce-4603-b583-224c2db140b2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6c5d724b-5c9c-451b-be9d-dac84038c298	30000000-0000-0000-0000-000000000041	aca2624a-d8b6-4ad5-b04e-d99b776d237f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d1901a86-b7c6-4f06-aca6-a47f94eaf7de	30000000-0000-0000-0000-000000000041	47ea2e78-da0f-4c4d-8604-686734c1cdc9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5c495480-6739-48ee-932a-a81f2063fddc	30000000-0000-0000-0000-000000000041	9c1137c8-afae-4589-8699-e9b548f58960	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4e09139d-098d-4622-a18d-62b2415fe72b	30000000-0000-0000-0000-000000000041	195b701b-a3f6-4c34-ab79-6fb600d7f845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8af56216-7c3f-4a93-83be-9915603b03a1	30000000-0000-0000-0000-000000000041	7d1b0fbd-c91c-40bb-9fb7-8ac0ac3bc22d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b4da7f5b-02e4-4232-adaf-6c7dcb49399c	30000000-0000-0000-0000-000000000041	92256e03-b3af-4554-aaec-1c3c234481e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9b446be0-f919-424e-acb2-42dd6f1a3f01	30000000-0000-0000-0000-000000000041	4b1a0e53-39be-4a85-bc03-35bc6fd74449	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b6ac1678-ee70-4fb6-803e-25181b8f12d5	30000000-0000-0000-0000-000000000041	5d6efb90-cc5b-4dfa-9a1a-3119287d79b4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dcd70796-8ca6-4cd3-b4b7-21a11cd19e74	30000000-0000-0000-0000-000000000041	66e70aae-bd49-4f1e-80a9-081c5c55a845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dd81db37-4255-4115-9069-903253a1a9f8	30000000-0000-0000-0000-000000000041	5a53418c-777a-4cf5-be1a-9a31979f37ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
55a0593c-d5ba-4bbb-9eb3-be90a9b995f7	30000000-0000-0000-0000-000000000041	782c1d4b-3534-45af-8d88-b0e70f1e0c10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3dad318e-c7a6-4ca2-8117-13f12b31727b	30000000-0000-0000-0000-000000000041	02ae9f7c-5022-4b93-8c06-3d72ce00e69d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
df3b8e8e-25a6-4023-a02a-857443334971	30000000-0000-0000-0000-000000000041	31f9da8d-d722-435c-8a74-a3f017d06124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5ca200a2-001e-4fb0-8506-c5a1aa5af416	30000000-0000-0000-0000-000000000041	b82c6b1f-bec5-44a5-a6d7-ec7dd623d291	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b38b71cc-50d8-45c1-ad52-d75ca332b9f2	30000000-0000-0000-0000-000000000041	218cb2fb-1ae0-47ac-b1c1-edf425174fd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f7badbf-8120-42d4-9308-1a0fa481290f	30000000-0000-0000-0000-000000000041	2d607755-dcf2-440e-9c15-66b7dd65ceea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8b76a604-d9a3-4d12-b1b0-b972f3961e2c	30000000-0000-0000-0000-000000000041	92a35c95-ff26-442e-a13b-3f22818c1229	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
60f4274a-5496-4d36-80a4-feb6865e39f9	30000000-0000-0000-0000-000000000041	a18a55ae-a517-462e-ae7e-e5ace2cea465	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5b55f085-6725-44e5-87c3-8458bb4505a8	30000000-0000-0000-0000-000000000041	70b14609-966e-4554-b7ea-55752a7c3868	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
adb449ca-55d3-4961-b6fd-2336140ba4e1	30000000-0000-0000-0000-000000000041	18123067-11a2-4dfe-bb7c-b351f5f0c624	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
06a367b7-c23f-452c-9f3b-c3cef5c7b0a8	30000000-0000-0000-0000-000000000041	e360eb45-6c93-4e40-a24a-f86ab50cb39f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
16b091c3-9f0e-4211-a5dc-e18b8c94689c	30000000-0000-0000-0000-000000000031	1dfd3eff-be13-4f70-8c7a-cd1af27c8037	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
354f8dd4-e807-45ed-b6d1-02884ddd8399	30000000-0000-0000-0000-000000000031	ff67c8a1-76aa-4687-a007-7003f76fd144	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
769c57bd-fdd4-4f1a-89fc-baaaaef687d2	30000000-0000-0000-0000-000000000031	6b733dab-8a0e-4f6d-9ba0-e0bae6a6553d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9e93e57a-678b-42fc-9267-c6efe94d14b3	30000000-0000-0000-0000-000000000031	fdea5024-311e-40dc-88e6-8bccbc8ae6af	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
de98f7a0-5d98-43aa-833b-90c17299f1b0	30000000-0000-0000-0000-000000000031	90927dc1-64f8-41b7-b877-7211298092c4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cf846f84-5a24-475e-ac3a-2c9731dfb7b9	30000000-0000-0000-0000-000000000031	4606b3d2-030c-4810-805c-379d148240a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
23121380-7515-4ffb-a303-19c8ff68b270	30000000-0000-0000-0000-000000000031	38a850ea-80b6-4fe9-b888-1ac37a8ac5db	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0cf6ee19-8bf8-4962-9f62-6996905c9f80	30000000-0000-0000-0000-000000000031	b26e89d5-1001-438d-adc0-d7a97b86305c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8850f62e-c4ca-4e29-9204-f83e5f144310	30000000-0000-0000-0000-000000000031	ac83c6cf-3220-406f-99a6-92dd9f648514	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
396750a6-a84b-479d-8ed3-ccda17b01bd0	30000000-0000-0000-0000-000000000031	0b83b662-b65f-44e9-9eba-64538e665a5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8f9e3fdc-409c-42ce-ba34-f14853e11461	30000000-0000-0000-0000-000000000031	50808d4f-7933-49d2-9e83-ed524328a8c2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8ea7be27-1f81-4e95-8e0d-b64f75d84b25	30000000-0000-0000-0000-000000000031	7ca350f1-7ac3-4474-9470-a277dffc47ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
097b48c1-c3a4-40f5-b8b6-5074ed5c50ce	30000000-0000-0000-0000-000000000031	e6cd84fc-4a57-4cc5-9394-50e22d01c959	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4384bc48-ffc9-4e60-8a85-910767568586	30000000-0000-0000-0000-000000000031	2aac81c1-727c-4245-ad00-10892e43045d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6487c005-6326-4390-90e3-fc3ff1f05ceb	30000000-0000-0000-0000-000000000031	5d7f4915-a05b-467b-9ac2-fe71738ab66c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8b9f865c-33d7-4b8b-ba20-aec96718b015	30000000-0000-0000-0000-000000000031	8f195f1f-b117-4619-b969-bb1dcd51be5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9f330d71-9f82-4725-b640-d526a5f00822	30000000-0000-0000-0000-000000000031	fdfa1ae4-257d-489e-94e0-0ebbed596df7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ccb6dbee-028b-4be1-ae69-78731073db19	30000000-0000-0000-0000-000000000031	84440902-fb3f-43e9-a2c6-a49745ff0eff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5d834f7a-35d8-414f-a7ac-fd23c26aa49e	30000000-0000-0000-0000-000000000031	7d809d2a-b4b9-4982-bc74-d26958953cb1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
69815094-5b57-40c0-a384-59635561691f	30000000-0000-0000-0000-000000000031	1e6e632b-58bf-475f-8b13-9d4ea841543b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
251664db-941f-4e59-a6b0-ad715cb14ad3	30000000-0000-0000-0000-000000000031	50d875cc-0766-42de-aa79-8cc49d22bc77	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f180e0ff-0eed-4e3d-b673-0603bd429368	30000000-0000-0000-0000-000000000031	80b00bee-9a22-4ffd-82ca-36f903f2d6c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c20a4f92-d441-48fe-ada8-1c1c0e7ee3f8	30000000-0000-0000-0000-000000000031	f58d2ce1-544f-43ac-9286-fb85253f3973	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
323374e8-2fa3-453a-a8cd-e1d4d2ed4766	30000000-0000-0000-0000-000000000031	daea3f3d-fefe-49b9-94a4-87892f0b95f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
862e48e8-bdb5-4328-867c-6776eeb789da	30000000-0000-0000-0000-000000000031	ef9d1cff-2aac-4fd5-a6a0-62b13d074cd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f35e5344-00eb-42b3-a4ad-fb59b7c9010e	30000000-0000-0000-0000-000000000031	f7844d48-1909-4ef5-baea-a7adcc3286a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ca71b301-0312-4b1d-9689-dc05bb5c49c7	30000000-0000-0000-0000-000000000031	f733b8eb-eabf-4ba8-ac4e-fa1f907dffa1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cb2cc633-4f0e-4423-aff4-60bc17c42a6e	30000000-0000-0000-0000-000000000031	e21ee367-dacf-4f9e-987c-4a81de5abd07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee8638a5-8127-4c7f-81f3-afbdfbefb56e	30000000-0000-0000-0000-000000000031	5e0abf01-9dd4-4284-82ac-ac8b3c865739	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9bec6164-75f5-415d-9648-9ac098e2b9c6	30000000-0000-0000-0000-000000000031	a338ba85-97d4-4adb-8c31-584846a04bbe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8dbf25db-35ab-4669-9734-4a8a0c84fbf9	30000000-0000-0000-0000-000000000031	302e3d9a-4da7-4805-91ab-c919ba836b5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ca47cda2-307e-4ccc-acb0-4abb625ca9bd	30000000-0000-0000-0000-000000000031	be0f8965-792f-4475-bde7-aca5be60dc5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7bb01c53-991e-41ec-ac60-664882effb0b	30000000-0000-0000-0000-000000000031	5537f669-2960-49e6-bd0a-58cec5f5c438	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ee597ff7-a32e-41c0-8236-784c698ab1e1	30000000-0000-0000-0000-000000000031	b7cce18d-0050-4469-b382-2b497a07f17a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7bbb77b-9700-4e5d-89bb-0c3e3f9a32f7	30000000-0000-0000-0000-000000000031	d90635c8-184d-41f6-b36f-e14f3c4482e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50586465-2968-4607-837d-f54f40479448	30000000-0000-0000-0000-000000000031	bef2652d-b676-4107-99ed-890b6ba4dbd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
059daea6-7cdf-44fa-bd19-7db4992633fd	30000000-0000-0000-0000-000000000031	58640232-ffb2-4951-bdbb-0a20c44a1153	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
11d52960-b398-466f-85ff-a1c2aa9fd9ce	30000000-0000-0000-0000-000000000031	d8b19a79-2098-4933-b80c-99d96fed6200	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9657763e-746f-4032-952a-790e8709b89b	30000000-0000-0000-0000-000000000031	4148ca13-91ce-4603-b583-224c2db140b2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cf769f96-72ef-42c3-a396-7d3a35c1f210	30000000-0000-0000-0000-000000000031	aca2624a-d8b6-4ad5-b04e-d99b776d237f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc458b92-79f3-4ea7-a9de-37d4c4b2d1e7	30000000-0000-0000-0000-000000000031	47ea2e78-da0f-4c4d-8604-686734c1cdc9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
205c367d-5454-4f0b-97ec-ac0d1e81dd3e	30000000-0000-0000-0000-000000000031	9c1137c8-afae-4589-8699-e9b548f58960	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
03877305-cafd-4a2b-aa1b-552b07cf5518	30000000-0000-0000-0000-000000000031	195b701b-a3f6-4c34-ab79-6fb600d7f845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd8bb075-f68e-4f73-adfd-5beba4e0a9f9	30000000-0000-0000-0000-000000000031	7d1b0fbd-c91c-40bb-9fb7-8ac0ac3bc22d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
86f63ac4-ed07-453a-be93-91af7f718b94	30000000-0000-0000-0000-000000000031	92256e03-b3af-4554-aaec-1c3c234481e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4ddd2ee1-205b-4452-87f7-8f8812f5644a	30000000-0000-0000-0000-000000000031	4b1a0e53-39be-4a85-bc03-35bc6fd74449	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1701778b-67bc-4bbc-a65a-683fe2c0f574	30000000-0000-0000-0000-000000000031	5d6efb90-cc5b-4dfa-9a1a-3119287d79b4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f69b52d3-ddb8-4271-80c9-6c872a15e5d1	30000000-0000-0000-0000-000000000031	66e70aae-bd49-4f1e-80a9-081c5c55a845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
395a9dd6-65c6-4a62-8591-8a3ee9a25271	30000000-0000-0000-0000-000000000031	5a53418c-777a-4cf5-be1a-9a31979f37ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b7ad60f4-5e69-4c02-8713-d50b21ebefd2	30000000-0000-0000-0000-000000000031	782c1d4b-3534-45af-8d88-b0e70f1e0c10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
600580a1-d96b-4d4c-90df-911c82b80f6f	30000000-0000-0000-0000-000000000031	02ae9f7c-5022-4b93-8c06-3d72ce00e69d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fe4fc37e-3c4a-4038-bde7-766ec364d1cb	30000000-0000-0000-0000-000000000031	31f9da8d-d722-435c-8a74-a3f017d06124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
14e89681-a4cc-4f41-a549-ae8d749866a6	30000000-0000-0000-0000-000000000031	b82c6b1f-bec5-44a5-a6d7-ec7dd623d291	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bfef5ebd-6946-4784-98da-de95b1a2d895	30000000-0000-0000-0000-000000000031	218cb2fb-1ae0-47ac-b1c1-edf425174fd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
57eeab91-ce0f-457b-9217-c28616b0712f	30000000-0000-0000-0000-000000000031	2d607755-dcf2-440e-9c15-66b7dd65ceea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eff33687-9c33-419e-bb1a-8b4a93bc7a5e	30000000-0000-0000-0000-000000000031	92a35c95-ff26-442e-a13b-3f22818c1229	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7e51459e-22df-48ad-ad13-fe2df405c34f	30000000-0000-0000-0000-000000000031	a18a55ae-a517-462e-ae7e-e5ace2cea465	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0362e6a0-da28-46a0-88ce-f590de6ee9f3	30000000-0000-0000-0000-000000000031	70b14609-966e-4554-b7ea-55752a7c3868	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
48a8933f-9e52-4b7e-8f62-64aa1a1aaf4d	30000000-0000-0000-0000-000000000031	18123067-11a2-4dfe-bb7c-b351f5f0c624	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
842b2d0e-4431-4cf3-9fab-aaadcdbccfb9	30000000-0000-0000-0000-000000000031	e360eb45-6c93-4e40-a24a-f86ab50cb39f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c2b0ac29-9559-424a-9f7b-ca89ca99aa5a	30000000-0000-0000-0000-000000000021	1dfd3eff-be13-4f70-8c7a-cd1af27c8037	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
18cab52d-906a-4d58-b163-369262f3ab26	30000000-0000-0000-0000-000000000021	ff67c8a1-76aa-4687-a007-7003f76fd144	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7b310971-bb05-4368-a21d-80288926643d	30000000-0000-0000-0000-000000000021	6b733dab-8a0e-4f6d-9ba0-e0bae6a6553d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
12c6fe18-fded-49ed-9f55-dc9bd0c39cc7	30000000-0000-0000-0000-000000000021	fdea5024-311e-40dc-88e6-8bccbc8ae6af	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a48c6226-9554-4392-9b34-61fc318894f8	30000000-0000-0000-0000-000000000021	90927dc1-64f8-41b7-b877-7211298092c4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
878963a3-1f86-494f-b651-2c09449c4f5b	30000000-0000-0000-0000-000000000021	4606b3d2-030c-4810-805c-379d148240a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
48a191a0-5285-4de9-8812-5569784da929	30000000-0000-0000-0000-000000000021	38a850ea-80b6-4fe9-b888-1ac37a8ac5db	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
dc7718cd-80df-42b5-b772-78f70223bf5a	30000000-0000-0000-0000-000000000021	b26e89d5-1001-438d-adc0-d7a97b86305c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0bead6cd-cc2d-4cc3-8729-7bb8f03ebe04	30000000-0000-0000-0000-000000000021	ac83c6cf-3220-406f-99a6-92dd9f648514	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6a8b3923-4dce-4485-9759-2115876a65a6	30000000-0000-0000-0000-000000000021	0b83b662-b65f-44e9-9eba-64538e665a5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8de6846c-2994-43e3-b9e8-c2a16335781a	30000000-0000-0000-0000-000000000021	50808d4f-7933-49d2-9e83-ed524328a8c2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
694d3b0e-a15d-4d04-a576-9f8056f4641b	30000000-0000-0000-0000-000000000021	7ca350f1-7ac3-4474-9470-a277dffc47ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
60e91de6-0d4a-4332-a9ac-466df9d13558	30000000-0000-0000-0000-000000000021	e6cd84fc-4a57-4cc5-9394-50e22d01c959	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d96f90a-24f5-452a-8259-6511df8e53ba	30000000-0000-0000-0000-000000000021	2aac81c1-727c-4245-ad00-10892e43045d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
69c19b73-b525-470f-b37e-00ff07f5e319	30000000-0000-0000-0000-000000000021	5d7f4915-a05b-467b-9ac2-fe71738ab66c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4155844-4002-49d9-bcf1-b175cc983e6a	30000000-0000-0000-0000-000000000021	8f195f1f-b117-4619-b969-bb1dcd51be5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f0e0cc7-7965-4301-aa48-718a5a71c775	30000000-0000-0000-0000-000000000021	fdfa1ae4-257d-489e-94e0-0ebbed596df7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8844421-32d8-47a9-af44-a4e6df0887c0	30000000-0000-0000-0000-000000000021	84440902-fb3f-43e9-a2c6-a49745ff0eff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e80924dd-5f28-4af1-999a-dce85fc873e7	30000000-0000-0000-0000-000000000021	7d809d2a-b4b9-4982-bc74-d26958953cb1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1050f4ba-8757-4f05-80b7-c787e70488e1	30000000-0000-0000-0000-000000000021	1e6e632b-58bf-475f-8b13-9d4ea841543b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e9169a24-f37a-4b89-83fd-bb4c6e695779	30000000-0000-0000-0000-000000000021	50d875cc-0766-42de-aa79-8cc49d22bc77	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
917b71e4-c558-453d-b32b-f0b2987d22aa	30000000-0000-0000-0000-000000000021	80b00bee-9a22-4ffd-82ca-36f903f2d6c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
551ac504-39de-4057-b32e-818d22334a30	30000000-0000-0000-0000-000000000021	f58d2ce1-544f-43ac-9286-fb85253f3973	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bff9cc9b-a947-40f8-ba7a-59c7c0a96abe	30000000-0000-0000-0000-000000000021	daea3f3d-fefe-49b9-94a4-87892f0b95f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ae8a621f-0648-4292-80ce-21685aee5920	30000000-0000-0000-0000-000000000021	ef9d1cff-2aac-4fd5-a6a0-62b13d074cd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0bfeb929-1e8d-4bf5-86c0-81582cb29343	30000000-0000-0000-0000-000000000021	f7844d48-1909-4ef5-baea-a7adcc3286a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7c7552b6-c3fd-4b80-97f5-67e8eccdfa0b	30000000-0000-0000-0000-000000000021	f733b8eb-eabf-4ba8-ac4e-fa1f907dffa1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b1d5a88f-7aa7-4f4c-a2e0-796ea40cc115	30000000-0000-0000-0000-000000000021	e21ee367-dacf-4f9e-987c-4a81de5abd07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7b651b1-aa2b-40d9-b856-f178dd27ed59	30000000-0000-0000-0000-000000000021	5e0abf01-9dd4-4284-82ac-ac8b3c865739	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
41332597-3841-4a63-8684-20d7f0ad0364	30000000-0000-0000-0000-000000000021	a338ba85-97d4-4adb-8c31-584846a04bbe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
508a6c32-1610-4312-99b2-a2621b85b596	30000000-0000-0000-0000-000000000021	302e3d9a-4da7-4805-91ab-c919ba836b5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7596088d-c2bd-4f3f-86fc-8c9370c90a1e	30000000-0000-0000-0000-000000000021	be0f8965-792f-4475-bde7-aca5be60dc5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e09a30ee-d81a-43d0-969d-8e2139b6a65e	30000000-0000-0000-0000-000000000021	5537f669-2960-49e6-bd0a-58cec5f5c438	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cde8942f-161e-4624-9354-928babb7d08d	30000000-0000-0000-0000-000000000021	b7cce18d-0050-4469-b382-2b497a07f17a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ad780452-24a0-461d-8103-934052311514	30000000-0000-0000-0000-000000000021	d90635c8-184d-41f6-b36f-e14f3c4482e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1c641abb-ae94-463d-812c-65153c019041	30000000-0000-0000-0000-000000000021	bef2652d-b676-4107-99ed-890b6ba4dbd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
44a9f99b-ea50-454c-bec4-70e2ff5a927d	30000000-0000-0000-0000-000000000021	58640232-ffb2-4951-bdbb-0a20c44a1153	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
584afcb2-dc96-4d85-b65c-cac7ef1a4b16	30000000-0000-0000-0000-000000000021	d8b19a79-2098-4933-b80c-99d96fed6200	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b1d69230-7aa3-4efd-b2a4-e147b354c491	30000000-0000-0000-0000-000000000021	4148ca13-91ce-4603-b583-224c2db140b2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2f35fe4f-23d1-4b30-94be-7c5f5966698c	30000000-0000-0000-0000-000000000021	aca2624a-d8b6-4ad5-b04e-d99b776d237f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
80f199d9-8773-4090-bf54-840201cd4e8d	30000000-0000-0000-0000-000000000021	47ea2e78-da0f-4c4d-8604-686734c1cdc9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
37165731-a1b2-4b15-a10b-9d81ccae9187	30000000-0000-0000-0000-000000000021	9c1137c8-afae-4589-8699-e9b548f58960	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d6cdeb7d-9b0f-4ac3-903c-95c187ed9599	30000000-0000-0000-0000-000000000021	195b701b-a3f6-4c34-ab79-6fb600d7f845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4df87ac5-a92c-4095-bc1a-dc9006fe63b0	30000000-0000-0000-0000-000000000021	7d1b0fbd-c91c-40bb-9fb7-8ac0ac3bc22d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a43ff122-986d-420a-b772-4485777ca65b	30000000-0000-0000-0000-000000000021	92256e03-b3af-4554-aaec-1c3c234481e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1e754540-47c6-44c5-bdfb-7f7a5922f9f8	30000000-0000-0000-0000-000000000021	4b1a0e53-39be-4a85-bc03-35bc6fd74449	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
208cb40b-b1b4-496e-9369-bdbf987daf42	30000000-0000-0000-0000-000000000021	5d6efb90-cc5b-4dfa-9a1a-3119287d79b4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f101a32b-741c-41a2-8723-ef8084016e41	30000000-0000-0000-0000-000000000021	66e70aae-bd49-4f1e-80a9-081c5c55a845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e22474b4-7100-4eb7-9e60-58d1ce3bb09f	30000000-0000-0000-0000-000000000021	5a53418c-777a-4cf5-be1a-9a31979f37ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c269c543-a053-45d6-9fac-a162161f0248	30000000-0000-0000-0000-000000000021	782c1d4b-3534-45af-8d88-b0e70f1e0c10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c1303382-cc4b-4bd2-8078-c40b28f54695	30000000-0000-0000-0000-000000000021	02ae9f7c-5022-4b93-8c06-3d72ce00e69d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
746cf6f6-b29d-4387-b0f1-d23505f5715e	30000000-0000-0000-0000-000000000021	31f9da8d-d722-435c-8a74-a3f017d06124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4c1e7bd-c766-4ac6-953e-eed38a4a3b98	30000000-0000-0000-0000-000000000021	b82c6b1f-bec5-44a5-a6d7-ec7dd623d291	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fd83e82a-bea6-4108-a529-b081d7eaae69	30000000-0000-0000-0000-000000000021	218cb2fb-1ae0-47ac-b1c1-edf425174fd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bc6e4a23-0b65-4f5c-9ddb-7fc3ade4187d	30000000-0000-0000-0000-000000000021	2d607755-dcf2-440e-9c15-66b7dd65ceea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
42db2c78-5513-4401-b65e-fff38eea4c64	30000000-0000-0000-0000-000000000021	92a35c95-ff26-442e-a13b-3f22818c1229	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
479fce49-993d-42d2-b59f-f328849fbdea	30000000-0000-0000-0000-000000000021	a18a55ae-a517-462e-ae7e-e5ace2cea465	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e4e8398c-7b38-4380-8942-a7c3f40feead	30000000-0000-0000-0000-000000000021	70b14609-966e-4554-b7ea-55752a7c3868	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a5305e2e-5a53-485b-b6e3-7052eb1996c3	30000000-0000-0000-0000-000000000021	18123067-11a2-4dfe-bb7c-b351f5f0c624	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7c5deb0e-6ccc-4c43-8222-02c18f67cce6	30000000-0000-0000-0000-000000000021	e360eb45-6c93-4e40-a24a-f86ab50cb39f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
635e5c74-c3dc-4996-ade2-03d200cd0879	30000000-0000-0000-0000-000000000042	1dfd3eff-be13-4f70-8c7a-cd1af27c8037	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7247b3db-953b-483d-ac74-3ffc9362a6bb	30000000-0000-0000-0000-000000000042	ff67c8a1-76aa-4687-a007-7003f76fd144	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6f36f7c6-e988-4501-b5b5-8b98fcbecc6c	30000000-0000-0000-0000-000000000042	6b733dab-8a0e-4f6d-9ba0-e0bae6a6553d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fdd55c1f-cdf9-49bf-b1e9-c1870cfb549e	30000000-0000-0000-0000-000000000042	fdea5024-311e-40dc-88e6-8bccbc8ae6af	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1a4dbf7-cb5a-4162-85a1-8d4e67a901ec	30000000-0000-0000-0000-000000000042	90927dc1-64f8-41b7-b877-7211298092c4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2d2be9e8-2612-4b71-8c61-4b1f45df6b77	30000000-0000-0000-0000-000000000042	4606b3d2-030c-4810-805c-379d148240a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7cae4cb2-b33c-4961-a555-ac8eed3e681d	30000000-0000-0000-0000-000000000042	38a850ea-80b6-4fe9-b888-1ac37a8ac5db	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
32c332e6-6d4d-4b35-82c4-d4a896e37d64	30000000-0000-0000-0000-000000000042	b26e89d5-1001-438d-adc0-d7a97b86305c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1d5d3e6e-3e8e-4808-9036-fff911419b59	30000000-0000-0000-0000-000000000042	ac83c6cf-3220-406f-99a6-92dd9f648514	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d8863aa3-7c77-4994-82cf-6f92cd9e2ac1	30000000-0000-0000-0000-000000000042	0b83b662-b65f-44e9-9eba-64538e665a5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a0f33815-8266-4eee-b05d-e59164ea3e16	30000000-0000-0000-0000-000000000042	50808d4f-7933-49d2-9e83-ed524328a8c2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
91375df8-54dd-4e81-85c2-a03f67d346cd	30000000-0000-0000-0000-000000000042	7ca350f1-7ac3-4474-9470-a277dffc47ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5a18faad-3f51-44b7-8b87-9fad65868ccb	30000000-0000-0000-0000-000000000042	e6cd84fc-4a57-4cc5-9394-50e22d01c959	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
57deb1de-af63-4935-a78d-d4bdfce8a5ac	30000000-0000-0000-0000-000000000042	2aac81c1-727c-4245-ad00-10892e43045d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ceadc6a-20c0-4ab1-9272-10cc52f5e5db	30000000-0000-0000-0000-000000000042	5d7f4915-a05b-467b-9ac2-fe71738ab66c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
891e0b4a-142f-46cf-8184-6e85674fcb48	30000000-0000-0000-0000-000000000042	8f195f1f-b117-4619-b969-bb1dcd51be5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0ddc3564-a562-4fce-8cca-15ea6f2bc4a8	30000000-0000-0000-0000-000000000042	fdfa1ae4-257d-489e-94e0-0ebbed596df7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cd945367-efd9-4708-a197-8d912b7378dd	30000000-0000-0000-0000-000000000042	84440902-fb3f-43e9-a2c6-a49745ff0eff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bb5310fd-c681-42a3-a94c-e0ad512f3e74	30000000-0000-0000-0000-000000000042	7d809d2a-b4b9-4982-bc74-d26958953cb1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f636b2bd-342c-4bb0-a1dd-51479f935f3b	30000000-0000-0000-0000-000000000042	1e6e632b-58bf-475f-8b13-9d4ea841543b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9bd144a6-365a-4f61-b56b-bcd81ecf186e	30000000-0000-0000-0000-000000000042	50d875cc-0766-42de-aa79-8cc49d22bc77	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
66e3b60d-42b7-463b-a13a-49ae08c54a25	30000000-0000-0000-0000-000000000042	80b00bee-9a22-4ffd-82ca-36f903f2d6c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e845ed85-bf07-4ca7-b4ea-32273c77b4db	30000000-0000-0000-0000-000000000042	f58d2ce1-544f-43ac-9286-fb85253f3973	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
13563e97-3d09-4b2a-8b3a-46225db66e45	30000000-0000-0000-0000-000000000042	daea3f3d-fefe-49b9-94a4-87892f0b95f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1f1204da-f468-4aea-9fe3-68093d297591	30000000-0000-0000-0000-000000000042	ef9d1cff-2aac-4fd5-a6a0-62b13d074cd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8e6895ac-1339-468f-b960-8835fd01094f	30000000-0000-0000-0000-000000000042	f7844d48-1909-4ef5-baea-a7adcc3286a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f4bba717-a1dd-488e-a761-3b6d3e398c5f	30000000-0000-0000-0000-000000000042	f733b8eb-eabf-4ba8-ac4e-fa1f907dffa1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4f164a18-d361-435d-b324-f78065757a1d	30000000-0000-0000-0000-000000000042	e21ee367-dacf-4f9e-987c-4a81de5abd07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c48a9c81-5488-491c-b98d-929346a9e1f9	30000000-0000-0000-0000-000000000042	5e0abf01-9dd4-4284-82ac-ac8b3c865739	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b302a6a1-6687-45db-8ed5-1903181ab998	30000000-0000-0000-0000-000000000042	a338ba85-97d4-4adb-8c31-584846a04bbe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f21a8784-0739-4a7f-aa44-8b06d86b97c6	30000000-0000-0000-0000-000000000042	302e3d9a-4da7-4805-91ab-c919ba836b5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4e704d7b-f3ab-4d46-bc54-38e6504b67a7	30000000-0000-0000-0000-000000000042	be0f8965-792f-4475-bde7-aca5be60dc5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
776d8fe4-b723-40a8-9f6f-6d213949c980	30000000-0000-0000-0000-000000000042	5537f669-2960-49e6-bd0a-58cec5f5c438	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a35e5aee-b3fc-4a64-8c7a-018933977abd	30000000-0000-0000-0000-000000000042	b7cce18d-0050-4469-b382-2b497a07f17a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
9d3966a2-ff5b-4c45-80c9-b4be087c70b7	30000000-0000-0000-0000-000000000042	d90635c8-184d-41f6-b36f-e14f3c4482e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1161f656-1d2a-4304-8445-63cc695d4c2e	30000000-0000-0000-0000-000000000042	bef2652d-b676-4107-99ed-890b6ba4dbd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a32a25e-166c-458f-ba5c-aa30d98b9860	30000000-0000-0000-0000-000000000042	58640232-ffb2-4951-bdbb-0a20c44a1153	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
26380dd9-46bb-438e-b5a6-b93064a3daa2	30000000-0000-0000-0000-000000000042	d8b19a79-2098-4933-b80c-99d96fed6200	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3f639dca-3349-4bae-b993-a1177b81643a	30000000-0000-0000-0000-000000000042	4148ca13-91ce-4603-b583-224c2db140b2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a5d7b17f-e72b-4024-8410-4ab308e86ad5	30000000-0000-0000-0000-000000000042	aca2624a-d8b6-4ad5-b04e-d99b776d237f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4a1fa6c0-6ef0-46a8-9e94-7c43a6e32dbf	30000000-0000-0000-0000-000000000042	47ea2e78-da0f-4c4d-8604-686734c1cdc9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a7b3649b-ab56-4392-8b3a-5b494f37d808	30000000-0000-0000-0000-000000000042	9c1137c8-afae-4589-8699-e9b548f58960	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e4588a3f-f8c5-4272-ad98-94fe34ea3b1e	30000000-0000-0000-0000-000000000042	195b701b-a3f6-4c34-ab79-6fb600d7f845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
83ad0fd1-f8ca-469b-a9f1-c0cfba07a086	30000000-0000-0000-0000-000000000042	7d1b0fbd-c91c-40bb-9fb7-8ac0ac3bc22d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bf1c9c0f-85a7-4eaf-98e4-255429bb057a	30000000-0000-0000-0000-000000000042	92256e03-b3af-4554-aaec-1c3c234481e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8a5a2867-7958-491d-b5ba-39be910416b8	30000000-0000-0000-0000-000000000042	4b1a0e53-39be-4a85-bc03-35bc6fd74449	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8f4a6e2c-1408-44b0-b852-7b1e706f604e	30000000-0000-0000-0000-000000000042	5d6efb90-cc5b-4dfa-9a1a-3119287d79b4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b353e9af-3065-4c4c-af71-86d43efbde9b	30000000-0000-0000-0000-000000000042	66e70aae-bd49-4f1e-80a9-081c5c55a845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
61db51c3-a2f8-441c-b2b6-632008da8bd7	30000000-0000-0000-0000-000000000042	5a53418c-777a-4cf5-be1a-9a31979f37ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
408158b1-2511-4baf-a9ab-ac47583df792	30000000-0000-0000-0000-000000000042	782c1d4b-3534-45af-8d88-b0e70f1e0c10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b75437a4-ec7f-4d6a-ac5d-349476851807	30000000-0000-0000-0000-000000000042	02ae9f7c-5022-4b93-8c06-3d72ce00e69d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d4259062-421c-4160-944e-5e98753420fa	30000000-0000-0000-0000-000000000042	31f9da8d-d722-435c-8a74-a3f017d06124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
49cf96ba-bf42-4d61-8212-9393a69da043	30000000-0000-0000-0000-000000000042	b82c6b1f-bec5-44a5-a6d7-ec7dd623d291	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
46970a0f-0673-400b-8377-8193db06a055	30000000-0000-0000-0000-000000000042	218cb2fb-1ae0-47ac-b1c1-edf425174fd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b84524c8-8c58-4e39-9305-906e43218a99	30000000-0000-0000-0000-000000000042	2d607755-dcf2-440e-9c15-66b7dd65ceea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
01d0adb8-6adc-42a2-92c6-a55f03bf2db6	30000000-0000-0000-0000-000000000042	92a35c95-ff26-442e-a13b-3f22818c1229	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1e42b5d0-a9b9-47eb-8d46-f5601c700d38	30000000-0000-0000-0000-000000000042	a18a55ae-a517-462e-ae7e-e5ace2cea465	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a5e0dc84-4f8d-40da-b1a0-caba8d069f43	30000000-0000-0000-0000-000000000042	70b14609-966e-4554-b7ea-55752a7c3868	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0263107e-d9b9-4ed8-893c-79aadfceef7e	30000000-0000-0000-0000-000000000042	18123067-11a2-4dfe-bb7c-b351f5f0c624	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a20384fa-1511-455b-8e3a-3db2148f5926	30000000-0000-0000-0000-000000000042	e360eb45-6c93-4e40-a24a-f86ab50cb39f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
807b5316-4911-4fce-a2ed-79aa999dac2c	30000000-0000-0000-0000-000000000032	1dfd3eff-be13-4f70-8c7a-cd1af27c8037	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6c52c400-21b0-4f57-aef4-989d6563173c	30000000-0000-0000-0000-000000000032	ff67c8a1-76aa-4687-a007-7003f76fd144	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
272a1947-cb2b-4fc3-b13d-b5a580c63c15	30000000-0000-0000-0000-000000000032	6b733dab-8a0e-4f6d-9ba0-e0bae6a6553d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
513ceb82-8b0b-4efd-b2d9-fcab8758d823	30000000-0000-0000-0000-000000000032	fdea5024-311e-40dc-88e6-8bccbc8ae6af	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
72c53796-7af7-4f10-8d5a-1f21db70e448	30000000-0000-0000-0000-000000000032	90927dc1-64f8-41b7-b877-7211298092c4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
49640eed-60d2-40d5-be9d-3a0143d61fdc	30000000-0000-0000-0000-000000000032	4606b3d2-030c-4810-805c-379d148240a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
20bb8a6b-bc29-46bd-9f2a-fcdf42f7cfb3	30000000-0000-0000-0000-000000000032	38a850ea-80b6-4fe9-b888-1ac37a8ac5db	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
84be148c-8a27-4209-bee0-c5c422c1a2b1	30000000-0000-0000-0000-000000000032	b26e89d5-1001-438d-adc0-d7a97b86305c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0f7f0f26-a7dd-4727-88f6-773dca2978f4	30000000-0000-0000-0000-000000000032	ac83c6cf-3220-406f-99a6-92dd9f648514	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e372dbe9-351f-4fdc-8040-70980f13fb95	30000000-0000-0000-0000-000000000032	0b83b662-b65f-44e9-9eba-64538e665a5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8f5ca39d-3618-4541-b018-28094b140dac	30000000-0000-0000-0000-000000000032	50808d4f-7933-49d2-9e83-ed524328a8c2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
023c8420-7367-491c-8f7a-20be49fc0f70	30000000-0000-0000-0000-000000000032	7ca350f1-7ac3-4474-9470-a277dffc47ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a81251f2-0af6-4309-8f95-2748314b498e	30000000-0000-0000-0000-000000000032	e6cd84fc-4a57-4cc5-9394-50e22d01c959	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4874f056-b186-4535-b98f-5e1cadaf034a	30000000-0000-0000-0000-000000000032	2aac81c1-727c-4245-ad00-10892e43045d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d9f6f26d-bc6b-402c-87c3-b32cd64c97d9	30000000-0000-0000-0000-000000000032	5d7f4915-a05b-467b-9ac2-fe71738ab66c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
be8c72fa-6393-48d3-920c-c6be20b1297c	30000000-0000-0000-0000-000000000032	8f195f1f-b117-4619-b969-bb1dcd51be5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0f7848f5-1739-4b3b-b398-f7b08efab71a	30000000-0000-0000-0000-000000000032	fdfa1ae4-257d-489e-94e0-0ebbed596df7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f9aadb37-0213-465b-a8e2-3f16e64d010a	30000000-0000-0000-0000-000000000032	84440902-fb3f-43e9-a2c6-a49745ff0eff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f84a6a6a-9717-4c0a-896e-f3f62eb69663	30000000-0000-0000-0000-000000000032	7d809d2a-b4b9-4982-bc74-d26958953cb1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4c676e33-27f4-44c6-8174-62a1f7d67ca7	30000000-0000-0000-0000-000000000032	1e6e632b-58bf-475f-8b13-9d4ea841543b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
37cc7484-09b5-4a11-9631-c2c1e164009d	30000000-0000-0000-0000-000000000032	50d875cc-0766-42de-aa79-8cc49d22bc77	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7a312f5c-69f8-41ae-b0c3-856887fa7cb4	30000000-0000-0000-0000-000000000032	80b00bee-9a22-4ffd-82ca-36f903f2d6c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b39f69a-ffc7-45d9-856e-2a35c72eab6d	30000000-0000-0000-0000-000000000032	f58d2ce1-544f-43ac-9286-fb85253f3973	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a2b75eaa-d9a5-41b4-bb8b-731938d517c2	30000000-0000-0000-0000-000000000032	daea3f3d-fefe-49b9-94a4-87892f0b95f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
453f3db9-a6ad-4ca9-8bd1-3ebaf1edbeaf	30000000-0000-0000-0000-000000000032	ef9d1cff-2aac-4fd5-a6a0-62b13d074cd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1d58b10a-bf52-4508-9b35-1638dd8d8637	30000000-0000-0000-0000-000000000032	f7844d48-1909-4ef5-baea-a7adcc3286a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d0380fc4-ad4c-4604-b411-288d96730a49	30000000-0000-0000-0000-000000000032	f733b8eb-eabf-4ba8-ac4e-fa1f907dffa1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
d522feca-2752-4303-8db6-7db7b464de10	30000000-0000-0000-0000-000000000032	e21ee367-dacf-4f9e-987c-4a81de5abd07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2621531c-dc3b-45ae-9c89-f16733792455	30000000-0000-0000-0000-000000000032	5e0abf01-9dd4-4284-82ac-ac8b3c865739	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7bea2d88-55b8-49af-8bca-1aafdfc1b649	30000000-0000-0000-0000-000000000032	a338ba85-97d4-4adb-8c31-584846a04bbe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
408da9a7-0284-4b38-b89b-4caf8a7cfd80	30000000-0000-0000-0000-000000000032	302e3d9a-4da7-4805-91ab-c919ba836b5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1f74d92e-99f1-41be-b0fa-7001f986d87a	30000000-0000-0000-0000-000000000032	be0f8965-792f-4475-bde7-aca5be60dc5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
46f6c28f-8a24-42f7-aa56-e122e3bc5123	30000000-0000-0000-0000-000000000032	5537f669-2960-49e6-bd0a-58cec5f5c438	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
8d3f3b3d-ddc9-4c03-9e8b-12973b15882a	30000000-0000-0000-0000-000000000032	b7cce18d-0050-4469-b382-2b497a07f17a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5fd402cf-358f-4d30-9822-8ece1da55880	30000000-0000-0000-0000-000000000032	d90635c8-184d-41f6-b36f-e14f3c4482e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
962f866d-36dc-4e08-b653-915254aee687	30000000-0000-0000-0000-000000000032	bef2652d-b676-4107-99ed-890b6ba4dbd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
653ea717-25c3-408c-9894-40cdb932cd30	30000000-0000-0000-0000-000000000032	58640232-ffb2-4951-bdbb-0a20c44a1153	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
169dfd83-3c6c-442a-b613-615f58e01192	30000000-0000-0000-0000-000000000032	d8b19a79-2098-4933-b80c-99d96fed6200	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c422357b-1bdc-465b-b8ed-4b5fe4ee90ed	30000000-0000-0000-0000-000000000032	4148ca13-91ce-4603-b583-224c2db140b2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e6be3e18-a505-4b9f-b2ca-fe6cb5cf3c25	30000000-0000-0000-0000-000000000032	aca2624a-d8b6-4ad5-b04e-d99b776d237f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
45934cae-2ec7-4e01-90c0-5826b2f9228b	30000000-0000-0000-0000-000000000032	47ea2e78-da0f-4c4d-8604-686734c1cdc9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f53f33d4-a031-407b-b5a1-dc48fd14db89	30000000-0000-0000-0000-000000000032	9c1137c8-afae-4589-8699-e9b548f58960	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c032e5fe-3c2e-4afd-96a9-d15c35d3df47	30000000-0000-0000-0000-000000000032	195b701b-a3f6-4c34-ab79-6fb600d7f845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7fb0bbd2-b5c7-4bf4-b1d7-a6f602d35b78	30000000-0000-0000-0000-000000000032	7d1b0fbd-c91c-40bb-9fb7-8ac0ac3bc22d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
10887e9c-d7ed-4b9d-99fe-7d5077968d14	30000000-0000-0000-0000-000000000032	92256e03-b3af-4554-aaec-1c3c234481e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b86012fa-914e-4498-a932-ed3507d20753	30000000-0000-0000-0000-000000000032	4b1a0e53-39be-4a85-bc03-35bc6fd74449	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
faa7d841-a0aa-4c58-89f3-d9b3ae1cbd53	30000000-0000-0000-0000-000000000032	5d6efb90-cc5b-4dfa-9a1a-3119287d79b4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2ed8ef4f-7bcc-4574-8ac8-25a833e7cce8	30000000-0000-0000-0000-000000000032	66e70aae-bd49-4f1e-80a9-081c5c55a845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
bad8ace8-6673-46e9-8f90-d27878b640ce	30000000-0000-0000-0000-000000000032	5a53418c-777a-4cf5-be1a-9a31979f37ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0008dd63-e79d-4f46-8a5e-8e033bdc7811	30000000-0000-0000-0000-000000000032	782c1d4b-3534-45af-8d88-b0e70f1e0c10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
21b57b37-2417-4fc9-8d7a-2443dbd24236	30000000-0000-0000-0000-000000000032	02ae9f7c-5022-4b93-8c06-3d72ce00e69d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a0acebcc-1f85-4cb7-b704-fe5004d39154	30000000-0000-0000-0000-000000000032	31f9da8d-d722-435c-8a74-a3f017d06124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b623ad80-45d3-4f69-bd4d-8d04cb77a370	30000000-0000-0000-0000-000000000032	b82c6b1f-bec5-44a5-a6d7-ec7dd623d291	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
0812e25d-865b-4666-baa3-63b50af23ce3	30000000-0000-0000-0000-000000000032	218cb2fb-1ae0-47ac-b1c1-edf425174fd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7862c02c-a2d8-443a-a1c2-6e32425b74cf	30000000-0000-0000-0000-000000000032	2d607755-dcf2-440e-9c15-66b7dd65ceea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
11d4d229-c373-4c3d-a47b-b232d4a95df4	30000000-0000-0000-0000-000000000032	92a35c95-ff26-442e-a13b-3f22818c1229	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1fcc737-5a41-4043-83b7-4c44c27ae175	30000000-0000-0000-0000-000000000032	a18a55ae-a517-462e-ae7e-e5ace2cea465	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6b8f0954-6a45-47ac-a02e-b0660d0317d3	30000000-0000-0000-0000-000000000032	70b14609-966e-4554-b7ea-55752a7c3868	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
07b3736b-f8af-4637-8428-da8001f6f992	30000000-0000-0000-0000-000000000032	18123067-11a2-4dfe-bb7c-b351f5f0c624	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
086cad0c-3161-48a7-951b-a42b572478cb	30000000-0000-0000-0000-000000000032	e360eb45-6c93-4e40-a24a-f86ab50cb39f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
cc9f32a1-757d-444b-ac7b-63c6a2255c36	30000000-0000-0000-0000-000000000022	1dfd3eff-be13-4f70-8c7a-cd1af27c8037	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b75f9be1-8ff5-46c0-85b7-3b232b20a63b	30000000-0000-0000-0000-000000000022	ff67c8a1-76aa-4687-a007-7003f76fd144	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
25551280-13e0-460e-ba4f-830fd40273f2	30000000-0000-0000-0000-000000000022	6b733dab-8a0e-4f6d-9ba0-e0bae6a6553d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
666c6dfa-409b-439a-bc9c-804b87b2f37f	30000000-0000-0000-0000-000000000022	fdea5024-311e-40dc-88e6-8bccbc8ae6af	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e2845714-c3e6-47da-bbf0-2a98ac34175c	30000000-0000-0000-0000-000000000022	90927dc1-64f8-41b7-b877-7211298092c4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e7cae592-b1d9-4f60-9f40-d44a044d7a7f	30000000-0000-0000-0000-000000000022	4606b3d2-030c-4810-805c-379d148240a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1ce208e8-f9bb-4ec8-bd5b-62dda9093f15	30000000-0000-0000-0000-000000000022	38a850ea-80b6-4fe9-b888-1ac37a8ac5db	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
79da09ac-1964-4093-a91e-870119059979	30000000-0000-0000-0000-000000000022	b26e89d5-1001-438d-adc0-d7a97b86305c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
b9b73457-5ef8-4232-ac46-cc25aaa42bec	30000000-0000-0000-0000-000000000022	ac83c6cf-3220-406f-99a6-92dd9f648514	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
22294d88-c65f-4ba5-b63e-8a6e94db1354	30000000-0000-0000-0000-000000000022	0b83b662-b65f-44e9-9eba-64538e665a5a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2a19a35f-cfa3-41ac-9c83-03ae4a7605ff	30000000-0000-0000-0000-000000000022	50808d4f-7933-49d2-9e83-ed524328a8c2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
564cb62d-f00c-4196-ba2c-f141e3f9912c	30000000-0000-0000-0000-000000000022	7ca350f1-7ac3-4474-9470-a277dffc47ec	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5440938e-00bb-4034-90dd-0ed585277d1a	30000000-0000-0000-0000-000000000022	e6cd84fc-4a57-4cc5-9394-50e22d01c959	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e7344d6f-e0a0-4e68-974c-175939200ba3	30000000-0000-0000-0000-000000000022	2aac81c1-727c-4245-ad00-10892e43045d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ba65d680-a97e-4977-af4c-ee8274f1ca1d	30000000-0000-0000-0000-000000000022	5d7f4915-a05b-467b-9ac2-fe71738ab66c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7eb7e2d8-18ae-42d9-a4a9-2a6a03f3bd85	30000000-0000-0000-0000-000000000022	8f195f1f-b117-4619-b969-bb1dcd51be5b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
749c4174-d059-4385-879b-d9899cde0f3d	30000000-0000-0000-0000-000000000022	fdfa1ae4-257d-489e-94e0-0ebbed596df7	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
973a2305-ec69-4bed-839a-fed041f18ef8	30000000-0000-0000-0000-000000000022	84440902-fb3f-43e9-a2c6-a49745ff0eff	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e75797e5-749c-4f8d-b562-492968962ed1	30000000-0000-0000-0000-000000000022	7d809d2a-b4b9-4982-bc74-d26958953cb1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
4141a6b9-5809-4879-b5a6-a8fabdda901e	30000000-0000-0000-0000-000000000022	1e6e632b-58bf-475f-8b13-9d4ea841543b	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a95c24da-7e02-48bb-9262-8f09ffb3c973	30000000-0000-0000-0000-000000000022	50d875cc-0766-42de-aa79-8cc49d22bc77	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6a32f651-084e-42d9-bf8f-fd03e43a596e	30000000-0000-0000-0000-000000000022	80b00bee-9a22-4ffd-82ca-36f903f2d6c1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
50b58ffc-1ff4-4e89-ba68-dc4ac770dd5a	30000000-0000-0000-0000-000000000022	f58d2ce1-544f-43ac-9286-fb85253f3973	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
13e2679a-5fcc-4f68-bd1a-dfb1a5160c43	30000000-0000-0000-0000-000000000022	daea3f3d-fefe-49b9-94a4-87892f0b95f5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a0dcc66-1a3c-4b1a-b8ad-20279330b922	30000000-0000-0000-0000-000000000022	ef9d1cff-2aac-4fd5-a6a0-62b13d074cd8	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c7ae9999-2696-4b15-93c3-7e565d5320c3	30000000-0000-0000-0000-000000000022	f7844d48-1909-4ef5-baea-a7adcc3286a4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
ca1bec3e-f6c9-422c-9b92-c78d1900fdf0	30000000-0000-0000-0000-000000000022	f733b8eb-eabf-4ba8-ac4e-fa1f907dffa1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5094792e-2f37-4597-a3ba-0ad486114231	30000000-0000-0000-0000-000000000022	e21ee367-dacf-4f9e-987c-4a81de5abd07	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
a4bd4ef6-2823-4b01-a167-3e2f4a023768	30000000-0000-0000-0000-000000000022	5e0abf01-9dd4-4284-82ac-ac8b3c865739	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
150bbcc9-59f8-41bc-826a-e588f49da2b0	30000000-0000-0000-0000-000000000022	a338ba85-97d4-4adb-8c31-584846a04bbe	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
eebb83f4-bd61-49a4-a016-597c83c326ab	30000000-0000-0000-0000-000000000022	302e3d9a-4da7-4805-91ab-c919ba836b5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f5c2b6c5-7041-47aa-adc5-e385c9187bbd	30000000-0000-0000-0000-000000000022	be0f8965-792f-4475-bde7-aca5be60dc5c	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3cfad144-05e6-4787-8280-58a9fe3b111b	30000000-0000-0000-0000-000000000022	5537f669-2960-49e6-bd0a-58cec5f5c438	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
42037b7a-347e-4be1-a291-791b6f8e4a7c	30000000-0000-0000-0000-000000000022	b7cce18d-0050-4469-b382-2b497a07f17a	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
7820f9ad-605c-423a-9080-977d04dedead	30000000-0000-0000-0000-000000000022	d90635c8-184d-41f6-b36f-e14f3c4482e6	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
6bf3aa1a-21f0-49fa-b2eb-ef8473670237	30000000-0000-0000-0000-000000000022	bef2652d-b676-4107-99ed-890b6ba4dbd3	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1b80adcc-d1ad-425b-bf44-8757c06222f2	30000000-0000-0000-0000-000000000022	58640232-ffb2-4951-bdbb-0a20c44a1153	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
fde1fad2-6fe9-40b9-816b-55c01b0a27ea	30000000-0000-0000-0000-000000000022	d8b19a79-2098-4933-b80c-99d96fed6200	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e559b167-bfdb-47a3-af00-c33827358c1d	30000000-0000-0000-0000-000000000022	4148ca13-91ce-4603-b583-224c2db140b2	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
da489283-49d0-4337-ab4c-cf205c7a1f68	30000000-0000-0000-0000-000000000022	aca2624a-d8b6-4ad5-b04e-d99b776d237f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3d493760-1abf-4d15-bb8f-22c4bd0a5f90	30000000-0000-0000-0000-000000000022	47ea2e78-da0f-4c4d-8604-686734c1cdc9	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f1e2f21e-a0b8-4173-8334-4f17bec2cb23	30000000-0000-0000-0000-000000000022	9c1137c8-afae-4589-8699-e9b548f58960	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
f8b88413-a227-4ec0-a5ba-35e5783f4b96	30000000-0000-0000-0000-000000000022	195b701b-a3f6-4c34-ab79-6fb600d7f845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
450e814a-66f9-499b-be75-1f55dc7e0e6a	30000000-0000-0000-0000-000000000022	7d1b0fbd-c91c-40bb-9fb7-8ac0ac3bc22d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
954ce0cb-b57d-4dc4-8e80-55bd21ba775d	30000000-0000-0000-0000-000000000022	92256e03-b3af-4554-aaec-1c3c234481e1	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
02791b65-e384-4c0f-94d5-3ef4a5ba9cc1	30000000-0000-0000-0000-000000000022	4b1a0e53-39be-4a85-bc03-35bc6fd74449	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
e2182bfc-058b-4093-b65d-3f2513c8a829	30000000-0000-0000-0000-000000000022	5d6efb90-cc5b-4dfa-9a1a-3119287d79b4	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
2e729e52-5ce2-4472-ac08-e6c06feea02a	30000000-0000-0000-0000-000000000022	66e70aae-bd49-4f1e-80a9-081c5c55a845	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
910ad33f-9a5a-4d0c-b9f6-9f5b18b81b00	30000000-0000-0000-0000-000000000022	5a53418c-777a-4cf5-be1a-9a31979f37ea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
700ebac7-e456-491b-9b67-05cc6f063cd3	30000000-0000-0000-0000-000000000022	782c1d4b-3534-45af-8d88-b0e70f1e0c10	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
500d59e3-15f4-4a53-882f-07d03fe9c6f8	30000000-0000-0000-0000-000000000022	02ae9f7c-5022-4b93-8c06-3d72ce00e69d	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
1535ead5-eea4-49d4-b607-80bf4673c3db	30000000-0000-0000-0000-000000000022	31f9da8d-d722-435c-8a74-a3f017d06124	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
caeca1aa-808f-4cd5-aaba-42aa68311136	30000000-0000-0000-0000-000000000022	b82c6b1f-bec5-44a5-a6d7-ec7dd623d291	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
5e1f1ad7-a7c8-4469-a773-8d122bb1072f	30000000-0000-0000-0000-000000000022	218cb2fb-1ae0-47ac-b1c1-edf425174fd5	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3e5343e4-4cf9-4b02-8c88-f7e4b11af516	30000000-0000-0000-0000-000000000022	2d607755-dcf2-440e-9c15-66b7dd65ceea	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
07c875e1-e3fc-4cf2-bc1a-7fdd8fcad189	30000000-0000-0000-0000-000000000022	92a35c95-ff26-442e-a13b-3f22818c1229	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
aa19ece6-effc-4446-a349-87798cb82ce6	30000000-0000-0000-0000-000000000022	a18a55ae-a517-462e-ae7e-e5ace2cea465	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
63a78bbb-aaf0-4a4b-8fd1-6d9b294dc0bd	30000000-0000-0000-0000-000000000022	70b14609-966e-4554-b7ea-55752a7c3868	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
3a7ff57d-9988-43fb-a100-ac7b6b6ff945	30000000-0000-0000-0000-000000000022	18123067-11a2-4dfe-bb7c-b351f5f0c624	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
c89dfc15-9085-463f-93ee-c66472737541	30000000-0000-0000-0000-000000000022	e360eb45-6c93-4e40-a24a-f86ab50cb39f	available	\N	\N	0	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07
\.


--
-- Data for Name: showtimes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.showtimes (id, movie_id, hall_id, start_at, end_at, status, created_at, updated_at, deleted_at) FROM stdin;
30000000-0000-0000-0000-000000000001	10000000-0000-0000-0000-000000000001	20000000-0000-0000-0000-000000000001	2026-12-03 16:00:00+07	2026-12-03 18:08:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000002	10000000-0000-0000-0000-000000000005	20000000-0000-0000-0000-000000000002	2026-12-03 16:30:00+07	2026-12-03 18:31:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000003	10000000-0000-0000-0000-000000000002	20000000-0000-0000-0000-000000000003	2026-12-03 17:00:00+07	2026-12-03 18:52:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000045	10000000-0000-0000-0000-000000000003	20000000-0000-0000-0000-000000000003	2026-12-06 13:30:00+07	2026-12-06 15:15:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000035	10000000-0000-0000-0000-000000000003	20000000-0000-0000-0000-000000000003	2026-12-05 13:30:00+07	2026-12-05 15:15:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000025	10000000-0000-0000-0000-000000000003	20000000-0000-0000-0000-000000000003	2026-12-04 13:30:00+07	2026-12-04 15:15:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000046	10000000-0000-0000-0000-000000000001	20000000-0000-0000-0000-000000000003	2026-12-06 18:30:00+07	2026-12-06 20:38:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000036	10000000-0000-0000-0000-000000000001	20000000-0000-0000-0000-000000000003	2026-12-05 18:30:00+07	2026-12-05 20:38:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000026	10000000-0000-0000-0000-000000000001	20000000-0000-0000-0000-000000000003	2026-12-04 18:30:00+07	2026-12-04 20:38:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000044	10000000-0000-0000-0000-000000000005	20000000-0000-0000-0000-000000000002	2026-12-06 20:30:00+07	2026-12-06 22:31:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000034	10000000-0000-0000-0000-000000000005	20000000-0000-0000-0000-000000000002	2026-12-05 20:30:00+07	2026-12-05 22:31:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000024	10000000-0000-0000-0000-000000000005	20000000-0000-0000-0000-000000000002	2026-12-04 20:30:00+07	2026-12-04 22:31:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000043	10000000-0000-0000-0000-000000000004	20000000-0000-0000-0000-000000000002	2026-12-06 16:00:00+07	2026-12-06 17:38:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000033	10000000-0000-0000-0000-000000000004	20000000-0000-0000-0000-000000000002	2026-12-05 16:00:00+07	2026-12-05 17:38:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000023	10000000-0000-0000-0000-000000000004	20000000-0000-0000-0000-000000000002	2026-12-04 16:00:00+07	2026-12-04 17:38:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000041	10000000-0000-0000-0000-000000000002	20000000-0000-0000-0000-000000000001	2026-12-06 14:00:00+07	2026-12-06 15:52:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000031	10000000-0000-0000-0000-000000000002	20000000-0000-0000-0000-000000000001	2026-12-05 14:00:00+07	2026-12-05 15:52:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000021	10000000-0000-0000-0000-000000000002	20000000-0000-0000-0000-000000000001	2026-12-04 14:00:00+07	2026-12-04 15:52:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000042	10000000-0000-0000-0000-000000000001	20000000-0000-0000-0000-000000000001	2026-12-06 19:00:00+07	2026-12-06 21:08:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000032	10000000-0000-0000-0000-000000000001	20000000-0000-0000-0000-000000000001	2026-12-05 19:00:00+07	2026-12-05 21:08:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
30000000-0000-0000-0000-000000000022	10000000-0000-0000-0000-000000000001	20000000-0000-0000-0000-000000000001	2026-12-04 19:00:00+07	2026-12-04 21:08:00+07	open	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
\.


--
-- Data for Name: tickets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tickets (id, booking_id, showtime_seat_id, price, code, status, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, email, password, full_name, phone, role, active, accepted_terms_version, created_at, updated_at, deleted_at) FROM stdin;
20000000-0000-0000-0000-000000000001	admin@cinema.local	$2a$10$MQJ202TBFfjkMG0ZA4bk9.L8Et2Urhe/7FNPdzMVcBxer.jcikyy2	Administrator	\N	admin	t	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
20000000-0000-0000-0000-000000000002	staff@cinema.local	$2a$10$7oCCV3rcoBCfJ5jKxoV9bOIt8CRkv7ygPdQlywXKEpicq2rR8CVWK	Demo Staff	\N	staff	t	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
20000000-0000-0000-0000-000000000003	customer@cinema.local	$2a$10$65Xcpzfa/q8KXA9PK0SsbeN2rIdLQGg8HW6rOkT3JjntXs.l.SBHm	Demo Customer	\N	customer	t	1	2026-12-03 15:42:29.656797+07	2026-12-03 15:42:29.656797+07	\N
\.


--
-- Name: __EFMigrationsHistory PK___EFMigrationsHistory; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."__EFMigrationsHistory"
    ADD CONSTRAINT "PK___EFMigrationsHistory" PRIMARY KEY ("MigrationId");


--
-- Name: articles PK_articles; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.articles
    ADD CONSTRAINT "PK_articles" PRIMARY KEY (id);


--
-- Name: audit_logs PK_audit_logs; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT "PK_audit_logs" PRIMARY KEY (id);


--
-- Name: batch_jobs PK_batch_jobs; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.batch_jobs
    ADD CONSTRAINT "PK_batch_jobs" PRIMARY KEY (id);


--
-- Name: booking_seats PK_booking_seats; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_seats
    ADD CONSTRAINT "PK_booking_seats" PRIMARY KEY (id);


--
-- Name: bookings PK_bookings; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT "PK_bookings" PRIMARY KEY (id);


--
-- Name: campaign_articles PK_campaign_articles; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campaign_articles
    ADD CONSTRAINT "PK_campaign_articles" PRIMARY KEY (campaign_id, article_id);


--
-- Name: campaign_combos PK_campaign_combos; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campaign_combos
    ADD CONSTRAINT "PK_campaign_combos" PRIMARY KEY (campaign_id, combo_id);


--
-- Name: campaigns PK_campaigns; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campaigns
    ADD CONSTRAINT "PK_campaigns" PRIMARY KEY (id);


--
-- Name: combo_order_items PK_combo_order_items; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.combo_order_items
    ADD CONSTRAINT "PK_combo_order_items" PRIMARY KEY (id);


--
-- Name: combo_orders PK_combo_orders; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.combo_orders
    ADD CONSTRAINT "PK_combo_orders" PRIMARY KEY (id);


--
-- Name: concession_items PK_concession_items; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.concession_items
    ADD CONSTRAINT "PK_concession_items" PRIMARY KEY (id);


--
-- Name: daily_aggregates PK_daily_aggregates; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_aggregates
    ADD CONSTRAINT "PK_daily_aggregates" PRIMARY KEY (id);


--
-- Name: discount_codes PK_discount_codes; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discount_codes
    ADD CONSTRAINT "PK_discount_codes" PRIMARY KEY (id);


--
-- Name: discount_redemptions PK_discount_redemptions; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discount_redemptions
    ADD CONSTRAINT "PK_discount_redemptions" PRIMARY KEY (id);


--
-- Name: halls PK_halls; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.halls
    ADD CONSTRAINT "PK_halls" PRIMARY KEY (id);


--
-- Name: movies PK_movies; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movies
    ADD CONSTRAINT "PK_movies" PRIMARY KEY (id);


--
-- Name: notification_preferences PK_notification_preferences; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_preferences
    ADD CONSTRAINT "PK_notification_preferences" PRIMARY KEY (id);


--
-- Name: password_reset_tokens PK_password_reset_tokens; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT "PK_password_reset_tokens" PRIMARY KEY (id);


--
-- Name: payments PK_payments; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT "PK_payments" PRIMARY KEY (id);


--
-- Name: pricing_rules PK_pricing_rules; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pricing_rules
    ADD CONSTRAINT "PK_pricing_rules" PRIMARY KEY (id);


--
-- Name: refresh_tokens PK_refresh_tokens; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT "PK_refresh_tokens" PRIMARY KEY (id);


--
-- Name: seat_base_prices PK_seat_base_prices; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seat_base_prices
    ADD CONSTRAINT "PK_seat_base_prices" PRIMARY KEY (seat_type);


--
-- Name: seats PK_seats; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seats
    ADD CONSTRAINT "PK_seats" PRIMARY KEY (id);


--
-- Name: showtime_seats PK_showtime_seats; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.showtime_seats
    ADD CONSTRAINT "PK_showtime_seats" PRIMARY KEY (id);


--
-- Name: showtimes PK_showtimes; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.showtimes
    ADD CONSTRAINT "PK_showtimes" PRIMARY KEY (id);


--
-- Name: tickets PK_tickets; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT "PK_tickets" PRIMARY KEY (id);


--
-- Name: users PK_users; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "PK_users" PRIMARY KEY (id);


--
-- Name: IX_articles_author_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_articles_author_id" ON public.articles USING btree (author_id);


--
-- Name: IX_articles_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_articles_slug" ON public.articles USING btree (slug) WHERE (deleted_at IS NULL);


--
-- Name: IX_booking_seats_booking_id_showtime_seat_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_booking_seats_booking_id_showtime_seat_id" ON public.booking_seats USING btree (booking_id, showtime_seat_id);


--
-- Name: IX_bookings_discount_code_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_bookings_discount_code_id" ON public.bookings USING btree (discount_code_id);


--
-- Name: IX_bookings_idempotency_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_bookings_idempotency_key" ON public.bookings USING btree (idempotency_key) WHERE ((status = 'pending'::text) AND (idempotency_key IS NOT NULL));


--
-- Name: IX_bookings_payment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_bookings_payment_id" ON public.bookings USING btree (payment_id) WHERE (payment_id IS NOT NULL);


--
-- Name: IX_bookings_showtime_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_bookings_showtime_id" ON public.bookings USING btree (showtime_id);


--
-- Name: IX_bookings_user_id_showtime_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_bookings_user_id_showtime_id" ON public.bookings USING btree (user_id, showtime_id) WHERE (status = 'pending'::text);


--
-- Name: IX_campaign_articles_article_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_campaign_articles_article_id" ON public.campaign_articles USING btree (article_id);


--
-- Name: IX_campaign_combos_combo_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_campaign_combos_combo_id" ON public.campaign_combos USING btree (combo_id);


--
-- Name: IX_combo_order_items_combo_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_combo_order_items_combo_id" ON public.combo_order_items USING btree (combo_id);


--
-- Name: IX_combo_order_items_combo_order_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_combo_order_items_combo_order_id" ON public.combo_order_items USING btree (combo_order_id);


--
-- Name: IX_combo_orders_booking_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_combo_orders_booking_id" ON public.combo_orders USING btree (booking_id);


--
-- Name: IX_combo_orders_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_combo_orders_user_id" ON public.combo_orders USING btree (user_id);


--
-- Name: IX_daily_aggregates_report_date; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_daily_aggregates_report_date" ON public.daily_aggregates USING btree (report_date);


--
-- Name: IX_discount_codes_campaign_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_discount_codes_campaign_id" ON public.discount_codes USING btree (campaign_id);


--
-- Name: IX_discount_codes_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_discount_codes_code" ON public.discount_codes USING btree (code) WHERE (deleted_at IS NULL);


--
-- Name: IX_discount_redemptions_discount_code_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_discount_redemptions_discount_code_id" ON public.discount_redemptions USING btree (discount_code_id);


--
-- Name: IX_discount_redemptions_user_id_discount_code_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_discount_redemptions_user_id_discount_code_id" ON public.discount_redemptions USING btree (user_id, discount_code_id);


--
-- Name: IX_halls_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_halls_name" ON public.halls USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IX_movies_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_movies_status" ON public.movies USING btree (status);


--
-- Name: IX_notification_preferences_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_notification_preferences_user_id" ON public.notification_preferences USING btree (user_id);


--
-- Name: IX_password_reset_tokens_token_hash; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_password_reset_tokens_token_hash" ON public.password_reset_tokens USING btree (token_hash);


--
-- Name: IX_password_reset_tokens_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_password_reset_tokens_user_id" ON public.password_reset_tokens USING btree (user_id);


--
-- Name: IX_payments_booking_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_payments_booking_id" ON public.payments USING btree (booking_id) WHERE (status = 'paid'::text);


--
-- Name: IX_payments_provider_txn_ref; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_payments_provider_txn_ref" ON public.payments USING btree (provider, txn_ref);


--
-- Name: IX_refresh_tokens_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_refresh_tokens_user_id" ON public.refresh_tokens USING btree (user_id);


--
-- Name: IX_seats_hall_id_row_label_col_number; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_seats_hall_id_row_label_col_number" ON public.seats USING btree (hall_id, row_label, col_number);


--
-- Name: IX_showtime_seats_seat_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_showtime_seats_seat_id" ON public.showtime_seats USING btree (seat_id);


--
-- Name: IX_showtime_seats_showtime_id_seat_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_showtime_seats_showtime_id_seat_id" ON public.showtime_seats USING btree (showtime_id, seat_id);


--
-- Name: IX_showtimes_hall_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_showtimes_hall_id" ON public.showtimes USING btree (hall_id);


--
-- Name: IX_showtimes_movie_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_showtimes_movie_id" ON public.showtimes USING btree (movie_id);


--
-- Name: IX_tickets_booking_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IX_tickets_booking_id" ON public.tickets USING btree (booking_id);


--
-- Name: IX_tickets_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_tickets_code" ON public.tickets USING btree (code);


--
-- Name: IX_tickets_showtime_seat_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_tickets_showtime_seat_id" ON public.tickets USING btree (showtime_seat_id);


--
-- Name: IX_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "IX_users_email" ON public.users USING btree (email) WHERE (deleted_at IS NULL);


--
-- Name: articles FK_articles_users_author_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.articles
    ADD CONSTRAINT "FK_articles_users_author_id" FOREIGN KEY (author_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: booking_seats FK_booking_seats_bookings_booking_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.booking_seats
    ADD CONSTRAINT "FK_booking_seats_bookings_booking_id" FOREIGN KEY (booking_id) REFERENCES public.bookings(id) ON DELETE CASCADE;


--
-- Name: bookings FK_bookings_discount_codes_discount_code_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT "FK_bookings_discount_codes_discount_code_id" FOREIGN KEY (discount_code_id) REFERENCES public.discount_codes(id) ON DELETE SET NULL;


--
-- Name: bookings FK_bookings_showtimes_showtime_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT "FK_bookings_showtimes_showtime_id" FOREIGN KEY (showtime_id) REFERENCES public.showtimes(id) ON DELETE RESTRICT;


--
-- Name: bookings FK_bookings_users_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT "FK_bookings_users_user_id" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: campaign_articles FK_campaign_articles_articles_article_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campaign_articles
    ADD CONSTRAINT "FK_campaign_articles_articles_article_id" FOREIGN KEY (article_id) REFERENCES public.articles(id) ON DELETE CASCADE;


--
-- Name: campaign_articles FK_campaign_articles_campaigns_campaign_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campaign_articles
    ADD CONSTRAINT "FK_campaign_articles_campaigns_campaign_id" FOREIGN KEY (campaign_id) REFERENCES public.campaigns(id) ON DELETE CASCADE;


--
-- Name: campaign_combos FK_campaign_combos_campaigns_campaign_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campaign_combos
    ADD CONSTRAINT "FK_campaign_combos_campaigns_campaign_id" FOREIGN KEY (campaign_id) REFERENCES public.campaigns(id) ON DELETE CASCADE;


--
-- Name: campaign_combos FK_campaign_combos_concession_items_combo_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campaign_combos
    ADD CONSTRAINT "FK_campaign_combos_concession_items_combo_id" FOREIGN KEY (combo_id) REFERENCES public.concession_items(id) ON DELETE CASCADE;


--
-- Name: combo_order_items FK_combo_order_items_combo_orders_combo_order_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.combo_order_items
    ADD CONSTRAINT "FK_combo_order_items_combo_orders_combo_order_id" FOREIGN KEY (combo_order_id) REFERENCES public.combo_orders(id) ON DELETE CASCADE;


--
-- Name: combo_order_items FK_combo_order_items_concession_items_combo_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.combo_order_items
    ADD CONSTRAINT "FK_combo_order_items_concession_items_combo_id" FOREIGN KEY (combo_id) REFERENCES public.concession_items(id) ON DELETE RESTRICT;


--
-- Name: combo_orders FK_combo_orders_bookings_booking_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.combo_orders
    ADD CONSTRAINT "FK_combo_orders_bookings_booking_id" FOREIGN KEY (booking_id) REFERENCES public.bookings(id) ON DELETE RESTRICT;


--
-- Name: combo_orders FK_combo_orders_users_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.combo_orders
    ADD CONSTRAINT "FK_combo_orders_users_user_id" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: discount_codes FK_discount_codes_campaigns_campaign_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discount_codes
    ADD CONSTRAINT "FK_discount_codes_campaigns_campaign_id" FOREIGN KEY (campaign_id) REFERENCES public.campaigns(id) ON DELETE SET NULL;


--
-- Name: discount_redemptions FK_discount_redemptions_discount_codes_discount_code_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discount_redemptions
    ADD CONSTRAINT "FK_discount_redemptions_discount_codes_discount_code_id" FOREIGN KEY (discount_code_id) REFERENCES public.discount_codes(id) ON DELETE RESTRICT;


--
-- Name: discount_redemptions FK_discount_redemptions_users_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discount_redemptions
    ADD CONSTRAINT "FK_discount_redemptions_users_user_id" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: notification_preferences FK_notification_preferences_users_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_preferences
    ADD CONSTRAINT "FK_notification_preferences_users_user_id" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: password_reset_tokens FK_password_reset_tokens_users_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT "FK_password_reset_tokens_users_user_id" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: payments FK_payments_bookings_booking_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT "FK_payments_bookings_booking_id" FOREIGN KEY (booking_id) REFERENCES public.bookings(id) ON DELETE RESTRICT;


--
-- Name: refresh_tokens FK_refresh_tokens_users_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT "FK_refresh_tokens_users_user_id" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: seats FK_seats_halls_hall_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seats
    ADD CONSTRAINT "FK_seats_halls_hall_id" FOREIGN KEY (hall_id) REFERENCES public.halls(id) ON DELETE CASCADE;


--
-- Name: showtime_seats FK_showtime_seats_seats_seat_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.showtime_seats
    ADD CONSTRAINT "FK_showtime_seats_seats_seat_id" FOREIGN KEY (seat_id) REFERENCES public.seats(id) ON DELETE RESTRICT;


--
-- Name: showtime_seats FK_showtime_seats_showtimes_showtime_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.showtime_seats
    ADD CONSTRAINT "FK_showtime_seats_showtimes_showtime_id" FOREIGN KEY (showtime_id) REFERENCES public.showtimes(id) ON DELETE CASCADE;


--
-- Name: showtimes FK_showtimes_halls_hall_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.showtimes
    ADD CONSTRAINT "FK_showtimes_halls_hall_id" FOREIGN KEY (hall_id) REFERENCES public.halls(id) ON DELETE RESTRICT;


--
-- Name: showtimes FK_showtimes_movies_movie_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.showtimes
    ADD CONSTRAINT "FK_showtimes_movies_movie_id" FOREIGN KEY (movie_id) REFERENCES public.movies(id) ON DELETE RESTRICT;


--
-- Name: tickets FK_tickets_bookings_booking_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT "FK_tickets_bookings_booking_id" FOREIGN KEY (booking_id) REFERENCES public.bookings(id) ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict Prw6dAXejG9WxIId9CGYMeyDEuUGvy5V6535WQmyK8Bn0huyXtIPHMipPc12X9O

