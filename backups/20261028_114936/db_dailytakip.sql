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
9a4b1bb6-cbe9-4250-b768-57c6a9f1dc5a	1	cmrymq3ol0000gnf71bu5x88i	2026-07-24	t		2026-10-28 11:31:38.415747
66cd8d62-8907-45d1-be0f-6791006ed604	1	cmryni4o40000gnsb0ce8ipf2	2026-07-22	t		2026-10-28 11:31:38.417799
9c1aa639-6035-4faf-8f78-15894d99c934	1	cmryni4o40000gnsb0ce8ipf2	2026-07-23	t		2026-10-28 11:31:38.418624
c95f4a0c-1720-4689-ad13-5b9c6f69bf09	1	cmryni4o40000gnsb0ce8ipf2	2026-07-24	t		2026-10-28 11:31:38.419465
618a0a9d-2d95-4dcb-871f-6acc3d171ec9	1	cmryo0m5e0002gnlvuqurwjjz	2026-07-24	t		2026-10-28 11:31:38.420499
37a05183-2f95-45fe-be93-fa717c3917b9	1	cmrynrhe0000wgnwhix3mv84d	2026-07-24	t		2026-10-28 11:31:38.421317
8d96cee0-ceee-4f97-ac7b-e8c5333525a2	1	cmryo5wpz000ggnlvfn48oath	2026-07-24	t		2026-10-28 11:31:38.422032
d3211723-fe67-4b8a-a175-a8cd12db5dc5	1	cmryo5wpz000ggnlvfn48oath	2026-07-23	t		2026-10-28 11:31:38.422658
ec957444-f83d-4be2-9f7e-9cb55bee95ed	1	cmryo5wpz000ggnlvfn48oath	2026-07-22	t		2026-10-28 11:31:38.42351
2e29facf-36a6-49c7-ad68-8abb6c291609	1	cmryo5wpz000ggnlvfn48oath	2026-07-21	t		2026-10-28 11:31:38.4243
8f1f7e4a-ff85-49c9-85fc-f0e755e12891	1	cmryo5wpz000ggnlvfn48oath	2026-07-20	t		2026-10-28 11:31:38.425112
a6299ecd-dcf0-4970-ad6a-9695374f8029	1	cmryo5wpz000ggnlvfn48oath	2026-07-19	t		2026-10-28 11:31:38.425824
41c0d598-45b1-413d-bee8-8db4acf9043c	1	cmryo885d0001gnk8fyv9zhnk	2026-07-19	f		2026-10-28 11:31:38.42653
ffbb0af5-c5cb-4966-a40f-c629e5d74579	1	cmryo885d0001gnk8fyv9zhnk	2026-07-20	t		2026-10-28 11:31:38.427247
3df6a5d4-64f1-4a39-95ef-3db5dba73c88	1	cmryo885d0001gnk8fyv9zhnk	2026-07-21	t		2026-10-28 11:31:38.428481
680940a7-0797-432c-80da-41efd4f84b06	1	cmryo885d0001gnk8fyv9zhnk	2026-07-22	t		2026-10-28 11:31:38.429171
6a40d4bd-fc4a-4ed1-8330-9b4636fe561d	1	cmryo885d0001gnk8fyv9zhnk	2026-07-23	t		2026-10-28 11:31:38.429883
c48d5414-0da3-4087-b1a7-3dda97d9a9b0	1	cmryo885d0001gnk8fyv9zhnk	2026-07-24	t		2026-10-28 11:31:38.430619
1487834c-58cb-4051-81bd-1c2e2d6a5c82	1	cmryu1h1e0050gnbrk7wi6zn9	2026-07-24	t		2026-10-28 11:31:38.431363
868900a8-7ad2-467e-9002-240f62670d5c	1	cmrynrhe0000wgnwhix3mv84d	2026-07-22	t		2026-10-28 11:31:38.432119
a4cdfc67-be72-4387-8944-4eba64c08dcb	1	cmrynrhe0000wgnwhix3mv84d	2026-07-20	t		2026-10-28 11:31:38.432845
4bd4c3cc-b532-4283-80b1-1e3a68050b7f	1	cmryo42ek000fgnlvb4j80hsk	2026-07-24	t		2026-10-28 11:31:38.433559
e3a8cc9b-e39f-4311-b145-43114aa76b82	1	cmryob3i00003gnk8h7vs2q8i	2026-07-24	t		2026-10-28 11:31:38.434299
953efbf6-e29c-4f1e-a293-6e5638a51df1	1	cmryo3747000dgnlvd0i71bs1	2026-07-24	t		2026-10-28 11:31:38.434953
6d9a3289-407c-4ba7-8111-300bf8d2c63c	1	cmryo3lb0000egnlvmwvz63bt	2026-07-24	t		2026-10-28 11:31:38.435681
3133eb0c-d101-49a6-a30c-42f5cdd0ed3f	1	cmryo7spk0000gnk8tkbauba1	2026-07-24	t		2026-10-28 11:31:38.436511
eba6c708-0ff7-4025-a0a2-bc4015716e36	1	cmrymq3ol0000gnf71bu5x88i	2026-07-27	t		2026-10-28 11:31:38.437247
b56faa2b-ebde-471a-9c45-87772c144fd5	1	cmryo42ek000fgnlvb4j80hsk	2026-07-27	t		2026-10-28 11:31:38.437968
3d399cd7-0fbc-441d-b2ec-ec6a750ddd44	1	cmryo3747000dgnlvd0i71bs1	2026-07-27	t		2026-10-28 11:31:38.438852
79068775-309b-4038-beb7-8d09a310bde5	1	cmryo7spk0000gnk8tkbauba1	2026-07-27	t		2026-10-28 11:31:38.439628
220d188c-bf08-4d7b-88fb-10f822e633b7	1	cmryo3lb0000egnlvmwvz63bt	2026-07-27	t		2026-10-28 11:31:38.440371
1b88f366-df40-46d8-8ef1-72aa17ea49e1	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-27	t		2026-10-28 11:31:38.441081
e5e08b29-2731-477a-84f6-b99492570d12	1	cmryo885d0001gnk8fyv9zhnk	2026-07-27	t		2026-10-28 11:31:38.441853
8578e208-81ce-4d3a-905e-7938ec66e82f	1	cmryni4o40000gnsb0ce8ipf2	2026-07-27	t		2026-10-28 11:31:38.442686
3a3935bf-0281-4fda-ab8d-313523b8c54c	1	cmryu1h1e0050gnbrk7wi6zn9	2026-07-27	t		2026-10-28 11:31:38.443634
bb103661-7ec8-4fc3-ba5e-9c290f0ad214	1	cmryo7spk0000gnk8tkbauba1	2026-07-28	t		2026-10-28 11:31:38.444624
841853f6-d9c3-4355-8ea1-f35288bc760a	1	cmryo42ek000fgnlvb4j80hsk	2026-07-28	t		2026-10-28 11:31:38.445305
0c2d533b-b031-4c4f-b5df-3d7e39d16c25	1	cmrymq3ol0000gnf71bu5x88i	2026-07-28	t		2026-10-28 11:31:38.446241
cce897f1-fd36-4252-9382-28a742e66a51	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-28	t		2026-10-28 11:31:38.446981
4ea395e9-3aff-47fd-8a79-38be89d6a78b	1	cmryo885d0001gnk8fyv9zhnk	2026-07-28	t		2026-10-28 11:31:38.447744
d55e54b8-d0cd-4ddf-9106-779c68258088	1	cmryo3747000dgnlvd0i71bs1	2026-07-28	t		2026-10-28 11:31:38.448582
041874b8-959e-428f-8e5b-8ef0dccd879b	1	cmryo42ek000fgnlvb4j80hsk	2026-07-29	t		2026-10-28 11:31:38.449448
c33b9b2f-7908-4120-9755-eab7e8b67831	1	cmryo7spk0000gnk8tkbauba1	2026-07-29	t		2026-10-28 11:31:38.450164
bab7a7c0-ee8a-4252-be58-3b1f3af5833c	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-29	t		2026-10-28 11:31:38.450946
a5cb008b-cf1f-495f-8cd7-15d8b2e16005	1	cmryo885d0001gnk8fyv9zhnk	2026-07-29	t		2026-10-28 11:31:38.451684
4be00d87-566b-40ed-b237-40442dc658e3	1	cmrynrhe0000wgnwhix3mv84d	2026-07-29	t		2026-10-28 11:31:38.452422
fd19e350-de91-46ae-981a-8fefef48aeda	1	cmrymq3ol0000gnf71bu5x88i	2026-07-29	t		2026-10-28 11:31:38.45305
ccd81f16-8ad4-4aa3-862b-91cd3e5a4589	1	cmryo3747000dgnlvd0i71bs1	2026-07-29	t		2026-10-28 11:31:38.453714
6be453a7-13b8-4ace-a208-0e77f2bf2b7d	1	cmryo7spk0000gnk8tkbauba1	2026-07-30	t		2026-10-28 11:31:38.454476
8a85884d-ef9f-4551-8465-4ba90825fc2e	1	cmryo42ek000fgnlvb4j80hsk	2026-07-30	t		2026-10-28 11:31:38.455234
f0a02ded-645c-4300-b39d-4089de1d4224	1	cmrynrhe0000wgnwhix3mv84d	2026-07-30	t		2026-10-28 11:31:38.456019
73918b81-2533-4c85-9368-43a6bb8be761	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-30	t		2026-10-28 11:31:38.456745
d70291d0-b23f-4f81-afa7-995d61ee8235	1	cmrymq3ol0000gnf71bu5x88i	2026-07-30	t		2026-10-28 11:31:38.457507
4b665f67-2241-4f56-b3ec-82dcd96674c8	1	cmryo885d0001gnk8fyv9zhnk	2026-07-30	t		2026-10-28 11:31:38.458232
65715b02-954d-4e0d-ae49-aa1bba3ed892	1	cmryo3747000dgnlvd0i71bs1	2026-07-30	t		2026-10-28 11:31:38.458879
918d0979-6d15-442d-9664-c8a5ee609c2a	1	cmryo3747000dgnlvd0i71bs1	2026-07-31	t		2026-10-28 11:31:38.459579
5fecbf54-1e95-45ae-b1a6-a44789c785e2	1	cmryo42ek000fgnlvb4j80hsk	2026-07-31	t		2026-10-28 11:31:38.460328
88f7bd10-ca76-4254-8868-cd73bafe2fb3	1	cmryni4o40000gnsb0ce8ipf2	2026-07-31	t		2026-10-28 11:31:38.461055
0d00bf5a-7e51-47c3-87a0-9d1312c0d410	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-31	t		2026-10-28 11:31:38.461862
e7b01289-9684-4f9f-9d9a-b2da878e7f69	1	cmryo885d0001gnk8fyv9zhnk	2026-07-31	t		2026-10-28 11:31:38.462638
7aed886c-2f13-4c2a-9ed7-31a18007fbc0	1	cmrynrhe0000wgnwhix3mv84d	2026-07-31	t		2026-10-28 11:31:38.463379
eb5c4c86-6bb4-4a3b-9e6a-f8f72c5d1e52	1	cmrymq3ol0000gnf71bu5x88i	2026-07-31	t		2026-10-28 11:31:38.464107
d843fb6d-db37-4456-8c2f-a65be38c7515	1	cmryni4o40000gnsb0ce8ipf2	2026-07-30	t		2026-10-28 11:31:38.464742
637c9cd2-60d9-451f-8476-07755b384779	1	cmryni4o40000gnsb0ce8ipf2	2026-07-29	t		2026-10-28 11:31:38.465356
b582574b-59ec-4660-85e8-bfb9022b2908	1	cmryni4o40000gnsb0ce8ipf2	2026-07-28	t		2026-10-28 11:31:38.466097
7ab43471-3ceb-4f1c-8230-31539086f8f2	1	cmryo42ek000fgnlvb4j80hsk	2026-08-03	t		2026-10-28 11:31:38.466875
a3aa7623-6b06-44c3-8546-a64dce0398fe	1	cmryo7spk0000gnk8tkbauba1	2026-08-03	t		2026-10-28 11:31:38.46765
c6b15f37-953e-48fb-ab41-6c108057b8d3	1	cmrymq3ol0000gnf71bu5x88i	2026-08-03	t		2026-10-28 11:31:38.468448
da0005d2-f74b-4183-a10a-f23b5a77037a	1	cmryo3747000dgnlvd0i71bs1	2026-08-03	t		2026-10-28 11:31:38.469133
d1b161bb-b0c8-46a3-bd7e-cc664b5ed607	1	cmrynrhe0000wgnwhix3mv84d	2026-08-03	t		2026-10-28 11:31:38.469816
9c3944c3-f240-4d43-83d3-d40c7ac1f604	1	cmryo885d0001gnk8fyv9zhnk	2026-08-03	t		2026-10-28 11:31:38.47055
2eda0a50-78d5-4087-8430-5effd848cfb9	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-03	t		2026-10-28 11:31:38.471343
b35380f6-2454-4d2e-99cb-a3487f455f19	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-03	t		2026-10-28 11:31:38.473259
c53bbdde-b544-4f0c-b14f-e87c0aaf55d8	1	cmryob3i00003gnk8h7vs2q8i	2026-08-03	t		2026-10-28 11:31:38.474018
fd2b962f-a849-45a1-b509-d46d84813a65	1	cmryo885d0001gnk8fyv9zhnk	2026-08-04	t		2026-10-28 11:31:38.47474
317f0098-65a3-4ac3-b33c-1c6fdd1dc354	1	cmryo42ek000fgnlvb4j80hsk	2026-08-04	t		2026-10-28 11:31:38.475523
9dc3c2bc-6ae9-4747-b536-8b4b36f90e79	1	cmryo3747000dgnlvd0i71bs1	2026-08-04	t		2026-10-28 11:31:38.476214
49147eee-f07a-42b3-b22b-667909a1a872	1	cmrymq3ol0000gnf71bu5x88i	2026-08-04	t		2026-10-28 11:31:38.477016
7551259e-0040-4f30-b3c2-4fabae81d629	1	cmryni4o40000gnsb0ce8ipf2	2026-08-04	t		2026-10-28 11:31:38.477692
f02aeff5-02eb-4721-bf3f-7b8fe42ca962	1	cmryo5wpz000ggnlvfn48oath	2026-08-04	t		2026-10-28 11:31:38.478385
9123c96d-657b-468c-9f7f-c72aa013b657	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-04	t		2026-10-28 11:31:38.479131
76908a52-4209-4801-b157-f332a1080b3e	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-04	t		2026-10-28 11:31:38.479875
257cc00e-8a38-4ed8-8de0-67fad4fb3093	1	cmrynrhe0000wgnwhix3mv84d	2026-08-04	t		2026-10-28 11:31:38.480615
a0178b7a-5307-4bef-858f-2ed0ae65ad88	1	cmryo7spk0000gnk8tkbauba1	2026-08-04	t		2026-10-28 11:31:38.481366
2598bae9-ba87-40f1-bedd-352138eeaaea	1	cmryob3i00003gnk8h7vs2q8i	2026-08-04	t		2026-10-28 11:31:38.482155
b1ba4ac2-f50c-420c-93e9-00a93f7943f6	1	cmryo7spk0000gnk8tkbauba1	2026-08-05	t		2026-10-28 11:31:38.482915
d9bd52f6-515d-4639-9b38-62f16fadec43	1	cmryo3747000dgnlvd0i71bs1	2026-08-05	t		2026-10-28 11:31:38.483602
481df525-6523-4717-8f8e-9a3a12822453	1	cmryo885d0001gnk8fyv9zhnk	2026-08-05	t		2026-10-28 11:31:38.484243
cf730a0a-88c4-4fb9-8c00-e07117dc6b51	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-05	t		2026-10-28 11:31:38.48508
4e65dcad-1005-4f34-b45d-877dfce248e7	1	cmryo42ek000fgnlvb4j80hsk	2026-08-05	t		2026-10-28 11:31:38.485853
d12076f6-2cd5-45eb-a744-d9640b173508	1	cmrynrhe0000wgnwhix3mv84d	2026-08-05	t		2026-10-28 11:31:38.486595
c5642a93-80e6-4abc-ad94-ad54fb4d6e6b	1	cmrymq3ol0000gnf71bu5x88i	2026-08-05	t		2026-10-28 11:31:38.487465
4a8f7b12-4f08-4bdf-98e4-87b5f14c4c48	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-05	t		2026-10-28 11:31:38.48826
ef3868dd-3d61-44d6-a368-9d96106b8976	1	cmryo5wpz000ggnlvfn48oath	2026-08-05	t		2026-10-28 11:31:38.489115
0d9893c9-34a9-4637-a7d7-9dfa16f1fba2	1	cmryo7spk0000gnk8tkbauba1	2026-08-06	t		2026-10-28 11:31:38.489903
203dc237-95eb-4d30-852a-eb1b3bcc8a15	1	cmryo3747000dgnlvd0i71bs1	2026-08-06	t		2026-10-28 11:31:38.490653
21426800-6cfa-4ea2-8c5d-3fb2575f21b8	1	cmryo885d0001gnk8fyv9zhnk	2026-08-06	t		2026-10-28 11:31:38.491463
a41e92cc-1094-4630-aa3b-1be088bf912e	1	cmrynrhe0000wgnwhix3mv84d	2026-08-06	t		2026-10-28 11:31:38.492394
51b87395-a2df-4cd6-ba73-5cf7ec4d5463	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-06	t		2026-10-28 11:31:38.493168
0c4cf560-2ce5-4b04-87e0-38a23d0d8d5a	1	cmrymq3ol0000gnf71bu5x88i	2026-08-06	t		2026-10-28 11:31:38.493985
83cc7a2d-62ff-4196-bd93-f44e3068cd3c	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-06	t		2026-10-28 11:31:38.494692
8ba431b0-0893-4cec-adc3-6b1c2cb8c7c6	1	cmryo42ek000fgnlvb4j80hsk	2026-08-06	t		2026-10-28 11:31:38.495376
1bf5fe0e-de6b-42d3-86a1-60bb32cdd3de	1	cmryo5wpz000ggnlvfn48oath	2026-08-06	t		2026-10-28 11:31:38.496152
5dfd3398-0769-4715-860c-136959e74461	1	cmryo42ek000fgnlvb4j80hsk	2026-08-07	t		2026-10-28 11:31:38.496892
5fec1783-e1c5-4504-b284-b832566023e3	1	cmryo7spk0000gnk8tkbauba1	2026-08-07	t		2026-10-28 11:31:38.497689
bf877d07-25f4-4a15-b537-d44be67fbc63	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-07	t		2026-10-28 11:31:38.498415
50f7f924-ff14-409b-a596-d85afd1ad73c	1	cmryo3747000dgnlvd0i71bs1	2026-08-07	t		2026-10-28 11:31:38.499159
12585d49-4ff4-4764-bde9-61687aa70141	1	cmryo5wpz000ggnlvfn48oath	2026-08-07	t		2026-10-28 11:31:38.499863
465b193d-4257-44cd-a359-d2bdcf7fb438	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-07	t		2026-10-28 11:31:38.500553
1de7896c-0ec2-478a-974a-a43383921936	1	cmryo885d0001gnk8fyv9zhnk	2026-08-07	t		2026-10-28 11:31:38.5014
091f20f8-3f0c-4714-ab28-ed2d1f9efc44	1	cmrynrhe0000wgnwhix3mv84d	2026-08-07	t		2026-10-28 11:31:38.502235
b74fe302-eae8-4fb5-844f-a29c3c744eb1	1	cmryni4o40000gnsb0ce8ipf2	2026-08-07	t		2026-10-28 11:31:38.502977
98ecfb32-8563-4a56-bf53-5c8dbe8f98ef	1	cmrymq3ol0000gnf71bu5x88i	2026-08-10	t		2026-10-28 11:31:38.503704
b8a5b510-465f-46ef-90a3-d4bf09e574a2	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-10	t		2026-10-28 11:31:38.504504
a0edbad5-fbe5-45a1-9fd7-bb1dfd3a0c79	1	cmryo42ek000fgnlvb4j80hsk	2026-08-10	t		2026-10-28 11:31:38.505213
08d4bf4c-cdf8-43bb-bdac-2ec3c3767f44	1	cmryo3747000dgnlvd0i71bs1	2026-08-10	t		2026-10-28 11:31:38.505921
0e77e5d2-9140-4088-a65b-1476ef8094d3	1	cmryo5wpz000ggnlvfn48oath	2026-08-10	t		2026-10-28 11:31:38.506582
f4e2c30a-8c62-4ccb-968a-8680b427d8b8	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-10	t		2026-10-28 11:31:38.50732
eec2a83e-906f-4b08-8875-cac895a2929f	1	cmryo7spk0000gnk8tkbauba1	2026-08-10	t		2026-10-28 11:31:38.508046
b99d0b28-4d1f-4db4-8a43-09699931b259	1	cmryni4o40000gnsb0ce8ipf2	2026-08-10	t		2026-10-28 11:31:38.508787
1d8b29d8-6a73-4c46-b316-4be7bb735aa7	1	cmryo885d0001gnk8fyv9zhnk	2026-08-10	t		2026-10-28 11:31:38.509559
fe4cf0d3-1b92-473f-82d4-250c2f3ddd03	1	cmryo42ek000fgnlvb4j80hsk	2026-08-11	t		2026-10-28 11:31:38.51032
393ed702-a01b-49c7-ad90-28da7e661ac3	1	cmryo7spk0000gnk8tkbauba1	2026-08-11	t		2026-10-28 11:31:38.511139
b3c85dec-a4b0-4af8-943a-7ea2d87a443a	1	cmryo3747000dgnlvd0i71bs1	2026-08-11	t		2026-10-28 11:31:38.511837
0fd69b55-8da9-4784-a284-a93067312482	1	cmryo885d0001gnk8fyv9zhnk	2026-08-11	t		2026-10-28 11:31:38.512477
9feb8700-2227-4b94-8e00-9665b4496d91	1	cmryo5wpz000ggnlvfn48oath	2026-08-11	t		2026-10-28 11:31:38.51311
79949e21-09b9-41d2-91b5-ee323e7f440a	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-11	t		2026-10-28 11:31:38.513878
ff2694ee-553a-4ae9-adea-decf6a7d2503	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-11	t		2026-10-28 11:31:38.514617
2951344e-726c-4884-8302-7d8a2a9a9185	1	cmrymq3ol0000gnf71bu5x88i	2026-08-11	t		2026-10-28 11:31:38.515442
e3e166cd-7c9e-4afa-af16-d16ca1011f46	1	cmryo42ek000fgnlvb4j80hsk	2026-08-12	t		2026-10-28 11:31:38.516252
e11c36ab-44a4-40a3-965b-31a6d9d40ada	1	cmryo5wpz000ggnlvfn48oath	2026-08-12	t		2026-10-28 11:31:38.516951
2a58bff1-b3f4-45ef-ba8c-ce9493c4312d	1	cmryo885d0001gnk8fyv9zhnk	2026-08-12	t		2026-10-28 11:31:38.517665
cdc86c26-a4e2-402e-aad3-7c757201ead5	1	cmryo3747000dgnlvd0i71bs1	2026-08-12	t		2026-10-28 11:31:38.518298
77b2e0fa-fb5a-4ec2-9fc5-b254cb93b44b	1	cmrymq3ol0000gnf71bu5x88i	2026-08-12	t		2026-10-28 11:31:38.519018
23d9ac66-6080-42df-af31-1253b83ffca6	1	cmryni4o40000gnsb0ce8ipf2	2026-08-12	t		2026-10-28 11:31:38.5198
a466737b-0027-40c7-8351-1ccdf745b4f7	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-12	t		2026-10-28 11:31:38.520551
9bdced69-07ad-4a45-976f-286931c8f808	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-12	t		2026-10-28 11:31:38.52136
d6c3f491-ad0f-4f48-aad4-d21e88333637	1	cmryo7spk0000gnk8tkbauba1	2026-08-12	t		2026-10-28 11:31:38.522148
e7287692-8cbc-484e-96be-715fd7b1875b	1	cmryob3i00003gnk8h7vs2q8i	2026-08-10	t		2026-10-28 11:31:38.522863
9b0a38da-c34d-4ccd-8a29-2319ecd864fc	1	cmryob3i00003gnk8h7vs2q8i	2026-08-11	t		2026-10-28 11:31:38.523527
2a06adb6-cdf2-4ad6-9b6d-b7173581fc06	1	cmryob3i00003gnk8h7vs2q8i	2026-08-12	t		2026-10-28 11:31:38.524225
86df8660-8f4a-472f-891b-dc1ad58965a8	1	cmrynrhe0000wgnwhix3mv84d	2026-08-10	t		2026-10-28 11:31:38.525034
4a1404de-7091-4760-ad3f-30a34eb783a0	1	cmrynrhe0000wgnwhix3mv84d	2026-08-11	t		2026-10-28 11:31:38.525795
da04aba3-cab3-42bd-a98e-26dd47c91995	1	cmrynrhe0000wgnwhix3mv84d	2026-08-12	t		2026-10-28 11:31:38.526673
8c792928-7560-440d-82b5-da251c495e19	1	cmryob3i00003gnk8h7vs2q8i	2026-08-05	t		2026-10-28 11:31:38.527766
b3a46fc3-e260-40d2-95a0-b22348c221da	1	cmryob3i00003gnk8h7vs2q8i	2026-08-06	t		2026-10-28 11:31:38.528681
6d9d9b7d-b07b-4e33-a901-4da65630d96c	1	cmryob3i00003gnk8h7vs2q8i	2026-08-07	t		2026-10-28 11:31:38.530016
fd3ef0c2-8961-416c-bcb1-90a974078d6b	1	cmrymq3ol0000gnf71bu5x88i	2026-08-07	t		2026-10-28 11:31:38.530729
0d324860-642e-4749-8b2e-7e7f54175925	1	cmryni4o40000gnsb0ce8ipf2	2026-08-05	t		2026-10-28 11:31:38.531496
23e9c190-3ec7-4c51-b93e-f26decb751b8	1	cmryni4o40000gnsb0ce8ipf2	2026-08-06	t		2026-10-28 11:31:38.532253
fdfdfa13-2c4d-4351-956c-ca7589a8a952	1	cmryni4o40000gnsb0ce8ipf2	2026-08-03	t		2026-10-28 11:31:38.533006
6270473b-d1bb-454c-ba34-e59c1ae37a08	1	cmryo42ek000fgnlvb4j80hsk	2026-08-13	t		2026-10-28 11:31:38.533754
9f6a8dae-5752-4d8b-8973-6e285335828e	1	cmryo7spk0000gnk8tkbauba1	2026-08-13	t		2026-10-28 11:31:38.534468
1cb24adf-9318-4557-9eda-5cc65c687f1a	1	cmryni4o40000gnsb0ce8ipf2	2026-08-13	t		2026-10-28 11:31:38.535147
5436caa0-f4bf-4a28-bf38-91db39f5ec08	1	cmryo885d0001gnk8fyv9zhnk	2026-08-13	t		2026-10-28 11:31:38.535783
29ffe086-b329-4488-bd7e-ba325385f066	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-13	t		2026-10-28 11:31:38.53645
76dcc346-0319-4001-82f6-247c0267682d	1	cmryo5wpz000ggnlvfn48oath	2026-08-13	t		2026-10-28 11:31:38.537299
0302a98d-e44e-4ba1-a150-439967880d80	1	cmrynrhe0000wgnwhix3mv84d	2026-08-13	t		2026-10-28 11:31:38.538185
88a9da24-8ef1-46c4-8b1b-aa202db78016	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-13	t		2026-10-28 11:31:38.538954
383e59be-bc03-48a7-8e09-d114ffbb534c	1	cmrymq3ol0000gnf71bu5x88i	2026-08-13	t		2026-10-28 11:31:38.539693
f39c9c8e-11a0-45f9-b62c-352c86c633db	1	cmryni4o40000gnsb0ce8ipf2	2026-08-11	t		2026-10-28 11:31:38.540494
26bd81fd-8a3b-4485-b27e-cd3cf12cf6cc	1	cmryob3i00003gnk8h7vs2q8i	2026-08-13	t		2026-10-28 11:31:38.54125
9028ef82-c008-4211-bceb-9bbf0194f537	1	cmryob3i00003gnk8h7vs2q8i	2026-08-14	t		2026-10-28 11:31:38.541869
39c5770a-e2ca-4b30-b714-2a13338c4989	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-14	t		2026-10-28 11:31:38.542521
98c4dc54-77e9-4d75-bf4b-6fe471999add	1	cmryo42ek000fgnlvb4j80hsk	2026-08-14	t		2026-10-28 11:31:38.543264
625583f7-1932-497e-b58f-fbdea8e97541	1	cmryo5wpz000ggnlvfn48oath	2026-08-14	t		2026-10-28 11:31:38.544074
77877101-b515-47be-a8b6-d28e28ee15e6	1	cmryo885d0001gnk8fyv9zhnk	2026-08-14	t		2026-10-28 11:31:38.544801
2cbf558e-2bde-4fa9-aa15-391730e8c12e	1	cmryni4o40000gnsb0ce8ipf2	2026-08-14	t		2026-10-28 11:31:38.545569
984df696-6052-475a-9ca2-01af6be5ce44	1	cmrynrhe0000wgnwhix3mv84d	2026-08-14	t		2026-10-28 11:31:38.546275
934dc895-549f-4eba-86f6-0bd1c3ad6aa4	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-14	t		2026-10-28 11:31:38.54697
b0d0ce91-40ca-4931-a29f-c936c74c5030	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-17	t		2026-10-28 11:31:38.547638
56de8736-9e2f-4070-b15a-9cdeec03733e	1	cmrymq3ol0000gnf71bu5x88i	2026-08-17	t		2026-10-28 11:31:38.548252
bb43913b-fdff-4bf5-86e4-213ada16e5f9	1	cmryo7spk0000gnk8tkbauba1	2026-08-17	t		2026-10-28 11:31:38.548987
c9b593fc-0435-42fe-8536-af23950bfaa0	1	cmrynrhe0000wgnwhix3mv84d	2026-08-17	t		2026-10-28 11:31:38.549691
026011fb-1daf-4fb4-9795-92a9861051e7	1	cmryni4o40000gnsb0ce8ipf2	2026-08-17	t		2026-10-28 11:31:38.55053
e07147f0-4a92-4f0b-bdab-82405330eb14	1	cmryo42ek000fgnlvb4j80hsk	2026-08-17	t		2026-10-28 11:31:38.551285
c46902ea-fec6-4e39-a4db-a8620a706205	1	cmryo885d0001gnk8fyv9zhnk	2026-08-17	t		2026-10-28 11:31:38.551988
76e29f93-4c38-488d-881b-06b0f5f113b3	1	cmryo3lb0000egnlvmwvz63bt	2026-08-17	t		2026-10-28 11:31:38.552666
2c7588e3-9c53-43c9-86f9-2cc5e09f1983	1	cmryo5wpz000ggnlvfn48oath	2026-08-17	t		2026-10-28 11:31:38.553404
d5284b26-6eac-46bb-aaf1-92f55041d332	1	cmryob3i00003gnk8h7vs2q8i	2026-08-17	t		2026-10-28 11:31:38.55409
50d93070-8490-4a13-a641-2592eea74c75	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-17	t		2026-10-28 11:31:38.55482
313b7024-f3c7-4d12-9e14-819e18b092f9	1	cmryo885d0001gnk8fyv9zhnk	2026-08-18	t		2026-10-28 11:31:38.555437
629a8119-8312-4fa2-a6ee-196f219e5f2e	1	cmryo42ek000fgnlvb4j80hsk	2026-08-18	t		2026-10-28 11:31:38.55608
73ab86cc-7a1e-4894-9d1f-a46f5a705325	1	cmryo3747000dgnlvd0i71bs1	2026-08-18	t		2026-10-28 11:31:38.556775
4fb94c5c-c531-4d3e-8c2b-8b43187498be	1	cmrymq3ol0000gnf71bu5x88i	2026-08-18	t		2026-10-28 11:31:38.557638
a66e35a5-8550-4c36-9825-820e4cddb9ff	1	cmryo5wpz000ggnlvfn48oath	2026-08-18	t		2026-10-28 11:31:38.558625
00b86756-a0af-4a02-a8e8-9f1431da66f1	1	cmryo3lb0000egnlvmwvz63bt	2026-08-18	t		2026-10-28 11:31:38.559461
75424fcc-b9c9-47c2-9535-0237fe81a55a	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-18	t		2026-10-28 11:31:38.560258
94cae46d-6b56-4d1d-9fbd-2e8d28f88186	1	cmrynrhe0000wgnwhix3mv84d	2026-08-18	t		2026-10-28 11:31:38.561015
5f5d03f7-227a-4b76-8a6e-c4df7dcbd5a1	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-18	t		2026-10-28 11:31:38.561633
d466c2ef-6124-4412-be01-2655ca8d316c	1	cmryob3i00003gnk8h7vs2q8i	2026-08-18	t		2026-10-28 11:31:38.562249
041d9faa-de9d-45e2-94a8-f3b07417783c	1	cmryni4o40000gnsb0ce8ipf2	2026-08-18	t		2026-10-28 11:31:38.563109
529d1289-5bbf-49e7-b9bc-4d4d2fd00a4e	1	cmryo7spk0000gnk8tkbauba1	2026-08-18	t		2026-10-28 11:31:38.563901
f8528681-6294-4bf0-9945-82cb1e961191	1	cmryo42ek000fgnlvb4j80hsk	2026-08-19	t		2026-10-28 11:31:38.564703
2644f738-9327-4a72-aa3f-0117a5a36e59	1	cmryo885d0001gnk8fyv9zhnk	2026-08-19	t		2026-10-28 11:31:38.56552
f83b86d1-2137-476e-aefe-02d2ed770962	1	cmryo3747000dgnlvd0i71bs1	2026-08-19	t		2026-10-28 11:31:38.566309
54b2c5aa-291d-444c-b035-5acbe28c02c0	1	cmryni4o40000gnsb0ce8ipf2	2026-08-19	t		2026-10-28 11:31:38.566998
1829a705-ce91-4f00-afd3-7200db1cd883	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-19	t		2026-10-28 11:31:38.56766
d71630d3-921f-44df-b17f-f763eaaac7a3	1	cmryob3i00003gnk8h7vs2q8i	2026-08-19	t		2026-10-28 11:31:38.5683
a5f7494c-8f8c-4cec-ac07-872a1e6fea33	1	cmryo5wpz000ggnlvfn48oath	2026-08-19	t		2026-10-28 11:31:38.569029
6b3dc3e0-e0b1-4a8e-b98d-c144031b9cc6	1	cmryo7spk0000gnk8tkbauba1	2026-08-19	t		2026-10-28 11:31:38.569752
66778dae-fb25-4541-b263-59b86bd278a5	1	cmryo3lb0000egnlvmwvz63bt	2026-08-19	t		2026-10-28 11:31:38.570503
0c305f75-61a4-457a-81fd-e9778fdffb30	1	cmrymq3ol0000gnf71bu5x88i	2026-08-19	t		2026-10-28 11:31:38.571263
9176e6ed-d53a-42ba-a589-0807e143415a	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-19	t		2026-10-28 11:31:38.571929
ff8d2d72-30f1-4127-881f-d229ed37774b	1	cmrynrhe0000wgnwhix3mv84d	2026-08-19	t		2026-10-28 11:31:38.572655
8aac398e-bef7-4b18-b189-1173bbe0196f	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-20	t		2026-10-28 11:31:38.573325
3c43487a-cb9b-451b-9d78-8878a814ce67	1	cmryo885d0001gnk8fyv9zhnk	2026-08-20	t		2026-10-28 11:31:38.573969
5504f306-476b-40a1-8437-1578c4051066	1	cmryo3747000dgnlvd0i71bs1	2026-08-20	t		2026-10-28 11:31:38.574923
c16b9deb-bd2c-47f4-b7f9-62b266adec82	1	cmryob3i00003gnk8h7vs2q8i	2026-08-20	t		2026-10-28 11:31:38.57571
815fa5ff-51a3-434b-a457-b35468a24136	1	cmrymq3ol0000gnf71bu5x88i	2026-08-20	t		2026-10-28 11:31:38.576543
e4042df8-4f1d-4247-b6e1-c3a5f2885ab4	1	cmryo3lb0000egnlvmwvz63bt	2026-08-20	t		2026-10-28 11:31:38.577362
b70e592f-3cc7-454e-b3a6-ed46b8914a3c	1	cmrynrhe0000wgnwhix3mv84d	2026-08-20	t		2026-10-28 11:31:38.578176
7fd68c8a-1d34-4cb5-8f51-fad8022b1816	1	cmryo5wpz000ggnlvfn48oath	2026-08-20	t		2026-10-28 11:31:38.578999
7e059c91-cda7-4f47-8dd6-e10abd80d26f	1	cmryo42ek000fgnlvb4j80hsk	2026-08-20	t		2026-10-28 11:31:38.579665
9572e835-aee5-4cd0-a49e-958ae707d902	1	cmryo7spk0000gnk8tkbauba1	2026-08-20	t		2026-10-28 11:31:38.580354
9d25b762-3aff-4dae-aa68-e1a3c9519583	1	cmryo5wpz000ggnlvfn48oath	2026-08-21	t		2026-10-28 11:31:38.581083
b5fc3048-4133-4a1b-9e61-919c92a19b2e	1	cmryo7spk0000gnk8tkbauba1	2026-08-21	t		2026-10-28 11:31:38.581784
b2f27f09-9066-48eb-b770-6b4c757404e9	1	cmryo885d0001gnk8fyv9zhnk	2026-08-21	t		2026-10-28 11:31:38.582516
570ebb92-72b0-4024-a6e3-8a6d901b7d91	1	cmryo42ek000fgnlvb4j80hsk	2026-08-21	t		2026-10-28 11:31:38.583306
e5221be2-5803-4b77-8b86-4cd5192ebcef	1	cmryo3747000dgnlvd0i71bs1	2026-08-21	t		2026-10-28 11:31:38.583997
00bb28e4-adba-4a26-b98b-aaf32c4b960a	1	cmryob3i00003gnk8h7vs2q8i	2026-08-21	t		2026-10-28 11:31:38.584758
0da9d6b5-ec4c-4a67-961f-d2ab8f26667d	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-21	t		2026-10-28 11:31:38.585419
802f3cd5-9668-46fd-b718-2f889acc9165	1	cmryo3lb0000egnlvmwvz63bt	2026-08-21	t		2026-10-28 11:31:38.586099
d37029e6-fa4d-415e-ba42-8bcfa0a235ae	1	cmrynrhe0000wgnwhix3mv84d	2026-08-24	t		2026-10-28 11:31:38.587108
6be635cd-ba97-4d0e-9857-015d5f0978d3	1	cmryo3747000dgnlvd0i71bs1	2026-08-24	t		2026-10-28 11:31:38.587931
5c390847-2f59-4717-a300-4626530b6c64	1	cmryni4o40000gnsb0ce8ipf2	2026-08-24	t		2026-10-28 11:31:38.588682
f00c17ff-c841-4f31-a1c4-70c812733842	1	cmryo7spk0000gnk8tkbauba1	2026-08-24	t		2026-10-28 11:31:38.589395
8ea288a1-6295-47d6-aff9-3caf8bff57e7	1	cmryo42ek000fgnlvb4j80hsk	2026-08-24	t		2026-10-28 11:31:38.5901
8499cd4f-9a68-435b-9547-b602be9a54ce	1	cmryo885d0001gnk8fyv9zhnk	2026-08-24	t		2026-10-28 11:31:38.590775
4e0848e6-b2c5-4d4f-8ff3-9667f513929f	1	cmryob3i00003gnk8h7vs2q8i	2026-08-24	t		2026-10-28 11:31:38.591397
dfc7b6fc-a9ec-4ec2-a523-7462bb1a545a	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-24	t		2026-10-28 11:31:38.592002
b3194a9b-ee97-4bfe-bdfa-16e2ba409c05	1	cmryo5wpz000ggnlvfn48oath	2026-08-24	t		2026-10-28 11:31:38.59275
b9a8e6e3-34e1-4899-a2a1-37820b8a6d08	1	cmrymq3ol0000gnf71bu5x88i	2026-08-24	t		2026-10-28 11:31:38.593504
281897b9-9a7f-4561-b4ea-29f7a671cb5b	1	cmryo3lb0000egnlvmwvz63bt	2026-08-24	t		2026-10-28 11:31:38.594237
865cebdf-5492-41ea-a4dd-14ff95cfd3b0	1	cmryo42ek000fgnlvb4j80hsk	2026-08-25	t		2026-10-28 11:31:38.59497
78f27fa1-e01b-4f66-988c-7815314b40ef	1	cmryo5wpz000ggnlvfn48oath	2026-08-25	t		2026-10-28 11:31:38.595694
a2e44faa-16f4-43be-b3be-e2bb4de87fa2	1	cmryo3747000dgnlvd0i71bs1	2026-08-25	t		2026-10-28 11:31:38.596426
86bdd14a-363b-4245-96b7-d245333e52b2	1	cmryni4o40000gnsb0ce8ipf2	2026-08-25	t		2026-10-28 11:31:38.597084
1f8858ed-da63-438b-ae9f-19ae792793aa	1	cmrymq3ol0000gnf71bu5x88i	2026-08-25	t		2026-10-28 11:31:38.597717
a9947a24-03dd-4f4f-b67c-8e2b08052a18	1	cmryo7spk0000gnk8tkbauba1	2026-08-25	t		2026-10-28 11:31:38.598605
52b86773-82ef-4504-b35c-b527bd8d80c2	1	cmryo885d0001gnk8fyv9zhnk	2026-08-25	t		2026-10-28 11:31:38.599419
73077683-fb57-4669-adca-66f8cad02cc4	1	cmryob3i00003gnk8h7vs2q8i	2026-08-25	t		2026-10-28 11:31:38.600163
bde80712-5b95-40f2-a8e1-a971633b2ce8	1	cmryo3lb0000egnlvmwvz63bt	2026-08-25	t		2026-10-28 11:31:38.60096
f41457e2-21ad-42b1-afa4-e08ffbf1e25a	1	cmrynrhe0000wgnwhix3mv84d	2026-08-25	t		2026-10-28 11:31:38.60167
30e73959-26af-411a-b49d-e7a9254f02ad	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-25	t		2026-10-28 11:31:38.602365
7592fd2a-bc80-444a-a455-d4ea39520f8f	1	cmryo42ek000fgnlvb4j80hsk	2026-08-26	t		2026-10-28 11:31:38.602999
f5a0cc20-8988-4000-97e9-3499ecd70f12	1	cmryo3747000dgnlvd0i71bs1	2026-08-26	t		2026-10-28 11:31:38.603651
1f73c8fc-827e-495c-89b6-639da8a90a94	1	cmryo885d0001gnk8fyv9zhnk	2026-08-26	t		2026-10-28 11:31:38.604525
d7d27456-8c86-482f-8c6d-0fdf009d7354	1	cmrymq3ol0000gnf71bu5x88i	2026-08-26	t		2026-10-28 11:31:38.605297
f51ee094-8de5-48f3-b8e4-2dff61dda359	1	cmryo7spk0000gnk8tkbauba1	2026-08-26	t		2026-10-28 11:31:38.606079
f225ba13-fd4d-4551-8933-12f839e9e55d	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-26	t		2026-10-28 11:31:38.606799
bc783296-9c11-4440-8bab-7b4cbb570f76	1	cmryni4o40000gnsb0ce8ipf2	2026-08-26	t		2026-10-28 11:31:38.6075
d539207d-53a2-4db0-bb83-bb26a9985db2	1	cmrynrhe0000wgnwhix3mv84d	2026-08-26	t		2026-10-28 11:31:38.608283
902c88a4-5f86-453a-8f18-89ae6d821ca1	1	cmryo5wpz000ggnlvfn48oath	2026-08-26	t		2026-10-28 11:31:38.608933
3dc71c52-b2ae-49e3-9daf-9d49325ab326	1	cmryo3lb0000egnlvmwvz63bt	2026-08-26	t		2026-10-28 11:31:38.609567
7761a75c-a88d-4747-b821-ecc314d42a3f	1	cmryob3i00003gnk8h7vs2q8i	2026-08-26	t		2026-10-28 11:31:38.610392
519317f9-5b1e-458d-8694-c9d325bc9ab0	1	cmryo7spk0000gnk8tkbauba1	2026-08-27	t		2026-10-28 11:31:38.611121
0b39e9c4-eb0f-467f-b78d-1986a9be113a	1	cmryo42ek000fgnlvb4j80hsk	2026-08-27	t		2026-10-28 11:31:38.611891
ba9bf122-e361-40f9-b3d8-f2d30495eee5	1	cmryo3747000dgnlvd0i71bs1	2026-08-27	t		2026-10-28 11:31:38.612784
0ec024f3-82f8-466b-9a2b-28ac3401f06b	1	cmrymq3ol0000gnf71bu5x88i	2026-08-27	t		2026-10-28 11:31:38.613671
c973ced8-a8e3-4fd4-89ea-d05a5045fcbe	1	cmryni4o40000gnsb0ce8ipf2	2026-08-27	t		2026-10-28 11:31:38.614599
eaf4401b-bcf5-41e4-a0a5-613826d474f8	1	cmryo885d0001gnk8fyv9zhnk	2026-08-27	t		2026-10-28 11:31:38.615447
fa280d34-5e64-4ee9-b0e0-5cbd5581c86e	1	cmryo5wpz000ggnlvfn48oath	2026-08-27	t		2026-10-28 11:31:38.616143
2a263ca1-1e99-4e96-aadc-dc10c177703c	1	cmrynrhe0000wgnwhix3mv84d	2026-08-27	t		2026-10-28 11:31:38.61705
44bc2db2-1c65-4336-91d8-d72ad620eeeb	1	cmryob3i00003gnk8h7vs2q8i	2026-08-27	t		2026-10-28 11:31:38.617781
ccb21a27-93c8-4338-bf47-5a328848936b	1	cmryo3lb0000egnlvmwvz63bt	2026-08-27	t		2026-10-28 11:31:38.618542
b3f84c2c-5794-4ed9-9a92-331c0c2fb62f	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-27	t		2026-10-28 11:31:38.619321
5ec2c437-e574-47a4-9247-37b11cc7fe3f	1	cmryo3747000dgnlvd0i71bs1	2026-08-28	t		2026-10-28 11:31:38.620017
fb0bb808-feb8-4dfa-9576-f32b44ec06fc	1	cmryo885d0001gnk8fyv9zhnk	2026-08-28	t		2026-10-28 11:31:38.620667
b50e7b60-5576-402c-bf46-1bea47166b1a	1	cmryo7spk0000gnk8tkbauba1	2026-08-28	t		2026-10-28 11:31:38.621302
f0b9be95-42f4-452c-be43-3a7bd47c3a06	1	cmryo42ek000fgnlvb4j80hsk	2026-08-28	t		2026-10-28 11:31:38.622159
5b71a910-3be4-466a-b7d5-ab208c71bfd8	1	cmryni4o40000gnsb0ce8ipf2	2026-08-28	t		2026-10-28 11:31:38.622937
504b815c-56fb-47de-bfcb-3bd7b7b0a9ca	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-28	t		2026-10-28 11:31:38.623673
7d56e9e1-3601-4ddd-bff2-02e97923ef1c	1	cmryo5wpz000ggnlvfn48oath	2026-08-28	t		2026-10-28 11:31:38.624512
28de4cb5-ba9c-460b-b035-c94242c1bdf2	1	cmrynrhe0000wgnwhix3mv84d	2026-08-28	t		2026-10-28 11:31:38.625241
01388dd3-a50b-4759-8866-1307600c1d71	1	cmryob3i00003gnk8h7vs2q8i	2026-08-28	t		2026-10-28 11:31:38.62593
e0e767a9-1a0c-4725-8246-c73eb0ee2586	1	cmryo3lb0000egnlvmwvz63bt	2026-08-28	t		2026-10-28 11:31:38.626615
a96c12f5-2c0b-4640-8a78-5051ed7da62d	1	cmrymq3ol0000gnf71bu5x88i	2026-08-31	t		2026-10-28 11:31:38.627262
340d89bf-9af8-4178-adf5-a84dff782a9d	1	cmrynrhe0000wgnwhix3mv84d	2026-08-31	t		2026-10-28 11:31:38.627915
d134005c-764a-4468-9b80-3944774d2553	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-31	t		2026-10-28 11:31:38.628653
11b7df68-537b-40d4-bb77-7b80d20a99d7	1	cmryo42ek000fgnlvb4j80hsk	2026-08-31	t		2026-10-28 11:31:38.629428
e89a9420-4666-4bca-a7ba-35bd957c56ad	1	cmryni4o40000gnsb0ce8ipf2	2026-08-31	t		2026-10-28 11:31:38.630427
bc8a39e3-b2a3-456c-bc72-b6b8c6dc47ae	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-31	t		2026-10-28 11:31:38.631197
bfefc8fb-37b7-4f21-9aa6-7d732bbcc76c	1	cmryo3747000dgnlvd0i71bs1	2026-08-31	t		2026-10-28 11:31:38.631903
7e966a98-08d6-4e2c-8fe0-d7dc07ad9c1f	1	cmryo3lb0000egnlvmwvz63bt	2026-08-31	t		2026-10-28 11:31:38.632667
bd19f606-a010-4c27-bbb9-4dd9d7638339	1	cmryo885d0001gnk8fyv9zhnk	2026-08-31	t		2026-10-28 11:31:38.633483
b63e7f41-949e-4919-907f-7b784ca77556	1	cmryob3i00003gnk8h7vs2q8i	2026-08-31	t		2026-10-28 11:31:38.634129
8414982c-f61b-4186-8126-ff7e23f4eecf	1	cmryo5wpz000ggnlvfn48oath	2026-08-31	t		2026-10-28 11:31:38.634886
a9922776-89fe-4021-a5dd-839f444a8e2b	1	cmrynrhe0000wgnwhix3mv84d	2026-09-01	t		2026-10-28 11:31:38.635646
c2510cc6-0190-4e13-926d-8dd9aecdaefe	1	cmrymq3ol0000gnf71bu5x88i	2026-09-01	t		2026-10-28 11:31:38.636413
6ebd3588-8417-4534-80e0-4f663181cfe6	1	cmryo42ek000fgnlvb4j80hsk	2026-09-01	t		2026-10-28 11:31:38.637185
1746c6cc-16a3-44d8-8a61-c4ec5eab3a24	1	cmryo3747000dgnlvd0i71bs1	2026-09-01	t		2026-10-28 11:31:38.637885
dfff1f9b-8ec0-47de-9d40-12def9c1c3a8	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-01	t		2026-10-28 11:31:38.638622
628b4b68-7e31-42a8-a6aa-7a202f35df6e	1	cmryo3lb0000egnlvmwvz63bt	2026-09-01	t		2026-10-28 11:31:38.63926
32866157-a41b-4694-a92b-2df68e5cb2b4	1	cmryo5wpz000ggnlvfn48oath	2026-09-01	t		2026-10-28 11:31:38.63987
0233929e-114f-458e-9fc7-e0cef5e8ea79	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-01	t		2026-10-28 11:31:38.640598
2c85faf8-971b-45f7-b0d6-0246fb09a2c0	1	cmryni4o40000gnsb0ce8ipf2	2026-09-01	t		2026-10-28 11:31:38.641353
2b528cf4-799d-4ff7-9e19-0fbe5545081d	1	cmryob3i00003gnk8h7vs2q8i	2026-09-01	t		2026-10-28 11:31:38.642116
7d514de5-1e6a-4fb9-9849-525abd4f061e	1	cmryo885d0001gnk8fyv9zhnk	2026-09-01	t		2026-10-28 11:31:38.643034
d0f4c6ce-9124-4d31-b2fa-ffb8da2fce4c	1	cmrymq3ol0000gnf71bu5x88i	2026-09-02	t		2026-10-28 11:31:38.643757
a90f8b11-c478-4c31-8058-f7f7058cd319	1	cmryo42ek000fgnlvb4j80hsk	2026-09-02	t		2026-10-28 11:31:38.644511
3e07f5b1-a475-4bca-8d9a-e180782db874	1	cmryni4o40000gnsb0ce8ipf2	2026-09-02	t		2026-10-28 11:31:38.64514
b1d37c66-2168-4748-862e-2c672fc12667	1	cmryo3747000dgnlvd0i71bs1	2026-09-02	t		2026-10-28 11:31:38.645742
297e8fb5-7473-4765-ac56-93073e67e29e	1	cmryo885d0001gnk8fyv9zhnk	2026-09-02	t		2026-10-28 11:31:38.646559
b12bf3e2-c9f9-4ec1-9efc-1caf4328c7e1	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-02	t		2026-10-28 11:31:38.647329
e51b253a-e053-4bed-bc3b-377d5fac73df	1	cmryob3i00003gnk8h7vs2q8i	2026-09-02	t		2026-10-28 11:31:38.648101
90802868-3360-4d8a-9f16-4882f277af40	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-02	t		2026-10-28 11:31:38.648826
9f514f24-f53d-4b49-a39b-b7f709a6c212	1	cmryo5wpz000ggnlvfn48oath	2026-09-02	t		2026-10-28 11:31:38.649541
4fbd381c-f8a9-48e4-b463-3ee51155688a	1	cmrynrhe0000wgnwhix3mv84d	2026-09-02	t		2026-10-28 11:31:38.650324
656f1bfd-b439-4c36-b13e-65361806fbcc	1	cmryo3lb0000egnlvmwvz63bt	2026-09-02	t		2026-10-28 11:31:38.651071
6334df52-3baf-4bc0-a23a-153f48c13403	1	cmryo42ek000fgnlvb4j80hsk	2026-09-03	t		2026-10-28 11:31:38.651679
0ed55461-c1a8-4ff8-9231-95e39c96729e	1	cmryo3747000dgnlvd0i71bs1	2026-09-03	t		2026-10-28 11:31:38.652418
d60ba520-b092-4802-b106-9d26444a8f56	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-03	t		2026-10-28 11:31:38.65313
090aa1b3-b5c8-45f0-a752-c37ff9a2c764	1	cmrymq3ol0000gnf71bu5x88i	2026-09-03	t		2026-10-28 11:31:38.65392
11ec177c-1dd7-41c3-b8b1-10d3b31c9fb1	1	cmryo885d0001gnk8fyv9zhnk	2026-09-03	t		2026-10-28 11:31:38.654645
02fcde23-376d-417d-a0a0-a8292fb03732	1	cmryni4o40000gnsb0ce8ipf2	2026-09-03	t		2026-10-28 11:31:38.655328
917c910e-af82-464a-b1d8-87ad64d0c7b3	1	cmryo5wpz000ggnlvfn48oath	2026-09-03	t		2026-10-28 11:31:38.655995
907f745a-05f8-44ff-ac17-36831feeed5e	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-03	t		2026-10-28 11:31:38.656609
90adf857-447a-4096-b37e-39587caac26b	1	cmryo3lb0000egnlvmwvz63bt	2026-09-03	t		2026-10-28 11:31:38.657239
817a16b4-da87-4c8a-8f06-352a1e19c6d8	1	cmrynrhe0000wgnwhix3mv84d	2026-09-03	t		2026-10-28 11:31:38.658008
53428709-83b0-489d-b114-534ea6e86755	1	cmryob3i00003gnk8h7vs2q8i	2026-09-03	t		2026-10-28 11:31:38.658829
84c0dc1f-eedc-49da-8a15-6a3bc7e4e521	1	cmryo7spk0000gnk8tkbauba1	2026-09-03	t		2026-10-28 11:31:38.659596
af23a87f-c38b-42ea-8a59-8dac7d79017d	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-04	t		2026-10-28 11:31:38.660303
b52d3a04-da87-4f91-a299-5021880b9788	1	cmryo42ek000fgnlvb4j80hsk	2026-09-04	t		2026-10-28 11:31:38.660973
df79d2cc-65e6-4c4f-9862-af42fec1a302	1	cmryo5wpz000ggnlvfn48oath	2026-09-04	t		2026-10-28 11:31:38.661713
0cf4aadb-2026-4e3e-ae59-042ea56d85c3	1	cmryo3747000dgnlvd0i71bs1	2026-09-04	t		2026-10-28 11:31:38.662399
8d4e9eb6-908b-4c19-8123-fb32dd539da8	1	cmryo885d0001gnk8fyv9zhnk	2026-09-04	t		2026-10-28 11:31:38.663027
46891e51-3154-4523-9dcb-9a6fc9295afd	1	cmryni4o40000gnsb0ce8ipf2	2026-09-04	t		2026-10-28 11:31:38.663828
2a32451a-0cf0-4075-8adb-fdaea788fdd4	1	cmryo3lb0000egnlvmwvz63bt	2026-09-04	t		2026-10-28 11:31:38.664609
6a897c6a-4d5e-4652-955c-d4559df77de9	1	cmrynrhe0000wgnwhix3mv84d	2026-09-04	t		2026-10-28 11:31:38.665333
11996ac4-f28b-40b4-92c4-7a96acc6148f	1	cmryob3i00003gnk8h7vs2q8i	2026-09-04	t		2026-10-28 11:31:38.666017
2a2b974c-bce0-4b57-a42f-f95f73e4578f	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-04	t		2026-10-28 11:31:38.666721
916fd149-14bd-4662-a3ed-8cf28be979c3	1	cmrymq3ol0000gnf71bu5x88i	2026-09-07	t		2026-10-28 11:31:38.667501
7cb7a83e-c196-41c3-b156-110d45908d3c	1	cmrynrhe0000wgnwhix3mv84d	2026-09-07	t		2026-10-28 11:31:38.66815
2a2b202d-1cac-4d0c-bc66-dce7b5e730c9	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-07	t		2026-10-28 11:31:38.668853
2d12af2e-6b56-4104-97bb-adea69ace3d2	1	cmryo42ek000fgnlvb4j80hsk	2026-09-07	t		2026-10-28 11:31:38.669576
10871db4-7250-4c4e-8a9b-4c56a8046a50	1	cmryni4o40000gnsb0ce8ipf2	2026-09-07	t		2026-10-28 11:31:38.670353
d8c46199-2e0a-412c-a2fd-f887e51a74e3	1	cmryo5wpz000ggnlvfn48oath	2026-09-07	t		2026-10-28 11:31:38.671141
7e6e7ca8-82b3-423f-a718-eab3caeedb6f	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-07	t		2026-10-28 11:31:38.671891
674448c8-fcd4-4b49-9efa-b61f689fa525	1	cmryo7spk0000gnk8tkbauba1	2026-09-07	t		2026-10-28 11:31:38.672611
2bc5956a-5f28-41ce-881f-7ddf50a8b984	1	cmryo42ek000fgnlvb4j80hsk	2026-09-08	t		2026-10-28 11:31:38.67334
b1379600-aafc-45a0-8bd9-ede92e7d86a7	1	cmrymq3ol0000gnf71bu5x88i	2026-09-08	t		2026-10-28 11:31:38.673949
bbc4e181-8c90-42c0-a302-cafa592019aa	1	cmryo7spk0000gnk8tkbauba1	2026-09-08	t		2026-10-28 11:31:38.67464
0bbcee3c-73d3-4975-925f-16fa9566c45c	1	cmryni4o40000gnsb0ce8ipf2	2026-09-08	t		2026-10-28 11:31:38.675354
ac08d90b-279c-4fb0-8167-ffb78d94e38f	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-08	t		2026-10-28 11:31:38.676146
37c90c96-aeae-40b1-bd5d-a2eb9733386c	1	cmrynrhe0000wgnwhix3mv84d	2026-09-08	t		2026-10-28 11:31:38.676846
97861ba3-a3c0-47e5-9fd3-cc820b3d7a60	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-08	t		2026-10-28 11:31:38.677595
0ec6c19e-4103-4abe-b315-e629dcaa3863	1	cmryo3lb0000egnlvmwvz63bt	2026-09-08	t		2026-10-28 11:31:38.678389
d4dba00f-39e1-43dd-bf77-f7c337d04ec1	1	cmryo5wpz000ggnlvfn48oath	2026-09-08	t		2026-10-28 11:31:38.679152
e107bc1e-1750-4295-957f-a83ddcada348	1	cmryni4o40000gnsb0ce8ipf2	2026-09-09	t		2026-10-28 11:31:38.679774
b935f191-63de-4f03-ae3f-ac8767a860a6	1	cmrynrhe0000wgnwhix3mv84d	2026-09-09	t		2026-10-28 11:31:38.680462
4dda66a7-f925-4057-9c2e-06d38ad0f9b1	1	cmryo3747000dgnlvd0i71bs1	2026-09-09	t		2026-10-28 11:31:38.68123
181b605c-5df1-40b0-a461-62badd7a8729	1	cmrymq3ol0000gnf71bu5x88i	2026-09-09	t		2026-10-28 11:31:38.682018
5cdb1fc5-556b-4a97-ac8b-5ebc03c828ee	1	cmryo5wpz000ggnlvfn48oath	2026-09-09	t		2026-10-28 11:31:38.682865
2bf120d1-4602-49ba-8150-57f8a018788a	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-09	t		2026-10-28 11:31:38.683627
85bbb75d-eb08-45bf-b614-087e98f1d01b	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-09	t		2026-10-28 11:31:38.684328
056c7f73-0d50-4fb1-a69e-c17624948747	1	cmryo42ek000fgnlvb4j80hsk	2026-09-09	t		2026-10-28 11:31:38.685066
ae0bc192-73ee-4dbd-a25c-09ba5b204be3	1	cmryo7spk0000gnk8tkbauba1	2026-09-09	t		2026-10-28 11:31:38.685764
9edb0596-7657-4601-b912-62050fdc328a	1	cmryo3lb0000egnlvmwvz63bt	2026-09-09	t		2026-10-28 11:31:38.686453
7fb5aa42-c000-465e-8867-125e9f975b63	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-10	t		2026-10-28 11:31:38.687221
17d7195a-fad4-437e-9e53-117014f735f8	1	cmryo42ek000fgnlvb4j80hsk	2026-09-10	t		2026-10-28 11:31:38.687986
b4ef6786-feee-455f-9948-88c2e5054a8a	1	cmryo7spk0000gnk8tkbauba1	2026-09-10	t		2026-10-28 11:31:38.688686
6db48808-9d4c-4cb5-916f-84e43ceb2e14	1	cmryo3747000dgnlvd0i71bs1	2026-09-10	t		2026-10-28 11:31:38.68938
3fa28d4a-1531-40f1-9305-b6cb185c6a41	1	cmrymq3ol0000gnf71bu5x88i	2026-09-10	t		2026-10-28 11:31:38.69008
3cd3b134-4ab8-4873-b82d-9f87a5e0898d	1	cmryni4o40000gnsb0ce8ipf2	2026-09-10	t		2026-10-28 11:31:38.690824
35298fe0-939f-42b6-b470-68b03fc90f88	1	cmryo3lb0000egnlvmwvz63bt	2026-09-10	t		2026-10-28 11:31:38.69145
d4e6754e-d23a-4865-ad15-b43f35790fa4	1	cmryo5wpz000ggnlvfn48oath	2026-09-10	t		2026-10-28 11:31:38.692076
dc050b83-c165-4656-a2c3-7cce287428e7	1	cmrymq3ol0000gnf71bu5x88i	2026-09-11	t		2026-10-28 11:31:38.692805
778be8c9-8c89-4cf5-b05d-c9befffcca6b	1	cmryo42ek000fgnlvb4j80hsk	2026-09-11	t		2026-10-28 11:31:38.693751
9a59095f-2b64-4c47-9f08-135c5810dad3	1	cmryo7spk0000gnk8tkbauba1	2026-09-11	t		2026-10-28 11:31:38.694509
9bd9f08c-a783-4b9c-8235-d875ca6fed10	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-11	t		2026-10-28 11:31:38.69524
ea45d3da-1652-4d28-a3a9-d00c2830bb38	1	cmryo3747000dgnlvd0i71bs1	2026-09-11	t		2026-10-28 11:31:38.695928
2d208c5a-19d6-45da-b6d9-fecfd8743d12	1	cmryo5wpz000ggnlvfn48oath	2026-09-11	t		2026-10-28 11:31:38.696618
5ad19fec-c0f3-4146-9df8-074a26631c57	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-11	t		2026-10-28 11:31:38.697222
6e1d2341-5302-4c20-a8d3-4bcda7829af4	1	cmryni4o40000gnsb0ce8ipf2	2026-09-11	t		2026-10-28 11:31:38.697832
6db74e95-2536-408f-8c9d-e1f937cd46c8	1	cmrynrhe0000wgnwhix3mv84d	2026-09-11	t		2026-10-28 11:31:38.698525
6caeb7e3-b312-4759-a512-60ef6a4fb59c	1	cmryo885d0001gnk8fyv9zhnk	2026-09-12	t		2026-10-28 11:31:38.699286
51484aa7-8208-4285-a47a-3fa618fb4c7b	1	cmryo885d0001gnk8fyv9zhnk	2026-09-14	t		2026-10-28 11:31:38.700165
be36f181-8a7d-4551-b54c-126fbdd4e419	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-14	t		2026-10-28 11:31:38.700919
28386ce6-518b-4810-9f5d-02a2f54a1470	1	cmryo3747000dgnlvd0i71bs1	2026-09-14	t		2026-10-28 11:31:38.70163
897dd0f9-1cc3-422f-a3eb-9ffd663c48d7	1	cmryo5wpz000ggnlvfn48oath	2026-09-14	t		2026-10-28 11:31:38.702372
e1d819bf-c1b2-4d07-b2b0-cc616a006aaa	1	cmryo42ek000fgnlvb4j80hsk	2026-09-14	t		2026-10-28 11:31:38.703301
84d8130a-e436-4e20-b5ef-dba8232cd42d	1	cmryo7spk0000gnk8tkbauba1	2026-09-14	t		2026-10-28 11:31:38.70397
c183ec11-c5d7-4fcc-923a-572d50cfcd69	1	cmryob3i00003gnk8h7vs2q8i	2026-09-14	t		2026-10-28 11:31:38.704854
ad39d5db-8b54-43c6-a125-8859babdfaaa	1	cmryni4o40000gnsb0ce8ipf2	2026-09-14	t		2026-10-28 11:31:38.705684
6960505b-63df-4321-97cb-d11cee0fd377	1	cmrynrhe0000wgnwhix3mv84d	2026-09-14	t		2026-10-28 11:31:38.706451
76b71acd-6b5b-4c9f-8528-a943a6540c9e	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-14	t		2026-10-28 11:31:38.707323
5c6326a4-4273-4d50-994a-3cdba1ab4fe6	1	cmryo42ek000fgnlvb4j80hsk	2026-09-15	t		2026-10-28 11:31:38.708144
d020d0bf-3b1a-40d6-a650-cb927a9534f0	1	cmrymq3ol0000gnf71bu5x88i	2026-09-15	t		2026-10-28 11:31:38.708892
18536cd4-b599-470a-8dec-73cb44afe170	1	cmryo3747000dgnlvd0i71bs1	2026-09-15	t		2026-10-28 11:31:38.709604
b10e825f-f6db-4536-ba04-8805dfb76e4d	1	cmryo885d0001gnk8fyv9zhnk	2026-09-15	t		2026-10-28 11:31:38.710315
9b0030d8-79f1-4efc-9ba0-8c69bf8e5a2a	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-15	t		2026-10-28 11:31:38.71102
d9b1b4e5-bdb6-40e0-a418-69821251afb0	1	cmrymq3ol0000gnf71bu5x88i	2026-09-13	t		2026-10-28 11:31:38.71176
ef0310e6-8555-49dc-a6e0-88de51eaacef	1	cmryo5wpz000ggnlvfn48oath	2026-09-15	t		2026-10-28 11:31:38.712483
cf1d34ee-5a12-402b-8be9-15db0ca7cb93	1	cmryo3lb0000egnlvmwvz63bt	2026-09-15	t		2026-10-28 11:31:38.713227
cb4112c9-066b-496b-a12f-817c7f264b0d	1	cmryo7spk0000gnk8tkbauba1	2026-09-15	t		2026-10-28 11:31:38.713956
b2db94f7-6084-4518-baad-d7a9e8199627	1	cmryob3i00003gnk8h7vs2q8i	2026-09-15	t		2026-10-28 11:31:38.714701
8ae6680c-bfb7-465b-9f41-12ed5f9f459d	1	cmryni4o40000gnsb0ce8ipf2	2026-09-15	t		2026-10-28 11:31:38.715417
d41c88f9-7c3b-43e2-a07a-cd17d80a72ad	1	cmrynrhe0000wgnwhix3mv84d	2026-09-15	t		2026-10-28 11:31:38.716025
a80148b4-a6d6-41b6-ac17-55fa8090a7d1	1	cmryo42ek000fgnlvb4j80hsk	2026-09-16	t		2026-10-28 11:31:38.716796
7d94f156-7c40-4456-a27a-02a286d607f3	1	cmryo5wpz000ggnlvfn48oath	2026-09-16	t		2026-10-28 11:31:38.71755
40bc75ee-9b01-4d0a-a5a9-a4e40c1c0851	1	cmryo7spk0000gnk8tkbauba1	2026-09-16	t		2026-10-28 11:31:38.718299
b7e94d7b-c6e8-4dd5-96c5-63eda66194fa	1	cmryob3i00003gnk8h7vs2q8i	2026-09-16	t		2026-10-28 11:31:38.71904
577bf925-4071-4452-a107-8da24a76257d	1	cmryo3747000dgnlvd0i71bs1	2026-09-16	t		2026-10-28 11:31:38.719708
180d117d-064a-43e5-9ce1-594a15d103d9	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-16	t		2026-10-28 11:31:38.720414
fcdffd7f-c1bf-4818-abb8-6567448d6a46	1	cmryni4o40000gnsb0ce8ipf2	2026-09-16	t		2026-10-28 11:31:38.721027
359bfc01-2f76-41f4-b2dc-07e964418c00	1	cmrymq3ol0000gnf71bu5x88i	2026-09-16	t		2026-10-28 11:31:38.721632
8197705f-8bba-43ff-ba9f-a8e3d6cfd69c	1	cmryo885d0001gnk8fyv9zhnk	2026-09-16	t		2026-10-28 11:31:38.722369
4ffa8be7-8d11-4d8a-9ee4-26fbce6ec36f	1	cmrynrhe0000wgnwhix3mv84d	2026-09-16	t		2026-10-28 11:31:38.723231
34351809-8bb8-4ac6-8165-238d39a72dcc	1	cmryo3lb0000egnlvmwvz63bt	2026-09-16	t		2026-10-28 11:31:38.724023
8fcc8c7d-aae8-451c-8165-06932393ac91	1	cmrymq3ol0000gnf71bu5x88i	2026-09-17	t		2026-10-28 11:31:38.724742
468c96c7-26f1-4f5e-bcdb-148e01e081d0	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-17	t		2026-10-28 11:31:38.725412
21794e2b-d1c0-4bd5-a68c-b2f848492079	1	cmryo885d0001gnk8fyv9zhnk	2026-09-17	t		2026-10-28 11:31:38.726088
8857d0ec-4ee7-4593-b326-e3a4a7544704	1	cmryo42ek000fgnlvb4j80hsk	2026-09-17	t		2026-10-28 11:31:38.726701
e7fc957c-a9d2-4dd9-8211-077f42c4ec97	1	cmryni4o40000gnsb0ce8ipf2	2026-09-17	t		2026-10-28 11:31:38.727337
3d13eb3a-9603-4cbf-89c2-f09d7bbb887a	1	cmrynrhe0000wgnwhix3mv84d	2026-09-17	t		2026-10-28 11:31:38.728054
21b57c4e-c3dc-4d52-a511-cbedef13c366	1	cmryo3747000dgnlvd0i71bs1	2026-09-17	t		2026-10-28 11:31:38.728798
d7503070-3945-419a-8927-78a1a448dd56	1	cmryo7spk0000gnk8tkbauba1	2026-09-17	t		2026-10-28 11:31:38.7295
70b63f76-478d-493e-8d44-d5eb21092ad2	1	cmryo5wpz000ggnlvfn48oath	2026-09-17	t		2026-10-28 11:31:38.73024
3f07af0c-f275-47dd-a1da-844aafd1a6d1	1	cmryob3i00003gnk8h7vs2q8i	2026-09-17	t		2026-10-28 11:31:38.730988
fad0faf7-a75d-4425-803d-435ecf413b75	1	cmryo3lb0000egnlvmwvz63bt	2026-09-17	t		2026-10-28 11:31:38.731742
8aa25f5c-1033-4c9e-b342-77b2b39dbd20	1	cmryni4o40000gnsb0ce8ipf2	2026-09-18	t		2026-10-28 11:31:38.732552
e4b09e72-34ac-4e24-b6ac-13e864330f03	1	cmryo885d0001gnk8fyv9zhnk	2026-09-18	t		2026-10-28 11:31:38.73333
856655b5-2976-4db6-9dad-7cc6550ba757	1	cmrynrhe0000wgnwhix3mv84d	2026-09-18	t		2026-10-28 11:31:38.734105
05e36293-cbbb-4353-880d-1e18672a2425	1	cmryo42ek000fgnlvb4j80hsk	2026-09-18	t		2026-10-28 11:31:38.734825
95396363-6171-46f4-a540-933e87428c00	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-18	t		2026-10-28 11:31:38.735553
52f4399d-e716-40f7-a7d6-ba7c47a630cb	1	cmryo5wpz000ggnlvfn48oath	2026-09-18	t		2026-10-28 11:31:38.736278
50c0e9c8-f4aa-4ca0-85e7-6ee81d61146d	1	cmryo3747000dgnlvd0i71bs1	2026-09-18	t		2026-10-28 11:31:38.736949
e025ea27-2f1f-4abc-88c0-63b5bfba3269	1	cmryo3lb0000egnlvmwvz63bt	2026-09-18	t		2026-10-28 11:31:38.737637
f8357d96-9fc7-41ca-b519-e1a7057b893d	1	cmryo7spk0000gnk8tkbauba1	2026-09-18	t		2026-10-28 11:31:38.738329
690e3b31-01e1-4cb9-b0fd-65285746d2fd	1	cmryo42ek000fgnlvb4j80hsk	2026-09-21	t		2026-10-28 11:31:38.738967
c8168a1c-d57d-464f-ac17-0b4a0b8b50b1	1	cmryo3747000dgnlvd0i71bs1	2026-09-21	t		2026-10-28 11:31:38.739696
0833eb18-bd34-42f5-87b5-8738845a5584	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-21	t		2026-10-28 11:31:38.740454
cc01b885-47db-48bf-85be-585eca86fa52	1	cmrynrhe0000wgnwhix3mv84d	2026-09-21	t		2026-10-28 11:31:38.741225
41a139c3-2eca-49ce-941c-b601491af87a	1	cmryni4o40000gnsb0ce8ipf2	2026-09-21	t		2026-10-28 11:31:38.741978
dff66f9c-dbcf-4c2e-b6f2-4d10aae653bd	1	cmryob3i00003gnk8h7vs2q8i	2026-09-21	t		2026-10-28 11:31:38.742687
be1d6523-b5a6-48d0-af7d-55be9e374aac	1	cmryo885d0001gnk8fyv9zhnk	2026-09-21	t		2026-10-28 11:31:38.743404
ebd79575-cae0-4dd1-964e-bc4fab9b1ed6	1	cmryo7spk0000gnk8tkbauba1	2026-09-21	t		2026-10-28 11:31:38.744006
2469fbf1-6735-4449-9f49-70356248df56	1	cmryo5wpz000ggnlvfn48oath	2026-09-21	t		2026-10-28 11:31:38.744628
cfda0e54-e83a-46e7-9ce6-982413a1885d	1	cmryo3lb0000egnlvmwvz63bt	2026-09-21	t		2026-10-28 11:31:38.745376
65bbc5a5-137e-4868-a5ec-52a80b337246	1	cmryo42ek000fgnlvb4j80hsk	2026-09-22	t		2026-10-28 11:31:38.746307
90c05467-f63e-4e18-b65d-a51402763e30	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-22	t		2026-10-28 11:31:38.747118
723715b2-e1ed-4775-82c2-4d782cbb2350	1	cmryo7spk0000gnk8tkbauba1	2026-09-22	t		2026-10-28 11:31:38.747908
2bc333c8-79e1-4ce4-825e-6edccae2fbe7	1	cmryo3747000dgnlvd0i71bs1	2026-09-22	t		2026-10-28 11:31:38.74867
7a4e9ebc-638f-48aa-aed5-71ffe433eb4c	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-22	t		2026-10-28 11:31:38.749436
576be108-0288-4caa-a01d-683d7c3efc06	1	cmrymq3ol0000gnf71bu5x88i	2026-09-22	t		2026-10-28 11:31:38.750199
87f512b0-8312-49a3-9a11-26825afb8948	1	cmryo885d0001gnk8fyv9zhnk	2026-09-22	t		2026-10-28 11:31:38.750837
05357c9d-a0f5-4124-971b-04cd100b21ae	1	cmryni4o40000gnsb0ce8ipf2	2026-09-22	t		2026-10-28 11:31:38.751577
17d8a3f4-18fa-4f64-9b0b-29dc45e1573e	1	cmryo5wpz000ggnlvfn48oath	2026-09-22	t		2026-10-28 11:31:38.752306
23d5eb85-f968-4fca-bec6-e2c781dc9762	1	cmryo3lb0000egnlvmwvz63bt	2026-09-22	t		2026-10-28 11:31:38.753185
3c0ff484-15c3-42c6-b2f8-a6e24b2da0e7	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-23	t		2026-10-28 11:31:38.753916
fcbdbea6-bbaf-474c-b26a-2335aacdffce	1	cmryob3i00003gnk8h7vs2q8i	2026-09-23	t		2026-10-28 11:31:38.754767
52101d43-4632-4350-943c-89c839909c2a	1	cmryo42ek000fgnlvb4j80hsk	2026-09-23	t		2026-10-28 11:31:38.755507
43b6eea8-72aa-4696-bbe5-53a0a107cb8c	1	cmryo3747000dgnlvd0i71bs1	2026-09-23	t		2026-10-28 11:31:38.756176
85dc323c-3b4d-4c73-b026-628977805df9	1	cmrynrhe0000wgnwhix3mv84d	2026-09-23	t		2026-10-28 11:31:38.756889
686a5fbe-eb4c-4d6b-921a-03e17836dfac	1	cmryo885d0001gnk8fyv9zhnk	2026-09-23	t		2026-10-28 11:31:38.757632
a9b81103-9d7d-4757-992b-5aba1d89caa1	1	cmryo5wpz000ggnlvfn48oath	2026-09-23	t		2026-10-28 11:31:38.758413
0a2dc809-625f-4d0f-b58e-ce6e610caed7	1	cmryni4o40000gnsb0ce8ipf2	2026-09-23	t		2026-10-28 11:31:38.759111
ecbf8e87-430e-4ef7-9ea7-e44845cb7feb	1	cmrymq3ol0000gnf71bu5x88i	2026-09-23	t		2026-10-28 11:31:38.759865
a80ce175-c907-4be4-a694-91a1b659bced	1	cmryo7spk0000gnk8tkbauba1	2026-09-23	t		2026-10-28 11:31:38.760555
1f537371-40fa-4e18-b5ba-dbb2ae2264c6	1	cmryo3747000dgnlvd0i71bs1	2026-09-24	t		2026-10-28 11:31:38.761215
7ffb74cf-2762-49d1-b9a5-e0052d8fc1d0	1	cmrymq3ol0000gnf71bu5x88i	2026-09-24	t		2026-10-28 11:31:38.761935
41a7ec56-d921-4461-a437-e7fae3035caf	1	cmryo42ek000fgnlvb4j80hsk	2026-09-24	t		2026-10-28 11:31:38.762554
7edcc95b-1d69-4174-8eea-53d74274713a	1	cmryo7spk0000gnk8tkbauba1	2026-09-24	t		2026-10-28 11:31:38.763333
d32f3aea-ec78-4e10-b56a-2d2437191352	1	cmryob3i00003gnk8h7vs2q8i	2026-09-24	t		2026-10-28 11:31:38.764078
0b7e6cde-fb87-4b9a-a6d2-2cbe82f1c57d	1	cmryo885d0001gnk8fyv9zhnk	2026-09-24	t		2026-10-28 11:31:38.764809
4627dae8-6e9a-4b5f-a336-fc253ca7691e	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-24	t		2026-10-28 11:31:38.765903
97180e4e-793c-4944-a78e-0969ebfd0949	1	cmryo5wpz000ggnlvfn48oath	2026-09-24	t		2026-10-28 11:31:38.766598
4d653ea0-073d-48f9-864c-1fa29f4a1bd3	1	cmryni4o40000gnsb0ce8ipf2	2026-09-24	t		2026-10-28 11:31:38.767352
88a21981-3d22-4352-9640-8cf814843b28	1	cmryob3i00003gnk8h7vs2q8i	2026-09-22	t		2026-10-28 11:31:38.76803
65efa4c1-59ef-433c-a073-5834fb5eea45	1	cmryo3lb0000egnlvmwvz63bt	2026-09-24	t		2026-10-28 11:31:38.768654
faf66fa4-5320-4096-b5e5-ee9899b3313c	1	cmrymq3ol0000gnf71bu5x88i	2026-09-25	t		2026-10-28 11:31:38.769413
f510cf18-b287-4f38-ba7a-dc2a8b50ee08	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-25	t		2026-10-28 11:31:38.770412
c22c0042-ac3d-40b2-8b77-8f7999a5486c	1	cmryo3747000dgnlvd0i71bs1	2026-09-25	t		2026-10-28 11:31:38.77113
13ab598a-d71b-4496-87a9-2e401f7907a4	1	cmrynrhe0000wgnwhix3mv84d	2026-09-25	t		2026-10-28 11:31:38.771825
81a7f591-e520-4993-bd7f-89adc519e39c	1	cmryni4o40000gnsb0ce8ipf2	2026-09-25	t		2026-10-28 11:31:38.772554
7099170b-ca8d-4a14-ac44-938b16d3c164	1	cmryo7spk0000gnk8tkbauba1	2026-09-25	t		2026-10-28 11:31:38.773418
d3f11616-50fa-4914-b9cd-c6071112437a	1	cmryo885d0001gnk8fyv9zhnk	2026-09-25	t		2026-10-28 11:31:38.774117
423d4bf0-2295-4593-90c5-86df6c4090bb	1	cmryo5wpz000ggnlvfn48oath	2026-09-25	t		2026-10-28 11:31:38.774787
21381c3e-8716-47b1-bfe2-89afc12b409c	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-25	t		2026-10-28 11:31:38.77551
b08e2148-26ef-4e9f-888c-f8331ae066c6	1	cmryo42ek000fgnlvb4j80hsk	2026-09-25	t		2026-10-28 11:31:38.776212
3e8073b7-6bc7-43c1-8f32-b69a17639e17	1	cmryo3lb0000egnlvmwvz63bt	2026-09-25	t		2026-10-28 11:31:38.776987
5de394b6-ab17-4281-b468-237a5fec355b	1	cmryob3i00003gnk8h7vs2q8i	2026-09-25	t		2026-10-28 11:31:38.777732
0bf7cf01-18fe-446e-9a43-febacfc9a72d	1	cmryob3i00003gnk8h7vs2q8i	2026-09-28	t		2026-10-28 11:31:38.778436
6ff2846b-9541-4c98-9f87-842000b0d3fa	1	cmryo3747000dgnlvd0i71bs1	2026-09-28	t		2026-10-28 11:31:38.779223
426a32e4-67c6-4d3a-bd32-a26c37f3999a	1	cmryni4o40000gnsb0ce8ipf2	2026-09-28	t		2026-10-28 11:31:38.779866
e6e5a5b2-db07-4d88-a957-a01cfbf662c0	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-28	t		2026-10-28 11:31:38.780493
43694166-8b70-456c-b9cb-609253e93949	1	cmryo7spk0000gnk8tkbauba1	2026-09-28	t		2026-10-28 11:31:38.781185
68dd3d3a-b85d-44d3-90d3-f98ded4ceafc	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-28	t		2026-10-28 11:31:38.781914
7bbaf74c-0fa4-487d-8591-33c643abe9ae	1	cmryo885d0001gnk8fyv9zhnk	2026-09-28	t		2026-10-28 11:31:38.782672
ff1fc981-b9d8-4453-bf15-42e0118e4649	1	cmryo5wpz000ggnlvfn48oath	2026-09-28	t		2026-10-28 11:31:38.783493
90a03b62-1cc6-494a-a007-c20c2069428b	1	cmrynrhe0000wgnwhix3mv84d	2026-09-28	t		2026-10-28 11:31:38.784304
1853dc63-0053-4554-ae69-05bf2e09ccf9	1	cmrymq3ol0000gnf71bu5x88i	2026-09-28	t		2026-10-28 11:31:38.785151
1cf1ad80-e8c9-4df3-a461-a8a21c3fc4fa	1	cmryo3lb0000egnlvmwvz63bt	2026-09-28	t		2026-10-28 11:31:38.785767
beb93a0e-f833-4bad-8eb6-60571d38a297	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-29	t		2026-10-28 11:31:38.78637
b98763b0-9070-4f93-bf2e-388214602726	1	cmryo7spk0000gnk8tkbauba1	2026-09-29	t		2026-10-28 11:31:38.787086
0fd90452-7baf-4e0e-81fe-4eeed873c17e	1	cmryo885d0001gnk8fyv9zhnk	2026-09-29	t		2026-10-28 11:31:38.787838
fc3d274e-3a1f-474e-959a-309815cd58e5	1	cmryo3747000dgnlvd0i71bs1	2026-09-29	t		2026-10-28 11:31:38.788615
606e8e61-ab9f-4090-b229-46870739cb52	1	cmrynrhe0000wgnwhix3mv84d	2026-09-29	t		2026-10-28 11:31:38.789344
a966685e-a7e3-4012-b12b-98b562cc3cc3	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-29	t		2026-10-28 11:31:38.789994
4f85d848-8e07-419e-8fc4-dfef22cd7c7c	1	cmrymq3ol0000gnf71bu5x88i	2026-09-29	t		2026-10-28 11:31:38.790646
d7516dd3-80cf-45c6-b327-e0fe4e428166	1	cmryo5wpz000ggnlvfn48oath	2026-09-29	t		2026-10-28 11:31:38.79143
6b6acd73-53cf-4fcc-abae-bb94adf50e48	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-30	t		2026-10-28 11:31:38.7921
1772a241-3683-49ee-92bc-5e3ba31be8af	1	cmryo3747000dgnlvd0i71bs1	2026-09-30	t		2026-10-28 11:31:38.792843
8e04211e-2cb9-4cae-acb2-ddf8c90e2e4a	1	cmrymq3ol0000gnf71bu5x88i	2026-09-30	t		2026-10-28 11:31:38.793593
a364bf2c-5025-4920-b8bc-4e74f3d9054a	1	cmryo5wpz000ggnlvfn48oath	2026-09-30	t		2026-10-28 11:31:38.794444
b89b3345-e220-485f-8bab-c506a4393be9	1	cmrynrhe0000wgnwhix3mv84d	2026-09-30	t		2026-10-28 11:31:38.795409
048d468d-620f-4406-8399-89c28bf48fe5	1	cmryo7spk0000gnk8tkbauba1	2026-09-30	t		2026-10-28 11:31:38.796145
acec3429-1c4f-424f-a7db-fdc383f4305e	1	cmryo885d0001gnk8fyv9zhnk	2026-09-30	t		2026-10-28 11:31:38.796898
d874afae-54e0-480c-9149-a2ebb07c1b4a	1	cmryo885d0001gnk8fyv9zhnk	2026-10-01	t		2026-10-28 11:31:38.79755
e955cf29-2d2a-495f-93bb-5bb8df92cab5	1	cmryo3747000dgnlvd0i71bs1	2026-10-01	t		2026-10-28 11:31:38.798181
f8659430-4dde-4512-9a4f-551ae9f26c2c	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-01	t		2026-10-28 11:31:38.798912
b9474155-d29a-486e-bf00-85e8a1d79e0f	1	cmryo5wpz000ggnlvfn48oath	2026-10-01	t		2026-10-28 11:31:38.799667
4631b610-41a8-4266-ba0a-fd2072d849c0	1	cmrynrhe0000wgnwhix3mv84d	2026-10-01	t		2026-10-28 11:31:38.800399
c892023b-e599-422f-a489-52bc10414792	1	cmryo7spk0000gnk8tkbauba1	2026-10-01	t		2026-10-28 11:31:38.801126
de56b33f-8d5f-4553-a48c-ecd1623b8818	1	cmryo3lb0000egnlvmwvz63bt	2026-10-02	t		2026-10-28 11:31:38.801786
4adf0ba5-e156-4e16-915c-9cbd09c75749	1	cmryo3747000dgnlvd0i71bs1	2026-10-02	t		2026-10-28 11:31:38.802559
346c853e-28d7-4a1f-a00e-91526ee6999b	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-02	t		2026-10-28 11:31:38.803192
5ef57187-2b5b-4b4b-83a6-f7d8f139f5bb	1	cmryo885d0001gnk8fyv9zhnk	2026-10-02	t		2026-10-28 11:31:38.803853
68020e25-f2f2-40f5-b879-3081abeadf7e	1	cmryo7spk0000gnk8tkbauba1	2026-10-02	t		2026-10-28 11:31:38.804656
683422fd-5180-4dc4-a5f1-362acc71edaa	1	cmryo5wpz000ggnlvfn48oath	2026-10-02	t		2026-10-28 11:31:38.805448
e07b7154-1158-44fa-ba0f-4f5c29c83771	1	cmrynrhe0000wgnwhix3mv84d	2026-10-02	t		2026-10-28 11:31:38.80642
27674d59-4451-448c-850f-b354ba80ff1e	1	cmryo5wpz000ggnlvfn48oath	2026-10-04	t		2026-10-28 11:31:38.807519
328bfd13-4948-4bf5-bb4c-23c6f4063ff1	1	cmryo3747000dgnlvd0i71bs1	2026-10-05	t		2026-10-28 11:31:38.808479
e72f1841-c5f2-40b6-b2ab-57a391b025ca	1	cmrynrhe0000wgnwhix3mv84d	2026-10-05	t		2026-10-28 11:31:38.809177
957de6d1-f642-4065-a402-c462fe28345a	1	cmrymq3ol0000gnf71bu5x88i	2026-10-05	t		2026-10-28 11:31:38.810243
dd82a099-531a-448e-9b66-68b1abfd2fd7	1	cmryo885d0001gnk8fyv9zhnk	2026-10-05	t		2026-10-28 11:31:38.811104
26684db4-5bb6-408d-b2b1-52b9df492363	1	cmryo42ek000fgnlvb4j80hsk	2026-10-05	t		2026-10-28 11:31:38.811911
658aa0be-2c87-4078-a8f4-9d6964df0f96	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-05	t		2026-10-28 11:31:38.812696
6d803534-1949-47ee-8a48-ba1ddbb1da56	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-05	t		2026-10-28 11:31:38.813427
607e1957-c3a2-44aa-aa48-159b2a16cc95	1	cmryo5wpz000ggnlvfn48oath	2026-10-05	t		2026-10-28 11:31:38.81439
3c57d565-8e3e-43e8-b526-6d0321d034e8	1	cmryo3lb0000egnlvmwvz63bt	2026-10-05	t		2026-10-28 11:31:38.815137
65195b1f-e836-4a3a-87fa-a4b30f86e2af	1	cmryo7spk0000gnk8tkbauba1	2026-10-05	t		2026-10-28 11:31:38.815917
3b97c910-b2d9-4528-85ba-10f9b1722cd1	1	cmryo885d0001gnk8fyv9zhnk	2026-10-06	t		2026-10-28 11:31:38.816753
a0f7e5ee-c496-4c53-a251-d2d26054cf9e	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-06	t		2026-10-28 11:31:38.817431
1100c61a-4b76-43cf-9755-3591c25b9363	1	cmryo3747000dgnlvd0i71bs1	2026-10-06	t		2026-10-28 11:31:38.818185
ea4a5e72-c652-47a6-a032-6f6ed7d9693d	1	cmryni4o40000gnsb0ce8ipf2	2026-10-06	t		2026-10-28 11:31:38.818976
61ab4b09-7728-40c5-b26f-bbc952bbe1c0	1	cmryo42ek000fgnlvb4j80hsk	2026-10-06	t		2026-10-28 11:31:38.819714
0b27c1fb-7203-4afd-95f5-7deb487040c2	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-06	t		2026-10-28 11:31:38.820555
1dd9bcc2-dabc-4846-a918-3507a2d1f88e	1	cmryob3i00003gnk8h7vs2q8i	2026-10-06	t		2026-10-28 11:31:38.821263
81198f98-0e18-4abc-8931-f086de271830	1	cmryo5wpz000ggnlvfn48oath	2026-10-06	t		2026-10-28 11:31:38.821967
73df32fe-15b0-411a-aa62-5fdb13fbf0dd	1	cmryo7spk0000gnk8tkbauba1	2026-10-06	t		2026-10-28 11:31:38.822622
13524fe2-d354-4bf2-9300-d9bf441ee246	1	cmrymq3ol0000gnf71bu5x88i	2026-10-06	t		2026-10-28 11:31:38.823316
bcb8c0c5-4521-4715-b493-262673d37ad0	1	cmrymq3ol0000gnf71bu5x88i	2026-10-07	t		2026-10-28 11:31:38.824065
97cd3f13-c4a2-4f11-b72f-b66d2032ae03	1	cmrynrhe0000wgnwhix3mv84d	2026-10-07	t		2026-10-28 11:31:38.824831
39f6bd10-c90d-447c-a682-955389bc621c	1	cmryni4o40000gnsb0ce8ipf2	2026-10-07	t		2026-10-28 11:31:38.825571
40132fc3-1d64-4be0-b820-ed42ff4181e3	1	cmryo7spk0000gnk8tkbauba1	2026-10-07	t		2026-10-28 11:31:38.826306
6f32abc9-8f03-48e1-b8a9-795b865b3392	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-07	t		2026-10-28 11:31:38.827011
f193ac50-8135-45c4-ba0f-fe44074b8335	1	cmryo885d0001gnk8fyv9zhnk	2026-10-07	t		2026-10-28 11:31:38.827706
3e3ea756-9b9b-415a-af1a-bb104cbdc25c	1	cmryo42ek000fgnlvb4j80hsk	2026-10-07	t		2026-10-28 11:31:38.828369
4243fc79-c464-44b3-9460-313e7819ebe4	1	cmryo3747000dgnlvd0i71bs1	2026-10-07	t		2026-10-28 11:31:38.828987
da7c90ad-767c-4555-b99c-722b0d74121b	1	cmryo5wpz000ggnlvfn48oath	2026-10-07	t		2026-10-28 11:31:38.829782
b972d9fd-513f-410a-a547-7be7ada28a02	1	cmrynrhe0000wgnwhix3mv84d	2026-10-06	t		2026-10-28 11:31:38.830583
e6e9a355-1ff5-43f7-aba1-07635ec92a5a	1	cmryo3lb0000egnlvmwvz63bt	2026-10-06	t		2026-10-28 11:31:38.831367
48fe0bad-a823-41b6-839e-058c3559a0fb	1	cmryo3lb0000egnlvmwvz63bt	2026-10-07	t		2026-10-28 11:31:38.832137
e020f767-e8f1-4031-a924-94d546e4eb8b	1	cmryo3lb0000egnlvmwvz63bt	2026-09-29	t		2026-10-28 11:31:38.83284
8400cb2c-c002-41bc-8443-68727fe46138	1	cmryo3lb0000egnlvmwvz63bt	2026-09-30	t		2026-10-28 11:31:38.83365
9d75216a-b4e0-432d-9f99-ade30be39ec2	1	cmryo3lb0000egnlvmwvz63bt	2026-10-01	t		2026-10-28 11:31:38.834329
bdefc82a-6c43-4350-903c-517ddd6ef06f	1	cmrymq3ol0000gnf71bu5x88i	2026-10-01	t		2026-10-28 11:31:38.834984
3c484ecf-f100-441c-9726-ea61d79c1d3e	1	cmrymq3ol0000gnf71bu5x88i	2026-10-02	t		2026-10-28 11:31:38.835792
3abbf175-fc1c-4909-8474-3cd5953d6fa7	1	cmryob3i00003gnk8h7vs2q8i	2026-10-07	t		2026-10-28 11:31:38.836618
32772305-4778-4c41-890f-9ed6e45bd74b	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-07	t		2026-10-28 11:31:38.837462
cebd4e56-abba-4335-bfe2-96e2b6dc70e1	1	cmryo3747000dgnlvd0i71bs1	2026-10-08	t		2026-10-28 11:31:38.838246
ee3cf6d8-a3f7-4e3e-99cb-0c9ee384863a	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-08	t		2026-10-28 11:31:38.838978
2698ec71-59b9-43fd-8719-337459beb670	1	cmryob3i00003gnk8h7vs2q8i	2026-10-08	t		2026-10-28 11:31:38.839707
0d10fafa-3047-4d4a-b7c2-e6a6780ac6e9	1	cmrynrhe0000wgnwhix3mv84d	2026-10-08	t		2026-10-28 11:31:38.840461
d18dd48f-fc68-49d7-9c34-bd8b379a4015	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-08	t		2026-10-28 11:31:38.841101
5337ea7f-d10a-4688-958c-88b209966d4c	1	cmryo885d0001gnk8fyv9zhnk	2026-10-08	t		2026-10-28 11:31:38.841865
11064fe3-5a8c-48b2-9d77-b3eb128e696d	1	cmryo5wpz000ggnlvfn48oath	2026-10-08	t		2026-10-28 11:31:38.842698
1812fd3e-0b28-4db9-b104-67efbc368eb8	1	cmryo42ek000fgnlvb4j80hsk	2026-10-08	t		2026-10-28 11:31:38.84341
8e1b7996-c792-4d79-aaa3-6662c02e9cba	1	cmryni4o40000gnsb0ce8ipf2	2026-10-08	t		2026-10-28 11:31:38.844259
1ed6e51d-a6f8-4e5d-855d-91e92428f827	1	cmryo7spk0000gnk8tkbauba1	2026-10-08	t		2026-10-28 11:31:38.844995
59747b08-96f1-48dd-9fb5-cc9afdd04060	1	cmrymq3ol0000gnf71bu5x88i	2026-10-08	t		2026-10-28 11:31:38.845681
8d30069c-1091-4048-acd4-54a0bab97a97	1	cmryo3lb0000egnlvmwvz63bt	2026-10-08	t		2026-10-28 11:31:38.846308
8134b926-1ff5-4ce2-91b1-132af6907978	1	cmryo885d0001gnk8fyv9zhnk	2026-10-09	t		2026-10-28 11:31:38.846944
2cc45e69-f786-4a79-9252-cc4bf044c340	1	cmryo7spk0000gnk8tkbauba1	2026-10-09	t		2026-10-28 11:31:38.847674
6ea0b98e-6071-4df1-a6e4-d399bc816372	1	cmryo3747000dgnlvd0i71bs1	2026-10-09	t		2026-10-28 11:31:38.84843
962de02b-6f47-49f7-8119-53f9fca066e4	1	cmryni4o40000gnsb0ce8ipf2	2026-10-09	t		2026-10-28 11:31:38.849482
09e97cc4-7a07-4e46-ae36-8bdf5f07dcb8	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-09	t		2026-10-28 11:31:38.850331
89e542ad-f27d-49e6-b4b6-950b537accb3	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-09	t		2026-10-28 11:31:38.851102
9b2bf2c5-a546-45ff-9937-679bbd080d73	1	cmryob3i00003gnk8h7vs2q8i	2026-10-09	t		2026-10-28 11:31:38.851844
fa0df5cc-cef2-43c9-a9e3-011fa3b370b2	1	cmryo5wpz000ggnlvfn48oath	2026-10-09	t		2026-10-28 11:31:38.852509
96f9f14f-78a3-4fbb-902e-c8e9a540746f	1	cmryo42ek000fgnlvb4j80hsk	2026-10-09	t		2026-10-28 11:31:38.853146
7a18a120-d92a-419d-b564-e2c6542f5e57	1	cmrynrhe0000wgnwhix3mv84d	2026-10-09	t		2026-10-28 11:31:38.853857
5c5f9aa4-b148-46c0-9397-ebbb42a131da	1	cmryni4o40000gnsb0ce8ipf2	2026-10-12	t		2026-10-28 11:31:38.854631
5af6970c-e04d-44f1-8322-9e2397d008e0	1	cmryo3747000dgnlvd0i71bs1	2026-10-12	t		2026-10-28 11:31:38.855449
b989f0b6-4b09-4f35-b6d8-0cc84c323647	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-12	t		2026-10-28 11:31:38.856304
daf954f9-1140-4751-8630-6ae84d3249a1	1	cmryo42ek000fgnlvb4j80hsk	2026-10-12	t		2026-10-28 11:31:38.857005
e575e05e-c066-4ae7-ac59-123d71ad4f00	1	cmrymq3ol0000gnf71bu5x88i	2026-10-12	t		2026-10-28 11:31:38.857703
3eb26b74-2708-4f29-bf63-2e9ba25d5d56	1	cmryob3i00003gnk8h7vs2q8i	2026-10-12	t		2026-10-28 11:31:38.858349
23bcaa59-2493-43e7-a5ac-77c968a13c21	1	cmryo885d0001gnk8fyv9zhnk	2026-10-12	t		2026-10-28 11:31:38.858965
134c9ec1-6f81-43bd-8dbb-6ecc41075c0d	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-12	t		2026-10-28 11:31:38.859652
1e5ee6b0-1414-43ff-b85b-11eab3b66683	1	cmryo7spk0000gnk8tkbauba1	2026-10-12	t		2026-10-28 11:31:38.860438
4ae59196-2bfe-409c-96a7-20f3562c7d38	1	cmrynrhe0000wgnwhix3mv84d	2026-10-12	t		2026-10-28 11:31:38.861227
2d4cd527-6d56-4ac9-b975-d05408b41545	1	cmryo3lb0000egnlvmwvz63bt	2026-10-12	t		2026-10-28 11:31:38.861991
6839f766-9182-48c6-bc0b-24eeb0b26ca8	1	cmryo3747000dgnlvd0i71bs1	2026-10-13	t		2026-10-28 11:31:38.862726
33e51d9a-e2dc-415c-a8c3-26c2c2763a59	1	cmryo885d0001gnk8fyv9zhnk	2026-10-13	t		2026-10-28 11:31:38.863517
4b98e44f-dabf-46c3-b84b-d87e37ac4eac	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-13	t		2026-10-28 11:31:38.864142
94096fce-5f41-4d02-9081-6e8b44a20a3a	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-13	t		2026-10-28 11:31:38.864804
792f7726-939b-40f0-97cf-6773d741cb7e	1	cmrymq3ol0000gnf71bu5x88i	2026-10-13	t		2026-10-28 11:31:38.865615
38217934-c608-4e5c-ad7f-b57b4b96e749	1	cmryo42ek000fgnlvb4j80hsk	2026-10-13	t		2026-10-28 11:31:38.866453
7ade9131-22e5-437a-acbe-830e91d40ecd	1	cmryob3i00003gnk8h7vs2q8i	2026-10-13	t		2026-10-28 11:31:38.867384
488df794-d023-4db2-a952-094ebb3f8bef	1	cmryo7spk0000gnk8tkbauba1	2026-10-13	t		2026-10-28 11:31:38.868282
52f10c1c-a737-4039-a8e4-c0e0acad6b21	1	cmryni4o40000gnsb0ce8ipf2	2026-10-13	t		2026-10-28 11:31:38.86926
08425b58-0f29-426b-ab7b-d0cc467f818d	1	cmrynrhe0000wgnwhix3mv84d	2026-10-13	t		2026-10-28 11:31:38.870043
8df3975e-50a7-4afc-a576-127674869e3f	1	cmryo3lb0000egnlvmwvz63bt	2026-10-13	t		2026-10-28 11:31:38.871246
71464173-7efa-42e3-b46a-8a1615303896	1	cmryo42ek000fgnlvb4j80hsk	2026-10-14	t		2026-10-28 11:31:38.871876
1d48fd70-2df9-4682-a3da-305fe1e8260e	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-14	t		2026-10-28 11:31:38.872635
836f3f38-abb1-4766-a5f0-0a25f23f6981	1	cmryo7spk0000gnk8tkbauba1	2026-10-14	t		2026-10-28 11:31:38.873634
4f086d90-9f2f-4d03-8a3f-6b2fc8b75b4e	1	cmryob3i00003gnk8h7vs2q8i	2026-10-14	t		2026-10-28 11:31:38.874377
25ae2768-0aa0-4487-ba58-11d0e3ae0d1e	1	cmrymq3ol0000gnf71bu5x88i	2026-10-14	t		2026-10-28 11:31:38.875234
96f90038-94b8-44fc-ad85-cb624231efaf	1	cmryo3747000dgnlvd0i71bs1	2026-10-14	t		2026-10-28 11:31:38.875958
f790fce3-f111-42a5-bb62-75d0c3ca07b3	1	cmryo885d0001gnk8fyv9zhnk	2026-10-14	t		2026-10-28 11:31:38.876686
34009089-1b16-4a3b-a032-c733c6161382	1	cmryo5wpz000ggnlvfn48oath	2026-10-14	t		2026-10-28 11:31:38.877366
f4c0f0e5-4e2f-4113-b44c-d607a23e1560	1	cmryo3lb0000egnlvmwvz63bt	2026-10-14	t		2026-10-28 11:31:38.878277
95e6cd49-242e-4d97-b08c-0f7e8484c52b	1	cmrynrhe0000wgnwhix3mv84d	2026-10-14	t		2026-10-28 11:31:38.878991
ca46a6dd-cc01-4e96-a780-5cfef900d9ed	1	cmryo3747000dgnlvd0i71bs1	2026-10-15	t		2026-10-28 11:31:38.879764
609d96f9-699a-4f80-a2af-44b22b151d46	1	cmryni4o40000gnsb0ce8ipf2	2026-10-15	t		2026-10-28 11:31:38.880568
1b64d81a-c289-406a-b606-fbe762ea1877	1	cmrynrhe0000wgnwhix3mv84d	2026-10-15	t		2026-10-28 11:31:38.881351
0d61071d-f664-4ad1-ac68-a56300ca7fee	1	cmryo885d0001gnk8fyv9zhnk	2026-10-15	t		2026-10-28 11:31:38.882067
9330a8b4-5c21-4ae5-abdf-b1349674b7a9	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-15	t		2026-10-28 11:31:38.882765
d0ae5dec-cd6c-4308-b638-3b6bd112cf9e	1	cmryo42ek000fgnlvb4j80hsk	2026-10-15	t		2026-10-28 11:31:38.883407
367564dc-9f31-4dad-91a5-5785f4ac012a	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-15	t		2026-10-28 11:31:38.884038
ef40fc28-7474-433a-9838-863f85d45bf3	1	cmryo5wpz000ggnlvfn48oath	2026-10-15	t		2026-10-28 11:31:38.884793
8d8b40a3-3352-4fc3-8e5f-22ad83ec4a0e	1	cmryo3lb0000egnlvmwvz63bt	2026-10-15	t		2026-10-28 11:31:38.885573
f5359315-9ed0-4a0d-8386-60a81aef3f9b	1	cmryob3i00003gnk8h7vs2q8i	2026-10-15	t		2026-10-28 11:31:38.886326
be04d472-0dd4-4d5c-9411-c7156677e833	1	cmrymq3ol0000gnf71bu5x88i	2026-10-16	t		2026-10-28 11:31:38.88704
b966eff6-6445-4960-a2ad-34aaae17f062	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-16	t		2026-10-28 11:31:38.887769
98770b73-1980-46f1-b229-597137cab96c	1	cmryo3747000dgnlvd0i71bs1	2026-10-16	t		2026-10-28 11:31:38.888453
1ef5698e-1e11-4566-b8d4-e05e1f1c0b4a	1	cmryni4o40000gnsb0ce8ipf2	2026-10-16	t		2026-10-28 11:31:38.889078
b84bbf5c-37f0-41c5-83d7-067604c783b3	1	cmryo885d0001gnk8fyv9zhnk	2026-10-16	t		2026-10-28 11:31:38.889743
662ebd76-41df-4a74-a0ac-a25706435ab9	1	cmryo7spk0000gnk8tkbauba1	2026-10-16	t		2026-10-28 11:31:38.890465
eae8a3ac-b5a0-462f-b5b7-30e6e4f44668	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-16	t		2026-10-28 11:31:38.891201
1c73df4b-6845-42b9-9627-027b9ca0b4b6	1	cmryo5wpz000ggnlvfn48oath	2026-10-16	t		2026-10-28 11:31:38.892087
3b0f7a20-5e87-434b-aa53-ade80f04d999	1	cmrynrhe0000wgnwhix3mv84d	2026-10-16	t		2026-10-28 11:31:38.892832
75e34bc7-c4be-4260-8e1f-54326248ffe4	1	cmryo3lb0000egnlvmwvz63bt	2026-10-16	t		2026-10-28 11:31:38.893592
914812a7-b24e-4065-970e-d7be99e96dca	1	cmryob3i00003gnk8h7vs2q8i	2026-10-16	t		2026-10-28 11:31:38.894325
a4b98dbf-6532-47c9-9aef-d7f304ff990f	1	cmryo5wpz000ggnlvfn48oath	2026-10-18	t		2026-10-28 11:31:38.894948
c840a08c-f20e-492c-a3ec-b30e1e97c4aa	1	cmryo7spk0000gnk8tkbauba1	2026-10-19	t		2026-10-28 11:31:38.895714
cb282e49-68d2-4814-9b63-83da7ce34d1b	1	cmryni4o40000gnsb0ce8ipf2	2026-10-19	t		2026-10-28 11:31:38.896441
399afe5e-fa75-4d20-9a62-a73dcee34357	1	cmrynrhe0000wgnwhix3mv84d	2026-10-19	t		2026-10-28 11:31:38.897322
e50029d1-1b19-4445-aed9-2319deb58f4f	1	cmryo3747000dgnlvd0i71bs1	2026-10-19	t		2026-10-28 11:31:38.898016
3efd00dd-bfa4-4ff8-9654-e990c6acc702	1	cmrymq3ol0000gnf71bu5x88i	2026-10-19	t		2026-10-28 11:31:38.898745
13344571-ea0f-47fe-b81a-b93c0dfaa2c0	1	cmryo885d0001gnk8fyv9zhnk	2026-10-19	t		2026-10-28 11:31:38.899487
b2907c8f-2dce-4d71-92c3-2cd57f462a4b	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-19	t		2026-10-28 11:31:38.900307
e5635b10-2e3c-412a-9de5-6306f9523e59	1	cmryo5wpz000ggnlvfn48oath	2026-10-19	t		2026-10-28 11:31:38.900937
08a3a94f-b8d2-41f4-89e2-763b7396fcc8	1	cmryob3i00003gnk8h7vs2q8i	2026-10-19	t		2026-10-28 11:31:38.901597
66d85ed8-449f-44b7-b1a1-ff7cc7a2d1c2	1	cmryo42ek000fgnlvb4j80hsk	2026-10-19	t		2026-10-28 11:31:38.902389
effba20e-936b-4cd2-8952-11ebc907913a	1	cmryo3lb0000egnlvmwvz63bt	2026-10-19	t		2026-10-28 11:31:38.903138
8dda2361-ecd9-4a18-a13c-6946e0a5dda2	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-19	t		2026-10-28 11:31:38.903979
d712c803-5a18-4d80-b650-c551d163a68a	1	cmryo42ek000fgnlvb4j80hsk	2026-10-20	t		2026-10-28 11:31:38.904761
0293297a-1a8c-4c50-aa72-a369a6b8126f	1	cmryni4o40000gnsb0ce8ipf2	2026-10-20	t		2026-10-28 11:31:38.905491
9b7a4db2-60cb-486b-9094-c72d1865ccb8	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-20	t		2026-10-28 11:31:38.906233
61df1e9a-31f9-4cb5-ae4e-3882b3e34c53	1	cmryo885d0001gnk8fyv9zhnk	2026-10-20	t		2026-10-28 11:31:38.906918
ee794ef0-36f6-4117-8e3d-535a7dbe6586	1	cmryo5wpz000ggnlvfn48oath	2026-10-20	t		2026-10-28 11:31:38.908037
c73b2593-9152-45f2-bda9-39b8ca8cc1e6	1	cmrymq3ol0000gnf71bu5x88i	2026-10-20	t		2026-10-28 11:31:38.908803
fac6e2fc-8a0a-4e4c-a8ae-617cad41d9f2	1	cmryo3747000dgnlvd0i71bs1	2026-10-20	t		2026-10-28 11:31:38.909597
c05c3d7a-7aaa-4d62-b926-70d5e6b35ac0	1	cmryo7spk0000gnk8tkbauba1	2026-10-20	t		2026-10-28 11:31:38.910337
2f94123c-ecd3-40cf-be47-f339283c11e8	1	cmryob3i00003gnk8h7vs2q8i	2026-10-20	t		2026-10-28 11:31:38.911287
f0bbc136-1756-4a9e-a6bc-1d6fa95a3b3b	1	cmryo3lb0000egnlvmwvz63bt	2026-10-20	t		2026-10-28 11:31:38.911999
95174212-fdb8-4147-9abc-b8632a77b30e	1	cmrynrhe0000wgnwhix3mv84d	2026-10-20	t		2026-10-28 11:31:38.912704
85564191-f63f-4cd1-9e2d-c31ab5fd1fcc	1	cmryo3747000dgnlvd0i71bs1	2026-10-21	t		2026-10-28 11:31:38.913384
02880c8d-3bbf-4f9d-8046-2b9128d59569	1	cmryo42ek000fgnlvb4j80hsk	2026-10-21	t		2026-10-28 11:31:38.914068
e0aeae9b-fc21-48bd-b917-72ae36927032	1	cmryo7spk0000gnk8tkbauba1	2026-10-21	t		2026-10-28 11:31:38.914791
643ed5cf-cbd3-43ad-8abd-4c00fd141148	1	cmryni4o40000gnsb0ce8ipf2	2026-10-21	t		2026-10-28 11:31:38.915558
3778beb3-b617-47b6-bc68-176befa4632a	1	cmrymq3ol0000gnf71bu5x88i	2026-10-21	t		2026-10-28 11:31:38.916298
f9248ec0-e65f-48a4-a14b-4817cc20335b	1	cmryo885d0001gnk8fyv9zhnk	2026-10-21	t		2026-10-28 11:31:38.917079
ad18c017-8593-46b4-89b6-4db241397810	1	cmryob3i00003gnk8h7vs2q8i	2026-10-21	t		2026-10-28 11:31:38.917771
d0a9c111-5605-4f1a-b05d-57588da4ee34	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-21	t		2026-10-28 11:31:38.918468
638c2179-0356-4fa0-ba5a-23acc380568f	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-21	t		2026-10-28 11:31:38.919087
430d1a9a-ed82-4535-bbec-90d69045f07f	1	cmryo5wpz000ggnlvfn48oath	2026-10-21	t		2026-10-28 11:31:38.919756
c3f27111-3ae2-485f-b032-7691bd10764a	1	cmrynrhe0000wgnwhix3mv84d	2026-10-21	t		2026-10-28 11:31:38.92051
0682bfef-b8cd-487f-bd99-f13bfb962e36	1	cmryo3lb0000egnlvmwvz63bt	2026-10-21	t		2026-10-28 11:31:38.921242
c4d4ffc8-358e-41be-8361-2d801aac6e08	1	cmryo7spk0000gnk8tkbauba1	2026-10-22	t		2026-10-28 11:31:38.921973
9d9613e4-b483-4501-a5b0-6349ba39875b	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-22	t		2026-10-28 11:31:38.922695
0ca63140-5836-4637-badf-19219cd7517b	1	cmryo3747000dgnlvd0i71bs1	2026-10-22	t		2026-10-28 11:31:38.923409
a5a01170-4e7f-4de3-a46e-aa6946b28156	1	cmryo885d0001gnk8fyv9zhnk	2026-10-22	t		2026-10-28 11:31:38.924099
26dc1e57-741e-482b-ac9e-b229dd7dbd29	1	cmrymq3ol0000gnf71bu5x88i	2026-10-22	t		2026-10-28 11:31:38.924726
8526f91c-4f6b-44cf-a8df-bb8ac67e28da	1	cmryni4o40000gnsb0ce8ipf2	2026-10-22	t		2026-10-28 11:31:38.925411
c7ffd696-ff94-4bbd-9f69-a4e5c282ddf6	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-22	t		2026-10-28 11:31:38.926115
2b53894e-638c-4f2f-914f-2127c8d8607a	1	cmryo42ek000fgnlvb4j80hsk	2026-10-22	t		2026-10-28 11:31:38.926822
b610359c-d707-433f-8197-1e7411ca4365	1	cmryob3i00003gnk8h7vs2q8i	2026-10-22	t		2026-10-28 11:31:38.927543
d05c5d9b-39b7-453c-b720-89c0a3867da7	1	cmryo3lb0000egnlvmwvz63bt	2026-10-22	t		2026-10-28 11:31:38.928374
324dac44-a1c3-4de0-ac2f-af36d4ce0d18	1	cmryo42ek000fgnlvb4j80hsk	2026-10-23	t		2026-10-28 11:31:38.929053
22cd0d0a-bec3-4d94-b162-b3494df0fbe9	1	cmryo7spk0000gnk8tkbauba1	2026-10-23	t		2026-10-28 11:31:38.929719
b4fca631-8c00-46c0-98ca-6a06682ad3af	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-23	t		2026-10-28 11:31:38.930341
d6f9f3eb-221f-4e60-a0b6-9d023eabb06a	1	cmryo3747000dgnlvd0i71bs1	2026-10-23	t		2026-10-28 11:31:38.931011
53461dec-acab-4414-be79-b50c1efeb23d	1	cmryo885d0001gnk8fyv9zhnk	2026-10-23	t		2026-10-28 11:31:38.93174
17dda211-713c-49fb-a6ec-411545f37025	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-23	t		2026-10-28 11:31:38.932565
f6e6a1a3-6106-4efa-a4f6-7c01f3868ba9	1	cmryob3i00003gnk8h7vs2q8i	2026-10-23	t		2026-10-28 11:31:38.933336
2f53ae56-fda0-4d04-b8d1-a637b581cbb8	1	cmryob3i00003gnk8h7vs2q8i	2026-10-26	t		2026-10-28 11:31:38.934073
3f32cecb-79ac-4c52-a982-95b16c9e0975	1	cmryo7spk0000gnk8tkbauba1	2026-10-26	t		2026-10-28 11:31:38.93475
4d4ef5de-7199-4270-b8d6-6dafb49b90ad	1	cmryo42ek000fgnlvb4j80hsk	2026-10-26	t		2026-10-28 11:31:38.935479
f56ae05d-e468-45f6-8f2c-dbedf2800be1	1	cmryo5wpz000ggnlvfn48oath	2026-10-26	t		2026-10-28 11:31:38.936138
f2846daa-ce6e-4267-bea6-c7ea9a38a4d9	1	cmryo3747000dgnlvd0i71bs1	2026-10-26	t		2026-10-28 11:31:38.936839
e2099079-e9b6-423e-8b24-4d8d2bc8e0d1	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-26	t		2026-10-28 11:31:38.937579
40cd729d-76a7-4b70-a2cb-b8cfb12991a3	1	cmryo3lb0000egnlvmwvz63bt	2026-10-26	t		2026-10-28 11:31:38.938357
dbee43c7-a2a5-493d-b65b-b66c7ce9596d	1	cmrymq3ol0000gnf71bu5x88i	2026-10-26	t		2026-10-28 11:31:38.939067
d194e571-a65a-4b15-97dd-f2df34a64fe3	1	cmryo885d0001gnk8fyv9zhnk	2026-10-26	t		2026-10-28 11:31:38.939795
d9614cdf-dfb7-45b2-a375-81e830598d1d	1	cmryob3i00003gnk8h7vs2q8i	2026-10-27	t		2026-10-28 11:31:38.940554
f1ea5a9b-bb64-4a3a-85d2-a531f1b35336	1	cmryo7spk0000gnk8tkbauba1	2026-10-27	t		2026-10-28 11:31:38.941316
cf1e9429-c105-42ba-a567-e6d801eb5963	1	cmryo885d0001gnk8fyv9zhnk	2026-10-27	t		2026-10-28 11:31:38.941995
ae421cad-a0b1-4370-9319-a05fa85c6c42	1	cmryo3747000dgnlvd0i71bs1	2026-10-27	t		2026-10-28 11:31:38.942826
d5b7b3d4-763a-46cc-a429-b1bb37088b07	1	cmryo42ek000fgnlvb4j80hsk	2026-10-27	t		2026-10-28 11:31:38.943605
5622b8d7-518e-4e48-a075-6902425783dc	1	cmryo5wpz000ggnlvfn48oath	2026-10-27	t		2026-10-28 11:31:38.944398
8aeeb21d-6065-46d8-8801-7f77e9989f65	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-27	t		2026-10-28 11:31:38.945099
0c2904bf-365b-4e0a-9cf9-c7831c234e45	1	cmrymq3ol0000gnf71bu5x88i	2026-10-27	t		2026-10-28 11:31:38.945924
6ca7d29c-c8b1-431d-bd6d-a53d1c79db2b	1	cmryo3lb0000egnlvmwvz63bt	2026-10-27	t		2026-10-28 11:31:38.946671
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
229ec1be-babf-410f-8bf5-2ec8c066f696	1	cmryo3747000dgnlvd0i71bs1	2026-07-27	önceki gün ile aynı			[]	2026-10-28 11:31:37.149286
ff4148ba-eb99-43f5-8fd6-af7f9e016303	1	cmryo42ek000fgnlvb4j80hsk	2026-07-27	vt ekibi istegine gore oid alanlari view scriptlerine eklenecek. postgre tarafında stage tabloları oluşturulacak. Fırat Olgaça mail atmıştı değişiklik olursa guncellemeler yapılacak değilse cevap script leri ile devam edeceğiz. istek sciptleri vt ekibine gonderdik donuş yaparlarsa tekrar değerlendirilcek	toplantı,tasarım		[]	2026-10-28 11:31:37.150323
9fbeff76-db18-4319-a669-a65d4a3d1e4e	1	cmryob3i00003gnk8h7vs2q8i	2026-07-27	Bu gün EVDB-9927 deki üst limit hatası çözülecek. EVDB-9991de iptal tarihi ve iptal neden ile ilgili Feride Hanımla konuştuk. Popupdaki diğer alanlar tamam. Ekrandaki son eksikler tamamlanacak. 			[]	2026-10-28 11:31:37.151226
c29bbffe-7350-415c-b301-b399166a9758	1	cmryo3lb0000egnlvmwvz63bt	2026-07-27	iş bekliyorum.			[]	2026-10-28 11:31:37.152062
0c55e7ec-7dce-4a0d-9d9d-4ce6708f7a22	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-27	merhaba. epdk yer alan mükelleflerden teminat veren ve vermeyen ayrılması ayrıca verilen teminatların yeterli olup olmadığı ile ilgili veriler üzerinde çalışılıyor.			[]	2026-10-28 11:31:37.152848
bfbe4091-82eb-4125-8f3c-af079af34fc1	1	cmrynrhe0000wgnwhix3mv84d	2026-07-27	Veri sözlüğü devam ediyor. Referans tablolar eklenecek. Düzeltmeler yapılıyor.			[]	2026-10-28 11:31:37.153648
6c1ee780-56a9-4f3a-8687-3abc17faaf38	1	cmryo885d0001gnk8fyv9zhnk	2026-07-27	Belge Görüntüleme de Haktan servisi yazdı, şimdi onun üzerinde çalışıyorum.			[]	2026-10-28 11:31:37.154508
c060eee4-fcbc-4f4e-8413-8825e385fec0	1	cmryo7spk0000gnk8tkbauba1	2026-07-27	- ANALIZEVDB-1340  :e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n- EBLGTST-7 : eBelge görüntüleme querysql ile yazılan yeni servise limit eklenmesi servis testi\r\n-TESTEVDB-3538 :E-Haciz Kat'i Düzenleme Ekranında Üst Limit Eklenmesi testi\r\n-TESTEVDB-3598 :genelGibintranetServices_anaTakipSorgulama / DYNAMIC_SP_OLUSTUR : TUZEL_ORTAK_TAKIP_SORGULA testi 		https://jira.gelirler.gov.tr/browse/EBLGTST-7 ,https://jira.gelirler.gov.tr/browse/TESTEVDB-3538?filter=15394 , https://jira.gelirler.gov.tr/browse/TESTEVDB-3598?filter=15394 , https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1340?filter=15394	[]	2026-10-28 11:31:37.15528
e0092126-c072-4391-b6fa-2f1a1c31a99c	1	cmryni4o40000gnsb0ce8ipf2	2026-07-27	BİLGİ GÜVENLİĞİ FARKINDALIK EĞİTİMİ'ni yapıyorum. Gibintra işinden devam ediyorum. Bittikten sonra takipIlanWorker programındaki hataya bakmayı planlıyorum. 	Bugfix	EVDB-10030	[]	2026-10-28 11:31:37.155979
2637abea-36e5-4da8-84c8-e12e6b926cb0	1	cmrymq3ol0000gnf71bu5x88i	2026-07-27	PYO-3247 Altındaki işlerin son durumu güncellenecek\r\nPYO-4348 örnek yazı hazırlanacak		https://jira.gelirler.gov.tr/browse/PYO-3247\r\nhttps://jira.gelirler.gov.tr/browse/PYO-4348\r\n	[]	2026-10-28 11:31:37.156632
f51ae0f0-2e32-4e8b-b1d6-2cf79c2d0207	1	cmryob3i00003gnk8h7vs2q8i	2026-07-28	EVDB-9927 deki üst limit hatası çözüldü. EVDB-9991e haciz kati düzenleme popunda mükerrer kayıtlar geliyor. Bu gün o hatayı çözmeye çalışacağım.			[]	2026-10-28 11:31:37.157384
98cfc6b4-e43f-42f8-8ef6-4e7e6d652b83	1	cmryo42ek000fgnlvb4j80hsk	2026-07-28	69.127 de cevap tabloları için scriptler ve postgrede stg tabloları oluşturmaya devam ediyorum. history tablolarınada bakacağım. Çarşamba günü scriptlerin -stg lerin üzerinden geçersek iyi olur.	tasarım,veri tabanı	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.15812
066a3c48-e471-4124-b2ab-4f5f4771c0d8	1	cmrynrhe0000wgnwhix3mv84d	2026-07-28	önceki gün ile aynı. ve https://jira.gelirler.gov.tr/browse/EVDBS-51674 işi için senol beyden geri dönüş bekliyorum.			[]	2026-10-28 11:31:37.158887
32f0ff36-9511-412a-8d8b-1ef678f0a5a9	1	cmryni4o40000gnsb0ce8ipf2	2026-07-28	Dün Tomcat hatasıyla uğraştım. Dünden devam edeceğim. Ayrıca nöbetçiyim.	bugfix	EVDB-10030\r\nEVDB-10144	[]	2026-10-28 11:31:37.15962
58088d09-5738-4902-9a94-6acc465ee267	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-28	merhaba. epdk tarafında teminat veren ve vermeyen ile teminatı eksik olan ya da eksik olmayan mükelleflerin çalışmasına devam ediliyor.\r\n			[]	2026-10-28 11:31:37.160314
0b0aaf4f-08f7-4747-92cc-f6c8a7a8a6c8	1	cmryo885d0001gnk8fyv9zhnk	2026-07-28	Belge Görüntüleme yeni servis çalışması devam ediyor.		https://jira.gelirler.gov.tr/browse/EBELGE-74	[]	2026-10-28 11:31:37.161012
21ce7c5b-605d-4cd8-9511-dde4bfbb4215	1	cmryo7spk0000gnk8tkbauba1	2026-07-28	- ANALIZEVDB-1340  :e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n-TESTEVDB-3598 :genelGibintranetServices_anaTakipSorgulama / DYNAMIC_SP_OLUSTUR : TUZEL_ORTAK_TAKIP_SORGULA testi\r\n		https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1340?filter=15394 , https://jira.gelirler.gov.tr/browse/TESTEVDB-3598?filter=15394	[]	2026-10-28 11:31:37.161627
be7a4e54-0f8a-4610-91db-8c6f4fdda5b6	1	cmrymq3ol0000gnf71bu5x88i	2026-08-04	GIBintranet tapu servisleri yazılacak. 			[]	2026-10-28 11:31:37.203103
9293b639-8160-4f83-913d-e76cf2f26041	1	cmryo3747000dgnlvd0i71bs1	2026-07-28	TebligZarfi için yurtiçi ikamet ve işyeri adres alanlarının eski haline dönüştürülmesi için fllc dosyası eski haline alındı. adresyazdırma servisleri de eski haline alınıp teste yüklenecek.\r\nYurtdışı adres için ülke bilgisi için tablo Engin abiyle görüşülecek			[]	2026-10-28 11:31:37.162257
13ba6de1-63b0-4df4-8996-aad015ae77bb	1	cmrymq3ol0000gnf71bu5x88i	2026-07-28	EHaciz para isteme yazısı işi devam. Murat Fındıktan bilgi bekleniyor. \r\nŞubeden müdür onayı olacak mı son karar bekleniyor. \r\nNoter işleniyorda bekleyen kayıtların tekrar işleme alınması için ekran yapılacak. \r\nHesap bulunmayan ehaciz isteklerinin toplu iptal edilmesi uygulamasının devreye alınması ile ilgili mail atılacak.\r\nGIBIntranet'e verilen servis için düzenleme yapılacak. 	ehaciz banka, ehaciz noter, GIBIntranet		[]	2026-10-28 11:31:37.163232
e4a060d4-6d9b-46c5-a285-a113ddf880aa	1	cmryo3lb0000egnlvmwvz63bt	2026-07-28	önceki gün ile aynı			[]	2026-10-28 11:31:37.164007
f967da7b-75ce-49f9-93dc-7e5d16909d0b	1	cmryo42ek000fgnlvb4j80hsk	2026-07-29	Yeni Banka Haciz Veri tabanlarının göç scriptlerine devam ediyorum. daha önce yapılanları create ddl sql ve sciprt sql lere aldım. açıklamalar ekledim. history ler kaldı onlara devam edeceğim. confluencede ilgili yerlere attım. konu ile ilgili vt ekibinide içeren bilgi maili hazırladım. scriptlere devam edeceğim.	tasarım,veri tabanı, ehaciz banka		[]	2026-10-28 11:31:37.164795
4caebe10-7db5-4441-86d9-9363250e4426	1	cmryo7spk0000gnk8tkbauba1	2026-07-29	-TESTEVDB-3598 :genelGibintranetServices_anaTakipSorgulama / DYNAMIC_SP_OLUSTUR : TUZEL_ORTAK_TAKIP_SORGULA testi\r\n-TESTEVDB-3564 :E-Haciz Kat'i Düzenleme Ekranında Güncelleme Talebi testi(“Mükellefe düzenlenen Haciz Bildirileri pop up HB ONAY TARİHİ”,“HB İPTAL ZAMANI”, “İPTAL NEDENİ” ve “İPTAL EDEN KULLANICI ADI” bilgilerinin eklenmesi )\r\n\r\n	ehaciz Banka , Takip ,test	https://jira.gelirler.gov.tr/browse/TESTEVDB-3598?filter=15394 , https://jira.gelirler.gov.tr/browse/TESTEVDB-3564	[]	2026-10-28 11:31:37.165508
1afefced-e48d-4992-985c-ac567d64af0e	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-29	epdk teminat vermeyenlerde eksik olup olmadığı incelenecek.\r\n			[]	2026-10-28 11:31:37.16618
de4832b7-9bcd-4b66-9433-e2ba4e415e67	1	cmryo885d0001gnk8fyv9zhnk	2026-07-29	EBELGE-74 Belge Görüntüleme işinde yeni yazılan metodun dinamik olmaması nedeniyle ara verildi. Bunun yerine EBELGE-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları işine başlandı.		https://jira.gelirler.gov.tr/browse/EBELGE-80\r\nhttps://jira.gelirler.gov.tr/browse/EBELGE-74	[]	2026-10-28 11:31:37.166866
6ade185d-3d9c-4a52-904a-3a2d0a02372d	1	cmrynrhe0000wgnwhix3mv84d	2026-07-29	Veri sözlüğü bitti. Son updatelere bakıp güncelleme yapılacak. Linkteki jira için şenol beyden geri dönüş bekliyorum.		https://jira.gelirler.gov.tr/browse/EVDBS-51674	[]	2026-10-28 11:31:37.167507
2c70427a-ac9e-40af-9e26-f6d618f02cea	1	cmryo3747000dgnlvd0i71bs1	2026-07-29	Tebliğ Zarfı yurtdışı adresi için ülke koduna bakılacak tablo veya servis için Engin abiyle görüşülecek			[]	2026-10-28 11:31:37.168299
f5fdd01c-3615-465c-86f3-42958b296cfa	1	cmryob3i00003gnk8h7vs2q8i	2026-07-29	EVDB-9991 i dün tamamladım teste attım testten geri dönüş gelirse ilgilenirim. Onun dışında işim yok yeni iş talep ettim bekliyorum. EVDBS-51734 işini Engin abi ile görüşeceğim.			[]	2026-10-28 11:31:37.169054
fce22327-ffd9-4fe4-aa72-b8b628d368fb	1	cmryo3lb0000egnlvmwvz63bt	2026-07-29	dünle aynı			[]	2026-10-28 11:31:37.169821
c36ad297-6590-4090-a0f3-d2f5223c499e	1	cmryni4o40000gnsb0ce8ipf2	2026-07-29	Gibintranet işini dün teste attım. TakipIlanWorker  programındaki hataya bakıyorum.	bugfix	EVDB-10144	[]	2026-10-28 11:31:37.170563
36214f7e-88e3-4921-bd72-8970009de97a	1	cmrymq3ol0000gnf71bu5x88i	2026-07-29	EVDB-10117 - Haciz Varakası Düzenlenmeyen Mükellefler Listesi SP Güncellemesi\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDB-6812 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİ\r\nEVDB-9755 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ - Şubeden sıralama ile alakalı bilgi bekleniyor.\r\nEVDB-4793 - GİBIntranet Borç Listelerine Ortak Takiplerinin Sorgulanması için Liste Yapılması Ekranı için Servis Talebi		https://jira.gelirler.gov.tr/browse/EVDB-10117\r\nhttps://jira.gelirler.gov.tr/browse/EVDB-10110\r\nhttps://jira.gelirler.gov.tr/browse/EVDB-6812\r\nhttps://jira.gelirler.gov.tr/browse/EVDB-9755\r\nhttps://jira.gelirler.gov.tr/browse/EVDB-4793	[]	2026-10-28 11:31:37.171374
aa475aa8-f3f8-4c1d-a554-ece245afe466	1	cmryo42ek000fgnlvb4j80hsk	2026-07-30	DB+Migration+views+create+scripts+mappings e devam ediliyor. ana cevap tabloları history ler eklendi. oid çakışmayacağı için stg tablolarına ekstra alan konulmadı. view ler yeni ortam 69.127 ve tablolar postgre testde. PAKET_ISLEM_HISTORY VE MAAS_BILGILERI_HISTORY boş aktarılmayacak.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.172141
431b687b-72a0-4f5d-af0d-f82316f80e62	1	cmryo7spk0000gnk8tkbauba1	2026-07-30	-TESTEVDB-3564 :E-Haciz Kat'i Düzenleme Ekranında Güncelleme Talebi testi(“Mükellefe düzenlenen Haciz Bildirileri pop up HB ONAY TARİHİ”,“HB İPTAL ZAMANI”, “İPTAL NEDENİ” ve “İPTAL EDEN KULLANICI ADI” bilgilerinin eklenmesi )\r\nDurum : Test devam ediyor\r\n- ANALIZEVDB-1340  :e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\nDurum : Analiz devam ediyor\r\n-TESTEVDB-3598 :genelGibintranetServices_anaTakipSorgulama / DYNAMIC_SP_OLUSTUR : TUZEL_ORTAK_TAKIP_SORGULA testi\r\nDurum : Tamamlandı	test , eHacizBanka,EBLGANLZ	https://jira.gelirler.gov.tr/browse/TESTEVDB-3564 , https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394 ,https://jira.gelirler.gov.tr/browse/TESTEVDB-3598?filter=15394	[]	2026-10-28 11:31:37.172834
7b74736d-135c-40fe-8127-8f5aefe8df68	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-30	epdk teminat veren ve teminat vermeye mükellefler için çalışılıyor.			[]	2026-10-28 11:31:37.173522
548e0180-0a42-4d8d-9454-1867b1761b4c	1	cmryob3i00003gnk8h7vs2q8i	2026-07-30	Dün EVDB-10146 işini yaptım. Bu gün Misyon Banka verdikleri datalarla test paketi hazırlayacağım. EVDB-10029 işine başlarım.		EVDB-10146\r\nEVDB-10029	[]	2026-10-28 11:31:37.174257
15a7652b-7c26-4d69-b607-3a9948b4d068	1	cmryo885d0001gnk8fyv9zhnk	2026-07-30	 EBELGE-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranlarına devam ediyor.			[]	2026-10-28 11:31:37.175114
0f2f7cb4-4f85-40c6-836c-ecd6f12f3fbd	1	cmryni4o40000gnsb0ce8ipf2	2026-07-30	TakipIlanWorker programındaki hataya bakmaya devam ediyorum.	bugfix	EVDB-10144	[]	2026-10-28 11:31:37.176171
107d42c5-f43a-4ca6-bc87-9debe4796264	1	cmryo3747000dgnlvd0i71bs1	2026-07-30	Önceki gün ile aynı			[]	2026-10-28 11:31:37.176988
b4fb2ae2-f99b-46ce-bfcc-9495c8b874d0	1	cmryo3lb0000egnlvmwvz63bt	2026-07-30	önceki gün ile aynı			[]	2026-10-28 11:31:37.177763
1cc6df97-196e-4627-b239-b9b3a1d5eeed	1	cmrymq3ol0000gnf71bu5x88i	2026-07-30	İşler için genel değerlendirme yapıldı. GIBIntra listesi için tasarım kararlarında şube ile görüşülüp karar alındı. 			[]	2026-10-28 11:31:37.178445
67daa36c-32cb-4982-812a-9d3e12c70bf9	1	cmrynrhe0000wgnwhix3mv84d	2026-07-30	Linkteki jira için şenol beyden geri dönüş bekliyorum. Veri sözlüğü için kontrol yapılacak.		https://jira.gelirler.gov.tr/browse/EVDBS-51674	[]	2026-10-28 11:31:37.179199
a29aaf17-cf20-46e7-b25c-48015a36d0e2	1	cmryo3747000dgnlvd0i71bs1	2026-07-31	Tebliğ zarfı yurtdışı adres için ülke bilgisi Engin abi  bekleniyor			[]	2026-10-28 11:31:37.179892
fc48b6dd-e312-4e49-9ff1-3cb923b0a0f3	1	cmryo42ek000fgnlvb4j80hsk	2026-07-31	cevap tabloları scriptlerine devam ediliyor ayrıca jirada ki işler düzenlendi. sadece çalışılanlar duruyor. gerekli açıklamalar eklendi. confluence sayfalarına gerekli sql dosyaları ve notlar alınıyor. şu ana kadar yapılanlar kontrol edilirse iyi olur. ikilemde kalınan durumlar var. mesela HACIZ_CEVAP_to_cevap scriptte cevap.PAKET_ID      \t\tAS sybase_paket_id alanı set ettik aslında bu alan paket_cevap da banka_paket_id bunu açıklama yazalımmı? bir kontrol edilse iyi olabilir. bu hafta operasyonları varmış haftaya ulaşla görüşüledebilir. birde where koşulları yerindemi değilmi bi daha bakacam kontrol edilirse iyi olur. kalan tablolardan devam ediyorum.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.180627
3cf133b4-9deb-4892-8fd9-49e51c743a21	1	cmryni4o40000gnsb0ce8ipf2	2026-07-31	Noter eklenen ve kaldırılanlar takip ekranında şube testi sonucu gelen talepler ve hatalara bakıyorum. TakipIlanWorker işine ara verdim.	bugfix, feat	EVDB-10151\r\nEVDB-10152	[]	2026-10-28 11:31:37.181387
a119a44a-bd5f-4aa8-af2f-7ce2c01f1ecf	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-31	epdk teminat ile yapılan çalışmalar devam ediyor. 			[]	2026-10-28 11:31:37.182097
0e197717-efc9-45eb-9e09-42af7d175687	1	cmryo885d0001gnk8fyv9zhnk	2026-07-31	EBELGE-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları devam ediyor.			[]	2026-10-28 11:31:37.182924
cae3d27a-a72f-435a-8bd5-2ca02b154805	1	cmrynrhe0000wgnwhix3mv84d	2026-07-31	dünle aynı			[]	2026-10-28 11:31:37.183988
39f4a0ce-3e88-43f9-974f-52d469502082	1	cmryo3lb0000egnlvmwvz63bt	2026-07-31	dünle aynı			[]	2026-10-28 11:31:37.184841
28ab2e15-f694-4228-93d6-e846f479e9ab	1	cmryob3i00003gnk8h7vs2q8i	2026-07-31	EVDB-10148 işi açıldı dün onu çözdüm. EVDB-10029 işi için Melda Hanımla kısa bir görüşme yaptım. Dwh da sp yi bulmaya çalıştım Engin Talay'ın yardımlarıyla buldum. Bu gün sp yi inceleyip geliştirmeye başlayacağım.		EVDB-10148\r\nEVDB-10029	[]	2026-10-28 11:31:37.185627
7f4413bf-e554-4e69-85f9-731414fb0577	1	cmrymq3ol0000gnf71bu5x88i	2026-07-31	EHaciz Mevduat uygulaması sürekli çalışan bir uygulama haline çevrilecek. Çalışma konusunda hata alması durumunda bilgi vereceği şekilde eklemeler yapılacak. 			[]	2026-10-28 11:31:37.186433
44704f86-8bcf-4ba2-b95c-37d804823512	1	cmryo42ek000fgnlvb4j80hsk	2026-08-03	yeni vt scriptlerine devam ediliyor. create edilmesi gereken tablolarda var. indexlerinde kontrol edilmesi lazım. script stg auid tablolarına devam.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.187276
5136b5d3-436f-42c2-b5d9-79c86c916fb9	1	cmrymq3ol0000gnf71bu5x88i	2026-08-03	GIBintranet tapu servisleri yazılacak. 			[]	2026-10-28 11:31:37.18803
e5d3df92-ba16-40c2-8ca2-dfeadf805607	1	cmryo7spk0000gnk8tkbauba1	2026-08-03	- EBLGANALIZ-3 :e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n	EBLGANLZ	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3	[]	2026-10-28 11:31:37.188741
cadaf106-57dc-480e-97e6-2d7505e55766	1	cmryo3747000dgnlvd0i71bs1	2026-08-03	önceki gün ile aynı			[]	2026-10-28 11:31:37.18976
24c1044e-8810-4968-b0be-b21184ba824f	1	cmrynrhe0000wgnwhix3mv84d	2026-08-03	önceki gün ile aynı. Linkteki işe yorum gelmediği için kapadım.		https://jira.gelirler.gov.tr/browse/EVDBS-51674	[]	2026-10-28 11:31:37.190548
221facf5-182f-4fb1-9bb1-02087cd7933c	1	cmryni4o40000gnsb0ce8ipf2	2026-08-03	Noter eklenen ve kaldırılanlar takip ekranında şube testi sonucu gelen talepler ve hataları yapıp teste attım. TakipIlanWorker işine geri döndüm. Ayrıca bugün nöbetçiyim.	bugfix	EVDB-10144	[]	2026-10-28 11:31:37.191531
947b817c-8326-41a7-99ff-42437b848459	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-03	epdk teminat çalışmalarına devam ediliyor.			[]	2026-10-28 11:31:37.192342
82a40b1c-9060-4973-8f3e-e74df700d1a7	1	cmryo885d0001gnk8fyv9zhnk	2026-08-03	EBELGE-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları devam ediyor.			[]	2026-10-28 11:31:37.192964
8fb18624-3832-464e-b9ee-21e39082409c	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-03	Belge goruntuleme servisi qerydsl hale getirildi, belge akis ve tebliğ işlemleri 1000 kayıt kıstı şeklinde tatil öncesi tamamlanıp test için Feride hanım ve Ersen abiye iletilmişti. Geri dönüşlerine bakılacak ve belge goruntuleme servisine pagination özelliği eklenecek			[]	2026-10-28 11:31:37.193814
15caf61e-efaa-4c47-8778-968c67b37dfc	1	cmryob3i00003gnk8h7vs2q8i	2026-08-03	 EVDB-10029 işinden devam ediyorum.		 EVDB-10029	[]	2026-10-28 11:31:37.194541
a9e8909d-425e-4598-8cd9-6629ab22f29c	1	cmryo42ek000fgnlvb4j80hsk	2026-08-04	E Haciz Banka yeni sistem vt göç scriptlerinde kaldığımız yerden devam edeceğiz. bugune kadar yaptıklarımızı gözden geçirelim. ref tabloları iptal ve kalanları paylaşıp devam edeceğiz. vt ekibi ile görüşüp yapılanlarda mutabık kalınırsa iyi olur. table create lerde eksik stg oluşturmadan onuda yapmak gerekiyor. 	tasarım,veri tabanı, ehaciz banka		[]	2026-10-28 11:31:37.195315
10a6da52-e247-41aa-b4fa-16ea75eaf2a1	1	cmryo3747000dgnlvd0i71bs1	2026-08-04	Tebliğ zarfı ilk yazdırma işleminde servisten yurtdışı adresi geldiğinde bu adresin kaydedilmesi. Sonrasındaki yazdırma işlemlerinde bu kayda göre işlem yapılması			[]	2026-10-28 11:31:37.196111
d6230731-954d-4ca2-a1f4-738ec0ec0357	1	cmryni4o40000gnsb0ce8ipf2	2026-08-04	TakipIlanWorker işine devam ediyorum.	bugfix	EVDB-10144	[]	2026-10-28 11:31:37.196824
48af4ba4-6f15-40b9-9d3b-7657a750dd71	1	cmryob3i00003gnk8h7vs2q8i	2026-08-04	 EVDB-10029 işinden devam ediyorum.			[]	2026-10-28 11:31:37.197524
a1e5fb3e-e545-4d7e-8c01-6f981032563c	1	cmryo885d0001gnk8fyv9zhnk	2026-08-04	EBELGE-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları devam ediyor.\r\n\r\n			[]	2026-10-28 11:31:37.198254
6195494c-ce94-408f-872e-6a44f3a37153	1	cmryo5wpz000ggnlvfn48oath	2026-08-04	istek, istek_banka ve paket tablolarının yeni tablo createleri, stg tabloları, bağlı tablolar, indexler ve viewlar oluşturulmuştu. Muratla yapılanlar konuşulacak. Duruma göre Ulaş ile görüşme olur. Kaldığım yerden devam edeceğim.	tasarım, veritabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-52\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-48\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-47	[]	2026-10-28 11:31:37.198896
a3de0b0f-39c7-41d8-bcf5-13c7c0d458ee	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-04	sp'lerde yer alan uyumlu mükellef alanlarının pasif yapılmasına devam edilecek.			[]	2026-10-28 11:31:37.199568
a6393459-dcd2-4a5f-a1fa-c2b817eb9558	1	cmrynrhe0000wgnwhix3mv84d	2026-08-04	karakter sayısı işinden prod bekliyorum.		https://jira.gelirler.gov.tr/browse/EVDB-10023	[]	2026-10-28 11:31:37.200412
d54a390f-9ad5-4b0f-a37b-20abafd03a59	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-04	eBelge sorgulama altyapısı yeniden tasarlanacak; sorgulama kriterleri revize edilerek generic, esnek ve genişletilebilir bir yapıya kavuşturulacak, servisler Spring tarafına taşınacak ve tüm sorgulama metotları yeni kriter mimarisine uyumlu halde yeniden geliştirilecektir.	e-Belge		[]	2026-10-28 11:31:37.202053
cddde4d9-3733-4b99-a017-ee2b28d4bd9e	1	cmryo7spk0000gnk8tkbauba1	2026-08-04	-TESTEVDB-3564 :E-Haciz Kat'i Düzenleme Ekranında Güncelleme Talebi testi(“Mükellefe düzenlenen Haciz Bildirileri pop up HB ONAY TARİHİ”,“HB İPTAL ZAMANI”, “İPTAL NEDENİ” ve “İPTAL EDEN KULLANICI ADI” bilgilerinin eklenmesi )\r\n-TESTEVDB-3404 : E-Haciz Araç Eklenen ve Kaldırılan Şerh İşlemlerinin Sonuç Takip Ekranı testi (Son şube istekleri testi)\r\n	Ehaciz Banka ,  Ehaciz Noter	https://jira.gelirler.gov.tr/browse/TESTEVDB-3564 , https://jira.gelirler.gov.tr/browse/TESTEVDB-3404	[]	2026-10-28 11:31:37.203854
672ed72a-346d-4e0f-abb7-17040e1bc8d2	1	cmryo7spk0000gnk8tkbauba1	2026-08-05	-TESTEVDB-3564 :E-Haciz Kat'i Düzenleme Ekranında Güncelleme Talebi testi(“Mükellefe düzenlenen Haciz Bildirileri pop up HB ONAY TARİHİ”,“HB İPTAL ZAMANI”, “İPTAL NEDENİ” ve “İPTAL EDEN KULLANICI ADI” bilgilerinin eklenmesi )\r\n-TESTEVDB-3404 : E-Haciz Araç Eklenen ve Kaldırılan Şerh İşlemlerinin Sonuç Takip Ekranı testi (Son şube istekleri testi)	Ehaciz Banka ,  Ehaciz Noter	https://jira.gelirler.gov.tr/browse/TESTEVDB-3564 , https://jira.gelirler.gov.tr/browse/TESTEVDB-3404\r\n	[]	2026-10-28 11:31:37.204621
4d30f904-895b-4298-96f5-e68fdfd6ab6e	1	cmryo3747000dgnlvd0i71bs1	2026-08-05	Tebliğ zarfı ilk yazdırmada yurtdışı adres için yurtdisiadreoid ve adreskaynaktipinin 9 olaak TEBLIGZARFI tablosuna kayıt atılması geliştirmesi yapıldı. Örnek veri ile devde test edeceğim. 			[]	2026-10-28 11:31:37.205413
62a36fc4-bc1d-42ee-aee6-167f2c80f66b	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-05	eBelge sorgulama altyapısı yeniden tasarlanıyor	e-Belge		[]	2026-10-28 11:31:37.206013
a67bda81-6acf-402b-8b3f-e638db5c85ea	1	cmryo42ek000fgnlvb4j80hsk	2026-08-05	Ehaciz banka dönüşüm scriptlerine devam ediliyor. postgre ortamı alan eksikliğinden yeni ortama geçecekmiş. oturum tablosundan bitis tarihi alanını kaldırdık. history ler obj versiyon 2 olacak. ihtiyaçlara gore düzenlemeler devam ediliyor. Vt ekibinin yönlendirmelerine gore guncellemeler yapılıyor.  	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-53\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-40	[]	2026-10-28 11:31:37.206634
865d7b6c-207e-41e4-aa32-e05957996267	1	cmryo885d0001gnk8fyv9zhnk	2026-08-05	EBELGE-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları devam ediyor.			[]	2026-10-28 11:31:37.207397
65e11ac5-2852-4600-8d83-0751ea339985	1	cmryob3i00003gnk8h7vs2q8i	2026-08-05	GibIntranete vereceğimiz sp için dün Engin abi ile görüştüm. Veritabancılara DWH da olmayan tablo aktarımı için iş açtım. Onları beklerken sp yi düzenlemeye devam ettim. Bu gün de son eksikleri tamamlayıp test etmeye başlamayı umuyorum.			[]	2026-10-28 11:31:37.208134
07eb5f8b-5588-4ab4-8baf-1a4beaeb0006	1	cmrynrhe0000wgnwhix3mv84d	2026-08-05	Dünle aynı.			[]	2026-10-28 11:31:37.208816
fa0fb1cc-facb-4d47-86f0-9e159bd4257c	1	cmrymq3ol0000gnf71bu5x88i	2026-08-05	GIBIntranet tapu servis geliştirmesi devam ediyor.  Öğleden sonra (14:00) ehaciz banka para isteme yazısı ile alakalı toplantı yapılacak. 			[]	2026-10-28 11:31:37.209559
ce30567c-27b5-4010-8c75-e40bf6a3c754	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-05	sp yer alan uyumlu mükelleflerin çalışmasına devam edilecek.			[]	2026-10-28 11:31:37.210236
18f61c5a-584a-4a89-be36-2ae6175c5ceb	1	cmryo5wpz000ggnlvfn48oath	2026-08-05	HACIZ_ISTEK, HACIZ_ISTEK_BANKA, HACIZ_ISTEK_PAKET tablolarının aktarımları vt ekibi tarafından aktarım ortamından test postgres ortamına yapılıyor. test postgres ortamı disk kapasitesi yetersiz olduğu için başka bir disk grubuna aktarılacak. dwh ortamından evdb_haciz_bildirisi verileri alınıp sybase aktarım ortamına aktarılacak. gerekli sorgu veritabanı ekibiyle paylaşıldı. 3 istek tablosu aktarıldıktan sonra kontrol edilecek. kalan tabloların view ve scriptlerinden devam edilecek. cevap tablo scriptleri kontrol edilecek.			[]	2026-10-28 11:31:37.211035
723e9eea-9121-4b90-bc6e-0b6a631a932d	1	cmryni4o40000gnsb0ce8ipf2	2026-08-05	Dün E-Haciz Araç Eklenen/Kaldırılan Şerh Sorgula ekranında sicil hatası için mesaj ekledim ve sıralama ekledim. TakipIlanWorker işine devam ediyorum. SP'nin performansını iyileştirdim.	bugfix	EVDB-10161\r\nEVDB-10144	[]	2026-10-28 11:31:37.211658
6bb897a6-e0cd-4e72-bd99-b2aca16654b1	1	cmryo3747000dgnlvd0i71bs1	2026-08-06	Tebliğ Zarfı yurtdışı adresi kaydetme devam ediyor			[]	2026-10-28 11:31:37.212495
bb9b70b8-795b-47d9-8171-be832039f682	1	cmryo885d0001gnk8fyv9zhnk	2026-08-06	Belge Görüntüleme için yeni yazılan servis ile entegrasyon çalışması yapılacak.			[]	2026-10-28 11:31:37.213193
23abe88e-67f4-4dd3-9e24-5a645d094780	1	cmrynrhe0000wgnwhix3mv84d	2026-08-06	Tayfur beyden bünyan vd için geri dönüş bekliyorum. Karakter sayısı için prod bekliyorum. Ve veri sözlüğü güncellenecek.		https://jira.gelirler.gov.tr/browse/EVDB-10023\r\nhttps://jira.gelirler.gov.tr/browse/EVDBS-51929	[]	2026-10-28 11:31:37.214016
cb39997b-ef28-4871-ae47-0691eab5c55f	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-06	eBelge sorgulama altyapısı kapsamında kriter ve kriter_ekran tabloları oluşturuldu. Ekran ve belge türü bazlı sorgulama kriterlerini dönen servisin geliştirme çalışmalarına başlandı.	e-Belge		[]	2026-10-28 11:31:37.214752
5b8983bd-0dd5-4255-9493-eaa716b89a3f	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-06	merhaba. sp yer alan uyumlu mükellef çalışmaları devam ediyor.			[]	2026-10-28 11:31:37.215557
29b35326-3458-407f-8a71-ab6fe4ab3bcb	1	cmryob3i00003gnk8h7vs2q8i	2026-08-06	EVDB-9991 de ehaciz kati düzenleme ekranında popup alanlarının bazılarının yerleri değiştirildi. Feride Hanımla haciz bildiri numaraları sıralı gelsin dedik onun için geliştirmeye başladım en son hata veriyordu bu gün onu düzenleyeceğim. Bir de Toplu Teblig zarfı yazdırma ekranında yazdırilmama mesajında vknlerin arasına virgül koyulması gerekiyor ona bakacağım.			[]	2026-10-28 11:31:37.216307
91630da4-44e2-46c0-9a0a-3939067665e7	1	cmryo42ek000fgnlvb4j80hsk	2026-08-06	aktarım sciptlerine devam ediliyor. sorularım todo ya yazdım.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-53\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-40	[]	2026-10-28 11:31:37.217
5b31ac59-fff2-4eb4-9489-e343ccef96f4	1	cmrymq3ol0000gnf71bu5x88i	2026-08-06	GIBIntranet tapu servis geliştirmesi devam ediyor.  EHaciz banka para tahsil yazısı için geliştirme yapılacak. \r\n			[]	2026-10-28 11:31:37.217674
778607bb-a4da-441e-a232-9533ecdcc8c3	1	cmryni4o40000gnsb0ce8ipf2	2026-08-06	Noter eklenen ve kaldırılanlar takip ekranında sicil hatası ile ilgili düzeltme yapacağım. TakipIlanWorker işine devam edicem.	bugfix	EVDB-10144\r\nEVDB-10175	[]	2026-10-28 11:31:37.21838
19b5e582-694a-4571-87ce-a032d33f1aae	1	cmryo5wpz000ggnlvfn48oath	2026-08-06	Ulaşla aktardıkları kontrol edilecek. İşlem tabloları scriptlerinden devam edilecek. audit ve hareket tabloları scriptleri sona bırakıldı. evdb_haciz_bildirisi dwh sorgusundan gelen kayıtlarda onay tarihi dolu olan hbnoların mutlaka HACIZ_ISTEK veya HACIZ_ISTEK_HISTORY tablosunda bulunması gerekiyor. Ulaş aktarımı bitirdikten sonra kontrol edilecek.			[]	2026-10-28 11:31:37.219106
d639a718-704f-4183-adea-67a97bb5506e	1	cmryo7spk0000gnk8tkbauba1	2026-08-06	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n	EBLGANLZ	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394	[]	2026-10-28 11:31:37.219844
33006687-5635-487e-b194-47fbe955ed19	1	cmryo7spk0000gnk8tkbauba1	2026-08-07	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi,\r\n-TESTEVDB-3564 :E-Haciz Kat'i Düzenleme Ekranında Güncelleme Talebi testi(“Mükellefe düzenlenen Haciz Bildirileri pop up HB ONAY TARİHİ”,“HB İPTAL ZAMANI”, “İPTAL NEDENİ” ve “İPTAL EDEN KULLANICI ADI” bilgilerinin eklenmesi )(excel e çıkart yeni  alanların eklenmesi) , \r\n-TESTEVDB-3404 : E-Haciz Araç Eklenen ve Kaldırılan Şerh İşlemlerinin Sonuç Takip Ekranı testi (Son şube istekleri testi)(işlem tarihi)	ehaciz Banka , Takip ,test ,EBLGANLZ 	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394 , https://jira.gelirler.gov.tr/browse/TESTEVDB-3404 , https://jira.gelirler.gov.tr/browse/TESTEVDB-3564	[]	2026-10-28 11:31:37.220662
6c826d34-7825-4092-a67c-692b22fe30f1	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-07	eBelge sorgulama altyapısı kapsamında dönecek alanların dinamik halde getirilmesi.	e-Belge		[]	2026-10-28 11:31:37.221397
2b275b39-9cd9-48ac-b055-f8e0c48c4b88	1	cmryo3747000dgnlvd0i71bs1	2026-08-07	Tebliğ Zarfı yurtdışı adresi kaydetme ve gelen adresoid nin yurtdşı adresi kontrolü eklenecek.			[]	2026-10-28 11:31:37.222102
fdb40fff-f6cf-4e80-bcd0-a3173a06941e	1	cmryo5wpz000ggnlvfn48oath	2026-08-07	mevcut scriptler timestamp(0)a değiştirilecek, left joinler kaldırılacak. işlem akış tablolarından devam edilecek. vt ekibinden paket ve evdb_haciz_bildirisi tablolarının aktarımı bekleniyor.\r\n			[]	2026-10-28 11:31:37.223142
8566e423-adfa-4cdf-9e9a-6256c883f4ab	1	cmryni4o40000gnsb0ce8ipf2	2026-08-07	Noter eklenen ve kaldırılanlar takip ekranında sicilden hata gelen kayıtlar için uyarı ekledim. Ekranla ilgili hatalarla uğraşıyorum.	bugfix	EVDB-10175	[]	2026-10-28 11:31:37.22382
b74dd32f-531a-4f06-9545-da344711a33f	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-07	merhaba. sp'lerde yer alan uyumlu mükellef için çalışmalara devam edilecek.			[]	2026-10-28 11:31:37.224468
5e686021-09eb-4a6c-819e-ce70ece66841	1	cmryo885d0001gnk8fyv9zhnk	2026-08-07	Belge Görüntüleme yeni servis için SIDE entegrasyonuna devam edilecek			[]	2026-10-28 11:31:37.225355
ff0debf2-e28d-4d69-b864-715678e79ab1	1	cmryo42ek000fgnlvb4j80hsk	2026-08-07	ehaciz banka vt dönüşüm scriptlerine devam ediyoruz. timestamp dönüşümü ve stg id null dan devam edilcek. unique index değişiklikleride guncelleniyo	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-53\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-40	[]	2026-10-28 11:31:37.22607
0713c16f-666f-470d-82d8-d5ba8ec30db4	1	cmrynrhe0000wgnwhix3mv84d	2026-08-07	Tayfur beyin listesini verdik. Prod için bekliyorum. Veri sözlüğü güncellemesi. Nerdeyse dünle aynı.		jira.gelirler.gov.tr/browse/EVDBS-51929	[]	2026-10-28 11:31:37.226789
fe34d584-8c2a-470e-a9e1-867a1d3dcbf5	1	cmryob3i00003gnk8h7vs2q8i	2026-08-07	Dün EVDB-9991 de hb lerin sıralı gelmesi için geliştirme yapıldı. Teste atıldı. Aynı ekranda excelle çıkart butonu için de geliştirilme yapılması için Feride Hanım EVDB-10182 işini açtı. Dün o iş için sidede geliştirme yapmaya başladım bu gün devam edeceğim.  Dün Toplu Teblig zarfı yazdırma ekranındaki virgül hatası çözüldü.		EVDB-10182\r\nEVDB-9991	[]	2026-10-28 11:31:37.22756
b9fae77d-1424-4ed4-adb4-a0ffed0eabe4	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-10	eBelge sorgulama altyapısı kapsamında dönecek alanların dinamik halde getirilmesine devam ediliyor	e-Belge		[]	2026-10-28 11:31:37.228226
2af55369-cacb-4457-abe9-f5c6c2982a18	1	cmryo42ek000fgnlvb4j80hsk	2026-08-10	vt ekibinin donuslerine gore tablolarda duzenlemeler yapıyoruz. stg lerden contraint leri kaldırmamızı istediler. tablo ddl lerini guncelledik. kaldığımız yerden devam ediyoruz. timestamp(6) alanlarını timestamp yaptık. yine bir bildirim olursa guncellemeler yapacağız. veri aktarımı yapıldıysa onları kontrol edeceğiz. postgre test adresi değişmeyecekmiş galiba.  	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.228992
b67c03eb-54f5-44b9-8edf-54d97282fbe4	1	cmryo3747000dgnlvd0i71bs1	2026-08-10	Teblig zarfi yurtdisi adres için takip görüntüleme yazdırma ekranındaki yazdır kısmı teste atıldı. Diğer ekranlardan yazdırma işlemlerine bakılacak			[]	2026-10-28 11:31:37.229602
373a9da9-05af-4616-8d2b-13ca937100b5	1	cmrynrhe0000wgnwhix3mv84d	2026-08-10	Linkteki iş için Prod bekliyorum. Veri sözlüğü güncellemesine devam.		EVDB-10023	[]	2026-10-28 11:31:37.230218
f3f22366-128d-4086-8c6e-f74d4c914874	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-10	merhaba. EPDK-1089 yer alan mükellefle ilgili çalışmalar yapılacak.			[]	2026-10-28 11:31:37.231014
ee7dda43-758f-4926-9d95-b3dd642899b1	1	cmryo5wpz000ggnlvfn48oath	2026-08-10	Ulaş'ın geri dönüşlerine göre scriptler editlenecek. Paket ve evdb_haciz bildirisi tablolarının aktarımını bekliyoruz.			[]	2026-10-28 11:31:37.231688
6fdb28bc-ebd4-45bf-906e-cb52c8a53008	1	cmryob3i00003gnk8h7vs2q8i	2026-08-10	 EVDB-10182 işinde excelde son değişiklikleri tamamlayıp bu gün teste atacağım. Sonrasında EVDB-10029 işindeki sp den devam edeceğim.		EVDB-10182\r\nEVDB-10029	[]	2026-10-28 11:31:37.232407
aeb717d6-ff4c-4d5f-9107-bed4a9101077	1	cmryo7spk0000gnk8tkbauba1	2026-08-10	-TESTEVDB-3623 : Tebliğ Zarfı üzerine yurtdışı adresinin yazılması\r\n-TESTEVDB-3564 :E-Haciz Kat'i Düzenleme Ekranında Güncelleme Talebi testi(“Mükellefe düzenlenen Haciz Bildirileri pop up HB ONAY TARİHİ”,“HB İPTAL ZAMANI”, “İPTAL NEDENİ” ve “İPTAL EDEN KULLANICI ADI” bilgilerinin eklenmesi )(excel e çıkart yeni  alanların eklenmesi) , (ŞUBE TESTİNE GİDECEK)\r\n-TESTEVDB-3404 : E-Haciz Araç Eklenen ve Kaldırılan Şerh İşlemlerinin Sonuç Takip Ekranı testi (Son şube istekleri testi)(işlem tarihi)(GELDEV_TEST/ NOTER_KALICI_HATA_MESAJLARI yeni bir mesaj eklenmesi İŞİ ÇÖZÜLÜNCE ŞUBE TESTİNE GİDECEK)	ehaciz Banka , Takip ,test ,EBLGANLZ 	https://jira.gelirler.gov.tr/browse/TESTEVDB-3623,jira.gelirler.gov.tr/browse/TESTEVDB-3404, jira.gelirler.gov.tr/browse/TESTEVDB-3564,	[]	2026-10-28 11:31:37.233117
a52ea3bb-8853-455b-9be2-f2d08daadb4b	1	cmryni4o40000gnsb0ce8ipf2	2026-08-10	Noter eklenen ve kaldırılanlar takip ekranını pilota attım. TakipIlanWorker Hata Düzeltme işine geri döndüm.	bugfix	EVDB-10144	[]	2026-10-28 11:31:37.2338
0b620424-d1f1-4682-8e7d-c6a42357e89b	1	cmryo885d0001gnk8fyv9zhnk	2026-08-10	Belge Görüntüleme için SIDE ve java tarafında yeni servis entegrasyon çalışması			[]	2026-10-28 11:31:37.234524
5f97b8eb-3750-4a1a-ab22-d395a33fa0a8	1	cmrymq3ol0000gnf71bu5x88i	2026-08-10	GIBIntranet tapu servis geliştirmesi devam ediyor. \r\nEHaciz banka para isteme yazısı için tasarım yapılacak. 			[]	2026-10-28 11:31:37.2352
6aeea3b7-c6cf-4b30-a5dc-8ad2ac75246c	1	cmryo42ek000fgnlvb4j80hsk	2026-08-11	vt ekibinin yaptıkları kontrol edilecek. tablolara dair view aktarım durumları dokumana işlenecek. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.235993
ab9d16fc-9f0c-40d9-bd00-f9d56907c9da	1	cmryo3747000dgnlvd0i71bs1	2026-08-11	Tebliğ zarfının yazdırıldığı diğer ekranlar kontrol edildi. Test devam ediyor			[]	2026-10-28 11:31:37.236711
1821046c-365c-4e4c-9345-8b32fbf64ea6	1	cmryo885d0001gnk8fyv9zhnk	2026-08-11	Belge Görüntüleme için SIDE ve java tarafında yeni servis entegrasyon çalışması			[]	2026-10-28 11:31:37.237448
7bb106f0-7cbf-455f-90b8-8ec1e393dab0	1	cmryo7spk0000gnk8tkbauba1	2026-08-11	YAPILACAK İŞLER:\r\n-TESTEVDB-3623 : Tebliğ Zarfı üzerine yurtdışı adresinin yazılması\r\n-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi,\r\nŞUBE TESTİNE GÖNDERİLEN İŞLER:\r\n-TESTEVDB-3564 :E-Haciz Kat'i Düzenleme Ekranında Güncelleme Talebi testi(“Mükellefe düzenlenen Haciz Bildirileri pop up HB ONAY TARİHİ”,“HB İPTAL ZAMANI”, “İPTAL NEDENİ” ve “İPTAL EDEN KULLANICI ADI” bilgilerinin eklenmesi )\r\n-TESTEVDB-3404 : E-Haciz Araç Eklenen ve Kaldırılan Şerh İşlemlerinin Sonuç Takip Ekranı testi \r\n-TESTEVDB-3538 : E-Haciz Kat'i Düzenleme Ekranında Üst Limit Eklenmesi testi	ehaciz Banka , Takip ,test ,EBLGANLZ 	 jira.gelirler.gov.tr/browse/TESTEVDB-3623 , jira.gelirler.gov.tr/browse/TESTEVDB-3404 ,jira.gelirler.gov.tr/browse/TESTEVDB-3564 ,https://jira.gelirler.gov.tr/browse/TESTEVDB3538,https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394	[]	2026-10-28 11:31:37.238192
85b51552-d4c8-4d0b-8a86-a25daee1a3da	1	cmryni4o40000gnsb0ce8ipf2	2026-08-11	TakipIlanWorker Hata Düzeltme işini yaptım. SP deploy edildi. Kod deploy edilecek. GİBIntranet Borç Listelerine Ortak Takiplerinin Sorgulanması için Liste Yapılması Ekranı için Servis Talebi işine bakacağım. Nöbetçiyim.	gibintranet, kod geliştirme	EVDB-4793	[]	2026-10-28 11:31:37.238911
6a956d2e-f1d9-4d2c-aa83-ebe5eadf791c	1	cmrynrhe0000wgnwhix3mv84d	2026-08-11	Dünle aynı. Ek olarak linkteki iş için sicilden mail bekliyorum.		https://jira.gelirler.gov.tr/browse/EVDBS-52016	[]	2026-10-28 11:31:37.239604
1a24ca80-d8b0-428e-930f-6fa8806fdf8c	1	cmryo5wpz000ggnlvfn48oath	2026-08-11	evdb_haciz_bildirisi tablosu aktarım ortamına taşındı. countlar HACIZ_ISTEK ve HACIZ_ISTEK_HISTORY tabloları toplamı ile kontrol edildi. aktarım zamanlarına göre makul bir sayıda. Ulaş evdb_haciz_bildirisi tablosunu yeni aktardığı için şimdiye kadar aktardıklarını ya update geçecek ya da yeniden aktaracak. aktarımı takip etmek için eski-yeni tablo eşleme exceline VİEW | STG | ASIL | AKTARIM | alanları eklendi. Ulaşla iletişim halinde süreç devam ediyor. bu haftasonunda bütün ortamın aktarılmış olmasını hedefliyoruz. 			[]	2026-10-28 11:31:37.240368
bd4e5d07-cab1-4390-bfc1-d1a660a4fe92	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-11	eBelge sorgulama altyapısı kapsamında dönecek alanların dinamik halde getirilmesine devam ediliyor.\r\nptt muhtara tebliğ durumları ile ilgili araştırma yapılıyor.	e-Belge		[]	2026-10-28 11:31:37.24098
d8376ddf-b134-498c-b7b4-e010c999be25	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-11	epdk acılan jira kayıtları ile ilgilenecek.			[]	2026-10-28 11:31:37.241672
cbabcf52-a7a3-4966-94f7-414e67a7f1d7	1	cmrymq3ol0000gnf71bu5x88i	2026-08-11	EHaciz paketleri gitmemiş. Gönderilmesi ile uğraşılacak. 			[]	2026-10-28 11:31:37.242425
0c47741f-f0db-4d08-b622-dfe009445eb8	1	cmryob3i00003gnk8h7vs2q8i	2026-08-11	EVDBS-52024 için listeyi çekmeye başladım. Ebelege tebligzarfı yazdırma ekranında tebliğ zarfı yazdırırken hata alınıyor onu araştırıyorum.			[]	2026-10-28 11:31:37.2433
4c0fbf69-1494-4ff9-97b2-a55c72bb5267	1	cmryo42ek000fgnlvb4j80hsk	2026-08-12	bugun öncelikle genel bir değerlendirme yapılacak. vt donusumu noktasında neler yaptık neler eksik kaldı. düzeltmemiz gereken şeyler neler. notlarımızı alıp devam edeceğiz. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40	[]	2026-10-28 11:31:37.244109
e1247e3c-087a-4418-ad54-5e82dd0c965d	1	cmryob3i00003gnk8h7vs2q8i	2026-08-12	GibIntraya vereceğimiz sp ye bir kaç gündür bakamıyordum bu gün test aşamasına getirmeye çalışacağım.			[]	2026-10-28 11:31:37.24496
dd9c5d44-8119-45db-88a8-ebcfac7abcb2	1	cmryo5wpz000ggnlvfn48oath	2026-08-12	evdb'den iptal tablosu bilgileri, islem tablosu bilgileri ve otomatik karar tutarı bilgilerini getirecek yeni sorgu bekleniyor.  GIB-ESKI yazdığımız created_by'ların ve created_at alanlarının tekrar üzerinden geçilecek. evdbden gelebilecek veriler olabilir bu alanlar için. netleşen tablolardan ulaş atmaya başlayacak.			[]	2026-10-28 11:31:37.245693
3d8985e1-be9c-4ff4-9465-7a6beb7805e9	1	cmryo3747000dgnlvd0i71bs1	2026-08-12	yurtdışı tebliğ adresi test devam ediyor. ebelge tarafında alınan hataya bakılacak 			[]	2026-10-28 11:31:37.246519
1d21a098-6164-4993-a447-eb692862fef7	1	cmryo885d0001gnk8fyv9zhnk	2026-08-12	Belge Görüntüleme Sorgulama sayfasında kriterlerin SIDE'ye dinamik aktarılması için yeni servise java tarafında entegrasyon sağlandı. \r\nSIDE'de düzenlemeler devam ediyor.			[]	2026-10-28 11:31:37.247164
880cca08-4579-4e05-b029-e77fbbd9fbb1	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-12	eBelge sorgulama altyapısı kapsamında dönecek alanların dinamik halde getirilmesine devam ediliyor.	e-Belge		[]	2026-10-28 11:31:37.247766
5aabe1be-9952-4adf-98f2-96fa601c60c1	1	cmrynrhe0000wgnwhix3mv84d	2026-08-12	Dünle aynı.			[]	2026-10-28 11:31:37.24853
b0a5373a-8f24-4b1a-accc-00ab6dd401b1	1	cmryni4o40000gnsb0ce8ipf2	2026-08-12	GİBIntranet Borç Listelerine Ortak Takiplerinin Sorgulanması için Liste Yapılması Ekranı için Servis Talebi işine bakıyorum.	gibintrenet, kod geliştirme	EVDB-4793	[]	2026-10-28 11:31:37.249313
f5381362-6e7a-43df-be98-a857badacec6	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-12	sp'lerde çalışma yapılacak.			[]	2026-10-28 11:31:37.250043
07808408-723f-42d6-933f-be0f01a252f4	1	cmryo7spk0000gnk8tkbauba1	2026-08-12	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi,	EBLGANLZ	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3	[]	2026-10-28 11:31:37.250756
61349809-943c-456d-b20b-b74cfde77255	1	cmrymq3ol0000gnf71bu5x88i	2026-08-12	TakipIlanWorker prod deploy yapılacak			[]	2026-10-28 11:31:37.251444
3d552b0e-c4b9-4441-ada3-2f3e6abdcf27	1	cmryo7spk0000gnk8tkbauba1	2026-08-13	-TESTEVDB-3623 : Tebliğ Zarfı üzerine yurtdışı adresinin yazılması	TAKİP	https://jira.gelirler.gov.tr/browse/TESTEVDB-3623	[]	2026-10-28 11:31:37.252161
13abddbb-c79a-44d2-b2b9-96deff0e38e8	1	cmryni4o40000gnsb0ce8ipf2	2026-08-13	GİBIntranet Borç Listelerine Ortak Takiplerinin Sorgulanması için Liste Yapılması Ekranı için Servis Talebi işi için bilgi bekliyorum. Dünden beri Haciz modülü sicil servislerini çıkarma işine bakıyorum.		EVDB-4793\r\nEVDB-10202	[]	2026-10-28 11:31:37.252756
0285213c-0074-456d-b4dc-a631ffcddcd6	1	cmryo885d0001gnk8fyv9zhnk	2026-08-13	Belge Görüntüleme SIDE yeni servis entegrasyonuna devam ediliyor			[]	2026-10-28 11:31:37.253574
b48ae04d-7920-41db-8fcb-bedaa0ac2fe1	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-13	Dün ptt den gelen yanlış durumlarla ilgili isteklerle daha çok ilgilenildi.\r\neBelge sorgulama altyapısı kapsamında dönecek alanların dinamik halde getirilmesine devam ediliyor.	e-Belge, e-Ptt		[]	2026-10-28 11:31:37.254437
b4cd35aa-29cd-413f-9cdb-88bb92b9e780	1	cmryo42ek000fgnlvb4j80hsk	2026-08-13	SESSION_INFO tablosu aktarılmayacak. oturum_stg tablosu kaldırılacak. Vt ekibinede bildirildi. SessionCleaner diye bir uygulama varmış her gece zamanı geçen sessionları siliyormuş. yeni yapıda sessionlar silinmeyecek. tablo light kalsın diye aud kullanıp bizde burdan silelimmi? kalan tablo script ve ddl lerine devam edeceğiz. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.255223
8e19a2d9-40f5-4b63-81d8-0ed96ff5a0ff	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-22	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden devam ediliyor.			[]	2026-10-28 11:31:37.471673
b74a158c-c4cd-405d-a76a-c358f1d4b3c0	1	cmrynrhe0000wgnwhix3mv84d	2026-08-13	Noterle ilgili iş geldi. Kuyruk uzadı diye. Onu takip ediyorum. Diğerleri aynı.		https://jira.gelirler.gov.tr/browse/EHACIZBANKA-46\r\nhttps://jira.gelirler.gov.tr/browse/EVDB-10023\r\nhttps://jira.gelirler.gov.tr/browse/EVDBS-52095	[]	2026-10-28 11:31:37.256051
27c357e5-4973-4716-88ea-fcbec60718dd	1	cmryo5wpz000ggnlvfn48oath	2026-08-13	confluence guncellenecek. viewlar test edilecek. Ulaş'ın dönüşlerine göre değişiklikler yapılacak. evdb'den iptal,işlem için sorgu bekliyoruz. duruma göre ref tablolarından devam edilecek. en sona audit ve hareket tabloları bırakıldı 			[]	2026-10-28 11:31:37.256904
5b288f24-b061-48bb-80ad-5ac1bcae4c16	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-13	splerde yapılan çalışmalara devam ediliyor.			[]	2026-10-28 11:31:37.25761
9b6aad92-e8de-4ec5-9eee-f6579dab3584	1	cmrymq3ol0000gnf71bu5x88i	2026-08-13	Colendi Bank prod erişim engellendi. Henüz tanımı yapılmamış olmasına rağmen bağlantı isteği gönderiyorlardı. e-Haciz cevap paketlerinde BC prov kütüphanesi kaynaklı sorun devam ediyor. Akbank ve YKB erişemediklerini söylüyorlar. Akbankın bağlantı için geldiği ancak reset aldığını ağ grubu tarafında teyit ettik. 		AGYNTM-14641, 	[]	2026-10-28 11:31:37.258314
b8c07b97-109b-4e7a-80c1-64e6d321bbb1	1	cmryob3i00003gnk8h7vs2q8i	2026-08-13	Sp nin son halini Engin abi ile görüşüp daha sonra GibIntranet ile görüşeceğim. EVDBS-52102 için liste çekeceğim.			[]	2026-10-28 11:31:37.258962
c065475d-3e4d-4098-b24f-46ee6a80f023	1	cmryob3i00003gnk8h7vs2q8i	2026-08-14	Dün çok fazla çağrı geldi. 3 kişiydik. Bu gün sp yi çalıştırırken bir hata alıyorum onu çözmeye çalışacağım.			[]	2026-10-28 11:31:37.259589
d7126ce2-1d06-4bc4-bd59-24e1a76eff2c	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-14	eBelge sorgulama altyapısı kapsamında dönecek alanların ve sıralamanın dinamik halde getirilmesi.	e-Belge		[]	2026-10-28 11:31:37.260341
afb9034a-1096-4145-bbca-fb0a7d7508b1	1	cmryo42ek000fgnlvb4j80hsk	2026-08-14	tablo eşlemeye durumları ekledik. view stg aktarım yapıldı/yapılmadı. session_info_to_oturum kaldırıldı. sebebi SessionCleaner  zamanı dolan sessionları siliyormuş. dolayısıyla tabloda en fazla bir günlük kayıtlar var. aktarım yapılmayacak. bizde normal tablodan silelimmi aud a alıp? aud tablosu ekleyeceğim. ref_oturum_kullanici tablosu oluşturdum. veri yazdık ama gib kullanıcılarıda var onları sileceğiz aslında şimdilik duruyo ama. gib personeli olmayacak o tabloda eskide admin kullanıcıları felanda orda durmuş yenide assos/yeni assos kaynaklı olacak demiştik. tasarıma devam ediyoruz.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.261257
c811c0a5-1180-4d37-94f1-5f20705203de	1	cmryo5wpz000ggnlvfn48oath	2026-08-14	ref_banka tablosu create edildi. Insertleri yapıldı. Ref tablolarından sadece ref_banka_erisim_zaman kaldı. Onun da create ve insertlerini yapınca bütün ref tablolarının ve typeların ddl'i alınıp confluence güncellenecek. tablo eşleme excel'i güncellenip confluence'a yüklenecek. Ulaş bcp'leri çıkmaya devam ediyor. iptal ve işlem tablolarının optime ve kullanıcıkodu alanları evdb'den sorgu ile alınacak. Sonrasında Ulaş'tan bazı updateler istenecek bu alanlara dair. En son hareket ve audit tabloları doldurulacak.			[]	2026-10-28 11:31:37.262249
5c0ed3c2-a19b-4b78-90f7-c32544264c0a	1	cmryo885d0001gnk8fyv9zhnk	2026-08-14	Belge Görüntüleme Kriterlerinin dinamik çalışması sağlandı, sorgulama ile ilgili çalışma yapılacak.			[]	2026-10-28 11:31:37.26322
c0a3d61d-8baa-4293-948d-0d9ddc0e213e	1	cmryni4o40000gnsb0ce8ipf2	2026-08-14	Dünden beri Takip modülü sicil servislerini çıkarma işine bakıyorum. Nöbetçiyim.		EVDB-10201	[]	2026-10-28 11:31:37.264034
6faf0f5b-7200-42f9-bedc-f7d4e77f99be	1	cmrynrhe0000wgnwhix3mv84d	2026-08-14	ISLEM_AKIS_SYBASE_VIEWS tablolarına bakarak veri sözlüğünün kuralları yazmaya başlandı.			[]	2026-10-28 11:31:37.264796
872f8e28-5ea2-4a84-8602-9d5d95497fb1	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-14	sp çalışmaları devam ediyor.			[]	2026-10-28 11:31:37.265496
4f5b4e30-9a7e-4bf8-a4e1-bd33292e9975	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-17	eBelge sorgulama altyapısı kapsamında sıralamanın dinamik halde getirilmesi.\r\nBelge görüntüleme metodunun oluşturulan altyapıya uyarlanarak yeniden geliştirilmeye başlanması ve geliştirilen altyapının bu yöntem üzerinden test edilmesi.	e-Belge		[]	2026-10-28 11:31:37.266189
a5f8ed70-a0d7-4e92-ac6a-eb73a277593c	1	cmryo7spk0000gnk8tkbauba1	2026-08-17	-TESTEVDB-3623 : Tebliğ Zarfı üzerine yurtdışı adresinin yazılması	Takip 	https://jira.gelirler.gov.tr/browse/TESTEVDB-3623	[]	2026-10-28 11:31:37.26713
2d28d73c-7c93-47a1-9745-ef37b40d2828	1	cmryni4o40000gnsb0ce8ipf2	2026-08-17	Takip modülü sicil servislerini çıkarma işine bakıyorum.		EVDB-10201	[]	2026-10-28 11:31:37.26793
bad8d6cf-f599-4287-b3e4-83afce674aaf	1	cmryo42ek000fgnlvb4j80hsk	2026-08-17	vt tasarımını ve scriptlerine devam ediliyor. audit audit revision tablolarından hangileri tercih edilecek? ona gore duzenleme yapılacak.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.268783
4950e898-cbf7-4f66-bd12-5b85eb4d0992	1	cmryo885d0001gnk8fyv9zhnk	2026-08-17	Belge Görüntüleme sorgulama çalışması yapılıyor			[]	2026-10-28 11:31:37.269656
b1e96ed8-f261-48a5-8c9a-f4c6c383b600	1	cmryo3lb0000egnlvmwvz63bt	2026-08-17	izinden döndüm.\r\naktif bir işim yok.\r\nnöbetçiyim.			[]	2026-10-28 11:31:37.270504
6d585163-9566-45f0-ae60-4184259a7623	1	cmrynrhe0000wgnwhix3mv84d	2026-08-17	İşine devam ediyorum.  10023 işi için Prod bekliyorum.		https://jira.gelirler.gov.tr/browse/EHACIZBANKA-47\r\nhttps://jira.gelirler.gov.tr/browse/EVDB-10023	[]	2026-10-28 11:31:37.271192
8fa4315e-6bdd-4d83-bb57-4581e0d8012b	1	cmryob3i00003gnk8h7vs2q8i	2026-08-17	EVDBS-52044 işiyle uğraştım cuma günü. Bu gün yine devam edeceğim. 			[]	2026-10-28 11:31:37.271921
c0510bd1-5028-4260-9205-5164eb65610b	1	cmryo5wpz000ggnlvfn48oath	2026-08-17	ref_banka_erisim_zaman create ve insertleri yapılacak. ref, type ve tablo eşleme excel'i için confluence güncellenecek. Ulaş ile son durum konuşulacak.			[]	2026-10-28 11:31:37.272622
769cf617-9cf1-41bb-8aad-a67fcc84a615	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-17	sp çalışmalarına devam ediliyor.			[]	2026-10-28 11:31:37.273403
9cef0eaf-fb6b-4f96-ba61-17f59e5c5fec	1	cmrymq3ol0000gnf71bu5x88i	2026-08-17	Yurt dışı adresi ile alakalı olarak planlama yapıldı. 			[]	2026-10-28 11:31:37.274422
562e40bd-9f24-4269-ab33-d53cfc87b0d4	1	cmryo885d0001gnk8fyv9zhnk	2026-08-18	Belge Görüntülemede dün ekran kriterlerinden sonra belge sorgulama için Java tarafında yeni metod yazımı ve SIDE tarafında yeni metoda uygun dizi hazırlandı. Belge sorgulama son kontroller yapılacak.	ebelge,		[]	2026-10-28 11:31:37.275388
1a794ce4-dd7b-449e-9a1c-161190430cf3	1	cmryo42ek000fgnlvb4j80hsk	2026-08-20	hareket tablosu script bakılacak. aud lar bekliyor. vt tasarımına devam ediyoruz. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.299843
55a58b5b-cc01-4a97-8e99-b8addaf3db99	1	cmryo3747000dgnlvd0i71bs1	2026-09-22	haciz531SerhBeyanToplamTeminat fonksiyonu içinde kapanan/birleşen VD sorgusu için prod deploy yapılacak hata aldı bende Engin Abi ile bakılacak		EVDB-10326	[]	2026-10-28 11:31:37.470953
a3826571-f3ff-40c8-8588-415ade7598aa	1	cmryo42ek000fgnlvb4j80hsk	2026-08-18	vt tasarımını ve scriptlerine devam ediliyor. audit audit revision tablolarından hangileri tercih edilecek? eksik kalan tablo varsa onlara veri aktarımı yapılır. constraitnler eksik olabilir ve indexler yapılmadı henuz. ref lerin çoğu dolduruldu. rest mimarisi için ayrıca bir çalışma yapılmamıştı. girişde int değilde token dondurcekse onu bi tasarlamak lazım. vt de etkisi olur.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.276368
5a1757ed-9f36-4f36-9e9d-0226f80387c5	1	cmryo3747000dgnlvd0i71bs1	2026-08-18	takipyazdır kısmındaki teblig zarfı yükleme servisi güncelemesi			[]	2026-10-28 11:31:37.277149
d0d07b9e-e1d4-44e4-b721-2eb11179855d	1	cmryo5wpz000ggnlvfn48oath	2026-08-18	evdb iptal, işlem için gelecek verileri çekecek sorgu yazılacak. ona bağlı update scriptleri yazılacak. hareket tablosu aktarımı tasarlanacak.			[]	2026-10-28 11:31:37.277874
3b4b7c3d-d354-4ec3-9f9b-5f9c30705c1f	1	cmryo3lb0000egnlvmwvz63bt	2026-08-18	iş bekliyorum			[]	2026-10-28 11:31:37.278539
3f079cee-16d9-4373-b8fc-74c673102016	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-18	2021 yılındaki epdk mükelleflerinden bazılarının yapılacak iadesi için iade çalışmaları yapılacak.			[]	2026-10-28 11:31:37.279235
c74bf9bf-2223-4e00-8ed3-0aeb7d049e67	1	cmrynrhe0000wgnwhix3mv84d	2026-08-18	dünle aynı			[]	2026-10-28 11:31:37.280086
d8f99238-ffd3-4136-b0f5-bdf490cd26e3	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-18	Belge görüntüleme metodu oluşturulan altyapıya uyarlanarak yeniden geliştirildi, testleri devam ediyor.\r\nTebliğ zarfı yazdırma sayafasının incelenmesi.	e-Belge		[]	2026-10-28 11:31:37.280947
7f965372-cf68-4379-a760-493cfb50ccea	1	cmryob3i00003gnk8h7vs2q8i	2026-08-18	Ebelge Tebliğ Zarfı Yazdırma ekranının analizi yapılıp Haktan abiyle görüşülecek.			[]	2026-10-28 11:31:37.281917
eb812cde-af20-4328-8fe2-9bc810aa71f0	1	cmryni4o40000gnsb0ce8ipf2	2026-08-18	Takip modülü sicil servislerini çıkarma işine devam ediyorum.\r\n\r\n	takip, sicil	EVDB-10201	[]	2026-10-28 11:31:37.282704
58728968-05a6-403a-83aa-013476257bdb	1	cmryo7spk0000gnk8tkbauba1	2026-08-18	-TESTEVDB-3623 : Tebliğ Zarfı üzerine yurtdışı adresinin yazılması	TAKİP	https://jira.gelirler.gov.tr/browse/TESTEVDB-3623	[]	2026-10-28 11:31:37.283531
c6d3dc51-f916-4a47-9996-af584b8cb4c2	1	cmrymq3ol0000gnf71bu5x88i	2026-08-18	Tapu haciz kurum kodu 999999 olan kayıtların güncellenmesi. \r\nTeblig zarfına yurt dışı adresinin basılması.			[]	2026-10-28 11:31:37.28436
0f875133-c228-4b1e-88d4-d37156b9ea2d	1	cmrymq3ol0000gnf71bu5x88i	2026-08-18	Tapu haciz kurum kodu 999999 olan kayıtların güncellenmesi. \r\nTeblig zarfına yurt dışı adresinin basılması.			[]	2026-10-28 11:31:37.28503
d506d7d6-b05a-439f-babc-0a940c572239	1	cmryo885d0001gnk8fyv9zhnk	2026-08-19	Belge Görüntüleme Sorgulama için validasyonlar yapılacak. Temizle sonrası inputlar uygun hale getirilecek.  	ebelge,		[]	2026-10-28 11:31:37.285799
cbb21eff-f0c3-40d1-bb7f-40e9480368f4	1	cmryo42ek000fgnlvb4j80hsk	2026-08-19	vt aktarım scriptler hazırlandı. postgre tarafında db create leri yapıldı. ehaciz tablolarında mükerrer varmı ona bakabiliriz. aud lar yapılmadı. aud revision mu olacak hangisi tespit edilmeli. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.286637
a2a240e1-b1c5-4952-99e0-13c0b7269771	1	cmryo3747000dgnlvd0i71bs1	2026-08-19	önceki gün ile aynı			[]	2026-10-28 11:31:37.287649
3c421ce7-5e07-4ff1-9331-66b37c594424	1	cmryni4o40000gnsb0ce8ipf2	2026-08-19	Dün Takip modülü sicil servislerini çıkarma işini tamamladım. Bugün Noter eklenen ve kaldırılanlar takip ekranında şube testi sonucu gelen talebe bakacağım.	noter	EVDB-10240	[]	2026-10-28 11:31:37.288416
bf2f519e-77bb-4ac9-8a0a-565078392e98	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-19	Belge görüntüleme metodu testleri devam ediyor ve kriterlerin validasyonu dinamik hale getirme çalışmalarına başlandı.\r\nTebliğ zarfı yazdırma sayafasının incelenmesi.	e-Belge		[]	2026-10-28 11:31:37.289206
b5e457e2-2787-403c-8c77-aaf004d5b125	1	cmryob3i00003gnk8h7vs2q8i	2026-08-19	Kaldırılan noter haczini geri alma işlemi için bir sorgu ya da script yazmaya başlayacağım.			[]	2026-10-28 11:31:37.28999
5fea6d37-30d4-446e-97a7-1c797e8f1784	1	cmryo3lb0000egnlvmwvz63bt	2026-08-19	iş bekliyorum.			[]	2026-10-28 11:31:37.290732
ca9bd3b2-25e3-46c6-afa1-26dd43e64c66	1	cmryo5wpz000ggnlvfn48oath	2026-08-19	evdb iptal, işlem için gelecek verileri çekmek için GIB-ROBOT kullanıcı adıyla atılmış mükerrer kayıtları temizleyecek bir script ya da bu mükerrer kayıtları dışarıda bırakacak bir script yazılacak.			[]	2026-10-28 11:31:37.291411
056f20fb-0ab4-4768-847e-9fb9069dfa58	1	cmryo7spk0000gnk8tkbauba1	2026-08-19	-EVDB-10240 :Noter eklenen ve kaldırılanlar takip ekranında şube testi sonucu gelen talepler-8 testi \r\n-EBLGTST-9 : eBelge ekranlarının dinamik olarak yönetilebilmesi testi\r\n-EBLGANALIZ-4 :eBelge ekranlarının dinamik olarak yönetilebilmesi analiz dökümanının hazırlanması	eHacizNoter ,  eBelge, Test , Analiz	https://jira.gelirler.gov.tr/browse/EBLGTST-9 ,https://jira.gelirler.gov.tr/browse/EBLGANALIZ-4 , https://jira.gelirler.gov.tr/browse/EVDB-10240	[]	2026-10-28 11:31:37.292056
58a8414a-a9bd-40f8-a5ca-67011de64e28	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-19	epdk yapılması planlanan teminat iadeleri ile ilgili olarak çalışmalara devam ediliyor.			[]	2026-10-28 11:31:37.292801
18477ec6-baf1-4015-955e-75b51a2e4949	1	cmrynrhe0000wgnwhix3mv84d	2026-08-19	Veri tabanı ile ilgili sorcağım sorular oluştu. Onları soracağım.			[]	2026-10-28 11:31:37.293609
ee75ce1d-35eb-47ca-bdc6-bccb97ae4ffa	1	cmrymq3ol0000gnf71bu5x88i	2026-08-19	RiverBed PoC toplantısı yapıldı. İlan listesi için toplantı yapıldı. 			[]	2026-10-28 11:31:37.294585
1e56748c-c26c-4801-8c8a-2066cd89cc0d	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-20	Belge görüntüleme metodu testleri tamamlandı, kriterlerin validasyonu dinamik hale getirildi testleri devam ediyor.\r\ne-Belge vkn ve tckn boş olan kayıtların evdo da vkn veya tckn sahip olanlarının güncellenebilemesi için sql yazılması.	e-Belge		[]	2026-10-28 11:31:37.295416
1e5cdab7-7748-45db-8c55-7b23e45a8023	1	cmryo885d0001gnk8fyv9zhnk	2026-08-20	Belge Görüntüleme de validasyonlar ve Temizle işlemleri.	eBelge		[]	2026-10-28 11:31:37.296144
4a4812a7-5c1b-43e4-a527-441f3756c033	1	cmryo3747000dgnlvd0i71bs1	2026-08-20	ebelge tarafında yurtdışı adres için güncelleme bekleniyor. evdb tarafında yurtdışı adresi kontrolü 			[]	2026-10-28 11:31:37.296858
16347023-8e88-471b-a6da-6a5de4b70d39	1	cmryob3i00003gnk8h7vs2q8i	2026-08-20	Dün Ehaciz kati düzenleme ekranında şube testinden label ismiyle ilgili bir düzeltme geldi ve yapıldı teste atıldı.  Bankalara test paketleri gönderimleri yapılacak. Bu gün noter hb kaldırma geri alma işinin sql çalışmaları devam edecek.			[]	2026-10-28 11:31:37.297488
02b86665-def8-4889-88ff-a9f2f69b3620	1	cmryo3lb0000egnlvmwvz63bt	2026-08-20	dün ile aynı			[]	2026-10-28 11:31:37.298131
19af9827-cdb6-4e6a-8d19-57c57572783f	1	cmrynrhe0000wgnwhix3mv84d	2026-08-20	Veri sözlüğüne devam ediliyor.			[]	2026-10-28 11:31:37.29892
762ce614-e1b8-4629-bf9f-145f56dc6727	1	cmryni4o40000gnsb0ce8ipf2	2026-09-03	hacizListeRapor modülü sicil servisleri işine devam ediyorum\r\n\r\n	hacizListeRapor, sicil	EVDB-10208	[]	2026-10-28 11:31:37.376359
fe685940-9a76-43b3-8090-191a998b8f54	1	cmryo5wpz000ggnlvfn48oath	2026-08-20	evdb'deki islem verileri için sorgu yazıldı. örnek olarak 1000 kayıt aktarım ortamındaki evdb_haciz_bildirisi_islem tablosuna aktarıldı. Bugün iptal için yazılacak. sonrasında update scriptler yazılacak.			[]	2026-10-28 11:31:37.300596
0bab8a53-c410-4054-a8b2-a9a22a001f1a	1	cmrymq3ol0000gnf71bu5x88i	2026-08-20	Takipİlan listesi için toplantı yapıldı. \r\nTapu haciz kurum kodu 999999 olan kayıtların güncellenmesi devam ediyor. \r\n			[]	2026-10-28 11:31:37.301398
59f75c34-9e8c-404a-93dc-31775c37b924	1	cmryo7spk0000gnk8tkbauba1	2026-08-20	Yapılacaklar:\r\n-TESTEVDB-3623 : Tebliğ Zarfı üzerine yurtdışı adresinin yazılması\r\n-EBLGTST-9 :eBelge kriter ve ekranlarının dinamik olarak yönetilebilmesi testi\r\n-EBLGANALIZ-4 :eBelge kriter ve ekranlarının dinamik olarak yönetilebilmesi analizi\r\nŞube testine yönlendirilen işler: \r\n-PYO-8224 :E-Haciz Araç Eklenen ve Kaldırılan Şerh İşlemlerinin Sonuç Takip Ekranı\r\nPrd deploy olan işler:\r\n-PYO-8313 : Müteselsil Sorumlunun Mirasçısı -2. Sorumlular Adına Ödeme Emri Düzenlenmesi\r\nMdr prd deploy onayı bekleyen işler: \r\n-PYO-8704  : E-Haciz Kat'i Düzenleme Ekranında Güncelleme Talebi\r\n-PYO-8689 : E-Haciz Kat'i Düzenleme Ekranında Üst Limit Eklenmesi hk.\r\n	eHacizNoter ,  eBelge, Test , Analiz	 jira.gelirler.gov.tr/browse/EBLGTST-9 ,\r\n jira.gelirler.gov.tr/browse/EBLGANALIZ-4 ,\r\njira.gelirler.gov.tr/browse/EVDB-10240 ,\r\nhttps://jira.gelirler.gov.tr/browse/TESTEVDB-3404	[]	2026-10-28 11:31:37.302149
4cef155c-120a-40cb-ab75-1e09ffe17b93	1	cmryo5wpz000ggnlvfn48oath	2026-08-21	ref_banka tablosu bölünecek alt tablosu olacak. hareket tablosu değişecek. beslemeleri Engin abinin exceline göre yapılacak. audit tabloları için mahmut abi bekleniyor. iptal tablosunun created_at ve created_by verileri HACIZ_ISTEK_HISTORY'den alınacak.  iptal ve islem created_at ve crated_by alanları için update scriptler yazılacak. EVDB'de BANKA_CEVAP_USER_LOG tablosundan otomatik_karar_tutarı alınacak.			[]	2026-10-28 11:31:37.302904
ba69320b-e66e-4427-8722-025c99a6d16d	1	cmryo885d0001gnk8fyv9zhnk	2026-08-21	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranlarına yeniden başlandı. 	eBelge		[]	2026-10-28 11:31:37.303587
49e26d2b-d2fd-420c-a079-7ae33083a7a5	1	cmryo42ek000fgnlvb4j80hsk	2026-08-21	değerlendirme toplantısında alınan kararlar doğrultusunda oturum tablosunda değişiklik yapılacak. aud tabloları ile ilgili haber bekleniyor gelirse onların create leri ile ilgili guncelleme yapılacak. hareket adımlarının banka cevabı için script hazırlamıştım ama yeni haline uygun tekrar bir script hazırlayacağım. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.304264
0478baa4-edda-4c64-82b3-f39e423949c8	1	cmryo7spk0000gnk8tkbauba1	2026-08-21	-EBLGTST-9 :eBelge kriter ve ekranlarının dinamik olarak yönetilebilmesi testi\r\n-EBLGANALIZ-4 :eBelge kriter ve ekranlarının dinamik olarak yönetilebilmesi analizi\r\nprd deploy yapılan işler: \r\n-PYO-8704  : E-Haciz Kat'i Düzenleme Ekranında Güncelleme Talebi\r\n-PYO-8689 : E-Haciz Kat'i Düzenleme Ekranında Üst Limit Eklenmesi hk.	eHacizNoter ,  eBelge, Test , Analiz	 jira.gelirler.gov.tr/browse/EBLGTST-9,jira.gelirler.gov.tr/browse/EBLGANALIZ-4 ,https://jira.gelirler.gov.tr/browse/PYO-8704 , https://jira.gelirler.gov.tr/browse/PYO-8689	[]	2026-10-28 11:31:37.305095
7120296b-42d3-4de7-9a00-6d22b912911f	1	cmryo3747000dgnlvd0i71bs1	2026-08-21	önceki gün ile aynı			[]	2026-10-28 11:31:37.305857
01c643a4-6c4f-4982-99d9-195c84db62f7	1	cmryob3i00003gnk8h7vs2q8i	2026-08-21	PYO-8704  ve PYO-8689 prod deploy yapılacak. EVDBS-52254 için listeler çekilecek.			[]	2026-10-28 11:31:37.306667
f738a798-eb17-44db-a3da-96e5fd0433df	1	cmryo3lb0000egnlvmwvz63bt	2026-08-21	önceki gün ile aynı.			[]	2026-10-28 11:31:37.307459
678aca89-5db1-4539-b170-cea16d38bf26	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-21	Belge görüntüleme metodu tamamlandı.\r\nTebliğ zarfı yazdırma sayafasına bakılıyor.\r\n	e-Belge		[]	2026-10-28 11:31:37.308188
6e4145d8-457e-4847-b23f-c2d16ed03140	1	cmryo3747000dgnlvd0i71bs1	2026-08-24	ebelge tarafında yurtdışı adresi geliştirmesi bekleniyor.			[]	2026-10-28 11:31:37.309014
238984f4-57e2-4392-a36d-a00c9831052b	1	cmryo42ek000fgnlvb4j80hsk	2026-08-24	değerlendirme toplantısında alınan kararlar doğrultusunda oturum tablosunda değişiklik yapılacak. hareket adımlarının banka cevabı için script hazırlamıştım ama yeni haline uygun tekrar bir script hazırlayacağım. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.309663
1fcaf36b-e87f-45ae-9e71-2715261f4f12	1	cmryo885d0001gnk8fyv9zhnk	2026-08-24	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları			[]	2026-10-28 11:31:37.310329
5040386e-c650-4b26-9bac-2a35753404f7	1	cmryob3i00003gnk8h7vs2q8i	2026-08-24	Takip ekranları vefat ve gayri faal uyarılarına başlayabilirim.			[]	2026-10-28 11:31:37.311081
983eedfa-8ca7-4696-9156-8ac38ee6695b	1	cmryni4o40000gnsb0ce8ipf2	2026-08-24	Geçen hafta 2 gün izinliydim. Noter eklenen ve kaldırılanlar takip ekranında şube testi sonucu gelen yeni talepleri yapıp teste ve pilota attım. Şube testinde. e-Haciz modülü sicil servislerini çıkarma işine bakacağım.	noter, eHaciz, sicil	EVDB-10240\r\nEVDB-10203	[]	2026-10-28 11:31:37.311815
e2c46b01-e667-4d1f-a141-c3233b3b1d69	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-24	gecen haftaki calışmalara devam edilecek.			[]	2026-10-28 11:31:37.312625
bbc98eed-4eed-438d-b22b-c57e25c31455	1	cmryo7spk0000gnk8tkbauba1	2026-08-24	-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi)	eHaciz	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149?filter=15394	[]	2026-10-28 11:31:37.313392
987af44c-b738-41ad-bde2-a8551de12a68	1	cmryo5wpz000ggnlvfn48oath	2026-08-24	EVDB'de BANKA_CEVAP_USER_LOG tablosundan otomatik_karar_tutarı alınacak\r\niptal tablosunun created_at ve created_by verileri HACIZ_ISTEK_HISTORY'den alınacak\r\niptal ve işlemin viewları evdb_haciz_bildirisi_islem ve evdb_haciz_bildirsi_iptal tablolarına göre güncellenecek\r\n			[]	2026-10-28 11:31:37.314129
17b33e87-3cac-4788-b277-41d5d56853a8	1	cmryo3lb0000egnlvmwvz63bt	2026-08-24	aynı aktif bir geliştirmem yok.			[]	2026-10-28 11:31:37.314895
9debc852-6a5e-4562-98b7-d99484819d8a	1	cmrymq3ol0000gnf71bu5x88i	2026-08-24	EVDB-10255 - E-Haciz ve E-Belge Siber Güvenlik İstatistikleri\r\nEVDB-9806 - HACİZ BİLDİRİSİ TÜRÜ: alanına HACIZ BİLDİRİ TAPU alanının eklenmesi\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDB-10117 - Haciz Varakası Düzenlenmeyen Mükellefler Listesi SP Güncellemesi\r\n		EVDB-10255\r\nEVDB-9806\r\nEVDB-10110\r\nEVDB-10117	[]	2026-10-28 11:31:37.315569
64570881-3ba8-4679-bab1-5db7a7c49364	1	cmryo42ek000fgnlvb4j80hsk	2026-08-25	değerlendirme toplantısında alınan kararlar doğrultusunda oturum tablosunda değişiklik yapılacak. rest servis için oturum jwt içine ip ekle birde dinamik sifreye bak. Engin abiden hareket tablosu scriptlerinde destek aldık. history si varsa ona gore oda eklenecek. ozetle oturum_detay_rest ip eklenmesi , hareket scripti ve jwt dinamik sifreleme yontemleri araştırmasına bakacağım.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.316226
0a408946-0b9b-4cc5-9dcf-cf7df171b731	1	cmryo5wpz000ggnlvfn48oath	2026-08-25	hem HACIZ_ISTEK hem de HACIZ_ISTEK_HISTORY tablosunda olan hbnolardan 2022 kayıtlı olanlar eğer HACIZ_IPTAL tablosunda da varsa bu kayıtlar istek, işlem, cevap ve alt tablolarından silinecek. soyadı kolonunda 32 karakteri geçen 3 kayıt'ın 32den sonrası kesilip ad kolonuna aktarılacak. IPTAL_HISTORYdeki kayıtlar aktarılamayacak. hareket tablosu beslemesi üzerinde çalışılacak. audit tabloları için Mahmut abi'den haber bekleniyor. BANKA_CEVAP_USER_LOG tablosundan alınacak otomatik karar tutarını sonraya bıraktık. Engin abi inceleyecek.			[]	2026-10-28 11:31:37.317047
3cd38f12-98a1-4e51-bb7b-fde361d3ea59	1	cmryo3747000dgnlvd0i71bs1	2026-08-25	önceki gün ile aynı			[]	2026-10-28 11:31:37.317936
a0ecd8b2-5eac-4a82-b505-157a8d320d86	1	cmryni4o40000gnsb0ce8ipf2	2026-08-25	Noter eklenen ve kaldırılanlar takip ekranında şube testi sonucu gelen yeni talepleri yapıp teste attım. Takip ve haciz projelerinin sicil servisleri bilgilerini confluence'a ekledim. e-Haciz modülü sicil servislerini çıkarma işine devam ediyorum.	frontend, noter, EHaciz, sicil	EVDB-10256\r\nEVDB-10203	[]	2026-10-28 11:31:37.318727
299dcccf-fc2c-497d-bc3b-5cf31067c5de	1	cmryo7spk0000gnk8tkbauba1	2026-08-25	-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi)	eHaciz	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149?filter=15394	[]	2026-10-28 11:31:37.319601
1bcf92ab-73a9-4f1b-b529-8fd3d7394463	1	cmrymq3ol0000gnf71bu5x88i	2026-08-25	EHaciz banka paketleri gitmemiş. DAL hatası almış. (Paketler gönderildi)\r\nTapu servis hatası ile ilgilenilecek. (Tapu token aktif ettirildi)\r\nMükerrer araç hacizlerinin kaldırılması (Kaldırma işlemi başladı)\r\nPara isteme yazısı için uygulama, sorgu hazırlanacak.			[]	2026-10-28 11:31:37.320308
6f33f53e-e712-4e6a-a303-64641f4ce355	1	cmryo885d0001gnk8fyv9zhnk	2026-08-25	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları	eBelge		[]	2026-10-28 11:31:37.321013
6eb3a0d2-e3c1-46b0-ada3-4d8c560e8a4f	1	cmryob3i00003gnk8h7vs2q8i	2026-08-25	Takip ekranları vefat ve gayrifaal kontrolünden devam edeceğim			[]	2026-10-28 11:31:37.321658
7010ac6c-f2cc-453e-8703-ef5fd4253c4d	1	cmryo3lb0000egnlvmwvz63bt	2026-08-25	önceki gün ile aynı			[]	2026-10-28 11:31:37.322352
4b43b534-c45a-402e-9835-751e140bfcab	1	cmrynrhe0000wgnwhix3mv84d	2026-08-25	Bazı toplantı notları confluence eklendi. Veri sözlüğü güncellenecek.			[]	2026-10-28 11:31:37.323169
7cd9aa0b-86c3-4e9d-8760-3df20a90917c	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-25	gecen hafta ile ilgili çalışma yapılacak.			[]	2026-10-28 11:31:37.324034
cf12144c-dd40-4a1f-9ed2-343d4956b932	1	cmryo885d0001gnk8fyv9zhnk	2026-08-26	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları SIDE geliştirmeleri yapılmaktadır.	eBelge		[]	2026-10-28 11:31:37.324939
be165ac1-6d56-4b20-9e06-7847da11a93a	1	cmryo7spk0000gnk8tkbauba1	2026-08-26	-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi)\r\n-EBLGTST-9 :eBelge kriter ve ekranlarının dinamik olarak yönetilebilmesi testi\r\n\r\n	eHaciz , eBelge, Test , Analiz	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149?filter=15394 , jira.gelirler.gov.tr/browse/EBLGTST-9	[]	2026-10-28 11:31:37.325738
aabce8f7-f20b-4ebc-b461-14e326e4ad88	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-26	iadesi yapılacak teminatlarla ilgili olarak farklı senaryolar için çalışma yapılacak.			[]	2026-10-28 11:31:37.3266
a66dd25f-8881-4833-86d3-f0da0f85ccc7	1	cmryo42ek000fgnlvb4j80hsk	2026-08-26	jwt akışını çıkaracağım. session id alanı nı oturum_id uuid ile değiştiriyoruz scriptlerde de ona gore guncellenecek. aud lardan haber bekliyoruz. aud larla ilgili herhangi bir işlem yapılamadı.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.327405
9dae0317-a5b8-4649-9f14-5bcc7cbb5d20	1	cmrynrhe0000wgnwhix3mv84d	2026-08-26	Lm stüdyo ile toplantı notları toparlanacaktır.			[]	2026-10-28 11:31:37.328103
76902938-2a57-477e-85ec-41481f63b39f	1	cmryo5wpz000ggnlvfn48oath	2026-08-26	HACIZ_ISTEK tablosunda 32 char'dan uzun soyadlar ad ve baba_adı kolonlarına dağıtıldı. 2022den sonra olan hem HACIZ_ISTEK tablosunda hem de HACIZ_ISTEK_HISTORY tablosunda bulunan kayıtlar. HACIZ_IPTAL_HISTORY'de bulunuyor. değil. Duzeltme için bakılacak. paket ve paket_cevap viewları nihai haline getirilecek. hareket tablosunu için script çalışması devam ediyor. Toplantı kararları toparlanacak			[]	2026-10-28 11:31:37.328795
2a5d864d-64a6-4fe4-b6b9-5cd671c7cfb3	1	cmryni4o40000gnsb0ce8ipf2	2026-08-26	Türkiye Geneli bu ay toplu takip düzenleyen VD'lerin listesini çektim. e-Haciz modülü sicil servislerini çıkarma işine devam ediyorum. Ayrıca bugün nöbetçiyim.	eHaciz, sicil	EVDBS-52326\r\nEVDB-10203\r\n	[]	2026-10-28 11:31:37.329711
52a195f3-d82b-4dfc-87dc-3234d24abdae	1	cmrymq3ol0000gnf71bu5x88i	2026-08-26	Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nBankalara gönderilmesi gereken ama gönderilmeyen istek paketlerinin teslimi \r\n		EVDB-10110	[]	2026-10-28 11:31:37.330497
12c86ad0-2cd2-40c7-95de-717836c2d243	1	cmryo3lb0000egnlvmwvz63bt	2026-08-26	EVDB-10262			[]	2026-10-28 11:31:37.331289
eedaffc4-2ad0-4a79-9f60-98c599a61ae7	1	cmryob3i00003gnk8h7vs2q8i	2026-08-26	EVDBS-52254 ve vefat işine devam ediyorum.			[]	2026-10-28 11:31:37.332073
aad52904-e1cc-4a55-aea3-ecca3d7e32ab	1	cmryo7spk0000gnk8tkbauba1	2026-08-27	-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi)\r\n\r\n\r\n	eHaciz , Analiz	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149?filter=15394 	[]	2026-10-28 11:31:37.332812
e4052b0e-274c-4263-a4bb-de978ff752c4	1	cmryo3747000dgnlvd0i71bs1	2026-08-27	önceki gün ile aynı\r\n			[]	2026-10-28 11:31:37.333588
08a77520-c6db-4507-a6f5-21a452ab913e	1	cmryni4o40000gnsb0ce8ipf2	2026-08-27	e-Haciz modülü sicil servislerini çıkarma işini bitirdim. Teblig Zarfı modülü sicil servisleri işine başladım.	tebliğ zarfı, sicil	EVDB-10203\r\nEVDB-10204	[]	2026-10-28 11:31:37.33423
e69ad43b-2551-419b-8a0f-5a2b80061c1a	1	cmryo42ek000fgnlvb4j80hsk	2026-08-27	vt tasarımı ve scriptlerin hazırlanmasına devam ediliyor. hareket scriptleri kontrol edilip create edilecek. session id kaldırıldı oturum id alındı paket tablolarına. viewlerde buna gore degisecek. PEHACIZMKKKODU tablosu havelsan formatına uygun ref_mkkkodu tablosu olarak postgre test de create edildi. tablo içeriği dolduruldu. oturum tipi rest için jwt bilgi maili hazırlandı. alt tablo kullanımı ile birlikte ilk etapta değişken HS256 +HMAC tercih edilecek. payload a ekleme çıkarma yapılabilir. kodlama yapılırken ornegin sid alanını çıkarabiliriz tabi framework izin veriyorsa. kodlama aşamasında RS256 veya ES256 nada uygun bir tasarım kurgulanmaya çalışıldı. en pratiği ve bizim durumumuza uygun olanı HS256 +HMAC oldugunu düşünüyorum. Hazırlanan toplantı tutanakları ve ozetlerede benim aldığım notlardan ekleme yapılabilirmi diye bakacağım.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-55	[]	2026-10-28 11:31:37.334923
cf561b78-a174-4ae9-9002-f375d8432db1	1	cmrynrhe0000wgnwhix3mv84d	2026-09-14	Toplantı için notlar çıkartıldı.			[]	2026-10-28 11:31:37.429153
9e0605f1-7984-43a4-bd9b-eaf997e22ddc	1	cmrymq3ol0000gnf71bu5x88i	2026-08-27	Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nYeni EHaciz için ekran tasarımları şubeye gösterilecek.\r\n		EVDB-10110	[]	2026-10-28 11:31:37.335713
74b84ea4-00f8-47a9-b36a-2211df414950	1	cmryo885d0001gnk8fyv9zhnk	2026-08-27	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekran arayüzleri yapıldı. Frontend kodlamalara başlandı.	eBelge		[]	2026-10-28 11:31:37.336487
7fee3cc8-19fe-4431-a4e4-d8a4bb0c94f4	1	cmrynrhe0000wgnwhix3mv84d	2026-08-27	Dünle aynı.			[]	2026-10-28 11:31:37.337329
033f368e-c084-4ca8-951d-b2d35b25fd65	1	cmryo5wpz000ggnlvfn48oath	2026-08-27	Toplantı notlarına ekleme yapılacak. veri sözlüğü kontrol edilecek. hareket tablosu scripti bitirilecek. hem HACIZ_ISTEK tablosunda hem de HACIZ_ISTEK_HISTORY tablosunda bulunan kayıtlar evdo.EHACIZBILDIRISI tablosunda aktif çıktı. Engin abi inceleyecek.			[]	2026-10-28 11:31:37.338151
e962fd97-0e67-4218-baf1-f8237d47b0dc	1	cmryob3i00003gnk8h7vs2q8i	2026-08-27	Takip ekranlarının testi için data hazırlanıp test edilecek.			[]	2026-10-28 11:31:37.338851
ba12cd15-a2c6-4b03-823c-4a8b062dcab8	1	cmryo3lb0000egnlvmwvz63bt	2026-08-27	dün ile aynı			[]	2026-10-28 11:31:37.339749
87decff1-b636-45f9-99ae-d86cff3e0835	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-27	epdk iade çalışmalarına devam edilecek.			[]	2026-10-28 11:31:37.340403
257829b2-8ab2-4db5-b356-57237b87db3e	1	cmryo3747000dgnlvd0i71bs1	2026-08-28	önceki gün ile aynı			[]	2026-10-28 11:31:37.341107
b5d67bff-4857-43bf-a9c7-f556d233a02e	1	cmryo885d0001gnk8fyv9zhnk	2026-08-28	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekran arayüzleri yapıldı. Servis bağlantıları çalışılıyor.	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.341912
336fcf60-fbfe-492c-933c-600b89ea5794	1	cmryo7spk0000gnk8tkbauba1	2026-08-28	-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi)\r\n\r\n\r\n	eHaciz , Analiz	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149?filter=15394 	[]	2026-10-28 11:31:37.342668
9d7b1407-b293-423b-bb14-871905bd7c3c	1	cmryo42ek000fgnlvb4j80hsk	2026-08-28	vt tasarımı ve scriptlerin hazırlanmasına devam ediliyor. hareket scriptleri kontrol edilip create edilecek. Hazırlanan toplantı tutanakları ve ozetlerede benim aldığım notlardan ekleme yapılabilirmi diye bakacağım.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.343404
c89c44c2-ee8c-4ea8-977c-c4b5b7f5f9c8	1	cmryni4o40000gnsb0ce8ipf2	2026-08-28	Teblig Zarfı ve Zamanlanabilir Görevler modülleri sicil servisleri çıkarma işini bitirdim. Confluence'a ekledim. Stand alone uygulamalar sicil servisleri işine başladım. Noter eklenen ve kaldırılanlar takip ekranında şube testi sonucu gelen talepler işini pilot deploy yaptım.	tebliğ zarfı, zamanlanabilir görevler, standalone, sicil	EVDB-10204\r\nEVDB-10205\r\nEVDB-10206\r\nEVDB-10256	[]	2026-10-28 11:31:37.344152
ad584d7c-e54f-4138-a1e0-d311b321df85	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-28	epdk teminatı çıkışı yapılacak mükelleflerle ilgili olarak çalışmalar devam ediyor.			[]	2026-10-28 11:31:37.34503
4bbe868b-7831-4add-8f83-07778e2faa2a	1	cmryo5wpz000ggnlvfn48oath	2026-08-28	scriptler kontrol edilip finalize edilecek.			[]	2026-10-28 11:31:37.345727
f6547fb6-d474-4e76-97e2-5fff2f52c228	1	cmrynrhe0000wgnwhix3mv84d	2026-08-28	veri sözlüğü devam ediyor. Özet kısmında da açıklama yazılıyor.			[]	2026-10-28 11:31:37.34638
8674822a-17c7-4a7a-bc75-9ecd2fdf23d4	1	cmryo3lb0000egnlvmwvz63bt	2026-08-28	dünle aynı			[]	2026-10-28 11:31:37.346998
1764d166-b275-4923-b7e0-449d4fa64aef	1	cmryob3i00003gnk8h7vs2q8i	2026-08-28	vefat testlerine devam edeceğim. 			[]	2026-10-28 11:31:37.347722
9c4900fc-fffd-4e0e-93a8-9aa5392017f6	1	cmrymq3ol0000gnf71bu5x88i	2026-08-31	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nYeni EHaciz için ekran tasarımları şubeye gösterilecek.\r\n		EVDB-10110, EVDBS-23476	[]	2026-10-28 11:31:37.348486
d18c60e3-4542-43a4-87d7-f34df40c2760	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-31	Tebliğ zarfı yazdırma sayafasına devam edilecek.	e-Belge		[]	2026-10-28 11:31:37.349241
009c1c4d-029c-48b4-99a6-68a7194453af	1	cmryo42ek000fgnlvb4j80hsk	2026-08-31	vt tasarımı ve scriptlerin hazırlanmasına devam ediliyor. vt tasarımı haciz akışı açısından eski sistemle eşleşebilir şekilde tasarlandı. tasarımın haciz istek cevap islem ve iptal tarafı ve veri göçü ön çalışması büyük ölçüde tamamlandı. Uygulamanın akışını kontrol edecek mimari henuz yok. uygulamalar ve iş akışları gereksinimlere gore tasarlandıktan sonra belli olabilir. banka ekranı için herhangi bir ek tasarım yapılmadı. kendilerine api de verilebilir. hareket scriptleri kontrol edilecek. Hazırlanan toplantı tutanakları ve ozetlerede benim aldığım notlardan ekleme yapılabilirmi diye bakacağım.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.350004
25df45fa-ccb3-4554-88ac-8e502f62d56a	1	cmryni4o40000gnsb0ce8ipf2	2026-08-31	Stand alone uygulamalar sicil servisleri işine devam ediyorum.	standalone, sicil	EVDB-10206	[]	2026-10-28 11:31:37.35075
5f645882-7284-44b3-9a5b-c64a9a321c42	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-31	geçen haftaki işlerle ilgilenecek.			[]	2026-10-28 11:31:37.351478
cde11980-6492-4b39-87d8-74f849765960	1	cmrynrhe0000wgnwhix3mv84d	2026-08-31	Veri sözlüğü ile ilgileniyorum.			[]	2026-10-28 11:31:37.35214
153f225c-d682-4e23-9f1d-445a7f63167e	1	cmryo3747000dgnlvd0i71bs1	2026-08-31	ebelge yurtdışı adres geliştirmesi bekleniyor			[]	2026-10-28 11:31:37.353015
fb7ac2f1-61f4-4799-93a8-2f0aa422b68c	1	cmryo3lb0000egnlvmwvz63bt	2026-08-31	aktif bir geliştirmem yok			[]	2026-10-28 11:31:37.353793
67ed29ce-d1c4-4d81-915a-9c28782e9895	1	cmryo885d0001gnk8fyv9zhnk	2026-08-31	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekran arayüzleri yapıldı. Servis bağlantıları çalışılıyor.		https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.354544
e5e90bc0-993a-4aea-99b6-0e163b4c894b	1	cmryob3i00003gnk8h7vs2q8i	2026-08-31	Noter yanlışlıkla kaldırılan kayıtların düzeltilmesi.			[]	2026-10-28 11:31:37.355297
59047444-9527-4e72-afb9-e72ac9c9f20c	1	cmryo5wpz000ggnlvfn48oath	2026-08-31	--Hareket tablosu Düzenleme, Onaylama, Paket Hazırlandı, paket gönderildi ve cevap bildirimi viewları hazırlandı.\r\n--evdb tarafında haciz kaldırma nedeni tutuldu mu bakılacak. duruma göre hareket tablolarına eklenecek.\r\n--BANKACEVAPUSERLOG ile HACIZ_HESAP_BILGILERI birebir uyuşuyor. otomatik karar atılabilir oradan alınabilir gibi görünüyor. incelenecek.\r\n--hareket tablosunda aynı veriyi 3 kolonda tutuyoruz sadeleştirme için bakılacak.\r\n--banka paket hazırlandı ve banka paket gönderimi hali hazırda ayıramıyoruz. iki aktarımda aynı şekilde mi olacak bakılacak.\r\n			[]	2026-10-28 11:31:37.356059
3db7f505-841d-40f6-b66d-fec6464d38cb	1	cmrymq3ol0000gnf71bu5x88i	2026-09-01	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nYeni EHaciz için ekran tasarımları şubeye gösterilecek.\r\n		EVDB-10110, EVDBS-23476	[]	2026-10-28 11:31:37.356764
a0c36339-6613-466d-b084-bca972c81104	1	cmryo42ek000fgnlvb4j80hsk	2026-09-01	vt tasarımı ve scriptlerin hazırlanmasına devam ediliyor. hareket scriptleri kontrol edilecek. Hazırlanan toplantı tutanakları ve ozetlerede benim aldığım notlardan ekleme yapılabilirmi diye bakacağım.\r\nveri sozlugu incelenecek	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53	[]	2026-10-28 11:31:37.357493
c77e966f-993c-47a8-aa30-65c455f2a5b0	1	cmryo3747000dgnlvd0i71bs1	2026-09-01	önceki gün ile aynı			[]	2026-10-28 11:31:37.358129
8811674a-cd9a-4827-99b2-c713e0fc26d8	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-01	Tebliğ zarfı yazdırma sayfasına devam ediliyor.	e-Belge		[]	2026-10-28 11:31:37.358895
41cccdf4-5ce9-41bc-9890-fec47c138c6f	1	cmrynrhe0000wgnwhix3mv84d	2026-09-01	Dünle aynı.			[]	2026-10-28 11:31:37.359648
23d0aae7-e14f-418b-9b5c-ff95b997694d	1	cmryo3lb0000egnlvmwvz63bt	2026-09-01	önceki gün ile aynı			[]	2026-10-28 11:31:37.360415
b8680a96-fe1b-4f4b-8e03-d929634a7090	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-01	epdk teminat iadeleri için çalışmalar devam ediyor.			[]	2026-10-28 11:31:37.361166
1e027ba1-567d-4966-aa7d-dcff81426330	1	cmryo5wpz000ggnlvfn48oath	2026-09-01	-haciz kaldırma nedeni evdb tarafında EHACIZIPTALNEDEN tablosunda tutuluyor. Buradan alınıp hareket tablosuna aktarılacak.\r\n-BANKACEVAPUSERLOG ile HACIZ_HESAP_BILGILERI - otomatik vd karar birebir uyuyor. buradan alınacak. islem_hesap view güncellenecek\r\n-created_at ve updated_at kolonlarına default değer için vt tarafından onay bekleniyor.\r\n-banka paket hazırlandı ve banka paket gönderildi hareket tablosu aktarımları güncellenecek.\r\n-hareket tablosu history viewları değişecek\r\n			[]	2026-10-28 11:31:37.361864
26949847-d322-4573-8f34-b1c4c3c7db92	1	cmryni4o40000gnsb0ce8ipf2	2026-09-01	Stand alone uygulamalar sicil servisleri işine devam ediyorum. Ayrıca bugün nibetçiyim.	standalone, sicil	EVDB-10206	[]	2026-10-28 11:31:37.362709
99503f71-56ac-4d67-aaa8-a3aea723583a	1	cmryob3i00003gnk8h7vs2q8i	2026-09-01	EVDBS-52466 için hb sayılarını çekiyorum.			[]	2026-10-28 11:31:37.363384
4ed01f9f-9661-4715-9e95-009e019d1f32	1	cmryo885d0001gnk8fyv9zhnk	2026-09-01	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekran arayüzleri yapıldı. Servis bağlantıları çalışılıyor.		https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.364146
214f5f62-be96-44c0-8aff-5019e4dd5cc3	1	cmrymq3ol0000gnf71bu5x88i	2026-09-02	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nYeni EHaciz için ekran tasarımları şubeye gösterilecek.\r\n		EVDB-10110, EVDBS-23476	[]	2026-10-28 11:31:37.36492
08e57be6-5f2e-4bf3-937c-6d10ec6ab5ee	1	cmryo42ek000fgnlvb4j80hsk	2026-09-02	Ulas bazı scriptleri çalıştırmayı tamamlamış onlara bakacağız. veri sözlüğünü incelemeye devam ediyoruz. veri sözlüğü ile ilgili ortak bilgileride çıkaracağız. aud lardan haber gelmedi. onunla ilgili guncelleme bekliyor.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-57	[]	2026-10-28 11:31:37.365714
393a6b25-075f-4eca-89b5-f7b9a6e5ee31	1	cmryni4o40000gnsb0ce8ipf2	2026-09-02	Stand alone uygulamaları ve ehacizexternalservices modülü sicil servisleri bitirdim. hacizListeRapor modülü sicil servisleri işine bakıyorum.\r\n\r\n	standalone, ehacizexternalservices, hacizListeRapor 	EVDB-10206\r\nEVDB-10207\r\nEVDB-10208	[]	2026-10-28 11:31:37.366452
88e0d481-7087-462b-ae6b-df058a310028	1	cmryo3747000dgnlvd0i71bs1	2026-09-02	önceki gün ile aynı			[]	2026-10-28 11:31:37.367167
8ac2a932-74d9-4250-be7a-59cec25df34c	1	cmryo885d0001gnk8fyv9zhnk	2026-09-02	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekran arayüzleri yapıldı. Servis bağlantıları çalışılıyor.	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.367905
c4dc3331-11bb-44cd-9e5e-ece61b129f84	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-02	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden yazılmasına devam ediliyor.	e-Belge		[]	2026-10-28 11:31:37.36861
2a0f28f9-3dfd-4bfd-9bec-a60a6a9164cc	1	cmryob3i00003gnk8h7vs2q8i	2026-09-02	EVDB-10029 de sp çalışmıyor hatayı çözmeye çalışıyorum.			[]	2026-10-28 11:31:37.369292
dc888d8c-1a91-4b06-b70a-d82c2b399528	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-02	epdk teminat iadeleri çalışmaları devam ediyor.			[]	2026-10-28 11:31:37.370105
6b5e4899-6737-4af0-ab0a-7640fd8d964c	1	cmrynrhe0000wgnwhix3mv84d	2026-09-02	Dünle aynı. Bazı farklılıklar var.			[]	2026-10-28 11:31:37.370856
492952ef-4cf0-49b2-8b30-0eca1c6730f0	1	cmryo5wpz000ggnlvfn48oath	2026-09-02	-Haciz bildirilerinin neden iptal edildiğine dair veri evdb tarafından alındı.\r\n-Aktarım ortamında evdb_haciz_bildirisi_iptal_neden tablosu create edildi. 10 bin veri atıldı\r\n-hareket tablosu iptal neden buradan beslenecek\r\n-BANKACEVAPUSERLOG otomatik karar tutarı verileceki aktarım ortamına aktarılacak\r\n-islem_hesap tablosu aktarım için otomatik vd karar BANKACEVAPUSERLOG alınacak şekilde view güncellenecek\r\n-Banka paket hazırlandı ve banka paket gönderildi hareket tablosu aktarımları güncellenecek. \r\n-Hareket tablosu history viewları değişecek\r\n-Ulaş'ın attığı 21 tablonun kayıtları incelenecek. data tipleri ve constraintler incelenecek. yarın asıl tablolara aktarım olacak duruma göre.\r\n			[]	2026-10-28 11:31:37.371631
99984d09-bfe0-4b5d-8018-99efd2fd14fd	1	cmryo3lb0000egnlvmwvz63bt	2026-09-02	önceki gün ile aynı			[]	2026-10-28 11:31:37.372425
85c564c8-78f3-48db-85ce-4fd527901782	1	cmryo3747000dgnlvd0i71bs1	2026-09-03	ebelge yurtdışı adresi güncelleme bekleniyor			[]	2026-10-28 11:31:37.373189
872afcab-0b90-4d09-aabd-f30517d160f5	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-03	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden yazılmasına devam ediliyor.	e-Belge		[]	2026-10-28 11:31:37.374207
54613424-d603-42a5-8ea4-52fdad6a4bb3	1	cmrymq3ol0000gnf71bu5x88i	2026-09-03	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nYeni EHaciz için ekran tasarımları şubeye gösterilecek.\r\n		EVDB-10110, EVDBS-23476	[]	2026-10-28 11:31:37.374902
712a11ae-3e12-4c2a-a6fe-a9cec203e69e	1	cmryo885d0001gnk8fyv9zhnk	2026-09-03	Ebelge-80 e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekran arayüzleri yapıldı. Servis bağlantıları çalışılıyor.	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.375567
e7fe4a7b-1b7c-4fa2-bd3d-20b8cd886702	1	cmryo42ek000fgnlvb4j80hsk	2026-09-03	vt tasarımı ve scriptlerin hazırlanmasına devam ediliyor. \r\n1- paket_cevap banka_paket_id unique index\r\n2- paket_cevap tablosunda sql de banka_kullanıcı_kodu var postgresde yok\r\n3- paket_cevap PAKET_ISLEM_to_paket_cevap hesaplanan_hash giden_hash olmus. hesaplanan_hash = giden_hash\r\n4- paket_cevap veri tespitleri\r\n\tislem tipi 33 harici kayıtlar var hata mesajı doğru\r\n\tbanka kodu 22100 diye 6 kayıt var öyle bir banka yok\r\n\thaciz tarihi bos olan 15 kayıt var durum 30 prod da da oyle\r\ncevap_hesap_dha daki aciklama alanı ref_cevap_hesap_dha_kod ile eşleşmeyebilir.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-57	[]	2026-10-28 11:31:37.3772
5ac5522c-2f4a-4c13-a8cc-a54c1dda2fae	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-03	epdk teminat iadeleri ile ilgili çalışmalar devam ediyor.			[]	2026-10-28 11:31:37.378015
f50056f2-6943-4efe-9ef9-62e93e673a73	1	cmryo3lb0000egnlvmwvz63bt	2026-09-03	nöbet			[]	2026-10-28 11:31:37.378772
3b80c01f-ef55-4493-8e5b-6ac50883b4bc	1	cmryo5wpz000ggnlvfn48oath	2026-09-03	-Ulaş index bastı. Ulaş'ın attığı kayıtlar incelenecek. toplu not alınıp mail atılacak.\r\n-BANKACEVAPUSERLOG dwhta bulunmuyor. dwh'a atılacak. oradan otomatik karar tutarları islem_hesap viewlarına eklenecek.\r\n-hareket tablosu iptal nedenleri history beslemelerine dahil olacak. evdb_haciz_bildirisi_iptal_neden tablosundan join edilecek.\r\n-Banka paket hazırlandı ve banka paket gönderildi hareket tablosu aktarımları güncellenecek. \r\n-Hareket tablosu history viewları değişecek.\r\n-hareket tablosuna banka_kod alanı eklenecek. banka bazında hareket tutulması gerektiği için. \r\n-history tablolarındaki kayıtlar hareket tablolarına aktarılırken history olmayan tablolarla aynı şekilde aktarılacak. updated alanları değişmeyecek. obj_version alanı 2 olmayacak. \r\n-Bu kayıtların iptaline istinaden olan kayıt ayrıca iptal hareketinde atılacak.\r\n\r\n			[]	2026-10-28 11:31:37.379494
4ce080fa-8b7e-45a4-a02b-59476f518f26	1	cmryob3i00003gnk8h7vs2q8i	2026-09-03	Sp yi düzeltmeye çalışıyorum			[]	2026-10-28 11:31:37.380263
a0581cba-ae5e-41bd-bdce-7903d63fa47d	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-04	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden yazılmasına devam ediliyor.	e-Belge		[]	2026-10-28 11:31:37.380908
4b838b1a-30f6-4cc0-b5c7-7c016421d28c	1	cmryo42ek000fgnlvb4j80hsk	2026-09-04	oturum tablosuna oturum_kullanici_id uuid NOT NULL, eklendi. hareket_aktarim_cevap_bildirimi ve hareket_aktarim_cevap_bildirimi_history banka_kodu eklendi. hareket_aktarim_cevap_bildirimi_history obj versiyon 1 created ve updated alanlar aynı olacak şekilde atıldı. paket_cevap da giden_hash alanı var hesaplanan_hash olacak. bugun Ulasa konu ile ilgili mailden veya whatsappdan ulaşacağım. aud larla ilgil haber gelmedi. indexler create edildi tablo/kayıt karşılaştırmasıda yapılması lazım.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-57	[]	2026-10-28 11:31:37.381841
3d8f1e6a-6a4e-4810-871b-e5a9dd189f46	1	cmryo3747000dgnlvd0i71bs1	2026-09-04	önceki gün ile aynı			[]	2026-10-28 11:31:37.382602
7579016d-78dc-4433-ab6d-0d8f2dec3569	1	cmryni4o40000gnsb0ce8ipf2	2026-09-04	hacizListeRapor modülü ve takipListeRapor modülü sicil servisleri işlerini bitirdim. takipMukellef modülü sicil servisleri işine başladım.	takipListeRapor, hacizListeRapor, sicil	EVDB-10208\r\nEVDB-10210\r\nEVDB-10211	[]	2026-10-28 11:31:37.383395
cdcfc32a-7865-4c2c-bf5e-bc8bad2ca1a7	1	cmryo885d0001gnk8fyv9zhnk	2026-09-04	Yeni bilgisayarın kurulum işlemleri yapılacak.			[]	2026-10-28 11:31:37.384192
82d7d4d8-48f2-4e40-8921-85f7c1989a1c	1	cmryo5wpz000ggnlvfn48oath	2026-09-04	-istek tabloları kontrolü Ulaş'a mail atılacak.\r\n-BANKACEVAPUSERLOG dwh'a evdo.BANKACEVAPUSERLOG olarak taşındı. beslemesi diğer evdo şeması altında bulunan tablolar gibi yapılacak. otomatik karar tutarları islem_hesap viewlarına eklenecek.\r\n-Banka paket hazırlandı ve banka paket gönderildi hareket tablosu aktarımları güncellendi. banka_kodu viewlara eklendi.\r\n-Düzenleme, onaylama, banka paket hazırlandı ve banka paket gönderildi hareket aşamaları için historyler dahil viewlar oluşturuldu. 6,7,8 ve 9. aşamalar yapılacak.\r\n-Mahmut Abi auditle ilgili mail gönderdi. değerlendirilecek.			[]	2026-10-28 11:31:37.384952
d91f809b-a612-474d-b9da-eb7f4b380692	1	cmryo3lb0000egnlvmwvz63bt	2026-09-04	nöbet harici önceki gün ile aynı.			[]	2026-10-28 11:31:37.385643
6f776162-255e-4f72-835d-00baeb79cbe0	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-04	epdk teminat iade çalışmaları devam ediyor.			[]	2026-10-28 11:31:37.386348
cc18a820-3c58-4b02-b729-ef2dd0dcac70	1	cmrynrhe0000wgnwhix3mv84d	2026-09-04	Confluence ta alınan kararlar bölümü açılacak. Veri sözlüğü güncellencek. Toplantı notları çıkarılmaya devam edilecek.			[]	2026-10-28 11:31:37.386984
3f2434c6-0761-48bd-8740-fd3543d01a56	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-07	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden yazılmasına devam ediliyor.	e-Belge		[]	2026-10-28 11:31:37.387624
d69a34a9-7c31-4eed-ad5e-d65d1c9466cd	1	cmryo42ek000fgnlvb4j80hsk	2026-09-07	paket_cevap da giden_hash alanı var hesaplanan_hash olacak. Ulaşa konu ile ilgili mail atıldı. aud larla ilgil haber geldi konuşulacak. indexler create edildi tablo/kayıt karşılaştırmasıda yapılması lazım.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-57	[]	2026-10-28 11:31:37.388561
c2063bba-a1bc-4e5f-b285-b0935687ac82	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-07	engin abi ile görüşüldü.EPDK-1094 için çalışma yapılacak.			[]	2026-10-28 11:31:37.389327
0e222aef-af3e-40c3-a342-f69f89be3608	1	cmryni4o40000gnsb0ce8ipf2	2026-09-07	evdbebelge ve takipMukellef  projelerindeki sicil servislerini çıkarma işlerini tamamladım. Nöbetçiyim.	evdbebelge, takipMukellef, sicil	EBELGE-81\r\nEVDB-10211	[]	2026-10-28 11:31:37.390187
6f054220-de3d-4773-a73f-04aa23ccbdc1	1	cmrymq3ol0000gnf71bu5x88i	2026-09-07	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nYeni EHaciz için ekran tasarımları şubeye gösterilecek.\r\nEVDBS-16236 - İşin durumu, detayları öğrenilecek.\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476	[]	2026-10-28 11:31:37.390963
f82d6b8c-0d1f-45c4-9003-4bdf87a0eda7	1	cmryo5wpz000ggnlvfn48oath	2026-09-07	5. aşamaya kadar hareket view yapıldı.\r\nBANKACEVAPUSERLOG'dan diğer bilgiler de alınacak muhtemelen optime ve kullanıcıkodu. araştırılacak.\r\ndiğer evdb beslemeleri netleşince Ulaş'a mail atılacak.\r\nevdb haciz bildirisi iptal neden sorgusunda hbno mükerrer geliyor bakılacak.\r\nevdb haciz bildirisi banka cevap hbno mükerrer işlem hesaba neye göre koyulacak bakılacak.\r\naynı hbno ve vdkod için farklı iptal nedenleri geliyor engin abiye sorulcak.			[]	2026-10-28 11:31:37.391914
74bc334f-981d-4111-8a25-368144131382	1	cmrynrhe0000wgnwhix3mv84d	2026-09-07	Veri sözlüğü ile ilgileniyorum.			[]	2026-10-28 11:31:37.392648
ebc3b190-ebf1-4548-a264-3215b300baef	1	cmryo7spk0000gnk8tkbauba1	2026-09-07	-Tatil dönüşü adaptasyon süreci (klavyede p harfinin yerinin bulunması  vs.) ;))\r\n-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi) \r\n-ANALIZEVDB-1376 : Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi analizi yapılacak\r\n	eHaciz , eHacizNoter, Test , Analiz	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149?filter=15394 , https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1376	[]	2026-10-28 11:31:37.393334
b6ccc26f-e986-4352-a21c-5bec8ca3b09e	1	cmryo42ek000fgnlvb4j80hsk	2026-09-08	paket_cevap da giden_hash alanı var hesaplanan_hash olacak. Ulaşa konu ile ilgili mail atıldı. tekrar iletişime geçilecek yapılmamış. aud larla ilgili haber geldi konuşulacak. stg lerden esas tablolara veri aktarımı yapılacak. sonrasında yeni sistemde eski sistemden farklı olacak iş beklentilerine gore guncellemeler yapılmalımı buna bakılmalı. HBno aktif iken kismi istek banka yani tek bankaya atılan haczin iptali ihtiyacı bildirildi. şimdilik bir eksiklik yok gibi ama eski sistemde tekrarlı kayıtlar var onlar yeni tablolara nasıl gelecek gelemiyorsa iptal nedeni için bir tabloya ihtiyacımız var. yeni uygulamanın istenen akışı çıkarılıp mevcut tasarım kontrol edilmeli.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-57	[]	2026-10-28 11:31:37.394203
c6f863a8-9333-46aa-8754-fa593f8f1fbf	1	cmrymq3ol0000gnf71bu5x88i	2026-09-08	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476	[]	2026-10-28 11:31:37.395054
152bf702-e392-4fac-83f1-07630043cb34	1	cmryo7spk0000gnk8tkbauba1	2026-09-08	-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi) \r\n-ANALIZEVDB-1376 : Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi analizi yapılacak\r\n-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n-TESTEVDB-2928 : Vefat Eden Gerçek Kişi/Gayrifaal Tüzel Kişilerin Takibi testi	eHacizNoter ,  eBelge, Test , Analiz , eHacizBanka	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149?filter=15394 , https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1376 , https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394 , https://jira.gelirler.gov.tr/browse/TESTEVDB-2928	[]	2026-10-28 11:31:37.395871
526dbf5a-6b8a-4df9-8bc3-25a778b38b35	1	cmryni4o40000gnsb0ce8ipf2	2026-09-08	GİBIntranet Borç Listelerine Ortak Takiplerinin Sorgulanması için Liste Yapılması Ekranı için Servis Talebi işi için GİBINTRANET analizini bekliyorum.		EVDB-4793	[]	2026-10-28 11:31:37.396815
7fa9bfb9-4a51-439a-adac-1ca36ed3211a	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-08	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden yazılmasına devam ediliyor.	e-Belge		[]	2026-10-28 11:31:37.397607
97039c6d-9fe3-4ad3-b287-ea28211aaeba	1	cmrynrhe0000wgnwhix3mv84d	2026-09-08	Alınan kararlar confluenca girilmeye başlandı. Veri sözlüğü için soru işareti koyduğum alanlar var. Sorulacak.			[]	2026-10-28 11:31:37.3983
e76aea11-7373-488e-8eb6-df64c9c4b705	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-08	görüşme yapılacak ve EPDK-1094 için çalışma yapılacak.			[]	2026-10-28 11:31:37.3992
1ca11c2a-744e-48c7-bb9c-a98decaf0d05	1	cmryo3lb0000egnlvmwvz63bt	2026-09-08	aktif bir geliştirmem yok			[]	2026-10-28 11:31:37.40009
ffc5879b-baa8-4537-a7fa-64a85e1821e1	1	cmryo5wpz000ggnlvfn48oath	2026-09-08	Netleşmesi gereken durumlar; \r\n-Vergi Dairesi Cevap Girişi aşamasında hareket tablosundaki kullanıcıkodu ve hareket zamanı alanlarını BANKACEVAPUSERLOG tablosundan alabilir miyim?\r\n-Aynı hbno ve vdkodu için farklı iptal nedenleri geliyor. bunlar arasından hareket tablosuna iptal kaydı girmek için en son kaydedileni mi almalıyım?\r\n-Normalde BANKACEVAPUSERLOG HACIZ_HESAP_BILGILERI kayıtları birebir uyuşuyor ama bunun gibi  evdb ve bizim tarafın herşeyi aynı olan kayıtlar var. \r\nevdb tarafında hesap no 20 karakterde kestiği için hesap numarasının hepsini almamış ve iki kaydın da  hesap numarası birbirine eşit görünüyor böyle olunca hangi kaydın otomatik kararını hangisine yazmalıyım bilemiyorum. kayıtları birbirinden ayıramıyorum.			[]	2026-10-28 11:31:37.400856
debf7a1b-a902-41fc-bb37-35068cedc8f4	1	cmryo3747000dgnlvd0i71bs1	2026-09-09	ebelge yurtdışı adres bekleniyor			[]	2026-10-28 11:31:37.401599
9b773e67-5a20-4bec-ad26-dd27272d4f12	1	cmrymq3ol0000gnf71bu5x88i	2026-09-09	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEHaciz bankalara gönderilmemiş, paketlerin gönderilmes. \r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476	[]	2026-10-28 11:31:37.402357
57d0cd14-b118-456a-acb5-ff1c9a85a371	1	cmrynrhe0000wgnwhix3mv84d	2026-09-09	Linkteki iki iş için geri dönüş bekliyorum. Gelmezse kapatacağım. 		https://jira.gelirler.gov.tr/browse/EVDBS-52673\r\nhttps://jira.gelirler.gov.tr/browse/EVDBS-52606	[]	2026-10-28 11:31:37.403154
08f149f0-87fe-478d-8f9f-c75c78155f3c	1	cmryo5wpz000ggnlvfn48oath	2026-09-09	cevaplar netleştirilip aktarım çalışmalarına devam edilecek.\r\nevdb besleme tablolarında mükerrerlik sorunu çözülecek.\r\nhareket tablosuna devam edilecek\r\nistek_stgler kontrol edilecek\r\nauditler konuşulacak			[]	2026-10-28 11:31:37.403791
cdc55383-382d-4871-ac32-7cd575b2cb08	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-09	ptt gönderimde adres kontrolleri sırasında tüzel kontrolünde hatalı kontrol düzeltilmesi	e-Ptt		[]	2026-10-28 11:31:37.404495
8c2ef461-7070-44d4-9727-ccab1390f090	1	cmryni4o40000gnsb0ce8ipf2	2026-09-09	GİBIntranet Borç Listelerine Ortak Takiplerinin Sorgulanması için Liste Yapılması Ekranı için Servis Talebi işi için GİBINTRANET analizini bekliyorum.		EVDB-4793	[]	2026-10-28 11:31:37.405303
737e3dbf-7958-4a7e-b8a6-536d311f51ea	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-09	epdk ile genel çalışmalar yapılacak.			[]	2026-10-28 11:31:37.406097
fb91f476-602d-414b-bf04-27bd05928ec5	1	cmryo42ek000fgnlvb4j80hsk	2026-09-09	stg lerden esas tablolara veri aktarımı yapılacak. sonrasında yeni sistemde eski sistemden farklı olacak iş beklentilerine gore guncellemeler yapılmalımı buna bakılmalı. HBno aktif iken kismi istek banka yani tek bankaya atılan haczin iptali ihtiyacı bildirildi. şimdilik bir eksiklik yok gibi ama eski sistemde tekrarlı kayıtlar var onlar yeni tablolara nasıl gelecek gelemiyorsa iptal nedeni için bir tabloya ihtiyacımız var. yeni uygulamanın istenen akışı çıkarılıp mevcut tasarım kontrol edilmeli. Mevcut durumla ilgili Müdürümüze sunum yapılacak çalışmalara başlandı.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-57	[]	2026-10-28 11:31:37.406909
588bf55d-9685-4a9b-a072-7b0509b28b19	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-17	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden yazılmasına kalınan yerden devam ediliyor.			[]	2026-10-28 11:31:37.448966
2f2b39ce-3b96-49c0-bbf1-6f85c22da578	1	cmryo7spk0000gnk8tkbauba1	2026-09-09	-ANALIZEVDB-1376 : Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi analizi yapılacak\r\n-TESTEVDB-2928 : Vefat Eden Gerçek Kişi/Gayrifaal Tüzel Kişilerin Takibi testi	eHaciz , test , takip 	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1376 , https://jira.gelirler.gov.tr/browse/TESTEVDB-2928	[]	2026-10-28 11:31:37.407647
2cd31750-2485-4c44-bd51-16b4bf91a589	1	cmryo3lb0000egnlvmwvz63bt	2026-09-09	nöbet			[]	2026-10-28 11:31:37.408458
c56ec055-8f9f-494e-9cf9-7cde309ff433	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-10	eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi			[]	2026-10-28 11:31:37.409118
33b70cd6-d9c7-41e8-986b-02a46536b33b	1	cmryo42ek000fgnlvb4j80hsk	2026-09-10	VT ekibi paket_cevap ile ilgili güncelleme yaptı. kolon rename kodu ile adı değiştirdi. cevap tablolarına indexlerde ekledi kontrol edilecek. kontrol sonrası stg lerin esas tablolara aktarımı işi var. stg tabloları içeriği kaldırılacakmış sadece id eşlemeleri kalacakmış geçiş ile ilgili. haftaya bilgilendirme toplantısına sunum notu hazırlanacak. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-57	[]	2026-10-28 11:31:37.409908
1f87e8a9-2e5d-4e66-88bc-165ea8c23fd4	1	cmryo3747000dgnlvd0i71bs1	2026-09-10	önceki gün ile aynı			[]	2026-10-28 11:31:37.410714
e543a4f3-254e-4724-89eb-b64deecf2e73	1	cmryo7spk0000gnk8tkbauba1	2026-09-10	-TESTEVDB-2928 : Vefat Eden Gerçek Kişi/Gayrifaal Tüzel Kişilerin Takibi testi	test , takip 	 https://jira.gelirler.gov.tr/browse/TESTEVDB-2928	[]	2026-10-28 11:31:37.411504
048f3a1d-a9c2-4e69-896c-641b21447e3e	1	cmrymq3ol0000gnf71bu5x88i	2026-09-10	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-52701 - VERİ TALEBİ-BANKA HACİZ BİLDİRİLERİ ✅\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034	[]	2026-10-28 11:31:37.412256
7241c3ad-c95c-4347-a929-6e924e805cce	1	cmryni4o40000gnsb0ce8ipf2	2026-09-10	Dünle aynı			[]	2026-10-28 11:31:37.413005
e52db95f-20a5-4c3e-a145-498e4d7f459f	1	cmryo3lb0000egnlvmwvz63bt	2026-09-10	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.413697
568cedf4-d781-41e3-b7ac-585bab1547ce	1	cmryo5wpz000ggnlvfn48oath	2026-09-10	sunum hazırlanacak\r\nhareket tablosu beslemeleri konuşulduğu gibi bitirilecek\r\niptal neden bulmak için optime üzerinden gidilecek			[]	2026-10-28 11:31:37.414415
0e098d50-6186-42db-b34d-83cfeee89ac6	1	cmrymq3ol0000gnf71bu5x88i	2026-09-11	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034	[]	2026-10-28 11:31:37.415175
109df6d9-5d07-4492-9a29-cee3a1c35447	1	cmryo42ek000fgnlvb4j80hsk	2026-09-11	VT ekibi guncellemeleri sonrası kontrol yapılacak .stg lerin esas tablolara aktarımı işi var. stg tabloları içeriği kaldırılacakmış sadece id eşlemeleri kalacakmış geçiş ile ilgili. haftaya bilgilendirme toplantısına sunum notu hazırlanacak.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-57\r\nEHACIZBANKA-40	[]	2026-10-28 11:31:37.416128
a84a8db4-d706-425f-9dc8-b17d16fad79f	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-11	eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi	e-Belge		[]	2026-10-28 11:31:37.416937
3f9e3a91-beea-4e22-a107-08bcfbfd1ed1	1	cmryo3747000dgnlvd0i71bs1	2026-09-11	şu an aktif geliştirme bulunmuyor			[]	2026-10-28 11:31:37.417668
eaff6fd9-8021-4e1b-b35a-ce84c8a52168	1	cmryo5wpz000ggnlvfn48oath	2026-09-11	sunum hazırlanacak\r\nhareket tablosu beslemeleri konuşulduğu gibi bitirilecek\r\niptal neden bulmak için optime üzerinden gidilecek			[]	2026-10-28 11:31:37.418412
de771a54-9188-454a-afec-e4acf658a214	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-11	epdk tablolarında çalışma yapılacak.			[]	2026-10-28 11:31:37.419219
4b66ca75-30ff-4227-8140-d2faf3120670	1	cmryni4o40000gnsb0ce8ipf2	2026-09-11	Bugün nöbetçiyim.			[]	2026-10-28 11:31:37.41989
e22bbf8d-7e80-421e-83e0-6defb14fb7fb	1	cmryo7spk0000gnk8tkbauba1	2026-09-11	EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi	eBelge , Analiz	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394	[]	2026-10-28 11:31:37.420557
db35b139-4061-4b82-988d-b37ef991a006	1	cmrynrhe0000wgnwhix3mv84d	2026-09-11	Dün sunum ile ilgili notlar hazırlandı. Bugün gelen işlere bakıldı.			[]	2026-10-28 11:31:37.42139
5c341d1c-cff2-4a7a-b1aa-fd154a995595	1	cmryo885d0001gnk8fyv9zhnk	2026-09-14	Yeni bilgisayarın kurulum işlemleri devam ediyor.	eBelge		[]	2026-10-28 11:31:37.422176
b8511f83-77fd-4243-988a-366fbb0bdbf5	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-14	eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi	e-Belge		[]	2026-10-28 11:31:37.422942
26bbc724-d83d-4583-b1cf-703028930ad5	1	cmryo3747000dgnlvd0i71bs1	2026-09-14	şu an için aktif geliştirmem bulunmuyor			[]	2026-10-28 11:31:37.423749
641804ef-d3ab-4440-8ec7-5b8631d3c324	1	cmryo5wpz000ggnlvfn48oath	2026-09-14	sunumun üzerinden gidilecek. iptal neden sorgusu optimize edilecek. 			[]	2026-10-28 11:31:37.424558
1d89a3d3-6b4a-484e-ac84-bce33333ace5	1	cmryo42ek000fgnlvb4j80hsk	2026-09-14	Veri sözlüğü incelenecek. VT ekibi guncellemeleri sonrası kontrollere başlanacak. aud tabloları ile ilgili herhangi bir şey yapılmadı onunla ilgili karar alınıp guncelleme yapılmalı.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-57\r\nEHACIZBANKA-40	[]	2026-10-28 11:31:37.425345
93dc6177-c46d-492d-81b4-47296fa72203	1	cmryni4o40000gnsb0ce8ipf2	2026-09-14	Havelsan takip modülü analizinin kontolünü yapacağım.	takip, havelsan		[]	2026-10-28 11:31:37.425977
6551638d-1748-4b10-b4d1-e4c43d0dbc3a	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-14	gelen jiralara bakılacaktır.			[]	2026-10-28 11:31:37.426631
55d444c3-a080-4a38-a316-bfebbae2ad55	1	cmryo7spk0000gnk8tkbauba1	2026-09-14	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n-Havelsan Takip İşlemleri analizleri kontrolü yapılacak.	eBelge , Analiz , takip	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394	[]	2026-10-28 11:31:37.42749
52e62723-14b7-4a35-8f94-4fb2f4d1f00f	1	cmryob3i00003gnk8h7vs2q8i	2026-09-14	Tatil dönüşü nerede kaldığım ne yaptığıma bakacağım. RAPORLAR.TAKIBE_ALINAN_MUK_LISTESI 'nde sicil tablolarını bağlamaya çalışıyordum sanırım en son.			[]	2026-10-28 11:31:37.428352
9464044d-1544-4286-8684-f38c53dcef9b	1	cmryo42ek000fgnlvb4j80hsk	2026-09-15	Veri sözlüğü incelenecek. VT ekibi guncellemeleri sonrası kontrollere başlanacak. aud tabloları ile ilgili herhangi bir şey yapılmadı onunla ilgili karar alınıp guncelleme yapılmalı. Toplantı için hazırlık yapıldı. vt truncate edilmiş ondan cevap tablolarını kontrol edemedim.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-57\r\nEHACIZBANKA-40\r\nEHACIZBANKA-53	[]	2026-10-28 11:31:37.430039
ef2b8de2-ca2f-40d7-bc4d-994d4f39caf8	1	cmryo3747000dgnlvd0i71bs1	2026-09-15	önceki gün ile aynı			[]	2026-10-28 11:31:37.430758
8046c31f-7d49-4a69-b676-9478692f43e4	1	cmryo885d0001gnk8fyv9zhnk	2026-09-15	Yeni bilgisayarın kurulum işlemleri devam ediyor.	eBelge		[]	2026-10-28 11:31:37.431477
1d2d400f-f0e6-4201-adb6-2fc4468757ab	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-15	eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi			[]	2026-10-28 11:31:37.432058
b4f292dd-a765-4097-b4bc-27d2efb6e2b6	1	cmrymq3ol0000gnf71bu5x88i	2026-09-13	Kuruma gelindi. Arızalı İmza kartı değişikliği yapıldı. 			[]	2026-10-28 11:31:37.432646
728ec063-4bd1-4fe8-ba8c-43c39f21358e	1	cmrymq3ol0000gnf71bu5x88i	2026-09-15	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034	[]	2026-10-28 11:31:37.43343
5a14d6e0-4e08-472c-8a0e-7816b700b008	1	cmryo3lb0000egnlvmwvz63bt	2026-09-15	nöbet			[]	2026-10-28 11:31:37.434255
20fb7ab8-c979-48e0-b6de-ca028e6663ec	1	cmryo7spk0000gnk8tkbauba1	2026-09-15	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n	eBelge , Analiz	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394	[]	2026-10-28 11:31:37.434987
e221ae4c-1ad1-4e7b-a007-c6aa3a9abfbc	1	cmryob3i00003gnk8h7vs2q8i	2026-09-15	sp nin sonucu dönüyor dönüyor gelmiyor. Query planına bakacaktım dwh da yetkim yokmuş sanırım. Sp ye devam edeceğim.			[]	2026-10-28 11:31:37.435709
58a23572-2c12-4a8e-8f74-cdc52f28036c	1	cmrynrhe0000wgnwhix3mv84d	2026-09-15	Toplantı notları confulence a çıkarılacak.			[]	2026-10-28 11:31:37.436563
aeee861c-00c9-4d38-b1af-fe1871d4a2df	1	cmryni4o40000gnsb0ce8ipf2	2026-09-15	Havelsan takip modülü analizinin kontrolüne başladım. 1. YENIEVDB_TKP_ATS_001 - Ana Takip Sorgulama İş kurallarının 17. maddesinde kaldım. Şubeden 2 tane liste talebi geldi onlara bakıyorum. 	havelsan, takip	https://confluence.gelirler.gov.tr/spaces/EVDB2023Analiz/pages/284979403/9.+YENIEVDB_TKP_TTG_001+-+Tebli%C4%9F+Tarihi+Giri%C5%9Fi\r\nEVDBS-52779\r\nEVDBS-52770\r\n	[]	2026-10-28 11:31:37.43739
77eb2a9f-719b-4f36-8108-05c2d5795988	1	cmryo5wpz000ggnlvfn48oath	2026-09-15	Toplantı için sunum hazırlandı, üzerinden gidilecek\r\n-İşlem Paketleri Bankaya Gönderilmiştir.\r\n-Vergi Dairesi Haciz Bildirisi İptal İşlemi\r\n-Vergi Dairesi Haciz Bildirisi İptal İşlemi\r\n-Vergi Dairesi Haciz Bildirisi İptal Banka Gönderim\r\naşamaları için besleme sql view yazılacak.\r\n			[]	2026-10-28 11:31:37.438126
fc1958e3-1913-408d-8f33-4ee99c316b47	1	cmryo5wpz000ggnlvfn48oath	2026-09-16	hareket tablosu iptal sorguları yapılacak\r\nveri sözlüğü incelenecek\r\nulaş tablo aktarımlarına devam ediyor, bitenler incelenebilir\r\n\r\n			[]	2026-10-28 11:31:37.43888
a4495e51-d6fe-4936-94c6-5bd538fac2fe	1	cmryo42ek000fgnlvb4j80hsk	2026-09-16	Veri sözlüğü incelenecek. VT ekibi guncellemeleri sonrası kontrollere başlanacak. aud tabloları ile ilgili herhangi bir şey yapılmadı onunla ilgili karar alınıp guncelleme yapılmalı. Toplantı için hazırlık yapıldı. vt truncate edilmiş ondan cevap tablolarını kontrol edemedim. Sistem performansı için cache aktif pasif ayrımı yapılabilirmi ona bakacağım. aktif hacizlerin redis de tutulması ve senkronizasyonu. iptal kolonuna gore partition vb.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-40\r\nEHACIZBANKA-53\r\nEHACIZBANKA-57	[]	2026-10-28 11:31:37.439782
325a1ebf-4788-4d2d-8c86-212bd04344f1	1	cmryo3747000dgnlvd0i71bs1	2026-09-16	önceki gün ile aynı			[]	2026-10-28 11:31:37.440764
ddf47b52-e056-452f-9dbb-d8ffa262be5e	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-16	ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi güncelleme servislerinin yazılması	e-Belge		[]	2026-10-28 11:31:37.441553
d98901d9-1560-4290-b150-30c713495b23	1	cmryni4o40000gnsb0ce8ipf2	2026-09-16	Havelsan takip modülü analizinin kontrolüne devam ediyorum.	havelsan, takip		[]	2026-10-28 11:31:37.442303
d2e3f5c8-1c9a-4496-8f40-fb147f9e3f16	1	cmryo7spk0000gnk8tkbauba1	2026-09-16	-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi) \r\n--Havelsan Takip İşlemleri analizleri kontrolü yapılacak.	eHaciz , Analiz	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149	[]	2026-10-28 11:31:37.443112
916f2b02-017f-48c6-a0d1-8c3d3706dcba	1	cmrymq3ol0000gnf71bu5x88i	2026-09-16	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034	[]	2026-10-28 11:31:37.443994
ba7f8c4b-ec8e-40fe-8b5d-1759f2359c81	1	cmryo885d0001gnk8fyv9zhnk	2026-09-16	Bilgisaayr kurulumları tamamlanacak ve Ebelge vergi dairesi bazlı epttlimit çalışması yapılacak.\r\nEBELGE-85 - eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi(SIDE)\r\nEBELGE-85 - eBelge ikinci tebliğ ekranı kayıp belgelerde belge durumu kontrolü yapılmaması\r\n	eBelge		[]	2026-10-28 11:31:37.444758
8ac7cc27-9d09-40c2-afdc-092765646c01	1	cmrynrhe0000wgnwhix3mv84d	2026-09-16	Dünle aynı.			[]	2026-10-28 11:31:37.445809
d6b6dcd4-977b-40f8-a33e-76136840e2e1	1	cmryo3lb0000egnlvmwvz63bt	2026-09-16	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.44663
702ee1ac-e05c-47c0-b860-abea65d4e928	1	cmryob3i00003gnk8h7vs2q8i	2026-09-16	Sp hakkında Engin abi ile konuştuk şube ile görüşülecek. O sırada EVDBS-52806 işine başlayacağım.			[]	2026-10-28 11:31:37.447341
af64fa9e-b6b6-488d-a4a6-be5059ae6c23	1	cmrymq3ol0000gnf71bu5x88i	2026-09-17	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034	[]	2026-10-28 11:31:37.448074
415fcbeb-d851-4b70-9fab-ace21df8801d	1	cmryo885d0001gnk8fyv9zhnk	2026-09-17	EBELGE-85 - eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi(SIDE)\r\nEBELGE-85 - eBelge ikinci tebliğ ekranı kayıp belgelerde belge durumu kontrolü yapılmaması\r\n	eBelge		[]	2026-10-28 11:31:37.449925
4fed8a09-14c0-4b48-a4e2-3aa6d713a7b5	1	cmryo42ek000fgnlvb4j80hsk	2026-09-17	Veri sözlüğü incelenecek. VT ekibi guncellemeleri sonrası kontrollere başlanacak. aud tabloları ile ilgili herhangi bir şey yapılmadı onunla ilgili karar alınıp guncelleme yapılmalı. Toplantı için hazırlık yapıldı. vt truncate edilmiş ondan cevap tablolarını kontrol edemedim. Sistem performansı için cache aktif pasif ayrımı yapılabilirmi ona bakacağım. aktif hacizlerin redis de tutulması ve senkronizasyonu. iptal kolonuna gore partition vb.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-40\r\nEHACIZBANKA-53\r\nEHACIZBANKA-57	[]	2026-10-28 11:31:37.451025
1cff53af-0f18-43c3-a306-478d0509d52f	1	cmryni4o40000gnsb0ce8ipf2	2026-09-17	Havelsan takip modülü analizinin kontrolüne devam ediyorum.	havelsan, takip		[]	2026-10-28 11:31:37.451989
dd005ef0-6275-4511-8845-2e6887df717d	1	cmrynrhe0000wgnwhix3mv84d	2026-09-17	Confluence ta genel alınan kararlar diye başlık açıldı. Bazı güncellemeler yapılacak. Bazı toplantı notlarıda yazıldı.			[]	2026-10-28 11:31:37.452814
218d7539-c711-4cc5-9f04-9b238b446654	1	cmryo3747000dgnlvd0i71bs1	2026-09-17	haciz531SerhBeyanToplamTeminat fonksiyonu içinde kapanan/birleşen VD sorgu güncellemesi	bugfix	EVDB-10326	[]	2026-10-28 11:31:37.453685
9363d3de-fdb9-4370-919a-bde2ba44e1f3	1	cmryo7spk0000gnk8tkbauba1	2026-09-17	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n-Havelsan Takip İşlemleri analizleri kontrolü yapılacak.	eHaciz , Analiz , Takip	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394	[]	2026-10-28 11:31:37.45435
7720ba1d-d025-469e-ba88-743ec07f2fdb	1	cmryo5wpz000ggnlvfn48oath	2026-09-17	ulaşın attığı istek tabloları kontrol edilecek.\r\niptal neden sorguları yapılacak.\r\nhareket tablosu finalize edilecek.\r\n			[]	2026-10-28 11:31:37.455096
2a621de7-f2ff-410d-8e6e-3548196c642f	1	cmryob3i00003gnk8h7vs2q8i	2026-09-17	EVDBS-52806 işine başlayacağım.			[]	2026-10-28 11:31:37.455811
d242cc3a-17c7-49a7-9fe5-76c68947377b	1	cmryo3lb0000egnlvmwvz63bt	2026-09-17	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.456574
3215bb04-0c81-427a-b2c6-7bac207df17a	1	cmryni4o40000gnsb0ce8ipf2	2026-09-18	Havelsan takip modülü analizinin kontrolüne devam ediyorum. Bugün nöbetçiyim	havelsan, takip		[]	2026-10-28 11:31:37.457364
3e677e65-9437-46e7-bc2f-67ecc936e2b5	1	cmryo885d0001gnk8fyv9zhnk	2026-09-18	EBELGE-85 - eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi(SIDE)\r\nEBELGE-85 - eBelge ikinci tebliğ ekranı kayıp belgelerde belge durumu kontrolü yapılmaması\r\n	eBelge		[]	2026-10-28 11:31:37.458221
516e260f-337a-4343-8ca3-93b6cf74d8f3	1	cmryo42ek000fgnlvb4j80hsk	2026-09-18	Cevap tabloları kontrolune başlanacak . aud tabloları ile ilgili herhangi bir şey yapılmadı onunla ilgili karar alınıp guncelleme yapılmalı. Toplantı var.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-40\r\nEHACIZBANKA-53\r\nEHACIZBANKA-57	[]	2026-10-28 11:31:37.459061
43e73992-ffd0-473d-bdef-c8351081bd74	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-18	e-ptt ve e-belge geçiş hazırlık işleri.	e-Belge		[]	2026-10-28 11:31:37.459797
4a84ed74-e5b7-4919-83cf-44198a77b73b	1	cmryo5wpz000ggnlvfn48oath	2026-09-18	Çiğdem hanımla ile toplantı var\r\nUlaşın attığı istek tabloları kontrol edilecek.\r\niptal neden sorguları yapılacak.\r\nhareket tablosu finalize edilecek.\r\n\r\n			[]	2026-10-28 11:31:37.460435
a990eaba-446b-4266-b4db-625061945373	1	cmryo3lb0000egnlvmwvz63bt	2026-09-18	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.461092
b2e8f0dd-afe7-4f88-9996-f61ff4ab9913	1	cmryo7spk0000gnk8tkbauba1	2026-09-18	-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi) \r\n		https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149	[]	2026-10-28 11:31:37.461851
89f8ce75-b9d6-438c-9747-e848ea149a2f	1	cmryo42ek000fgnlvb4j80hsk	2026-09-21	Cevap tabloları kontrolune başlanacak . aud tabloları ile ilgili herhangi bir şey yapılmadı onunla ilgili karar alınıp guncelleme yapılmalı. Veri Sözlüğü kontrolu yapılacak	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-40\r\nEHACIZBANKA-53\r\nEHACIZBANKA-57	[]	2026-10-28 11:31:37.46261
bdac6d30-0c08-4825-8f22-0302a30e679c	1	cmryo3747000dgnlvd0i71bs1	2026-09-21	haciz531SerhBeyanToplamTeminat fonksiyonu içinde kapanan/birleşen VD sorgusu için pilot deploy yapıldı ancak hatanın düzelmediği gözlemlendi.		EVDB-10326	[]	2026-10-28 11:31:37.463335
4ca7efa9-13af-4108-9afd-ecefa21b8104	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-21	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden yazılmasına kalınan yerden devam ediliyor.	e-Belge		[]	2026-10-28 11:31:37.464092
1068c458-b163-4b02-b5be-c46cd4e7cc9c	1	cmryo885d0001gnk8fyv9zhnk	2026-09-21	EBELGE-85 - eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi(SIDE)\r\nEBELGE-85 - eBelge ikinci tebliğ ekranı kayıp belgelerde belge durumu kontrolü yapılmaması\r\n			[]	2026-10-28 11:31:37.464822
8d066f41-7fb2-4b0c-b450-64f49efb649b	1	cmryni4o40000gnsb0ce8ipf2	2026-09-21	Havelsan takip modülü analizinin kontrolüne devam ediyorum. Ankara defterdarlığının birinci sırada bulunan araç listesini çekmelşe uğraştım.	araç, havelsan, takip	EVDBS-52770\r\nhttps://jira.gelirler.gov.tr/browse/EVDB-10321	[]	2026-10-28 11:31:37.465495
fb5ce6b1-c18c-4048-8233-dea8c3f7dc60	1	cmryo7spk0000gnk8tkbauba1	2026-09-21	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n-EBLGTST-10 : eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi\r\n\r\n	eBelge, Analiz	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394 , https://jira.gelirler.gov.tr/browse/EBLGTST-10	[]	2026-10-28 11:31:37.466322
4cd305db-e102-4f69-9268-2079c49a060e	1	cmryob3i00003gnk8h7vs2q8i	2026-09-21	EVDB-10029 için şube ile cuma günü konuşuldu yeni alınan kararlar ile sp değiştirilecek.			[]	2026-10-28 11:31:37.467258
73956a9c-a2e3-451c-a4c7-bd42c90f133f	1	cmryo3lb0000egnlvmwvz63bt	2026-09-21	Nöbet			[]	2026-10-28 11:31:37.468014
2d3b79b7-41e5-497d-a003-f39deceae6d2	1	cmryo5wpz000ggnlvfn48oath	2026-09-21	iptal nedenleri sorgusu bitecek.\r\nhareket tablosu view bitecek.\r\nistek tablolaları kontrolü bitecek.\r\naudit tabloları belirlenecek.\r\ntest makinesi imza kartı takılacak. şifresi değişmemiş olmalı.			[]	2026-10-28 11:31:37.468713
d82ecfa9-6f8d-465a-813f-a7151e125e19	1	cmryo42ek000fgnlvb4j80hsk	2026-09-22	Cevap tabloları kontrolune devam ediliyor. sqllerde yorum satırları sqli çok yavaşlatıyormuş şimdi ayırarak sorgu atacağım. aud tabloları ile ilgili herhangi bir şey yapılmadı onunla ilgili karar alınıp guncelleme yapılmalı. Veri Sözlüğü kontrolu yapılacak	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-40\r\nEHACIZBANKA-53\r\nEHACIZBANKA-57	[]	2026-10-28 11:31:37.469445
da92d432-9ab5-43b1-ad12-575a1afe904e	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-22	jiradan gelenler kontrol edilecek.			[]	2026-10-28 11:31:37.470221
1d552c98-595e-449a-afcf-18b5727a026c	1	cmrymq3ol0000gnf71bu5x88i	2026-09-22	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\nEVDB-10340 - Bankaya gönderilemeyen EHaciz istek paketlerinin gönderilmesi.\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034, EVDB-10340	[]	2026-10-28 11:31:37.472348
ae94c764-755f-4ba9-94f4-7f0925ab610e	1	cmryo885d0001gnk8fyv9zhnk	2026-09-22	EBELGE-85 - eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi(SIDE)\r\nEBELGE-85 - eBelge ikinci tebliğ ekranı kayıp belgelerde belge durumu kontrolü yapılmaması\r\n	eBelge		[]	2026-10-28 11:31:37.473071
d1c51ea1-2812-4780-ae5b-256da066d69d	1	cmryni4o40000gnsb0ce8ipf2	2026-09-22	An Takip İdari Bilgi Günleme ekranında "Tebliğ Edilemedi" butonunun iş kurallarını çıkardım. Havelsan takip modülü analizinin kontrolüne devam ediyorum. Bugün nöbetçiyim	havelsan, takip	EVDB-10321	[]	2026-10-28 11:31:37.473822
872df17c-e288-4ef3-bc71-5175931f0f23	1	cmryo5wpz000ggnlvfn48oath	2026-09-22	hareket tablosu şimdilik 9 aşama için viewlar tamamlandı. iptal neden tablosu bitince joinler değişecek ve son halini alacak. o zaman viewlar da update edilecek.\r\nBirden fazla iptal nedeni olan hbnolar olduğu için haciz_istek_historydeki optime ile EHACIZBILDIRIISLEM'deki optime join edilecek bunun için mükkerer kayıt getiren sorgunun aktarım ortamına taşınması gerekiyor. aktarım ortamında tekrar sorgu çekilecek. Teams login bakılacak.\r\nistek tablolaları kontrolü devam ediyor.\r\naudit tabloları belirlenecek.\r\ntest makinesi imza kartı takılacak. şifresi değişmemiş olmalı.			[]	2026-10-28 11:31:37.47458
3b7f81e9-1ad7-4a5b-acfb-ba25e6a0fb1b	1	cmryo7spk0000gnk8tkbauba1	2026-09-22	-EBLGTST-10 : eBelge projesinin ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi\r\n\r\n		 https://jira.gelirler.gov.tr/browse/EBLGTST-10	[]	2026-10-28 11:31:37.475383
f1688d4c-bd9f-4675-bb07-6ac09598f2c5	1	cmryo3lb0000egnlvmwvz63bt	2026-09-22	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.476154
76250c64-1085-45cc-984d-b1a1f05c18f5	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-23	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden devam ediliyor.			[]	2026-10-28 11:31:37.476889
7460e5c4-84db-40e7-992d-0410966af9d3	1	cmryo3747000dgnlvd0i71bs1	2026-09-23	haciz531SerhBeyanToplamTeminat fonksiyonu içinde kapanan/birleşen VD sorgusu için prod deploy yapıldı	bugfix	EVDB-10326	[]	2026-10-28 11:31:37.477627
9d9aff5f-b167-442e-b928-ecbcbe59fcdd	1	cmryo885d0001gnk8fyv9zhnk	2026-09-23	Adres Günleme işine başlandı, sorgulama kriterlerine radiobuton eklenecek.			[]	2026-10-28 11:31:37.478238
76722040-e54f-46ec-9c70-d9bae9f33cbc	1	cmryo5wpz000ggnlvfn48oath	2026-09-23	iptal neden ve hareket tablosu için Ulaş'ın aktarımı bekleniyor.\r\nAktarım ortamında tekrar sorgu çekilecek. Teams login olundu.\r\nistek tabloları kontrolü devam ediyor.\r\naudit tabloları belirlenecek.\r\ntest makinesi imza kartı takılacak. şifresi değişmemiş olmalı.			[]	2026-10-28 11:31:37.47891
0419ae86-790b-4c6f-a38f-51b5b886f4dd	1	cmryni4o40000gnsb0ce8ipf2	2026-09-23	Havelsan takip modülü analizinin kontrolüne devam ediyorum.	havelsan, takip	EVDB-10321	[]	2026-10-28 11:31:37.479602
88b8ed43-36e1-4a05-934e-d8e84cf6b7f4	1	cmryob3i00003gnk8h7vs2q8i	2026-09-23	Takip ekranları Vefat ve gayrifaal kontrolü prod deploy yapılacak. RAPORLAR.TAKIBE_ALINAN_MUK_LISTESI ne devam edeceğim.			[]	2026-10-28 11:31:37.480352
0b931a81-e251-492c-b6ac-41dd03c3e0cf	1	cmryo42ek000fgnlvb4j80hsk	2026-09-23	Cevap tabloları kontrolune devam ediliyor. tutarsızlık sebepleri araştırılıyor. cevap tablosu bazı alanları null yapıldı. cevap tablosunda bazı alanlara bakıldı boş olabiliyormu diye. alt tablolarından hesap tablosu countlarından devam ediyorum.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-40\r\nEHACIZBANKA-53\r\nEHACIZBANKA-57	[]	2026-10-28 11:31:37.481161
63c25682-fac1-458d-8e4e-e02b7c330e4f	1	cmrymq3ol0000gnf71bu5x88i	2026-09-23	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\nBankaya gönderilemeyen EHaciz istek paketlerinin gönderilmesi.\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034, EVDB-10340	[]	2026-10-28 11:31:37.481941
3343633e-3aee-4269-944e-4452ffaf19a6	1	cmryo3747000dgnlvd0i71bs1	2026-09-24	aktif geliştirme bulunmuyor			[]	2026-10-28 11:31:37.482699
2bb00145-43af-4792-8a3d-0ffb226c31bf	1	cmrymq3ol0000gnf71bu5x88i	2026-09-24	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\nPYO-7592 - Dijital Vergi Dairesinde Yer Alan Banka ve Araç Hacizleri Kısımlarında Düzenleme toplantısı yapılacak\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034, EVDB-10340,PYO-7592	[]	2026-10-28 11:31:37.48342
b4a3b88a-8360-4874-8f74-6188a18189bd	1	cmryo42ek000fgnlvb4j80hsk	2026-09-24	Cevap tabloları kontrolune devam ediliyor. tutarsızlık sebepleri araştırılıyor. cevap tablosu bazı alanları null yapıldı. cevap tablosunda bazı alanlara bakıldı boş olabiliyormu diye. alt tablolarından hesap tablosu countlarından devam ediyorum.kontoller 69.127 -- postgre arasında. 69.127 prod ile aynı değil.		EHACIZBANKA-40\r\nEHACIZBANKA-53\r\nEHACIZBANKA-57	[]	2026-10-28 11:31:37.484223
81847fad-e525-4368-bce2-34e78920deff	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-24	e-belge vergi dairesi tablosunun güncel verilerle elden geçirilmesi			[]	2026-10-28 11:31:37.484892
34fe113b-576d-4de1-8060-251bece69392	1	cmryo885d0001gnk8fyv9zhnk	2026-09-24	Adres Günleme işine ekranında sorgulama kriterlerine radiobuton eklenmesine devam ediliyor.			[]	2026-10-28 11:31:37.485667
5ba424e3-7b07-4a23-82f8-f0c47319af05	1	cmryo5wpz000ggnlvfn48oath	2026-09-24	iptal neden ayıklama çalışması devam ediyor. Engin abi de inceleyecek. Aktarım ortamında mükerrerliği gidermek için tekrar sorgu çekilecek.\r\nBilal ile confluence dokümanları paylaşıldı.\r\nistek tabloları kontrolü devam ediyor. mükerrer atılan tablolar Ulaş ile beraber tespit ediliyor. tablo boyutu ve row count karşılaştırılıyor. gerekirse sybase alanları için constraint tanımlanabilir.\r\naudit tabloları ve test makinesi imza kartı yapılacak olarak bekliyor.			[]	2026-10-28 11:31:37.486455
23529fd2-6b39-4ad3-a15a-a3f9e2383ef2	1	cmryo3lb0000egnlvmwvz63bt	2026-09-28	noter haciz kaldır hb bağı eklenmesi			[]	2026-10-28 11:31:37.506549
5973a3ad-b311-44f7-ae4c-02481af4bf85	1	cmryni4o40000gnsb0ce8ipf2	2026-09-24	Havelsan takip modülü analizinin kontrolüne devam ediyorum. Bugün nöbetçiyim	havelsan, takip	https://jira.gelirler.gov.tr/browse/EVDB-10321	[]	2026-10-28 11:31:37.48722
e290d62d-f69b-42ab-831f-0e247f8d8317	1	cmryo7spk0000gnk8tkbauba1	2026-09-24	EBLGTST-11 : eBelge ikinci tebliğ ekranı kayıp belgelerde belge durumu kontrolü yapılmaması	test, eBelge	https://jira.gelirler.gov.tr/browse/EBLGTST-11	[]	2026-10-28 11:31:37.487996
aeaec4ba-8e78-4ac7-83da-8eb1c7331682	1	cmryob3i00003gnk8h7vs2q8i	2026-09-22	Sp de yeni kararlara göre değişiklikler yapılmaya başlanacak.			[]	2026-10-28 11:31:37.488772
f1395760-9688-47e1-9c7e-846f7e631496	1	cmryob3i00003gnk8h7vs2q8i	2026-09-24	Engin abi ile sp de kafama takılan yerleri konuştum. Sp değiştirildi test etmeye başladım. Güncelleme : sp sonuç getirmedi bu günlük ara verdim EVDB-10328 işini bitirip teste attım.			[]	2026-10-28 11:31:37.489472
b26d0ff0-b160-4030-bce0-c8ddf0a64e3f	1	cmryo3lb0000egnlvmwvz63bt	2026-09-24	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.490143
ae8b7cd5-5e25-4460-a2b2-5378d2620bf9	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-25	e-belge vergi dairesi tablosunun güncellenmesi, \r\nilanen tebliğ girilen tüm kayıtlarının bulunması			[]	2026-10-28 11:31:37.490812
b2f51b4d-9b83-40d6-8b09-37ff21766ff5	1	cmryo3747000dgnlvd0i71bs1	2026-09-25	önceki gün ile aynı			[]	2026-10-28 11:31:37.491834
b29bfa86-7411-4a5f-bf10-776535e21a3b	1	cmryni4o40000gnsb0ce8ipf2	2026-09-25	Havelsan takip modülü analizinin kontrolüne devam ediyorum.	havelsan, takip	EVDB-10321	[]	2026-10-28 11:31:37.492585
a6953b09-c208-4e84-9589-b646d4afba7c	1	cmryo7spk0000gnk8tkbauba1	2026-09-25	-TESTEVDB-3663 : Vefat Eden Mükelleflerin İlan Listesinden Toplu Şekilde Çıkartılması testi ,\r\n-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi,\r\n\r\n\r\n	test, eBelge,takip	https://jira.gelirler.gov.tr/browse/TESTEVDB-3663\r\nhttps://jira.gelirler.gov.tr/browse/EBLGANALIZ-3?filter=15394 , https://jira.gelirler.gov.tr/browse/EBLGTST-10	[]	2026-10-28 11:31:37.493359
1758f41d-3783-4f18-b68f-afcf4f37ed35	1	cmryo885d0001gnk8fyv9zhnk	2026-09-25	Adres Günleme işine ekranında sorgulama kriterlerine radiobuton eklenmesine devam ediliyor.	eBelge		[]	2026-10-28 11:31:37.494155
c682deca-0e48-4589-ab90-c05f5e897a90	1	cmryo5wpz000ggnlvfn48oath	2026-09-25	Ulaş paket_stg tablosunu düzeltti. paket_sifre_log düzelecek.\r\nİstek tabloları kontrolü devam ediyor. dataların eski yeni ile uyumlu olması. tablo boyutu ve row count karşılaştırılıyor.\r\niptal neden ayıklama çalışması devam ediyor. Engin abi de inceleyecek. Aktarım ortamında mükerrerliği gidermek için tekrar sorgu çekilecek.\r\naudit tabloları ve test makinesi imza kartı yapılacak olarak bekliyor.			[]	2026-10-28 11:31:37.494902
b16d0fae-8b96-43b8-83e7-a8a146c4e89f	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-25	jiradan gelenler yanıtlanacak.			[]	2026-10-28 11:31:37.495659
c007e242-d776-4910-8ddf-abb6e2a7c845	1	cmryo3lb0000egnlvmwvz63bt	2026-09-25	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.496315
6a732e41-8aa7-4f46-8708-ca9704d87de2	1	cmryo42ek000fgnlvb4j80hsk	2026-09-25	Cevap tabloları kontrolune devam ediliyor. tutarsızlık sebepleri araştırılıyor. cevap tablosu bazı alanları null yapıldı. cevap tablosunda bazı alanlara bakıldı boş olabiliyormu diye. alt tablolarından hesap tablosu countlarından devam ediyorum.kontoller 69.127 -- postgre arasında. 69.127 prod ile aynı değil.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-40\r\nEHACIZBANKA-53\r\nEHACIZBANKA-57	[]	2026-10-28 11:31:37.496939
11907576-a59a-4e1b-880e-f660146cb186	1	cmrymq3ol0000gnf71bu5x88i	2026-09-25	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\nEVDBS-52701 - VERİ TALEBİ-BANKA HACİZ BİLDİRİLERİ\r\n\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034, EVDB-10340,PYO-7592, EVDBS-52701	[]	2026-10-28 11:31:37.497697
55679460-36cb-4074-aec1-4d1468668ef8	1	cmryob3i00003gnk8h7vs2q8i	2026-09-25	EVDB-10328  ile ilgili bir hata çıktı onu düzeltiyorum.			[]	2026-10-28 11:31:37.498434
057ed9c1-7ef7-47a5-9e0e-1d0b18d50599	1	cmryo3747000dgnlvd0i71bs1	2026-09-28	önceki gün ile aynı			[]	2026-10-28 11:31:37.499302
2a536547-c807-4b14-a7cf-f090e843ac2c	1	cmryni4o40000gnsb0ce8ipf2	2026-09-28	Havelsan takip modülü analizinin kontrolüne devam ediyorum.	havelsan, takip	EVDB-10321	[]	2026-10-28 11:31:37.500079
d69eb1e6-bb2b-4f33-a9b0-9bcd6bcc0694	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-28	e-belge vergi dairesi tablosunun güncellenmesi, ilanen tebliğ için idari bilgi günleme servisinin güncellenmesi 			[]	2026-10-28 11:31:37.500762
16f89db5-e6d2-4a50-9ffb-facededcb7d5	1	cmryo7spk0000gnk8tkbauba1	2026-09-28	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n\r\n\r\n		https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3	[]	2026-10-28 11:31:37.501427
ae82f02a-6378-4830-8b5c-ac755ad6dca9	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-28	jiradan gelen kayıtlarla ilgilenecek.			[]	2026-10-28 11:31:37.502055
2786cea2-985f-48bc-99ac-afe6d05abff7	1	cmryo885d0001gnk8fyv9zhnk	2026-09-28	Adres Günleme işine ekranında sorgulama kriterlerine devam ediliyor.			[]	2026-10-28 11:31:37.502691
832df0ba-11b2-483c-b6e2-84b5ee76184a	1	cmryo5wpz000ggnlvfn48oath	2026-09-28	paket_sifre_log tablosu düzeldi.\r\nMurat'ın gönderdiği sql sorguları incelenecek.\r\nİstek tabloları kontrolü devam ediyor. ilişkili tablolardaki fk ve pkların doğruluğu, sybase fkları ve pkların doğruluğu inceleniyor. row count farklılıkları inceleniyor.\r\nAkabinde Aktarım ortamında mükerrerliği gidermek için tekrar sorgu çekilecek.\r\nİptal nedenleri scripti netleşti. Neden 90 ve üzeri ise onu alıcak şekilde sorgu yazılacak. Değilse, en küçüğü alınacak. \r\nHareket tablosu 6. ve 8. aşaması için işlem yapan kullanıcının kodu yazılacak şekilde script güncellenecek.\r\naudit tabloları ve test makinesi imza kartı yapılacak olarak beklemede.			[]	2026-10-28 11:31:37.503433
c81e3a12-f2c4-4740-bf09-c92c19f69c68	1	cmrynrhe0000wgnwhix3mv84d	2026-09-28	Veri sözlüğündeki null alanlarını düzenliyorum. Değiştirilmesi gereken alanlar var. Onun harici bir şey yok.			[]	2026-10-28 11:31:37.504186
f24e7ae5-952d-405a-85ab-d21ca7b3e029	1	cmrymq3ol0000gnf71bu5x88i	2026-09-28	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034, EVDB-10340,PYO-7592, EVDBS-52701	[]	2026-10-28 11:31:37.504971
0b01575f-9f29-45b3-936e-3e385cb336a1	1	cmryob3i00003gnk8h7vs2q8i	2026-09-28	Takibe alınan mükellef listesi için sp sonuç dönmüyordu Engin abi ile konuşup sp yi düzelttik.			[]	2026-10-28 11:31:37.505755
2fc2a83f-dea4-479d-b8eb-c67e7b9fd790	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-29	e-belge vergi dairesi tablosunun güncellenmesi			[]	2026-10-28 11:31:37.50724
26a07496-cc80-4011-adbe-0b50268d5574	1	cmryo7spk0000gnk8tkbauba1	2026-09-29	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n\r\n\r\n	analiz , eBelge	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3	[]	2026-10-28 11:31:37.50794
bb3cbaf0-f341-428a-89a0-89080fca6e56	1	cmryo3747000dgnlvd0i71bs1	2026-09-29	Banka ve Araçlara Uygulanan e-Haciz Bilgileri Servis Talepleri işine bakılıyor	geliştirme	EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.508576
0511f9b2-e274-41cf-9b0d-f180c066ae62	1	cmryo885d0001gnk8fyv9zhnk	2026-09-29	Adres Günleme ekranında sorgulama kriterlerine devam ediliyor.			[]	2026-10-28 11:31:37.509329
f11fde69-b9a6-4494-9b18-be67143ba3e2	1	cmrynrhe0000wgnwhix3mv84d	2026-09-29	Liste işleri var.		https://jira.gelirler.gov.tr/browse/EVDBS-53042\r\nhttps://jira.gelirler.gov.tr/browse/EVDBS-53038	[]	2026-10-28 11:31:37.510033
7e2a535d-ab00-4b4f-90dd-6c3f38a3013b	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-29	jiradan gelenlerle ilgilinecek.			[]	2026-10-28 11:31:37.51078
61e663ce-e9b1-48fe-8748-87f60805e908	1	cmryo5wpz000ggnlvfn48oath	2026-09-29	İptal nedenleri scripti ulaşa anlatıldı. Ulaş'tan dönüş bekleniyor. ona göre hareket tablosu 6. ve 8. aşaması için işlem yapan kullanıcının kodu yazılacak şekilde script güncellenecek.\r\n\r\n			[]	2026-10-28 11:31:37.511618
765f5b8f-ffc2-4dcc-9153-b2b0d0833412	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-30	e-belge vergi dairesi tablosunun güncellenmesi, ilanen tebliğ için idari bilgi günleme servisinin testi			[]	2026-10-28 11:31:37.512421
09d27bf7-5f18-490b-af78-ccf1db39cccd	1	cmryo3747000dgnlvd0i71bs1	2026-09-30	EVDBYZDSTK-1590 Engin abi ile görüşülecek		EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.513199
5bdef9ac-ad9a-424b-99fb-28608ca51d1e	1	cmrymq3ol0000gnf71bu5x88i	2026-09-29	İlan listesi için toplantı yapıldı. \r\nKanban board hazırlanması için toplantı yapıldı. \r\nEVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n\r\nColendi Bank prod geçişi yapılacak. 		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034, EVDB-10340,PYO-7592, EVDBS-52701	[]	2026-10-28 11:31:37.513892
0fefb96a-1936-4dbb-8525-0216063029b4	1	cmrymq3ol0000gnf71bu5x88i	2026-09-30	Çiğdem hanım ile toplantı yapılacak. \r\nEVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDB-10110 - GİBİNTRANET/ YBS/VERGİ DAİRESİ İŞLEMLERİ /E-HACİZ TAPU İŞLEMLERİ /E-HACİZ TAPU HACİZ BİLDİRİSİ SORGULAMA değişiklik yapılması\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ ( Sultan hanımlardan haber bekleniyor)\r\n\r\nColendi Bank prod geçişi yapılacak. (Bankadan haber bekleniyor.)		EVDB-10110, EVDBS-23476, EVDBS-52701, EVDBS-21034, EVDB-10340,PYO-7592, EVDBS-52701	[]	2026-10-28 11:31:37.514602
1769707e-78d2-4a50-a4b5-59f8f17786f2	1	cmryo7spk0000gnk8tkbauba1	2026-09-30	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi) \r\n	analiz , eBelge	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 ,\r\nhttps://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149	[]	2026-10-28 11:31:37.515395
5350771c-2bf9-4837-86e5-35b34ac13538	1	cmryo5wpz000ggnlvfn48oath	2026-09-30	evdb_haciz_bildirisi_iptal_neden tablosu oluşturuldu. Mükerrerlik barındıran 63 milyon kayıt 60 milyona düştü. \r\nHareket tablosu iptal nedenleri bu tablo ile join edilerek oluşturulacak. 6. ve 8. aşamada işlem yapan kullanıcılar ile update edilecek.\r\nİstek tablolarında row count açısından bir sorun bulunmuyor. nullable olmayan alanlardaki null değerler, ve türkçe karakter kontrolü ile inceleme devam ediyor.\r\nMurat'ın gönderdiği sql sorguları, audit tabloları ve test makinesi imza kartı yapılacak olarak beklemede.			[]	2026-10-28 11:31:37.516217
88be2337-1967-4101-b1cd-f9ac14f8e1ff	1	cmryo885d0001gnk8fyv9zhnk	2026-09-30	Adres Günleme ekranında sorgulama kriterlerine devam ediliyor.			[]	2026-10-28 11:31:37.517
a9595caf-a69d-411d-8ff5-08165f6535db	1	cmrynrhe0000wgnwhix3mv84d	2026-09-30	Çağrılarla uğraşıyorum		https://jira.gelirler.gov.tr/browse/EVDBS-53073\r\nhttps://jira.gelirler.gov.tr/browse/EVDBS-53077	[]	2026-10-28 11:31:37.51775
fee008be-ed7b-4ac5-873b-4f8a396cec2c	1	cmryo885d0001gnk8fyv9zhnk	2026-10-01	Adres Günleme ekranında analizdeki değişikliklere uygun şekilde tasarımlar yapılmaya devam ediliyor.	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.518559
1e62dc45-5ebb-4aeb-8ded-493d0384821b	1	cmryo3747000dgnlvd0i71bs1	2026-10-01	EVDBYZDSTK-1590 için vint_muk_ehaciz_bul_banka servisi oluşturuldu diğğer servisler için devam edilecek		EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.51926
3846c534-85df-401e-bc1d-0fef9814c4fc	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-01	ePtt ye vergi dairesi bazında açılıp kapanması/ePtt alt limitlerin vergi dairesi bazında belirlenebilmesi prod deploy hazırlıkları ve prod deployu			[]	2026-10-28 11:31:37.51993
445c2ef9-80a0-44f7-b904-26e60ff05a8f	1	cmryo5wpz000ggnlvfn48oath	2026-10-01	hareket tablosu aktarım scripti 16 view ile finalize edildi. haciz iptal nedenleri ile 6. ve. 8. aşamaların kullanıcıkodları scripte dahil edildi. hareketTablosuAktarimScript.sql ve evdb_haciz_bildirisi tabloları aktarım scriptleri.sql dokümanları güncellendi.\r\nİstek tablolarında data tipleri, data uzunlukları, constraint fk ve pklar ile inceleme devam ediyor.\r\nMurat'ın gönderdiği sql sorguları, audit tabloları ve test makinesi imza kartı yapılacak olarak beklemede.			[]	2026-10-28 11:31:37.520584
82b93933-df9d-40a1-b7cd-5fed6bc30546	1	cmrynrhe0000wgnwhix3mv84d	2026-10-01	Gelen günlük çağrılarla uğraşıyorum. Ayrıca veri sözlüğü de güncellenecek.			[]	2026-10-28 11:31:37.521396
60f331b5-904e-47e2-8c6c-ff4dad3c6002	1	cmryo7spk0000gnk8tkbauba1	2026-10-01	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n-ANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi) \r\n	analiz , eBelge , eHaciz	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 ,\r\nhttps://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149	[]	2026-10-28 11:31:37.522163
1e2b33ba-7682-4355-9929-080ad942fd8b	1	cmryo3lb0000egnlvmwvz63bt	2026-10-02	nöbetçiyim			[]	2026-10-28 11:31:37.522965
b0bdcb32-0feb-4a7f-8444-8d4f15ec0dd3	1	cmryo3747000dgnlvd0i71bs1	2026-10-02	EVDBYZDSTK-1590 için çalışma devam ediyor		EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.523715
8cade018-50b7-4c59-875d-0fd5e8593594	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-02	jiradan gelenler yanıtlanacak.			[]	2026-10-28 11:31:37.524447
195070cf-66cf-4482-9107-7b08644a4dc3	1	cmryo885d0001gnk8fyv9zhnk	2026-10-02	Adres Günleme ekranında analizdeki değişikliklere uygun şekilde tasarımlar yapılmaya devam ediliyor.	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.52515
832b999f-32a2-4d4f-89fe-62c4497e853f	1	cmryo7spk0000gnk8tkbauba1	2026-10-02	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n\r\n	analiz , eBelge , eHaciz	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 ,\r\n	[]	2026-10-28 11:31:37.525765
1c111c52-2734-4cc1-8b7a-f7606c058836	1	cmryo5wpz000ggnlvfn48oath	2026-10-02	İstek tabloları ve Murat'ın gönderdiği sql sorgularının  incelemesi finalize edilip, Ulaş'a mail gönderilecek.\r\naudit tabloları ve test makinesi imza kartı yapılacak olarak beklemede.			[]	2026-10-28 11:31:37.526415
623fb3f5-a2fc-4cb4-af31-31f93f1d286b	1	cmrynrhe0000wgnwhix3mv84d	2026-10-02	Jira linklerindeki işlerle uğraşıyorum. Tapu evrak kaldırma ve haciz varakası liste ile ilgili işi Engin Bey e sorulacak.		https://jira.gelirler.gov.tr/browse/EVDBS-53119\r\nhttps://jira.gelirler.gov.tr/browse/EVDBS-53156\r\nhttps://jira.gelirler.gov.tr/browse/EVDBS-53159	[]	2026-10-28 11:31:37.527279
006cc491-a85e-4745-90b9-4751996b9087	1	cmryo3747000dgnlvd0i71bs1	2026-10-05	önceki gün ile aynı			[]	2026-10-28 11:31:37.528012
49fdcddf-cd4b-4110-875c-36341503e6b9	1	cmryo885d0001gnk8fyv9zhnk	2026-10-05	Adres Günleme ekranında ekran tasarımları ve servis bağalantıları yapılmaya devem ediliyor.	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.52875
eee0c792-3719-4b24-8ee4-055d92713363	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-05	vergi_dairesi tablsu kalan kayıtların kontrolü güncellenmesi			[]	2026-10-28 11:31:37.529496
8e3c906c-06fb-45f2-8f25-22138a431f06	1	cmryo42ek000fgnlvb4j80hsk	2026-10-05	Cevap tabloları kontrolune devam ediliyor. tutarsızlık sebepleri araştırılıyor. cevap tablosu bazı alanları null yapıldı. cevap tablosunda bazı alanlara bakıldı boş olabiliyormu diye. alt tablolarından hesap tablosu countlarından devam ediyorum.kontoller 69.127 -- postgre arasında. 69.127 prod ile aynı değil.	tasarım,veri tabanı, ehaciz banka	EHACIZBANKA-40\r\nEHACIZBANKA-53\r\nEHACIZBANKA-57	[]	2026-10-28 11:31:37.530205
0beeaf05-3195-454d-a2d3-2832fb92a6a0	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-05	jiradan gelen cagrılar için çalışma yapılacak.			[]	2026-10-28 11:31:37.530918
67f2e323-9ce5-449c-aaba-ba945be6dc9a	1	cmryo5wpz000ggnlvfn48oath	2026-10-05	Hareket tablosu aktarım script bitti. iptal nedenleri bitti ve hareket tablosu view'unda kullanıldı.\r\nAudit tabloları tasarlanacak.\r\nAktarım scritpleri - istek ve cevapta sona gelmiştik ama tekrar silindi. Mevcut test ortamı yetersiz olduğu için unlogged tablo yaratma yoluna gidiliyor. \r\nUnlogged tablolar beklenmeyen bir restartta siliniyor. Ulaş'tan yeni ortam için haber bekleniyor. Yeni ortamda bütün tablolar permanent olacak.\r\nVeri sözlüğü güncellenecek.\r\nBilal'in hazırladığı dokümanlar kontrol edildi.			[]	2026-10-28 11:31:37.531581
54afdb83-12dd-489d-997d-9cf42c04dba0	1	cmrynrhe0000wgnwhix3mv84d	2026-10-05	Linkteki isseularla ve günlük gelen işlerle uğraşıyorum.		https://jira.gelirler.gov.tr/browse/EVDBS-53156\r\nhttps://jira.gelirler.gov.tr/browse/EVDBS-53119	[]	2026-10-28 11:31:37.532219
fd3dd430-17d7-4a5e-9a99-7cbcfa698929	1	cmryo3lb0000egnlvmwvz63bt	2026-10-05	noter haciz kaldır hb bağı eklenmesi			[]	2026-10-28 11:31:37.532994
2d0bf326-8ee1-4e6a-bc35-4e310e36d7ef	1	cmrymq3ol0000gnf71bu5x88i	2026-10-05	Yeni ilan listesi için toplantı yapıldı. 			[]	2026-10-28 11:31:37.533747
cc0c5f2b-8890-4f4e-bd87-19d5e3d438be	1	cmryo7spk0000gnk8tkbauba1	2026-10-05	Havelsanda eğitime katıldım. 			[]	2026-10-28 11:31:37.534509
4a584179-fdda-40bb-9c7f-776db82c9833	1	cmryo885d0001gnk8fyv9zhnk	2026-10-06	Adres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor.	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.535292
310ff2fc-bbbd-4872-ab24-8a70ee5d5628	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-06	vergi_dairesi tablsu kalan kayıtların kontrolü güncellenmesi			[]	2026-10-28 11:31:37.536058
38a34bcc-3620-4b88-a217-93de2cb642c5	1	cmryo3747000dgnlvd0i71bs1	2026-10-06	önceki gün ile aynı			[]	2026-10-28 11:31:37.536782
b030df7a-b8c0-4ab5-9024-fed5c8cbad4e	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-06	epdk vdkodu değişen mükelleflerin update edilecek.			[]	2026-10-28 11:31:37.537447
70616548-f299-41d9-87cd-3f9d8be48c2a	1	cmryo42ek000fgnlvb4j80hsk	2026-10-06	aud tabloları ile ilgili havelsan yapısına uygun tablolarımızı netleştireceğiz. VT değişikliği yapılıyor test başka bir ortama geçiyormuş bağlantı sağladık veri aktarımı bitince kontrollere devam edeceğiz. sybase de olan ama scriptlerle postgres cevap tablolarına taşınmayan kayıtların neden taşınamadığına bakıyoruz bazı tespitlerimiz var ama sebebini bulamadığımız kayıtlarda var. birinci tespitimiz cevap tablosunda history de ama alt tabloları ana tablolarında kalan kayıtlar ama çaprazlama karışmış olabilirmi bilemiyoruz. cevap hesapda 74549 kayıp kaydın 30439 bu şekilde. ama gerisi nerde henüz bulamadık. dha bilgileri tablosuna 392101 kayıp kayıt var. onların bir kısmı hesapda bulduğumuz 30439un detayı ama hepsi değil.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40 \r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53 \r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-56	[]	2026-10-28 11:31:37.53808
a13a1184-cc94-46c4-951f-e76375b8ac52	1	cmryo5wpz000ggnlvfn48oath	2026-10-06	Audit tabloları tasarlanmaya başladı. update işlemi yapılan tablolar listesi çıkarıyoruz. sonra hangilerine audit yapılacak karar verilecek.\r\nUlaş yeni ortamın bilgilerini gönderdi. Bağlantı sağladık. Boş tablolar var kontrol ediyoruz.\r\nDeneme uygulamasının tablolarını buradan sileceğiz.\r\nAkabinde veri sözlüğüne bakılacak. imza kartı değişecek.\r\n			[]	2026-10-28 11:31:37.538815
6a3b3b98-37cc-4349-bb3d-4b90944d66ee	1	cmryni4o40000gnsb0ce8ipf2	2026-10-06	Havelsan takip modülü analizinin kontrolüne devam ediyorum. Bugün nöbetçiyim	havelsan, takip	EVDB-10321\r\nhttps://jira.gelirler.gov.tr/browse/EVDB-10321	[]	2026-10-28 11:31:37.539554
ab42b5f0-0e79-4472-9b1d-90df32ff1ed8	1	cmryo7spk0000gnk8tkbauba1	2026-10-06	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n\r\n	analiz , eBelge ,takip	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 ,\r\n	[]	2026-10-28 11:31:37.540302
af8c0002-3ee8-4662-b515-e18697b38bb1	1	cmryob3i00003gnk8h7vs2q8i	2026-10-06	EVDB-10328 işini prod deploy yaptık. GibIntranete vereceğimiz sp ye tckn null kontrolü ve Müktipitanım da eklendi ama sp sonuç dönmüyor onu çözmeye çalışıyorum			[]	2026-10-28 11:31:37.541161
d8815043-4290-4c74-9e4b-13a5601526eb	1	cmrymq3ol0000gnf71bu5x88i	2026-10-06	EBelge prod deployları yapıldı.\r\nTakip liste hazırlandı. Kontrol için gönderildi. Devam edilecek. 		EVDB-9521, EBELGE-74, EBELGE-85, EBELGE-86	[]	2026-10-28 11:31:37.54189
86ceaffb-d6dd-41db-85c7-1b80b8f16d39	1	cmryni4o40000gnsb0ce8ipf2	2026-10-07	Havelsan takip modülü analizinin kontrolüne devam ediyorum.	havelsan, takip	EVDB-10321	[]	2026-10-28 11:31:37.542602
13b50d20-7661-4951-8da0-38da51e3db07	1	cmrymq3ol0000gnf71bu5x88i	2026-10-07	ColendiBank prod geçiş işlemlerine devam edilecek. \r\nTakip ebelge istatistiği hazılanacak			[]	2026-10-28 11:31:37.543221
87c077cb-005c-4f21-8212-06f5929f6d04	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-07	771 vergi dairesi adres güncellendi, tabloda hiç olmayan 89 tanesi eklenecek ve tablodan kaldırılması gerekenler kaldırılacak			[]	2026-10-28 11:31:37.54393
dd768a15-d85a-479f-8a2a-9b96d906e5ff	1	cmryob3i00003gnk8h7vs2q8i	2026-10-09	Dün sp sonuç döndü. Dwh ın çökmediği zamanlar doğru çalışıyor mu diye testlerine devam edeceğim.			[]	2026-10-28 11:31:37.565603
cbbbc9b4-b96c-4051-8070-ad3055c3c74c	1	cmryo885d0001gnk8fyv9zhnk	2026-10-07	Adres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor.	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.544684
b6bb1951-97c3-47b5-a624-6b8936f4eb22	1	cmryo42ek000fgnlvb4j80hsk	2026-10-07	aud tabloları ile ilgili havelsan yapısına uygun tablolarımızı netleştireceğiz. VT değişikliği yapılıyor test başka bir ortama geçiyormuş bağlantı sağladık veri aktarımı bitince kontrollere devam edeceğiz. sybase de olan ama scriptlerle postgres cevap tablolarına taşınmayan kayıtların neden taşınamadığına bakıyoruz bazı tespitlerimiz var ama sebebini bulamadığımız kayıtlarda var. birinci tespitimiz cevap tablosunda history de ama alt tabloları ana tablolarında kalan kayıtlar ama çaprazlama karışmış olabilirmi bilemiyoruz. cevap hesapda 74549 kayıp kaydın 30439 bu şekilde. ama gerisi nerde henüz bulamadık. dha bilgileri tablosuna 392101 kayıp kayıt var. onların bir kısmı hesapda bulduğumuz 30439un detayı ama hepsi değil.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40 \r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53 \r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-56	[]	2026-10-28 11:31:37.545434
b42947e4-0aeb-4d40-9af4-69f89825db93	1	cmryo7spk0000gnk8tkbauba1	2026-10-07	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n\r\n	analiz, eBelge,takip	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 ,\r\n	[]	2026-10-28 11:31:37.546304
de082363-1c6d-4ea7-8943-7d0e0d2685f8	1	cmryo3747000dgnlvd0i71bs1	2026-10-07	EVDBYZDSTK-1590 için talep edilen servislere devam edilecek		EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.547094
65a2fb90-cefd-4349-9699-d7a6dbb1ed88	1	cmrynrhe0000wgnwhix3mv84d	2026-10-06	Günlük gelen çağrılarla uğraşıldı. Ve bir liste için şubeden cevap bekleniyor.		https://jira.gelirler.gov.tr/browse/EVDBS-53184\r\nhttps://jira.gelirler.gov.tr/browse/EVDBS-53119	[]	2026-10-28 11:31:37.547835
91ecb222-f4b7-4e03-97c7-da088eda8eb5	1	cmrynrhe0000wgnwhix3mv84d	2026-10-07	Toplantı öncesi veri sözlüğüne bakılıyor ve günlük gelen çağrılarla uğraşıyorum.			[]	2026-10-28 11:31:37.548539
9720a06f-16be-45c3-825d-bd944a25a0f4	1	cmryo5wpz000ggnlvfn48oath	2026-10-07	Audit tabloları netleşmeye başladı\r\nUlaş'ın attığı tablolarda bazı row count sorunları var. bazı tablolar iki kere atılmış. bazı viewlar eksik çalıştırılmış. Onlar düzeltilecek.\r\nAkabinde tablo kontrolleri yapılacak.\r\nİmza kartı değiştirildi. Test edilecek.\r\nÇiğdem Hanım'la toplantı yapılacak.\r\n			[]	2026-10-28 11:31:37.549199
01e48d43-3e5f-4b2c-a2ee-010d54e0d7aa	1	cmryob3i00003gnk8h7vs2q8i	2026-10-07	Sp hala sonuç dönmüyor dün de bu gün de liste talepleri geliyor. 			[]	2026-10-28 11:31:37.549854
7b02678f-db2b-41b1-bea2-212e90ed73e0	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-07	jiradan gelenler için çalışma yapılacak.			[]	2026-10-28 11:31:37.550601
e9147749-600e-44be-b5f8-c1e09156b092	1	cmryo3lb0000egnlvmwvz63bt	2026-10-07	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.551363
7dbec378-885b-4fe9-9235-8830f356f2b6	1	cmryo3747000dgnlvd0i71bs1	2026-10-08	önceki gün ile aynı			[]	2026-10-28 11:31:37.552136
57cce0b6-2728-42a6-acbd-31aadc89cd87	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-08	vergi dairesi güncelleme ve eksikleri ekleme tamamlandı, tabloda bulunup evdo partition_info bulunmayanların kontrollü silinmesi sağlanacak			[]	2026-10-28 11:31:37.552919
fcc9e0cc-984a-4101-ae7c-11112d39d3d8	1	cmryob3i00003gnk8h7vs2q8i	2026-10-08	Dwh sürekli kopuyor çağrılara ve sp ye devam edicem.			[]	2026-10-28 11:31:37.553736
207df378-8214-4907-a006-1b3243d89b50	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-08	epdk yer alan eksik teminatı olan mükellefler için  teminat çalışmaları yapılacak.			[]	2026-10-28 11:31:37.554497
314fcb1b-7eeb-4f77-83c1-7fb5b4625b40	1	cmryo885d0001gnk8fyv9zhnk	2026-10-08	Adres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor. 	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.555157
d92fda1d-6c2a-4887-b69e-a5edb4eee418	1	cmryo42ek000fgnlvb4j80hsk	2026-10-08	aud tabloları ile ilgili havelsan yapısına uygun tablolarımızı netleştireceğiz. VT değişikliği yapılıyor test başka bir ortama geçiyormuş bağlantı sağladık veri aktarımı bitince kontrollere devam edeceğiz. sybase de olan ama scriptlerle postgres cevap tablolarına taşınmayan kayıtların neden taşınamadığına bakıyoruz bazı tespitlerimiz var ama sebebini bulamadığımız kayıtlarda var.  yapılan scriptleri jiraya taşıyalım	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-40 \r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-53 \r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-56	[]	2026-10-28 11:31:37.556141
7cf38295-512b-41e9-8f9f-52225ac61389	1	cmryni4o40000gnsb0ce8ipf2	2026-10-08	Havelsan takip modülü analizinin kontrolüne devam ediyorum.	havelsan, takip	EVDB-10321	[]	2026-10-28 11:31:37.55683
3789d748-330e-4ed1-b00e-3b3270a79c2e	1	cmryo5wpz000ggnlvfn48oath	2026-10-08	Jira işleri yapılacak.\r\nTablo kontrolleri devam edecek. Row countlar tekrar bakılacak.\r\nİmza kartı değiştirildi. Test edilecek.\r\nTicaret bakanlığı toplantısına katıldık.\r\nAudit'e eklenecek tablolar belirlenecek.			[]	2026-10-28 11:31:37.557563
23a62f73-6671-4afe-ac5e-679266e91020	1	cmryo7spk0000gnk8tkbauba1	2026-10-08	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n\r\n	analiz , eBelge 	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 ,\r\n	[]	2026-10-28 11:31:37.558276
8cd45314-c363-482a-81fb-80258cc5fa40	1	cmrynrhe0000wgnwhix3mv84d	2026-10-08	Ticaret bakanlığından gelen yetkililerle toplantı yapılacak. Eski Ehaciz uygulamasındaki dökümanlar güncellenecek. Gelen günlük çağrılar çözülecek.		https://jira.gelirler.gov.tr/browse/EHACIZBANKA-58	[]	2026-10-28 11:31:37.559
aabf410c-7755-4341-9402-2a5d9101197e	1	cmrymq3ol0000gnf71bu5x88i	2026-10-08	Ticaret bakanlığı ile toplantı yapılacak. \r\nİlan listesi için toplantı yapılacak. \r\nColendi Bank'ın prod geçiş işlemleri devam edecek. \r\nTest ortamında Tapu haciz üretiminde sorun var. 			[]	2026-10-28 11:31:37.559712
9bc1b614-5db2-489f-8a29-ca29266fe3e9	1	cmryo3lb0000egnlvmwvz63bt	2026-10-08	nöbet			[]	2026-10-28 11:31:37.5604
e006eabf-7dae-45fd-b6c7-1549be8a5610	1	cmryo885d0001gnk8fyv9zhnk	2026-10-09	Belge Görüntüleme hata mesajı düzeltilecek,\r\nAdres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor. 	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.561025
67bfb8eb-3bbd-4b10-9ca3-e3f7f26d47e8	1	cmryo7spk0000gnk8tkbauba1	2026-10-09	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n\r\n	analiz, eBelge,takip	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 ,\r\n	[]	2026-10-28 11:31:37.561664
f41c8327-3ce9-410c-82b2-8cb607c51519	1	cmryo3747000dgnlvd0i71bs1	2026-10-09	önceki gün ile aynı			[]	2026-10-28 11:31:37.562382
6b8a39a3-a49d-4b7d-b65d-84ea9778d214	1	cmryni4o40000gnsb0ce8ipf2	2026-10-09	Havelsan takip modülü analizinin kontrolüne devam ediyorum.	havelsan, takip	EVDB-10321	[]	2026-10-28 11:31:37.563182
199c0b34-364b-479c-ab46-832f7b18c4b8	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-09	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden yazılması			[]	2026-10-28 11:31:37.563929
c21f5aa4-9740-4197-ad58-c3c8ab95f410	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-09	jiradan gelenler ile ilgilenilecek.			[]	2026-10-28 11:31:37.564658
f556d511-39d7-4fe2-8e79-e77d302e1c07	1	cmryo5wpz000ggnlvfn48oath	2026-10-09	Bilal'e toplantı yapıldı. Öğleden sonra da devam edilecek.\r\nVt göçü ile ilgili jira işleri açıldı ve ilgili dokümanlar iliştiriliyor.\r\nİstek tabloları aktarımda row count sorunları çözüldü. kolon adları, dataların eski yeni ile uyumlu olması kontrol ediliyor.\r\nİmza kartı testi ve Audit'e tabloları beklemede.			[]	2026-10-28 11:31:37.56646
dfe9e7db-777e-4770-8594-29c277917c1d	1	cmryo42ek000fgnlvb4j80hsk	2026-10-09	Bilal ile toplantı var. Vt countları alınıyor yeni yerde. bazıları uzun sürüyor. paket islemde yani paket_cevap da sorun yok. diğerlerine bakacağız. paket_cevap_aud olcak kesin diğerlerinde olmalımı ona bakacaz. havelsan aud tabllarını 2ye bölmüş bu şekilde kullancaz bizde onlardan ornek alcaz. kullanılan sql leri ve scriptleri confluenceye atıyoruz jirayada linkini verdik.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-64\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\n	[]	2026-10-28 11:31:37.56722
b9c5b738-7eaf-420b-b2f7-37450cdb82ad	1	cmrynrhe0000wgnwhix3mv84d	2026-10-09	Ehacizin işleyişi ile ilgili toplantıya katıldım. Gelen liste işini çözüyorum. Gündelik gelen işleri çözüyorum.  		https://jira.gelirler.gov.tr/browse/EVDBS-53313	[]	2026-10-28 11:31:37.567925
1b2f3192-fbf2-454b-b5b9-1e6aa642bab1	1	cmryo3747000dgnlvd0i71bs1	2026-10-12	EVDBYZDSTK-1590 servislerine devam ediliyor.		https://jira.gelirler.gov.tr/browse/EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.56867
3c426e8b-1b31-4a70-913a-141066e84c81	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-12	Tebliğ zarfı yazdırma sayfasının servislerinin yeniden yazılması			[]	2026-10-28 11:31:37.569598
8c12e3c6-c839-40c3-bf33-9a27a5c5d01b	1	cmryo42ek000fgnlvb4j80hsk	2026-10-12	69.127 den count lar alındı. postgrede countlarla karşılaştırıldı. sql ler confluenceye atıldı. jira işine işleniyor. cevabı histoyde kendisi ana tabloda kalan kayıtlar için ayrıca scriptler oluşturuluyor. yenipostgre ye bazıları aktarılmadı onlarında aktarılmasını isteyeceğim. ayrıca maaş hiç aktarılmamış ama iyi olmuş eksiği varmış zaten. hala eksik kayıtlar var dha da mevcut sciptlerin taşınması sonrasında onada bakacağım. stg tablolarına unique index istesek çok iyi olacak tekrarlı veri atılmasını engellemek için.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.57043
bd729a91-1907-4c02-abf6-7bf14af45e84	1	cmryo885d0001gnk8fyv9zhnk	2026-10-12	Adres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor. 		https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.571155
655d8cb7-3d78-40ab-9024-f7f1df7a8715	1	cmrymq3ol0000gnf71bu5x88i	2026-10-12	CSVTD-351276 - EHaciz gitmeyen paketlerin gönderilmesi. \r\nColendi Bank'ın prod geçiş işlemleri devam edecek. \r\n			[]	2026-10-28 11:31:37.571946
a740667e-1b7a-4c90-ada7-368c8321d560	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-12	epdk mükellefleri için vdkodu güncellemesi yapılacak.			[]	2026-10-28 11:31:37.572755
a18289c0-c372-40e8-8cef-bee0d8fc4408	1	cmryo7spk0000gnk8tkbauba1	2026-10-12	ANALIZEVDB-1396 : "Mevcut Adresi Göster" seçeneğinin e-Belge Akış ekranına da eklenmesi\r\nEBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n\r\n	analiz, eBelge,takip	https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1396 ,https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 \r\n	[]	2026-10-28 11:31:37.573428
a56aedb2-18e1-4064-aa0d-7ddcce510a5e	1	cmryni4o40000gnsb0ce8ipf2	2026-10-12	Takip modülü sicil servisleri belirlenen formata göre düzenliyorum. Ayrıca bugün nöbetçiyim.	sicil, takip	EVDB-10416	[]	2026-10-28 11:31:37.574072
e098b226-bb06-4b6f-acaf-2578f8e6a375	1	cmrynrhe0000wgnwhix3mv84d	2026-10-12	Liste işiyle uğraşıyorum ve gelen gündelik çağrıları çözüyorum.		https://jira.gelirler.gov.tr/browse/EVDBS-53313	[]	2026-10-28 11:31:37.574865
ab604105-d493-444b-912c-8a9c68031712	1	cmryob3i00003gnk8h7vs2q8i	2026-10-12	GibIntranete vereceğimiz sp de yaptığım testlerinde hatalar çıkıyor onları çözmeye çalışıyorum.			[]	2026-10-28 11:31:37.575693
dfb3863a-ec88-49d7-99b7-548c9398f35b	1	cmryo3lb0000egnlvmwvz63bt	2026-10-12	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.576663
7c427d4b-a6a5-4757-b37f-39299c546218	1	cmryo3747000dgnlvd0i71bs1	2026-10-13	EVDBYZDSTK-1590 kaldırma dilekçesi için borc kontrol servisi oluşturulacak		EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.577483
45ce01ae-29f1-46b4-9e22-ebba8e157bbf	1	cmryo885d0001gnk8fyv9zhnk	2026-10-13	Adres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor. 	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.578167
86be0ad7-045d-4de0-b7a8-f2c53d622fc9	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-13	adres günleme servisleri			[]	2026-10-28 11:31:37.578925
0382f65b-ab1d-4377-9563-6d299c9cd843	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-13	gelen isteklerle çalışılacak.			[]	2026-10-28 11:31:37.579624
e564182d-a2fc-44f4-bcfe-5f7b3580feb7	1	cmryo42ek000fgnlvb4j80hsk	2026-10-13	vt göçü script kontrollerine devam ediliyor. haciz_cevap_history de tekrarlı unique bozan kayıtlar tespit edildi. bunlara ne yapılabilir bakılıyor. dha da hala tespit edemediğimiz kayıp kayıtlar var. 30418 tanesini bulabildik şimdilik. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.580323
89426a4e-e7f3-43d8-8de0-649b3ca151f1	1	cmrymq3ol0000gnf71bu5x88i	2026-10-13	Colendi Bank'ın prod geçiş işlemleri devam edecek. \r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ		EVDBS-21034	[]	2026-10-28 11:31:37.581066
a3aedc1f-87fc-4f75-8d36-200be9c4d2fb	1	cmryo7spk0000gnk8tkbauba1	2026-10-13	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n\r\n	analiz, eBelge,takip	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 ,\r\n	[]	2026-10-28 11:31:37.581816
910277bf-12c5-430f-ad37-506356cf6c8f	1	cmryob3i00003gnk8h7vs2q8i	2026-10-13	Sp sonucunda bazı vergi kodlarının karşılığında tcknler gelmiyordu onun için Engin abi dün çözüm önerdi o çözümü yaptığımda hiç kayıt dönmüyor onu çözmeye çalışıyorum. Dwh ın çalışmadığı zamanlar da EVDB-10413 işine başladım.		EVDB-10413	[]	2026-10-28 11:31:37.582653
7dcf8917-3354-4beb-82b8-672ced00ae28	1	cmryni4o40000gnsb0ce8ipf2	2026-10-13	Takip modülü sicil servisleri belirlenen formata göre düzenliyorum. 	sicil, takip	EVDB-10416	[]	2026-10-28 11:31:37.583466
7b2396fc-4ccb-49c4-8262-f73370d94358	1	cmrynrhe0000wgnwhix3mv84d	2026-10-13	Eski Ehaciz banka projesindeki confluence tarafının dökümanlarıı doldurmaya devam ediyorum.		https://jira.gelirler.gov.tr/browse/EHACIZBANKA-58	[]	2026-10-28 11:31:37.584203
af4fde14-b58b-4310-88ed-4b0a0331f011	1	cmryo3lb0000egnlvmwvz63bt	2026-10-13	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.584963
5b499205-5b65-41c5-a200-3954ff659d21	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-14	adres günleme servisleri			[]	2026-10-28 11:31:37.585678
c98c0274-b9d0-478b-ba22-9286da6ac3da	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-16	gelen istekler yanıtlanacak.			[]	2026-10-28 11:31:37.605303
61924eae-51f3-4f48-8345-8b657d80db8e	1	cmryo42ek000fgnlvb4j80hsk	2026-10-14	Haciz Cevap History de paketid vdkod hbno bankakodu alanı ile aynı kayıtlar çıktı. bu kayıtlar mükerrer ve hatalı olmalı. kaç kayıt olduğunu bulmaya çalışıyoruz fakat tablo 1.5 milyar tekrarlı kayıt kontrolu 69.127de gelmedi. prod posgtrede 10 saattir çalışıyo ordanda sonuç gelmedi. vt ekibine ileteceğiz olmadı. tekrarlı kayıtlar nedeni ile ne yapacağımıza karar vereceğiz kaç kayıt olduğunu bulabilrsek.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.586377
fad8caff-ac8b-4b45-bc03-d15b5f53fd2e	1	cmryob3i00003gnk8h7vs2q8i	2026-10-14	EVDB-10413 e devam edeceğim sp konusunda Engin abiye soracaklarım var.			[]	2026-10-28 11:31:37.587241
b21a35cc-8a9d-4654-b60a-56e25e74003a	1	cmrymq3ol0000gnf71bu5x88i	2026-10-14	TAPUARAC_SONUC_GOSTER sp performans düzeltmesi.\r\nTAPU_YEVMIYEDEN_HACIZ_YUKLE sp performans düzeltmesi.\r\nTAKIP_GERI_AL_KONTROL_SP sp düzeltmesi.\r\nColendi Bank'ın prod geçiş işlemleri devam edecek. \r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n		EVDBS-21034 , CSVTD-351734,  CSVTD-351699, CSVTD-351748	[]	2026-10-28 11:31:37.588027
3e7afc95-a52d-4673-a1a5-620222e98a8b	1	cmryo3747000dgnlvd0i71bs1	2026-10-14	EVDBYZDSTK-1590 banka için olan servis tanımları tamamlandı. Engin abi ile bakılıp test edilecek		EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.588771
9ea797e7-003a-48a2-813c-55e6a53d57ea	1	cmryo885d0001gnk8fyv9zhnk	2026-10-14	Adres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor. 	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.589628
c5e4c7ed-9d56-46c0-988a-318da35c56fc	1	cmryo7spk0000gnk8tkbauba1	2026-10-14	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n-TESTEVDB-3646 : Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi testi\r\n\r\n	analiz, eBelge,takip.noter,test	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 , https://jira.gelirler.gov.tr/browse/TESTEVDB-3646\r\n	[]	2026-10-28 11:31:37.590388
04b9e693-280c-4826-9068-a8897c8036d2	1	cmryo5wpz000ggnlvfn48oath	2026-10-14	Bilal'e soap istekleri anlatıldı. Bilal usecase'leri dokümante edecek.\r\nVt göçü ile ilgili jira işlerine gereken linkler eklendi.\r\nİmza kart test edildi. Deneme istek paketi atıldı.\r\nİstek tabloları aktarımda data tipleri ve uzunlukları kontrol ediliyor.\r\nAudit'e tabloları beklemede.			[]	2026-10-28 11:31:37.591164
ebf3ef4c-addd-44c2-8ff9-5f8512839910	1	cmryo3lb0000egnlvmwvz63bt	2026-10-14	Nöbet			[]	2026-10-28 11:31:37.591814
81e09beb-0b30-4b83-8e41-65dec7f05e01	1	cmrynrhe0000wgnwhix3mv84d	2026-10-14	Dün E-haciz banka tarafındaki eski dökümanları düzenlerken veri sözlüğünde bazı eksiklikler ve yanlışların düzeltilmesi. günlük çağrıların çözülmesi.			[]	2026-10-28 11:31:37.592478
4e87c779-6354-490a-89b2-2e1975a95dab	1	cmryo3747000dgnlvd0i71bs1	2026-10-15	önceki gün ile aynı			[]	2026-10-28 11:31:37.593206
ccf6f7d5-8fad-41e1-a8c2-389c746491b5	1	cmryni4o40000gnsb0ce8ipf2	2026-10-15	Takip modülü sicil servisleri belirlenen formata göre düzenliyorum. 	sicil, takip	EVDB-10416	[]	2026-10-28 11:31:37.593986
611095e5-ba53-4c39-a76d-f432e0ebaefb	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-15	adresoid olmayan yazdırılan belgelerin ele alınması			[]	2026-10-28 11:31:37.594783
f80f8eae-abed-4738-9895-d3e9292a81d4	1	cmryo42ek000fgnlvb4j80hsk	2026-10-15	HACIZ_CEVAP tablosunda unique index alanı var yeni tabloya yani cevap tablosuna taşıyamıyoruz. çünkü history de tekrarlı kayıtlar var. ayrıca hem ana tabloda hemde historyde olan kayıtlar var. cevap_stg tablosunda hem iptal kaydı hem aktif kaydı olan kayıtlar oluşmuş. bu durumda 13569 kayıt var. HACIZ_CEVAP için 2 durum var. 1. hem ana tabloda hemde historyde olan kayıtlar. 2. history tablosunda paketid vdkodu hbno bankakodu alanı ile aynı ama oid farklı zamanı farklı kayıtlar var. dha bilgilerinde olup ana tablosu kayıp kayıtlara bakacağım. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.595564
efd1f586-8a17-4d17-9e4e-b103d88ca1a0	1	cmryo885d0001gnk8fyv9zhnk	2026-10-15	Adres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor. 	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.596228
bfce2874-0cf9-45c4-97a5-a0a56380822a	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-15	gelen istekler yanıtlanacak.			[]	2026-10-28 11:31:37.596924
89d3402e-9e14-445c-8a8a-72d91541b5f8	1	cmryo5wpz000ggnlvfn48oath	2026-10-15	\r\nİstek tabloları aktarımda kolon adları, data tipleri, data uzunlukları, row count ve türkçe karakter kontrolü yapıldı. Data tipleri ve uzunlukları ile ilgili durumlar Ulaş'a iletilmek üzere not alındı.\r\nChild ve parent tabloları data uyumu, sybase - postgres data uyumu ile devam edilecek.\r\nCevap tablolarındaki unique index sorununa bakılacak.\r\nİstek ve cevap tabloları ile ilgili Auditlerin belirlenmesi beklemede.			[]	2026-10-28 11:31:37.59768
f1e5f605-c413-442e-8068-4c4f8541f8af	1	cmrynrhe0000wgnwhix3mv84d	2026-10-15	Dün E-haciz banka tarafındaki eski dökümanları düzenlerken veri sözlüğünde bazı eksiklikler ve yanlışların düzeltilmesi. günlük çağrıların çözülmesi.			[]	2026-10-28 11:31:37.598401
729c546b-d7a5-45c7-b259-5aea6a78cc25	1	cmryo3lb0000egnlvmwvz63bt	2026-10-15	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.599145
ce544778-e84f-4ecc-a275-d757ab5f1f82	1	cmryob3i00003gnk8h7vs2q8i	2026-10-15	Liste istenildi onunla uğraşacağım ve EVDB-10413 işinde jrxml de bir hata alıyorum onunla ilgileneceğim			[]	2026-10-28 11:31:37.599877
a89ab2bf-b32f-42d7-85ca-5fb44b9207c5	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-16	adresoid olmayan yazdırılan belgelerin ele alınması			[]	2026-10-28 11:31:37.600683
26013069-ea26-41ff-bf10-0f918a566574	1	cmryo3747000dgnlvd0i71bs1	2026-10-16	EVDBYZDSTK-1590 oluşturulan servislerin test edilebilmesi için DAL tanımları yapılıyor. vint_muk_ehaciz_bul_banka servisi düzeltilecek		EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.601449
d707b539-b1c5-48ed-9742-e33df1bf497f	1	cmrymq3ol0000gnf71bu5x88i	2026-10-16	Colendi Bank'ın prod geçiş işlemleri devam edecek. \r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ		EVDBS-21034	[]	2026-10-28 11:31:37.602149
0faab1ab-47f0-49f3-a4e5-21beddb0ab15	1	cmryo885d0001gnk8fyv9zhnk	2026-10-16	Adres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor. 	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.602926
83dc7f1c-bf35-4d84-9fef-430655259f5b	1	cmryni4o40000gnsb0ce8ipf2	2026-10-16	Takip modülü ve haciz modülü sicil servisleri belirlenen formata göre düzenliyorum. 		EVDB-10416\r\nEVDB-10426\r\nEVDB-10418	[]	2026-10-28 11:31:37.60386
415ad1a2-4a9d-4713-84cb-84fae651e2a3	1	cmryo7spk0000gnk8tkbauba1	2026-10-16	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n-TESTEVDB-3646 : Noter e-Haciz Bildirisi Kaldırma ekranına \r\n -ANALIZEVDB-1321 : E-HACİZ BANKA-HACİZ BİLDİRİLERİNİN BANKAYA TEBLİĞ ZAMANI analizi	analiz, eBelge,takip,test,ehaciz	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 , https://jira.gelirler.gov.tr/browse/TESTEVDB-3646 , https://jira.gelirler.gov.tr/browse/ANALIZEVDB-1321\r\n	[]	2026-10-28 11:31:37.604502
462e89c3-e055-4956-8e49-d5c69cf1ebb4	1	cmryo5wpz000ggnlvfn48oath	2026-10-16	Child tabloda olup parent tabloda olmayan kayıtlar ile bütün aktarılamayan ve hatalı kayıtlar başka bir tablo ile postgres'e aktarılacak şekilde çalışmalara devam ediliyor.\r\nHACIZ_ISTEK_BANKA'da olup HACIZ_ISTEK'te olmayan 192 bin kayıt bulundu. HACIZ_ISTEK_HISTORY - HACIZ_ISTEK_BANKA_HISTORY ile devam ediliyor.\r\nsybase - postgres data uyumunu da eş zamanlı bakılıyor.\r\nCevap tablolarındaki unique index sorununa bakılacak.\r\nİstek ve cevap tabloları ile ilgili Auditlerin belirlenmesi beklemede.			[]	2026-10-28 11:31:37.606083
1390b4fc-e230-41a1-8f31-98034254a8b3	1	cmryo3lb0000egnlvmwvz63bt	2026-10-16	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.606812
700d26e8-9731-4978-8e4d-77f08f1d08d5	1	cmrynrhe0000wgnwhix3mv84d	2026-10-16	Dün E-haciz banka tarafındaki eski dökümanları düzenlendi. veri sözlüğünde bazı eksiklikler düzeltildi. günlük çağrıların çözülmesi.			[]	2026-10-28 11:31:37.607608
512a81b2-6abd-494c-8db9-4eb1fb049e06	1	cmryob3i00003gnk8h7vs2q8i	2026-10-16	EBELGE-91 işi için bir ön araştırma yapılacak. EVDB-10413 deki hataya devam edilecek.			[]	2026-10-28 11:31:37.608372
f6308293-c537-415c-8d58-c10cef472f9f	1	cmryo3747000dgnlvd0i71bs1	2026-10-19	EVDBYZDSTK-1590 vint_muk_ehaciz_bul_banka servisi düzeltildi. 		EVDBYZDSTK-1590	[]	2026-10-28 11:31:37.609206
b7e861d5-81c7-4339-81b3-21d6314da0d0	1	cmrymq3ol0000gnf71bu5x88i	2026-10-19	EVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\nEVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\n		EVDBS-21034, EVDBS-23476 	[]	2026-10-28 11:31:37.609865
e91d7696-8be8-45c4-afb4-9332a4b3653d	1	cmryo885d0001gnk8fyv9zhnk	2026-10-19	Adres Günleme ekranında ekran tasarımları ve servis bağlantıları yapılmaya devam ediliyor. 	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.611084
d355b5ff-9b86-4e42-9a68-aefded2737df	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-19	adresoid olmayan yazdırılan belgelerin ele alınması			[]	2026-10-28 11:31:37.612024
4f877156-1f81-44d2-8a0f-2b6429701ad0	1	cmryo42ek000fgnlvb4j80hsk	2026-10-19	HACIZ_CEVAP tablosunda unique index alanı var yeni tabloya yani cevap tablosuna taşıyamıyoruz. çünkü history de tekrarlı kayıtlar var. ayrıca hem ana tabloda hemde historyde olan kayıtlar var. cevap_stg tablosunda hem iptal kaydı hem aktif kaydı olan kayıtlar oluşmuş. bu durumda 13569 kayıt var. HACIZ_CEVAP için 2 durum var. 1. hem ana tabloda hemde historyde olan kayıtlar. 2. history tablosunda paketid vdkodu hbno bankakodu alanı ile aynı ama oid farklı zamanı farklı kayıtlar var. dha bilgilerinde olup ana tablosu kayıp kayıtlara bakacağım. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.612929
cd84b1e2-00f9-4308-92f9-59ba9bebeb1d	1	cmryob3i00003gnk8h7vs2q8i	2026-10-19	EVDB-10413 da JasperReports ile  Java sürümü uyumsuz oldu sanırım jasper raporu derlenmiyor onu çözmeye çalışıyorum.		EVDB-10413	[]	2026-10-28 11:31:37.613785
7d9e7b0f-e607-4353-9e93-6a2bbeab8d38	1	cmryo5wpz000ggnlvfn48oath	2026-10-19	Child tabloda olup parent tabloda olmayan kayıtlar için Ulaş ile görüşüldü başka tabloya aktrımlarda bcp için yardımcı olacaklar.\r\nhbno, vd_kod gibi ikili unique indexte alt tabloya bölme çözümünü önerdi Ulaş Engin abi ile konuşulacak. Uygun bulunursa tablo listesi paylaşılacak.\r\nbütün sybase veritabanın postgres'e yedek olarak aktarılması konusunda şu anda gerek yok. Orayı uzun süre silmeyiz dedi.\r\nistek tabloları ile ilgili bulunan hatalar ( alan uzunlukları ve veri tipleri) paylaşıldı düzeltecek.\r\nsybase - postgres constraintler kontrol ediliyor.\r\nİstek ve cevap tabloları ile ilgili Auditlerin belirlenmesi beklemede.			[]	2026-10-28 11:31:37.614576
70285ad5-8d24-4d3e-87f9-12f92bce53b6	1	cmrynrhe0000wgnwhix3mv84d	2026-10-19	EHaciz projesindeki toplantı notları ve alınan kararlar sekmenti güncellenicek.			[]	2026-10-28 11:31:37.615247
8046b688-201a-4433-9ba1-4f92b9ed93fc	1	cmryo3lb0000egnlvmwvz63bt	2026-10-19	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.615966
dca5868e-a333-4857-8771-4cd4da372026	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-19	gelen istekler yanıtlanacak.			[]	2026-10-28 11:31:37.616576
887daa4b-1ff6-45ca-98f8-1e463d08d5f1	1	cmryni4o40000gnsb0ce8ipf2	2026-10-19	Kovuşturma projeleri sicil servisleri belirlenen formata göre düzenliyorum. 10:00 - 11.00 arası toplantıya katıldım.		EVDB-10426\r\nEVDB-10425\r\nEVDB-10424\r\nEVDB-10418\r\nEVDB-10423\r\nEVDB-10419	[]	2026-10-28 11:31:37.617186
b51e8342-63b6-4927-aea3-572f09e89fe6	1	cmryo42ek000fgnlvb4j80hsk	2026-10-20	E haciz banka veri tabanı göçü çalışması devam ediyor. en son 69.127 ile yeni ortamı karşılaştırmaya devam ediyoruz. dha bilgileri ile cevap_dha_Stg arasında 330bin kayıt farkı var ama nedenini bulamadık. hatalı kayıt olduğuna kanaat getirirsek sorun yok yoksa o kayıtlarıda almalıyız. paket_cevap tablosunda iptal edilip edilmediğine dair bir bilgi yok bu bilgi olmalımı? paket islem silinen tablosu paket islem tablosundan çok daha az kolonlu. ilerde bir paket silindiğinde bu bilgiler burayamı alınacak yoksa daha onceki kayıtları tutan bir tablo olarakmı kalacak. nullable olarak eksik kolonları buraya ekleyebiliriz. audlara daha bakamadık. paket id si paket islem silinende çıkan haciz_cevap_history kayıtlar var. bu kayıtlar aslında ordanda silinmesi gerekiyormuş. o nedenle onlarla ilgili çalışma yapmayacağız.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.617893
2aaa0dbb-7cb6-4c48-91e1-c51983a0546f	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-20	adres günleme servisleri			[]	2026-10-28 11:31:37.618754
d0332611-c1cd-4599-ba15-33fd9eae56a7	1	cmryo885d0001gnk8fyv9zhnk	2026-10-20	Adres Günleme sayfası için ekran tasarımları ve servis bağlantıları ile son analiz değişiklikleri inceleniyor. \r\n	eBelge	jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.619527
ea4bb413-2d3a-4764-ab26-7ed755061a81	1	cmrymq3ol0000gnf71bu5x88i	2026-10-20	CSVTD-352607 - EHaciz gitmeyen paketlerin gönderilmesi.\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\nEVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\n		CSVTD-352607\r\nEVDBS-21034, EVDBS-23476 	[]	2026-10-28 11:31:37.620257
ec1e67b8-9336-4d5a-b8d3-c6a94100634a	1	cmryo3747000dgnlvd0i71bs1	2026-10-20	önceki gün ile aynı			[]	2026-10-28 11:31:37.620986
123a7fc9-42e7-45ad-888a-4996a1f969b1	1	cmryo885d0001gnk8fyv9zhnk	2026-10-23	Adres Günleme sayfası için ekran tasarımları ve servis bağlantıları ile son analiz değişiklikleri inceleniyor. \r\n		jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.642626
9aa32f3d-ab7e-48a5-8092-20bc03f684dc	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-23	adres günleme tablo servisinin son testi ve test ortamına deploy işlemleri			[]	2026-10-28 11:31:37.643586
559d5ec1-04de-438a-a32c-b6285d1a6571	1	cmryo7spk0000gnk8tkbauba1	2026-10-23	-EBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\n	analiz, eBelge,takip	https://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 \r\n	[]	2026-10-28 11:31:37.644431
58866e1d-c93c-4d34-a6d8-97b0a88b874b	1	cmryo5wpz000ggnlvfn48oath	2026-10-20	istek tabloları kontrol edildi. major bir sorun bulunmuyor. Bulunan minör sorunlar vt ekibine mail atıldı. aşamalı olarak stg-> nihai tablo geçişine Ulaş tarafından başlanabilir.\r\nişlem akış stg tabloları aktarımı için vt ekibine jira işi açıldı.\r\nÖncesinde ref tabloları ve evdb_haciz_bildirisi tablosu beslenmesi yapılması gerekiyor bunlar için de iş açıldı.\r\nChild tabloda olup parent tabloda olmayan kayıtlar zaten bozuk ve aktarılıyor oldukları için ayrıca bir tabloda tutmaya gerek olmadığı kararı alındı.\r\nbütün sybase veritabanın postgres'e yedek olarak aktarılması konusunda Vt ekibi şu anda gerek yok gerek olması durumunda yapılabilir olarak yaklaştı.\r\nvd_kod, hbno unique indexini bozan HACIZ_ISTEK_HISTORY kaynaklı kayıtlar için Engin şube ile görüşecek. Sonrasında aksiyon alacağız. obj_version alanına göre alt tablo yapmak soğuk vt anlayışımızı bozduğu için uygun bulunmadı.\r\nupdate alan tablolar çıkarılarak, istek-cevap tabloları için audit tabloları netleşecek.			[]	2026-10-28 11:31:37.621657
74ed9147-eb15-47bb-ab29-9f3c3a2cc1f0	1	cmryni4o40000gnsb0ce8ipf2	2026-10-20	Kovuşturma projeleri sicil servisleri belirlenen formata göre düzenlemeye devam ediyorum. Yeni Sicil Servislerinin Kullanılan Servislerle Uygunluğunun Kontrolünü yapacağım.		EVDB-10420\r\nEVDB-10421\r\nEVDB-10422\r\nEBELGE-89\r\nEVDB-10451	[]	2026-10-28 11:31:37.62241
2f25b1e6-3760-4d56-8e3a-47a88e37f3ad	1	cmryo7spk0000gnk8tkbauba1	2026-10-20	TESTEVDB-3646 : Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi testi\r\nTESTEVDB-3686 : Banka ve Araçlara Uygulanan e-Haciz Bilgileri Servis Talebi testi	test , eBelge , eHaciz , noter , banka	https://jira.gelirler.gov.tr/browse/TESTEVDB-3646?filter=15394,\r\nhttps://jira.gelirler.gov.tr/browse/TESTEVDB-3686	[]	2026-10-28 11:31:37.623187
8e418c93-af60-4b69-9d1b-0777a0bf9733	1	cmryob3i00003gnk8h7vs2q8i	2026-10-20	Dün EVDB-10413 işini tamamladım Engin abi teste deployunu yaptı. Bu gün Feride Hanıma haber verceğim. Dün Haktan abi EBELGE-90 işini tamamlamış. Ben de EBELGE-91 e başlayacağım. Sp hakkında Engin abi ile konuşacaklarım var konuşamadım.			[]	2026-10-28 11:31:37.624154
76afeb24-8152-42fc-bf3a-b7f1dfbb10e4	1	cmryo3lb0000egnlvmwvz63bt	2026-10-20	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.624855
9873260a-9ce9-4636-bee2-0c25c87fccbd	1	cmrynrhe0000wgnwhix3mv84d	2026-10-20	EHaciz projesindeki toplantı notları ve alınan kararlar sekmenti güncellenicek.			[]	2026-10-28 11:31:37.625813
1a1f4375-c043-42ce-ac9e-97b6dd466d0a	1	cmryo3747000dgnlvd0i71bs1	2026-10-21	EVDB-10449 işine başladım		EVDB-10449	[]	2026-10-28 11:31:37.626712
4c5c5f5a-c217-4cbf-96e4-ec08752842d7	1	cmryni4o40000gnsb0ce8ipf2	2026-10-21	Yeni Sicil Servislerinin Kullanılan Servislerle Uygunluğunun Kontrolünü yapıyorum.		EVDB-10451	[]	2026-10-28 11:31:37.627417
1c758178-7989-4180-b946-545ee6a58622	1	cmryo885d0001gnk8fyv9zhnk	2026-10-21	Adres Günleme sayfası için ekran tasarımları ve servis bağlantıları ile son analiz değişiklikleri inceleniyor. \r\n		jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.62829
366f5bf1-0eac-4dbe-8f11-1ed250e7021e	1	cmryob3i00003gnk8h7vs2q8i	2026-10-21	EBELGE-91 işini bu gün bitirip teste atmayı planlıyorum.			[]	2026-10-28 11:31:37.628957
65cce82c-6b24-457b-abcf-24074fbb9354	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-21	adres günleme servisleri			[]	2026-10-28 11:31:37.629654
6e1433ac-1b95-46f7-81d7-3aa0d163c5bb	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-21	gelen istekler yanıtlanacak.			[]	2026-10-28 11:31:37.630435
cf0e5af9-2420-40a0-9099-874b1bb5311b	1	cmryo5wpz000ggnlvfn48oath	2026-10-21	update alan tablolar çıkarıldı. audit tabloları netleşti. scripti yazılacak.\r\npaket_cevap_silinen netleşecek.\r\ncevap tabloları eksik kaytılar netleşecek.\r\n2 haftalık toplantı yapılacak.			[]	2026-10-28 11:31:37.631187
9c72e192-17f3-49e8-bac2-9106898c62be	1	cmrynrhe0000wgnwhix3mv84d	2026-10-21	Ehaciz toplantısına katılım sağlanacak. Günlük çağrılar çözülüyor.			[]	2026-10-28 11:31:37.631928
f4a2cea5-6410-49f9-8db6-6cd3de3d00a2	1	cmryo3lb0000egnlvmwvz63bt	2026-10-21	nöbet			[]	2026-10-28 11:31:37.632808
252622ee-8853-48de-8c1c-37e0c704ee3e	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-22	adres günleme servisleri			[]	2026-10-28 11:31:37.633584
0fcadcb2-2a6c-41e1-be64-6520b13ce207	1	cmryo3747000dgnlvd0i71bs1	2026-10-22	ireport açılmama conf ayarı yapıldı.EVDB-10449 işine devam ediliyor		EVDB-10449	[]	2026-10-28 11:31:37.634508
e7300a34-fbf1-4fb9-987a-b2ec30548467	1	cmryo885d0001gnk8fyv9zhnk	2026-10-22	Adres Günleme sayfası için ekran tasarımları ve servis bağlantıları ile son analiz değişiklikleri inceleniyor. \r\n		jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.635192
397263bb-0f3a-4caf-926a-6ad7372ba3ab	1	cmrymq3ol0000gnf71bu5x88i	2026-10-22	EVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n		EVDBS-21034, EVDBS-23476 	[]	2026-10-28 11:31:37.635879
a9b015d1-458a-4d45-96f3-0f5e48f8460f	1	cmryo7spk0000gnk8tkbauba1	2026-10-22	TESTEVDB-3646 : Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi testi\r\nTESTEVDB-3686 : Banka ve Araçlara Uygulanan e-Haciz Bilgileri Servis Talebi testi\r\nEBLGANALIZ-3 : e-Belge/Adres Değişikliği ve Tebliğ Şekli Günleme Ekranları analizi\r\nANALIZEVDB-1149: E-Haciz Uygulamasının Yenilenmesi analizi (Figma çiziminin güncellenmesi) \r\n	analiz, eBelge,takip,test,ehaciz	https://jira.gelirler.gov.tr/browse/TESTEVDB-3646?filter=15394,\r\nhttps://jira.gelirler.gov.tr/browse/TESTEVDB-3686\r\nhttps://jira.gelirler.gov.tr/browse/EBLGANALIZ-3 ,\r\nhttps://jira.gelirler.gov.tr/browse/ANALIZEVDB-1149	[]	2026-10-28 11:31:37.63678
672c3020-2628-4d5a-bf3d-f598827a926a	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-22	gelen istekler yanıtlanacak.			[]	2026-10-28 11:31:37.637893
e3ee23eb-6762-49c4-9f76-06c2ca927b6a	1	cmryo42ek000fgnlvb4j80hsk	2026-10-22	paket_cevap_silinen tablosuna neler eklenebilir onlara bakıcam. vt ekibinden dönüş bekliyorum. bazı scriptler geçmemişti onları kontrol ederim. ref lerde yok daha. aud lar bekliyor. sıra gelirse onuda hazırlayıp create edecez. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.638679
3acb56a7-1afb-4f40-8250-25186a3f3fd8	1	cmryni4o40000gnsb0ce8ipf2	2026-10-22	Yeni Sicil Servislerinin Kullanılan Servislerle Uygunluğunun Kontrolünü yapıyorum.		EVDB-10451	[]	2026-10-28 11:31:37.639562
ab227b77-2c5a-4803-ab0a-4577734cf06f	1	cmryob3i00003gnk8h7vs2q8i	2026-10-22	Dün EBELGE-91 işinde protocol exception hatası vardı onu çözmeye çalıştık Haktan abi ile.  EVDB-10413 işi testten geçti prod deploy yapacağım bu gün. Uğraştırıcı çağrılar geliyor onlara bakacağım. 		EBELGE-91	[]	2026-10-28 11:31:37.640339
71e30c00-ca47-4046-93d3-8f659d31a4bf	1	cmryo3lb0000egnlvmwvz63bt	2026-10-22	Noter e-Haciz Bildirisi Kaldırma ekranına "Haciz Bağı" eklenmesi			[]	2026-10-28 11:31:37.641061
df84225f-d88f-40d9-91bf-97c94d1c089b	1	cmryo3747000dgnlvd0i71bs1	2026-10-23	EVDB-10457 banka detay servisindeki count bilgisi güncellenecek\r\nEVDB-10449 e devam edilecek		EVDB-10457\r\nEVDB-10449	[]	2026-10-28 11:31:37.641753
637b28bb-c975-49bc-9f12-7f55d364b638	1	cmryo42ek000fgnlvb4j80hsk	2026-10-23	paket_cevap_silinen için 4 kolon testde ekledim. prodvtgoc de eklenmesini isteyeceğim. eski kayıtlarda bunlar null kalacak o yüzden sciprtlere dokunmadım. alınan kararlara eklenmesi için gruba yazdım. vt ekibinden dönüş bekliyorum. maas yarısı aktarılmamış cho larda 2,2 milyon kayıt var. dha da 300bin tutarsız kayıt kaldı. unique index atamadık tekrarlı kayıtlardan. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.645343
204ae9d6-ea7d-479a-b5cd-32727fb639f3	1	cmryob3i00003gnk8h7vs2q8i	2026-10-23	EBELGE-91 işiyle ilgili Feride Hanımla konuştuk. Hata mesajıyla ilgili değişiklikler olacak onları güncelleyip testlerini yapacağım		EBELGE-91	[]	2026-10-28 11:31:37.646138
24192eb0-f673-42e4-9311-6efef56022ff	1	cmryo7spk0000gnk8tkbauba1	2026-10-26	EBLGTST-12 :  /adresGunlemeIcinBelgeSorgula servisinin test edilmesi\r\nTESTEVDB-3685 : E-HACİZ LİSTELERİNDE BANKA-HACİZ BİLDİRİLERİNİN BANKAYA TEBLİĞ ZAMANI EKLENMESİ	test, eBelge,takip,evdbRapor,eHaciz	https://jira.gelirler.gov.tr/browse/EBLGTST-12, https://jira.gelirler.gov.tr/browse/TESTEVDB-3685?filter=15394	[]	2026-10-28 11:31:37.646821
bc07933e-b02b-4b5b-b1e1-f0f8a28970ec	1	cmryo42ek000fgnlvb4j80hsk	2026-10-26	paket_cevap_silinen e kolon eklenmisti. bunların yapılması icin gorusecegiz. bazı alanlarin date olmasını istemişlerdi ama paket bilgisinde hatalı tarihde atsa alabilmemiz lazım diye düşündük. o nedenle char devam edecek. diğer scriptlere bakacağız. vt ekibinden beklenenler var. birde alt tab cevap tablosunda date yapmışız onuda char yapalımmı Engin abiye sorcam. dha bilgileri nde eşleşmeyen kayıt biraz fazla digerlerinde baya az kaldı. 	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.647598
adbb27c5-8d9c-46dd-9453-6923639f55b0	1	cmryo3747000dgnlvd0i71bs1	2026-10-26	EVDB-10449 için VKN/TCKN Bazında Durum Listesi bankanın HB aldığı zaman ve Bankanın tebellüğ zamanı alanları eklendi. Tarih formatı ayarlandı		EVDB-10449	[]	2026-10-28 11:31:37.648424
31b42dec-7068-462d-8aea-b9511e82969f	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-26	gelen istekler yanıtlanacak.			[]	2026-10-28 11:31:37.649106
b32b3b91-bc95-4084-853b-d7b87c6bb268	1	cmryo5wpz000ggnlvfn48oath	2026-10-26	audit tabloları create scripti yazılacak istek, cevap, islem, iptal, paket ve paket_cevap tabloları için audit olacak.\r\nref tabloları ve işlem akış viewları vt ekibi tarafından bekleniyor. sonrasında hbno bazında işlem-cevap sağlaması yapılacak. işlem ile cevab'ın kesişim kümesi üzerinde durulacak.\r\nakabinde vt ekibinden cevap tabloları ile ilgili işler de bekleniyor. bunlarında jira işleri açılmış durumda.\r\nistek_history duplicate birleşik index için şube ile netleştirildikten sonra istek_stg -> istek nihai aktarım yapılabilir.  sadece oidisi farklı olan duplike kayıtların teke düşürülmesi öngörülüyor.\r\n			[]	2026-10-28 11:31:37.649873
aa9dbe1d-3384-4e7a-a075-963ad95a2071	1	cmryo3lb0000egnlvmwvz63bt	2026-10-26	Nöbet			[]	2026-10-28 11:31:37.650736
c7f9b527-5772-44df-b95e-acb118131066	1	cmryo885d0001gnk8fyv9zhnk	2026-10-26	Adres Günleme ekranına devam ediliyor. 	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.651516
35924b87-69c1-4ccf-a53c-035f628ab92d	1	cmryob3i00003gnk8h7vs2q8i	2026-10-26	Bu gün gelen çağrıları çözmeye çalışmakla geçti. EVDBS-53563 işinde geliştirme gerekiyor gibi. Kesinlikle bir şeyler yanlış ama yanlış ne onu anlamaya çalıştık. Feride Hanım da çok yardımcı oldu sağolsun.			[]	2026-10-28 11:31:37.652257
2a5b8452-abe7-4f98-bc65-f051b676bef7	1	cmryob3i00003gnk8h7vs2q8i	2026-10-27	EBELGE-91 e devam edeceğim. Engin abiye sormam gereken çağrılar var inşallah onları soracağım.		EBELGE-91	[]	2026-10-28 11:31:37.652997
4acb3e36-b07d-4319-a98f-4c15002b3d3e	1	cmryo3747000dgnlvd0i71bs1	2026-10-27	EVDB-10449 için VKN/TCKN Bazında Durum Listesi teste atıldı. Test edilecek.\r\nE-Haciz Bildirisi Banka Cevap Detay Listesi ne başlanacak		EVDB-10449	[]	2026-10-28 11:31:37.653703
344062f8-0e7c-4646-8e55-4af87e0ff353	1	cmryo885d0001gnk8fyv9zhnk	2026-10-27	Adres Günleme ekranına devam ediliyor. 	eBelge	https://jira.gelirler.gov.tr/browse/EBELGE-80	[]	2026-10-28 11:31:37.654393
6fe2623f-3605-47cc-93b8-858df6d284b7	1	cmryo7spk0000gnk8tkbauba1	2026-10-27	EBLGTST-12 :  /adresGunlemeIcinBelgeSorgula servisinin test edilmesi\r\nTESTEVDB-3685 : E-HACİZ LİSTELERİNDE BANKA-HACİZ BİLDİRİLERİNİN BANKAYA TEBLİĞ ZAMANI EKLENMESİ	eBelge,takip,test,ehaciz	https://jira.gelirler.gov.tr/browse/EBLGTST-12, https://jira.gelirler.gov.tr/browse/TESTEVDB-3685?filter=15394	[]	2026-10-28 11:31:37.65505
fa1e5809-a0f5-483f-bfda-5ccc9a659a25	1	cmryo42ek000fgnlvb4j80hsk	2026-10-27	cevap tablosunda dogum_tarihi alanı date olmuş ama yanlışda gelse kaydedilebilmesi için char(8) olmalı. o nedenle postgre vtgocde talep açtım test de kendim alterledim. işlem tabloları atılırsa çarpraz kontrol yapcaz. diğer talepler bekliyor vtde işler. yaparlarsa kontrol etcez. aud lara bakamadık onlara bi bakalım. diğer projeler nasıl kullanmış ona gore bizde create edelim.	tasarım,veri tabanı, ehaciz banka	https://jira.gelirler.gov.tr/browse/EHACIZBANKA-56\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-64	[]	2026-10-28 11:31:37.655889
e07de004-1bcf-4874-801c-9440cd9443d1	1	cmryo5wpz000ggnlvfn48oath	2026-10-27	bugün audit tabloları create scriptleri bitecek.\r\nref tabloları ve işlem akış viewları vt ekibi tarafından bekleniyor. sonrasında hbno bazında işlem-cevap sağlaması yapılacak. işlem ile cevab'ın kesişim kümesi üzerinde durulacak.\r\nakabinde vt ekibinden cevap tabloları ile ilgili işler de bekleniyor. bunlarında jira işleri açılmış durumda.\r\nistek_history duplicate birleşik index için şube ile netleştirildikten sonra istek_stg -> istek nihai aktarım yapılabilir.  sadece oidisi farklı olan duplike kayıtların teke düşürülmesi öngörülüyor.\r\n			[]	2026-10-28 11:31:37.656635
a7c9a1d0-7cc1-4f90-a069-cfefe441186b	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-27	gelen istekler yanıtlanacak.			[]	2026-10-28 11:31:37.657374
528ce728-0ea3-4cef-94f4-c6d5ad71288b	1	cmrymq3ol0000gnf71bu5x88i	2026-10-27	CSVTD-353718 - EHaciz gitmeyen paketlerin gönderilmesi.\r\nEVDBS-23476 - E-HACİZ UYGULAMASINDA BANKALARDA HACİZ TATBİK EDİLEN VARLIKLARIN VERGİ DAİRELERİ TARAFINDAN TALEP EDİLMESİNE AİT YAPILMASI GEREKENLER - Para isteme yazısı için uygulama, sorgu hazırlanacak.\r\nEVDBS-21034 - E-HACİZ BANKA MEVDUAT BİLGİLERİNE MKK VE PTT'NİNDE DAHİL EDİLMESİ\r\n		CSVTD-353718\r\nEVDBS-21034, EVDBS-23476 	[]	2026-10-28 11:31:37.658133
0f3d6947-3ee0-4eab-81f2-6be321670aff	1	cmryo3lb0000egnlvmwvz63bt	2026-10-27	aktif bir geliştirmem yok			[]	2026-10-28 11:31:37.659
\.


--
-- Data for Name: daily_statuses; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY daily_statuses (id, project_id, user_id, date, type, note, created_at) FROM stdin;
63a96224-590d-495c-bb4e-f11aff161b4c	1	cmryob3i00003gnk8h7vs2q8i	2026-07-24	REMOTE		2026-10-28 11:31:37.661633
d6d4346c-c80f-482b-839d-2a2270ac03f3	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-24	OFFICE		2026-10-28 11:31:37.663992
4bf85015-a5b2-4382-9d06-e882f77291ea	1	cmryo7spk0000gnk8tkbauba1	2026-07-24	REMOTE		2026-10-28 11:31:37.664792
38ca2807-f009-4d53-9166-418ee0a5c180	1	cmryo42ek000fgnlvb4j80hsk	2026-07-24	OFFICE		2026-10-28 11:31:37.665581
d03febd4-e9a6-4300-bfff-78b40879e779	1	cmryo3lb0000egnlvmwvz63bt	2026-07-24	OFFICE		2026-10-28 11:31:37.666354
025ef554-fa82-483a-83dd-1438abeb6774	1	cmryo3747000dgnlvd0i71bs1	2026-07-24	OFFICE		2026-10-28 11:31:37.667283
00786971-cb85-4698-9a44-98aa00d936df	1	cmryo0m5e0002gnlvuqurwjjz	2026-07-24	REMOTE		2026-10-28 11:31:37.668131
d59db64d-086b-49ef-8d41-f4b4cd3568ec	1	cmryo5wpz000ggnlvfn48oath	2026-07-28	LEAVE		2026-10-28 11:31:37.668852
1a4e4ce9-9bf7-4db8-8f3b-fc4bf201465b	1	cmryo5wpz000ggnlvfn48oath	2026-07-29	LEAVE		2026-10-28 11:31:37.669628
6e34bc54-258c-4061-b29e-a450867fd64c	1	cmryo5wpz000ggnlvfn48oath	2026-07-27	LEAVE		2026-10-28 11:31:37.670464
55347b2d-eb34-400f-a65c-53fc2d19218d	1	cmrynrhe0000wgnwhix3mv84d	2026-07-27	REMOTE		2026-10-28 11:31:37.671164
401ac6df-97cf-468b-ba4c-2c4205c6a338	1	cmryo885d0001gnk8fyv9zhnk	2026-07-22	OFFICE		2026-10-28 11:31:37.671907
0d5b52a6-bf15-4e0f-b42f-d0082dcb2434	1	cmrynrhe0000wgnwhix3mv84d	2026-07-28	OFFICE		2026-10-28 11:31:37.672609
def08835-8781-4329-8ff6-982981c92a50	1	cmrynrhe0000wgnwhix3mv84d	2026-07-29	REMOTE		2026-10-28 11:31:37.673372
68617fd2-c645-44ac-b25a-69cbe1f4412d	1	cmrynrhe0000wgnwhix3mv84d	2026-07-30	OFFICE		2026-10-28 11:31:37.674004
97b993ae-4873-45c3-80b2-d8a9c3643b77	1	cmrynrhe0000wgnwhix3mv84d	2026-07-31	REMOTE		2026-10-28 11:31:37.674655
a38cd211-3052-4bc2-bd4f-1a98e6bb0769	1	cmryo885d0001gnk8fyv9zhnk	2026-07-03	LEAVE		2026-10-28 11:31:37.675421
107bfa39-8731-4ab5-9106-a981809d2072	1	cmryo885d0001gnk8fyv9zhnk	2026-07-01	LEAVE		2026-10-28 11:31:37.676184
8c9ccec0-72c4-4065-af7f-bbe24c66acd6	1	cmryo885d0001gnk8fyv9zhnk	2026-07-02	LEAVE		2026-10-28 11:31:37.676941
76264464-7689-4dc1-b7b6-15eb7a52cc36	1	cmrymq3ol0000gnf71bu5x88i	2026-07-03	REMOTE		2026-10-28 11:31:37.677677
b1d623a0-af7e-4934-bf8b-2a4f3414c610	1	cmryo885d0001gnk8fyv9zhnk	2026-07-06	LEAVE		2026-10-28 11:31:37.678384
35f528dd-d9c8-484b-9ab7-3529d18dd303	1	cmryo885d0001gnk8fyv9zhnk	2026-07-07	LEAVE		2026-10-28 11:31:37.679071
96010a84-1244-4fb2-96f4-342fa5e250c7	1	cmryo885d0001gnk8fyv9zhnk	2026-07-08	REMOTE		2026-10-28 11:31:37.679718
3fcb929f-d37f-4615-8fe8-b87965ca6060	1	cmryo885d0001gnk8fyv9zhnk	2026-07-09	REMOTE		2026-10-28 11:31:37.680436
738c0a7b-da8b-4706-ba18-1352362c03f2	1	cmryo885d0001gnk8fyv9zhnk	2026-07-10	REMOTE		2026-10-28 11:31:37.681252
052cd5da-45dd-4498-aaa5-0005dfb58e26	1	cmryo885d0001gnk8fyv9zhnk	2026-07-20	REMOTE		2026-10-28 11:31:37.682013
855ecd08-c38d-436b-a9af-64675dc77f72	1	cmrymq3ol0000gnf71bu5x88i	2026-07-10	REMOTE		2026-10-28 11:31:37.682744
63992dad-b4f8-4411-b6e4-67e8e5174e0f	1	cmrymq3ol0000gnf71bu5x88i	2026-07-09	REMOTE		2026-10-28 11:31:37.683521
6cb5bdbc-7ea8-40b7-a703-0ebeb5d941bc	1	cmrymq3ol0000gnf71bu5x88i	2026-07-20	LEAVE		2026-10-28 11:31:37.684233
d8db4972-a3a5-4d77-a141-bd7bf516f6dd	1	cmrymq3ol0000gnf71bu5x88i	2026-07-23	OFFICE		2026-10-28 11:31:37.684906
6e3f94b8-b01c-457a-9349-764e417a6d13	1	cmrymq3ol0000gnf71bu5x88i	2026-07-22	OFFICE		2026-10-28 11:31:37.685552
676aa549-f032-4bc2-9434-b8544831370d	1	cmrymq3ol0000gnf71bu5x88i	2026-07-21	OFFICE		2026-10-28 11:31:37.686172
4102c265-eb93-4aa0-80c5-d03edc8c33f9	1	cmrymq3ol0000gnf71bu5x88i	2026-07-13	OFFICE		2026-10-28 11:31:37.6875
5f57e465-817d-4d2a-b7ba-00a8e970adbb	1	cmrymq3ol0000gnf71bu5x88i	2026-07-14	OFFICE		2026-10-28 11:31:37.688238
3a2d5f47-b7a5-4f2f-85d4-e6efe31b4b0a	1	cmrymq3ol0000gnf71bu5x88i	2026-07-15	OFFICE		2026-10-28 11:31:37.68899
82ba95c2-5b18-4d84-8f9d-33d43dd1d43f	1	cmrymq3ol0000gnf71bu5x88i	2026-07-16	OFFICE		2026-10-28 11:31:37.689738
99278173-7816-4c85-9dbc-07a5e4f447ec	1	cmrymq3ol0000gnf71bu5x88i	2026-07-17	OFFICE		2026-10-28 11:31:37.690463
dfa410a0-4f08-46aa-a00b-9604e84a24b1	1	cmrymq3ol0000gnf71bu5x88i	2026-07-02	OFFICE		2026-10-28 11:31:37.691299
f8187b3b-d0cd-4d4e-a627-174d6fa7b761	1	cmrymq3ol0000gnf71bu5x88i	2026-07-01	OFFICE		2026-10-28 11:31:37.69195
ad6a30ac-a62e-428c-a52d-995df3a0cdcf	1	cmrymq3ol0000gnf71bu5x88i	2026-07-27	OFFICE		2026-10-28 11:31:37.692656
c1f21ec1-5a21-414d-84c5-47267bcf2933	1	cmrymq3ol0000gnf71bu5x88i	2026-07-28	OFFICE		2026-10-28 11:31:37.693411
9752f6aa-6015-46f1-ab8c-26a0ea2a66e2	1	cmrymq3ol0000gnf71bu5x88i	2026-07-29	OFFICE		2026-10-28 11:31:37.694202
c8aa4daf-57aa-47d2-a75a-dab445a58712	1	cmryo885d0001gnk8fyv9zhnk	2026-07-13	OFFICE		2026-10-28 11:31:37.694974
f5e39de5-e887-4271-929c-ac5f2b9e205b	1	cmryo885d0001gnk8fyv9zhnk	2026-07-16	REMOTE		2026-10-28 11:31:37.695709
ee942390-f8b7-441c-a0d8-d2aa4a040a11	1	cmryo885d0001gnk8fyv9zhnk	2026-07-17	OFFICE		2026-10-28 11:31:37.69645
155f445e-05f3-46a0-8c28-41143d96be1e	1	cmryo885d0001gnk8fyv9zhnk	2026-07-14	REMOTE		2026-10-28 11:31:37.697156
a37ba027-8304-4553-815a-4e54cb84d08b	1	cmryo885d0001gnk8fyv9zhnk	2026-07-15	REMOTE		2026-10-28 11:31:37.697866
7c23930f-8519-4ee3-98cd-8919c17747ef	1	cmryo885d0001gnk8fyv9zhnk	2026-07-27	REMOTE		2026-10-28 11:31:37.698952
4dcd891f-ece8-4777-a8b8-8662797e9883	1	cmryo885d0001gnk8fyv9zhnk	2026-07-28	OFFICE		2026-10-28 11:31:37.69969
9450f72a-9aa3-49a6-be38-2f49ccde71d2	1	cmryo885d0001gnk8fyv9zhnk	2026-07-30	OFFICE		2026-10-28 11:31:37.700445
8f9a292e-63f0-4898-85fd-415062685343	1	cmryo885d0001gnk8fyv9zhnk	2026-07-31	REMOTE		2026-10-28 11:31:37.701214
46f1d5b1-d1d3-4dbb-bbc5-20944c41d684	1	cmrymq3ol0000gnf71bu5x88i	2026-07-30	OFFICE		2026-10-28 11:31:37.701938
9d4d3fb3-b3f4-468a-b39d-7f04b544778a	1	cmrymq3ol0000gnf71bu5x88i	2026-07-24	OFFICE		2026-10-28 11:31:37.702688
0ce33e95-d79b-485d-8209-fc3f93015f33	1	cmrymq3ol0000gnf71bu5x88i	2026-08-31	OFFICE		2026-10-28 11:31:37.703416
2a2e4cc6-a38f-4022-bc7c-915410ef6c14	1	cmryo885d0001gnk8fyv9zhnk	2026-07-21	OFFICE		2026-10-28 11:31:37.704091
481bae46-be91-4295-9425-741639f61df5	1	cmryo5wpz000ggnlvfn48oath	2026-07-26	LEAVE		2026-10-28 11:31:37.704743
601f1c86-2055-4199-bae8-d61a7a044f87	1	cmryo5wpz000ggnlvfn48oath	2026-07-25	LEAVE		2026-10-28 11:31:37.705463
89dc8547-72d1-4a42-bdc1-d69cfdf88144	1	cmryo5wpz000ggnlvfn48oath	2026-07-30	LEAVE		2026-10-28 11:31:37.706216
75c7cb9c-6904-4975-ae23-87614c03142b	1	cmryo5wpz000ggnlvfn48oath	2026-07-31	LEAVE		2026-10-28 11:31:37.707149
982b3b5f-d2af-4692-8e39-3a30077fb945	1	cmryo885d0001gnk8fyv9zhnk	2026-07-23	OFFICE		2026-10-28 11:31:37.707931
405ff67e-3557-4a7b-b1ae-69208dab6546	1	cmryo885d0001gnk8fyv9zhnk	2026-07-24	OFFICE		2026-10-28 11:31:37.708652
62daef53-f645-46ff-85d7-52dcc0efcac8	1	cmryo5wpz000ggnlvfn48oath	2026-08-03	LEAVE		2026-10-28 11:31:37.709337
2c59f747-66f4-415d-856b-213761cfaf69	1	cmryo3lb0000egnlvmwvz63bt	2026-08-03	LEAVE		2026-10-28 11:31:37.709958
35ea160e-2293-41e2-a255-402900a6f16b	1	cmryo3lb0000egnlvmwvz63bt	2026-08-04	LEAVE		2026-10-28 11:31:37.711134
34412312-c565-48b2-96c4-d37830ba2463	1	cmryo3lb0000egnlvmwvz63bt	2026-08-05	LEAVE		2026-10-28 11:31:37.711873
bb555647-ed0b-4489-b56e-25545deca201	1	cmryo3lb0000egnlvmwvz63bt	2026-08-06	LEAVE		2026-10-28 11:31:37.712619
120f7337-0a56-4bd3-88d8-7264a030df59	1	cmryo3lb0000egnlvmwvz63bt	2026-08-07	LEAVE		2026-10-28 11:31:37.713534
6c5d1496-19ff-4468-a517-01065cadfbd9	1	cmryo3lb0000egnlvmwvz63bt	2026-08-10	LEAVE		2026-10-28 11:31:37.714358
d5b822ca-18d4-4e41-be9d-4b2c99e94004	1	cmryo3lb0000egnlvmwvz63bt	2026-08-11	LEAVE		2026-10-28 11:31:37.715054
2680ca92-0682-412a-bbfc-1a09a7c10831	1	cmryo3lb0000egnlvmwvz63bt	2026-08-12	LEAVE		2026-10-28 11:31:37.715748
c53840a2-1cc6-4760-a39d-c152f0dd46e6	1	cmryo3lb0000egnlvmwvz63bt	2026-08-13	LEAVE		2026-10-28 11:31:37.716398
6de7339c-c084-4841-a6ec-56e3185cd20f	1	cmryo3lb0000egnlvmwvz63bt	2026-08-14	LEAVE		2026-10-28 11:31:37.717082
014dd554-a7bb-4af3-ac8f-2114070839cf	1	cmrynrhe0000wgnwhix3mv84d	2026-07-24	OFFICE		2026-10-28 11:31:37.717856
11370cb4-32ca-48a6-a813-2390daef6cfd	1	cmrynrhe0000wgnwhix3mv84d	2026-07-20	OFFICE		2026-10-28 11:31:37.718618
a40317b2-e1e5-4688-87b1-f42bd4e0d437	1	cmrynrhe0000wgnwhix3mv84d	2026-07-21	REMOTE		2026-10-28 11:31:37.719401
482f46fc-d15c-4262-accb-f5e4252c23a2	1	cmrynrhe0000wgnwhix3mv84d	2026-07-22	OFFICE		2026-10-28 11:31:37.720153
c6267484-2ef4-4ce4-a3b4-73f5a180f88a	1	cmrynrhe0000wgnwhix3mv84d	2026-07-23	REMOTE		2026-10-28 11:31:37.720914
d1d56f01-3cb5-46ec-8156-35a0ad0f79a3	1	cmrymq3ol0000gnf71bu5x88i	2026-07-31	OFFICE		2026-10-28 11:31:37.721677
1d0c02ab-2994-4307-823a-313a4521d9d6	1	cmrymq3ol0000gnf71bu5x88i	2026-07-06	REMOTE		2026-10-28 11:31:37.722376
1938c6a9-0041-42a8-a3ba-1453b64741e5	1	cmrymq3ol0000gnf71bu5x88i	2026-07-07	REMOTE		2026-10-28 11:31:37.723057
358a62f7-e6f6-42a1-aaef-6114ef5c8478	1	cmrymq3ol0000gnf71bu5x88i	2026-07-08	REMOTE		2026-10-28 11:31:37.723877
b7b43bee-a867-4f99-b6ea-1e0bd9a2727b	1	cmryo5wpz000ggnlvfn48oath	2026-07-24	OFFICE		2026-10-28 11:31:37.724631
52dc2b8b-fc0a-4d7f-b4e8-6988981203f2	1	cmryo42ek000fgnlvb4j80hsk	2026-07-27	OFFICE		2026-10-28 11:31:37.725459
38530d8d-e3a9-47a8-85b2-9612fe03395f	1	cmryo42ek000fgnlvb4j80hsk	2026-07-31	REMOTE		2026-10-28 11:31:37.726294
189e6f15-0305-4d2f-9522-e755f04652c0	1	cmryo42ek000fgnlvb4j80hsk	2026-07-28	REMOTE		2026-10-28 11:31:37.726953
9e99bcae-0a9c-4d94-b654-4542ffc6f970	1	cmryo0m5e0002gnlvuqurwjjz	2026-07-27	LEAVE		2026-10-28 11:31:37.727624
94fb63bd-7495-477d-9c12-8be1d8cab92b	1	cmryo0m5e0002gnlvuqurwjjz	2026-07-28	LEAVE		2026-10-28 11:31:37.728245
e6cba946-ff33-4f0f-aede-63baf90f1947	1	cmryo0m5e0002gnlvuqurwjjz	2026-07-29	LEAVE		2026-10-28 11:31:37.728913
f5d9945a-cc30-465f-ba6b-6da320f64a2c	1	cmryo0m5e0002gnlvuqurwjjz	2026-07-30	LEAVE		2026-10-28 11:31:37.729627
e89f25b3-1fd3-4370-be74-cf4bfa74b503	1	cmryo0m5e0002gnlvuqurwjjz	2026-07-31	LEAVE		2026-10-28 11:31:37.730511
bffef0a1-97b8-47c1-b5f0-f743b61b91cc	1	cmryni4o40000gnsb0ce8ipf2	2026-07-17	LEAVE		2026-10-28 11:31:37.731286
b6e39b61-8acd-4fed-848e-a731e3ea9118	1	cmryni4o40000gnsb0ce8ipf2	2026-07-16	LEAVE		2026-10-28 11:31:37.731977
02ce6aba-fa45-47dc-a06d-324ba55a690a	1	cmryni4o40000gnsb0ce8ipf2	2026-07-15	LEAVE		2026-10-28 11:31:37.732656
3519a99d-1ea3-4788-84e7-d268f7e7b229	1	cmryni4o40000gnsb0ce8ipf2	2026-07-14	LEAVE		2026-10-28 11:31:37.733335
4d3bfb00-77bc-4a6f-9b64-ed1bf3b5d365	1	cmryni4o40000gnsb0ce8ipf2	2026-07-13	LEAVE		2026-10-28 11:31:37.733993
398abde6-13e6-435f-a11b-1460437e801c	1	cmryni4o40000gnsb0ce8ipf2	2026-07-24	REMOTE		2026-10-28 11:31:37.734658
76f82806-a834-477f-b08f-0eeffa745a8b	1	cmryni4o40000gnsb0ce8ipf2	2026-07-23	OFFICE		2026-10-28 11:31:37.735385
62b92d0b-c60f-4fd6-b2f0-d26b47f1603f	1	cmryni4o40000gnsb0ce8ipf2	2026-07-22	REMOTE		2026-10-28 11:31:37.736183
a923ed7a-8bfa-4eb6-b1ba-795dee296cd7	1	cmryni4o40000gnsb0ce8ipf2	2026-07-21	OFFICE		2026-10-28 11:31:37.736951
2644a994-4db4-4377-a10a-15b05244e20f	1	cmryni4o40000gnsb0ce8ipf2	2026-07-20	OFFICE		2026-10-28 11:31:37.737794
1b040ca5-c600-4d64-95c0-e3ebda9cb9a9	1	cmryni4o40000gnsb0ce8ipf2	2026-07-06	REMOTE		2026-10-28 11:31:37.738518
b2885a57-0992-48f4-a305-82837cf49e92	1	cmryni4o40000gnsb0ce8ipf2	2026-07-07	REMOTE		2026-10-28 11:31:37.739311
be979071-98b7-4b29-963f-c69062575bc6	1	cmryni4o40000gnsb0ce8ipf2	2026-07-08	REMOTE		2026-10-28 11:31:37.740081
847c6cd4-2139-44f2-ba5b-233123176d41	1	cmryni4o40000gnsb0ce8ipf2	2026-07-09	REMOTE		2026-10-28 11:31:37.740822
bdc9307a-98e1-42b6-ab39-5c97da6d2ea6	1	cmryni4o40000gnsb0ce8ipf2	2026-07-10	REMOTE		2026-10-28 11:31:37.741542
3befebac-53d2-44d5-9cee-6799b5bc616b	1	cmryni4o40000gnsb0ce8ipf2	2026-07-01	REMOTE		2026-10-28 11:31:37.742278
91048629-6ae4-4a66-a506-4cd5925a7f3d	1	cmryni4o40000gnsb0ce8ipf2	2026-07-02	OFFICE		2026-10-28 11:31:37.743022
d8987092-53e4-4858-b46e-daba8561b550	1	cmryni4o40000gnsb0ce8ipf2	2026-07-03	REMOTE		2026-10-28 11:31:37.743951
2e3fb835-ed09-446a-9fa2-304a24c3a761	1	cmryni4o40000gnsb0ce8ipf2	2026-07-27	OFFICE		2026-10-28 11:31:37.744678
ad1ff011-6abb-470e-9015-c13b564e9f4c	1	cmryni4o40000gnsb0ce8ipf2	2026-07-28	OFFICE		2026-10-28 11:31:37.745583
274bb6d3-4faa-4e20-96ec-b937ffe53559	1	cmryni4o40000gnsb0ce8ipf2	2026-07-29	REMOTE		2026-10-28 11:31:37.746453
84ae9448-2dc3-4eca-842b-092694b59407	1	cmryni4o40000gnsb0ce8ipf2	2026-07-30	REMOTE		2026-10-28 11:31:37.747402
4a8bef34-1966-4596-bb7e-c679f16327cb	1	cmryo7spk0000gnk8tkbauba1	2026-07-23	OFFICE		2026-10-28 11:31:37.748295
4fe625d7-1c08-4bec-a238-1459e6f77810	1	cmryo7spk0000gnk8tkbauba1	2026-07-21	OFFICE		2026-10-28 11:31:37.74913
bc5904ec-c077-4428-ac18-eba11b7d30ea	1	cmryo7spk0000gnk8tkbauba1	2026-07-20	OFFICE		2026-10-28 11:31:37.74995
d32927be-8246-47b5-9f2d-95cff3250655	1	cmryo7spk0000gnk8tkbauba1	2026-07-22	REMOTE		2026-10-28 11:31:37.750685
135bf663-7008-4884-a264-c86207189aa1	1	cmryo7spk0000gnk8tkbauba1	2026-07-13	OFFICE		2026-10-28 11:31:37.75137
2125680b-55c0-4bf9-91d3-1806af895d12	1	cmryo7spk0000gnk8tkbauba1	2026-07-14	OFFICE		2026-10-28 11:31:37.752168
7a83debe-2d02-4abd-800d-34b2638b2c54	1	cmryo7spk0000gnk8tkbauba1	2026-07-15	REMOTE		2026-10-28 11:31:37.752884
34b4e511-5cb3-4be5-84fb-718e33ae5c70	1	cmryo7spk0000gnk8tkbauba1	2026-07-16	OFFICE		2026-10-28 11:31:37.753645
4b211374-cc37-41bc-98bf-80482ab9c463	1	cmryo7spk0000gnk8tkbauba1	2026-07-17	REMOTE		2026-10-28 11:31:37.754408
3de35c79-fb62-46f0-864f-e3e5a6c7bd55	1	cmryo7spk0000gnk8tkbauba1	2026-07-27	OFFICE		2026-10-28 11:31:37.755178
1344ec48-8e1c-4835-bbec-245b5aa56396	1	cmryo7spk0000gnk8tkbauba1	2026-07-28	OFFICE		2026-10-28 11:31:37.755869
c8301f62-d1ed-44c2-81d8-e97a435cbfe0	1	cmryo7spk0000gnk8tkbauba1	2026-07-29	REMOTE		2026-10-28 11:31:37.756496
24c1bd19-15d3-4f7f-89eb-e45a394b90d1	1	cmryo7spk0000gnk8tkbauba1	2026-07-30	OFFICE		2026-10-28 11:31:37.757108
5bfb63b9-82b7-4f16-a42d-536141fc419f	1	cmryo7spk0000gnk8tkbauba1	2026-07-31	LEAVE		2026-10-28 11:31:37.757834
cc06aad1-cf4f-4c58-9104-ed806bb97ca3	1	cmryo3747000dgnlvd0i71bs1	2026-07-27	REMOTE		2026-10-28 11:31:37.758575
0ce6bcac-94e0-4719-8338-b7533e1178fe	1	cmryo3747000dgnlvd0i71bs1	2026-07-28	OFFICE		2026-10-28 11:31:37.759278
3518cfb1-9073-48a5-93b9-c1323e7115f1	1	cmryo3747000dgnlvd0i71bs1	2026-07-29	OFFICE		2026-10-28 11:31:37.760029
fabe631e-7b85-40e0-b6f8-440d7c9fdab6	1	cmryo3747000dgnlvd0i71bs1	2026-07-30	OFFICE		2026-10-28 11:31:37.76072
a9038ee6-b3af-42e1-8ab9-c212a718bd31	1	cmryo3747000dgnlvd0i71bs1	2026-07-31	OFFICE		2026-10-28 11:31:37.761423
9aa25af3-19a4-4c32-95d7-7e4ed6c3c6d4	1	cmryob3i00003gnk8h7vs2q8i	2026-07-27	OFFICE		2026-10-28 11:31:37.762167
c81e4405-45fb-4bd5-916e-5cfd1b3e0ba6	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-27	OFFICE		2026-10-28 11:31:37.762802
3629632a-b91e-4957-9faf-8b7c495e0ea9	1	cmryo3lb0000egnlvmwvz63bt	2026-07-27	OFFICE		2026-10-28 11:31:37.763575
bdfa72d7-0e1b-4c68-af37-1e71d1d40d38	1	cmryo3lb0000egnlvmwvz63bt	2026-07-28	OFFICE		2026-10-28 11:31:37.764334
3a9789d5-76f9-494d-ac1d-c6344fbc13d9	1	cmryo3lb0000egnlvmwvz63bt	2026-07-29	OFFICE		2026-10-28 11:31:37.765052
c16253d6-bcc7-4855-8d34-65be08a2ca8d	1	cmryo3lb0000egnlvmwvz63bt	2026-07-30	OFFICE		2026-10-28 11:31:37.765799
2c0dc011-31df-4b5d-bcd5-11f8e83cf41a	1	cmryo3lb0000egnlvmwvz63bt	2026-07-31	OFFICE		2026-10-28 11:31:37.766483
faa4ca27-d57a-4ef7-8fa5-c2d292ebbd1b	1	cmryo3lb0000egnlvmwvz63bt	2026-08-18	OFFICE		2026-10-28 11:31:37.767177
62795428-5c12-409a-b1d7-6f176dbfc2b4	1	cmryo3lb0000egnlvmwvz63bt	2026-08-19	OFFICE		2026-10-28 11:31:37.767819
26b100fc-b6ff-4cb8-8a3d-72a379b7d6e6	1	cmryo3lb0000egnlvmwvz63bt	2026-08-20	OFFICE		2026-10-28 11:31:37.768443
dbbfc779-8a1a-4028-a328-ca0243ba45c3	1	cmryo3lb0000egnlvmwvz63bt	2026-08-21	OFFICE		2026-10-28 11:31:37.769163
d04cb771-d52d-4ba6-91d1-7e2a03ec46fc	1	cmryo3lb0000egnlvmwvz63bt	2026-08-22	OFFICE		2026-10-28 11:31:37.769907
bbc042c2-9c25-4a86-9494-318128bfab93	1	cmryo3lb0000egnlvmwvz63bt	2026-08-23	OFFICE		2026-10-28 11:31:37.770739
da686dfd-cbe5-4b8f-a73f-64bf5b253e7c	1	cmryo3lb0000egnlvmwvz63bt	2026-08-24	OFFICE		2026-10-28 11:31:37.77148
104f3c0b-fe7e-4cd5-9391-d581575d6432	1	cmryo3lb0000egnlvmwvz63bt	2026-08-25	OFFICE		2026-10-28 11:31:37.772182
48fcb88e-dfe1-4477-9f6a-ae830b8e0d8b	1	cmryo3lb0000egnlvmwvz63bt	2026-08-26	OFFICE		2026-10-28 11:31:37.772903
291aa3f4-441e-4615-af05-fad52a0d67f8	1	cmryo3lb0000egnlvmwvz63bt	2026-08-27	OFFICE		2026-10-28 11:31:37.773744
bd93f1f5-eff7-49d8-ae5f-29f80a838f6a	1	cmryo3lb0000egnlvmwvz63bt	2026-08-28	OFFICE		2026-10-28 11:31:37.774434
c9dbe806-690f-4bd0-8e76-a1e72bd7eed0	1	cmryo3lb0000egnlvmwvz63bt	2026-08-31	OFFICE		2026-10-28 11:31:37.775198
4e0b206a-dd39-42f4-807e-3636b2daedc4	1	cmryo3lb0000egnlvmwvz63bt	2026-09-01	OFFICE		2026-10-28 11:31:37.775994
253183db-2c93-4977-8639-b0dbd975055d	1	cmryo3lb0000egnlvmwvz63bt	2026-09-02	OFFICE		2026-10-28 11:31:37.776851
14e1147e-3c2a-4cb9-8b7e-938d6cf76bf2	1	cmryo3lb0000egnlvmwvz63bt	2026-09-03	OFFICE		2026-10-28 11:31:37.777639
419f440a-25d0-4776-99a2-d31a6475d06c	1	cmryo3lb0000egnlvmwvz63bt	2026-09-04	OFFICE		2026-10-28 11:31:37.778317
0621a6a9-6797-4626-8dc3-ce0fdda8a962	1	cmryo3lb0000egnlvmwvz63bt	2026-09-07	OFFICE		2026-10-28 11:31:37.779017
2cfa0a14-6c45-431a-9e04-e9276f3d28e6	1	cmryo3lb0000egnlvmwvz63bt	2026-09-08	OFFICE		2026-10-28 11:31:37.779679
afada9a7-d3da-46bf-87a8-5154610bf876	1	cmryo3lb0000egnlvmwvz63bt	2026-09-09	OFFICE		2026-10-28 11:31:37.780355
eba579cb-95d2-42ed-9e14-6c71d0582e07	1	cmryo3lb0000egnlvmwvz63bt	2026-09-10	OFFICE		2026-10-28 11:31:37.78131
77153965-d19d-416b-b4af-cc84dfdba399	1	cmryo3lb0000egnlvmwvz63bt	2026-09-11	OFFICE		2026-10-28 11:31:37.782097
13fbf019-1b64-48df-9e3e-49935fa1a571	1	cmryo3lb0000egnlvmwvz63bt	2026-09-14	OFFICE		2026-10-28 11:31:37.782768
b47cfe96-ed73-44c3-868a-58e0f31f426e	1	cmryob3i00003gnk8h7vs2q8i	2026-07-30	OFFICE		2026-10-28 11:31:37.783583
301d7095-d219-45a7-9e3a-efe7e869c804	1	cmryob3i00003gnk8h7vs2q8i	2026-07-28	OFFICE		2026-10-28 11:31:37.784384
5d2ba55e-e0e0-41b8-9adb-750b545cd308	1	cmryob3i00003gnk8h7vs2q8i	2026-07-29	REMOTE		2026-10-28 11:31:37.785241
faa0f88e-203b-4cf4-83fe-e5161a118c0c	1	cmryob3i00003gnk8h7vs2q8i	2026-07-31	REMOTE		2026-10-28 11:31:37.786064
30cdb17c-fa55-4a2e-b152-642b1b129071	1	cmryni4o40000gnsb0ce8ipf2	2026-07-31	OFFICE		2026-10-28 11:31:37.786744
22ccc3a4-d535-4697-b118-657d7f63aae0	1	cmrynrhe0000wgnwhix3mv84d	2026-08-03	OFFICE		2026-10-28 11:31:37.787466
8c7218ba-f0e7-43f6-bf50-77acb46f1fdb	1	cmrynrhe0000wgnwhix3mv84d	2026-08-04	REMOTE		2026-10-28 11:31:37.788162
5f3bf373-9648-471e-8727-b7bda2b66d32	1	cmrynrhe0000wgnwhix3mv84d	2026-08-05	OFFICE		2026-10-28 11:31:37.788834
6d5e4d8b-e172-46e0-808a-ae785929e84d	1	cmrynrhe0000wgnwhix3mv84d	2026-08-06	REMOTE		2026-10-28 11:31:37.789591
1370f741-546e-4f76-86a5-b6666792bfbc	1	cmrynrhe0000wgnwhix3mv84d	2026-08-07	OFFICE		2026-10-28 11:31:37.790356
626daa45-47b1-4816-a4c8-77d7e7444555	1	cmryob3i00003gnk8h7vs2q8i	2026-08-03	REMOTE		2026-10-28 11:31:37.791071
62d7b108-9e7d-4df1-b172-2cf5459e6b77	1	cmryob3i00003gnk8h7vs2q8i	2026-08-05	REMOTE		2026-10-28 11:31:37.791804
69a9d379-34cc-4cd0-9049-fe1e6cec5b86	1	cmryob3i00003gnk8h7vs2q8i	2026-08-07	OFFICE		2026-10-28 11:31:37.792609
c77d3fbd-530f-4d8e-9197-0b6264b9a9fe	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-28	OFFICE		2026-10-28 11:31:37.793375
4b378a03-93c8-432f-82a4-8ee33fe98813	1	cmryo42ek000fgnlvb4j80hsk	2026-07-29	OFFICE		2026-10-28 11:31:37.794022
9d9a4cbd-9728-47fc-8863-b3c4cadb8ede	1	cmryo42ek000fgnlvb4j80hsk	2026-07-30	REMOTE		2026-10-28 11:31:37.794825
57430897-f1a7-4a9f-b163-62654b2b9baa	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-29	OFFICE		2026-10-28 11:31:37.795611
bfa5d7b7-bdd0-4523-a05e-5e35d94bb95c	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-30	OFFICE		2026-10-28 11:31:37.796395
298708f0-e7fe-44ca-a57b-567131d623e6	1	cmryo885d0001gnk8fyv9zhnk	2026-07-29	REMOTE		2026-10-28 11:31:37.797104
712bc371-599e-441f-a8e9-4d5a618ae5c0	1	cmryo3747000dgnlvd0i71bs1	2026-08-03	REMOTE		2026-10-28 11:31:37.797854
52bee15a-534a-4d4a-b2ad-3027f28f0b5d	1	cmryo3747000dgnlvd0i71bs1	2026-08-04	OFFICE		2026-10-28 11:31:37.798552
c4106626-5e12-4423-9004-d854e751faf6	1	cmryo3747000dgnlvd0i71bs1	2026-08-05	OFFICE		2026-10-28 11:31:37.799399
b30d6103-ef95-4e23-81cb-3dea8391f16a	1	cmryo3747000dgnlvd0i71bs1	2026-08-06	OFFICE		2026-10-28 11:31:37.800017
3bc57d31-b673-49d3-b56c-6cb61e5760f8	1	cmryo3747000dgnlvd0i71bs1	2026-08-07	OFFICE		2026-10-28 11:31:37.800639
0f795b68-43b3-4523-8368-5d25a66387f4	1	cmryo3747000dgnlvd0i71bs1	2026-08-11	REMOTE		2026-10-28 11:31:37.801467
f3d76149-cf29-405d-89cc-0b75d4054fbd	1	cmryo3747000dgnlvd0i71bs1	2026-08-12	OFFICE		2026-10-28 11:31:37.802577
6bf7ed6b-f372-4827-9728-cdb42f26abd6	1	cmryo3747000dgnlvd0i71bs1	2026-08-13	LEAVE		2026-10-28 11:31:37.803444
5c60d039-e782-4469-a0ea-598093ab4f39	1	cmryo3747000dgnlvd0i71bs1	2026-08-14	LEAVE		2026-10-28 11:31:37.804265
20c118d6-c816-4c70-a40a-fe5529812739	1	cmryo3747000dgnlvd0i71bs1	2026-08-17	LEAVE		2026-10-28 11:31:37.80495
fd922261-a5f4-4c7e-a48e-ccf42e3c27fd	1	cmryo3747000dgnlvd0i71bs1	2026-08-18	OFFICE		2026-10-28 11:31:37.805678
44ff161e-ee65-4913-bd74-7a0fbcd11e77	1	cmryo3747000dgnlvd0i71bs1	2026-08-19	REMOTE		2026-10-28 11:31:37.806303
3013705e-e95f-4798-951a-f9f3f323f427	1	cmryo3747000dgnlvd0i71bs1	2026-08-20	OFFICE		2026-10-28 11:31:37.806919
ddf93d62-2f57-41f9-b646-5208a2235c79	1	cmryo3747000dgnlvd0i71bs1	2026-08-21	OFFICE		2026-10-28 11:31:37.807894
8e0fa2c8-1c17-4e32-b88f-62ec1e679753	1	cmryo3747000dgnlvd0i71bs1	2026-08-24	REMOTE		2026-10-28 11:31:37.808698
6844b7fa-4d1e-4142-99c1-0235a6e0ce0f	1	cmryo3747000dgnlvd0i71bs1	2026-08-25	OFFICE		2026-10-28 11:31:37.809507
a0d3bb64-c060-41f3-9c75-1afa533b7ac1	1	cmryo3747000dgnlvd0i71bs1	2026-08-26	OFFICE		2026-10-28 11:31:37.810251
51bc9479-e59c-4100-8b45-ca1212f2bb68	1	cmryo3747000dgnlvd0i71bs1	2026-08-27	OFFICE		2026-10-28 11:31:37.811003
a5734f0d-f575-4b73-9375-0f45479058cb	1	cmryo3747000dgnlvd0i71bs1	2026-08-28	OFFICE		2026-10-28 11:31:37.811697
cd97c72d-8a28-4d9a-a3f0-1cf2e9dcd180	1	cmrynrhe0000wgnwhix3mv84d	2026-08-10	REMOTE		2026-10-28 11:31:37.812343
5265e4e9-c604-4b47-bced-78e28fc6fc9d	1	cmrynrhe0000wgnwhix3mv84d	2026-08-11	OFFICE		2026-10-28 11:31:37.81304
62973e8d-50f4-4f1c-8b75-9843543f43e2	1	cmrynrhe0000wgnwhix3mv84d	2026-08-12	REMOTE		2026-10-28 11:31:37.81379
1606d29d-7291-4678-94de-eaca2835b048	1	cmrynrhe0000wgnwhix3mv84d	2026-08-13	OFFICE		2026-10-28 11:31:37.814562
f6ac9b79-e967-4bb9-8afb-1a77d3ffbcd7	1	cmrynrhe0000wgnwhix3mv84d	2026-08-14	REMOTE		2026-10-28 11:31:37.815313
4653e0b2-529e-4fd5-a84a-116997cae2c0	1	cmrynrhe0000wgnwhix3mv84d	2026-08-17	OFFICE		2026-10-28 11:31:37.81609
23557375-55a7-4143-bdc4-08d992b75a51	1	cmrynrhe0000wgnwhix3mv84d	2026-08-19	OFFICE		2026-10-28 11:31:37.816815
6c964fc1-1781-4759-be25-9804e9fd5598	1	cmrynrhe0000wgnwhix3mv84d	2026-08-21	LEAVE		2026-10-28 11:31:37.817622
23e29b5e-b160-43b8-85a2-90742d0ca581	1	cmrynrhe0000wgnwhix3mv84d	2026-08-31	REMOTE		2026-10-28 11:31:37.818307
a68d318e-f101-4a0f-a627-b8059417ce87	1	cmrynrhe0000wgnwhix3mv84d	2026-08-18	REMOTE		2026-10-28 11:31:37.818935
d25da917-22f8-42d3-aedb-a2f9f6f800aa	1	cmryo9e3s0002gnk8g4kecz0u	2026-07-31	OFFICE		2026-10-28 11:31:37.819682
4f05780e-4e5c-4ba0-9d1c-559ac4800e69	1	cmryo42ek000fgnlvb4j80hsk	2026-08-03	OFFICE		2026-10-28 11:31:37.820516
a365a5d2-3bda-40c4-8b99-1a84328c58e3	1	cmryo42ek000fgnlvb4j80hsk	2026-08-04	REMOTE		2026-10-28 11:31:37.821285
642dfc53-6694-4e87-bc34-6c6fa04a699e	1	cmryo42ek000fgnlvb4j80hsk	2026-08-05	OFFICE		2026-10-28 11:31:37.822094
2cefb4c5-59dd-456f-ab83-066cb8d6755c	1	cmryo42ek000fgnlvb4j80hsk	2026-08-06	REMOTE		2026-10-28 11:31:37.822929
7c3f6ec3-ae65-48af-b1d5-46338020fa31	1	cmryo42ek000fgnlvb4j80hsk	2026-08-07	OFFICE		2026-10-28 11:31:37.823735
882602e2-9252-47dd-8ff0-5e3d55b616b6	1	cmryo7spk0000gnk8tkbauba1	2026-08-03	OFFICE		2026-10-28 11:31:37.824666
6fe34a4d-ebdf-4dc2-95e4-7c08fcdec121	1	cmryo7spk0000gnk8tkbauba1	2026-08-04	OFFICE		2026-10-28 11:31:37.825352
0d9a5265-af47-4897-a277-446897106c3c	1	cmryo7spk0000gnk8tkbauba1	2026-08-05	REMOTE		2026-10-28 11:31:37.826186
0bc6c932-09ac-4d7a-9143-e0d55c483d9f	1	cmryo7spk0000gnk8tkbauba1	2026-08-06	OFFICE		2026-10-28 11:31:37.826972
814738ef-605c-4829-93e7-7981a552f5b5	1	cmryo7spk0000gnk8tkbauba1	2026-08-07	REMOTE		2026-10-28 11:31:37.827724
71ebd665-9c97-4667-8a92-550601653c77	1	cmrymq3ol0000gnf71bu5x88i	2026-08-03	OFFICE		2026-10-28 11:31:37.828469
baf43190-c883-4ca4-a887-9d55d122cfb0	1	cmrymq3ol0000gnf71bu5x88i	2026-08-04	OFFICE		2026-10-28 11:31:37.82916
e3c9878c-00b1-4bed-8d92-35e9425511a8	1	cmrymq3ol0000gnf71bu5x88i	2026-08-05	OFFICE		2026-10-28 11:31:37.829871
5cf0b895-eb03-437a-8edb-d08ac16fbba7	1	cmrymq3ol0000gnf71bu5x88i	2026-08-06	OFFICE		2026-10-28 11:31:37.830516
47a6a8aa-2daf-4ff6-928e-0e054a498f5b	1	cmrymq3ol0000gnf71bu5x88i	2026-08-07	LEAVE		2026-10-28 11:31:37.831145
ac3a9476-4ee8-4238-aa08-e21fc690f0a5	1	cmrymq3ol0000gnf71bu5x88i	2026-08-10	OFFICE		2026-10-28 11:31:37.831886
bca06741-5067-4de0-9da3-9e9df9e799c5	1	cmrymq3ol0000gnf71bu5x88i	2026-08-11	OFFICE		2026-10-28 11:31:37.83264
8f95cabf-8365-4d40-8194-6f6dc37867fd	1	cmrymq3ol0000gnf71bu5x88i	2026-08-12	OFFICE		2026-10-28 11:31:37.833375
0f70f3fc-569d-4953-977b-e2e9694a606a	1	cmrymq3ol0000gnf71bu5x88i	2026-08-13	OFFICE		2026-10-28 11:31:37.834187
a2be65e6-258d-448d-9c26-4cfe068d46e4	1	cmrymq3ol0000gnf71bu5x88i	2026-08-14	LEAVE		2026-10-28 11:31:37.835043
4692ef52-8855-4efc-b3d4-768220e37c51	1	cmrymq3ol0000gnf71bu5x88i	2026-08-17	OFFICE		2026-10-28 11:31:37.835739
547a3486-c884-4689-ac02-6673696e8fd3	1	cmrymq3ol0000gnf71bu5x88i	2026-08-18	OFFICE		2026-10-28 11:31:37.836378
cf2abb05-3d44-4f73-b544-e20463afcffb	1	cmrymq3ol0000gnf71bu5x88i	2026-08-19	OFFICE		2026-10-28 11:31:37.836973
6161d92d-8fe7-4cda-a8ae-260a46c97f27	1	cmrymq3ol0000gnf71bu5x88i	2026-08-20	OFFICE		2026-10-28 11:31:37.837768
febda3f5-af46-4920-bd1b-72cc108e59c1	1	cmrymq3ol0000gnf71bu5x88i	2026-08-21	LEAVE		2026-10-28 11:31:37.838514
bce7146a-0c5c-496a-b315-f3e6a3457717	1	cmrymq3ol0000gnf71bu5x88i	2026-08-24	OFFICE		2026-10-28 11:31:37.839228
ade2cbbc-050a-4115-84f6-ded7e1a06763	1	cmrymq3ol0000gnf71bu5x88i	2026-08-25	OFFICE		2026-10-28 11:31:37.840002
41c73ee3-1c87-4811-9f80-be0c38f9fc06	1	cmrymq3ol0000gnf71bu5x88i	2026-08-26	OFFICE		2026-10-28 11:31:37.840706
b76e4b4a-cf45-4529-b5b5-01b1ead4dc1f	1	cmrymq3ol0000gnf71bu5x88i	2026-08-27	OFFICE		2026-10-28 11:31:37.841457
885b8066-a88e-4c63-8dcb-8d6adc774437	1	cmrymq3ol0000gnf71bu5x88i	2026-08-28	LEAVE		2026-10-28 11:31:37.842067
0cdb55d6-b918-4dc8-a3d4-daaa0643db2b	1	cmryni4o40000gnsb0ce8ipf2	2026-08-03	REMOTE		2026-10-28 11:31:37.842699
acc53c97-593f-439b-9eed-61c0a5a0153b	1	cmryni4o40000gnsb0ce8ipf2	2026-08-04	OFFICE		2026-10-28 11:31:37.843437
17b7016f-85e4-41b6-9112-3ee97579f080	1	cmryni4o40000gnsb0ce8ipf2	2026-08-05	REMOTE		2026-10-28 11:31:37.844183
f1d607d2-0c59-4323-b523-3daf5e149708	1	cmryni4o40000gnsb0ce8ipf2	2026-08-06	OFFICE		2026-10-28 11:31:37.844952
ca7d4bc6-8119-435a-b1ec-9fcb7c816df1	1	cmryni4o40000gnsb0ce8ipf2	2026-08-07	OFFICE		2026-10-28 11:31:37.845685
fa0d75b1-2e59-4279-b768-b32f3cdda3a3	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-03	OFFICE		2026-10-28 11:31:37.846566
71badbbc-8d7d-4027-8660-9228e464b547	1	cmryo885d0001gnk8fyv9zhnk	2026-08-03	REMOTE		2026-10-28 11:31:37.847304
3ba88e39-10e5-4187-8266-439500ffe5ec	1	cmryo885d0001gnk8fyv9zhnk	2026-08-04	REMOTE		2026-10-28 11:31:37.84796
93faca13-c9b4-41b1-83af-5469e0db5f8e	1	cmryo885d0001gnk8fyv9zhnk	2026-08-05	OFFICE		2026-10-28 11:31:37.848596
90584a2b-d9f9-4523-a5df-f60d01a9cda6	1	cmryo885d0001gnk8fyv9zhnk	2026-08-06	OFFICE		2026-10-28 11:31:37.849416
d77228f0-d2fc-4a5a-b9bf-2573cb13fbf6	1	cmryo885d0001gnk8fyv9zhnk	2026-08-10	REMOTE		2026-10-28 11:31:37.850221
d339e053-1500-4b49-852a-d9e75a74b5b9	1	cmryo885d0001gnk8fyv9zhnk	2026-08-28	REMOTE		2026-10-28 11:31:37.851049
428a89b0-b489-4881-8f3b-a55a31c98e70	1	cmryo885d0001gnk8fyv9zhnk	2026-08-31	OFFICE		2026-10-28 11:31:37.851843
8fc0467c-e43e-4869-b62f-8960182c27d1	1	cmryo885d0001gnk8fyv9zhnk	2026-08-11	OFFICE		2026-10-28 11:31:37.852669
fccf6633-3636-47e0-a1b6-b771b0ec9200	1	cmryo885d0001gnk8fyv9zhnk	2026-08-12	REMOTE		2026-10-28 11:31:37.853472
aaefa560-74e8-4536-a163-3126d066c2d2	1	cmryo885d0001gnk8fyv9zhnk	2026-08-18	REMOTE		2026-10-28 11:31:37.854211
1c58e920-52e8-416b-9dae-5990245ec342	1	cmryo885d0001gnk8fyv9zhnk	2026-08-19	OFFICE		2026-10-28 11:31:37.854916
9b369d96-15d5-4f87-9c77-9c5acdf0756d	1	cmryo885d0001gnk8fyv9zhnk	2026-08-20	REMOTE		2026-10-28 11:31:37.855729
faf4308c-8256-45fa-9471-0d614f59768e	1	cmryo885d0001gnk8fyv9zhnk	2026-08-24	REMOTE		2026-10-28 11:31:37.856508
a18b5b84-f638-4814-a976-b1ae2840c15a	1	cmryo885d0001gnk8fyv9zhnk	2026-08-25	OFFICE		2026-10-28 11:31:37.8573
03a0a1a4-c656-46ce-8b57-4f55e041fe5d	1	cmryo885d0001gnk8fyv9zhnk	2026-08-26	REMOTE		2026-10-28 11:31:37.858194
547f29f3-cdef-4633-8922-d73516a23ec0	1	cmryo885d0001gnk8fyv9zhnk	2026-08-27	OFFICE		2026-10-28 11:31:37.858918
6da4d47a-7070-428f-84aa-fd94b9c49b78	1	cmryob3i00003gnk8h7vs2q8i	2026-08-04	OFFICE		2026-10-28 11:31:37.859672
e71fdd7a-cdf9-4161-8ce5-3f2004ca0e6e	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-03	REMOTE		2026-10-28 11:31:37.860324
f24ee8c9-1fcf-4e97-8aa3-4dc8b200e64f	1	cmryo5wpz000ggnlvfn48oath	2026-08-04	OFFICE		2026-10-28 11:31:37.860951
613c5764-9222-44e6-9a02-6e8e5885dfb3	1	cmryo5wpz000ggnlvfn48oath	2026-08-05	OFFICE		2026-10-28 11:31:37.861844
c7d698d7-8c9d-418f-a076-816e26774ff3	1	cmryo5wpz000ggnlvfn48oath	2026-08-07	REMOTE		2026-10-28 11:31:37.862572
e4040523-f97f-47b1-9393-0f19ace8dbc7	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-04	OFFICE		2026-10-28 11:31:37.863295
1acedaef-d313-4358-813b-a3adf04b00f7	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-04	OFFICE		2026-10-28 11:31:37.864029
8f80f833-0ce0-4d75-8928-4c1e71fb6e68	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-05	OFFICE		2026-10-28 11:31:37.864696
f1336ce1-88c7-4d01-a261-27be92571095	1	cmryni4o40000gnsb0ce8ipf2	2026-08-10	OFFICE		2026-10-28 11:31:37.86541
1a97275a-5022-438e-b258-ec261cb7bad8	1	cmryni4o40000gnsb0ce8ipf2	2026-08-11	REMOTE		2026-10-28 11:31:37.865998
c8ffd560-846b-475f-a672-21d2a670c76c	1	cmryo885d0001gnk8fyv9zhnk	2026-08-07	OFFICE		2026-10-28 11:31:37.866627
5f7436bb-ca49-4e39-8e40-af700eb512c1	1	cmryo885d0001gnk8fyv9zhnk	2026-08-17	OFFICE		2026-10-28 11:31:37.867415
96063696-eba6-4b8a-b083-e3c779058017	1	cmryo885d0001gnk8fyv9zhnk	2026-08-21	OFFICE		2026-10-28 11:31:37.868307
3441d77a-a616-46ba-b72f-55f96b8a344e	1	cmryob3i00003gnk8h7vs2q8i	2026-08-06	OFFICE		2026-10-28 11:31:37.869034
733ffcde-83a6-4ad5-98f0-346a688e6ee4	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-05	OFFICE		2026-10-28 11:31:37.869762
94c34128-55cb-4915-bd50-202489b74300	1	cmryo42ek000fgnlvb4j80hsk	2026-08-10	REMOTE		2026-10-28 11:31:37.870562
c351c370-77bb-4594-80a1-db0f66101576	1	cmryo42ek000fgnlvb4j80hsk	2026-08-11	OFFICE		2026-10-28 11:31:37.871382
cb1bde09-00b5-4f25-92a2-b7fd6619b188	1	cmryo42ek000fgnlvb4j80hsk	2026-08-12	REMOTE		2026-10-28 11:31:37.872027
19a4e340-f8d7-49ec-ab22-f26131db93e3	1	cmryo42ek000fgnlvb4j80hsk	2026-08-13	OFFICE		2026-10-28 11:31:37.872704
9f5a83b3-bfc1-4488-b614-45dedb4a035a	1	cmryo42ek000fgnlvb4j80hsk	2026-08-14	REMOTE		2026-10-28 11:31:37.873478
2f4235da-4f28-4c4b-a312-af7359b691da	1	cmryo885d0001gnk8fyv9zhnk	2026-08-14	REMOTE		2026-10-28 11:31:37.874302
190814c7-aa26-495f-acb0-96ffb2b212e3	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-06	OFFICE		2026-10-28 11:31:37.875105
fc827c29-7c0c-48fb-9a17-ae12aa233c9e	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-06	OFFICE		2026-10-28 11:31:37.8759
9138bf88-10f6-4167-9b89-11b87a91243d	1	cmryo5wpz000ggnlvfn48oath	2026-08-06	OFFICE		2026-10-28 11:31:37.876645
b8d02847-ecdc-4e0a-91de-e76aeadf7cab	1	cmryo7spk0000gnk8tkbauba1	2026-08-10	OFFICE		2026-10-28 11:31:37.877412
fd353999-0574-401e-913a-eb7a34d76982	1	cmryo7spk0000gnk8tkbauba1	2026-08-11	OFFICE		2026-10-28 11:31:37.878047
761e44b2-65c8-4f84-b49d-c88c62457377	1	cmryo7spk0000gnk8tkbauba1	2026-08-13	REMOTE		2026-10-28 11:31:37.878718
fd8c431c-0534-44ce-9de7-81caac28ff18	1	cmryo7spk0000gnk8tkbauba1	2026-08-14	LEAVE		2026-10-28 11:31:37.879595
2806ecd4-1151-4e0e-bfe7-b65b36b3fb37	1	cmryo7spk0000gnk8tkbauba1	2026-08-20	OFFICE		2026-10-28 11:31:37.880416
2db42124-9b2a-4567-9ee2-403fff2e74c6	1	cmryo7spk0000gnk8tkbauba1	2026-08-21	REMOTE		2026-10-28 11:31:37.881244
584d9e83-5f59-4438-a619-0b5ecb4d5502	1	cmryo7spk0000gnk8tkbauba1	2026-08-24	OFFICE		2026-10-28 11:31:37.88201
bc8c1553-3562-41aa-8f70-0f0ed0d9d937	1	cmryo7spk0000gnk8tkbauba1	2026-08-25	OFFICE		2026-10-28 11:31:37.882706
65049b2a-6452-435c-ae72-d4ddd65364ab	1	cmryo7spk0000gnk8tkbauba1	2026-08-27	OFFICE		2026-10-28 11:31:37.883519
03ed9632-6236-4978-b286-477727adc50f	1	cmryo7spk0000gnk8tkbauba1	2026-08-28	REMOTE		2026-10-28 11:31:37.884187
d30f6be4-db64-440d-9d50-c574576e8b61	1	cmryo7spk0000gnk8tkbauba1	2026-08-31	LEAVE		2026-10-28 11:31:37.884926
733def7b-fc17-4bcb-8c58-e01d0c90491f	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-07	REMOTE		2026-10-28 11:31:37.885666
b29464bc-b385-4b01-a123-e808fa5ebe69	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-07	OFFICE		2026-10-28 11:31:37.886403
452cdf4e-25c3-4d60-93d4-940b32e680ae	1	cmryni4o40000gnsb0ce8ipf2	2026-08-12	OFFICE		2026-10-28 11:31:37.887185
b5f6928f-759a-42ca-a526-125c629871e7	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-10	REMOTE		2026-10-28 11:31:37.887961
aa1924e1-b936-48ac-8a4b-e93c511a5e9a	1	cmryo3747000dgnlvd0i71bs1	2026-08-10	OFFICE		2026-10-28 11:31:37.888675
c6cf0f76-b300-4d31-a97c-a31263d9701c	1	cmryob3i00003gnk8h7vs2q8i	2026-08-10	OFFICE		2026-10-28 11:31:37.889402
03766f28-4c63-4e37-95c9-7da9488aaf3a	1	cmryob3i00003gnk8h7vs2q8i	2026-08-11	OFFICE		2026-10-28 11:31:37.890668
8b03f1a6-3fe9-4c37-8551-148fb829996f	1	cmryob3i00003gnk8h7vs2q8i	2026-08-12	REMOTE		2026-10-28 11:31:37.89133
5bf5cb81-5bbb-4f30-a924-6798d17d524d	1	cmryob3i00003gnk8h7vs2q8i	2026-08-13	OFFICE		2026-10-28 11:31:37.892413
9ff8b457-fec4-489b-8477-f9a06de83cd8	1	cmryob3i00003gnk8h7vs2q8i	2026-08-14	OFFICE		2026-10-28 11:31:37.893243
a2906250-4b29-4fee-8d2f-3fd00f0351c2	1	cmryo5wpz000ggnlvfn48oath	2026-08-10	OFFICE		2026-10-28 11:31:37.894075
a13de021-4335-45e6-ab41-461ef6330e04	1	cmryo5wpz000ggnlvfn48oath	2026-08-11	OFFICE		2026-10-28 11:31:37.894986
bc7caa4a-be2c-46b6-a4de-119210debb3d	1	cmryo5wpz000ggnlvfn48oath	2026-08-12	REMOTE		2026-10-28 11:31:37.895737
d4b58cba-170a-4998-8fab-601f8d27c70b	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-10	OFFICE		2026-10-28 11:31:37.89656
f26f2331-5b2f-4578-ab47-08203299bfc3	1	cmryo5wpz000ggnlvfn48oath	2026-08-13	OFFICE		2026-10-28 11:31:37.897372
46f9f0cc-d9f4-4968-8c61-6e0e5363c4ee	1	cmryo5wpz000ggnlvfn48oath	2026-08-14	REMOTE		2026-10-28 11:31:37.89803
1e41a74f-131a-4ea5-9b80-89f0cc4fa6af	1	cmryo885d0001gnk8fyv9zhnk	2026-08-13	OFFICE		2026-10-28 11:31:37.898835
ba5a9e5d-090a-4a13-b8ba-aa0614f00c02	1	cmryo7spk0000gnk8tkbauba1	2026-08-12	OFFICE		2026-10-28 11:31:37.899682
924fd530-6002-42d1-9422-e77c22c4cbad	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-11	OFFICE		2026-10-28 11:31:37.900494
6787745b-584a-4e8c-8a39-8df2a7b1c8aa	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-11	OFFICE		2026-10-28 11:31:37.901361
f64b17d7-cd38-48ce-a131-27dc4005669f	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-12	OFFICE		2026-10-28 11:31:37.902534
a96fac0f-0c2d-4a78-bedd-509bf07198c1	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-12	OFFICE		2026-10-28 11:31:37.903315
4ca8a809-884d-41d5-af92-c12e1e5893d3	1	cmryo7spk0000gnk8tkbauba1	2026-08-18	OFFICE		2026-10-28 11:31:37.904014
783a9fca-e13d-4145-9445-1a4108d2ab77	1	cmryo7spk0000gnk8tkbauba1	2026-08-19	REMOTE		2026-10-28 11:31:37.904658
7886dbe8-ee8b-4158-8108-b3bd738a9013	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-13	OFFICE		2026-10-28 11:31:37.905466
b391dac0-9ba3-40c0-a33f-d4b0608797d4	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-13	OFFICE		2026-10-28 11:31:37.906246
353d1349-b245-4352-9452-593b5a3c50e2	1	cmryob3i00003gnk8h7vs2q8i	2026-08-17	REMOTE		2026-10-28 11:31:37.906996
f547f2e9-a4e4-40e6-8570-3ef10c5690df	1	cmryob3i00003gnk8h7vs2q8i	2026-08-18	OFFICE		2026-10-28 11:31:37.90772
13a9b56d-2a06-4077-9a92-7563c2ebdc22	1	cmryob3i00003gnk8h7vs2q8i	2026-08-19	OFFICE		2026-10-28 11:31:37.908431
5ead42fd-aa3d-4a81-a74c-943bfb0cf996	1	cmryob3i00003gnk8h7vs2q8i	2026-08-20	REMOTE		2026-10-28 11:31:37.909197
63b26094-77bb-48e2-9060-cb99b9404209	1	cmryob3i00003gnk8h7vs2q8i	2026-08-21	OFFICE		2026-10-28 11:31:37.909886
0d975d5e-24ac-451b-b5a4-926d9a962951	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-14	REMOTE		2026-10-28 11:31:37.910577
579f71d7-c505-46f9-8224-5f593009879c	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-14	OFFICE		2026-10-28 11:31:37.911341
ec25333f-cd0c-4129-8012-0c193e1a1233	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-17	REMOTE		2026-10-28 11:31:37.912101
ba452834-84c3-4693-8961-f8701e2bf159	1	cmryo7spk0000gnk8tkbauba1	2026-08-17	OFFICE		2026-10-28 11:31:37.912833
bbcfd202-c17f-40b2-8589-fc50ad2aadc3	1	cmryni4o40000gnsb0ce8ipf2	2026-08-17	OFFICE		2026-10-28 11:31:37.913548
a0c3717c-9364-44a3-afdd-564a3c35a375	1	cmryo5wpz000ggnlvfn48oath	2026-08-17	OFFICE		2026-10-28 11:31:37.914255
c8769ffa-1118-4e1d-b40a-3138b6b5ba87	1	cmryo5wpz000ggnlvfn48oath	2026-08-18	REMOTE		2026-10-28 11:31:37.914998
1555ca02-3a05-4e6d-bb6b-58ffe876459d	1	cmryo5wpz000ggnlvfn48oath	2026-08-21	REMOTE		2026-10-28 11:31:37.915686
fe4ec235-ff64-4b41-a623-f5e9b88f5608	1	cmryo5wpz000ggnlvfn48oath	2026-08-20	OFFICE		2026-10-28 11:31:37.916377
53695db0-e974-4c4f-875e-81aa97785d7f	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-17	OFFICE		2026-10-28 11:31:37.917137
271d4ed6-8ef4-4717-9f90-b4e21c345b9f	1	cmryo42ek000fgnlvb4j80hsk	2026-08-17	OFFICE		2026-10-28 11:31:37.917921
e6879a12-b514-48f0-a516-ba1627a37ad5	1	cmryo42ek000fgnlvb4j80hsk	2026-08-18	REMOTE		2026-10-28 11:31:37.918669
07fd0a24-6469-4aea-ace3-fae21baaaf03	1	cmryo42ek000fgnlvb4j80hsk	2026-08-19	OFFICE		2026-10-28 11:31:37.919444
e4b689e2-78c0-4b84-a0ac-499eda143c4e	1	cmryo42ek000fgnlvb4j80hsk	2026-08-20	REMOTE		2026-10-28 11:31:37.920164
5d61988c-6a64-4e70-8ad8-d0d2aa50b15a	1	cmryo42ek000fgnlvb4j80hsk	2026-08-21	OFFICE		2026-10-28 11:31:37.920872
62dacb94-9e13-453b-9f2a-92d269a8f3d6	1	cmryo3lb0000egnlvmwvz63bt	2026-08-17	REMOTE		2026-10-28 11:31:37.921536
ed6e1b2b-6df8-4940-af6a-42bbc0680722	1	cmryo5wpz000ggnlvfn48oath	2026-08-19	OFFICE		2026-10-28 11:31:37.922247
14c4ce01-6c5e-4305-88de-d0e8b47a9296	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-18	OFFICE		2026-10-28 11:31:37.92303
49cf09d3-bd5c-4cc4-a185-39c4581e8565	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-18	OFFICE		2026-10-28 11:31:37.923817
fdf4edef-49a4-474d-9c1b-017d2fe3a7da	1	cmryni4o40000gnsb0ce8ipf2	2026-08-18	OFFICE		2026-10-28 11:31:37.924579
376f067a-40cd-4b3c-8bbf-24952f260785	1	cmryni4o40000gnsb0ce8ipf2	2026-08-19	REMOTE		2026-10-28 11:31:37.925475
da677c70-2516-462e-83de-20655795d1a1	1	cmryni4o40000gnsb0ce8ipf2	2026-08-20	LEAVE		2026-10-28 11:31:37.926219
2fa211ad-9ee7-4cf3-a711-937373b70016	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-24	LEAVE		2026-10-28 11:31:37.926958
9465fefe-d9c3-4cac-a5d6-511de092967c	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-25	LEAVE		2026-10-28 11:31:37.927982
c0a35972-dd9d-4fca-8123-3b24860594da	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-26	LEAVE		2026-10-28 11:31:37.928694
f0784323-2124-4b6f-a138-8b865e86c86a	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-27	LEAVE		2026-10-28 11:31:37.929465
2ce57b75-61d2-4615-bd13-0bdee5f76389	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-28	LEAVE		2026-10-28 11:31:37.930243
b9957a4e-6092-40b7-a33b-f1a46d2f7433	1	cmryo42ek000fgnlvb4j80hsk	2026-08-24	OFFICE		2026-10-28 11:31:37.931
f5b380d6-e4d5-4eb3-a8c7-25681fe8a8fe	1	cmryo42ek000fgnlvb4j80hsk	2026-08-25	REMOTE		2026-10-28 11:31:37.931734
85e0da8e-0051-466b-852f-8b128c24b33d	1	cmryo42ek000fgnlvb4j80hsk	2026-08-26	OFFICE		2026-10-28 11:31:37.93246
f0b62238-1045-422d-b995-84c7dbede9cd	1	cmryo42ek000fgnlvb4j80hsk	2026-08-27	REMOTE		2026-10-28 11:31:37.933218
19287e02-7a35-4da1-aabb-e411a37feba0	1	cmryo42ek000fgnlvb4j80hsk	2026-08-28	OFFICE		2026-10-28 11:31:37.933878
41a28d6e-95dd-4c13-859b-12613d443f88	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-19	OFFICE		2026-10-28 11:31:37.934534
d497341c-e9c7-4e27-9e87-64194362e1d9	1	cmryo5wpz000ggnlvfn48oath	2026-08-24	OFFICE		2026-10-28 11:31:37.935276
bda4c69a-bbbf-4838-a07b-0f7dda49d1b9	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-19	OFFICE		2026-10-28 11:31:37.936043
0d22e52a-6331-4c71-8a88-b207697ea23a	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-20	LEAVE		2026-10-28 11:31:37.936901
482d4e03-7211-43e6-a496-704566ebb5af	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-21	LEAVE		2026-10-28 11:31:37.937806
ea3e4c45-9296-4941-8ff1-6a8d5c5b1410	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-20	REMOTE		2026-10-28 11:31:37.938685
752d2af0-97c6-44a0-a389-080f1ca6d149	1	cmryni4o40000gnsb0ce8ipf2	2026-08-21	LEAVE		2026-10-28 11:31:37.939425
c7c5db3c-e285-4a17-8df4-51d9e8cb9bbe	1	cmryo7spk0000gnk8tkbauba1	2026-09-01	LEAVE		2026-10-28 11:31:37.940105
b8ca769b-8f9a-4ee9-8bb8-265620339bfb	1	cmryo7spk0000gnk8tkbauba1	2026-09-02	LEAVE		2026-10-28 11:31:37.94074
6ebcf903-74f4-466c-97bd-8c0e9f8ccd8e	1	cmryo7spk0000gnk8tkbauba1	2026-09-03	LEAVE		2026-10-28 11:31:37.941501
7236e391-ae6a-42ff-a4e6-391ebad58b06	1	cmryo7spk0000gnk8tkbauba1	2026-09-04	LEAVE		2026-10-28 11:31:37.942285
146335e4-05f6-42c3-a3cc-61d02e52ee72	1	cmrynrhe0000wgnwhix3mv84d	2026-08-20	OFFICE		2026-10-28 11:31:37.943064
e597c091-d121-493f-9df4-f99af88d6421	1	cmrynrhe0000wgnwhix3mv84d	2026-08-24	OFFICE		2026-10-28 11:31:37.943833
45bd30f5-06b3-418b-bad8-293e2bed61ad	1	cmrynrhe0000wgnwhix3mv84d	2026-08-25	REMOTE		2026-10-28 11:31:37.944561
45efde6f-7923-4070-8513-d67b9a22466d	1	cmrynrhe0000wgnwhix3mv84d	2026-08-26	OFFICE		2026-10-28 11:31:37.945252
69bc54a2-a3a5-42f8-a4a0-6b57a79f6656	1	cmrynrhe0000wgnwhix3mv84d	2026-08-27	REMOTE		2026-10-28 11:31:37.946236
52a41897-a727-4dad-b474-d34d6fa10713	1	cmrynrhe0000wgnwhix3mv84d	2026-08-28	OFFICE		2026-10-28 11:31:37.947305
cfb4e152-f551-4e4f-bbff-32fa740cff7b	1	cmryni4o40000gnsb0ce8ipf2	2026-08-13	OFFICE		2026-10-28 11:31:37.948116
fc0cfed3-9875-4ef6-9243-fac5d3b61f66	1	cmryni4o40000gnsb0ce8ipf2	2026-08-14	REMOTE		2026-10-28 11:31:37.948913
49203dd9-44b4-4980-900e-6d5d90f68b87	1	cmryni4o40000gnsb0ce8ipf2	2026-08-24	OFFICE		2026-10-28 11:31:37.949741
b824a74c-5128-4248-8ff8-800453757e1a	1	cmryob3i00003gnk8h7vs2q8i	2026-08-24	OFFICE		2026-10-28 11:31:37.950616
f3446a21-f3a2-4b90-bbea-5be8967e3cdc	1	cmryob3i00003gnk8h7vs2q8i	2026-08-25	REMOTE		2026-10-28 11:31:37.951375
b1608fe6-268c-48f7-8c29-a42497ebdb91	1	cmryob3i00003gnk8h7vs2q8i	2026-08-26	OFFICE		2026-10-28 11:31:37.952261
d2a7c8b1-19a2-4b38-8244-abe9d5e23711	1	cmryob3i00003gnk8h7vs2q8i	2026-08-27	REMOTE		2026-10-28 11:31:37.95306
31453977-4b7f-4d4f-a42c-31778c0d6555	1	cmryob3i00003gnk8h7vs2q8i	2026-08-28	OFFICE		2026-10-28 11:31:37.95404
71c67e87-cc59-4d9c-b8a1-2a9f89981ce8	1	cmryni4o40000gnsb0ce8ipf2	2026-08-25	REMOTE		2026-10-28 11:31:37.954937
90c83573-0286-46e0-b9c2-89348b223492	1	cmryni4o40000gnsb0ce8ipf2	2026-08-27	REMOTE		2026-10-28 11:31:37.95582
ba1ccd68-1ab9-460f-ab2e-9060a1ac423f	1	cmryni4o40000gnsb0ce8ipf2	2026-08-28	REMOTE		2026-10-28 11:31:37.956887
9f392786-73a4-40e1-a7c1-4807b9dadb3e	1	cmryni4o40000gnsb0ce8ipf2	2026-08-31	OFFICE		2026-10-28 11:31:37.958083
24315dfd-8987-4664-a3c7-7671adad3703	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-24	REMOTE		2026-10-28 11:31:37.958882
c3a324f5-c42e-4fa9-afab-5390ed9851a4	1	cmryni4o40000gnsb0ce8ipf2	2026-08-26	OFFICE		2026-10-28 11:31:37.959632
4027855c-0bdd-4112-bbb4-3110970e63f7	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-25	OFFICE		2026-10-28 11:31:37.960653
f0b09204-398d-477d-8b63-1e0887866c17	1	cmryo7spk0000gnk8tkbauba1	2026-08-26	OFFICE		2026-10-28 11:31:37.961443
05056423-f8b9-457c-97fd-e32caad3ba81	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-26	OFFICE		2026-10-28 11:31:37.962406
2f14ec65-6b7d-4216-b5f0-03a56aa0ba2d	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-27	OFFICE		2026-10-28 11:31:37.963342
15770175-0189-48ff-af56-03e7fad20afa	1	cmryo3747000dgnlvd0i71bs1	2026-08-31	OFFICE		2026-10-28 11:31:37.964248
f3e501d6-3fd1-4094-a8c7-d8ad55bef01e	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-28	OFFICE		2026-10-28 11:31:37.96512
8fa0d4dd-0b5a-4fba-a283-c16630651a77	1	cmryo0m5e0002gnlvuqurwjjz	2026-08-31	REMOTE		2026-10-28 11:31:37.965851
15c8e003-9bf9-4725-90f8-9e0957841789	1	cmryni4o40000gnsb0ce8ipf2	2026-09-01	REMOTE		2026-10-28 11:31:37.966582
7fe0a75a-d6a1-4378-ab3e-b9e0478f7584	1	cmrymq3ol0000gnf71bu5x88i	2026-09-01	OFFICE		2026-10-28 11:31:37.967304
b61922bc-6609-4160-8ab0-e096f1426b49	1	cmrymq3ol0000gnf71bu5x88i	2026-09-02	OFFICE		2026-10-28 11:31:37.968011
99d43de9-b5ce-46e3-ae60-39065e919b45	1	cmrymq3ol0000gnf71bu5x88i	2026-09-03	OFFICE		2026-10-28 11:31:37.968771
b012644a-9004-4e47-8316-282034e9414f	1	cmrymq3ol0000gnf71bu5x88i	2026-09-04	LEAVE		2026-10-28 11:31:37.969528
9105b359-18af-467a-89ef-220b37827767	1	cmrymq3ol0000gnf71bu5x88i	2026-09-07	OFFICE		2026-10-28 11:31:37.970298
da955572-8236-40c4-9b2b-5a84c102c226	1	cmrymq3ol0000gnf71bu5x88i	2026-09-08	REMOTE		2026-10-28 11:31:37.971071
97858168-77d5-44a7-9735-45f40e2faf2b	1	cmrymq3ol0000gnf71bu5x88i	2026-09-09	OFFICE		2026-10-28 11:31:37.971807
580c5278-799d-4ea8-aaf8-8738f49c71ce	1	cmrymq3ol0000gnf71bu5x88i	2026-09-10	OFFICE		2026-10-28 11:31:37.972567
08f981fe-bd15-4305-a7ca-121928543733	1	cmrymq3ol0000gnf71bu5x88i	2026-09-14	LEAVE		2026-10-28 11:31:37.973331
d9f02f87-24b9-42b9-acc0-e82ce6112c02	1	cmrymq3ol0000gnf71bu5x88i	2026-09-15	OFFICE		2026-10-28 11:31:37.973964
5c8c8a7e-3fdf-41bd-ba9b-f053e7797e4b	1	cmrymq3ol0000gnf71bu5x88i	2026-09-16	OFFICE		2026-10-28 11:31:37.974957
ce58a37c-4d21-47b7-bee7-f6f75a6ff6b4	1	cmrymq3ol0000gnf71bu5x88i	2026-09-17	OFFICE		2026-10-28 11:31:37.975726
26dfdd6a-9ede-470f-8fca-c652690ad19d	1	cmrymq3ol0000gnf71bu5x88i	2026-09-21	LEAVE		2026-10-28 11:31:37.976593
f172e465-9c59-465d-a9a7-0c83752f2fdc	1	cmrymq3ol0000gnf71bu5x88i	2026-09-22	OFFICE		2026-10-28 11:31:37.977406
c5576317-2a0f-493f-8b96-897787026d13	1	cmrymq3ol0000gnf71bu5x88i	2026-09-23	OFFICE		2026-10-28 11:31:37.978235
aa9f2075-c497-4f95-b7b6-991bd45ffffe	1	cmrymq3ol0000gnf71bu5x88i	2026-09-24	OFFICE		2026-10-28 11:31:37.979064
768914a4-53e7-42db-a5ed-938bd092030a	1	cmrymq3ol0000gnf71bu5x88i	2026-09-28	OFFICE		2026-10-28 11:31:37.979853
b92ae6a7-ff1f-41e4-a354-8a4d4d73f572	1	cmrymq3ol0000gnf71bu5x88i	2026-09-29	OFFICE		2026-10-28 11:31:37.980619
7fe40913-5e10-446d-8752-be6f28ba8b43	1	cmryo9e3s0002gnk8g4kecz0u	2026-08-31	OFFICE		2026-10-28 11:31:37.981643
5177cb44-922e-49e7-8d61-4b6a21cf524d	1	cmryo42ek000fgnlvb4j80hsk	2026-08-31	REMOTE		2026-10-28 11:31:37.982508
794c22fe-40be-40e5-af23-744e19f9e2a8	1	cmryo42ek000fgnlvb4j80hsk	2026-09-01	OFFICE		2026-10-28 11:31:37.98335
28ea9055-1850-458d-b1d4-7f61fc7ea730	1	cmryo42ek000fgnlvb4j80hsk	2026-09-02	REMOTE		2026-10-28 11:31:37.984086
7475e1db-0727-4bd4-bf15-b19bc0ab4e47	1	cmryo42ek000fgnlvb4j80hsk	2026-09-03	OFFICE		2026-10-28 11:31:37.984844
ad556365-54d4-433d-95d0-3200df23c89c	1	cmryo42ek000fgnlvb4j80hsk	2026-09-04	REMOTE		2026-10-28 11:31:37.985623
26407e37-df42-4103-949a-ca0328e62731	1	cmryob3i00003gnk8h7vs2q8i	2026-08-31	REMOTE		2026-10-28 11:31:37.986336
e27cf3c4-5047-4183-97af-4fde45cf65b9	1	cmryob3i00003gnk8h7vs2q8i	2026-09-01	REMOTE		2026-10-28 11:31:37.986965
a28c3e86-beec-4117-a6f7-f7b7afa77ac0	1	cmryob3i00003gnk8h7vs2q8i	2026-09-02	OFFICE		2026-10-28 11:31:37.987757
5777f211-6a8e-44dd-bc93-e44c6681a95d	1	cmryob3i00003gnk8h7vs2q8i	2026-09-04	OFFICE		2026-10-28 11:31:37.988624
da8b9151-6027-4287-aea3-e62397411b20	1	cmryo5wpz000ggnlvfn48oath	2026-08-25	REMOTE		2026-10-28 11:31:37.98957
7b41de9b-610a-401b-947c-6fa35cbb0481	1	cmryo5wpz000ggnlvfn48oath	2026-08-27	REMOTE		2026-10-28 11:31:37.990415
de7bc182-33e5-4a39-9f4c-6c31a2b088fd	1	cmryo5wpz000ggnlvfn48oath	2026-08-26	OFFICE		2026-10-28 11:31:37.991392
1ecdf06c-bd26-4a51-9263-578390b68043	1	cmryo5wpz000ggnlvfn48oath	2026-08-28	OFFICE		2026-10-28 11:31:37.992721
49da368f-655b-4aca-8088-56769fa1585d	1	cmryo5wpz000ggnlvfn48oath	2026-08-31	OFFICE		2026-10-28 11:31:37.993524
b78e160d-1d0c-4acc-8424-a223766ee741	1	cmryo5wpz000ggnlvfn48oath	2026-09-01	OFFICE		2026-10-28 11:31:37.994369
814b5b2f-03fe-4b4e-ae37-281f6d925d11	1	cmryo5wpz000ggnlvfn48oath	2026-09-02	REMOTE		2026-10-28 11:31:37.995297
20e23704-3ecd-4138-a906-5719ba0f5523	1	cmryo5wpz000ggnlvfn48oath	2026-09-03	OFFICE		2026-10-28 11:31:37.996188
fb5ad4f4-041d-4c40-ac03-8ef544a56c48	1	cmryo5wpz000ggnlvfn48oath	2026-09-04	REMOTE		2026-10-28 11:31:37.997006
fd105af0-1070-454e-aa32-43d4cc8157e7	1	cmrynrhe0000wgnwhix3mv84d	2026-09-01	OFFICE		2026-10-28 11:31:37.997862
bb617ae9-675a-4896-8997-b43f750c0dc4	1	cmrynrhe0000wgnwhix3mv84d	2026-09-02	REMOTE		2026-10-28 11:31:37.998618
34b0e69e-7231-4000-b75b-1495690ff2f5	1	cmrynrhe0000wgnwhix3mv84d	2026-09-07	OFFICE		2026-10-28 11:31:37.999386
92d11c39-6956-4404-a2f0-2abbdbe8edb7	1	cmrynrhe0000wgnwhix3mv84d	2026-09-08	REMOTE		2026-10-28 11:31:38.000044
1b324274-48e5-4f7d-8f10-dc40b82f33bd	1	cmrynrhe0000wgnwhix3mv84d	2026-09-09	OFFICE		2026-10-28 11:31:38.000789
f30e1ec0-26e5-42b3-ba36-6e4369313222	1	cmrynrhe0000wgnwhix3mv84d	2026-09-10	REMOTE		2026-10-28 11:31:38.002408
103c8d5b-c8ea-4dc2-888c-767b995d7a50	1	cmrynrhe0000wgnwhix3mv84d	2026-09-11	OFFICE		2026-10-28 11:31:38.003215
2ddabb0b-5138-4ebf-9649-7fb0fa0749f0	1	cmrynrhe0000wgnwhix3mv84d	2026-09-14	REMOTE		2026-10-28 11:31:38.004311
e17e96b1-c142-4f0a-b65b-24989b6521fa	1	cmrynrhe0000wgnwhix3mv84d	2026-09-15	OFFICE		2026-10-28 11:31:38.005154
e7a7337f-2979-46a3-ba98-1d8c27a9ca56	1	cmrynrhe0000wgnwhix3mv84d	2026-09-16	REMOTE		2026-10-28 11:31:38.005891
2ee395e5-89a4-495d-9e00-e8d0c1927b32	1	cmrynrhe0000wgnwhix3mv84d	2026-09-23	OFFICE		2026-10-28 11:31:38.006642
80b9bfe3-fee7-450c-b330-d7c3084b522f	1	cmrynrhe0000wgnwhix3mv84d	2026-09-25	OFFICE		2026-10-28 11:31:38.007415
1fb11150-6003-4b68-a1cf-123eebb3bfde	1	cmrynrhe0000wgnwhix3mv84d	2026-09-29	OFFICE		2026-10-28 11:31:38.008226
848737bd-1c68-4058-938d-93c58e50a0d4	1	cmrynrhe0000wgnwhix3mv84d	2026-09-21	OFFICE		2026-10-28 11:31:38.009069
8dfa4cff-70c5-46cf-a9ae-ddade8b21c4e	1	cmrynrhe0000wgnwhix3mv84d	2026-09-22	REMOTE		2026-10-28 11:31:38.010049
f7bc8ae8-c84a-4314-a2c9-7f3505efe980	1	cmrynrhe0000wgnwhix3mv84d	2026-09-24	REMOTE		2026-10-28 11:31:38.010895
19bf45bf-6507-4818-9456-35d838300a6e	1	cmrynrhe0000wgnwhix3mv84d	2026-09-28	REMOTE		2026-10-28 11:31:38.011689
dbdc9f0d-a12a-4692-8b45-395b0c0cd946	1	cmrynrhe0000wgnwhix3mv84d	2026-09-30	REMOTE		2026-10-28 11:31:38.012451
36ca2c53-569b-4e6f-8a67-682fc396163b	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-01	OFFICE		2026-10-28 11:31:38.01315
02f3ade6-a4c3-4e80-b16b-a282c2f3db78	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-02	OFFICE		2026-10-28 11:31:38.01388
5790eeb1-772f-4c2a-9f17-4ddcc52be9a9	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-03	REMOTE		2026-10-28 11:31:38.014617
e3ece7f3-581b-44d3-bd08-75d12f5bf407	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-04	REMOTE		2026-10-28 11:31:38.015483
9ffae2bc-fe84-427a-ad05-80a1ab641e20	1	cmryo885d0001gnk8fyv9zhnk	2026-09-01	REMOTE		2026-10-28 11:31:38.016228
9ef4586c-db2d-4584-aec1-537ff4a30cef	1	cmryo885d0001gnk8fyv9zhnk	2026-09-02	OFFICE		2026-10-28 11:31:38.017037
e031a841-e88e-48cc-a28c-2b03a9c71f59	1	cmryo885d0001gnk8fyv9zhnk	2026-09-03	REMOTE		2026-10-28 11:31:38.017798
75a5693b-13ed-45fa-8919-d0a22dc74bed	1	cmryo885d0001gnk8fyv9zhnk	2026-09-04	OFFICE		2026-10-28 11:31:38.018512
1eb2188a-d706-4850-aea3-cc6320dde4fc	1	cmryni4o40000gnsb0ce8ipf2	2026-09-03	OFFICE		2026-10-28 11:31:38.019293
1b4d3d39-2f5f-44db-b2f4-4dbe21a201c5	1	cmryo885d0001gnk8fyv9zhnk	2026-09-07	LEAVE		2026-10-28 11:31:38.019945
2a7300cb-5d90-468a-b779-3a767097c42e	1	cmryo885d0001gnk8fyv9zhnk	2026-09-08	LEAVE		2026-10-28 11:31:38.020657
59570c9e-ffef-4231-a222-2b003175f93d	1	cmryo885d0001gnk8fyv9zhnk	2026-09-09	LEAVE		2026-10-28 11:31:38.021409
57ee460f-fcaa-4523-89d9-78fdfe92f062	1	cmryo885d0001gnk8fyv9zhnk	2026-09-10	LEAVE		2026-10-28 11:31:38.022197
354da572-35d6-4f31-9902-2d9709331a17	1	cmryo885d0001gnk8fyv9zhnk	2026-09-11	LEAVE		2026-10-28 11:31:38.022961
2c2e0a90-66f4-4b3c-9bd6-267b8125907f	1	cmryo885d0001gnk8fyv9zhnk	2026-09-14	REMOTE		2026-10-28 11:31:38.023947
4da859ef-16e4-4bcb-bd11-b0b838a1eff3	1	cmryo885d0001gnk8fyv9zhnk	2026-09-16	OFFICE		2026-10-28 11:31:38.024725
8c442c03-435a-424d-ad45-de43764d4dee	1	cmryo885d0001gnk8fyv9zhnk	2026-09-17	REMOTE		2026-10-28 11:31:38.0256
9d8d1ce8-ee94-4296-81b5-3a8be7b261ee	1	cmryo885d0001gnk8fyv9zhnk	2026-09-18	OFFICE		2026-10-28 11:31:38.026304
a5ff6b9e-2889-405b-920c-d5a00831e9b3	1	cmryo885d0001gnk8fyv9zhnk	2026-09-21	REMOTE		2026-10-28 11:31:38.027082
f0449b4f-ad5a-4a6f-b3a7-faae7688ab68	1	cmryo885d0001gnk8fyv9zhnk	2026-09-22	OFFICE		2026-10-28 11:31:38.027864
a410764f-0f26-4c19-b66c-2b0443f4b99f	1	cmryo885d0001gnk8fyv9zhnk	2026-09-23	REMOTE		2026-10-28 11:31:38.028633
1659f8ee-7b99-4699-98a9-920493cdf258	1	cmryo885d0001gnk8fyv9zhnk	2026-09-24	OFFICE		2026-10-28 11:31:38.029418
743410cc-8b4b-4401-8660-8b8fe6aafd79	1	cmryo885d0001gnk8fyv9zhnk	2026-09-28	REMOTE		2026-10-28 11:31:38.030253
dec1b474-69a6-468a-a947-def0f6fa22b8	1	cmryo885d0001gnk8fyv9zhnk	2026-09-30	REMOTE		2026-10-28 11:31:38.031044
1105737d-7ad4-45bb-bcb2-9cb0f8076ece	1	cmryo3747000dgnlvd0i71bs1	2026-09-01	OFFICE		2026-10-28 11:31:38.031754
8007fd41-796b-4e2d-a863-d6e3a6021d5a	1	cmryo3747000dgnlvd0i71bs1	2026-09-02	OFFICE		2026-10-28 11:31:38.032561
0270ab7e-a5f3-4501-8f54-8c44afe5efb6	1	cmryo3747000dgnlvd0i71bs1	2026-09-03	OFFICE		2026-10-28 11:31:38.033285
8e2d5c32-dd3e-4af6-b9bf-b836df9076bd	1	cmryo3747000dgnlvd0i71bs1	2026-09-04	REMOTE		2026-10-28 11:31:38.034024
5b482bed-a34f-4498-a454-c5b9ca6cdd34	1	cmryo3747000dgnlvd0i71bs1	2026-09-07	LEAVE		2026-10-28 11:31:38.034805
7dcba1e3-6ab7-4948-b305-0712d35cb4b7	1	cmryo3747000dgnlvd0i71bs1	2026-09-08	LEAVE		2026-10-28 11:31:38.035537
30a5232e-5966-4937-ae86-8fcc210727c3	1	cmryo3747000dgnlvd0i71bs1	2026-09-09	OFFICE		2026-10-28 11:31:38.036328
2162757a-6d0d-4bcc-9db9-7f6eb2ec6fd7	1	cmryo3747000dgnlvd0i71bs1	2026-09-10	REMOTE		2026-10-28 11:31:38.037046
43c314ae-1744-49a7-921e-34b64c758716	1	cmryo3747000dgnlvd0i71bs1	2026-09-11	OFFICE		2026-10-28 11:31:38.037788
3c0c97e1-41c8-4676-b869-da0f92c00561	1	cmryo3747000dgnlvd0i71bs1	2026-09-14	REMOTE		2026-10-28 11:31:38.03846
aa5725dc-2932-44e7-8178-caf7863cc257	1	cmryo3747000dgnlvd0i71bs1	2026-09-15	OFFICE		2026-10-28 11:31:38.039248
0638f4eb-841a-4d16-9cf5-7a596994c330	1	cmryo3747000dgnlvd0i71bs1	2026-09-16	OFFICE		2026-10-28 11:31:38.040165
7bde614d-4471-44ed-b9b3-f5468fd76b48	1	cmryo3747000dgnlvd0i71bs1	2026-09-17	OFFICE		2026-10-28 11:31:38.041058
96f1c4b4-79fb-4513-8fb0-83779d785f69	1	cmryo3747000dgnlvd0i71bs1	2026-09-18	OFFICE		2026-10-28 11:31:38.041902
087854ec-4b64-45fa-b2ae-be95d66f527f	1	cmryo3747000dgnlvd0i71bs1	2026-09-21	REMOTE		2026-10-28 11:31:38.042791
5e713a7c-f17e-426e-8539-90570e138a25	1	cmryo3747000dgnlvd0i71bs1	2026-09-22	OFFICE		2026-10-28 11:31:38.043606
ff4d5e62-0ae7-44b4-9d61-96fef9d3973b	1	cmryo3747000dgnlvd0i71bs1	2026-09-23	OFFICE		2026-10-28 11:31:38.044358
2eb369f5-ec0f-485a-9e01-17d879cfe2a0	1	cmryo3747000dgnlvd0i71bs1	2026-09-24	OFFICE		2026-10-28 11:31:38.045746
e9450765-821f-40a8-9a14-33f7e318cba2	1	cmryo3747000dgnlvd0i71bs1	2026-09-25	OFFICE		2026-10-28 11:31:38.04657
0803868a-69a6-4e48-8b14-7f2b1d9f633c	1	cmryo3747000dgnlvd0i71bs1	2026-09-29	REMOTE		2026-10-28 11:31:38.04741
f28ad57a-f457-4acb-ad6d-ce91dee097da	1	cmryo3747000dgnlvd0i71bs1	2026-09-30	OFFICE		2026-10-28 11:31:38.048231
05878081-ca66-409f-a30c-1925b3f286c4	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-01	OFFICE		2026-10-28 11:31:38.049041
a3f18e02-045b-40df-ba66-cefebfe9336c	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-02	OFFICE		2026-10-28 11:31:38.050026
5f690e90-c9da-4fb7-947a-168e8301cb3b	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-03	OFFICE		2026-10-28 11:31:38.050858
f997a286-3fe3-4b7e-80d0-8ecd47cd5500	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-04	OFFICE		2026-10-28 11:31:38.051607
2dfa59ad-6245-4236-beb8-e58ea1634db5	1	cmryob3i00003gnk8h7vs2q8i	2026-09-03	OFFICE		2026-10-28 11:31:38.052314
aade8cf9-26b6-47cb-b965-cb5f6d711917	1	cmryni4o40000gnsb0ce8ipf2	2026-09-02	REMOTE		2026-10-28 11:31:38.052998
17342640-07c1-4ea6-be79-27cd389b7bb7	1	cmryni4o40000gnsb0ce8ipf2	2026-09-04	OFFICE		2026-10-28 11:31:38.053813
23e95720-89e2-43a7-8d6d-77c03b97e588	1	cmryo7spk0000gnk8tkbauba1	2026-09-07	OFFICE		2026-10-28 11:31:38.05469
68f3b9af-686c-4378-b75c-ec5f25780ea4	1	cmryo7spk0000gnk8tkbauba1	2026-09-08	OFFICE		2026-10-28 11:31:38.055592
fcbd8a98-19f5-4688-a310-f8e3513429c7	1	cmryo7spk0000gnk8tkbauba1	2026-09-09	OFFICE		2026-10-28 11:31:38.056458
c282afeb-1937-4107-8fd1-14ddf3b12fda	1	cmryo7spk0000gnk8tkbauba1	2026-09-10	OFFICE		2026-10-28 11:31:38.057406
2931b85f-4d9d-4c85-acb7-addc8f6c8f81	1	cmryo7spk0000gnk8tkbauba1	2026-09-11	REMOTE		2026-10-28 11:31:38.058196
59343e1f-cf35-4642-90fd-0846ceb8415f	1	cmryo7spk0000gnk8tkbauba1	2026-09-14	OFFICE		2026-10-28 11:31:38.059253
6a5efcb2-7e2a-457d-b1ab-6d8a863237c4	1	cmryo7spk0000gnk8tkbauba1	2026-09-15	OFFICE		2026-10-28 11:31:38.060059
cb5f3bd6-b0a1-4cc3-be52-b11b3ecdc43d	1	cmryo7spk0000gnk8tkbauba1	2026-09-17	REMOTE		2026-10-28 11:31:38.060956
80336129-e2a0-4039-a9c8-1bce8287ede6	1	cmryo7spk0000gnk8tkbauba1	2026-09-16	OFFICE		2026-10-28 11:31:38.06184
d6229c5b-c204-4204-a1d0-7f274580a481	1	cmryo42ek000fgnlvb4j80hsk	2026-09-07	OFFICE		2026-10-28 11:31:38.062708
eb64e0d2-43d3-40e8-9fd0-d4bb46e71c70	1	cmryo42ek000fgnlvb4j80hsk	2026-09-08	REMOTE		2026-10-28 11:31:38.064023
cc99da45-2587-40a5-a435-d203687a36fe	1	cmryo42ek000fgnlvb4j80hsk	2026-09-09	OFFICE		2026-10-28 11:31:38.064903
2b99c586-43e4-44d6-90ea-e2467dc9b559	1	cmryo42ek000fgnlvb4j80hsk	2026-09-10	REMOTE		2026-10-28 11:31:38.065688
74938d7c-9148-4a4f-8e04-e41f521a4f41	1	cmryo42ek000fgnlvb4j80hsk	2026-09-11	OFFICE		2026-10-28 11:31:38.066425
d909619b-207a-4987-bc98-7cc66e967567	1	cmryo42ek000fgnlvb4j80hsk	2026-09-14	REMOTE		2026-10-28 11:31:38.067231
558a1503-1705-4df7-90d2-2c64ffc34fe5	1	cmryo42ek000fgnlvb4j80hsk	2026-09-15	OFFICE		2026-10-28 11:31:38.068208
bbe59cac-96e8-4bdd-85b9-586cfdd26e32	1	cmryo42ek000fgnlvb4j80hsk	2026-09-16	REMOTE		2026-10-28 11:31:38.069162
1e65d126-6ef1-4ad1-b9d0-cb317b4fc69f	1	cmryo42ek000fgnlvb4j80hsk	2026-09-17	REMOTE		2026-10-28 11:31:38.070242
c7a5961e-c99e-4308-865c-7d9f35b8442b	1	cmryob3i00003gnk8h7vs2q8i	2026-09-08	LEAVE		2026-10-28 11:31:38.071189
ba06ee4c-773e-4483-b6a5-08b919396565	1	cmryob3i00003gnk8h7vs2q8i	2026-09-07	LEAVE		2026-10-28 11:31:38.072021
55dc830a-eb8e-483f-956d-e72c87b1dd6b	1	cmryob3i00003gnk8h7vs2q8i	2026-09-09	LEAVE		2026-10-28 11:31:38.072837
23231480-b73a-416d-9eea-07cfc8b450f2	1	cmryob3i00003gnk8h7vs2q8i	2026-09-10	LEAVE		2026-10-28 11:31:38.0736
1fbfe54f-da45-4a9e-9dd1-f96ebf308fee	1	cmryob3i00003gnk8h7vs2q8i	2026-09-11	LEAVE		2026-10-28 11:31:38.074318
febdddb9-8857-42c8-83a8-719b1741a362	1	cmryni4o40000gnsb0ce8ipf2	2026-09-07	OFFICE		2026-10-28 11:31:38.075116
ef4392d7-e9b1-4ce1-bd92-4d7770dc0851	1	cmryni4o40000gnsb0ce8ipf2	2026-09-08	OFFICE		2026-10-28 11:31:38.075901
55eaeedd-1419-4d75-85a0-6213955e3226	1	cmryni4o40000gnsb0ce8ipf2	2026-09-09	REMOTE		2026-10-28 11:31:38.07669
0cbc3938-a881-48e9-9fb9-d8bce918b505	1	cmryni4o40000gnsb0ce8ipf2	2026-09-10	OFFICE		2026-10-28 11:31:38.077463
61c681f6-f0a2-4387-b362-e84ddfd446a7	1	cmryni4o40000gnsb0ce8ipf2	2026-09-11	REMOTE		2026-10-28 11:31:38.078217
ec88e6af-f392-48da-bd76-976f3fad2834	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-07	OFFICE		2026-10-28 11:31:38.07892
4a2f7c86-9fc5-4200-834a-3ee33afcfaa4	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-08	OFFICE		2026-10-28 11:31:38.079621
4e0df206-2fe3-40ec-8d75-5d2dce899a69	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-09	OFFICE		2026-10-28 11:31:38.080262
ecdab3ca-4e60-482b-975d-0e78b013eaaa	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-10	REMOTE		2026-10-28 11:31:38.081102
f936e0dd-9f8e-43f1-8a4b-dad3611da106	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-11	REMOTE		2026-10-28 11:31:38.081873
925b400e-6f3a-446c-a655-a79aa72f737a	1	cmryo5wpz000ggnlvfn48oath	2026-09-07	OFFICE		2026-10-28 11:31:38.083093
2702665b-a7a4-4c05-904f-19346abb71ed	1	cmryo5wpz000ggnlvfn48oath	2026-09-08	REMOTE		2026-10-28 11:31:38.084017
b79efc11-8da5-448d-b011-378571816442	1	cmryo5wpz000ggnlvfn48oath	2026-09-09	OFFICE		2026-10-28 11:31:38.084839
a67342fd-9c8c-4055-a7f9-6cdb52bc0eed	1	cmryo5wpz000ggnlvfn48oath	2026-09-10	REMOTE		2026-10-28 11:31:38.085614
c045008d-da0a-48f5-aca7-933fcb54e782	1	cmryo5wpz000ggnlvfn48oath	2026-09-11	OFFICE		2026-10-28 11:31:38.086642
d9d8ed18-01e0-43cb-878d-a2895d2b5677	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-07	OFFICE		2026-10-28 11:31:38.087326
3b79e5ce-b655-4130-9288-eb9c4056ed1b	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-08	OFFICE		2026-10-28 11:31:38.088121
d0f296b7-cb26-485c-8c00-e72beeb43dbc	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-09	OFFICE		2026-10-28 11:31:38.090072
2876726a-9673-4fa2-b4f1-e7e3c03e6cbe	1	cmrymq3ol0000gnf71bu5x88i	2026-09-11	OFFICE		2026-10-28 11:31:38.090905
a17ecd49-e5a1-42d0-8419-bedef40b21af	1	cmryo5wpz000ggnlvfn48oath	2026-09-14	REMOTE		2026-10-28 11:31:38.091802
2b88020c-5326-451b-b769-948717a6440c	1	cmryo5wpz000ggnlvfn48oath	2026-09-15	OFFICE		2026-10-28 11:31:38.092608
c21cfdd8-92ef-476a-8d92-ea900c48bbf3	1	cmryo5wpz000ggnlvfn48oath	2026-09-16	REMOTE		2026-10-28 11:31:38.093573
1488d418-2c85-455a-9219-4962a457013c	1	cmryo5wpz000ggnlvfn48oath	2026-09-17	OFFICE		2026-10-28 11:31:38.094413
72ec6db8-b060-4e67-80d4-c47463777e3f	1	cmryo5wpz000ggnlvfn48oath	2026-09-18	REMOTE		2026-10-28 11:31:38.09513
d5d46106-45e1-4093-94ac-36dcfc196bc0	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-10	OFFICE		2026-10-28 11:31:38.095968
5eec9ab9-7c40-44f3-92f8-91b2acf148ba	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-11	OFFICE		2026-10-28 11:31:38.096852
4cdc6bc2-77bd-420d-8f2b-2c7e5749374d	1	cmrynrhe0000wgnwhix3mv84d	2026-10-26	LEAVE		2026-10-28 11:31:38.097705
b3d48dec-16eb-40b4-ac04-f8cc58680912	1	cmrynrhe0000wgnwhix3mv84d	2026-10-27	LEAVE		2026-10-28 11:31:38.098516
d06ad2bb-38ed-4f88-921d-0a103e321b2a	1	cmrynrhe0000wgnwhix3mv84d	2026-10-30	LEAVE		2026-10-28 11:31:38.09941
00f36956-acb9-4d85-a117-971875bc0f57	1	cmrynrhe0000wgnwhix3mv84d	2026-10-29	LEAVE		2026-10-28 11:31:38.100227
e2ce6199-21cf-48c0-870f-f9a329a4c23a	1	cmrynrhe0000wgnwhix3mv84d	2026-10-28	LEAVE		2026-10-28 11:31:38.101101
e952a953-829c-4800-b50b-f3a0ddd0563e	1	cmryo885d0001gnk8fyv9zhnk	2026-09-15	OFFICE		2026-10-28 11:31:38.101848
585a2c44-d3cb-4357-bfdb-2fbe35cfadf6	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-14	REMOTE		2026-10-28 11:31:38.102792
8a7d6a6b-276d-416b-93f6-b304bd499ddc	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-16	OFFICE		2026-10-28 11:31:38.103795
f464215b-c04d-46ba-b9d5-cbc4b08e233e	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-17	REMOTE		2026-10-28 11:31:38.104792
4987976a-ae3a-40d0-9fe6-fccd6bc4b6fe	1	cmryob3i00003gnk8h7vs2q8i	2026-09-14	OFFICE		2026-10-28 11:31:38.105735
fceb13ab-9e54-47e5-b99e-0f14ede2f2ba	1	cmryob3i00003gnk8h7vs2q8i	2026-09-16	OFFICE		2026-10-28 11:31:38.106637
e9838339-34e8-46a0-a224-6688662d3b37	1	cmryob3i00003gnk8h7vs2q8i	2026-09-17	OFFICE		2026-10-28 11:31:38.107491
57ede0ce-0fac-43f0-b9c6-edbfb2283451	1	cmryob3i00003gnk8h7vs2q8i	2026-09-15	REMOTE		2026-10-28 11:31:38.108181
76689584-67c4-49c9-bcc7-019bb4637eff	1	cmryob3i00003gnk8h7vs2q8i	2026-09-18	REMOTE		2026-10-28 11:31:38.108913
5b27a665-9124-4251-a054-712f19ecfafe	1	cmryob3i00003gnk8h7vs2q8i	2026-09-21	OFFICE		2026-10-28 11:31:38.10994
4dd21ab2-e194-4e1b-a0d2-02272276ba8c	1	cmryob3i00003gnk8h7vs2q8i	2026-09-22	REMOTE		2026-10-28 11:31:38.110827
4b3a2337-137e-4421-8365-5e80c3466eb7	1	cmryob3i00003gnk8h7vs2q8i	2026-09-23	OFFICE		2026-10-28 11:31:38.112031
813f5109-1440-4196-bd4e-3785aec21ce4	1	cmryob3i00003gnk8h7vs2q8i	2026-09-25	REMOTE		2026-10-28 11:31:38.113321
d6dd8e9c-ecae-411c-bb38-d92c6a445576	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-14	OFFICE		2026-10-28 11:31:38.114821
109df100-9db9-45a1-9744-a58b8a8ce7f9	1	cmryni4o40000gnsb0ce8ipf2	2026-09-14	OFFICE		2026-10-28 11:31:38.115683
321f2c0c-b08d-414a-8f23-9b7ebaea9d3e	1	cmryni4o40000gnsb0ce8ipf2	2026-09-15	OFFICE		2026-10-28 11:31:38.116494
6186ca86-bd1a-47a6-8266-c42e890bb8e8	1	cmryni4o40000gnsb0ce8ipf2	2026-09-16	REMOTE		2026-10-28 11:31:38.117179
0e773442-4db6-47d2-a1b8-ce85d426bc99	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-18	OFFICE		2026-10-28 11:31:38.117952
6c48a08f-a1e8-4352-8e35-f52e23cc3acc	1	cmrynrhe0000wgnwhix3mv84d	2026-09-04	REMOTE		2026-10-28 11:31:38.118695
4b86e6ed-8db8-431f-8a2b-5a81065cf2c8	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-15	OFFICE		2026-10-28 11:31:38.119483
e0be1622-1f07-4a56-93cc-9800029ceb52	1	cmryo3lb0000egnlvmwvz63bt	2026-09-16	REMOTE		2026-10-28 11:31:38.120571
b99b30b6-231f-4a3b-8f23-5fc9b11ae812	1	cmryo7spk0000gnk8tkbauba1	2026-09-18	OFFICE		2026-10-28 11:31:38.121551
160b65db-bf00-457a-b5aa-97744cf2755e	1	cmryni4o40000gnsb0ce8ipf2	2026-09-18	REMOTE		2026-10-28 11:31:38.122481
662cb4a7-8888-4c58-b0d6-4d2439fbd96e	1	cmryni4o40000gnsb0ce8ipf2	2026-09-17	OFFICE		2026-10-28 11:31:38.123308
1efb2437-d313-4075-aec4-1500eb890c46	1	cmryo42ek000fgnlvb4j80hsk	2026-09-21	OFFICE		2026-10-28 11:31:38.124001
282b6b62-7575-4da3-87f3-d0cce73bb423	1	cmryo42ek000fgnlvb4j80hsk	2026-09-18	OFFICE		2026-10-28 11:31:38.124807
541974e9-5127-4572-83f1-3de76ad40287	1	cmrynrhe0000wgnwhix3mv84d	2026-09-17	REMOTE		2026-10-28 11:31:38.1256
f878da32-7928-4d7d-8637-95c6d1c8a697	1	cmrynrhe0000wgnwhix3mv84d	2026-09-18	OFFICE		2026-10-28 11:31:38.126548
726239e1-fb4f-47c3-972b-40db7ae36b00	1	cmrynrhe0000wgnwhix3mv84d	2026-09-03	OFFICE		2026-10-28 11:31:38.127399
d953a1d4-f214-4ab4-9af1-788023905555	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-15	OFFICE		2026-10-28 11:31:38.129096
e93dd08a-ae66-4e89-803c-16ce51871bb5	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-16	OFFICE		2026-10-28 11:31:38.129911
ce738d5e-0e16-4d66-a696-276edd0d75f9	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-17	LEAVE		2026-10-28 11:31:38.130614
a8616a53-40f1-4201-9e91-e6164aa3fe40	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-18	LEAVE		2026-10-28 11:31:38.131377
07092dd1-1f0f-4dcc-b596-6da35db1f2c8	1	cmryo5wpz000ggnlvfn48oath	2026-09-21	OFFICE		2026-10-28 11:31:38.132177
d5877058-c9e8-46b2-94d7-7bdabedb5849	1	cmryo5wpz000ggnlvfn48oath	2026-09-22	REMOTE		2026-10-28 11:31:38.132925
d2500769-4124-4e87-8d62-df8532250117	1	cmryo5wpz000ggnlvfn48oath	2026-09-23	OFFICE		2026-10-28 11:31:38.133746
2bdc5150-a49d-47ff-838a-50e68619da46	1	cmryo5wpz000ggnlvfn48oath	2026-09-24	REMOTE		2026-10-28 11:31:38.134921
069fba1a-475d-4492-85d2-674a93dc828b	1	cmryo5wpz000ggnlvfn48oath	2026-09-25	OFFICE		2026-10-28 11:31:38.135717
625d18b9-d42f-42d6-b9f4-ff99539644bc	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-21	REMOTE		2026-10-28 11:31:38.136868
4bd0222f-a97e-43f2-855f-27f32b13505f	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-22	OFFICE		2026-10-28 11:31:38.137579
201c09f0-6135-4315-971a-be9398c0c01b	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-24	OFFICE		2026-10-28 11:31:38.138207
4e7150fd-c729-4400-92f6-24163873cd7f	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-23	REMOTE		2026-10-28 11:31:38.139115
1ec855e5-2de9-4d77-87f3-6e80400a8a48	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-25	REMOTE		2026-10-28 11:31:38.139989
5d1f6273-9374-46ea-87b8-3b4bc8ba1f7b	1	cmryni4o40000gnsb0ce8ipf2	2026-09-21	OFFICE		2026-10-28 11:31:38.140733
53caf1b0-3da3-4806-b892-963c89467999	1	cmryni4o40000gnsb0ce8ipf2	2026-09-22	OFFICE		2026-10-28 11:31:38.141494
69dcc435-c579-4938-8d1c-4056c5a2b6e1	1	cmryni4o40000gnsb0ce8ipf2	2026-09-23	REMOTE		2026-10-28 11:31:38.142467
d69ea59b-1da8-4833-887d-9edf41b8ced2	1	cmryni4o40000gnsb0ce8ipf2	2026-09-24	REMOTE		2026-10-28 11:31:38.143697
0321998d-e2af-4bcc-86f7-1573ac1c97f4	1	cmryni4o40000gnsb0ce8ipf2	2026-09-25	OFFICE		2026-10-28 11:31:38.14457
408c7baa-923a-43ff-aefd-759866d07415	1	cmryo7spk0000gnk8tkbauba1	2026-09-21	OFFICE		2026-10-28 11:31:38.145478
13567531-3b76-4fec-a57e-a7e9ca899013	1	cmryo7spk0000gnk8tkbauba1	2026-09-22	OFFICE		2026-10-28 11:31:38.146369
034c4d4d-94d2-4834-b5a1-5eea5ab6d04b	1	cmryo7spk0000gnk8tkbauba1	2026-09-23	LEAVE		2026-10-28 11:31:38.147429
8c32c753-62db-4e6f-a130-44c5a0f6e143	1	cmryo7spk0000gnk8tkbauba1	2026-09-24	OFFICE		2026-10-28 11:31:38.148286
cfa4430a-cadd-40ea-822b-06f218a908ad	1	cmryo7spk0000gnk8tkbauba1	2026-09-25	REMOTE		2026-10-28 11:31:38.14909
81f9b927-631e-40cc-b59c-e8198c8d0b59	1	cmryo42ek000fgnlvb4j80hsk	2026-09-22	OFFICE		2026-10-28 11:31:38.150107
d8015bb0-7dbd-4cb4-a724-fcfaa9e4e767	1	cmryo42ek000fgnlvb4j80hsk	2026-09-23	REMOTE		2026-10-28 11:31:38.151156
0feb12e8-bffd-42a1-852f-54ac8a2c309d	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-21	OFFICE		2026-10-28 11:31:38.152317
e6142086-1bbd-4c67-947a-425539c8447d	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-22	LEAVE		2026-10-28 11:31:38.15317
1efc3df8-3d3e-48ac-800f-d46d3a787304	1	cmryo7spk0000gnk8tkbauba1	2026-09-28	OFFICE		2026-10-28 11:31:38.153995
9a7309a6-2ca8-4fe9-8c3f-44a44fe1a646	1	cmryo7spk0000gnk8tkbauba1	2026-09-29	OFFICE		2026-10-28 11:31:38.154855
0cbc3b5f-7492-40ed-bcd1-1ec3a0ea839f	1	cmryo7spk0000gnk8tkbauba1	2026-09-30	OFFICE		2026-10-28 11:31:38.155617
01c0be8b-3c9d-4e68-99e7-d90bde4e2923	1	cmrymq3ol0000gnf71bu5x88i	2026-09-25	OFFICE		2026-10-28 11:31:38.156424
65313f6d-906a-4665-8ba5-95c7529fc53c	1	cmryo3lb0000egnlvmwvz63bt	2026-09-15	OFFICE		2026-10-28 11:31:38.157173
08adf498-0a84-40a6-b32a-53628e6fdef1	1	cmryo3lb0000egnlvmwvz63bt	2026-09-17	OFFICE		2026-10-28 11:31:38.158034
63bdf45b-d44f-4a6e-9024-f7f184446eb6	1	cmryo3lb0000egnlvmwvz63bt	2026-09-18	OFFICE		2026-10-28 11:31:38.158753
51fa8e15-fb34-457d-9fb8-255908a10e8d	1	cmryo3lb0000egnlvmwvz63bt	2026-09-21	OFFICE		2026-10-28 11:31:38.159553
28690984-8030-4cf0-8c2e-7cdd92f8c692	1	cmryo3lb0000egnlvmwvz63bt	2026-09-22	OFFICE		2026-10-28 11:31:38.161063
55cec45e-8972-45c8-8e3a-2104a0cc7a8f	1	cmryni4o40000gnsb0ce8ipf2	2026-09-30	LEAVE		2026-10-28 11:31:38.161993
bf3e3015-5b77-4884-a06a-75b2d73b7cef	1	cmryni4o40000gnsb0ce8ipf2	2026-09-28	OFFICE		2026-10-28 11:31:38.162784
ab89e13a-636e-4b7a-8da4-fe61019ea75b	1	cmryni4o40000gnsb0ce8ipf2	2026-10-01	LEAVE		2026-10-28 11:31:38.163636
52718fce-1a20-4771-9f20-0d327eeeab5e	1	cmryni4o40000gnsb0ce8ipf2	2026-10-02	LEAVE		2026-10-28 11:31:38.164606
e347b23e-d723-4ebf-9db2-9473371925d6	1	cmryni4o40000gnsb0ce8ipf2	2026-10-05	LEAVE		2026-10-28 11:31:38.165387
e4f6923e-413c-42a4-b8c0-10a5b9b8e16e	1	cmryni4o40000gnsb0ce8ipf2	2026-09-29	LEAVE		2026-10-28 11:31:38.166083
ecb8969f-bdcd-4c86-98c5-3bd78b3d535f	1	cmryni4o40000gnsb0ce8ipf2	2026-10-06	REMOTE		2026-10-28 11:31:38.166808
b8a58e56-593d-4347-9774-03ae98982c20	1	cmryni4o40000gnsb0ce8ipf2	2026-10-08	REMOTE		2026-10-28 11:31:38.167619
bdb86cad-ea73-456d-9060-1e53bb758cfa	1	cmryni4o40000gnsb0ce8ipf2	2026-10-09	REMOTE		2026-10-28 11:31:38.168417
9a405e04-1e23-46eb-a9e2-cac8820c905f	1	cmryni4o40000gnsb0ce8ipf2	2026-10-12	OFFICE		2026-10-28 11:31:38.169156
6bf67b37-8f07-4d7a-98d5-eda888f834fa	1	cmryni4o40000gnsb0ce8ipf2	2026-10-13	OFFICE		2026-10-28 11:31:38.169969
e3f9dccd-1f40-447f-857d-873b597dd63d	1	cmryni4o40000gnsb0ce8ipf2	2026-10-14	REMOTE		2026-10-28 11:31:38.170752
2f4f9b7b-3ab3-47b3-aa03-84ec93176813	1	cmryni4o40000gnsb0ce8ipf2	2026-10-15	REMOTE		2026-10-28 11:31:38.171572
c033c55d-972c-42f7-8db8-988ee9cbc106	1	cmryni4o40000gnsb0ce8ipf2	2026-10-16	OFFICE		2026-10-28 11:31:38.172296
3e90ef08-82d4-41c9-bb9f-0753663979be	1	cmryni4o40000gnsb0ce8ipf2	2026-10-19	OFFICE		2026-10-28 11:31:38.172941
5215bd41-d4ae-44bd-a8c4-132ff7ddb31a	1	cmryni4o40000gnsb0ce8ipf2	2026-10-20	OFFICE		2026-10-28 11:31:38.173742
7406af29-1b88-4cbc-ad71-541039df9bac	1	cmryni4o40000gnsb0ce8ipf2	2026-10-22	REMOTE		2026-10-28 11:31:38.174593
55768bb7-44a9-4108-a207-f7fd4b015816	1	cmryni4o40000gnsb0ce8ipf2	2026-10-23	REMOTE		2026-10-28 11:31:38.17542
d649656c-903b-44a0-b2d6-ca6469ccb655	1	cmryni4o40000gnsb0ce8ipf2	2026-10-26	LEAVE		2026-10-28 11:31:38.176235
70718235-4e84-4044-8a35-4c6df2ea7d3e	1	cmryni4o40000gnsb0ce8ipf2	2026-10-27	LEAVE		2026-10-28 11:31:38.177035
04fbb0eb-0870-4589-869e-da3e373132d7	1	cmryni4o40000gnsb0ce8ipf2	2026-10-28	LEAVE		2026-10-28 11:31:38.177754
a484eff9-78a3-434c-b654-2fd3ed730b48	1	cmryni4o40000gnsb0ce8ipf2	2026-10-29	LEAVE		2026-10-28 11:31:38.178485
bcb595cd-9aa6-4778-81a5-f68f3dd72676	1	cmryni4o40000gnsb0ce8ipf2	2026-10-30	LEAVE		2026-10-28 11:31:38.17913
1e7fbc4d-10b4-4bef-8676-1a3ebfee31d6	1	cmryob3i00003gnk8h7vs2q8i	2026-09-24	OFFICE		2026-10-28 11:31:38.179943
9556180c-08c9-4113-8bb3-6867a4a961dd	1	cmryob3i00003gnk8h7vs2q8i	2026-09-28	OFFICE		2026-10-28 11:31:38.180761
01dd6fef-405b-4311-b1ca-f6dd9029648f	1	cmryob3i00003gnk8h7vs2q8i	2026-09-29	LEAVE		2026-10-28 11:31:38.181518
3bcab36f-85a4-41aa-aa06-f4837f73bdf2	1	cmryob3i00003gnk8h7vs2q8i	2026-09-30	LEAVE		2026-10-28 11:31:38.182306
ed38e2ea-aa37-4001-a40b-e1aa40eb5d7e	1	cmryob3i00003gnk8h7vs2q8i	2026-10-01	LEAVE		2026-10-28 11:31:38.18308
29522aeb-7a2a-4245-9b43-8af1c22d95ea	1	cmryob3i00003gnk8h7vs2q8i	2026-10-02	LEAVE		2026-10-28 11:31:38.183838
94e34a74-3a1b-47b6-b714-d95d9361ddbd	1	cmryob3i00003gnk8h7vs2q8i	2026-10-05	LEAVE		2026-10-28 11:31:38.184462
798ea52d-13df-4558-9448-893fe78557d1	1	cmryob3i00003gnk8h7vs2q8i	2026-10-06	OFFICE		2026-10-28 11:31:38.18514
d70cd6ea-8b89-45c4-bd7a-ac1c573e7bc3	1	cmryob3i00003gnk8h7vs2q8i	2026-10-07	OFFICE		2026-10-28 11:31:38.185874
37bc4e68-afbc-4265-92f6-14958041f60d	1	cmryob3i00003gnk8h7vs2q8i	2026-10-08	REMOTE		2026-10-28 11:31:38.186717
32c4a0ad-79b2-494f-bd18-52d4c4828949	1	cmryob3i00003gnk8h7vs2q8i	2026-10-09	REMOTE		2026-10-28 11:31:38.187533
42a4a964-bed5-4206-902e-5746a231a386	1	cmryob3i00003gnk8h7vs2q8i	2026-10-12	OFFICE		2026-10-28 11:31:38.188316
238f8cfb-d91e-48b2-a7ac-a9dcfaaaa74a	1	cmryob3i00003gnk8h7vs2q8i	2026-10-14	REMOTE		2026-10-28 11:31:38.189105
4926ecb2-d6bc-42a0-9cd6-300601f4a4fd	1	cmryob3i00003gnk8h7vs2q8i	2026-10-16	REMOTE		2026-10-28 11:31:38.192796
2f43bf1e-0a6a-47ea-b26c-cbef67d513fc	1	cmryo42ek000fgnlvb4j80hsk	2026-09-24	REMOTE		2026-10-28 11:31:38.193467
1a2b4f86-1395-46ba-8136-36491e4138e1	1	cmryo42ek000fgnlvb4j80hsk	2026-09-25	OFFICE		2026-10-28 11:31:38.194375
8c49e6bd-74a5-4e96-94b4-50032566cc96	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-23	LEAVE		2026-10-28 11:31:38.195114
69d4ec4c-f7be-4765-8b3e-3ff35ac17766	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-24	LEAVE		2026-10-28 11:31:38.195828
f19d56b9-431f-4e07-b5ed-2c291fab4c99	1	cmrymq3ol0000gnf71bu5x88i	2026-10-02	LEAVE		2026-10-28 11:31:38.196617
a235c37f-2561-4334-ad06-3f2cb3f86e0c	1	cmrymq3ol0000gnf71bu5x88i	2026-10-01	OFFICE		2026-10-28 11:31:38.197389
05801bd9-9ae6-456d-8af8-a75b9090189e	1	cmrymq3ol0000gnf71bu5x88i	2026-09-30	REMOTE		2026-10-28 11:31:38.198185
d099be18-06e7-44d5-a6a0-3859f3466112	1	cmryo885d0001gnk8fyv9zhnk	2026-09-25	OFFICE		2026-10-28 11:31:38.199156
2c2d463b-39aa-41a7-ae20-db9de705a8c6	1	cmryo885d0001gnk8fyv9zhnk	2026-09-29	OFFICE		2026-10-28 11:31:38.199817
8e95f649-f11a-44dd-82ed-18e99dffd22e	1	cmryo3lb0000egnlvmwvz63bt	2026-09-25	REMOTE		2026-10-28 11:31:38.200525
586af89e-429c-4069-905f-e95c9c6f84f3	1	cmryo7spk0000gnk8tkbauba1	2026-10-01	OFFICE		2026-10-28 11:31:38.201635
7361f341-0ad8-4197-a6de-538db92e5c79	1	cmryo7spk0000gnk8tkbauba1	2026-10-02	REMOTE		2026-10-28 11:31:38.202462
f1893bad-9a25-49dc-a92e-f2d030e8bcb8	1	cmryo7spk0000gnk8tkbauba1	2026-10-06	OFFICE		2026-10-28 11:31:38.203346
d8bad7d4-0228-4e7d-a55f-c4622db972d1	1	cmryo7spk0000gnk8tkbauba1	2026-10-09	REMOTE		2026-10-28 11:31:38.204092
e8dcc356-e228-42d1-af70-1ef143e241e5	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-25	OFFICE		2026-10-28 11:31:38.204981
f00904c4-9677-478f-959d-1e670a54d8c8	1	cmrynrhe0000wgnwhix3mv84d	2026-10-01	OFFICE		2026-10-28 11:31:38.205714
9995f0a3-ff3e-42fc-8e62-693cd6ff3326	1	cmrynrhe0000wgnwhix3mv84d	2026-10-02	REMOTE		2026-10-28 11:31:38.209622
3cb13e64-e630-4913-858c-d67663988b02	1	cmrynrhe0000wgnwhix3mv84d	2026-10-05	OFFICE		2026-10-28 11:31:38.21032
2068abb0-ece5-4ac3-8da4-288a5140655f	1	cmrynrhe0000wgnwhix3mv84d	2026-10-07	OFFICE		2026-10-28 11:31:38.211075
b84c698e-6dcf-4fb2-82f9-eb86bb92ff21	1	cmrynrhe0000wgnwhix3mv84d	2026-10-06	REMOTE		2026-10-28 11:31:38.211891
db8f74b0-4563-42a1-84ca-0802e48fa728	1	cmrynrhe0000wgnwhix3mv84d	2026-10-12	REMOTE		2026-10-28 11:31:38.212623
edb45c4a-191c-4daf-a705-d1b3deec9792	1	cmrynrhe0000wgnwhix3mv84d	2026-10-13	OFFICE		2026-10-28 11:31:38.213371
3358f200-df51-47a9-aabb-73c155895499	1	cmrynrhe0000wgnwhix3mv84d	2026-10-14	REMOTE		2026-10-28 11:31:38.214127
f75c5061-bec4-49ec-a2ce-85ee18a9dc5f	1	cmrynrhe0000wgnwhix3mv84d	2026-10-15	OFFICE		2026-10-28 11:31:38.214892
0623d5ee-f324-4214-a0ac-cad3c6f513f1	1	cmrynrhe0000wgnwhix3mv84d	2026-10-16	REMOTE		2026-10-28 11:31:38.215537
7dd85670-14b5-4b8f-8653-76e20faf2eee	1	cmrynrhe0000wgnwhix3mv84d	2026-10-19	OFFICE		2026-10-28 11:31:38.216174
62f2f2ca-0f98-4cdd-8ee1-87fcc149b747	1	cmrynrhe0000wgnwhix3mv84d	2026-10-20	REMOTE		2026-10-28 11:31:38.216899
0379a46c-58e7-4704-af30-e7499a635da0	1	cmrynrhe0000wgnwhix3mv84d	2026-10-21	OFFICE		2026-10-28 11:31:38.217678
d9ab080e-c502-4153-84b5-b4053f5f28f9	1	cmrymq3ol0000gnf71bu5x88i	2026-09-18	OFFICE		2026-10-28 11:31:38.218431
20a1ca93-6681-4090-bea8-5a06d6bb5f0d	1	cmryo3lb0000egnlvmwvz63bt	2026-09-23	OFFICE		2026-10-28 11:31:38.219239
f967b7c3-909e-41cd-a8eb-d4ed14e10a68	1	cmryo3lb0000egnlvmwvz63bt	2026-09-24	OFFICE		2026-10-28 11:31:38.220089
870e1084-0ab7-41a8-adcd-ea5d8e5f2fe2	1	cmryo5wpz000ggnlvfn48oath	2026-09-28	OFFICE		2026-10-28 11:31:38.220822
c4b9d06d-fc9d-499f-a67c-7c5b962650f7	1	cmryo5wpz000ggnlvfn48oath	2026-09-30	OFFICE		2026-10-28 11:31:38.221528
9c63ea79-d16a-4aa4-9220-4e69d6234a9e	1	cmryo5wpz000ggnlvfn48oath	2026-09-29	REMOTE		2026-10-28 11:31:38.22232
fbcbd040-132e-43ab-a222-59b58f17a6f4	1	cmryo5wpz000ggnlvfn48oath	2026-10-01	REMOTE		2026-10-28 11:31:38.223187
c10a714d-57f8-407d-bcca-fc1985dda41c	1	cmryo5wpz000ggnlvfn48oath	2026-10-02	OFFICE		2026-10-28 11:31:38.223942
029ef397-c8cd-4571-81c3-3f2d98c278cc	1	cmryo42ek000fgnlvb4j80hsk	2026-09-28	LEAVE		2026-10-28 11:31:38.224699
b3861ab5-ca7e-4ce8-84f0-20dd1983e45d	1	cmryo42ek000fgnlvb4j80hsk	2026-09-29	LEAVE		2026-10-28 11:31:38.225427
3e975d72-4951-4228-a21a-3076b06a38f9	1	cmryo42ek000fgnlvb4j80hsk	2026-09-30	LEAVE		2026-10-28 11:31:38.226136
11764d33-a8ee-43a1-974f-2327af79324d	1	cmryo42ek000fgnlvb4j80hsk	2026-10-01	LEAVE		2026-10-28 11:31:38.226917
71e160cf-6160-4f5d-8165-07b9638a5c60	1	cmryo42ek000fgnlvb4j80hsk	2026-10-02	LEAVE		2026-10-28 11:31:38.227568
3d380a96-3d92-4e5e-994b-0a32b7e59d27	1	cmryo42ek000fgnlvb4j80hsk	2026-10-05	OFFICE		2026-10-28 11:31:38.228226
50a3b425-715c-4e6d-bf68-c2dd26a6a8eb	1	cmryo42ek000fgnlvb4j80hsk	2026-10-06	REMOTE		2026-10-28 11:31:38.228969
8668fc49-406e-4dc6-b855-7d73ed1e5e2b	1	cmryo3747000dgnlvd0i71bs1	2026-09-28	OFFICE		2026-10-28 11:31:38.229708
a70add1b-ff71-4bc5-877d-8eaa10949cdc	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-28	OFFICE		2026-10-28 11:31:38.230464
6ffc2ef5-9978-4246-8a9d-a3042721f2cf	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-29	REMOTE		2026-10-28 11:31:38.231232
ae0b9e35-6de0-4a8e-9471-ee2907b06dea	1	cmryo0m5e0002gnlvuqurwjjz	2026-09-30	REMOTE		2026-10-28 11:31:38.232
4074c5c2-ee1d-43cf-ad74-370f798fc470	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-28	OFFICE		2026-10-28 11:31:38.232787
753d380b-7e2c-4161-b060-3f7c135e16fa	1	cmryo3lb0000egnlvmwvz63bt	2026-09-28	OFFICE		2026-10-28 11:31:38.233442
04a4cbf4-ae40-4951-99c9-f31efe023d1c	1	cmryo3lb0000egnlvmwvz63bt	2026-09-29	SICK		2026-10-28 11:31:38.23411
c405211d-6121-422c-b904-b31c9a07af66	1	cmryo7spk0000gnk8tkbauba1	2026-10-07	OFFICE		2026-10-28 11:31:38.234867
5ba41f25-bf86-4814-9580-01927409c752	1	cmryo7spk0000gnk8tkbauba1	2026-10-05	REMOTE		2026-10-28 11:31:38.235676
37a76987-9152-4e27-8cdc-c00918c61276	1	cmryo3747000dgnlvd0i71bs1	2026-10-01	OFFICE		2026-10-28 11:31:38.236499
c171be54-3356-4b3e-a1a7-8c6b4208dacf	1	cmryo3747000dgnlvd0i71bs1	2026-10-02	OFFICE		2026-10-28 11:31:38.237301
ad7963ce-b491-4618-9c1e-acc691767505	1	cmryo3747000dgnlvd0i71bs1	2026-10-05	REMOTE		2026-10-28 11:31:38.23809
0bf95179-0b2e-4c9f-b1c3-fedc859409d0	1	cmryo3747000dgnlvd0i71bs1	2026-10-06	OFFICE		2026-10-28 11:31:38.23893
38c18712-9eec-4101-8279-841c431cf6ee	1	cmryo3747000dgnlvd0i71bs1	2026-10-07	OFFICE		2026-10-28 11:31:38.239566
0153a52f-c597-445e-bd14-2c18f1c23bf6	1	cmryo3747000dgnlvd0i71bs1	2026-10-12	REMOTE		2026-10-28 11:31:38.240215
1d16314f-3420-4d08-bd98-f54968eda918	1	cmryo3747000dgnlvd0i71bs1	2026-10-13	OFFICE		2026-10-28 11:31:38.240943
db585529-415c-4502-80c7-1f1e5d9d2a03	1	cmryo3747000dgnlvd0i71bs1	2026-10-14	OFFICE		2026-10-28 11:31:38.241757
8d656819-436b-4101-a415-d26de96f1e81	1	cmryo3747000dgnlvd0i71bs1	2026-10-15	OFFICE		2026-10-28 11:31:38.242543
320d7e8a-f1ca-4160-96b3-739b8bba162f	1	cmryo3747000dgnlvd0i71bs1	2026-10-16	OFFICE		2026-10-28 11:31:38.243458
9747e26c-2259-4337-97ad-262195e6a3dd	1	cmryo3747000dgnlvd0i71bs1	2026-10-19	REMOTE		2026-10-28 11:31:38.244309
6aacfa84-60a5-4f5a-b069-11a987f1cd67	1	cmryo3747000dgnlvd0i71bs1	2026-10-20	OFFICE		2026-10-28 11:31:38.245096
204a459d-ebe9-4b40-bb1c-4db7ec05ca02	1	cmryo3747000dgnlvd0i71bs1	2026-10-21	OFFICE		2026-10-28 11:31:38.245732
3e2c24c6-c85a-4d39-9b00-834711593492	1	cmryo3747000dgnlvd0i71bs1	2026-10-22	OFFICE		2026-10-28 11:31:38.24642
8476a0cd-2bdb-4a1b-8e6e-8582197adb4b	1	cmryo3747000dgnlvd0i71bs1	2026-10-23	OFFICE		2026-10-28 11:31:38.247164
abf3f991-cc67-4d6f-aae4-865fcc1cc2d5	1	cmryo3747000dgnlvd0i71bs1	2026-10-26	REMOTE		2026-10-28 11:31:38.247988
014d8c5d-8741-4fb2-976c-e95586dcaaea	1	cmryo3747000dgnlvd0i71bs1	2026-10-27	OFFICE		2026-10-28 11:31:38.248735
b93d941d-d12d-442f-9f4a-a86f9ee9db46	1	cmryo3747000dgnlvd0i71bs1	2026-10-28	OFFICE		2026-10-28 11:31:38.24952
64f241fa-3290-42e1-99e8-d2850043bdca	1	cmryo3747000dgnlvd0i71bs1	2026-10-30	LEAVE		2026-10-28 11:31:38.250217
6f915693-62c6-49e5-8ee2-c8a39fea1762	1	cmryo9e3s0002gnk8g4kecz0u	2026-09-29	OFFICE		2026-10-28 11:31:38.251025
38f732af-1fe7-463a-a286-8a4ebc44d7c4	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-01	OFFICE		2026-10-28 11:31:38.251688
99940507-a7a2-4851-96ef-b7fb288544b2	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-02	LEAVE		2026-10-28 11:31:38.252375
7a80cb72-89f1-4cb7-856c-0e571646849d	1	cmryo7spk0000gnk8tkbauba1	2026-10-12	OFFICE		2026-10-28 11:31:38.253329
6c4b29de-aca5-41e8-a5c5-40873643df81	1	cmryo7spk0000gnk8tkbauba1	2026-10-13	OFFICE		2026-10-28 11:31:38.254129
75691bef-206e-4c8d-ba8e-c3ad67e81180	1	cmryo7spk0000gnk8tkbauba1	2026-10-15	REMOTE		2026-10-28 11:31:38.255169
f1f1edec-b077-44eb-ab56-7a27cd11c3e0	1	cmryo7spk0000gnk8tkbauba1	2026-10-16	REMOTE		2026-10-28 11:31:38.255998
aab8abc5-1012-4192-8e4e-965386b3dbd3	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-01	OFFICE		2026-10-28 11:31:38.25682
6abba077-99cd-47fd-b52f-f05bb0b4f456	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-02	OFFICE		2026-10-28 11:31:38.25764
bb11e6ed-4744-47f2-acca-31ed8c2618ca	1	cmryo5wpz000ggnlvfn48oath	2026-10-05	OFFICE		2026-10-28 11:31:38.258299
2fe0ce34-e7b3-46eb-a4b6-f0a2c53e43b8	1	cmryo5wpz000ggnlvfn48oath	2026-10-12	LEAVE		2026-10-28 11:31:38.258933
413d460a-f9b0-4e8f-80ea-cfd79d9bc6ea	1	cmryo5wpz000ggnlvfn48oath	2026-10-13	LEAVE		2026-10-28 11:31:38.259699
68b2216a-e85d-498b-aa7f-1e89381ba032	1	cmryo5wpz000ggnlvfn48oath	2026-10-22	LEAVE		2026-10-28 11:31:38.260482
362f09d4-191c-4936-b2cc-6e359798fb4c	1	cmryo5wpz000ggnlvfn48oath	2026-10-23	LEAVE		2026-10-28 11:31:38.261256
e95a7998-3637-41a6-ba39-54942028463d	1	cmryo5wpz000ggnlvfn48oath	2026-10-09	REMOTE		2026-10-28 11:31:38.262057
412a804e-3ae3-4228-9b8d-eaed4866104c	1	cmryo5wpz000ggnlvfn48oath	2026-10-14	OFFICE		2026-10-28 11:31:38.262875
5120981f-8b34-41f1-acb5-80fbf7141379	1	cmryo5wpz000ggnlvfn48oath	2026-10-21	OFFICE		2026-10-28 11:31:38.263631
9910b526-813a-4407-9b06-ab4229a663a1	1	cmryo5wpz000ggnlvfn48oath	2026-10-26	OFFICE		2026-10-28 11:31:38.264362
71459194-7645-4b2d-9f45-f8527b0420bb	1	cmryo5wpz000ggnlvfn48oath	2026-10-07	OFFICE		2026-10-28 11:31:38.265004
50f92a56-467a-4f1b-992d-f0cb4c6643ca	1	cmrymq3ol0000gnf71bu5x88i	2026-10-05	OFFICE		2026-10-28 11:31:38.26605
ecba392f-c508-42af-9a8c-120ee3f89c7f	1	cmrymq3ol0000gnf71bu5x88i	2026-10-06	OFFICE		2026-10-28 11:31:38.266786
fcc9ae2a-c092-47f5-98f2-71ee3ed4cf78	1	cmrymq3ol0000gnf71bu5x88i	2026-10-07	OFFICE		2026-10-28 11:31:38.267548
838bf151-681b-4293-86d9-0be2a18eda14	1	cmrymq3ol0000gnf71bu5x88i	2026-10-08	OFFICE		2026-10-28 11:31:38.268311
f0eb1471-af54-4ca4-9f30-a139070b14f3	1	cmrymq3ol0000gnf71bu5x88i	2026-10-09	REMOTE		2026-10-28 11:31:38.269115
5d6e7d82-d567-4de2-96f6-5e31f36485cb	1	cmrymq3ol0000gnf71bu5x88i	2026-10-12	OFFICE		2026-10-28 11:31:38.269861
0ac85a8a-d6bf-429a-871c-01b70d502f00	1	cmrymq3ol0000gnf71bu5x88i	2026-10-14	OFFICE		2026-10-28 11:31:38.270684
bdec121a-1ce2-453c-a27d-5b4112621635	1	cmrymq3ol0000gnf71bu5x88i	2026-10-16	OFFICE		2026-10-28 11:31:38.271367
1d0b4690-c799-4144-8b0e-27182a9505d4	1	cmrymq3ol0000gnf71bu5x88i	2026-10-13	OFFICE		2026-10-28 11:31:38.272186
060473bb-6483-48bc-ba17-ad9fad2f8d4d	1	cmrymq3ol0000gnf71bu5x88i	2026-10-19	OFFICE		2026-10-28 11:31:38.272966
35bdf9f3-53d1-4903-ab1f-a55476717476	1	cmrymq3ol0000gnf71bu5x88i	2026-10-20	OFFICE		2026-10-28 11:31:38.273739
c37aee54-151d-4bf2-92e0-3197ca6ca559	1	cmrymq3ol0000gnf71bu5x88i	2026-10-21	OFFICE		2026-10-28 11:31:38.274515
3b4bd91e-6abc-477d-8e5c-5d4900ae32f2	1	cmrymq3ol0000gnf71bu5x88i	2026-10-22	OFFICE		2026-10-28 11:31:38.27531
163d0318-6191-4bfd-9caa-54d922c4bed5	1	cmrymq3ol0000gnf71bu5x88i	2026-10-23	OFFICE		2026-10-28 11:31:38.276027
9fddd5ed-d926-4ffc-a7e3-10182cc26a94	1	cmrymq3ol0000gnf71bu5x88i	2026-10-26	LEAVE		2026-10-28 11:31:38.2767
5798404a-0418-48eb-8bf1-8922e09d79ae	1	cmrymq3ol0000gnf71bu5x88i	2026-10-27	OFFICE		2026-10-28 11:31:38.277655
a8e45e97-5b44-4a3b-b461-9fbe0153cdeb	1	cmrymq3ol0000gnf71bu5x88i	2026-10-28	OFFICE		2026-10-28 11:31:38.278435
cfd8445f-2643-4b8a-bdf7-d5b27cae9409	1	cmrymq3ol0000gnf71bu5x88i	2026-10-30	OFFICE		2026-10-28 11:31:38.279366
6bc83e91-8e1f-4b47-8866-ba3bec6be8ce	1	cmrymq3ol0000gnf71bu5x88i	2026-10-29	OFFICE		2026-10-28 11:31:38.280192
74743da6-1524-4f9e-9cab-b07809de6464	1	cmryo885d0001gnk8fyv9zhnk	2026-10-01	OFFICE		2026-10-28 11:31:38.281082
1a50ce61-d837-45d9-90a2-512ab7225d17	1	cmryo885d0001gnk8fyv9zhnk	2026-10-02	REMOTE		2026-10-28 11:31:38.281814
fbbb8452-4fd7-4320-b766-9222b1126228	1	cmryo885d0001gnk8fyv9zhnk	2026-10-05	OFFICE		2026-10-28 11:31:38.282535
039e6200-8ff3-4986-b847-030d1f35f71d	1	cmryo885d0001gnk8fyv9zhnk	2026-10-06	REMOTE		2026-10-28 11:31:38.283302
16b823da-ce2f-475f-8945-80b69c7243ac	1	cmryo885d0001gnk8fyv9zhnk	2026-10-07	OFFICE		2026-10-28 11:31:38.284013
91d78465-c849-4ee7-839e-5fad6d907ffa	1	cmryo885d0001gnk8fyv9zhnk	2026-10-08	REMOTE		2026-10-28 11:31:38.284964
c84e0959-1460-4850-91ca-7338c4cd4852	1	cmryo885d0001gnk8fyv9zhnk	2026-10-09	REMOTE		2026-10-28 11:31:38.285754
d95ff353-7fd1-41db-9bc0-67776a13461b	1	cmryo885d0001gnk8fyv9zhnk	2026-10-12	REMOTE		2026-10-28 11:31:38.286605
aae49043-a083-43cf-a8a3-75f3cf31bd22	1	cmryo885d0001gnk8fyv9zhnk	2026-10-13	OFFICE		2026-10-28 11:31:38.287613
13178bc3-1764-4b06-b877-1cc0eaac1325	1	cmryo885d0001gnk8fyv9zhnk	2026-10-14	REMOTE		2026-10-28 11:31:38.28837
10e09c8b-226b-4bd3-8d6d-61f65bf82757	1	cmryo885d0001gnk8fyv9zhnk	2026-10-15	OFFICE		2026-10-28 11:31:38.289088
35bb21b1-10ba-4460-9ee9-1fc58e5af4ef	1	cmryo885d0001gnk8fyv9zhnk	2026-10-16	REMOTE		2026-10-28 11:31:38.289796
76d956c5-73b3-42bf-b837-dcf5a1d3621e	1	cmryo885d0001gnk8fyv9zhnk	2026-10-19	OFFICE		2026-10-28 11:31:38.290613
fb617317-b020-425a-9445-0e2194cc6a39	1	cmryo885d0001gnk8fyv9zhnk	2026-10-20	REMOTE		2026-10-28 11:31:38.291571
b362db36-aa58-4345-9dba-f350bd453ca9	1	cmryo885d0001gnk8fyv9zhnk	2026-10-21	OFFICE		2026-10-28 11:31:38.292367
692df594-d638-416a-83d4-324c6b65ecbe	1	cmryo885d0001gnk8fyv9zhnk	2026-10-22	REMOTE		2026-10-28 11:31:38.293223
6e2e0810-c9af-4f9c-985d-f760681b4e9c	1	cmryo885d0001gnk8fyv9zhnk	2026-10-23	OFFICE		2026-10-28 11:31:38.2941
49b2e925-b4e5-485e-9acc-f5d47f698c94	1	cmryo885d0001gnk8fyv9zhnk	2026-10-26	REMOTE		2026-10-28 11:31:38.294831
09ab7a98-1f5f-4a51-8e7a-910cc2a749b9	1	cmryo885d0001gnk8fyv9zhnk	2026-10-27	OFFICE		2026-10-28 11:31:38.29558
f2212fb3-8e2f-4d37-a17f-e38a5d202867	1	cmryo885d0001gnk8fyv9zhnk	2026-10-28	REMOTE		2026-10-28 11:31:38.296213
00cea97a-c196-4895-af9f-19b11b088be5	1	cmryo885d0001gnk8fyv9zhnk	2026-10-29	OFFICE		2026-10-28 11:31:38.296891
7fcfd7ee-e0d3-447e-b990-029799fb3654	1	cmryo885d0001gnk8fyv9zhnk	2026-10-30	REMOTE		2026-10-28 11:31:38.297737
ad04ab30-3d71-4655-9d8a-78582277456c	1	cmryo42ek000fgnlvb4j80hsk	2026-10-08	OFFICE		2026-10-28 11:31:38.298672
f20908a0-98fb-472e-98f3-e6c0fe784117	1	cmryo42ek000fgnlvb4j80hsk	2026-10-07	OFFICE		2026-10-28 11:31:38.299447
5af32f38-7302-429c-afcb-afb0c871a714	1	cmryo42ek000fgnlvb4j80hsk	2026-10-14	REMOTE		2026-10-28 11:31:38.300258
3834e46b-993f-419b-b4db-54e55bd984ff	1	cmryo42ek000fgnlvb4j80hsk	2026-10-16	REMOTE		2026-10-28 11:31:38.300996
40aec6da-6de5-45de-abec-e0e1f9bf671d	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-05	OFFICE		2026-10-28 11:31:38.301868
05d4d072-ed06-40d3-8d5a-f33485c734ba	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-06	REMOTE		2026-10-28 11:31:38.302515
462f678b-edf0-4c20-8f5e-3bb616883ba6	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-07	OFFICE		2026-10-28 11:31:38.303201
a34593c9-1033-4760-ad8d-f520d54762ab	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-08	REMOTE		2026-10-28 11:31:38.304171
201cefa4-2aa7-44a6-a254-eac301f8960a	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-12	REMOTE		2026-10-28 11:31:38.305011
bd7136fd-ba2e-434f-a5ad-4e4a4b9154cc	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-13	OFFICE		2026-10-28 11:31:38.305817
3fe41dbe-d971-4236-94c0-a6e44fa85f13	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-14	REMOTE		2026-10-28 11:31:38.306613
8171e6a5-8d94-45b3-81df-4aa456d66deb	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-15	OFFICE		2026-10-28 11:31:38.307581
e7b617e0-1ef0-4e22-bfd1-8733d316bf34	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-16	REMOTE		2026-10-28 11:31:38.308367
ef96cd78-1b88-430f-922d-f8d62a58d753	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-19	OFFICE		2026-10-28 11:31:38.309031
7fdc2525-44ce-4bbb-ad88-c46b36a64700	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-21	OFFICE		2026-10-28 11:31:38.309734
b732b821-d1c3-4787-8f9d-599f3d04d995	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-23	OFFICE		2026-10-28 11:31:38.31049
efb53240-8b67-4249-a6f1-35152d90dcdb	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-20	REMOTE		2026-10-28 11:31:38.311303
30b534b8-f37e-450d-902e-2e2c7c0c14a4	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-22	REMOTE		2026-10-28 11:31:38.312056
617acaf6-6fd6-4ebf-a1b2-c4a7353c2d48	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-26	LEAVE		2026-10-28 11:31:38.312903
049eec9c-6422-4808-91bd-febb4a560bb0	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-27	LEAVE		2026-10-28 11:31:38.313653
e9865d1e-fd36-4286-af88-4fb4684f3cd1	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-28	LEAVE		2026-10-28 11:31:38.314469
aba5e467-368b-49cd-bfbd-0cfcb6a1492a	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-29	LEAVE		2026-10-28 11:31:38.315568
053715cf-85eb-4554-ad53-5df7cd2da2d5	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-30	LEAVE		2026-10-28 11:31:38.317041
9781f5b3-b46b-4db9-8ecd-07c73a090539	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-05	OFFICE		2026-10-28 11:31:38.317856
7e782682-7382-46e1-80d9-ce7159ad5b3c	1	cmryo5wpz000ggnlvfn48oath	2026-10-06	REMOTE		2026-10-28 11:31:38.318631
2ab1dce6-878e-41f2-adef-b1a6c573df30	1	cmryo5wpz000ggnlvfn48oath	2026-10-08	OFFICE		2026-10-28 11:31:38.319448
af819fbc-479e-4404-9f86-5ae4065ecb47	1	cmryo5wpz000ggnlvfn48oath	2026-10-16	OFFICE		2026-10-28 11:31:38.320211
ff58ed58-acac-456d-a2df-45c7e7557eff	1	cmryo5wpz000ggnlvfn48oath	2026-10-15	REMOTE		2026-10-28 11:31:38.321242
fe5cf707-9f02-41b5-88d0-a8aef4fa19ec	1	cmryo5wpz000ggnlvfn48oath	2026-10-20	REMOTE		2026-10-28 11:31:38.322301
0aee058c-6fc6-453f-b45c-7a703441912d	1	cmryo5wpz000ggnlvfn48oath	2026-10-27	REMOTE		2026-10-28 11:31:38.32311
19b4a443-4255-46fb-a6c7-0d3e061290bc	1	cmryo5wpz000ggnlvfn48oath	2026-10-28	OFFICE		2026-10-28 11:31:38.323908
efa39843-06cc-4829-94d6-cf4d8301c154	1	cmryo5wpz000ggnlvfn48oath	2026-10-30	LEAVE		2026-10-28 11:31:38.324742
639f6cc6-3412-4b7a-84da-24f3a6bead8c	1	cmryni4o40000gnsb0ce8ipf2	2026-10-07	OFFICE		2026-10-28 11:31:38.325547
a1a9e127-54d1-4a90-9c85-22401744c3f1	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-06	OFFICE		2026-10-28 11:31:38.326419
b0b11ffc-2e20-4a37-9d2d-42115583d67f	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-07	REMOTE		2026-10-28 11:31:38.327226
ea71ef05-d614-4da4-9ac4-66d3e633b445	1	cmryo3lb0000egnlvmwvz63bt	2026-10-01	OFFICE		2026-10-28 11:31:38.327998
8ccae919-58ea-42bf-9cb9-57078fd95ddc	1	cmryo3lb0000egnlvmwvz63bt	2026-10-02	OFFICE		2026-10-28 11:31:38.328943
1b8938a8-4cbd-4b22-b765-9802938bc4fd	1	cmryo3lb0000egnlvmwvz63bt	2026-10-05	OFFICE		2026-10-28 11:31:38.329681
e66a1959-5194-4dbb-897d-01482e87a6a3	1	cmryo3lb0000egnlvmwvz63bt	2026-10-06	OFFICE		2026-10-28 11:31:38.330332
7daab695-330e-45c8-9018-34aadad94243	1	cmryo3lb0000egnlvmwvz63bt	2026-10-07	OFFICE		2026-10-28 11:31:38.331369
b4e072ec-e367-40d7-a4a5-a5410e66e6d4	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-08	OFFICE		2026-10-28 11:31:38.332213
5014fb0d-7fab-49f8-907f-6eae2bdc39a2	1	cmryo7spk0000gnk8tkbauba1	2026-10-08	OFFICE		2026-10-28 11:31:38.33333
47f997fa-598d-44cb-a52e-ff3c89bbe966	1	cmrynrhe0000wgnwhix3mv84d	2026-10-09	REMOTE		2026-10-28 11:31:38.334221
190d75a7-0f43-4407-b6db-8a4d0f7ae2ae	1	cmrynrhe0000wgnwhix3mv84d	2026-10-22	REMOTE		2026-10-28 11:31:38.335013
d31bb3b8-992f-4388-bd05-252e6155da56	1	cmryo3lb0000egnlvmwvz63bt	2026-10-09	REMOTE		2026-10-28 11:31:38.335791
50172d4f-a577-4a0c-ac4d-84209fc97789	1	cmryo3lb0000egnlvmwvz63bt	2026-10-08	OFFICE		2026-10-28 11:31:38.336593
f866e6f2-a290-4e3f-96ce-6d55d209fca2	1	cmryo42ek000fgnlvb4j80hsk	2026-10-09	REMOTE		2026-10-28 11:31:38.337311
d2e62a16-ef3f-453e-b31e-015a82e3d71c	1	cmryo42ek000fgnlvb4j80hsk	2026-10-12	REMOTE		2026-10-28 11:31:38.338258
e5977518-fd17-4e1a-99e3-d66646b36891	1	cmryo42ek000fgnlvb4j80hsk	2026-10-13	OFFICE		2026-10-28 11:31:38.339171
bfd2e132-e64c-4255-84e7-947939db5e99	1	cmryo42ek000fgnlvb4j80hsk	2026-10-15	OFFICE		2026-10-28 11:31:38.340024
69046c75-7267-4f0f-9897-707978833b35	1	cmryo42ek000fgnlvb4j80hsk	2026-10-19	OFFICE		2026-10-28 11:31:38.340779
185927a2-3cd8-45fc-8e67-5139d0a94b68	1	cmryo42ek000fgnlvb4j80hsk	2026-10-20	REMOTE		2026-10-28 11:31:38.341573
e4e90669-5e78-42ba-abcc-eedd4a0ae67e	1	cmryo42ek000fgnlvb4j80hsk	2026-10-21	OFFICE		2026-10-28 11:31:38.342442
1159019d-03d9-40e6-a94d-109c7f722e6f	1	cmryo42ek000fgnlvb4j80hsk	2026-10-22	REMOTE		2026-10-28 11:31:38.343337
57e68466-f3b5-4141-a0b9-d4a0c7360d68	1	cmryo0m5e0002gnlvuqurwjjz	2026-10-09	OFFICE		2026-10-28 11:31:38.344124
315f4e1a-9379-4d71-81c4-732b42bd6cb2	1	cmryo3747000dgnlvd0i71bs1	2026-10-09	OFFICE		2026-10-28 11:31:38.345104
d23ba74a-016c-4ea0-bf68-e41cfe22bd87	1	cmryo42ek000fgnlvb4j80hsk	2026-10-23	OFFICE		2026-10-28 11:31:38.346041
970bb876-23ac-49b5-9f8f-77f95efcad77	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-09	OFFICE		2026-10-28 11:31:38.347011
71320228-a91b-42dc-8ca5-ba764627d2a2	1	cmryob3i00003gnk8h7vs2q8i	2026-10-20	REMOTE		2026-10-28 11:31:38.347901
e55ecd11-0825-424d-813d-b7b409af29ba	1	cmryob3i00003gnk8h7vs2q8i	2026-10-21	OFFICE		2026-10-28 11:31:38.348935
3cdd9958-5036-428f-9e02-44942ca5548e	1	cmryob3i00003gnk8h7vs2q8i	2026-10-22	REMOTE		2026-10-28 11:31:38.349692
3f3c00dc-7478-41e5-bd11-c23af288ea12	1	cmryob3i00003gnk8h7vs2q8i	2026-10-23	REMOTE		2026-10-28 11:31:38.35043
578f7239-fa25-464c-9b9e-caecc74354ba	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-12	OFFICE		2026-10-28 11:31:38.35132
b1952a3d-535f-4e55-917d-c3fbb34d1dd0	1	cmryo42ek000fgnlvb4j80hsk	2026-10-26	REMOTE		2026-10-28 11:31:38.352231
47d1511d-93f9-44c1-b67d-f0ac498c34f0	1	cmryo42ek000fgnlvb4j80hsk	2026-10-27	OFFICE		2026-10-28 11:31:38.353131
a20591f3-4a44-47c3-a767-7f37de616425	1	cmryo42ek000fgnlvb4j80hsk	2026-10-28	REMOTE		2026-10-28 11:31:38.354064
037a4494-8eae-411a-851c-82cf386107d8	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-13	OFFICE		2026-10-28 11:31:38.354952
993bee10-719d-40a3-ba29-ec12713890a4	1	cmryob3i00003gnk8h7vs2q8i	2026-10-13	OFFICE		2026-10-28 11:31:38.356113
e82ee4d4-7b0d-42e2-af00-107e439595ea	1	cmryob3i00003gnk8h7vs2q8i	2026-10-15	OFFICE		2026-10-28 11:31:38.356901
ff0f968f-8c8c-4c92-8923-f35a820a3035	1	cmryob3i00003gnk8h7vs2q8i	2026-10-19	OFFICE		2026-10-28 11:31:38.357731
4ec69276-f631-448d-baf9-ea3340feae97	1	cmryo7spk0000gnk8tkbauba1	2026-10-14	OFFICE		2026-10-28 11:31:38.358758
6f1ed0eb-11e3-4ae9-8cea-3bfd41e4131e	1	cmryo7spk0000gnk8tkbauba1	2026-10-19	LEAVE		2026-10-28 11:31:38.359733
cdec5529-56b3-454e-9b16-3184f4e9a786	1	cmryo7spk0000gnk8tkbauba1	2026-10-20	OFFICE		2026-10-28 11:31:38.360919
9a53051c-96eb-4a16-b27d-dc1b5718eb41	1	cmryo5wpz000ggnlvfn48oath	2026-10-19	OFFICE		2026-10-28 11:31:38.361826
c9a6dceb-ca54-41c3-af2e-c2ccb16395bb	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-14	OFFICE		2026-10-28 11:31:38.362836
43eef539-0ae2-45e5-be05-827a8468d60e	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-15	OFFICE		2026-10-28 11:31:38.363777
3f69da48-ac66-49ce-89ea-1a8b90e5cb7e	1	cmryo3lb0000egnlvmwvz63bt	2026-10-16	REMOTE		2026-10-28 11:31:38.364632
263a7d67-75d9-4fa5-bf1d-f918391b0df8	1	cmrymq3ol0000gnf71bu5x88i	2026-10-15	LEAVE		2026-10-28 11:31:38.365427
5cbccfbc-3baf-4c30-ab38-f01cc32de7b9	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-16	OFFICE		2026-10-28 11:31:38.366351
500278cc-d16c-4e84-9a09-170cbb24f4d9	1	cmryo3lb0000egnlvmwvz63bt	2026-10-12	OFFICE		2026-10-28 11:31:38.367453
7a284643-508a-4712-8135-c629889846d2	1	cmryo3lb0000egnlvmwvz63bt	2026-10-13	REMOTE		2026-10-28 11:31:38.368351
aeafbd66-89e8-4da7-a40e-614bad35b13f	1	cmryo3lb0000egnlvmwvz63bt	2026-10-14	REMOTE		2026-10-28 11:31:38.3692
508a6aad-8f17-4e4e-8fc7-afbed3a69e0f	1	cmryo3lb0000egnlvmwvz63bt	2026-10-15	REMOTE		2026-10-28 11:31:38.370046
649a9963-e19f-4919-963b-471931188431	1	cmryo3lb0000egnlvmwvz63bt	2026-10-17	REMOTE		2026-10-28 11:31:38.370895
7d6f193e-2989-44f9-8c1e-de7054df8935	1	cmryo3lb0000egnlvmwvz63bt	2026-10-18	REMOTE		2026-10-28 11:31:38.371823
f8a6e4ce-dc09-466b-99af-d385465526e5	1	cmryo3lb0000egnlvmwvz63bt	2026-10-20	REMOTE		2026-10-28 11:31:38.372585
3c514906-17ba-42f1-921a-92c9f516ae1c	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-19	OFFICE		2026-10-28 11:31:38.373425
3088b662-1edc-4bc1-94bf-1a339d93845e	1	cmryob3i00003gnk8h7vs2q8i	2026-10-26	OFFICE		2026-10-28 11:31:38.374382
90b3cc0e-4320-42e5-b6a9-c80027e618cf	1	cmryob3i00003gnk8h7vs2q8i	2026-10-28	REMOTE		2026-10-28 11:31:38.375353
9436da24-b87e-4b30-a84f-3890da694b23	1	cmryob3i00003gnk8h7vs2q8i	2026-10-30	LEAVE		2026-10-28 11:31:38.376334
e2e0e068-9d50-419d-87fc-16285051f909	1	cmryni4o40000gnsb0ce8ipf2	2026-10-21	OFFICE		2026-10-28 11:31:38.377182
95e91886-b697-4e02-98bd-0a11e3879ff3	1	cmrynrhe0000wgnwhix3mv84d	2026-11-02	OFFICE		2026-10-28 11:31:38.378102
8be8187a-51ef-43e3-95bb-8a4a8f8425d5	1	cmrynrhe0000wgnwhix3mv84d	2026-11-03	REMOTE		2026-10-28 11:31:38.378864
ae2ebb5b-ff2d-4f81-81cd-035c5099f3df	1	cmrynrhe0000wgnwhix3mv84d	2026-11-04	OFFICE		2026-10-28 11:31:38.379737
bfb99dee-f926-41bd-811a-825594cf337d	1	cmrynrhe0000wgnwhix3mv84d	2026-11-05	REMOTE		2026-10-28 11:31:38.380615
937be7ec-2990-42d5-a6fd-a11afd14cc33	1	cmrynrhe0000wgnwhix3mv84d	2026-11-06	OFFICE		2026-10-28 11:31:38.381504
f56929bf-2699-4d9f-876f-e85d0c661de8	1	cmrynrhe0000wgnwhix3mv84d	2026-11-09	REMOTE		2026-10-28 11:31:38.382374
fd4559de-ed3e-4f99-9ef9-eaac4ee7bfc7	1	cmrynrhe0000wgnwhix3mv84d	2026-11-10	OFFICE		2026-10-28 11:31:38.383234
f74916bb-5d0c-49e1-8f53-4891e8d0878d	1	cmrynrhe0000wgnwhix3mv84d	2026-11-11	REMOTE		2026-10-28 11:31:38.384115
9d43f1c6-79df-4bb0-8f86-cb51b86070da	1	cmrynrhe0000wgnwhix3mv84d	2026-11-12	OFFICE		2026-10-28 11:31:38.384949
88f93241-ace4-41b9-ac27-12b3285fb33e	1	cmrynrhe0000wgnwhix3mv84d	2026-11-13	REMOTE		2026-10-28 11:31:38.385741
a3fa00d2-9420-4d7c-b0be-ab5429d638eb	1	cmrynrhe0000wgnwhix3mv84d	2026-11-16	OFFICE		2026-10-28 11:31:38.386522
a1eea687-4edc-455d-8bcc-5bd01fae18d8	1	cmrynrhe0000wgnwhix3mv84d	2026-11-17	REMOTE		2026-10-28 11:31:38.387431
c21a73fc-2824-48bd-ab01-708c6bd3916a	1	cmrynrhe0000wgnwhix3mv84d	2026-11-18	OFFICE		2026-10-28 11:31:38.388188
4e02baeb-e951-465d-a0d7-6eb75ac74c6a	1	cmrynrhe0000wgnwhix3mv84d	2026-11-19	REMOTE		2026-10-28 11:31:38.389043
557630d6-7145-4db3-aad4-c03c25222348	1	cmrynrhe0000wgnwhix3mv84d	2026-11-20	OFFICE		2026-10-28 11:31:38.389883
73f7ce77-55ee-4e04-b0a1-7ae2bfa23bcb	1	cmrynrhe0000wgnwhix3mv84d	2026-11-23	REMOTE		2026-10-28 11:31:38.390753
9ddcacc6-cef9-4d06-b1af-b7bcb50e6212	1	cmrynrhe0000wgnwhix3mv84d	2026-11-24	OFFICE		2026-10-28 11:31:38.391622
dde4e963-05ed-470a-a0ee-f63b92bdf86b	1	cmrynrhe0000wgnwhix3mv84d	2026-11-25	REMOTE		2026-10-28 11:31:38.392496
c809d499-220c-4692-8732-d1a4ebb3ebb5	1	cmrynrhe0000wgnwhix3mv84d	2026-11-26	OFFICE		2026-10-28 11:31:38.393374
8639d5b7-ab34-4426-8e73-5c39091b59a4	1	cmrynrhe0000wgnwhix3mv84d	2026-11-27	REMOTE		2026-10-28 11:31:38.394126
0b59a29e-6ce7-4164-b157-a35cf7e99073	1	cmrynrhe0000wgnwhix3mv84d	2026-11-30	OFFICE		2026-10-28 11:31:38.394899
f30469eb-a842-4a11-a522-d6cffbbee25a	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-20	OFFICE		2026-10-28 11:31:38.395867
352d0da4-1d4a-43e4-98b1-651621e56087	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-21	OFFICE		2026-10-28 11:31:38.396832
09b1aa64-a3b1-4a1c-a6e1-52eb26067ade	1	cmrynrhe0000wgnwhix3mv84d	2026-10-08	OFFICE		2026-10-28 11:31:38.397728
260463f8-b20d-4a9d-a42d-44f6280a3b29	1	cmrynrhe0000wgnwhix3mv84d	2026-10-23	OFFICE		2026-10-28 11:31:38.39869
4b9177ed-d226-4a36-abca-4886775463a0	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-22	OFFICE		2026-10-28 11:31:38.399713
6515b3d4-f4e2-4fc0-bb76-64a158c82f88	1	cmryo42ek000fgnlvb4j80hsk	2026-10-29	OFFICE		2026-10-28 11:31:38.40061
07e14ff1-0929-4b06-acd4-dbb5f3f78024	1	cmryo42ek000fgnlvb4j80hsk	2026-10-30	REMOTE		2026-10-28 11:31:38.401989
ae4ade2a-0f49-4626-b2e1-3e540ddaf742	1	cmryo7spk0000gnk8tkbauba1	2026-10-26	OFFICE		2026-10-28 11:31:38.402758
d2a786e3-86c9-40ca-a66f-47c70be4c019	1	cmryo7spk0000gnk8tkbauba1	2026-10-27	OFFICE		2026-10-28 11:31:38.403624
096421fa-8aef-43a3-9e0d-b23043aa47f7	1	cmryo7spk0000gnk8tkbauba1	2026-10-28	REMOTE		2026-10-28 11:31:38.404466
9554ebdb-70d0-4742-9f0b-6cfcb776c58c	1	cmryo7spk0000gnk8tkbauba1	2026-10-30	LEAVE		2026-10-28 11:31:38.405316
6d404e75-e2ef-452b-85e5-41d7f60737d9	1	cmryob3i00003gnk8h7vs2q8i	2026-10-27	OFFICE		2026-10-28 11:31:38.40618
652fbe30-9ecc-44fc-a282-473f068b9e5e	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-23	REMOTE		2026-10-28 11:31:38.406995
7970035c-a5e2-4075-8b65-66e491503679	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-26	OFFICE		2026-10-28 11:31:38.407797
b0174c9f-2add-42da-a0d8-747d2845d98e	1	cmryo7spk0000gnk8tkbauba1	2026-10-21	REMOTE		2026-10-28 11:31:38.408602
53ecea09-5999-4a24-a5bd-caef19c880d8	1	cmryo5wpz000ggnlvfn48oath	2026-10-29	REMOTE		2026-10-28 11:31:38.409365
4377ca75-bfa9-4971-bfa2-7e6026dc2fad	1	cmryo7spk0000gnk8tkbauba1	2026-10-22	OFFICE		2026-10-28 11:31:38.41022
c29e55b1-6121-4c37-94d5-66cabb7b1e4a	1	cmryo7spk0000gnk8tkbauba1	2026-10-23	REMOTE		2026-10-28 11:31:38.411179
afe00eab-3231-4289-9587-11e35737699c	1	cmryo3747000dgnlvd0i71bs1	2026-10-08	OFFICE		2026-10-28 11:31:38.412121
dc0d12c0-38fa-4196-b72e-ea735045bc48	1	cmryo9e3s0002gnk8g4kecz0u	2026-10-27	OFFICE		2026-10-28 11:31:38.412963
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
2	1	cmryni4o40000gnsb0ce8ipf2	2026-07-28	2026-10-28 11:38:42.793839
3	1	cmryo3747000dgnlvd0i71bs1	2026-07-31	2026-10-28 11:38:42.795413
4	1	cmrynrhe0000wgnwhix3mv84d	2026-07-29	2026-10-28 11:38:42.796859
5	1	cmryni4o40000gnsb0ce8ipf2	2026-08-03	2026-10-28 11:38:42.798254
6	1	cmrynrhe0000wgnwhix3mv84d	2026-08-04	2026-10-28 11:38:42.799606
7	1	cmryo3747000dgnlvd0i71bs1	2026-08-06	2026-10-28 11:38:42.800974
8	1	cmryob3i00003gnk8h7vs2q8i	2026-08-07	2026-10-28 11:38:42.802294
9	1	cmrynrhe0000wgnwhix3mv84d	2026-08-05	2026-10-28 11:38:42.803569
10	1	cmryo3lb0000egnlvmwvz63bt	2026-07-30	2026-10-28 11:38:42.805026
11	1	cmrynrhe0000wgnwhix3mv84d	2026-08-10	2026-10-28 11:38:42.806556
12	1	cmryni4o40000gnsb0ce8ipf2	2026-08-11	2026-10-28 11:38:42.807947
13	1	cmryo3747000dgnlvd0i71bs1	2026-08-12	2026-10-28 11:38:42.809302
14	1	cmryob3i00003gnk8h7vs2q8i	2026-08-13	2026-10-28 11:38:42.810605
15	1	cmryni4o40000gnsb0ce8ipf2	2026-08-14	2026-10-28 11:38:42.812075
16	1	cmryo3lb0000egnlvmwvz63bt	2026-08-17	2026-10-28 11:38:42.813353
17	1	cmryo3747000dgnlvd0i71bs1	2026-08-18	2026-10-28 11:38:42.814649
18	1	cmryob3i00003gnk8h7vs2q8i	2026-08-19	2026-10-28 11:38:42.81605
19	1	cmryo3747000dgnlvd0i71bs1	2026-08-24	2026-10-28 11:38:42.817445
20	1	cmryob3i00003gnk8h7vs2q8i	2026-08-25	2026-10-28 11:38:42.818935
21	1	cmryni4o40000gnsb0ce8ipf2	2026-08-26	2026-10-28 11:38:42.820306
22	1	cmrynrhe0000wgnwhix3mv84d	2026-08-27	2026-10-28 11:38:42.821628
23	1	cmryo3lb0000egnlvmwvz63bt	2026-08-28	2026-10-28 11:38:42.822999
24	1	cmryob3i00003gnk8h7vs2q8i	2026-08-31	2026-10-28 11:38:42.824299
25	1	cmryni4o40000gnsb0ce8ipf2	2026-09-01	2026-10-28 11:38:42.825578
26	1	cmrynrhe0000wgnwhix3mv84d	2026-09-02	2026-10-28 11:38:42.82695
27	1	cmryo3lb0000egnlvmwvz63bt	2026-09-03	2026-10-28 11:38:42.828282
28	1	cmryo3747000dgnlvd0i71bs1	2026-09-04	2026-10-28 11:38:42.829828
29	1	cmrynrhe0000wgnwhix3mv84d	2026-08-20	2026-10-28 11:38:42.831201
30	1	cmryob3i00003gnk8h7vs2q8i	2026-08-21	2026-10-28 11:38:42.832561
31	1	cmryo3747000dgnlvd0i71bs1	2026-09-10	2026-10-28 11:38:42.833972
32	1	cmryni4o40000gnsb0ce8ipf2	2026-09-07	2026-10-28 11:38:42.835222
33	1	cmryni4o40000gnsb0ce8ipf2	2026-09-11	2026-10-28 11:38:42.836555
34	1	cmrynrhe0000wgnwhix3mv84d	2026-09-08	2026-10-28 11:38:42.837916
35	1	cmryo3lb0000egnlvmwvz63bt	2026-09-09	2026-10-28 11:38:42.839259
36	1	cmryni4o40000gnsb0ce8ipf2	2026-09-18	2026-10-28 11:38:42.840637
37	1	cmrynrhe0000wgnwhix3mv84d	2026-09-14	2026-10-28 11:38:42.842012
38	1	cmryob3i00003gnk8h7vs2q8i	2026-09-17	2026-10-28 11:38:42.843456
39	1	cmryo3747000dgnlvd0i71bs1	2026-09-16	2026-10-28 11:38:42.844772
40	1	cmryo3lb0000egnlvmwvz63bt	2026-09-15	2026-10-28 11:38:42.846029
41	1	cmryo3lb0000egnlvmwvz63bt	2026-09-21	2026-10-28 11:38:42.847253
42	1	cmryo3747000dgnlvd0i71bs1	2026-09-22	2026-10-28 11:38:42.848676
43	1	cmryni4o40000gnsb0ce8ipf2	2026-09-24	2026-10-28 11:38:42.850012
44	1	cmryob3i00003gnk8h7vs2q8i	2026-09-23	2026-10-28 11:38:42.85141
45	1	cmrynrhe0000wgnwhix3mv84d	2026-10-01	2026-10-28 11:38:42.852757
46	1	cmryo3lb0000egnlvmwvz63bt	2026-10-02	2026-10-28 11:38:42.854218
47	1	cmryo3747000dgnlvd0i71bs1	2026-09-28	2026-10-28 11:38:42.855544
48	1	cmryo3747000dgnlvd0i71bs1	2026-09-25	2026-10-28 11:38:42.856794
49	1	cmrynrhe0000wgnwhix3mv84d	2026-10-07	2026-10-28 11:38:42.858062
50	1	cmrynrhe0000wgnwhix3mv84d	2026-10-13	2026-10-28 11:38:42.85941
51	1	cmryo3lb0000egnlvmwvz63bt	2026-10-14	2026-10-28 11:38:42.860728
52	1	cmryo3lb0000egnlvmwvz63bt	2026-10-08	2026-10-28 11:38:42.862153
53	1	cmryo3747000dgnlvd0i71bs1	2026-10-05	2026-10-28 11:38:42.863609
54	1	cmryni4o40000gnsb0ce8ipf2	2026-10-06	2026-10-28 11:38:42.864958
55	1	cmryob3i00003gnk8h7vs2q8i	2026-10-09	2026-10-28 11:38:42.866264
56	1	cmryni4o40000gnsb0ce8ipf2	2026-10-12	2026-10-28 11:38:42.867523
57	1	cmryo3747000dgnlvd0i71bs1	2026-10-16	2026-10-28 11:38:42.868754
58	1	cmryob3i00003gnk8h7vs2q8i	2026-10-15	2026-10-28 11:38:42.870101
59	1	cmryob3i00003gnk8h7vs2q8i	2026-10-22	2026-10-28 11:38:42.871458
60	1	cmryni4o40000gnsb0ce8ipf2	2026-10-23	2026-10-28 11:38:42.872885
61	1	cmrynrhe0000wgnwhix3mv84d	2026-10-19	2026-10-28 11:38:42.874395
62	1	cmryob3i00003gnk8h7vs2q8i	2026-10-28	2026-10-28 11:38:42.875747
63	1	cmryo3747000dgnlvd0i71bs1	2026-10-27	2026-10-28 11:38:42.877036
64	1	cmryo3lb0000egnlvmwvz63bt	2026-10-26	2026-10-28 11:38:42.878316
65	1	cmryo3lb0000egnlvmwvz63bt	2026-10-30	2026-10-28 11:38:42.879681
66	1	cmrynrhe0000wgnwhix3mv84d	2026-11-05	2026-10-28 11:38:42.881079
67	1	cmryo3lb0000egnlvmwvz63bt	2026-11-06	2026-10-28 11:38:42.882604
68	1	cmryo3747000dgnlvd0i71bs1	2026-11-02	2026-10-28 11:38:42.883968
69	1	cmryob3i00003gnk8h7vs2q8i	2026-11-03	2026-10-28 11:38:42.885367
70	1	cmryni4o40000gnsb0ce8ipf2	2026-11-04	2026-10-28 11:38:42.886816
71	1	cmryo3lb0000egnlvmwvz63bt	2026-11-12	2026-10-28 11:38:42.888168
72	1	cmrynrhe0000wgnwhix3mv84d	2026-11-11	2026-10-28 11:38:42.889429
73	1	cmryo3747000dgnlvd0i71bs1	2026-11-13	2026-10-28 11:38:42.890741
74	1	cmryni4o40000gnsb0ce8ipf2	2026-11-10	2026-10-28 11:38:42.892142
75	1	cmryob3i00003gnk8h7vs2q8i	2026-11-09	2026-10-28 11:38:42.893606
76	1	cmrynrhe0000wgnwhix3mv84d	2026-09-29	2026-10-28 11:38:42.894979
77	1	cmryo3747000dgnlvd0i71bs1	2026-09-30	2026-10-28 11:38:42.896395
78	1	cmryo3747000dgnlvd0i71bs1	2026-11-19	2026-10-28 11:38:42.897695
79	1	cmryo3lb0000egnlvmwvz63bt	2026-11-18	2026-10-28 11:38:42.899116
80	1	cmrynrhe0000wgnwhix3mv84d	2026-11-17	2026-10-28 11:38:42.900415
81	1	cmryni4o40000gnsb0ce8ipf2	2026-11-16	2026-10-28 11:38:42.901675
82	1	cmryob3i00003gnk8h7vs2q8i	2026-11-20	2026-10-28 11:38:42.903021
83	1	cmryni4o40000gnsb0ce8ipf2	2026-11-27	2026-10-28 11:38:42.904415
84	1	cmrynrhe0000wgnwhix3mv84d	2026-11-23	2026-10-28 11:38:42.905778
85	1	cmryo3747000dgnlvd0i71bs1	2026-11-25	2026-10-28 11:38:42.907303
86	1	cmryo3lb0000egnlvmwvz63bt	2026-11-24	2026-10-28 11:38:42.908634
87	1	cmryob3i00003gnk8h7vs2q8i	2026-11-26	2026-10-28 11:38:42.909928
88	1	cmryo3747000dgnlvd0i71bs1	2026-10-20	2026-10-28 11:38:42.911167
89	1	cmryo3lb0000egnlvmwvz63bt	2026-10-21	2026-10-28 11:38:42.912445
\.


--
-- Name: on_call_id_seq; Type: SEQUENCE SET; Schema: public; Owner: dailytakip_user
--

SELECT pg_catalog.setval('on_call_id_seq', 89, true);


--
-- Data for Name: on_call_team; Type: TABLE DATA; Schema: public; Owner: dailytakip_user
--

COPY on_call_team (id, project_id, user_id, created_at) FROM stdin;
11	1	cmryob3i00003gnk8h7vs2q8i	2026-10-28 11:39:19.003243
12	1	cmryo3747000dgnlvd0i71bs1	2026-10-28 11:39:19.004159
13	1	cmrynrhe0000wgnwhix3mv84d	2026-10-28 11:39:19.004814
14	1	cmryo3lb0000egnlvmwvz63bt	2026-10-28 11:39:19.005426
15	1	cmryni4o40000gnsb0ce8ipf2	2026-10-28 11:39:19.005949
\.


--
-- Name: on_call_team_id_seq; Type: SEQUENCE SET; Schema: public; Owner: dailytakip_user
--

SELECT pg_catalog.setval('on_call_team_id_seq', 15, true);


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
e82b0ac8-d944-4cb1-b566-509c97bb066f	1	\N	EHaciz para isteme yazısı örnek oluşturma		cmrymq3ol0000gnf71bu5x88i	cmrymq3ol0000gnf71bu5x88i	IN_PROGRESS	NORMAL	2026-07-28	2026-10-28 11:31:38.948183	2026-10-28 11:31:38.948183	\N
da68ba13-aff6-4a27-86a7-2cf1ac739765	1	\N	EHaciz banka hesap bulunamayan kayıtların otomatik iptali için bilgilendirme maili gönderilecek.		cmrymq3ol0000gnf71bu5x88i	cmrymq3ol0000gnf71bu5x88i	TODO	NORMAL	\N	2026-10-28 11:31:38.951429	2026-10-28 11:31:38.951429	\N
121505e0-9ada-4f96-a7eb-bb14f3a168c4	1	\N	GIBIntrane servisi düzeltilecek.		cmrymq3ol0000gnf71bu5x88i	cmrymq3ol0000gnf71bu5x88i	IN_PROGRESS	NORMAL	\N	2026-10-28 11:31:38.952237	2026-10-28 11:31:38.952237	\N
5abe9db4-9c20-4380-88bf-e7b781d3a5a1	1	e82b0ac8-d944-4cb1-b566-509c97bb066f	Banka VKN bilgilerinin tablo olarak VT ye eklenmesi		cmrymq3ol0000gnf71bu5x88i	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.953043	2026-10-28 11:31:38.953043	\N
778e8d55-817b-4faa-ada0-baec6272444d	1	da68ba13-aff6-4a27-86a7-2cf1ac739765	EHaciz mevduat bulunmayan kayıtlar geçmişe yönelik tekrar taranacak.		cmrymq3ol0000gnf71bu5x88i	cmrymq3ol0000gnf71bu5x88i	IN_PROGRESS	NORMAL	\N	2026-10-28 11:31:38.953945	2026-10-28 11:31:38.953945	\N
4a3ce11a-d9a3-4885-8f98-fd66423036ab	1	e82b0ac8-d944-4cb1-b566-509c97bb066f	Para isteme yazısı için toplantı ayarlanacak.	Murat Fındık, Çağrı İnce ve şube dahil edilecek.	cmrymq3ol0000gnf71bu5x88i	cmrymq3ol0000gnf71bu5x88i	IN_PROGRESS	NORMAL	\N	2026-10-28 11:31:38.95471	2026-10-28 11:31:38.95471	\N
f48e80b5-8d23-4432-bd54-4397411bfc11	1	\N	GELDEV_TEST/ NOTER_KALICI_HATA_MESAJLARI yeni bir mesaj eklenmesi	NOTER_KALICI_HATA_MESAJLARI na “Araç üzerinde İflas, Kesin Satış, Müsadere Şerhi vs. durumlar mevcuttur. İşlem yapamazsınız.” hata mesajı eklenmelidir.	cmryo7spk0000gnk8tkbauba1	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.955611	2026-10-28 11:31:38.955611	\N
2dec1607-18aa-4e42-a43d-2938016b9f6a	1	\N	Havelsan/Hapsen Tazyik süreci iş kuralı belirlenmesi	mal bildirim ve hapsen tazyik için belirlenen 7 gün 15 gün gibi süreçler için tanımlama referans dokümanı oluşturacağız ancak tarihsel ve gün anlamında elimizde bir bilgi yok. (mesela 01.01.2015 tarihinden beri 7 gün öncesinde 10 gün gibi)	cmryo7spk0000gnk8tkbauba1	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.956411	2026-10-28 11:31:38.956411	\N
285cf783-0ecb-4ead-9ab4-f6b75839aaab	1	\N	Havelsan/eTebligat ve ePTT ile tebliğ edilme durumlarında tebliğ tarihi güncelleyebilme durumları	EVDB202378-233 /e-Tebligat ve e-PTT ile tebliğ edilme durumlarında tebliğ tarihi e-Belge modülünden Takip Modülüne gelmektedir. Bu tip durumlarda Takip Modülünden tebliğ tarihi güncellenebilen ya da güncellenemeyen durumların iletilmesi gerekmektedir. (havelsan ekibinin  şube ile konuşması konusunda yönlendirildi)	cmryo7spk0000gnk8tkbauba1	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.957259	2026-10-28 11:31:38.957259	\N
b7fc8cfa-c90e-40da-a3b9-9c4a3edf4a19	1	e82b0ac8-d944-4cb1-b566-509c97bb066f	Para isteme yazısı için örnek eft açıklaması değiştirilecek. Örnek şube ile paylaşılacak.		cmrymq3ol0000gnf71bu5x88i	cmrymq3ol0000gnf71bu5x88i	TODO	NORMAL	\N	2026-10-28 11:31:38.957995	2026-10-28 11:31:38.957995	\N
9772b34b-7954-4034-b8ca-fc5c8d4e804c	1	\N	HISTORY tablolarının göçünde  OPTIME-->updated_at VE KULLANICIKODU--updated_by yapılması	scriptlerin tekrar düzenlenip çalıştırılması	cmryo42ek000fgnlvb4j80hsk	cmryo42ek000fgnlvb4j80hsk	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.959003	2026-10-28 11:31:38.959003	\N
30f4d64c-3e4e-4847-8993-b838679d4837	1	\N	History kayıtlarının obj versiyonlarının 2 yapılması	History kayıtlarının obj versiyonlarının 2 yapılması	cmryo42ek000fgnlvb4j80hsk	cmryo42ek000fgnlvb4j80hsk	COMPLETED	HIGH	\N	2026-10-28 11:31:38.959883	2026-10-28 11:31:38.959883	\N
ccb04ed1-3de4-4983-9867-a2e670c7cf76	1	\N	ref_hesap_tur_kod tablosunda eski tabloda turkod bastar birlikte indexmiş yeni tablonun buna gore duzenlenmesi	bağlı tablolarda contaitler kaldırılıp ana tablodaki unique index guncellenecek.	cmryo42ek000fgnlvb4j80hsk	cmryo42ek000fgnlvb4j80hsk	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.960596	2026-10-28 11:31:38.960596	\N
62a82d73-4752-4740-814f-dcac4e89dd23	1	\N	Maaş türünde şehit yakını gazi vb bi ayrım varmı	Bu statude ki maaşlara haciz yapılamıyor diye biliyorum. yeni tasarımda bu durum hesaba katılsınmı	cmryo42ek000fgnlvb4j80hsk	cmrymq3ol0000gnf71bu5x88i	COMPLETED	HIGH	\N	2026-10-28 11:31:38.961237	2026-10-28 11:31:38.961237	\N
da4f42f0-cff2-4a69-a7bf-840d425d55ef	1	\N	BANKA_HESAP_TURLERI-->ref_hesap_tur_kod	CREATE UNIQUE INDEX BANKA_HESAP_TURLERI_UIDX ON EHACIZ.dbo.BANKA_HESAP_TURLERI (HESAPTURID,BASTARIH); cevap_hesap tablosuna --CONSTRAINT fk_hesap_tur_kod FOREIGN KEY (tur_kod) REFERENCES bankahaciz.ref_hesap_tur_kod(kod) ama bas_tarih olmadan unique olmuyor. o nedenle ref_hesap_tur_kod unique index değiştirdik. cevap_hesap daki tabloda bas_tar olmadığı için bu tablodaki CONSTRAINT silmek zorunda kaldık. bu hali ile tamammı	cmryo42ek000fgnlvb4j80hsk	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.962001	2026-10-28 11:31:38.962001	\N
19f9dee4-75da-4d0d-9be5-2aeb6cc75917	1	\N	Vt Ekibi Stg Tablolarında fk kullanılmamasını istedi	Ulaş stg tablolarına fk koymayalım data tipleri ile düz create edelim dedi. mevcut olanları drop ediyormuş.	cmryo42ek000fgnlvb4j80hsk	cmryo42ek000fgnlvb4j80hsk	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.962784	2026-10-28 11:31:38.962784	\N
8c367d53-b650-4bcc-bf5f-4f47fefb1364	1	\N	Aktarım için Evdb vt'den alınması gereken alanlar	iptal.created_at\r\niptal.created_by\r\nislem.created_at\r\nislem.created_by\r\nislem_hesap.otomatik_karar_tutarı alanlarının evdb'den alınması için dwhta çalıştırılacak sql\r\nhttps://jira.gelirler.gov.tr/browse/EHACIZBANKA-54	cmryo5wpz000ggnlvfn48oath	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.963606	2026-10-28 11:31:38.963606	\N
87de247e-2c1c-46d8-ae7a-38d196b05ddb	1	\N	oturum_aud tablosu oluşturulması	oturum tablosunda zamanı geçmiş kayıtlar silinerek tablonun az kayıtlı ve performanslı kalması adına aud oluşturulması. vt ekibi performans da fark yok derse ana tabloda kaladabilir. yinede tasarım hazır olsun.	cmryo42ek000fgnlvb4j80hsk	cmryo42ek000fgnlvb4j80hsk	IN_PROGRESS	NORMAL	\N	2026-10-28 11:31:38.964379	2026-10-28 11:31:38.964379	\N
630ea604-c440-4686-b534-8bd79b44c44a	1	\N	HACIZ_ISTEK - HACIZ_ISTEK_HISTORY ortak hbnolar ve 32 char'ı geçen şirket adları Kontrolü	Ayrıntılar 22.08.2026 Cmt 10:38'de mail atıldı. 2022den sonraki kayıtlar birçok history tablosunda bulunuyor. evdo.EHACIZBILDIRISI tarafında da aktif bulunuyor.	cmryo5wpz000ggnlvfn48oath	cmrymq3ol0000gnf71bu5x88i	TODO	NORMAL	\N	2026-10-28 11:31:38.965209	2026-10-28 11:31:38.965209	\N
26001640-91f2-4132-a761-fe6f78ef9ca8	1	\N	BANKACEVAPUSERLOG ile HACIZ_ISLEM ve HACIZ_ISLEM_HISTORY tablolarının ilişki kuralı	BANKACEVAPUSERLOG tablosunda olan bazı kayıtlar HACIZ_ISLEM tablosunda yok\r\nSELECT * FROM BANKACEVAPUSERLOG WHERE HBNO IN ('2019111962A000058547','2012111662AUs0004427','2016033062A000024841')\r\nSELECT * FROM EHACIZ..HACIZ_ISLEM WHERE HBNO IN ('2019111962A000058547','2012111662AUs0004427','2016033062A000024841')\r\nSELECT * FROM EHACIZ..HACIZ_ISLEM_HISTORY WHERE HBNO IN ('2019111962A000058547','2012111662AUs0004427','2016033062A000024841')	cmryo5wpz000ggnlvfn48oath	cmrymq3ol0000gnf71bu5x88i	TODO	NORMAL	\N	2026-10-28 11:31:38.965968	2026-10-28 11:31:38.965968	\N
ba5f9cb1-cc12-42a3-b565-87c9bfd33bad	1	\N	HACIZ_CEVAP_HISTORY_to_hareket	Engin abi ,\r\nhareket tablosuna Banka cevabı hareketi olarak history dende kayıtları alıyorum.\r\nhareket 5 bankanın cevabı olduğu için history deki iptal eden optime ve kullanıcı kodunu bu adıma karıştırmadım. \r\niptal edilmişde olsa Banka Cevap Bildirimi açısından bir şey değişmez diye düşündüm.\r\n\r\nscript aşağıda uygunmudur ne dersin?\r\n\r\n--history e atılmışda olsa bankanın cevabı şeklinde kaydedilcek obj 1 çünkü banka cevap verdiğinde 1 di.\r\n\r\nCREATE OR REPLACE VIEW dbo.HACIZ_CEVAP_HISTORY_to_hareket AS\r\n\r\nSELECT\r\n\r\ncevap.OID AS sybase_cevap_oid,\r\n\r\ncevap.PAKET_ID AS sybase_paket_id,\r\n\r\n'postgres id' AS id,\r\n\r\n'postgres istek id' AS istek_id,\r\n\r\npaket.KURUM_KOD AS kullanici_kodu,\r\n\r\n5 AS hareket_tipi,\r\n\r\n'Banka Cevap Bildirimi' AS hareket_tipi_aciklama,\r\n\r\nNULL AS iptal_neden_kod,\r\n\r\npaket.DOSYA_ZAMAN AS hareket_zamani,\r\n\r\npaket.KURUM_KOD AS created_by,\r\n\r\npaket.DOSYA_ZAMAN AS created_at,\r\n\r\npaket.KURUM_KOD AS updated_by,\r\n\r\npaket.DOSYA_ZAMAN AS updated_at,\r\n\r\n1 AS obj_version\r\n\r\nFROM HACIZ_CEVAP_HISTORY cevap,PAKET_ISLEM paket, HACIZ_ISTEK_HISTORY istek\r\n\r\nWHERE paket.PAKET_ID = cevap.PAKET_ID AND\r\n\r\npaket.KURUM_KOD=cevap.BANKA_KODU\r\n\r\nand cevap.HBNO= istek.HBNO\r\n\r\nand cevap.VDKODU = istek.VDKODU	cmryo42ek000fgnlvb4j80hsk	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.96666	2026-10-28 11:31:38.96666	\N
0e6d619f-1853-4d86-bc48-b0b10571cc60	1	\N	oturum tablosuna index unique belirlenmesi	oturum tablosından session id çıkınca unique index kaldırıldı mecburen. yeni halinde indexler ve uniqueler ne olmalı. eski halinde index banka_kodu\r\nunique index banka_kodu,session_id\r\nunique index tip,session_id vardı.	cmryo42ek000fgnlvb4j80hsk	cmryo42ek000fgnlvb4j80hsk	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.967561	2026-10-28 11:31:38.967561	\N
cb45e511-7b61-4b02-9b89-005c55605e5f	1	\N	session id olan tablolara bakılacak	session id kaldırılacak oturum id alınacak ama eski kayıtlarda yok ondan null olsun mu	cmryo42ek000fgnlvb4j80hsk	cmryo42ek000fgnlvb4j80hsk	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.968548	2026-10-28 11:31:38.968548	\N
3701dbd5-6147-49f3-8b00-d3c2a84b26fc	1	\N	EVDO.dbo.PEHACIZMKKKODU yeni sisteme taşınması	EVDO.dbo.PEHACIZMKKKODU  yeni sisteme taşınması ref_mkkkodu	cmryo42ek000fgnlvb4j80hsk	cmryo42ek000fgnlvb4j80hsk	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.969361	2026-10-28 11:31:38.969361	\N
fe831fa8-dfc4-45e8-9aa3-78c715a1cdf1	1	\N	AKtifBank sertifika	Engin abi, Aktifbank 01.09.2026 17:16daki mailinde 08.09.2026 tarihinde 02.59 itibariyle sertifika değiştireceğini ifade etmiş. Unutulmaması için burayada todo olarak işliyorum.	cmryo42ek000fgnlvb4j80hsk	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.970256	2026-10-28 11:31:38.970256	\N
a990b6be-c90d-4133-a69e-1db810fe087e	1	\N	Oturum kullanıcıları sorusu	Engin abi oturum tablosunda kullanıcı kodu yok. banka kodu var. bir bankanın birden fazla kullanıcısı olurmu? oturum tablosu ile oturum_kullanıcı arasında bağ kurmamışız.	cmryo42ek000fgnlvb4j80hsk	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.971038	2026-10-28 11:31:38.971038	\N
73a48205-66ce-489f-8fa6-53c0398e7450	1	\N	paket_cevap banka_kullanici_kodu alanı kalsınmı gitsinmi	PAKET_ISLEM -> paket_cevap oldu \r\ntasarımda banka_kullanici_kodu koymuşuz postgresde yok karar aldıkmı baktık kararlarda yok.\r\npaket_cevap da banka_kullanici_kodu koyalımmı eski uid1 miş bu\r\n\r\n\r\n--PAKET_ISLEM tablosunun karsiligi--\r\n--PAKET_QUEUE dan da alanlar var ama tabloda kayit yok--\r\n--id yeni alan--\r\n--PAKET_ID-->banka_paket_id--\r\n--session_id eskiler icin 0 aslinda PAKET_QUEUE SESSION karsiligi--\r\n--KURUM_KOD char(10) --> banka_kodu ama vtde hep 5 hane kontrol et--\r\n--ISLEM_TIP-->gelen_islem_tipi\r\n--DOKUMAN_SAYI-->gelen_islem_sayisi--\r\n--VERSIYON-->gelen_versiyon--\r\n--DOKUMAN_ISLEM_SAYI-->islenen_islem_sayisi--\r\n--HACIZ_TARIHI-->haciz_tarihi--\r\n--HESAPLANAN_HASH-->hesaplanan_hash--\r\n--GELEN_HASH-->gelen_hash--\r\n--DURUM-->durum_kod\r\n--DURUM-->hata_kodu(hatalı ise)\r\n--HATA-->hata_mesaji--\r\n--banka_kullanici_kodu-->UID1--\r\n--created_by ,updated_by--> GIB ESKI--\r\n--created_at , updated_at --> DOSYA_ZAMAN\r\nCREATE TABLE paket_cevap(\r\n    id \t\t\t\t\tuuid \t\t\tNOT NULL,\r\n\tbanka_paket_id\t\tchar(36)\t\tNOT NULL,\r\n\toturum_id\t\t\tuuid \t\t\tNULL,--paketin geldigi transfer id ama eskilerde bu bos olacak\r\n    banka_kodu          varchar(5)      NOT NULL,-- kurum_kodu banka kodu olarak aktarıldı. 5 haneden büyük kurum kodu var mı?\r\n\tgelen_islem_tipi \tinteger       \tNOT NULL DEFAULT 0,--paketin basligindaki islem tipi--\r\n    gelen_islem_sayisi  integer    \t\tNOT NULL DEFAULT 0,--paketin basligindaki islem sayisi--\r\n\tgelen_versiyon      integer \t\tNOT NULL DEFAULT 0,--paketin basligindaki versiyon--\r\n\tislenen_islem_sayisi integer        NOT NULL DEFAULT 0,--islenen islem sayisi--\r\n\thaciz_tarihi\t\tchar(14)\t\tNOT NULL,--paket basliginda tarih degiskeni--\r\n    hesaplanan_hash     varchar(32),\t\t\t--hesapladigimiz hash\r\n    gelen_hash          varchar(32),\r\n    durum_kod           smallint        NOT NULL DEFAULT 0,\r\n    hata_mesaji         varchar(255),\r\n\tbanka_kullanici_kodu varchar(50)\tNOT NULL,\r\n    created_by          varchar(50)     NOT NULL,\r\n    created_at          timestamp (0)\t    NOT NULL,--PAKET_ISLEM tablosundaki DOSYA_ZAMANI buraya aktarılacak.\r\n    updated_by          varchar(50)     NULL,\r\n    updated_at          timestamp (0)\t    NULL,\r\n    obj_version         int4            NULL,\r\n    CONSTRAINT pk_paket_id PRIMARY KEY (id)\r\n);	cmryo42ek000fgnlvb4j80hsk	cmrymq3ol0000gnf71bu5x88i	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.971763	2026-10-28 11:31:38.971763	\N
31b5ae6f-1ca7-4cef-96ab-3b34c745eddd	1	\N	paket_cevap da hesaplanan_hash alanı yok. giden_hash alanı oluşturulmuş. bu alanın oluşturulması	paket_cevap da hesaplanan_hash alanı yok. giden_hash alanı oluşturulmuş. bu alanın oluşturulması Ulaşdan istenecek	cmryo42ek000fgnlvb4j80hsk	cmryo42ek000fgnlvb4j80hsk	COMPLETED	NORMAL	\N	2026-10-28 11:31:38.97263	2026-10-28 11:31:38.97263	\N
727b89f6-397c-461b-b2d0-05b19d9a358b	1	\N	paket_cevap_kagit,cevap,oturum tabloları index respiti	paket_cevap_kagit indexleri neler olmalı. cevap da belirlenen tckn ve vkn alanları bos olabiliyor indexlenmedi o nedenle indexleyelimmi. oturum tablolarının indexleri ne olsun ?	cmryo42ek000fgnlvb4j80hsk	cmrymq3ol0000gnf71bu5x88i	TODO	NORMAL	\N	2026-10-28 11:31:38.973529	2026-10-28 11:31:38.973529	\N
fc7e307d-fa9e-4f8f-99b3-cf8af30247a0	1	\N	paket cevap soruları	paket_cevap tablosunda iptal edilip edilmediğine dair bir bilgi yok bu bilgi olmalımı? paket islem silinen tablosu paket islem tablosundan çok daha az kolonlu. ilerde bir paket silindiğinde bu bilgiler burayamı alınacak yoksa daha onceki kayıtları tutan bir tablo olarakmı kalacak. nullable olarak eksik kolonları buraya ekleyebiliriz	cmryo42ek000fgnlvb4j80hsk	cmrymq3ol0000gnf71bu5x88i	TODO	NORMAL	\N	2026-10-28 11:31:38.974576	2026-10-28 11:31:38.974576	\N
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

