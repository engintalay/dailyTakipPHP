--
-- PostgreSQL database dump
--

SET statement_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET client_min_messages = warning;

--
-- Name: plpgsql; Type: EXTENSION; Schema: -; Owner: 
--

CREATE EXTENSION IF NOT EXISTS plpgsql WITH SCHEMA pg_catalog;


--
-- Name: EXTENSION plpgsql; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION plpgsql IS 'PL/pgSQL procedural language';


SET search_path = public, pg_catalog;

SET default_tablespace = '';

SET default_with_oids = false;

--
-- Name: attendances; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE attendances (
    id character varying(50) NOT NULL,
    project_id integer NOT NULL,
    user_id character varying(50) NOT NULL,
    date date NOT NULL,
    present boolean DEFAULT true,
    note text DEFAULT ''::text,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.attendances OWNER TO dailytakip_user;

--
-- Name: coordinator_manager; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE coordinator_manager (
    coordinator_user_id character varying(50) NOT NULL,
    manager_user_id character varying(50) NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.coordinator_manager OWNER TO dailytakip_user;

--
-- Name: daily_notes; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE daily_notes (
    id character varying(50) NOT NULL,
    project_id integer NOT NULL,
    user_id character varying(50) NOT NULL,
    date date NOT NULL,
    content text NOT NULL,
    tags text DEFAULT ''::text,
    jira_link text DEFAULT ''::text,
    files text DEFAULT '[]'::text,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.daily_notes OWNER TO dailytakip_user;

--
-- Name: daily_statuses; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE daily_statuses (
    id character varying(50) NOT NULL,
    project_id integer NOT NULL,
    user_id character varying(50) NOT NULL,
    date date NOT NULL,
    type character varying(20) NOT NULL,
    note text DEFAULT ''::text,
    created_at timestamp without time zone DEFAULT now(),
    CONSTRAINT daily_statuses_type_check CHECK (((type)::text = ANY ((ARRAY['OFFICE'::character varying, 'REMOTE'::character varying, 'LEAVE'::character varying, 'HOLIDAY'::character varying, 'SICK'::character varying])::text[])))
);


ALTER TABLE public.daily_statuses OWNER TO dailytakip_user;

--
-- Name: evaluation_criteria; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE evaluation_criteria (
    id character varying(50) NOT NULL,
    project_id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text DEFAULT ''::text,
    weight integer DEFAULT 0 NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.evaluation_criteria OWNER TO dailytakip_user;

--
-- Name: evaluation_periods; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE evaluation_periods (
    id character varying(50) NOT NULL,
    project_id integer NOT NULL,
    name character varying(255) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.evaluation_periods OWNER TO dailytakip_user;

--
-- Name: evaluations; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE evaluations (
    id character varying(50) NOT NULL,
    project_id integer NOT NULL,
    user_id character varying(50) NOT NULL,
    period_id character varying(50) NOT NULL,
    scores text NOT NULL,
    notes text DEFAULT ''::text,
    evaluated_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.evaluations OWNER TO dailytakip_user;

--
-- Name: holidays; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE holidays (
    id integer NOT NULL,
    project_id integer,
    date date NOT NULL,
    name character varying(255) NOT NULL,
    is_global boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.holidays OWNER TO dailytakip_user;

--
-- Name: holidays_id_seq; Type: SEQUENCE; Schema: public; Owner: dailytakip_user
--

CREATE SEQUENCE holidays_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.holidays_id_seq OWNER TO dailytakip_user;

--
-- Name: holidays_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dailytakip_user
--

ALTER SEQUENCE holidays_id_seq OWNED BY holidays.id;


--
-- Name: jira_tasks; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE jira_tasks (
    id character varying(50) NOT NULL,
    project_id integer NOT NULL,
    jira_link text NOT NULL,
    title text NOT NULL,
    priority character varying(10) DEFAULT 'NORMAL'::character varying NOT NULL,
    assigned_to character varying(50) DEFAULT NULL::character varying,
    assigned_at timestamp without time zone,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    created_by character varying(50) NOT NULL,
    CONSTRAINT jira_tasks_priority_check CHECK (((priority)::text = ANY ((ARRAY['LOW'::character varying, 'NORMAL'::character varying, 'HIGH'::character varying])::text[]))),
    CONSTRAINT jira_tasks_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'IN_PROGRESS'::character varying, 'COMPLETED'::character varying, 'CANCELLED'::character varying])::text[])))
);


ALTER TABLE public.jira_tasks OWNER TO dailytakip_user;

--
-- Name: on_call; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE on_call (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_id character varying(50) NOT NULL,
    date date NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.on_call OWNER TO dailytakip_user;

--
-- Name: on_call_id_seq; Type: SEQUENCE; Schema: public; Owner: dailytakip_user
--

CREATE SEQUENCE on_call_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.on_call_id_seq OWNER TO dailytakip_user;

--
-- Name: on_call_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dailytakip_user
--

ALTER SEQUENCE on_call_id_seq OWNED BY on_call.id;


--
-- Name: on_call_team; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE on_call_team (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_id character varying(50) NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.on_call_team OWNER TO dailytakip_user;

--
-- Name: on_call_team_id_seq; Type: SEQUENCE; Schema: public; Owner: dailytakip_user
--

CREATE SEQUENCE on_call_team_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.on_call_team_id_seq OWNER TO dailytakip_user;

--
-- Name: on_call_team_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dailytakip_user
--

ALTER SEQUENCE on_call_team_id_seq OWNED BY on_call_team.id;


--
-- Name: project_members; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE project_members (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_id character varying(50) NOT NULL,
    role character varying(20) NOT NULL,
    viewer_scope character varying(10) DEFAULT NULL::character varying,
    created_at timestamp without time zone DEFAULT now(),
    CONSTRAINT project_members_role_check CHECK (((role)::text = ANY ((ARRAY['PROJECT_MANAGER'::character varying, 'COORDINATOR'::character varying, 'MEMBER'::character varying, 'VIEWER'::character varying])::text[]))),
    CONSTRAINT project_members_viewer_scope_check CHECK (((viewer_scope IS NULL) OR ((viewer_scope)::text = ANY ((ARRAY['MANAGER'::character varying, 'USER'::character varying])::text[]))))
);


ALTER TABLE public.project_members OWNER TO dailytakip_user;

--
-- Name: project_members_id_seq; Type: SEQUENCE; Schema: public; Owner: dailytakip_user
--

CREATE SEQUENCE project_members_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.project_members_id_seq OWNER TO dailytakip_user;

--
-- Name: project_members_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dailytakip_user
--

ALTER SEQUENCE project_members_id_seq OWNED BY project_members.id;


--
-- Name: projects; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE projects (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.projects OWNER TO dailytakip_user;

--
-- Name: projects_id_seq; Type: SEQUENCE; Schema: public; Owner: dailytakip_user
--

CREATE SEQUENCE projects_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.projects_id_seq OWNER TO dailytakip_user;

--
-- Name: projects_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dailytakip_user
--

ALTER SEQUENCE projects_id_seq OWNED BY projects.id;


--
-- Name: todos; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE todos (
    id character varying(50) NOT NULL,
    project_id integer NOT NULL,
    parent_id character varying(50) DEFAULT NULL::character varying,
    title character varying(255) NOT NULL,
    description text DEFAULT ''::text,
    creator_id character varying(50) NOT NULL,
    assigned_to character varying(50) NOT NULL,
    status character varying(20) DEFAULT 'TODO'::character varying NOT NULL,
    priority character varying(10) DEFAULT 'NORMAL'::character varying NOT NULL,
    due_date date,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    completed_at timestamp without time zone,
    CONSTRAINT todos_priority_check CHECK (((priority)::text = ANY ((ARRAY['LOW'::character varying, 'NORMAL'::character varying, 'HIGH'::character varying])::text[]))),
    CONSTRAINT todos_status_check CHECK (((status)::text = ANY ((ARRAY['TODO'::character varying, 'IN_PROGRESS'::character varying, 'COMPLETED'::character varying, 'CANCELLED'::character varying])::text[])))
);


ALTER TABLE public.todos OWNER TO dailytakip_user;

--
-- Name: users; Type: TABLE; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE TABLE users (
    id character varying(50) NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(255) NOT NULL,
    global_role character varying(20) DEFAULT NULL::character varying,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.users OWNER TO dailytakip_user;

--
-- Name: id; Type: DEFAULT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY holidays ALTER COLUMN id SET DEFAULT nextval('holidays_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY on_call ALTER COLUMN id SET DEFAULT nextval('on_call_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY on_call_team ALTER COLUMN id SET DEFAULT nextval('on_call_team_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY project_members ALTER COLUMN id SET DEFAULT nextval('project_members_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY projects ALTER COLUMN id SET DEFAULT nextval('projects_id_seq'::regclass);


--
-- Data for Name: attendances; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY attendances (id, project_id, user_id, date, present, note, created_at) FROM stdin;
\.


--
-- Data for Name: coordinator_manager; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY coordinator_manager (coordinator_user_id, manager_user_id, created_at) FROM stdin;
\.


--
-- Data for Name: daily_notes; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY daily_notes (id, project_id, user_id, date, content, tags, jira_link, files, created_at) FROM stdin;
cmrynypfi0001gnlv32vd4xd3	1	cmryni4o40000gnsb0ce8ipf2	2026-07-24	Gibintra işinden devam ediyorum. Feride dün test yaptı serviste bir sıkıntı var gibi ona bakıcam	GIBINTRANET, İLANLİSTESİ		[]	2026-10-28 11:27:49.370863
cmryo1jww0004gnlvel56cd8e	1	cmryo0m5e0002gnlvuqurwjjz	2026-07-24	Günaydın\nMerve hanım dönüş yaptı istediğim indexi oluşturdu tebligOzet servisi yeğenbey ve nakil vasıta için 2sn lere indi. Prod deployu yapıldı.\n\nBelge görüntüleme servisi querydsl geçiş tamamlanmak üzere gün içinde test deploy edip feride hanımı bilgilendireceğim	EBELGE,		[]	2026-10-28 11:27:49.372954
cmryoi8gu0001gnyh2yns4mf9	1	cmrymq3ol0000gnf71bu5x88i	2026-07-24	Genel iş takibi, destek			[]	2026-10-28 11:27:49.373785
cmryom1lq000hgnooyudn3rnr	1	cmryob3i00003gnk8h7vs2q8i	2026-07-24	Merhaba Engin abi ben banka kati haciz düzenleme ekranında devam ediyorum Feride hanımla konuşacaklarım var onları netleştirip bu gün yarın biter diye düşünüyorum	EHACIZBANKA		[]	2026-10-28 11:27:49.374656
cmryoovlb0001gn1f1mwoj1lr	1	cmryo5wpz000ggnlvfn48oath	2026-07-24	EVDB haciz 100 bin kayıt aktarıldı. VT ekibi ile görüşelecek. Foreign keyler için görüş alınacak.	EHACIZ_YENİ		[]	2026-10-28 11:27:49.375508
cmryp6bfq0003gn1f2bms83co	1	cmryo42ek000fgnlvb4j80hsk	2026-07-24	VT ekibi ile görüşülecek. Göç scriptlerine devam edilecek.			[]	2026-10-28 11:27:49.376259
cmryp8bjl000pgn1fazqx95nt	1	cmryo885d0001gnk8fyv9zhnk	2026-07-24	Belge görüntüleme ekranı için geliştirme yapıldı. Devamı için Haktan bekleniyor. Tebliğ ekranı için geliştirmeye başlayacak.			[]	2026-10-28 11:27:49.376986
cmryp92rw000rgn1fpbnfe37w	1	cmrynrhe0000wgnwhix3mv84d	2026-07-24	Veri sözlüğü devam ediyor. Referans tablolar eklenecek. Düzeltmeler yapılıyor.			[]	2026-10-28 11:27:49.377702
cmrypadkb000tgn1fbzl97y3c	1	cmryo3747000dgnlvd0i71bs1	2026-07-24	Tebliğ zarfının eski halini geri yükleyecek. Ülke kontrolüne göre yurt dışı adresi yazdırılacak şekilde düzenleme yapılacak.			[]	2026-10-28 11:27:49.378372
cmrypbb9w000vgn1fy1avtks8	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-24	531 için istatistik devam ediyor. Brüt kazanç bilgisi olmayanlar için çalışma devam ediyor.			[]	2026-10-28 11:27:49.379114
cmrypbq57000xgn1f951wra1u	1	cmryo7spk0000gnk8tkbauba1	2026-07-24	Ebelge ekranındaki tebliğ/adres değişiklik ekranı analizi devam ediyor.			[]	2026-10-28 11:27:49.379943
cmrypyjdp0001gnd76bvz3dsy	1	cmryo3lb0000egnlvmwvz63bt	2026-07-24	Önceki gün ile aynı			[]	2026-10-28 11:27:49.380678
\.


--
-- Data for Name: daily_statuses; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY daily_statuses (id, project_id, user_id, date, type, note, created_at) FROM stdin;
\.


--
-- Data for Name: evaluation_criteria; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY evaluation_criteria (id, project_id, name, description, weight, created_at) FROM stdin;
\.


--
-- Data for Name: evaluation_periods; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY evaluation_periods (id, project_id, name, start_date, end_date, created_at) FROM stdin;
\.


--
-- Data for Name: evaluations; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY evaluations (id, project_id, user_id, period_id, scores, notes, evaluated_at, created_at) FROM stdin;
\.


--
-- Data for Name: holidays; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY holidays (id, project_id, date, name, is_global, created_at) FROM stdin;
\.


--
-- Name: holidays_id_seq; Type: SEQUENCE SET; Schema: public; Owner: dailytakip_user
--

SELECT pg_catalog.setval('holidays_id_seq', 1, false);


--
-- Data for Name: jira_tasks; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY jira_tasks (id, project_id, jira_link, title, priority, assigned_to, assigned_at, status, created_at, created_by) FROM stdin;
\.


--
-- Data for Name: on_call; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY on_call (id, project_id, user_id, date, created_at) FROM stdin;
\.


--
-- Name: on_call_id_seq; Type: SEQUENCE SET; Schema: public; Owner: dailytakip_user
--

SELECT pg_catalog.setval('on_call_id_seq', 1, false);


--
-- Data for Name: on_call_team; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY on_call_team (id, project_id, user_id, created_at) FROM stdin;
\.


--
-- Name: on_call_team_id_seq; Type: SEQUENCE SET; Schema: public; Owner: dailytakip_user
--

SELECT pg_catalog.setval('on_call_team_id_seq', 1, false);


--
-- Data for Name: project_members; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY project_members (id, project_id, user_id, role, viewer_scope, created_at) FROM stdin;
1	1	cmrymq3ol0000gnf71bu5x88i	COORDINATOR	\N	2026-10-28 11:27:49.359407
2	1	cmryni4o40000gnsb0ce8ipf2	MEMBER	\N	2026-10-28 11:27:49.36164
3	1	cmrynrhe0000wgnwhix3mv84d	MEMBER	\N	2026-10-28 11:27:49.362321
4	1	cmryo0m5e0002gnlvuqurwjjz	MEMBER	\N	2026-10-28 11:27:49.362945
5	1	cmryo3747000dgnlvd0i71bs1	MEMBER	\N	2026-10-28 11:27:49.363549
6	1	cmryo3lb0000egnlvmwvz63bt	MEMBER	\N	2026-10-28 11:27:49.364147
7	1	cmryo42ek000fgnlvb4j80hsk	MEMBER	\N	2026-10-28 11:27:49.364754
8	1	cmryo5wpz000ggnlvfn48oath	VIEWER	\N	2026-10-28 11:27:49.3653
9	1	cmryo7spk0000gnk8tkbauba1	VIEWER	\N	2026-10-28 11:27:49.365766
10	1	cmryo885d0001gnk8fyv9zhnk	MEMBER	\N	2026-10-28 11:27:49.366297
11	1	cmryo9e3s0002gnk8g4kecz0u	MEMBER	\N	2026-10-28 11:27:49.366863
12	1	cmryob3i00003gnk8h7vs2q8i	MEMBER	\N	2026-10-28 11:27:49.367943
13	1	cmryu1h1e0050gnbrk7wi6zn9	VIEWER	\N	2026-10-28 11:27:49.368526
\.


--
-- Name: project_members_id_seq; Type: SEQUENCE SET; Schema: public; Owner: dailytakip_user
--

SELECT pg_catalog.setval('project_members_id_seq', 13, true);


--
-- Data for Name: projects; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY projects (id, name, slug, is_active, created_at) FROM stdin;
1	Kovuşturma	kovusturma	t	2026-10-27 18:41:35.925764
\.


--
-- Name: projects_id_seq; Type: SEQUENCE SET; Schema: public; Owner: dailytakip_user
--

SELECT pg_catalog.setval('projects_id_seq', 1, true);


--
-- Data for Name: todos; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY todos (id, project_id, parent_id, title, description, creator_id, assigned_to, status, priority, due_date, created_at, updated_at, completed_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY users (id, name, email, password_hash, global_role, is_active, created_at) FROM stdin;
cmrymq3ol0000gnf71bu5x88i	Engin Talay (Admin)	etalay@gelirler.gov.tr	$2y$12$1GWgfclovFEUKN0nfEwDpeoRRxE8WSF0k4dtC1ZrxaOkGKpWpF1lS	COORDINATOR	t	2026-10-28 11:27:49.346497
cmryni4o40000gnsb0ce8ipf2	Şebnem Manav	smanav@gelirler.gov.tr	$2y$12$Nkz311R7/cbhMoWzhSlnsO74WXA6U4kBbMvCjNsyZ.a9T5KbI6oRq	\N	t	2026-10-28 11:27:49.349023
cmrynrhe0000wgnwhix3mv84d	Umutcan Hazır	umutcan.hazir@gelirler.gov.tr	$2y$12$2N/spXxoLv91yQH0mOLZveVp0yoQG0eU6x1PAPP3JtCjKp9EvE8qK	\N	t	2026-10-28 11:27:49.34971
cmryo0m5e0002gnlvuqurwjjz	Haktan Atamer	haktan.atamer@gelirler.gov.tr	$2y$12$IYtN8OX5W6oAAYKE/Qb9TOQrfJ3Ti2h9Yc.Mog2P1m5OEeerXYc.S	\N	t	2026-10-28 11:27:49.350549
cmryo3747000dgnlvd0i71bs1	Furkan Yılmaz	furkan.yilmaz@gelirler.gov.tr	$2y$12$TOlbTLkuwJiSd3vYsgM7B.l1LYsw9Zl3Ye9lK69ZSWyEcrnca12du	\N	t	2026-10-28 11:27:49.351348
cmryo3lb0000egnlvmwvz63bt	Yaşarcan Tak	ytak@gelirler.gov.tr	$2y$12$hSJAX659R8gJuvu5kli.WOUBfCsjCg1NqGOoEUufRIS7Wt/81xMu2	\N	t	2026-10-28 11:27:49.352117
cmryo42ek000fgnlvb4j80hsk	Murat Kazım Kanbeş	kazim.murat.kanbes@gelirler.gov.tr	$2y$12$cgGcOaIhibXJjglYQXjwjufnWV6EFu4uuVimuIc26aU0KY6yBWK7y	\N	t	2026-10-28 11:27:49.35294
cmryo5wpz000ggnlvfn48oath	Fırat Çifçi	fcifci@gelirler.gov.tr	$2y$12$tzJvB4pt/guHqKfyC7aoLeg71pSTCz0ZApMnARYFq1vO3d/HarxGa	\N	t	2026-10-28 11:27:49.353664
cmryo7spk0000gnk8tkbauba1	Feride Kepenek	feride.kepenek@gelirler.gov.tr	$2y$12$QnTe8Zbo4OPfzSoRZtq1Z.QQt2p1BKTwV5o.6iSwWRF7dKcGRfUV.	\N	t	2026-10-28 11:27:49.354513
cmryo885d0001gnk8fyv9zhnk	Ersen Gültepe	ersen.gultepe@gelirler.gov.tr	$2y$12$pK/LYTwqvZxLt4Z6jTjRCeuC9rlvtql.0/h1bBpXkUP.X6XMlG3jm	\N	t	2026-10-28 11:27:49.355199
cmryo9e3s0002gnk8g4kecz0u	Serkan Sağır	ssagir@gelirler.gov.tr	$2y$12$fswPB.kkf53FlS2DPmmTQ.N1hEmXh7OVs0A.6TmiIAMQ6jl5LuSG6	\N	t	2026-10-28 11:27:49.355868
cmryob3i00003gnk8h7vs2q8i	Ayşe Aydoğdu	ayse.aydogdu@gelirler.gov.tr	$2y$12$TvqsNGph3LPF6Mer4cWgquV7KK6t7KIHcyxttwpTPiztjN6l7/WVi	\N	t	2026-10-28 11:27:49.356652
cmryu1h1e0050gnbrk7wi6zn9	test test	test@gelirler.gov.tr	$2y$12$ayk7TXDGPyXWAqI921sdQuj3utyB8aM1wxgN7IEFN58d8Tfg49OMC	\N	t	2026-10-28 11:27:49.357455
\.


--
-- Name: attendances_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY attendances
    ADD CONSTRAINT attendances_pkey PRIMARY KEY (id);


--
-- Name: coordinator_manager_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY coordinator_manager
    ADD CONSTRAINT coordinator_manager_pkey PRIMARY KEY (coordinator_user_id, manager_user_id);


--
-- Name: daily_notes_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY daily_notes
    ADD CONSTRAINT daily_notes_pkey PRIMARY KEY (id);


--
-- Name: daily_statuses_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY daily_statuses
    ADD CONSTRAINT daily_statuses_pkey PRIMARY KEY (id);


--
-- Name: evaluation_criteria_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY evaluation_criteria
    ADD CONSTRAINT evaluation_criteria_pkey PRIMARY KEY (id);


--
-- Name: evaluation_periods_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY evaluation_periods
    ADD CONSTRAINT evaluation_periods_pkey PRIMARY KEY (id);


--
-- Name: evaluations_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY evaluations
    ADD CONSTRAINT evaluations_pkey PRIMARY KEY (id);


--
-- Name: holidays_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY holidays
    ADD CONSTRAINT holidays_pkey PRIMARY KEY (id);


--
-- Name: holidays_project_id_date_key; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY holidays
    ADD CONSTRAINT holidays_project_id_date_key UNIQUE (project_id, date);


--
-- Name: jira_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY jira_tasks
    ADD CONSTRAINT jira_tasks_pkey PRIMARY KEY (id);


--
-- Name: on_call_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY on_call
    ADD CONSTRAINT on_call_pkey PRIMARY KEY (id);


--
-- Name: on_call_project_id_date_key; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY on_call
    ADD CONSTRAINT on_call_project_id_date_key UNIQUE (project_id, date);


--
-- Name: on_call_team_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY on_call_team
    ADD CONSTRAINT on_call_team_pkey PRIMARY KEY (id);


--
-- Name: on_call_team_project_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY on_call_team
    ADD CONSTRAINT on_call_team_project_id_user_id_key UNIQUE (project_id, user_id);


--
-- Name: project_members_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY project_members
    ADD CONSTRAINT project_members_pkey PRIMARY KEY (id);


--
-- Name: project_members_project_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY project_members
    ADD CONSTRAINT project_members_project_id_user_id_key UNIQUE (project_id, user_id);


--
-- Name: projects_name_key; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY projects
    ADD CONSTRAINT projects_name_key UNIQUE (name);


--
-- Name: projects_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY projects
    ADD CONSTRAINT projects_pkey PRIMARY KEY (id);


--
-- Name: projects_slug_key; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY projects
    ADD CONSTRAINT projects_slug_key UNIQUE (slug);


--
-- Name: todos_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY todos
    ADD CONSTRAINT todos_pkey PRIMARY KEY (id);


--
-- Name: users_email_key; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users_pkey; Type: CONSTRAINT; Schema: public; Owner: dailytakip_user; Tablespace: 
--

ALTER TABLE ONLY users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_attendances_date; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_attendances_date ON attendances USING btree (date);


--
-- Name: idx_attendances_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_attendances_project ON attendances USING btree (project_id);


--
-- Name: idx_attendances_user; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_attendances_user ON attendances USING btree (user_id);


--
-- Name: idx_daily_notes_date; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_daily_notes_date ON daily_notes USING btree (date);


--
-- Name: idx_daily_notes_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_daily_notes_project ON daily_notes USING btree (project_id);


--
-- Name: idx_daily_notes_user; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_daily_notes_user ON daily_notes USING btree (user_id);


--
-- Name: idx_daily_statuses_date; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_daily_statuses_date ON daily_statuses USING btree (date);


--
-- Name: idx_daily_statuses_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_daily_statuses_project ON daily_statuses USING btree (project_id);


--
-- Name: idx_daily_statuses_user; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_daily_statuses_user ON daily_statuses USING btree (user_id);


--
-- Name: idx_evaluation_criteria_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_evaluation_criteria_project ON evaluation_criteria USING btree (project_id);


--
-- Name: idx_evaluation_periods_date; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_evaluation_periods_date ON evaluation_periods USING btree (start_date, end_date);


--
-- Name: idx_evaluation_periods_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_evaluation_periods_project ON evaluation_periods USING btree (project_id);


--
-- Name: idx_evaluations_period; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_evaluations_period ON evaluations USING btree (period_id);


--
-- Name: idx_evaluations_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_evaluations_project ON evaluations USING btree (project_id);


--
-- Name: idx_evaluations_user; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_evaluations_user ON evaluations USING btree (user_id);


--
-- Name: idx_holidays_date; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_holidays_date ON holidays USING btree (date);


--
-- Name: idx_jira_tasks_assigned; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_jira_tasks_assigned ON jira_tasks USING btree (assigned_to);


--
-- Name: idx_jira_tasks_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_jira_tasks_project ON jira_tasks USING btree (project_id);


--
-- Name: idx_jira_tasks_status; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_jira_tasks_status ON jira_tasks USING btree (status);


--
-- Name: idx_on_call_date; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_on_call_date ON on_call USING btree (date);


--
-- Name: idx_on_call_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_on_call_project ON on_call USING btree (project_id);


--
-- Name: idx_on_call_team_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_on_call_team_project ON on_call_team USING btree (project_id);


--
-- Name: idx_project_members_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_project_members_project ON project_members USING btree (project_id);


--
-- Name: idx_project_members_user; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_project_members_user ON project_members USING btree (user_id);


--
-- Name: idx_todos_assigned; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_todos_assigned ON todos USING btree (assigned_to);


--
-- Name: idx_todos_creator; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_todos_creator ON todos USING btree (creator_id);


--
-- Name: idx_todos_due_date; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_todos_due_date ON todos USING btree (due_date);


--
-- Name: idx_todos_project; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_todos_project ON todos USING btree (project_id);


--
-- Name: idx_todos_status; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_todos_status ON todos USING btree (status);


--
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_users_email ON users USING btree (email);


--
-- Name: idx_users_global_role; Type: INDEX; Schema: public; Owner: dailytakip_user; Tablespace: 
--

CREATE INDEX idx_users_global_role ON users USING btree (global_role);


--
-- Name: attendances_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY attendances
    ADD CONSTRAINT attendances_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: attendances_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY attendances
    ADD CONSTRAINT attendances_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: coordinator_manager_coordinator_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY coordinator_manager
    ADD CONSTRAINT coordinator_manager_coordinator_user_id_fkey FOREIGN KEY (coordinator_user_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: coordinator_manager_manager_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY coordinator_manager
    ADD CONSTRAINT coordinator_manager_manager_user_id_fkey FOREIGN KEY (manager_user_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: daily_notes_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY daily_notes
    ADD CONSTRAINT daily_notes_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: daily_notes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY daily_notes
    ADD CONSTRAINT daily_notes_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: daily_statuses_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY daily_statuses
    ADD CONSTRAINT daily_statuses_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: daily_statuses_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY daily_statuses
    ADD CONSTRAINT daily_statuses_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: evaluation_criteria_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY evaluation_criteria
    ADD CONSTRAINT evaluation_criteria_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: evaluation_periods_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY evaluation_periods
    ADD CONSTRAINT evaluation_periods_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: evaluations_period_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY evaluations
    ADD CONSTRAINT evaluations_period_id_fkey FOREIGN KEY (period_id) REFERENCES evaluation_periods(id) ON DELETE CASCADE;


--
-- Name: evaluations_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY evaluations
    ADD CONSTRAINT evaluations_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: evaluations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY evaluations
    ADD CONSTRAINT evaluations_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: holidays_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY holidays
    ADD CONSTRAINT holidays_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: jira_tasks_assigned_to_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY jira_tasks
    ADD CONSTRAINT jira_tasks_assigned_to_fkey FOREIGN KEY (assigned_to) REFERENCES users(id) ON DELETE SET NULL;


--
-- Name: jira_tasks_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY jira_tasks
    ADD CONSTRAINT jira_tasks_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: jira_tasks_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY jira_tasks
    ADD CONSTRAINT jira_tasks_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: on_call_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY on_call
    ADD CONSTRAINT on_call_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: on_call_team_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY on_call_team
    ADD CONSTRAINT on_call_team_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: on_call_team_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY on_call_team
    ADD CONSTRAINT on_call_team_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: on_call_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY on_call
    ADD CONSTRAINT on_call_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: project_members_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY project_members
    ADD CONSTRAINT project_members_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: project_members_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY project_members
    ADD CONSTRAINT project_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: todos_assigned_to_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY todos
    ADD CONSTRAINT todos_assigned_to_fkey FOREIGN KEY (assigned_to) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: todos_creator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY todos
    ADD CONSTRAINT todos_creator_id_fkey FOREIGN KEY (creator_id) REFERENCES users(id) ON DELETE CASCADE;


--
-- Name: todos_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY todos
    ADD CONSTRAINT todos_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES todos(id) ON DELETE SET NULL;


--
-- Name: todos_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: dailytakip_user
--

ALTER TABLE ONLY todos
    ADD CONSTRAINT todos_project_id_fkey FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;


--
-- Name: public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON SCHEMA public FROM postgres;
GRANT ALL ON SCHEMA public TO postgres;
GRANT ALL ON SCHEMA public TO PUBLIC;


--
-- Name: attendances; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE attendances FROM PUBLIC;
REVOKE ALL ON TABLE attendances FROM dailytakip_user;
GRANT ALL ON TABLE attendances TO dailytakip_user;


--
-- Name: coordinator_manager; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE coordinator_manager FROM PUBLIC;
REVOKE ALL ON TABLE coordinator_manager FROM dailytakip_user;
GRANT ALL ON TABLE coordinator_manager TO dailytakip_user;


--
-- Name: daily_notes; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE daily_notes FROM PUBLIC;
REVOKE ALL ON TABLE daily_notes FROM dailytakip_user;
GRANT ALL ON TABLE daily_notes TO dailytakip_user;


--
-- Name: daily_statuses; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE daily_statuses FROM PUBLIC;
REVOKE ALL ON TABLE daily_statuses FROM dailytakip_user;
GRANT ALL ON TABLE daily_statuses TO dailytakip_user;


--
-- Name: evaluation_criteria; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE evaluation_criteria FROM PUBLIC;
REVOKE ALL ON TABLE evaluation_criteria FROM dailytakip_user;
GRANT ALL ON TABLE evaluation_criteria TO dailytakip_user;


--
-- Name: evaluation_periods; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE evaluation_periods FROM PUBLIC;
REVOKE ALL ON TABLE evaluation_periods FROM dailytakip_user;
GRANT ALL ON TABLE evaluation_periods TO dailytakip_user;


--
-- Name: evaluations; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE evaluations FROM PUBLIC;
REVOKE ALL ON TABLE evaluations FROM dailytakip_user;
GRANT ALL ON TABLE evaluations TO dailytakip_user;


--
-- Name: holidays; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE holidays FROM PUBLIC;
REVOKE ALL ON TABLE holidays FROM dailytakip_user;
GRANT ALL ON TABLE holidays TO dailytakip_user;


--
-- Name: holidays_id_seq; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON SEQUENCE holidays_id_seq FROM PUBLIC;
REVOKE ALL ON SEQUENCE holidays_id_seq FROM dailytakip_user;
GRANT ALL ON SEQUENCE holidays_id_seq TO dailytakip_user;


--
-- Name: jira_tasks; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE jira_tasks FROM PUBLIC;
REVOKE ALL ON TABLE jira_tasks FROM dailytakip_user;
GRANT ALL ON TABLE jira_tasks TO dailytakip_user;


--
-- Name: on_call; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE on_call FROM PUBLIC;
REVOKE ALL ON TABLE on_call FROM dailytakip_user;
GRANT ALL ON TABLE on_call TO dailytakip_user;


--
-- Name: on_call_id_seq; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON SEQUENCE on_call_id_seq FROM PUBLIC;
REVOKE ALL ON SEQUENCE on_call_id_seq FROM dailytakip_user;
GRANT ALL ON SEQUENCE on_call_id_seq TO dailytakip_user;


--
-- Name: on_call_team; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE on_call_team FROM PUBLIC;
REVOKE ALL ON TABLE on_call_team FROM dailytakip_user;
GRANT ALL ON TABLE on_call_team TO dailytakip_user;


--
-- Name: on_call_team_id_seq; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON SEQUENCE on_call_team_id_seq FROM PUBLIC;
REVOKE ALL ON SEQUENCE on_call_team_id_seq FROM dailytakip_user;
GRANT ALL ON SEQUENCE on_call_team_id_seq TO dailytakip_user;


--
-- Name: project_members; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE project_members FROM PUBLIC;
REVOKE ALL ON TABLE project_members FROM dailytakip_user;
GRANT ALL ON TABLE project_members TO dailytakip_user;


--
-- Name: project_members_id_seq; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON SEQUENCE project_members_id_seq FROM PUBLIC;
REVOKE ALL ON SEQUENCE project_members_id_seq FROM dailytakip_user;
GRANT ALL ON SEQUENCE project_members_id_seq TO dailytakip_user;


--
-- Name: projects; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE projects FROM PUBLIC;
REVOKE ALL ON TABLE projects FROM dailytakip_user;
GRANT ALL ON TABLE projects TO dailytakip_user;


--
-- Name: projects_id_seq; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON SEQUENCE projects_id_seq FROM PUBLIC;
REVOKE ALL ON SEQUENCE projects_id_seq FROM dailytakip_user;
GRANT ALL ON SEQUENCE projects_id_seq TO dailytakip_user;


--
-- Name: todos; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE todos FROM PUBLIC;
REVOKE ALL ON TABLE todos FROM dailytakip_user;
GRANT ALL ON TABLE todos TO dailytakip_user;


--
-- Name: users; Type: ACL; Schema: public; Owner: dailytakip_user
--

REVOKE ALL ON TABLE users FROM PUBLIC;
REVOKE ALL ON TABLE users FROM dailytakip_user;
GRANT ALL ON TABLE users TO dailytakip_user;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public REVOKE ALL ON SEQUENCES  FROM PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public REVOKE ALL ON SEQUENCES  FROM postgres;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON SEQUENCES  TO dailytakip_user;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public REVOKE ALL ON TABLES  FROM PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public REVOKE ALL ON TABLES  FROM postgres;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON TABLES  TO dailytakip_user;


--
-- PostgreSQL database dump complete
--

