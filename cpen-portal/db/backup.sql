--
-- PostgreSQL database dump
--

\restrict WdrttWThJrSYHtUaAQawQbfV5ztxFvpG0EFWGBMlPag07xuirvIKQHD6ObfVFH2

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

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
-- Name: courses; Type: SCHEMA; Schema: -; Owner: forclass
--

CREATE SCHEMA courses;


ALTER SCHEMA courses OWNER TO forclass;

--
-- Name: get_course_by_id(integer); Type: FUNCTION; Schema: courses; Owner: forclass
--

CREATE FUNCTION courses.get_course_by_id(p_course_id integer) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE 
    json_result_obj TEXT DEFAULT '';
BEGIN
    json_result_obj = json_build_object('success', true, 'data', row_to_json(t))
    FROM (SELECT * FROM courses.courses WHERE course_id = p_course_id) t;

    IF json_result_obj IS NULL THEN
        json_result_obj = json_build_object('success', false, 'msg', 'Course not found');
    END IF;

    RETURN json_result_obj;
END;
$$;


ALTER FUNCTION courses.get_course_by_id(p_course_id integer) OWNER TO forclass;

--
-- Name: select_all_courses(); Type: FUNCTION; Schema: courses; Owner: forclass
--

CREATE FUNCTION courses.select_all_courses() RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE 
    json_result_obj TEXT DEFAULT '';
BEGIN
      json_result_obj= json_build_object('success',true,'data',array_to_json(array_agg(row_to_json(t))))
 from (SELECT * FROM courses.courses) t;
IF  json_result_obj IS NULL THEN
     json_result_obj = json_build_object('success',false,'msg','Error Loading Data');
END IF;
  RETURN json_result_obj;
END;
$$;


ALTER FUNCTION courses.select_all_courses() OWNER TO forclass;

--
-- Name: get_outstanding_fees(); Type: FUNCTION; Schema: public; Owner: forclass
--

CREATE FUNCTION public.get_outstanding_fees() RETURNS json
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN (
        SELECT json_agg(
            json_build_object(
                'student_id', s.student_id,
                'index_number', s.index_number,
                'full_name', s.full_name,
                'total_fee_due', s.total_fee_due,
                'total_paid', COALESCE(SUM(p.amount_paid), 0),
                'outstanding_balance', (s.total_fee_due - COALESCE(SUM(p.amount_paid), 0))
            )
        )
        FROM students s
        LEFT JOIN fee_payments p ON s.student_id = p.student_id
        GROUP BY s.student_id, s.index_number, s.full_name, s.total_fee_due
    );
END;
$$;


ALTER FUNCTION public.get_outstanding_fees() OWNER TO forclass;

--
-- Name: get_outstanding_fees_json(); Type: FUNCTION; Schema: public; Owner: forclass
--

CREATE FUNCTION public.get_outstanding_fees_json() RETURNS json
    LANGUAGE plpgsql
    AS $$
DECLARE
    result json;
BEGIN
    SELECT json_agg(t) INTO result
    FROM (
        SELECT
            s.student_id,
            s.index_number,
            s.full_name,
            COALESCE(s.total_fee_due, 0) AS total_billed,
            COALESCE(SUM(fp.amount_paid), 0) AS total_paid,
            (COALESCE(s.total_fee_due, 0) - COALESCE(SUM(fp.amount_paid), 0)) AS outstanding_balance
        FROM students s
        LEFT JOIN fee_payments fp ON s.student_id = fp.student_id
        GROUP BY s.student_id, s.index_number, s.full_name, s.total_fee_due
    ) t;

    RETURN result;
END;
$$;


ALTER FUNCTION public.get_outstanding_fees_json() OWNER TO forclass;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: courses; Type: TABLE; Schema: courses; Owner: forclass
--

CREATE TABLE courses.courses (
    course_id integer NOT NULL,
    course_code character varying(10) NOT NULL,
    course_name character varying(100) NOT NULL
);


ALTER TABLE courses.courses OWNER TO forclass;

--
-- Name: courses_course_id_seq; Type: SEQUENCE; Schema: courses; Owner: forclass
--

CREATE SEQUENCE courses.courses_course_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE courses.courses_course_id_seq OWNER TO forclass;

--
-- Name: courses_course_id_seq; Type: SEQUENCE OWNED BY; Schema: courses; Owner: forclass
--

ALTER SEQUENCE courses.courses_course_id_seq OWNED BY courses.courses.course_id;


--
-- Name: course_assignments; Type: TABLE; Schema: public; Owner: forclass
--

CREATE TABLE public.course_assignments (
    assignment_id integer NOT NULL,
    lecturer_id integer,
    course_id integer,
    semester character varying(20) NOT NULL
);


ALTER TABLE public.course_assignments OWNER TO forclass;

--
-- Name: course_assignments_assignment_id_seq; Type: SEQUENCE; Schema: public; Owner: forclass
--

CREATE SEQUENCE public.course_assignments_assignment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.course_assignments_assignment_id_seq OWNER TO forclass;

--
-- Name: course_assignments_assignment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: forclass
--

ALTER SEQUENCE public.course_assignments_assignment_id_seq OWNED BY public.course_assignments.assignment_id;


--
-- Name: courses; Type: TABLE; Schema: public; Owner: forclass
--

CREATE TABLE public.courses (
    course_id integer NOT NULL,
    course_code character varying(10) NOT NULL,
    course_title character varying(100) NOT NULL
);


ALTER TABLE public.courses OWNER TO forclass;

--
-- Name: courses_course_id_seq; Type: SEQUENCE; Schema: public; Owner: forclass
--

CREATE SEQUENCE public.courses_course_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.courses_course_id_seq OWNER TO forclass;

--
-- Name: courses_course_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: forclass
--

ALTER SEQUENCE public.courses_course_id_seq OWNED BY public.courses.course_id;


--
-- Name: enrollments; Type: TABLE; Schema: public; Owner: forclass
--

CREATE TABLE public.enrollments (
    enrollment_id integer NOT NULL,
    student_id integer,
    course_id integer,
    semester character varying(20) NOT NULL
);


ALTER TABLE public.enrollments OWNER TO forclass;

--
-- Name: enrollments_enrollment_id_seq; Type: SEQUENCE; Schema: public; Owner: forclass
--

CREATE SEQUENCE public.enrollments_enrollment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.enrollments_enrollment_id_seq OWNER TO forclass;

--
-- Name: enrollments_enrollment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: forclass
--

ALTER SEQUENCE public.enrollments_enrollment_id_seq OWNED BY public.enrollments.enrollment_id;


