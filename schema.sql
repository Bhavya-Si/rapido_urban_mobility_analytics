--
-- PostgreSQL database dump
--

\restrict oVrCQSH3Cha6wjD8CvMPLKKMpVGiWZFoBxuwZpUjd6YCBRSHsBPbD90ZRiEQ9Ce

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

-- Started on 2025-12-14 23:22:05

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 224 (class 1259 OID 16678)
-- Name: rides_fact; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rides_fact (
    ride_id text NOT NULL,
    service_id integer,
    ride_date date,
    ride_time time without time zone,
    source_id integer,
    destination_id integer,
    duration_minutes integer,
    distance_km double precision,
    ride_status text,
    payment_method text
);


ALTER TABLE public.rides_fact OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16722)
-- Name: congestion_index; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.congestion_index AS
 SELECT source_id,
    EXTRACT(hour FROM ride_time) AS hour_of_day,
    avg(((duration_minutes)::double precision / NULLIF(distance_km, (0)::double precision))) AS congestion_score
   FROM public.rides_fact
  WHERE (ride_status = 'completed'::text)
  GROUP BY source_id, (EXTRACT(hour FROM ride_time));


ALTER VIEW public.congestion_index OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16701)
-- Name: fare_fact; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fare_fact (
    ride_id text NOT NULL,
    ride_charge double precision,
    misc_charge double precision,
    total_fare double precision
);


ALTER TABLE public.fare_fact OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16665)
-- Name: locations_dim; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.locations_dim (
    location_id integer NOT NULL,
    location_name text
);


ALTER TABLE public.locations_dim OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16664)
-- Name: locations_dim_location_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.locations_dim_location_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.locations_dim_location_id_seq OWNER TO postgres;

--
-- TOC entry 5066 (class 0 OID 0)
-- Dependencies: 222
-- Name: locations_dim_location_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.locations_dim_location_id_seq OWNED BY public.locations_dim.location_id;


--
-- TOC entry 219 (class 1259 OID 16642)
-- Name: raw_rapido_rides; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.raw_rapido_rides (
    services text,
    ride_date date,
    ride_time time without time zone,
    ride_status text,
    source text,
    destination text,
    duration integer,
    ride_id text NOT NULL,
    distance double precision,
    ride_charge double precision,
    misc_charge double precision,
    total_fare double precision,
    payment_method text
);


ALTER TABLE public.raw_rapido_rides OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16718)
-- Name: ride_time_band; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.ride_time_band AS
 SELECT ride_id,
        CASE
            WHEN (((EXTRACT(hour FROM ride_time) >= (8)::numeric) AND (EXTRACT(hour FROM ride_time) <= (11)::numeric)) OR ((EXTRACT(hour FROM ride_time) >= (17)::numeric) AND (EXTRACT(hour FROM ride_time) <= (21)::numeric))) THEN 'Peak'::text
            ELSE 'Off-Peak'::text
        END AS time_band
   FROM public.rides_fact;


ALTER VIEW public.ride_time_band OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16653)
-- Name: services_dim; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.services_dim (
    service_id integer NOT NULL,
    service_name text
);


ALTER TABLE public.services_dim OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16652)
-- Name: services_dim_service_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.services_dim_service_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.services_dim_service_id_seq OWNER TO postgres;

--
-- TOC entry 5067 (class 0 OID 0)
-- Dependencies: 220
-- Name: services_dim_service_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.services_dim_service_id_seq OWNED BY public.services_dim.service_id;


--
-- TOC entry 4882 (class 2604 OID 16668)
-- Name: locations_dim location_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.locations_dim ALTER COLUMN location_id SET DEFAULT nextval('public.locations_dim_location_id_seq'::regclass);


--
-- TOC entry 4881 (class 2604 OID 16656)
-- Name: services_dim service_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.services_dim ALTER COLUMN service_id SET DEFAULT nextval('public.services_dim_service_id_seq'::regclass);


-- Completed on 2025-12-14 23:22:05

--
-- PostgreSQL database dump complete
--

\unrestrict oVrCQSH3Cha6wjD8CvMPLKKMpVGiWZFoBxuwZpUjd6YCBRSHsBPbD90ZRiEQ9Ce

