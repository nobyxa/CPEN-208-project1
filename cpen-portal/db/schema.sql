--
-- PostgreSQL database dump
--

\restrict bX05FMHNaDKedYSoX7VBJyfseLvlWX5jeV2LqUeL81Sv5bNOlHj4hQhqMzkCYV9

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

\unrestrict bX05FMHNaDKedYSoX7VBJyfseLvlWX5jeV2LqUeL81Sv5bNOlHj4hQhqMzkCYV9