--
-- Name: fee_payments; Type: TABLE; Schema: public; Owner: forclass
--

CREATE TABLE public.fee_payments (
    payment_id integer NOT NULL,
    student_id integer,
    amount_paid numeric(10,2) NOT NULL,
    payment_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.fee_payments OWNER TO forclass;

--
-- Name: fee_payments_payment_id_seq; Type: SEQUENCE; Schema: public; Owner: forclass
--

CREATE SEQUENCE public.fee_payments_payment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.fee_payments_payment_id_seq OWNER TO forclass;

--
-- Name: fee_payments_payment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: forclass
--

ALTER SEQUENCE public.fee_payments_payment_id_seq OWNED BY public.fee_payments.payment_id;


--
-- Name: lecturers; Type: TABLE; Schema: public; Owner: forclass
--

CREATE TABLE public.lecturers (
    lecturer_id integer NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(100) NOT NULL
);


ALTER TABLE public.lecturers OWNER TO forclass;

--
-- Name: lecturers_lecturer_id_seq; Type: SEQUENCE; Schema: public; Owner: forclass
--

CREATE SEQUENCE public.lecturers_lecturer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.lecturers_lecturer_id_seq OWNER TO forclass;

--
-- Name: lecturers_lecturer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: forclass
--

ALTER SEQUENCE public.lecturers_lecturer_id_seq OWNED BY public.lecturers.lecturer_id;


--
-- Name: students; Type: TABLE; Schema: public; Owner: forclass
--

CREATE TABLE public.students (
    student_id integer NOT NULL,
    index_number character varying(10) NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    total_fee_due numeric(10,2) DEFAULT 5000.00
);


ALTER TABLE public.students OWNER TO forclass;

--
-- Name: students_student_id_seq; Type: SEQUENCE; Schema: public; Owner: forclass
--

CREATE SEQUENCE public.students_student_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.students_student_id_seq OWNER TO forclass;

--
-- Name: students_student_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: forclass
--

ALTER SEQUENCE public.students_student_id_seq OWNED BY public.students.student_id;


--
-- Name: ta_assignments; Type: TABLE; Schema: public; Owner: forclass
--

CREATE TABLE public.ta_assignments (
    ta_assignment_id integer NOT NULL,
    lecturer_id integer,
    ta_id integer,
    academic_year character varying(20) NOT NULL
);


ALTER TABLE public.ta_assignments OWNER TO forclass;

--
-- Name: ta_assignments_ta_assignment_id_seq; Type: SEQUENCE; Schema: public; Owner: forclass
--

CREATE SEQUENCE public.ta_assignments_ta_assignment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ta_assignments_ta_assignment_id_seq OWNER TO forclass;

--
-- Name: ta_assignments_ta_assignment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: forclass
--

ALTER SEQUENCE public.ta_assignments_ta_assignment_id_seq OWNED BY public.ta_assignments.ta_assignment_id;


--
-- Name: teaching_assistants; Type: TABLE; Schema: public; Owner: forclass
--

CREATE TABLE public.teaching_assistants (
    ta_id integer NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(100) NOT NULL
);


ALTER TABLE public.teaching_assistants OWNER TO forclass;

--
-- Name: teaching_assistants_ta_id_seq; Type: SEQUENCE; Schema: public; Owner: forclass
--

CREATE SEQUENCE public.teaching_assistants_ta_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.teaching_assistants_ta_id_seq OWNER TO forclass;

--
-- Name: teaching_assistants_ta_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: forclass
--

ALTER SEQUENCE public.teaching_assistants_ta_id_seq OWNED BY public.teaching_assistants.ta_id;


--
-- Name: courses course_id; Type: DEFAULT; Schema: courses; Owner: forclass
--

ALTER TABLE ONLY courses.courses ALTER COLUMN course_id SET DEFAULT nextval('courses.courses_course_id_seq'::regclass);


--
-- Name: course_assignments assignment_id; Type: DEFAULT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.course_assignments ALTER COLUMN assignment_id SET DEFAULT nextval('public.course_assignments_assignment_id_seq'::regclass);


--
-- Name: courses course_id; Type: DEFAULT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.courses ALTER COLUMN course_id SET DEFAULT nextval('public.courses_course_id_seq'::regclass);


--
-- Name: enrollments enrollment_id; Type: DEFAULT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.enrollments ALTER COLUMN enrollment_id SET DEFAULT nextval('public.enrollments_enrollment_id_seq'::regclass);


--
-- Name: fee_payments payment_id; Type: DEFAULT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.fee_payments ALTER COLUMN payment_id SET DEFAULT nextval('public.fee_payments_payment_id_seq'::regclass);


--
-- Name: lecturers lecturer_id; Type: DEFAULT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.lecturers ALTER COLUMN lecturer_id SET DEFAULT nextval('public.lecturers_lecturer_id_seq'::regclass);


--
-- Name: students student_id; Type: DEFAULT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.students ALTER COLUMN student_id SET DEFAULT nextval('public.students_student_id_seq'::regclass);


--
-- Name: ta_assignments ta_assignment_id; Type: DEFAULT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.ta_assignments ALTER COLUMN ta_assignment_id SET DEFAULT nextval('public.ta_assignments_ta_assignment_id_seq'::regclass);


--
-- Name: teaching_assistants ta_id; Type: DEFAULT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.teaching_assistants ALTER COLUMN ta_id SET DEFAULT nextval('public.teaching_assistants_ta_id_seq'::regclass);


--
-- Data for Name: courses; Type: TABLE DATA; Schema: courses; Owner: forclass
--

COPY courses.courses (course_id, course_code, course_name) FROM stdin;
1	COE201	Communications
2	COE202	Digital Circuits
3	COE203	Database Systems
4	MATH201	Linear Algebra
5	COE204	Python Programming
6	COE205	C++ Programming
7	MATH202	Discrete Mathematics
8	COE206	Data Structures
9	COE207	Computer Architecture
10	ENG201	Academic Writing II
\.


--
-- Data for Name: course_assignments; Type: TABLE DATA; Schema: public; Owner: forclass
--

COPY public.course_assignments (assignment_id, lecturer_id, course_id, semester) FROM stdin;
1	1	1	2025/2026 Sem 2
2	2	2	2025/2026 Sem 2
3	3	3	2025/2026 Sem 2
4	4	4	2025/2026 Sem 2
5	5	5	2025/2026 Sem 2
6	6	6	2025/2026 Sem 2
7	7	7	2025/2026 Sem 2
\.


--
-- Data for Name: courses; Type: TABLE DATA; Schema: public; Owner: forclass
--

COPY public.courses (course_id, course_code, course_title) FROM stdin;
1	CPEN204	Data Structures and Algorithms
2	CPEN206	Linear Circuits
3	CPEN208	Software Engineering
4	CPEN212	Data Communications
5	CBAS210	Academic Writing II
6	CPEN202	Computer Systems Design
7	SENG202	Discrete Mathematics
\.


--
-- Data for Name: enrollments; Type: TABLE DATA; Schema: public; Owner: forclass
--

COPY public.enrollments (enrollment_id, student_id, course_id, semester) FROM stdin;
1	1	1	2025/2026 Sem 2
2	2	1	2025/2026 Sem 2
3	3	1	2025/2026 Sem 2
4	4	1	2025/2026 Sem 2
5	5	1	2025/2026 Sem 2
6	6	1	2025/2026 Sem 2
7	7	1	2025/2026 Sem 2
8	8	1	2025/2026 Sem 2
9	9	1	2025/2026 Sem 2
10	10	1	2025/2026 Sem 2
11	11	1	2025/2026 Sem 2
12	12	1	2025/2026 Sem 2
13	13	1	2025/2026 Sem 2
14	14	1	2025/2026 Sem 2
15	15	1	2025/2026 Sem 2
16	16	1	2025/2026 Sem 2
17	17	1	2025/2026 Sem 2
18	18	1	2025/2026 Sem 2
19	19	1	2025/2026 Sem 2
20	20	1	2025/2026 Sem 2
21	21	1	2025/2026 Sem 2
22	22	1	2025/2026 Sem 2
23	23	1	2025/2026 Sem 2
24	24	1	2025/2026 Sem 2
25	25	1	2025/2026 Sem 2
26	26	1	2025/2026 Sem 2
27	27	1	2025/2026 Sem 2
28	28	1	2025/2026 Sem 2
29	29	1	2025/2026 Sem 2
30	30	1	2025/2026 Sem 2
31	31	1	2025/2026 Sem 2
32	32	1	2025/2026 Sem 2
33	33	1	2025/2026 Sem 2
34	34	1	2025/2026 Sem 2
35	35	1	2025/2026 Sem 2
36	36	1	2025/2026 Sem 2
37	37	1	2025/2026 Sem 2
38	38	1	2025/2026 Sem 2
39	39	1	2025/2026 Sem 2
40	40	1	2025/2026 Sem 2
41	41	1	2025/2026 Sem 2
42	42	1	2025/2026 Sem 2
43	43	1	2025/2026 Sem 2
44	44	1	2025/2026 Sem 2
45	45	1	2025/2026 Sem 2
46	46	1	2025/2026 Sem 2
47	47	1	2025/2026 Sem 2
48	48	1	2025/2026 Sem 2
49	49	1	2025/2026 Sem 2
50	50	1	2025/2026 Sem 2
51	51	1	2025/2026 Sem 2
52	52	1	2025/2026 Sem 2
53	53	1	2025/2026 Sem 2
54	54	1	2025/2026 Sem 2
55	55	1	2025/2026 Sem 2
56	56	1	2025/2026 Sem 2
57	57	1	2025/2026 Sem 2
58	58	1	2025/2026 Sem 2
59	59	1	2025/2026 Sem 2
60	60	1	2025/2026 Sem 2
61	61	1	2025/2026 Sem 2
62	62	1	2025/2026 Sem 2
63	63	1	2025/2026 Sem 2
64	64	1	2025/2026 Sem 2
65	65	1	2025/2026 Sem 2
66	66	1	2025/2026 Sem 2
67	67	1	2025/2026 Sem 2
68	68	1	2025/2026 Sem 2
69	69	1	2025/2026 Sem 2
70	70	1	2025/2026 Sem 2
71	1	2	2025/2026 Sem 2
72	2	2	2025/2026 Sem 2
73	3	2	2025/2026 Sem 2
74	4	2	2025/2026 Sem 2
75	5	2	2025/2026 Sem 2
76	6	2	2025/2026 Sem 2
77	7	2	2025/2026 Sem 2
78	8	2	2025/2026 Sem 2
79	9	2	2025/2026 Sem 2
80	10	2	2025/2026 Sem 2
81	11	2	2025/2026 Sem 2
82	12	2	2025/2026 Sem 2
83	13	2	2025/2026 Sem 2
84	14	2	2025/2026 Sem 2
85	15	2	2025/2026 Sem 2
86	16	2	2025/2026 Sem 2
87	17	2	2025/2026 Sem 2
88	18	2	2025/2026 Sem 2
89	19	2	2025/2026 Sem 2
90	20	2	2025/2026 Sem 2
91	21	2	2025/2026 Sem 2
92	22	2	2025/2026 Sem 2
93	23	2	2025/2026 Sem 2
94	24	2	2025/2026 Sem 2
95	25	2	2025/2026 Sem 2
96	26	2	2025/2026 Sem 2
97	27	2	2025/2026 Sem 2
98	28	2	2025/2026 Sem 2
99	29	2	2025/2026 Sem 2
100	30	2	2025/2026 Sem 2
101	31	2	2025/2026 Sem 2
102	32	2	2025/2026 Sem 2
103	33	2	2025/2026 Sem 2
104	34	2	2025/2026 Sem 2
105	35	2	2025/2026 Sem 2
106	36	2	2025/2026 Sem 2
107	37	2	2025/2026 Sem 2
108	38	2	2025/2026 Sem 2
109	39	2	2025/2026 Sem 2
110	40	2	2025/2026 Sem 2
111	41	2	2025/2026 Sem 2
112	42	2	2025/2026 Sem 2
113	43	2	2025/2026 Sem 2
114	44	2	2025/2026 Sem 2
115	45	2	2025/2026 Sem 2
116	46	2	2025/2026 Sem 2
117	47	2	2025/2026 Sem 2
118	48	2	2025/2026 Sem 2
119	49	2	2025/2026 Sem 2
120	50	2	2025/2026 Sem 2
121	51	2	2025/2026 Sem 2
122	52	2	2025/2026 Sem 2
123	53	2	2025/2026 Sem 2
124	54	2	2025/2026 Sem 2
125	55	2	2025/2026 Sem 2
126	56	2	2025/2026 Sem 2
127	57	2	2025/2026 Sem 2
128	58	2	2025/2026 Sem 2
129	59	2	2025/2026 Sem 2
130	60	2	2025/2026 Sem 2
131	61	2	2025/2026 Sem 2
132	62	2	2025/2026 Sem 2
133	63	2	2025/2026 Sem 2
134	64	2	2025/2026 Sem 2
135	65	2	2025/2026 Sem 2
136	66	2	2025/2026 Sem 2
137	67	2	2025/2026 Sem 2
138	68	2	2025/2026 Sem 2
139	69	2	2025/2026 Sem 2
140	70	2	2025/2026 Sem 2
141	1	3	2025/2026 Sem 2
142	2	3	2025/2026 Sem 2
143	3	3	2025/2026 Sem 2
144	4	3	2025/2026 Sem 2
145	5	3	2025/2026 Sem 2
146	6	3	2025/2026 Sem 2
147	7	3	2025/2026 Sem 2
148	8	3	2025/2026 Sem 2
149	9	3	2025/2026 Sem 2
150	10	3	2025/2026 Sem 2
151	11	3	2025/2026 Sem 2
152	12	3	2025/2026 Sem 2
153	13	3	2025/2026 Sem 2
154	14	3	2025/2026 Sem 2
155	15	3	2025/2026 Sem 2
156	16	3	2025/2026 Sem 2
157	17	3	2025/2026 Sem 2
158	18	3	2025/2026 Sem 2
159	19	3	2025/2026 Sem 2
160	20	3	2025/2026 Sem 2
161	21	3	2025/2026 Sem 2
162	22	3	2025/2026 Sem 2
163	23	3	2025/2026 Sem 2
164	24	3	2025/2026 Sem 2
165	25	3	2025/2026 Sem 2
166	26	3	2025/2026 Sem 2
167	27	3	2025/2026 Sem 2
168	28	3	2025/2026 Sem 2
169	29	3	2025/2026 Sem 2
170	30	3	2025/2026 Sem 2
171	31	3	2025/2026 Sem 2
172	32	3	2025/2026 Sem 2
173	33	3	2025/2026 Sem 2
174	34	3	2025/2026 Sem 2
175	35	3	2025/2026 Sem 2
176	36	3	2025/2026 Sem 2
177	37	3	2025/2026 Sem 2
178	38	3	2025/2026 Sem 2
179	39	3	2025/2026 Sem 2
180	40	3	2025/2026 Sem 2
181	41	3	2025/2026 Sem 2
182	42	3	2025/2026 Sem 2
183	43	3	2025/2026 Sem 2
184	44	3	2025/2026 Sem 2
185	45	3	2025/2026 Sem 2
186	46	3	2025/2026 Sem 2
187	47	3	2025/2026 Sem 2
188	48	3	2025/2026 Sem 2
189	49	3	2025/2026 Sem 2
190	50	3	2025/2026 Sem 2
191	51	3	2025/2026 Sem 2
192	52	3	2025/2026 Sem 2
193	53	3	2025/2026 Sem 2
194	54	3	2025/2026 Sem 2
195	55	3	2025/2026 Sem 2
196	56	3	2025/2026 Sem 2
197	57	3	2025/2026 Sem 2
198	58	3	2025/2026 Sem 2
199	59	3	2025/2026 Sem 2
200	60	3	2025/2026 Sem 2
201	61	3	2025/2026 Sem 2
202	62	3	2025/2026 Sem 2
203	63	3	2025/2026 Sem 2
204	64	3	2025/2026 Sem 2
205	65	3	2025/2026 Sem 2
206	66	3	2025/2026 Sem 2
207	67	3	2025/2026 Sem 2
208	68	3	2025/2026 Sem 2
209	69	3	2025/2026 Sem 2
210	70	3	2025/2026 Sem 2
211	1	4	2025/2026 Sem 2
212	2	4	2025/2026 Sem 2
213	3	4	2025/2026 Sem 2
214	4	4	2025/2026 Sem 2
215	5	4	2025/2026 Sem 2
216	6	4	2025/2026 Sem 2
217	7	4	2025/2026 Sem 2
218	8	4	2025/2026 Sem 2
219	9	4	2025/2026 Sem 2
220	10	4	2025/2026 Sem 2
221	11	4	2025/2026 Sem 2
222	12	4	2025/2026 Sem 2
223	13	4	2025/2026 Sem 2
224	14	4	2025/2026 Sem 2
225	15	4	2025/2026 Sem 2
226	16	4	2025/2026 Sem 2
227	17	4	2025/2026 Sem 2
228	18	4	2025/2026 Sem 2
229	19	4	2025/2026 Sem 2
230	20	4	2025/2026 Sem 2
231	21	4	2025/2026 Sem 2
232	22	4	2025/2026 Sem 2
233	23	4	2025/2026 Sem 2
234	24	4	2025/2026 Sem 2
235	25	4	2025/2026 Sem 2
236	26	4	2025/2026 Sem 2
237	27	4	2025/2026 Sem 2
238	28	4	2025/2026 Sem 2
239	29	4	2025/2026 Sem 2
240	30	4	2025/2026 Sem 2
241	31	4	2025/2026 Sem 2
242	32	4	2025/2026 Sem 2
243	33	4	2025/2026 Sem 2
244	34	4	2025/2026 Sem 2
245	35	4	2025/2026 Sem 2
246	36	4	2025/2026 Sem 2
247	37	4	2025/2026 Sem 2
248	38	4	2025/2026 Sem 2
249	39	4	2025/2026 Sem 2
250	40	4	2025/2026 Sem 2
251	41	4	2025/2026 Sem 2
252	42	4	2025/2026 Sem 2
253	43	4	2025/2026 Sem 2
254	44	4	2025/2026 Sem 2
255	45	4	2025/2026 Sem 2
256	46	4	2025/2026 Sem 2
257	47	4	2025/2026 Sem 2
258	48	4	2025/2026 Sem 2
259	49	4	2025/2026 Sem 2
260	50	4	2025/2026 Sem 2
261	51	4	2025/2026 Sem 2
262	52	4	2025/2026 Sem 2
263	53	4	2025/2026 Sem 2
264	54	4	2025/2026 Sem 2
265	55	4	2025/2026 Sem 2
266	56	4	2025/2026 Sem 2
267	57	4	2025/2026 Sem 2
268	58	4	2025/2026 Sem 2
269	59	4	2025/2026 Sem 2
270	60	4	2025/2026 Sem 2
271	61	4	2025/2026 Sem 2
272	62	4	2025/2026 Sem 2
273	63	4	2025/2026 Sem 2
274	64	4	2025/2026 Sem 2
275	65	4	2025/2026 Sem 2
276	66	4	2025/2026 Sem 2
277	67	4	2025/2026 Sem 2
278	68	4	2025/2026 Sem 2
279	69	4	2025/2026 Sem 2
280	70	4	2025/2026 Sem 2
281	1	5	2025/2026 Sem 2
282	2	5	2025/2026 Sem 2
283	3	5	2025/2026 Sem 2
284	4	5	2025/2026 Sem 2
285	5	5	2025/2026 Sem 2
286	6	5	2025/2026 Sem 2
287	7	5	2025/2026 Sem 2
288	8	5	2025/2026 Sem 2
289	9	5	2025/2026 Sem 2
290	10	5	2025/2026 Sem 2
291	11	5	2025/2026 Sem 2
292	12	5	2025/2026 Sem 2
293	13	5	2025/2026 Sem 2
294	14	5	2025/2026 Sem 2
295	15	5	2025/2026 Sem 2
296	16	5	2025/2026 Sem 2
297	17	5	2025/2026 Sem 2
298	18	5	2025/2026 Sem 2
299	19	5	2025/2026 Sem 2
300	20	5	2025/2026 Sem 2
301	21	5	2025/2026 Sem 2
302	22	5	2025/2026 Sem 2
303	23	5	2025/2026 Sem 2
304	24	5	2025/2026 Sem 2
305	25	5	2025/2026 Sem 2
306	26	5	2025/2026 Sem 2
307	27	5	2025/2026 Sem 2
308	28	5	2025/2026 Sem 2
309	29	5	2025/2026 Sem 2
310	30	5	2025/2026 Sem 2
311	31	5	2025/2026 Sem 2
312	32	5	2025/2026 Sem 2
313	33	5	2025/2026 Sem 2
314	34	5	2025/2026 Sem 2
315	35	5	2025/2026 Sem 2
316	36	5	2025/2026 Sem 2
317	37	5	2025/2026 Sem 2
318	38	5	2025/2026 Sem 2
319	39	5	2025/2026 Sem 2
320	40	5	2025/2026 Sem 2
321	41	5	2025/2026 Sem 2
322	42	5	2025/2026 Sem 2
323	43	5	2025/2026 Sem 2
324	44	5	2025/2026 Sem 2
325	45	5	2025/2026 Sem 2
326	46	5	2025/2026 Sem 2
327	47	5	2025/2026 Sem 2
328	48	5	2025/2026 Sem 2
329	49	5	2025/2026 Sem 2
330	50	5	2025/2026 Sem 2
331	51	5	2025/2026 Sem 2
332	52	5	2025/2026 Sem 2
333	53	5	2025/2026 Sem 2
334	54	5	2025/2026 Sem 2
335	55	5	2025/2026 Sem 2
336	56	5	2025/2026 Sem 2
337	57	5	2025/2026 Sem 2
338	58	5	2025/2026 Sem 2
339	59	5	2025/2026 Sem 2
340	60	5	2025/2026 Sem 2
341	61	5	2025/2026 Sem 2
342	62	5	2025/2026 Sem 2
343	63	5	2025/2026 Sem 2
344	64	5	2025/2026 Sem 2
345	65	5	2025/2026 Sem 2
346	66	5	2025/2026 Sem 2
347	67	5	2025/2026 Sem 2
348	68	5	2025/2026 Sem 2
349	69	5	2025/2026 Sem 2
350	70	5	2025/2026 Sem 2
351	1	6	2025/2026 Sem 2
352	2	6	2025/2026 Sem 2
353	3	6	2025/2026 Sem 2
354	4	6	2025/2026 Sem 2
355	5	6	2025/2026 Sem 2
356	6	6	2025/2026 Sem 2
357	7	6	2025/2026 Sem 2
358	8	6	2025/2026 Sem 2
359	9	6	2025/2026 Sem 2
360	10	6	2025/2026 Sem 2
361	11	6	2025/2026 Sem 2
362	12	6	2025/2026 Sem 2
363	13	6	2025/2026 Sem 2
364	14	6	2025/2026 Sem 2
365	15	6	2025/2026 Sem 2
366	16	6	2025/2026 Sem 2
367	17	6	2025/2026 Sem 2
368	18	6	2025/2026 Sem 2
369	19	6	2025/2026 Sem 2
370	20	6	2025/2026 Sem 2
371	21	6	2025/2026 Sem 2
372	22	6	2025/2026 Sem 2
373	23	6	2025/2026 Sem 2
374	24	6	2025/2026 Sem 2
375	25	6	2025/2026 Sem 2
376	26	6	2025/2026 Sem 2
377	27	6	2025/2026 Sem 2
378	28	6	2025/2026 Sem 2
379	29	6	2025/2026 Sem 2
380	30	6	2025/2026 Sem 2
381	31	6	2025/2026 Sem 2
382	32	6	2025/2026 Sem 2
383	33	6	2025/2026 Sem 2
384	34	6	2025/2026 Sem 2
385	35	6	2025/2026 Sem 2
386	36	6	2025/2026 Sem 2
387	37	6	2025/2026 Sem 2
388	38	6	2025/2026 Sem 2
389	39	6	2025/2026 Sem 2
390	40	6	2025/2026 Sem 2
391	41	6	2025/2026 Sem 2
392	42	6	2025/2026 Sem 2
393	43	6	2025/2026 Sem 2
394	44	6	2025/2026 Sem 2
395	45	6	2025/2026 Sem 2
396	46	6	2025/2026 Sem 2
397	47	6	2025/2026 Sem 2
398	48	6	2025/2026 Sem 2
399	49	6	2025/2026 Sem 2
400	50	6	2025/2026 Sem 2
401	51	6	2025/2026 Sem 2
402	52	6	2025/2026 Sem 2
403	53	6	2025/2026 Sem 2
404	54	6	2025/2026 Sem 2
405	55	6	2025/2026 Sem 2
406	56	6	2025/2026 Sem 2
407	57	6	2025/2026 Sem 2
408	58	6	2025/2026 Sem 2
409	59	6	2025/2026 Sem 2
410	60	6	2025/2026 Sem 2
411	61	6	2025/2026 Sem 2
412	62	6	2025/2026 Sem 2
413	63	6	2025/2026 Sem 2
414	64	6	2025/2026 Sem 2
415	65	6	2025/2026 Sem 2
416	66	6	2025/2026 Sem 2
417	67	6	2025/2026 Sem 2
418	68	6	2025/2026 Sem 2
419	69	6	2025/2026 Sem 2
420	70	6	2025/2026 Sem 2
421	1	7	2025/2026 Sem 2
422	2	7	2025/2026 Sem 2
423	3	7	2025/2026 Sem 2
424	4	7	2025/2026 Sem 2
425	5	7	2025/2026 Sem 2
426	6	7	2025/2026 Sem 2
427	7	7	2025/2026 Sem 2
428	8	7	2025/2026 Sem 2
429	9	7	2025/2026 Sem 2
430	10	7	2025/2026 Sem 2
431	11	7	2025/2026 Sem 2
432	12	7	2025/2026 Sem 2
433	13	7	2025/2026 Sem 2
434	14	7	2025/2026 Sem 2
435	15	7	2025/2026 Sem 2
436	16	7	2025/2026 Sem 2
437	17	7	2025/2026 Sem 2
438	18	7	2025/2026 Sem 2
439	19	7	2025/2026 Sem 2
440	20	7	2025/2026 Sem 2
441	21	7	2025/2026 Sem 2
442	22	7	2025/2026 Sem 2
443	23	7	2025/2026 Sem 2
444	24	7	2025/2026 Sem 2
445	25	7	2025/2026 Sem 2
446	26	7	2025/2026 Sem 2
447	27	7	2025/2026 Sem 2
448	28	7	2025/2026 Sem 2
449	29	7	2025/2026 Sem 2
450	30	7	2025/2026 Sem 2
451	31	7	2025/2026 Sem 2
452	32	7	2025/2026 Sem 2
453	33	7	2025/2026 Sem 2
454	34	7	2025/2026 Sem 2
455	35	7	2025/2026 Sem 2
456	36	7	2025/2026 Sem 2
457	37	7	2025/2026 Sem 2
458	38	7	2025/2026 Sem 2
459	39	7	2025/2026 Sem 2
460	40	7	2025/2026 Sem 2
461	41	7	2025/2026 Sem 2
462	42	7	2025/2026 Sem 2
463	43	7	2025/2026 Sem 2
464	44	7	2025/2026 Sem 2
465	45	7	2025/2026 Sem 2
466	46	7	2025/2026 Sem 2
467	47	7	2025/2026 Sem 2
468	48	7	2025/2026 Sem 2
469	49	7	2025/2026 Sem 2
470	50	7	2025/2026 Sem 2
471	51	7	2025/2026 Sem 2
472	52	7	2025/2026 Sem 2
473	53	7	2025/2026 Sem 2
474	54	7	2025/2026 Sem 2
475	55	7	2025/2026 Sem 2
476	56	7	2025/2026 Sem 2
477	57	7	2025/2026 Sem 2
478	58	7	2025/2026 Sem 2
479	59	7	2025/2026 Sem 2
480	60	7	2025/2026 Sem 2
481	61	7	2025/2026 Sem 2
482	62	7	2025/2026 Sem 2
483	63	7	2025/2026 Sem 2
484	64	7	2025/2026 Sem 2
485	65	7	2025/2026 Sem 2
486	66	7	2025/2026 Sem 2
487	67	7	2025/2026 Sem 2
488	68	7	2025/2026 Sem 2
489	69	7	2025/2026 Sem 2
490	70	7	2025/2026 Sem 2
\.


--
-- Data for Name: fee_payments; Type: TABLE DATA; Schema: public; Owner: forclass
--

COPY public.fee_payments (payment_id, student_id, amount_paid, payment_date) FROM stdin;
21	1	5000.00	2025-09-05 10:15:00
22	2	2500.00	2025-09-10 09:30:00
23	3	5000.00	2025-09-06 14:00:00
24	5	1500.00	2025-09-20 11:45:00
25	7	5000.00	2025-09-08 08:50:00
26	10	3000.00	2025-09-15 13:20:00
27	10	2000.00	2025-10-02 10:00:00
28	14	5000.00	2025-09-07 09:00:00
29	18	1000.00	2025-09-25 15:10:00
30	22	5000.00	2025-09-09 12:00:00
31	27	2500.00	2025-09-18 10:30:00
32	31	5000.00	2025-09-06 11:00:00
33	35	4000.00	2025-09-22 14:45:00
34	40	5000.00	2025-09-11 09:15:00
35	44	500.00	2025-09-28 16:00:00
36	50	5000.00	2025-09-10 10:20:00
37	55	3500.00	2025-09-19 13:00:00
38	60	5000.00	2025-09-08 09:45:00
39	65	2000.00	2025-09-21 11:30:00
\.


--
-- Data for Name: lecturers; Type: TABLE DATA; Schema: public; Owner: forclass
--

COPY public.lecturers (lecturer_id, full_name, email) FROM stdin;
1	Dr. Kwame Asiedu	k.asiedu@lecturer.edu.gh
2	Prof. Abena Owusu-Ansah	a.owusu-ansah@lecturer.edu.gh
3	Dr. Yaw Boateng	y.boateng@lecturer.edu.gh
4	Dr. Efua Danso	e.danso@lecturer.edu.gh
5	Prof. Kojo Amankwah	k.amankwah@lecturer.edu.gh
6	Dr. Adjoa Mensah	a.mensah@lecturer.edu.gh
7	Dr. Kwabena Tetteh	k.tetteh@lecturer.edu.gh
\.


--
-- Data for Name: students; Type: TABLE DATA; Schema: public; Owner: forclass
--

COPY public.students (student_id, index_number, full_name, email, total_fee_due) FROM stdin;
1	22384451	Abu Neaquittae Golda	abu.golda@st.edu.gh	5000.00
2	22357814	Adzasa Stephen Yaw	adzasa.stephen@st.edu.gh	5000.00
3	22375367	Afia Beaa Osei-Safo	afia.osei-safo@st.edu.gh	5000.00
4	22397756	Agbemavi Ryan	agbemavi.ryan@st.edu.gh	5000.00
5	22369321	Agormeda Nathaniel Tetteh	agormeda.nathaniel@st.edu.gh	5000.00
6	22301848	Ahmad Mohammed Sahih Kayelgu	ahmad.kayelgu@st.edu.gh	5000.00
7	22339520	Amprofi Yaa Obeng	amprofi.yaa@st.edu.gh	5000.00
8	22333597	Asante Esme Lilian	asante.esme@st.edu.gh	5000.00
9	22268986	Asante Gabriel Kwaku	asante.gabriel@st.edu.gh	5000.00
10	22381577	Botchway Daniel	botchway.daniel@st.edu.gh	5000.00
11	22315830	Brian Assibey-Yeboah	brian.assibey-yeboah@st.edu.gh	5000.00
12	22388189	Caleb Mensah	caleb.mensah@st.edu.gh	5000.00
13	22393520	Cyril Desmond Ofori	cyril.ofori@st.edu.gh	5000.00
14	22312110	David Kwame Odoi-Anim	david.odoi-anim@st.edu.gh	5000.00
15	22300896	Doe Collins Kweku	doe.collins@st.edu.gh	5000.00
16	22397491	Douglas Kwaw Adjei	douglas.adjei@st.edu.gh	5000.00
17	22387715	Dzidzor Apu Apawudza	dzidzor.apawudza@st.edu.gh	5000.00
18	22382302	Edward Kakra Ankrah	edward.ankrah@st.edu.gh	5000.00
19	22379061	Emmanuel Akotuah Osae	emmanuel.osae@st.edu.gh	5000.00
20	22368809	Emmanuel Dery	emmanuel.dery@st.edu.gh	5000.00
21	22370498	Ethan Edric Kweku Nartey	ethan.nartey@st.edu.gh	5000.00
22	22382425	Gilbert Akwasi Sarkodie Yeboah	gilbert.yeboah@st.edu.gh	5000.00
23	22396551	Jerrold Xornam Kyekye	jerrold.kyekye@st.edu.gh	5000.00
24	22398562	Joseph Amankwah	joseph.amankwah@st.edu.gh	5000.00
25	22398596	Joshua Appiah	joshua.appiah@st.edu.gh	5000.00
26	22385323	Jude Gyampoh Addo	jude.addo@st.edu.gh	5000.00
27	22303421	Kemausuor Winambe Tetteh-Kumah	kemausuor.tetteh-kumah@st.edu.gh	5000.00
28	22407033	Kenzi Segbefia	kenzi.segbefia@st.edu.gh	5000.00
29	22299189	Kessey Ntiako David	kessey.david@st.edu.gh	5000.00
30	22407837	Kingsley Caldicock Quartey	kingsley.quartey@st.edu.gh	5000.00
31	22412615	Kofi Boateng Oware-Tano	kofi.oware-tano@st.edu.gh	5000.00
32	22411009	Kwaku Aninkorah Barimah	kwaku.barimah@st.edu.gh	5000.00
33	22382547	Kwame Ayeh Obeng	kwame.obeng@st.edu.gh	5000.00
34	22373317	Kwamena Kesse Quaicoe	kwamena.quaicoe@st.edu.gh	5000.00
35	22339058	Maame Abena Amihere Ahu	maame.ahu@st.edu.gh	5000.00
36	22302628	Maame Araba Grant-Aidoo	maame.grant-aidoo@st.edu.gh	5000.00
37	22396566	Manford Kelvin Oppong	manford.oppong@st.edu.gh	5000.00
38	22325819	Nana Adwoa Dansowaah Odoom	nana.odoom@st.edu.gh	5000.00
39	22344703	Nana Anokye	nana.anokye@st.edu.gh	5000.00
40	22306910	Newlove Yeboaah Kwarfo	newlove.kwarfo@st.edu.gh	5000.00
41	22385472	Obeng Ernest Antwi	obeng.ernest@st.edu.gh	5000.00
42	22399214	Obeng Ruth	obeng.ruth@st.edu.gh	5000.00
43	22263126	Owusu Koranteng Yaw Poku	owusu.poku@st.edu.gh	5000.00
44	22373463	Owusu Nana Boadiwaa	owusu.boadiwaa@st.edu.gh	5000.00
45	22381702	Paula Akosua Asiedua Frimpong	paula.frimpong@st.edu.gh	5000.00
46	22387846	Quaicoo Emile	quaicoo.emile@st.edu.gh	5000.00
47	22263922	Romel Alvin Nii Lartey Lartey	romel.lartey@st.edu.gh	5000.00
48	22401641	Sandra Naa Adaku Mettle	sandra.mettle@st.edu.gh	5000.00
49	22403781	Sekyere Kofi Bempong	sekyere.bempong@st.edu.gh	5000.00
50	22304260	Tetteh Christian Edward Nii Mantey	tetteh.mantey@st.edu.gh	5000.00
51	22304013	Tietaah Sonnu	tietaah.sonnu@st.edu.gh	5000.00
52	22302188	Van Jerry Quansah	van.quansah@st.edu.gh	5000.00
53	22299949	William Enchill	william.enchill@st.edu.gh	5000.00
54	22415339	Kelvin Kwesi Saah	kelvin.saah@st.edu.gh	5000.00
55	22328334	Etsey Hannah Seyram	etsey.seyram@st.edu.gh	5000.00
56	22412982	Adu Mini	adu.mini@st.edu.gh	5000.00
57	22321110	Gideon Nana Osei Amofa	gideon.amofa@st.edu.gh	5000.00
58	22306021	Paul Badu Amponsah	paul.amponsah@st.edu.gh	5000.00
59	22385391	Najiib Abdul-Majeed Stephen	najiib.stephen@st.edu.gh	5000.00
60	22394866	Joshua Kwame Asirifi	joshua.asirifi@st.edu.gh	5000.00
61	22382601	Eklou Juliet	eklou.juliet@st.edu.gh	5000.00
62	22271867	De-Andra Rebecca Ayebo	de-andra.ayebo@st.edu.gh	5000.00
63	224018189	Mas'ud Nasir	masud.nasir@st.edu.gh	5000.00
64	22407018	Daniel Dwomoh Frimpong	daniel.frimpong@st.edu.gh	5000.00
65	22376708	Adjei Priscilla	adjei.priscilla@st.edu.gh	5000.00
66	22377537	Reuben Adomako	reuben.adomako@st.edu.gh	5000.00
67	22400543	Ocansey Frederick	ocansey.frederick@st.edu.gh	5000.00
68	22402666	Dogbatse Darlington	dogbatse.darlington@st.edu.gh	5000.00
69	22416112	Troy Thomas	troy.thomas@st.edu.gh	5000.00
70	22395074	Lydia Tiwaah	lydia.tiwaah@st.edu.gh	5000.00
\.


--
-- Data for Name: ta_assignments; Type: TABLE DATA; Schema: public; Owner: forclass
--

COPY public.ta_assignments (ta_assignment_id, lecturer_id, ta_id, academic_year) FROM stdin;
1	1	1	2025/2026
2	2	2	2025/2026
3	3	3	2025/2026
4	4	4	2025/2026
5	5	5	2025/2026
\.


--
-- Data for Name: teaching_assistants; Type: TABLE DATA; Schema: public; Owner: forclass
--

COPY public.teaching_assistants (ta_id, full_name, email) FROM stdin;
1	Nana Kwesi Boadu	n.boadu@ta.edu.gh
2	Efe Adzo Mensah	e.mensah@ta.edu.gh
3	Kwame Osei Bonsu	k.bonsu@ta.edu.gh
4	Abena Frimpong	a.frimpong@ta.edu.gh
5	Yaw Nti Adjei	y.adjei@ta.edu.gh
\.


--
-- Name: courses_course_id_seq; Type: SEQUENCE SET; Schema: courses; Owner: forclass
--

SELECT pg_catalog.setval('courses.courses_course_id_seq', 10, true);


--
-- Name: course_assignments_assignment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: forclass
--

SELECT pg_catalog.setval('public.course_assignments_assignment_id_seq', 7, true);


--
-- Name: courses_course_id_seq; Type: SEQUENCE SET; Schema: public; Owner: forclass
--

SELECT pg_catalog.setval('public.courses_course_id_seq', 7, true);


--
-- Name: enrollments_enrollment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: forclass
--

SELECT pg_catalog.setval('public.enrollments_enrollment_id_seq', 490, true);


--
-- Name: fee_payments_payment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: forclass
--

SELECT pg_catalog.setval('public.fee_payments_payment_id_seq', 39, true);


--
-- Name: lecturers_lecturer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: forclass
--

SELECT pg_catalog.setval('public.lecturers_lecturer_id_seq', 7, true);


--
-- Name: students_student_id_seq; Type: SEQUENCE SET; Schema: public; Owner: forclass
--

SELECT pg_catalog.setval('public.students_student_id_seq', 70, true);


--
-- Name: ta_assignments_ta_assignment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: forclass
--

SELECT pg_catalog.setval('public.ta_assignments_ta_assignment_id_seq', 5, true);


--
-- Name: teaching_assistants_ta_id_seq; Type: SEQUENCE SET; Schema: public; Owner: forclass
--

SELECT pg_catalog.setval('public.teaching_assistants_ta_id_seq', 5, true);


--
-- Name: courses courses_pkey; Type: CONSTRAINT; Schema: courses; Owner: forclass
--

ALTER TABLE ONLY courses.courses
    ADD CONSTRAINT courses_pkey PRIMARY KEY (course_id);


--
-- Name: course_assignments course_assignments_lecturer_id_course_id_semester_key; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.course_assignments
    ADD CONSTRAINT course_assignments_lecturer_id_course_id_semester_key UNIQUE (lecturer_id, course_id, semester);


--
-- Name: course_assignments course_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.course_assignments
    ADD CONSTRAINT course_assignments_pkey PRIMARY KEY (assignment_id);


--
-- Name: courses courses_course_code_key; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.courses
    ADD CONSTRAINT courses_course_code_key UNIQUE (course_code);


--
-- Name: courses courses_pkey; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.courses
    ADD CONSTRAINT courses_pkey PRIMARY KEY (course_id);


--
-- Name: enrollments enrollments_pkey; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.enrollments
    ADD CONSTRAINT enrollments_pkey PRIMARY KEY (enrollment_id);


--
-- Name: enrollments enrollments_student_id_course_id_semester_key; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.enrollments
    ADD CONSTRAINT enrollments_student_id_course_id_semester_key UNIQUE (student_id, course_id, semester);


--
-- Name: fee_payments fee_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.fee_payments
    ADD CONSTRAINT fee_payments_pkey PRIMARY KEY (payment_id);


--
-- Name: lecturers lecturers_email_key; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.lecturers
    ADD CONSTRAINT lecturers_email_key UNIQUE (email);


--
-- Name: lecturers lecturers_pkey; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.lecturers
    ADD CONSTRAINT lecturers_pkey PRIMARY KEY (lecturer_id);


--
-- Name: students students_email_key; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_email_key UNIQUE (email);


--
-- Name: students students_index_number_key; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_index_number_key UNIQUE (index_number);


--
-- Name: students students_pkey; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_pkey PRIMARY KEY (student_id);


--
-- Name: ta_assignments ta_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.ta_assignments
    ADD CONSTRAINT ta_assignments_pkey PRIMARY KEY (ta_assignment_id);


--
-- Name: ta_assignments ta_assignments_ta_id_academic_year_key; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.ta_assignments
    ADD CONSTRAINT ta_assignments_ta_id_academic_year_key UNIQUE (ta_id, academic_year);


--
-- Name: teaching_assistants teaching_assistants_email_key; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.teaching_assistants
    ADD CONSTRAINT teaching_assistants_email_key UNIQUE (email);


--
-- Name: teaching_assistants teaching_assistants_pkey; Type: CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.teaching_assistants
    ADD CONSTRAINT teaching_assistants_pkey PRIMARY KEY (ta_id);


--
-- Name: course_assignments course_assignments_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.course_assignments
    ADD CONSTRAINT course_assignments_course_id_fkey FOREIGN KEY (course_id) REFERENCES public.courses(course_id) ON DELETE CASCADE;


--
-- Name: course_assignments course_assignments_lecturer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.course_assignments
    ADD CONSTRAINT course_assignments_lecturer_id_fkey FOREIGN KEY (lecturer_id) REFERENCES public.lecturers(lecturer_id) ON DELETE CASCADE;


--
-- Name: enrollments enrollments_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.enrollments
    ADD CONSTRAINT enrollments_course_id_fkey FOREIGN KEY (course_id) REFERENCES public.courses(course_id) ON DELETE CASCADE;


--
-- Name: enrollments enrollments_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.enrollments
    ADD CONSTRAINT enrollments_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(student_id) ON DELETE CASCADE;


--
-- Name: fee_payments fee_payments_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.fee_payments
    ADD CONSTRAINT fee_payments_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(student_id) ON DELETE CASCADE;


--
-- Name: ta_assignments ta_assignments_lecturer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.ta_assignments
    ADD CONSTRAINT ta_assignments_lecturer_id_fkey FOREIGN KEY (lecturer_id) REFERENCES public.lecturers(lecturer_id) ON DELETE CASCADE;


--
-- Name: ta_assignments ta_assignments_ta_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: forclass
--

ALTER TABLE ONLY public.ta_assignments
    ADD CONSTRAINT ta_assignments_ta_id_fkey FOREIGN KEY (ta_id) REFERENCES public.teaching_assistants(ta_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict WdrttWThJrSYHtUaAQawQbfV5ztxFvpG0EFWGBMlPag07xuirvIKQHD6ObfVFH2

