--
-- PostgreSQL database dump
--

\restrict dFwEGNR6ItgZmMP97xbzyBLN9xLwnGup5fG7XxRoSLePiagA9ufyTbwNdo2LBF3

-- Dumped from database version 18.7
-- Dumped by pg_dump version 18.7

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


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: enum_device_connection_logs_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_device_connection_logs_status AS ENUM (
    'connected',
    'disconnected'
);


--
-- Name: enum_user_rooms_scope; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_user_rooms_scope AS ENUM (
    'view',
    'control',
    'manage'
);


--
-- Name: enum_users_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_users_role AS ENUM (
    'super_admin',
    'admin',
    'operator',
    'viewer',
    'guest'
);


--
-- Name: enum_working_time_working_days; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_working_time_working_days AS ENUM (
    'mon',
    'tue',
    'wed',
    'thu',
    'fri',
    'sat',
    'sun'
);


--
-- Name: working_day_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.working_day_enum AS ENUM (
    'mon',
    'tue',
    'wed',
    'thu',
    'fri',
    'sat',
    'sun'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: SequelizeMeta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."SequelizeMeta" (
    name character varying(255) NOT NULL
);


--
-- Name: companies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.companies (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: companies_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.companies_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: companies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.companies_id_seq OWNED BY public.companies.id;


--
-- Name: dashboard_cards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dashboard_cards (
    id integer NOT NULL,
    user_id integer NOT NULL,
    device_id integer NOT NULL,
    address_id integer NOT NULL,
    display_type character varying(255) NOT NULL,
    "position" integer,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    company_id integer NOT NULL
);


--
-- Name: dashboard_cards_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dashboard_cards_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dashboard_cards_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dashboard_cards_id_seq OWNED BY public.dashboard_cards.id;


--
-- Name: device_addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_addresses (
    id integer NOT NULL,
    device_id integer NOT NULL,
    plc_address text NOT NULL,
    label text,
    data_type text DEFAULT 'onoff'::text,
    last_value double precision,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    refresh_rate_ms integer DEFAULT 1000 NOT NULL,
    is_connected boolean DEFAULT false NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: device_addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_addresses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_addresses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_addresses_id_seq OWNED BY public.device_addresses.id;


--
-- Name: device_alarm_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_alarm_events (
    id integer NOT NULL,
    device_id integer NOT NULL,
    address_id integer NOT NULL,
    alarm_rule_id integer NOT NULL,
    event_type character varying(255) NOT NULL,
    value double precision,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: device_alarm_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_alarm_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_alarm_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_alarm_events_id_seq OWNED BY public.device_alarm_events.id;


--
-- Name: device_alarm_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_alarm_rules (
    id integer NOT NULL,
    device_id integer NOT NULL,
    address_id integer NOT NULL,
    name character varying(255) NOT NULL,
    data_type character varying(255) NOT NULL,
    condition_type character varying(255) NOT NULL,
    min_value double precision,
    max_value double precision,
    level_index integer,
    duration_sec integer DEFAULT 0,
    repeat_interval_sec integer DEFAULT 900,
    severity character varying(255) DEFAULT 'warning'::character varying,
    notify_email boolean DEFAULT true,
    email_recipients character varying(255)[],
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: device_alarm_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_alarm_rules_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_alarm_rules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_alarm_rules_id_seq OWNED BY public.device_alarm_rules.id;


--
-- Name: device_alarm_states; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_alarm_states (
    id integer NOT NULL,
    device_id integer NOT NULL,
    address_id integer NOT NULL,
    alarm_rule_id integer NOT NULL,
    is_active boolean DEFAULT false NOT NULL,
    last_triggered_at timestamp with time zone,
    last_value double precision,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: device_alarm_states_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_alarm_states_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_alarm_states_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_alarm_states_id_seq OWNED BY public.device_alarm_states.id;


--
-- Name: device_connection_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_connection_logs (
    id integer NOT NULL,
    device_id integer NOT NULL,
    status public.enum_device_connection_logs_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: device_connection_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_connection_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_connection_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_connection_logs_id_seq OWNED BY public.device_connection_logs.id;


--
-- Name: device_level_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_level_configs (
    id integer NOT NULL,
    level_index integer NOT NULL,
    label character varying(255) NOT NULL,
    mode character varying(255) NOT NULL,
    exact_values double precision[],
    condition_type character varying(255),
    min_value double precision,
    max_value double precision,
    include_min boolean DEFAULT true,
    include_max boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    address_id integer
);


--
-- Name: device_level_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_level_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_level_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_level_configs_id_seq OWNED BY public.device_level_configs.id;


--
-- Name: device_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_logs (
    id integer NOT NULL,
    value double precision NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL,
    address_id integer,
    status integer DEFAULT 1 NOT NULL
);


--
-- Name: device_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_logs_id_seq OWNED BY public.device_logs.id;


--
-- Name: device_number_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_number_configs (
    id integer NOT NULL,
    decimal_places integer DEFAULT 0 NOT NULL,
    scale double precision DEFAULT '1'::double precision NOT NULL,
    "offset" double precision DEFAULT '0'::double precision NOT NULL,
    min_value double precision,
    max_value double precision,
    unit character varying(255),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    address_id integer
);


--
-- Name: device_number_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_number_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_number_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_number_configs_id_seq OWNED BY public.device_number_configs.id;


--
-- Name: device_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.device_types (
    id integer NOT NULL,
    name text NOT NULL,
    description text,
    display_types json DEFAULT '["onoff","number","number_gauge","level"]'::json,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    company_id integer NOT NULL
);


--
-- Name: device_types_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.device_types_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: device_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.device_types_id_seq OWNED BY public.device_types.id;


--
-- Name: devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.devices (
    id integer NOT NULL,
    name text NOT NULL,
    refresh_rate_ms integer DEFAULT 1000 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    last_seen_at timestamp with time zone,
    last_error_at timestamp with time zone,
    room_id integer,
    device_type_id integer,
    company_id integer NOT NULL
);


--
-- Name: devices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.devices_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: devices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.devices_id_seq OWNED BY public.devices.id;


--
-- Name: downtime_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.downtime_logs (
    id integer NOT NULL,
    device_id integer NOT NULL,
    event_type character varying(20) NOT NULL,
    reason character varying(255),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    address_id integer
);


--
-- Name: COLUMN downtime_logs.event_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.downtime_logs.event_type IS 'START=เริ่มหยุด, END=กลับมารัน';


--
-- Name: downtime_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.downtime_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: downtime_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.downtime_logs_id_seq OWNED BY public.downtime_logs.id;


--
-- Name: downtime_products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.downtime_products (
    id integer NOT NULL,
    product_id integer NOT NULL,
    event_type character varying(20) NOT NULL,
    reason character varying(255),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: COLUMN downtime_products.event_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.downtime_products.event_type IS 'START=เริ่มหยุด, END=กลับมารัน';


--
-- Name: downtime_products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.downtime_products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: downtime_products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.downtime_products_id_seq OWNED BY public.downtime_products.id;


--
-- Name: employees; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employees (
    id integer NOT NULL,
    employee_id character varying(50) NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    department character varying(100),
    phone character varying(20),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    "position" character varying(100),
    company_id integer NOT NULL
);


--
-- Name: employees_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.employees_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: employees_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.employees_id_seq OWNED BY public.employees.id;


--
-- Name: interaction_elements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.interaction_elements (
    id integer NOT NULL,
    layout_id integer NOT NULL,
    element_type character varying(50) NOT NULL,
    name character varying(255),
    x_percent numeric(5,2) NOT NULL,
    y_percent numeric(5,2) NOT NULL,
    size_width integer,
    size_height integer,
    font_size integer,
    bg_color character varying(20),
    text_color character varying(20),
    unit character varying(20),
    "precision" integer DEFAULT 0 NOT NULL,
    active_color character varying(20),
    inactive_color character varying(20),
    button_label character varying(50),
    device_id integer,
    address_id integer,
    display_order integer DEFAULT 0 NOT NULL,
    is_visible boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: interaction_elements_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.interaction_elements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: interaction_elements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.interaction_elements_id_seq OWNED BY public.interaction_elements.id;


--
-- Name: interaction_layouts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.interaction_layouts (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    machine_image character varying(500),
    aspect_ratio_width integer DEFAULT 16 NOT NULL,
    aspect_ratio_height integer DEFAULT 9 NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    company_id integer NOT NULL
);


--
-- Name: interaction_layouts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.interaction_layouts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: interaction_layouts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.interaction_layouts_id_seq OWNED BY public.interaction_layouts.id;


--
-- Name: oee_daily_snapshots; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.oee_daily_snapshots (
    id integer NOT NULL,
    product_id integer NOT NULL,
    snapshot_date date NOT NULL,
    oee numeric(5,2) DEFAULT 0 NOT NULL,
    availability numeric(5,2) DEFAULT 0 NOT NULL,
    performance numeric(5,2) DEFAULT 0 NOT NULL,
    quality numeric(5,2) DEFAULT 0 NOT NULL,
    total_output integer DEFAULT 0 NOT NULL,
    total_reject integer DEFAULT 0 NOT NULL,
    downtime_min numeric(8,2) DEFAULT 0 NOT NULL,
    planned_min numeric(8,2) DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    company_id integer NOT NULL,
    counter_output integer,
    counter_reject integer
);


--
-- Name: oee_daily_snapshots_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.oee_daily_snapshots_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: oee_daily_snapshots_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.oee_daily_snapshots_id_seq OWNED BY public.oee_daily_snapshots.id;


--
-- Name: oee_hourly_snapshots; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.oee_hourly_snapshots (
    id integer NOT NULL,
    product_id integer NOT NULL,
    snapshot_hour timestamp with time zone NOT NULL,
    oee numeric(5,2) DEFAULT 0 NOT NULL,
    availability numeric(5,2) DEFAULT 0 NOT NULL,
    performance numeric(5,2) DEFAULT 0 NOT NULL,
    quality numeric(5,2) DEFAULT 0 NOT NULL,
    total_output integer DEFAULT 0 NOT NULL,
    total_reject integer DEFAULT 0 NOT NULL,
    downtime_min numeric(8,2) DEFAULT 0 NOT NULL,
    planned_min numeric(8,2) DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    company_id integer NOT NULL
);


--
-- Name: oee_hourly_snapshots_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.oee_hourly_snapshots_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: oee_hourly_snapshots_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.oee_hourly_snapshots_id_seq OWNED BY public.oee_hourly_snapshots.id;


--
-- Name: plc_write_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plc_write_logs (
    id integer NOT NULL,
    company_id integer,
    user_id integer,
    user_email character varying(255),
    plc_address character varying(50) NOT NULL,
    value double precision,
    success boolean NOT NULL,
    error_message text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: plc_write_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plc_write_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: plc_write_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plc_write_logs_id_seq OWNED BY public.plc_write_logs.id;


--
-- Name: product_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_logs (
    id integer NOT NULL,
    product_id integer NOT NULL,
    plc_onoff_value double precision,
    plc_active_value double precision,
    plc_complete_value double precision,
    created_at timestamp with time zone NOT NULL,
    plc_reject_value double precision
);


--
-- Name: product_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_logs_id_seq OWNED BY public.product_logs.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    image_path text,
    cycle_time double precision,
    plc_address_output character varying(100),
    plc_address_active character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    total_output integer DEFAULT 0,
    plc_address_complete character varying(100),
    plc_address_reject character varying(100),
    reject_output integer DEFAULT 0,
    target_oee double precision,
    target_output integer,
    company_id integer NOT NULL
);


--
-- Name: COLUMN products.cycle_time; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.products.cycle_time IS 'Cycle time in seconds';


--
-- Name: COLUMN products.plc_address_output; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.products.plc_address_output IS 'PLC Address for count signal (ON/OFF)';


--
-- Name: COLUMN products.plc_address_active; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.products.plc_address_active IS 'PLC Address for running status signal';


--
-- Name: COLUMN products.total_output; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.products.total_output IS 'Total output count';


--
-- Name: COLUMN products.plc_address_complete; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.products.plc_address_complete IS 'PLC Address for complete signal';


--
-- Name: COLUMN products.plc_address_reject; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.products.plc_address_reject IS 'PLC Address for reject signal';


--
-- Name: COLUMN products.reject_output; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.products.reject_output IS 'Total reject count';


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    tab_permissions jsonb DEFAULT '{}'::jsonb NOT NULL,
    scope_permissions jsonb DEFAULT '{}'::jsonb NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    company_id integer
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: rooms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rooms (
    id integer NOT NULL,
    name text NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    company_id integer NOT NULL
);


--
-- Name: rooms_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rooms_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rooms_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rooms_id_seq OWNED BY public.rooms.id;


--
-- Name: user_rooms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_rooms (
    id integer NOT NULL,
    user_id integer NOT NULL,
    room_id integer,
    scope character varying(10) DEFAULT 'view'::character varying NOT NULL,
    assigned_by integer,
    assigned_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: user_rooms_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_rooms_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_rooms_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_rooms_id_seq OWNED BY public.user_rooms.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    email character varying(255) NOT NULL,
    password_hash text NOT NULL,
    role character varying(20) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    employee_id integer,
    created_by integer,
    last_login_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    role_id integer,
    company_id integer
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: working_time; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.working_time (
    id integer NOT NULL,
    schedule json DEFAULT '{"monday":{"working_hours":[],"break_times":[]},"tuesday":{"working_hours":[],"break_times":[]},"wednesday":{"working_hours":[],"break_times":[]},"thursday":{"working_hours":[],"break_times":[]},"friday":{"working_hours":[],"break_times":[]},"saturday":{"working_hours":[],"break_times":[]},"sunday":{"working_hours":[],"break_times":[]}}'::json,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    company_id integer NOT NULL
);


--
-- Name: working_time_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.working_time_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: working_time_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.working_time_id_seq OWNED BY public.working_time.id;


--
-- Name: companies id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies ALTER COLUMN id SET DEFAULT nextval('public.companies_id_seq'::regclass);


--
-- Name: dashboard_cards id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_cards ALTER COLUMN id SET DEFAULT nextval('public.dashboard_cards_id_seq'::regclass);


--
-- Name: device_addresses id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_addresses ALTER COLUMN id SET DEFAULT nextval('public.device_addresses_id_seq'::regclass);


--
-- Name: device_alarm_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_events ALTER COLUMN id SET DEFAULT nextval('public.device_alarm_events_id_seq'::regclass);


--
-- Name: device_alarm_rules id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_rules ALTER COLUMN id SET DEFAULT nextval('public.device_alarm_rules_id_seq'::regclass);


--
-- Name: device_alarm_states id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_states ALTER COLUMN id SET DEFAULT nextval('public.device_alarm_states_id_seq'::regclass);


--
-- Name: device_connection_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_connection_logs ALTER COLUMN id SET DEFAULT nextval('public.device_connection_logs_id_seq'::regclass);


--
-- Name: device_level_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_level_configs ALTER COLUMN id SET DEFAULT nextval('public.device_level_configs_id_seq'::regclass);


--
-- Name: device_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_logs ALTER COLUMN id SET DEFAULT nextval('public.device_logs_id_seq'::regclass);


--
-- Name: device_number_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_number_configs ALTER COLUMN id SET DEFAULT nextval('public.device_number_configs_id_seq'::regclass);


--
-- Name: device_types id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_types ALTER COLUMN id SET DEFAULT nextval('public.device_types_id_seq'::regclass);


--
-- Name: devices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices ALTER COLUMN id SET DEFAULT nextval('public.devices_id_seq'::regclass);


--
-- Name: downtime_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downtime_logs ALTER COLUMN id SET DEFAULT nextval('public.downtime_logs_id_seq'::regclass);


--
-- Name: downtime_products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downtime_products ALTER COLUMN id SET DEFAULT nextval('public.downtime_products_id_seq'::regclass);


--
-- Name: employees id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees ALTER COLUMN id SET DEFAULT nextval('public.employees_id_seq'::regclass);


--
-- Name: interaction_elements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interaction_elements ALTER COLUMN id SET DEFAULT nextval('public.interaction_elements_id_seq'::regclass);


--
-- Name: interaction_layouts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interaction_layouts ALTER COLUMN id SET DEFAULT nextval('public.interaction_layouts_id_seq'::regclass);


--
-- Name: oee_daily_snapshots id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_daily_snapshots ALTER COLUMN id SET DEFAULT nextval('public.oee_daily_snapshots_id_seq'::regclass);


--
-- Name: oee_hourly_snapshots id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_hourly_snapshots ALTER COLUMN id SET DEFAULT nextval('public.oee_hourly_snapshots_id_seq'::regclass);


--
-- Name: plc_write_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plc_write_logs ALTER COLUMN id SET DEFAULT nextval('public.plc_write_logs_id_seq'::regclass);


--
-- Name: product_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_logs ALTER COLUMN id SET DEFAULT nextval('public.product_logs_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: rooms id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms ALTER COLUMN id SET DEFAULT nextval('public.rooms_id_seq'::regclass);


--
-- Name: user_rooms id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_rooms ALTER COLUMN id SET DEFAULT nextval('public.user_rooms_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: working_time id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.working_time ALTER COLUMN id SET DEFAULT nextval('public.working_time_id_seq'::regclass);


--
-- Data for Name: SequelizeMeta; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."SequelizeMeta" (name) FROM stdin;
20260112050718-create-working-time.js
20260113042108-create-devices.js
20260113042237-create-device-logs.js
20260113084414-add-device-connection-fields.js
20260113143144-add-last-value-to-devices.js
20260113144030-create-device-connection-logs.js
20260114085730-create-device-number-configs.js
20260115030702-convert-last-value-and-log-value-to-number.js
20260119093117-create-device-level-config.js
20260122094023-create-device-alarm-rules.js
20260122094023-create-device-alarm-states.js
20260122094024-create-device-alarm-events.js
20260127092523-add-first-detected-at-to-alarm-states.js
20260129080019-create-device-addresses.js
20260202154729-modify-device-logs.js
20260203021409-add-refresh-rate-to-device-addresses.js
20260203064527-create-device-alarm-rules-new.js.js
20260203064604-create-device-alarm-stage-new.js.js
20260203064803-create-device-alarm-event-new.js.js
20260204064242-add-connect-to-device-addresses.js
20260210024017-create-dashboard-cards.js
20260224000000-create-interaction-layouts.js
20260224000001-create-interaction-elements.js
20260310064100-create-device-types.js
20260310080200-update-working-time-json.js
20260310081300-create-rooms.js
20260315040400-add-room-id-to-devices.js
20260315071700-add-device-type-id-to-devices.js
20260317000000-add-is-active-to-device-addresses.js
20260421000000-create-products.js
20260421160000-create-downtime-logs.js
20260421230000-add-address-id-to-downtime-logs.js
20260423061212-add-total-output-and-plc-address-complete-to-products.js
20260423000000-create-downtime-products.js
20260424131410-create-product-log.js
20260424133121-create-product-log.js
20260429084700-add-plc-address-reject-to-products.js
20260429084700-add-plc-reject-value-to-product-logs.js
20260430035909-add-reject-output-to-product.js
20260507100000-create-device-alarm-rules.js
20260507000000-create-employees-users-user-rooms.js
20260508000000-modify-user-rooms-room-id-nullable.js
20260511000001-create-working-time.js
20260511000002-create-device-types.js
20260511000003-create-rooms.js
20260511000004-create-employees.js
20260511000005-create-devices.js
20260511000006-create-device-addresses.js
20260511000007-create-device-connection-logs.js
20260511000008-create-device-logs.js
20260511000009-create-device-number-configs.js
20260511000010-create-device-level-configs.js
20260511000011-create-users.js
20260511000012-create-user-rooms.js
20260511000013-create-device-alarm-rules.js
20260511000014-create-device-alarm-states.js
20260511000015-create-device-alarm-events.js
20260511000016-create-dashboard-cards.js
20260511000017-create-interaction-layouts.js
20260511000018-create-interaction-elements.js
20260511000019-create-products.js
20260511000020-create-product-logs.js
20260511000021-create-downtime-logs.js
20260511000022-create-downtime-products.js
20260511000023-create-oee-daily-snapshots.js
20260513000001-add-target-fields-to-products.js
20260514000024-create-oee-hourly-snapshots.js
20260518000001-create-companies.js
20260518000002-create-roles.js
20260518000003-add-role-id-and-company-id-to-users.js
20260518000004-add-company-id-to-roles.js
20260518000005-remove-role-check-constraint.js
20260526000001-add-position-to-employees.js
20260527000001-add-company-id-to-tables.js
20260527000002-backfill-company-id-to-tables.js
20260527000003-set-company-id-not-null.js
20260527000005-fix-roles-unique-constraint.js
20261204000001-add-counter-to-oee-daily-snapshots.js
20261214000001-create-plc-write-logs.js
\.


--
-- Data for Name: companies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.companies (id, name, is_active, created_at, updated_at) FROM stdin;
3	บจก. สยามพรีซิชั่นพาร์ท	t	2026-05-18 15:38:08.752+07	2026-12-21 15:01:01.14584+07
6	บจก. ไทยมอเตอร์แอสเซมบลี	t	2026-12-18 11:39:17.117806+07	2026-12-21 15:01:01.14584+07
4	บจก. นวกิจแพคเกจจิ้ง	t	2026-05-21 09:08:42.519+07	2026-12-21 15:01:01.14584+07
\.


--
-- Data for Name: dashboard_cards; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dashboard_cards (id, user_id, device_id, address_id, display_type, "position", is_active, created_at, updated_at, company_id) FROM stdin;
246	54	649	503	number_gauge	1	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
247	54	655	508	number	10	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
248	54	650	512	onoff	11	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
249	54	651	515	number	12	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
250	54	652	504	onoff	13	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
251	54	653	506	onoff	14	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
252	54	653	505	number_gauge	2	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
253	54	650	511	number_gauge	3	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
254	54	654	507	number_gauge	4	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
255	54	652	516	level	5	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
256	54	649	509	onoff	6	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
257	54	649	510	number	7	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
258	54	650	513	number	8	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
259	54	651	514	onoff	9	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
233	1	648	501	onoff	6	f	2026-04-21 17:44:23.494+07	2026-05-14 10:43:44.863+07	3
137	1	567	368	number	29	t	2026-03-04 16:20:29.555+07	2026-12-14 09:03:18.593+07	3
138	1	608	418	onoff	30	t	2026-03-04 22:55:07.951+07	2026-12-14 09:03:18.593+07	3
139	1	568	370	level	31	t	2026-03-04 22:55:22.666+07	2026-12-14 09:03:18.593+07	3
140	1	568	371	number	32	t	2026-03-04 22:55:32.081+07	2026-12-14 09:03:18.594+07	3
141	1	569	372	onoff	33	t	2026-03-04 23:07:26.144+07	2026-12-14 09:03:18.594+07	3
193	1	610	425	number	54	t	2026-03-05 12:00:47.341+07	2026-12-14 09:03:18.601+07	3
223	1	559	350	onoff	58	t	2026-04-17 09:58:49.395+07	2026-12-14 09:03:18.604+07	3
226	1	559	350	number_gauge	60	t	2026-04-17 11:38:01.556+07	2026-12-14 09:03:18.604+07	3
234	1	648	502	onoff	6	f	2026-04-21 22:43:03.077+07	2026-05-14 10:43:44.863+07	3
240	1	559	350	number_gauge	1	t	2026-05-14 10:43:44.871+07	2026-12-14 09:03:18.579+07	3
224	1	559	350	onoff	13	f	2026-04-17 11:15:15.38+07	2026-05-14 10:43:44.863+07	3
239	1	559	352	number	2	t	2026-05-14 10:41:21.47+07	2026-12-14 09:03:18.58+07	3
238	1	559	351	onoff	3	t	2026-05-13 16:39:51.969+07	2026-12-14 09:03:18.58+07	3
237	1	568	369	onoff	4	t	2026-05-08 17:27:05.843+07	2026-12-14 09:03:18.581+07	3
235	1	573	380	onoff	5	t	2026-05-04 12:50:01.249+07	2026-12-14 09:03:18.581+07	3
231	1	647	499	onoff	6	t	2026-04-21 17:35:27.671+07	2026-12-14 09:03:18.582+07	3
232	1	647	500	onoff	7	t	2026-04-21 17:35:49.27+07	2026-12-14 09:03:18.582+07	3
230	1	570	374	onoff	8	t	2026-04-17 13:20:50.792+07	2026-12-14 09:03:18.583+07	3
122	1	560	353	number	9	t	2026-03-04 14:49:21.807+07	2026-12-14 09:03:18.583+07	3
123	1	560	354	level	11	t	2026-03-04 14:49:34.809+07	2026-12-14 09:03:18.584+07	3
121	1	559	352	number	12	t	2026-03-04 14:41:19.588+07	2026-12-14 09:03:18.585+07	3
124	1	560	355	onoff	13	t	2026-03-04 14:49:42.164+07	2026-12-14 09:03:18.586+07	3
125	1	561	356	onoff	14	t	2026-03-04 15:48:23.464+07	2026-12-14 09:03:18.586+07	3
126	1	561	357	number	15	t	2026-03-04 15:48:30.464+07	2026-12-14 09:03:18.587+07	3
120	1	559	351	onoff	16	t	2026-03-04 14:41:12.625+07	2026-12-14 09:03:18.588+07	3
229	1	571	375	onoff	17	t	2026-04-17 11:53:48.024+07	2026-12-14 09:03:18.588+07	3
127	1	562	358	onoff	18	t	2026-03-04 15:53:56.31+07	2026-12-14 09:03:18.589+07	3
128	1	562	359	number	19	t	2026-03-04 15:54:01.331+07	2026-12-14 09:03:18.589+07	3
129	1	563	360	onoff	20	t	2026-03-04 16:00:33.374+07	2026-12-14 09:03:18.589+07	3
130	1	563	361	number	21	t	2026-03-04 16:00:38.322+07	2026-12-14 09:03:18.59+07	3
131	1	564	362	onoff	22	t	2026-03-04 16:04:31.399+07	2026-12-14 09:03:18.59+07	3
132	1	564	363	number	24	t	2026-03-04 16:04:39.172+07	2026-12-14 09:03:18.591+07	3
133	1	565	364	onoff	25	t	2026-03-04 16:08:23.211+07	2026-12-14 09:03:18.591+07	3
134	1	565	365	number	26	t	2026-03-04 16:08:33.641+07	2026-12-14 09:03:18.592+07	3
135	1	566	366	onoff	27	t	2026-03-04 16:12:56.473+07	2026-12-14 09:03:18.592+07	3
136	1	566	367	number	28	t	2026-03-04 16:13:03.239+07	2026-12-14 09:03:18.592+07	3
145	1	571	375	number_gauge	10	t	2026-03-04 23:22:43.386+07	2026-12-14 09:03:18.584+07	3
236	1	574	382	number	23	t	2026-05-04 13:10:34.64+07	2026-12-14 09:03:18.59+07	3
142	1	569	373	number	34	t	2026-03-04 23:07:31.645+07	2026-12-14 09:03:18.594+07	3
143	1	570	374	number	35	t	2026-03-04 23:14:56.791+07	2026-12-14 09:03:18.595+07	3
144	1	571	376	onoff	36	t	2026-03-04 23:22:31.079+07	2026-12-14 09:03:18.595+07	3
146	1	572	377	onoff	37	t	2026-03-04 23:30:15.515+07	2026-12-14 09:03:18.596+07	3
147	1	572	378	level	38	t	2026-03-04 23:30:25.166+07	2026-12-14 09:03:18.596+07	3
148	1	572	379	number	39	t	2026-03-04 23:30:30.286+07	2026-12-14 09:03:18.596+07	3
149	1	573	380	onoff	40	t	2026-03-04 23:36:47.185+07	2026-12-14 09:03:18.597+07	3
119	1	559	351	number_gauge	41	t	2026-03-04 14:00:50.894+07	2026-12-14 09:03:18.597+07	3
150	1	573	381	number	42	t	2026-03-04 23:36:54.812+07	2026-12-14 09:03:18.597+07	3
151	1	574	382	onoff	43	t	2026-03-04 23:40:49.912+07	2026-12-14 09:03:18.598+07	3
152	1	574	383	number_gauge	44	t	2026-03-04 23:40:54.593+07	2026-12-14 09:03:18.598+07	3
184	1	607	415	onoff	45	t	2026-03-05 11:11:45.72+07	2026-12-14 09:03:18.598+07	3
185	1	607	416	number_gauge	46	t	2026-03-05 11:11:52.562+07	2026-12-14 09:03:18.598+07	3
186	1	607	417	number	47	t	2026-03-05 11:11:57.507+07	2026-12-14 09:03:18.599+07	3
187	1	608	418	onoff	48	t	2026-03-05 11:45:28.607+07	2026-12-14 09:03:18.599+07	3
188	1	608	419	level	49	t	2026-03-05 11:45:35.256+07	2026-12-14 09:03:18.6+07	3
189	1	608	420	number	50	t	2026-03-05 11:45:42.704+07	2026-12-14 09:03:18.6+07	3
190	1	609	421	onoff	51	t	2026-03-05 11:55:47.629+07	2026-12-14 09:03:18.6+07	3
191	1	609	422	level	52	t	2026-03-05 11:55:53.564+07	2026-12-14 09:03:18.601+07	3
192	1	610	423	onoff	53	t	2026-03-05 12:00:37.123+07	2026-12-14 09:03:18.601+07	3
194	1	610	424	level	55	t	2026-03-05 12:01:09.983+07	2026-12-14 09:03:18.602+07	3
195	1	611	426	onoff	56	t	2026-03-05 12:10:44.448+07	2026-12-14 09:03:18.602+07	3
196	1	611	427	level	57	t	2026-03-05 12:10:53.418+07	2026-12-14 09:03:18.603+07	3
225	1	573	380	onoff	59	t	2026-04-17 11:37:30.214+07	2026-12-14 09:03:18.604+07	3
227	1	559	350	onoff	61	t	2026-04-17 11:47:55.396+07	2026-12-14 09:03:18.605+07	3
228	1	559	350	onoff	62	t	2026-04-17 11:49:40.616+07	2026-12-14 09:03:18.605+07	3
\.


--
-- Data for Name: device_addresses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_addresses (id, device_id, plc_address, label, data_type, last_value, created_at, updated_at, refresh_rate_ms, is_connected, is_active) FROM stdin;
505	653	D11	อุณหภูมิเตา	number_gauge	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:18.363+07	60000	f	t
350	559	D10	ความเร็ว	number_gauge	\N	2026-03-04 14:00:43.282+07	2026-12-21 15:12:58.589+07	1000	f	t
351	559	M0	สายพานกำลังทำงาน	onoff	\N	2026-03-04 14:00:43.289+07	2026-12-21 15:12:58.589+07	1000	f	t
352	559	D12	จำนวนชิ้นที่เข้าไลน์	number	\N	2026-03-04 14:00:43.29+07	2026-12-21 15:12:58.589+07	1000	f	t
353	560	D11	จำนวนชิ้นส่วนใน feeder	number	\N	2026-03-04 14:48:42.22+07	2026-12-21 15:12:58.589+07	1000	f	t
356	561	M0	สถานะทํางาน	onoff	\N	2026-03-04 15:47:51.441+07	2026-12-21 15:12:58.59+07	1000	f	t
354	560	D11	ระดับวัตถุดิบคงเหลือ	level	\N	2026-03-04 14:48:42.226+07	2026-12-21 15:12:58.589+07	1000	f	t
361	563	D12	จำนวนรอบทำงาน	number	\N	2026-03-04 16:00:24.285+07	2026-12-21 15:12:58.59+07	1000	f	t
362	564	M0	สถานะทํางาน	onoff	\N	2026-03-04 16:04:23.891+07	2026-12-21 15:12:58.59+07	1000	f	t
382	574	M0	สถานะทํางาน	onoff	\N	2026-03-04 23:40:40.957+07	2026-12-21 15:12:58.59+07	1000	f	t
383	574	D10	อุณหภูมิ	number_gauge	\N	2026-03-04 23:40:40.958+07	2026-12-21 15:12:58.59+07	1000	f	t
427	611	D11	Film/Tape/Carton Roll (%)	level	\N	2026-03-05 12:10:37.839+07	2026-12-21 15:12:58.59+07	1000	f	t
428	611	D100	Packs per Minute	number	\N	2026-03-05 12:10:37.839+07	2026-12-21 15:12:58.59+07	1000	f	t
506	653	M4	สถานะการทำงาน	onoff	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.59+07	1000	f	t
510	649	D12	จำนวนชิ้นเข้าไลน์	number	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.59+07	1000	f	t
512	650	M1	สถานะการทำงาน	onoff	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.591+07	1000	f	t
363	564	D12	จำนวนรอบทำงาน	number	\N	2026-03-04 16:04:23.892+07	2026-12-21 15:12:58.59+07	1000	f	t
369	568	M0	สถานะทํางาน	onoff	\N	2026-03-04 22:52:12.039+07	2026-12-21 15:12:58.59+07	1000	f	t
488	642	D100	Point 2	level	\N	2026-03-13 09:28:33.245+07	2026-12-21 15:12:58.59+07	1000	f	t
502	648	M201	นับ	onoff	\N	2026-04-21 22:42:44.361+07	2026-12-21 15:12:58.59+07	1000	f	t
513	650	D13	รอบการทำงาน	number	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.591+07	1000	f	t
368	567	D10	จำนวนชิ้นออกจาก Cell	number	\N	2026-03-04 16:20:22.2+07	2026-12-21 15:12:58.59+07	1000	f	t
370	568	D10	ปริมาณ PCB ที่เหลือใน Magazine	level	\N	2026-03-04 22:52:12.046+07	2026-12-21 15:12:58.59+07	1000	f	t
495	644	M0	Point 2	onoff	\N	2026-03-17 12:43:29.114+07	2026-12-21 15:12:58.59+07	1000	f	t
503	649	D10	ความเร็วสายพาน	number_gauge	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.59+07	1000	f	t
514	651	M2	สถานะการทำงาน	onoff	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.591+07	1000	f	t
364	565	M0	สถานะทํางาน	onoff	\N	2026-03-04 16:08:11.684+07	2026-12-21 15:12:58.59+07	1000	f	t
377	572	M0	สถานะทํางาน	onoff	\N	2026-03-04 23:29:54.234+07	2026-12-21 15:12:58.59+07	1000	f	t
416	607	D10	Speed (m/s)	number_gauge	\N	2026-03-05 11:11:35.743+07	2026-12-21 15:12:58.59+07	1000	f	t
504	652	M3	มอเตอร์ป้อนชิ้นส่วน	onoff	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.59+07	1000	f	t
515	651	D17	รอบการทำงาน	number	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.591+07	1000	f	t
372	569	M0	สถานะทํางาน	onoff	\N	2026-03-04 23:07:15.492+07	2026-12-21 15:12:58.59+07	1000	f	t
415	607	M0	สถานะทํางาน	onoff	\N	2026-03-05 11:11:35.737+07	2026-12-21 15:12:58.59+07	1000	f	t
507	654	D15	แรงดันลม	number_gauge	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.59+07	1000	f	t
516	652	D16	ระดับชิ้นส่วนคงเหลือ	level	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.591+07	1000	f	t
366	566	M0	สถานะทํางาน	onoff	\N	2026-03-04 16:12:29.314+07	2026-12-21 15:12:58.59+07	1000	f	t
426	611	M0	สถานะทํางาน	onoff	\N	2026-03-05 12:10:37.838+07	2026-12-21 15:12:58.59+07	1000	f	t
496	644	M0	DDDD	onoff	\N	2026-03-17 12:56:05.299+07	2026-12-21 15:12:58.59+07	1000	f	f
508	655	D18	ชิ้นงานผ่าน QC	number	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.59+07	1000	f	t
424	610	D11	Accumulation Level	level	\N	2026-03-05 12:00:25.994+07	2026-12-21 15:12:58.59+07	1000	f	t
511	650	D14	อุณหภูมิมอเตอร์	number_gauge	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.591+07	1000	f	t
425	610	D11	Box Count	number	\N	2026-03-05 12:00:25.994+07	2026-12-21 15:12:58.59+07	1000	f	t
509	649	M0	สถานะการทำงาน	onoff	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:12:58.59+07	1000	f	t
374	570	D10	จำนวน Chip ที่วางไปแล้ว	number	\N	2026-03-04 23:14:49.354+07	2026-12-21 15:12:58.59+07	1000	f	t
498	646	M0	Point 2	onoff	\N	2026-04-15 19:01:23.978+07	2026-12-21 15:12:58.59+07	1000	f	t
422	609	D100	ระดับ Buffer จำนวนสินค้าที่รอคิวเข้าสแกน	level	\N	2026-03-05 11:55:42.139+07	2026-12-21 15:12:58.59+07	1000	f	t
357	561	D12	จำนวนรอบทำงาน	number	\N	2026-03-04 15:47:51.446+07	2026-12-21 15:12:58.59+07	1000	f	t
497	645	M0	Point 2	onoff	\N	2026-03-17 13:49:19.033+07	2026-12-21 15:12:58.59+07	1000	f	t
501	648	M200	เปิด	onoff	\N	2026-04-21 17:43:47.403+07	2026-12-21 15:12:58.59+07	1000	f	t
420	608	D11	Cycle Count	number	\N	2026-03-05 11:45:21.423+07	2026-12-21 15:12:58.59+07	1000	f	t
423	610	M0	สถานะทํางาน	onoff	\N	2026-03-05 12:00:25.993+07	2026-12-21 15:12:58.59+07	1000	f	t
355	560	M0	ระบบป้อนกำลังทำงาน	onoff	\N	2026-03-04 14:48:42.227+07	2026-12-21 15:12:58.589+07	1000	f	t
419	608	D12	Bin Fill Level ปริมาณชิ้นงานที่เหลืออยู่ในตะกร้าฝั่ง Input (ต้องเติมของหรือยัง)	level	\N	2026-03-05 11:45:21.423+07	2026-12-21 15:12:58.59+07	1000	f	t
418	608	M0	สถานะทํางาน	onoff	\N	2026-03-05 11:45:21.422+07	2026-12-21 15:12:58.59+07	1000	f	t
417	607	D11	Total Unit	number	\N	2026-03-05 11:11:35.744+07	2026-12-21 15:12:58.59+07	1000	f	t
421	609	M0	สถานะทํางาน	onoff	\N	2026-03-05 11:55:42.139+07	2026-12-21 15:12:58.59+07	1000	f	t
358	562	M0	สถานะทํางาน	onoff	\N	2026-03-04 15:53:30.364+07	2026-12-21 15:12:58.59+07	1000	f	t
381	573	D12	Pass / NG Count:	number	\N	2026-03-04 23:36:33.779+07	2026-12-21 15:12:58.59+07	1000	f	t
380	573	M0	สถานะทํางาน	onoff	\N	2026-03-04 23:36:33.778+07	2026-12-21 15:12:58.59+07	1000	f	t
373	569	D12	Cycle Time	number	\N	2026-03-04 23:07:15.498+07	2026-12-21 15:12:58.59+07	1000	f	t
376	571	M0	สถานะทํางาน	onoff	\N	2026-03-04 23:22:23.323+07	2026-12-21 15:12:58.59+07	1000	f	t
375	571	D11	อุณหภูมิ	number_gauge	\N	2026-03-04 23:22:23.322+07	2026-12-21 15:12:58.59+07	1000	f	t
367	566	D12	จำนวนรอบทำงาน	number	\N	2026-03-04 16:12:29.315+07	2026-12-21 15:12:58.59+07	1000	f	t
360	563	M0	สถานะทํางาน	onoff	\N	2026-03-04 16:00:24.284+07	2026-12-21 15:12:58.59+07	1000	f	t
379	572	D11	จำนวนงานที่เสร็จสมบูรณ์ทั้งหมด	number	\N	2026-03-04 23:29:54.235+07	2026-12-21 15:12:58.59+07	1000	f	t
365	565	D12	จำนวนรอบทำงาน	number	\N	2026-03-04 16:08:11.686+07	2026-12-21 15:12:58.59+07	1000	f	t
371	568	D11	จำนวนแผ่นที่ป้อนเข้าไลน์	number	\N	2026-03-04 22:52:12.047+07	2026-12-21 15:12:58.59+07	1000	f	t
378	572	D12	พื้นที่ว่างใน Magazine ปลายทาง	level	\N	2026-03-04 23:29:54.235+07	2026-12-21 15:12:58.59+07	1000	f	t
359	562	D12	จำนวนรอบทำงาน	number	\N	2026-03-04 15:53:30.365+07	2026-12-21 15:12:58.59+07	1000	f	t
\.


--
-- Data for Name: device_alarm_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_alarm_events (id, device_id, address_id, alarm_rule_id, event_type, value, created_at) FROM stdin;
\.


--
-- Data for Name: device_alarm_rules; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_alarm_rules (id, device_id, address_id, name, data_type, condition_type, min_value, max_value, level_index, duration_sec, repeat_interval_sec, severity, notify_email, email_recipients, is_active, created_at, updated_at) FROM stdin;
177	559	351	สายพานทํางาน	onoff	EXACT	1	0	\N	0	900	Error	f	\N	t	2026-05-13 16:39:23.989+07	2026-05-14 10:44:31.422+07
179	559	350	alram more 5000	number_gauge	MT	5000	0	\N	0	900	Error	f	\N	t	2026-05-14 10:44:31.429+07	2026-05-14 10:44:31.429+07
178	559	352	Number High	number	MT	10000	0	\N	0	900	Error	f	\N	t	2026-05-14 10:34:27.454+07	2026-05-14 10:44:31.431+07
180	649	503	ความเร็วเริ่มสูง	number_gauge	BTW	75	90	\N	0	900	Warning	f	\N	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
181	649	503	ความเร็วสายพานสูงเกินกำหนด	number_gauge	MT	90	\N	\N	0	900	Error	f	\N	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
182	649	509	สายพานหยุดทำงาน	onoff	EXACT	0	\N	\N	0	900	Error	f	\N	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
183	650	511	มอเตอร์เริ่มร้อน	number_gauge	BTW	70	80	\N	0	900	Warning	f	\N	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
184	650	511	มอเตอร์ร้อนเกินกำหนด	number_gauge	MT	80	\N	\N	0	900	Error	f	\N	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
186	653	505	อุณหภูมิเตาเริ่มสูง	number_gauge	BTW	250	265	\N	0	900	Warning	f	\N	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
188	654	507	แรงดันลมต่ำกว่ากำหนด	number_gauge	LT	0	5	\N	0	900	Error	f	\N	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
185	651	514	หุ่นยนต์ R2 หยุดทำงาน	onoff	EXACT	0	\N	\N	0	900	Error	t	{maint@thai-motor.example}	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
187	653	505	อุณหภูมิเตาสูงเกินกำหนด	number_gauge	MT	265	\N	\N	0	900	Error	t	{maint@thai-motor.example}	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
\.


--
-- Data for Name: device_alarm_states; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_alarm_states (id, device_id, address_id, alarm_rule_id, is_active, last_triggered_at, last_value, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: device_connection_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_connection_logs (id, device_id, status, created_at) FROM stdin;
\.


--
-- Data for Name: device_level_configs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_level_configs (id, level_index, label, mode, exact_values, condition_type, min_value, max_value, include_min, include_max, created_at, updated_at, address_id) FROM stdin;
247	0	Low	criteria	{}	LT	3000	\N	f	t	2026-03-04 22:52:12.057+07	2026-03-04 22:52:12.057+07	370
248	1	OK	criteria	{}	MTE	3000	\N	f	t	2026-03-04 22:52:12.064+07	2026-03-04 22:52:12.064+07	370
249	0	OK	criteria	{}	LT	7000	\N	f	t	2026-03-04 23:29:54.244+07	2026-03-04 23:29:54.244+07	378
250	1	Full	criteria	{}	MTE	7000	\N	f	t	2026-03-04 23:29:54.251+07	2026-03-04 23:29:54.251+07	378
251	0	Low	criteria	{}	LT	3000	\N	f	t	2026-03-05 11:45:21.433+07	2026-03-05 11:45:21.433+07	419
252	1	OK	criteria	{}	BTW	3000	8000	t	t	2026-03-05 11:45:21.44+07	2026-03-05 11:45:21.44+07	419
253	2	High	criteria	{}	MT	8000	\N	f	t	2026-03-05 11:45:21.441+07	2026-03-05 11:45:21.441+07	419
254	0	Empty	criteria	{}	LT	1000	\N	f	t	2026-03-05 11:55:42.147+07	2026-03-05 11:55:42.147+07	422
255	1	Normal	criteria	{}	BTW	1000	5000	t	f	2026-03-05 11:55:42.148+07	2026-03-05 11:55:42.148+07	422
256	2	High	criteria	{}	BTW	5000	10000	t	t	2026-03-05 11:55:42.148+07	2026-03-05 11:55:42.148+07	422
257	3	Full	criteria	{}	MT	10000	\N	f	t	2026-03-05 11:55:42.149+07	2026-03-05 11:55:42.149+07	422
258	0	Low	criteria	{}	LT	5000	\N	f	t	2026-03-05 12:00:26.009+07	2026-03-05 12:00:26.009+07	424
259	1	Mid	criteria	{}	BTW	5000	10000	t	t	2026-03-05 12:00:26.01+07	2026-03-05 12:00:26.01+07	424
260	2	High	criteria	{}	MT	10000	\N	f	t	2026-03-05 12:00:26.011+07	2026-03-05 12:00:26.011+07	424
355	0	Low	criteria	{}	LT	5000	\N	f	t	2026-04-16 22:29:22.537+07	2026-04-16 22:29:22.537+07	354
356	1	OK	criteria	{}	BTW	5000	20000	t	t	2026-04-16 22:29:22.546+07	2026-04-16 22:29:22.546+07	354
267	0	LOW	criteria	{}	LTE	5000	\N	t	t	2026-03-12 23:20:47.849+07	2026-03-12 23:20:47.849+07	427
268	1	OK	criteria	{}	BTW	5001	7000	t	t	2026-03-12 23:20:47.851+07	2026-03-12 23:20:47.851+07	427
357	2	High	criteria	{}	MT	20000	\N	f	t	2026-04-16 22:29:22.548+07	2026-04-16 22:29:22.548+07	354
302	0	11	criteria	{}	LT	5000	\N	f	t	2026-03-13 17:33:20.329+07	2026-03-13 17:33:20.329+07	488
303	1	22	criteria	{}	MTE	5000	10000	f	t	2026-03-13 17:33:20.331+07	2026-03-13 17:33:20.331+07	488
358	0	ต่ำ	criteria	{}	LT	30	\N	t	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	516
359	1	ปกติ	criteria	{}	BTW	30	80	t	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	516
360	2	เต็ม	criteria	{}	MT	80	\N	t	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	516
\.


--
-- Data for Name: device_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_logs (id, value, created_at, address_id, status) FROM stdin;
\.


--
-- Data for Name: device_number_configs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_number_configs (id, decimal_places, scale, "offset", min_value, max_value, unit, created_at, updated_at, address_id) FROM stdin;
165	0	1	0	0	100		2026-03-04 14:48:42.237+07	2026-04-16 22:29:22.535+07	353
163	2	22	2	0	100	test	2026-03-04 14:00:43.297+07	2026-05-14 10:44:31.421+07	350
164	0	1	0	0	100	432	2026-03-04 14:00:43.298+07	2026-05-14 10:44:31.423+07	352
167	0	1	0	0	100		2026-03-04 15:53:30.371+07	2026-03-04 15:53:30.371+07	359
168	0	1	0	0	100		2026-03-04 16:00:24.297+07	2026-03-04 16:00:24.297+07	361
169	0	1	0	0	100		2026-03-04 16:04:23.905+07	2026-03-04 16:04:23.905+07	363
170	0	1	0	0	100		2026-03-04 16:08:11.699+07	2026-03-04 16:08:11.699+07	365
171	0	1	0	0	100		2026-03-04 16:12:29.321+07	2026-03-04 16:12:29.321+07	367
172	0	1	0	0	100		2026-03-04 16:20:22.208+07	2026-03-04 16:20:22.208+07	368
173	0	1	0	0	100		2026-03-04 22:52:12.056+07	2026-03-04 22:52:12.056+07	371
174	0	1	0	0	100		2026-03-04 23:07:15.507+07	2026-03-04 23:07:15.507+07	373
175	0	1	0	0	100		2026-03-04 23:14:49.368+07	2026-03-04 23:14:49.368+07	374
176	0	0.01	0	0	100	°C	2026-03-04 23:22:23.331+07	2026-03-04 23:22:23.331+07	375
177	0	1	0	0	100		2026-03-04 23:29:54.245+07	2026-03-04 23:29:54.245+07	379
178	0	1	0	0	100		2026-03-04 23:36:33.795+07	2026-03-04 23:36:33.795+07	381
179	0	0.01	0	0	100	°C	2026-03-04 23:40:40.973+07	2026-03-04 23:40:40.973+07	383
212	0	1	0	0	100	(m/s)	2026-03-05 11:11:35.755+07	2026-03-05 11:11:35.755+07	416
213	0	1	0	0	100		2026-03-05 11:11:35.756+07	2026-03-05 11:11:35.756+07	417
214	0	1	0	0	100		2026-03-05 11:45:21.434+07	2026-03-05 11:45:21.434+07	420
215	0	1	0	0	100		2026-03-05 12:00:26.01+07	2026-03-05 12:00:26.01+07	425
216	0	1	0	0	100		2026-03-05 12:10:37.848+07	2026-03-05 12:10:37.848+07	428
166	0	1	0	0	100		2026-03-04 15:47:51.454+07	2026-03-13 00:07:03.273+07	357
219	0	1	55	0	100		2026-03-13 09:28:33.26+07	2026-03-13 09:34:43.209+07	488
221	0	1	0	0	100	m/min	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	503
222	0	1	0	\N	\N	ชิ้น	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	510
223	1	0.1	0	0	100	°C	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	511
224	0	1	0	\N	\N	รอบ	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	513
225	0	1	0	\N	\N	รอบ	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	515
226	0	1	0	0	100	%	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	516
227	0	1	0	0	300	°C	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	505
228	1	0.1	0	0	10	bar	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	507
229	0	1	0	\N	\N	ชิ้น	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	508
\.


--
-- Data for Name: device_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.device_types (id, name, description, display_types, is_active, created_at, updated_at, company_id) FROM stdin;
2	Pump	Pump device	["onoff","number","number_gauge","level"]	t	2026-03-11 10:28:02.721+07	2026-03-11 10:28:02.721+07	3
3	Motor	Motor device	["onoff","number","number_gauge","level"]	t	2026-03-11 10:28:02.721+07	2026-03-13 09:35:48.441+07	3
10	Inkjet		["onoff","level","number","number_gauge"]	t	2026-03-13 16:32:39.292+07	2026-03-13 16:32:39.292+07	3
1	Lamp	Lamp device	["level","number","number_gauge","onoff"]	t	2026-03-11 10:28:02.721+07	2026-03-13 17:31:38.998+07	3
17	สายพานลำเลียง		["onoff","number","number_gauge","level"]	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
18	หุ่นยนต์		["onoff","number","number_gauge","level"]	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
19	เตาอบ		["onoff","number","number_gauge","level"]	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
20	ปั๊มลม		["onoff","number","number_gauge","level"]	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
21	ชุดป้อนชิ้นส่วน		["onoff","number","number_gauge","level"]	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
22	เครื่องตรวจสอบ		["onoff","number","number_gauge","level"]	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
\.


--
-- Data for Name: devices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.devices (id, name, refresh_rate_ms, is_active, created_at, updated_at, last_seen_at, last_error_at, room_id, device_type_id, company_id) FROM stdin;
569	Solder Printer / SPI	1000	t	2026-03-04 23:07:15.486+07	2026-03-11 22:59:22.542+07	\N	\N	\N	1	3
611	Packaging Station	1000	t	2026-03-05 12:10:37.838+07	2026-03-11 23:03:29.234+07	\N	\N	2	3	3
642	TEST	1000	f	2026-03-13 09:28:33.233+07	2026-03-13 17:48:18.378+07	\N	\N	1	1	3
648	test perform	1000	t	2026-04-21 17:43:47.402+07	2026-04-22 14:16:17.517+07	\N	\N	\N	1	3
571	Reflow Oven	1000	t	2026-03-04 23:22:23.322+07	2026-04-27 12:58:32.59+07	\N	\N	\N	3	3
559	IN-CV (Infeed Conveyor) Updated	1000	t	2026-03-04 14:00:43.281+07	2026-05-14 10:44:31.391+07	\N	\N	1	3	3
644	4324	1000	t	2026-03-17 12:43:23.272+07	2026-03-17 12:58:41.278+07	\N	\N	1	2	3
645	hjh	1000	f	2026-03-17 13:49:19.029+07	2026-03-17 13:49:26.875+07	\N	\N	\N	1	3
561	Robot 1 (Right Top)	1000	t	2026-03-04 15:47:51.432+07	2026-03-13 00:07:01.389+07	\N	\N	\N	3	3
646	ภ-ถภ-ถภ-	1000	t	2026-04-15 19:01:23.969+07	2026-04-15 19:01:23.969+07	\N	\N	1	1	3
560	BF-1 (Bowl Feeder)	1000	t	2026-03-04 14:48:42.219+07	2026-04-17 13:13:58.826+07	\N	\N	1	3	3
570	Mounter (Pick & Place)	1000	t	2026-03-04 23:14:49.353+07	2026-04-17 13:20:58.86+07	\N	\N	2	3	3
562	Robot 2 (Left Top)	1000	t	2026-03-04 15:53:30.364+07	2026-03-04 15:53:30.364+07	\N	\N	\N	3	3
563	Robot 3 (Middle Top)	1000	t	2026-03-04 16:00:24.283+07	2026-03-04 16:00:24.283+07	\N	\N	\N	3	3
564	Robot 4 (Middle Right)	1000	t	2026-03-04 16:04:23.891+07	2026-03-04 16:04:23.891+07	\N	\N	\N	3	3
565	Robot 5 (Bottom Left)	1000	t	2026-03-04 16:08:11.683+07	2026-03-04 16:08:11.683+07	\N	\N	\N	3	3
566	Robot 6 (Bottom Right)	1000	t	2026-03-04 16:12:29.314+07	2026-03-04 16:12:29.314+07	\N	\N	\N	3	3
567	OUT-CV (Outfeed Conveyor)	1000	t	2026-03-04 16:20:22.199+07	2026-03-04 16:20:22.199+07	\N	\N	\N	3	3
568	PCB Loader	1000	t	2026-03-04 22:52:12.031+07	2026-03-04 22:52:12.031+07	\N	\N	\N	3	3
572	Unloader	1000	t	2026-03-04 23:29:54.233+07	2026-03-04 23:29:54.233+07	\N	\N	\N	3	3
573	Inspection (AOI/Manual)	1000	t	2026-03-04 23:36:33.777+07	2026-03-04 23:36:33.777+07	\N	\N	\N	3	3
574	Reflow Oven (Bottom)	1000	t	2026-03-04 23:40:40.957+07	2026-03-04 23:40:40.957+07	\N	\N	\N	3	3
607	Initial Feed Conveyor	1000	t	2026-03-05 11:11:35.73+07	2026-03-05 11:11:35.73+07	\N	\N	\N	3	3
608	Bottle Filling	1000	t	2026-03-05 11:45:21.421+07	2026-03-05 11:45:21.421+07	\N	\N	\N	3	3
609	In-line Scanner	1000	t	2026-03-05 11:55:42.138+07	2026-03-05 11:55:42.138+07	\N	\N	\N	3	3
610	Box Accumulator	1000	t	2026-03-05 12:00:25.993+07	2026-03-05 12:00:25.993+07	\N	\N	\N	3	3
649	สายพานลำเลียงหลัก	1000	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	\N	\N	7	17	6
650	หุ่นยนต์ประกอบ R1	1000	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	\N	\N	7	18	6
651	หุ่นยนต์ประกอบ R2	1000	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	\N	\N	7	18	6
652	ชุดป้อนชิ้นส่วน	1000	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	\N	\N	7	21	6
653	เตาอบกาว	1000	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	\N	\N	8	19	6
654	ปั๊มลม	1000	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	\N	\N	9	20	6
655	เครื่องตรวจสอบ QC	1000	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	\N	\N	7	22	6
\.


--
-- Data for Name: downtime_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.downtime_logs (id, device_id, event_type, reason, created_at, address_id) FROM stdin;
\.


--
-- Data for Name: downtime_products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.downtime_products (id, product_id, event_type, reason, created_at) FROM stdin;
\.


--
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.employees (id, employee_id, first_name, last_name, department, phone, is_active, created_at, updated_at, "position", company_id) FROM stdin;
9	TM-001	กมลชนก	แสงทอง	บริหาร	ต่อ 1001	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	ผู้จัดการโรงงาน	6
10	TM-002	สมชาย	ใจดี	ฝ่ายผลิต	ต่อ 1101	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	หัวหน้าไลน์ผลิต	6
11	TM-003	วรรณา	ศรีสุข	ฝ่ายซ่อมบำรุง	ต่อ 1205	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	ช่างซ่อมบำรุง	6
12	TM-004	ธนกร	มีทรัพย์	ฝ่ายผลิต	ต่อ 1108	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	พนักงานคุมเครื่อง	6
13	TM-005	ปิยะพงษ์	บุญมา	ฝ่ายผลิต	ต่อ 1109	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	พนักงานคุมเครื่อง	6
14	TM-006	สุดารัตน์	คงสวัสดิ์	ฝ่ายควบคุมคุณภาพ	ต่อ 1301	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	เจ้าหน้าที่ QC	6
\.


--
-- Data for Name: interaction_elements; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.interaction_elements (id, layout_id, element_type, name, x_percent, y_percent, size_width, size_height, font_size, bg_color, text_color, unit, "precision", active_color, inactive_color, button_label, device_id, address_id, display_order, is_visible, created_at, updated_at) FROM stdin;
43	3	level_progress_bar	ระดับวัตถุดิบคงเหลือ	80.00	20.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	560	354	0	t	2026-03-04 14:53:02.184+07	2026-03-04 14:53:02.184+07
45	3	status_lamp	สถานะทํางาน	55.00	42.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	561	356	0	t	2026-03-04 15:49:09.512+07	2026-03-04 15:49:09.512+07
46	3	number_display	จำนวนรอบทำงาน	65.00	42.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	561	357	0	t	2026-03-04 15:50:44.275+07	2026-03-04 15:50:44.275+07
60	3	number_display	จำนวนชิ้นออกจาก CELL	80.00	90.00	10	30	\N	#2990ff	#ffffff		0	\N	\N	\N	567	368	0	t	2026-03-04 16:26:21.445+07	2026-03-04 16:26:21.445+07
33	3	status_lamp	สายพานกำลังทำงาน	23.00	30.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	559	351	0	t	2026-03-04 14:04:16.68+07	2026-03-04 14:04:16.68+07
47	3	status_lamp	สถานะทํางาน	25.00	48.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	562	358	0	t	2026-03-04 15:54:33.7+07	2026-03-04 15:54:33.7+07
48	3	number_display	จำนวนรอบทำงาน	35.00	48.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	562	359	0	t	2026-03-04 15:55:27.875+07	2026-03-04 15:55:27.875+07
35	3	number_display	จำนวนชิ้นที่เข้าไลน์	40.00	25.00	10	30	\N	#634040	#ffffff		0	\N	\N	\N	559	352	0	t	2026-03-04 14:06:01.107+07	2026-03-04 14:06:01.107+07
50	3	number_display	จำนวนรอบทำงาน	40.00	60.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	563	361	0	t	2026-03-04 16:01:56.13+07	2026-03-04 16:01:56.13+07
49	3	status_lamp	สถานะทํางาน	33.00	60.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	563	360	0	t	2026-03-04 16:01:34.42+07	2026-03-04 16:01:34.42+07
51	3	status_lamp	สถานะทํางาน	55.00	60.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	564	362	0	t	2026-03-04 16:05:51.713+07	2026-03-04 16:05:51.713+07
52	3	number_display	จำนวนรอบทำงาน	63.00	60.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	564	363	0	t	2026-03-04 16:06:05.359+07	2026-03-04 16:06:05.359+07
53	3	status_lamp	สถานะทํางาน	60.00	77.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	565	364	0	t	2026-03-04 16:08:51.309+07	2026-03-04 16:08:51.309+07
54	3	number_display	จำนวนรอบทำงาน	52.00	77.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	565	365	0	t	2026-03-04 16:09:00.256+07	2026-03-04 16:09:00.256+07
62	4	status_lamp	สถานะทํางาน	10.00	62.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	568	369	0	t	2026-03-04 22:53:47.137+07	2026-03-04 22:53:47.137+07
56	3	number_display	จำนวนรอบทำงาน	75.00	66.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	566	367	0	t	2026-03-04 16:13:30.209+07	2026-03-04 16:13:30.209+07
71	4	status_lamp	สถานะทํางาน	75.00	20.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	572	377	0	t	2026-03-04 23:30:42.564+07	2026-03-04 23:30:42.564+07
55	3	status_lamp	สถานะทํางาน	66.00	66.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	566	366	0	t	2026-03-04 16:13:15.134+07	2026-03-04 16:13:15.134+07
64	4	number_display	จำนวนแผ่นที่ป้อนเข้าไลน์	18.00	60.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	568	371	0	t	2026-03-04 22:57:38.804+07	2026-03-04 22:57:38.804+07
72	4	level_progress_bar	พื้นที่ว่างใน Magazine ปลายทาง	82.00	10.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	572	378	0	t	2026-03-04 23:31:39.317+07	2026-03-04 23:31:39.317+07
63	4	level_progress_bar	ปริมาณ PCB ที่เหลือใน MAGAZINE	10.00	45.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	568	370	0	t	2026-03-04 22:55:57.8+07	2026-03-04 22:55:57.8+07
65	4	status_lamp	สถานะทํางาน	30.00	50.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	569	372	0	t	2026-03-04 23:07:44.556+07	2026-03-04 23:07:44.556+07
41	3	number_display	จำนวนชิ้นส่วนใน FEEDER	80.00	10.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	560	353	0	t	2026-03-04 14:51:36.086+07	2026-03-04 14:51:36.086+07
66	4	number_display	CYCLE TIME	30.00	55.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	569	373	0	t	2026-03-04 23:08:53.447+07	2026-03-04 23:08:53.447+07
44	3	status_lamp	ระบบป้อนกำลังทำงาน	64.00	15.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	560	355	0	t	2026-03-04 14:58:07.137+07	2026-03-04 14:58:07.137+07
67	4	number_display	จำนวน Chip ที่วางไปแล้ว	44.00	50.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	570	374	0	t	2026-03-04 23:15:12.135+07	2026-03-04 23:15:12.135+07
32	3	gauge_display	ความเร็ว	10.00	12.00	10	30	\N	\N	#ffffff	m/min	0	\N	\N	\N	559	350	0	t	2026-03-04 14:03:08.514+07	2026-03-04 14:03:08.514+07
70	4	gauge_display	อุณหภูมิ	50.00	25.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	571	375	0	t	2026-03-04 23:23:31.213+07	2026-03-04 23:23:31.213+07
68	4	status_lamp	สถานะทํางาน	55.00	33.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	571	376	0	t	2026-03-04 23:22:58.128+07	2026-03-04 23:22:58.128+07
73	4	number_display	จำนวนงานที่เสร็จสมบูรณ์ทั้งหมด	85.00	33.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	572	379	0	t	2026-03-04 23:32:42.002+07	2026-03-04 23:32:42.002+07
109	5	status_lamp	สถานะทํางาน	10.00	60.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	607	415	0	t	2026-03-05 11:12:10.657+07	2026-03-05 11:12:10.657+07
75	4	number_display	PASS / NG COUNT:	75.00	49.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	573	381	0	t	2026-03-04 23:37:26.842+07	2026-03-04 23:37:26.842+07
74	4	status_lamp	สถานะทํางาน	75.00	43.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	573	380	0	t	2026-03-04 23:37:08.272+07	2026-03-04 23:37:08.272+07
76	4	status_lamp	สถานะทํางาน	50.00	60.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	574	382	0	t	2026-03-04 23:41:08.918+07	2026-03-04 23:41:08.918+07
77	4	gauge_display	อุณหภูมิ	55.00	80.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	574	383	0	t	2026-03-04 23:42:07.006+07	2026-03-04 23:42:07.006+07
110	5	gauge_display	SPEED (M/S)	10.00	70.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	607	416	0	t	2026-03-05 11:14:35.773+07	2026-03-05 11:14:35.773+07
111	5	number_display	TOTAL UNIT	10.00	55.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	607	417	0	t	2026-03-05 11:16:27.803+07	2026-03-05 11:16:27.803+07
112	5	status_lamp	สถานะทํางาน	20.00	45.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	608	418	0	t	2026-03-05 11:45:58.901+07	2026-03-05 11:45:58.901+07
113	5	level_progress_bar	Bin Fill	20.00	38.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	608	419	0	t	2026-03-05 11:46:44.402+07	2026-03-05 11:46:44.402+07
114	5	number_display	Cycle Count	24.00	55.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	608	420	0	t	2026-03-05 11:47:37.106+07	2026-03-05 11:47:37.106+07
115	5	status_lamp	สถานะทํางาน	40.00	40.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	609	421	0	t	2026-03-05 11:56:07.483+07	2026-03-05 11:56:07.483+07
118	5	status_lamp	สถานะทํางาน	52.00	30.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	610	423	0	t	2026-03-05 12:01:41.44+07	2026-03-05 12:01:41.44+07
119	5	number_display	BOX COUNT	60.00	35.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	610	425	0	t	2026-03-05 12:02:38.649+07	2026-03-05 12:02:38.649+07
120	5	level_progress_bar	ACCUMULATION LEVEL	60.00	20.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	610	424	0	t	2026-03-05 12:03:28.031+07	2026-03-05 12:03:28.031+07
121	5	status_lamp	สถานะทํางาน	50.00	60.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	611	426	0	t	2026-03-05 12:11:13.439+07	2026-03-05 12:11:13.439+07
122	5	level_progress_bar	FILM/TAPE/CARTON ROLL (%)	50.00	70.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	611	427	0	t	2026-03-05 12:12:05.673+07	2026-03-05 12:12:05.673+07
116	5	level_progress_bar	ระดับ BUFFER	40.00	30.00	15	30	\N	\N	#ffffff		0	\N	\N	\N	609	422	0	t	2026-03-05 11:56:55.345+07	2026-03-05 11:56:55.345+07
123	5	number_display	PACKS PER MINUTE	70.00	60.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	611	428	0	t	2026-03-05 12:13:02.249+07	2026-03-05 12:13:02.249+07
124	5	status_lamp	สถานะทํางาน	63.00	50.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	611	426	0	t	2026-03-05 12:15:26.225+07	2026-03-05 12:15:26.225+07
125	5	status_lamp	สถานะทํางาน	30.00	65.00	10	30	\N	\N	#ffffff		0	\N	\N	\N	611	426	0	t	2026-03-05 12:15:32.442+07	2026-03-05 12:15:32.442+07
128	6	gauge_display	ความเร็วสายพาน	10.00	14.00	30	30	\N	\N	#ffffff	m/min	0	\N	\N	\N	649	503	0	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
129	6	number_display	ผ่าน QC	86.00	78.00	30	30	\N	\N	#ffffff	ชิ้น	0	\N	\N	\N	655	508	9	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
130	6	status_lamp	สายพาน	28.00	38.00	30	30	\N	\N	#ffffff	\N	0	\N	\N	\N	649	509	1	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
131	6	number_display	ชิ้นเข้าไลน์	10.00	40.00	30	30	\N	\N	#ffffff	ชิ้น	0	\N	\N	\N	649	510	2	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
132	6	level_progress_bar	ชิ้นส่วนคงเหลือ	78.00	8.00	30	30	\N	\N	#ffffff	%	0	\N	\N	\N	652	516	3	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
133	6	control_button	มอเตอร์ป้อน	60.00	12.00	30	30	\N	\N	#ffffff	\N	0	#dc3545	#198754	\N	652	504	4	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
134	6	status_lamp	หุ่นยนต์ R1	47.00	38.00	30	30	\N	\N	#ffffff	\N	0	\N	\N	\N	650	512	5	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
135	6	gauge_display	มอเตอร์ R1	85.00	36.00	30	30	\N	\N	#ffffff	°C	1	\N	\N	\N	650	511	6	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
136	6	status_lamp	หุ่นยนต์ R2	30.00	62.00	30	30	\N	\N	#ffffff	\N	0	\N	\N	\N	651	514	7	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
137	6	number_display	รอบ R2	12.00	68.00	30	30	\N	\N	#ffffff	รอบ	0	\N	\N	\N	651	515	8	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07
\.


--
-- Data for Name: interaction_layouts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.interaction_layouts (id, name, machine_image, aspect_ratio_width, aspect_ratio_height, created_at, updated_at, company_id) FROM stdin;
3	Automated Robotic Assembly Line	img/line-1.jpg	1	1	2026-03-02 13:47:38.885+07	2026-03-02 13:47:38.885+07	3
2	TPM Line SEYI	img/tpm_line.png	16	9	2026-02-27 09:14:51.031+07	2026-02-27 09:14:51.031+07	3
4	Modular Processing Line	img/line-2.jpg	1	1	2026-02-27 09:14:51.031+07	2026-02-27 09:14:51.031+07	3
5	Dual-Path Automated Inspection System	img/line-3.jpg	1	1	2026-03-02 13:47:38.885+07	2026-03-02 13:47:38.885+07	3
6	ไลน์ประกอบหุ่นยนต์อัตโนมัติ	img/line-1.jpg	1	1	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
\.


--
-- Data for Name: oee_daily_snapshots; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.oee_daily_snapshots (id, product_id, snapshot_date, oee, availability, performance, quality, total_output, total_reject, downtime_min, planned_min, created_at, updated_at, company_id, counter_output, counter_reject) FROM stdin;
\.


--
-- Data for Name: oee_hourly_snapshots; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.oee_hourly_snapshots (id, product_id, snapshot_hour, oee, availability, performance, quality, total_output, total_reject, downtime_min, planned_min, created_at, updated_at, company_id) FROM stdin;
\.


--
-- Data for Name: plc_write_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.plc_write_logs (id, company_id, user_id, user_email, plc_address, value, success, error_message, created_at) FROM stdin;
\.


--
-- Data for Name: product_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_logs (id, product_id, plc_onoff_value, plc_active_value, plc_complete_value, created_at, plc_reject_value) FROM stdin;
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.products (id, name, image_path, cycle_time, plc_address_output, plc_address_active, created_at, updated_at, total_output, plc_address_complete, plc_address_reject, reject_output, target_oee, target_output, company_id) FROM stdin;
8	Product A	\N	1	M200	D200	2026-04-23 09:03:28.431+07	2026-04-23 09:03:28.431+07	0	M201	M202	0	90	10000	3
9	Product B	https://res.cloudinary.com/dd65y87uu/image/upload/v1777027233/products/muw0akqi1vcsnqc8z8db.png	1	M200	D200	2026-04-24 14:20:56.944+07	2026-04-24 14:20:56.944+07	0	M201	M202	0	75	12500	3
19	ชุดประกอบมอเตอร์ A-200	\N	4	M200	D200	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	0	M201	M202	0	80	8500	6
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (id, name, tab_permissions, scope_permissions, is_active, created_at, updated_at, company_id) FROM stdin;
15	ผู้จัดการโรงงาน	{"oee": true, "demo": false, "setting": false, "dashboard": true, "interaction": true, "alarmhistory": true}	{"edit": false, "view": true, "export": true, "control": false}	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	6
16	หัวหน้าไลน์ผลิต	{"oee": true, "demo": true, "setting": false, "dashboard": true, "interaction": true, "alarmhistory": true}	{"edit": false, "view": true, "export": true, "control": true}	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	6
17	ช่างซ่อมบำรุง	{"oee": false, "demo": true, "setting": true, "dashboard": true, "interaction": true, "alarmhistory": true}	{"edit": true, "view": true, "export": true, "control": true}	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	6
18	พนักงานคุมเครื่อง	{"oee": false, "demo": false, "setting": false, "dashboard": true, "interaction": false, "alarmhistory": true}	{"edit": false, "view": true, "export": false, "control": false}	t	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	6
\.


--
-- Data for Name: rooms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rooms (id, name, is_active, created_at, updated_at, company_id) FROM stdin;
2	Room 2	t	2026-03-11 13:19:56.603+07	2026-03-13 09:36:05.98+07	3
1	Room 1	t	2026-03-11 13:19:50.862+07	2026-04-21 09:28:58.834+07	3
7	ไลน์ประกอบ 1	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
8	ห้องอบกาว	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
9	ห้องเครื่องจักรกลาง	t	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
\.


--
-- Data for Name: user_rooms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_rooms (id, user_id, room_id, scope, assigned_by, assigned_at) FROM stdin;
35	59	\N	view	54	2026-12-21 15:11:45.47105+07
36	60	7	view	54	2026-12-21 15:11:45.47105+07
37	60	8	view	54	2026-12-21 15:11:45.47105+07
38	61	\N	view	54	2026-12-21 15:11:45.47105+07
39	62	7	view	54	2026-12-21 15:11:45.47105+07
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, email, password_hash, role, is_active, employee_id, created_by, last_login_at, created_at, updated_at, role_id, company_id) FROM stdin;
54	admin@thai-motor.example	$2a$10$aUkthWiYrZDmkYkGtkV.ae270o4xjgb6LK1IMm8xDTtUgchLfImVu	super_admin	t	\N	\N	\N	2026-12-18 11:39:17.117806+07	2026-12-21 15:01:01.14584+07	\N	6
59	manager@thai-motor.example	$2a$10$NiB0zSHxqUzU1gwSHMd5keZOEdRhRHYp5lykqqiVs70WBL/7N1D32	ผู้จัดการโรงงาน	t	9	54	\N	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	15	6
60	lead@thai-motor.example	$2a$10$nwrEIE4fbHJv6hh1NCLFu.1Xi1HP.T.aZp9jS3Vlz6HxawvrsQXBK	หัวหน้าไลน์ผลิต	t	10	54	\N	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	16	6
61	maint@thai-motor.example	$2a$10$rjGkPnoV/NxB44tFer57NOUOlvQyQIULO5NrQxAbc0C46JpVbtGkq	ช่างซ่อมบำรุง	t	11	54	\N	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	17	6
62	operator@thai-motor.example	$2a$10$YzBcFRkLy4W67R/P6TA9aOXztPmxcnXWVbYx60XUig9ZUSe7ly56a	พนักงานคุมเครื่อง	t	12	54	\N	2026-12-21 15:11:45.47105+07	2026-12-21 15:11:45.47105+07	18	6
3	admin@siam-precision.example	$2a$10$spXe5HpRneywJzfWZNshFuwfrgE3V95Xr05CmQQ8OohD5MS91oKSu	super_admin	t	\N	\N	\N	2026-05-07 22:56:40.174+07	2026-12-21 15:01:01.14584+07	\N	3
49	admin@nawakit-pack.example	$2a$10$zJvEKEAzODh3OCjIItIDPe20CczS1HlxTt3rh/qtVk.VLsX30HV5a	super_admin	t	\N	\N	\N	2026-05-21 08:55:04.2+07	2026-12-21 15:01:01.14584+07	\N	4
\.


--
-- Data for Name: working_time; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.working_time (id, schedule, created_at, updated_at, company_id) FROM stdin;
4	{"monday":{"working_hours":[{"start":"09:00","end":"17:00"}],"break_times":[{"start":"12:00","end":"14:00"}]},"tuesday":{"working_hours":[{"start":"08:00","end":"17:00"}],"break_times":[{"start":"12:00","end":"13:00"}]},"wednesday":{"working_hours":[{"start":"08:00","end":"17:00"}],"break_times":[{"start":"12:00","end":"13:00"}]},"thursday":{"working_hours":[{"start":"08:00","end":"17:00"}],"break_times":[{"start":"12:00","end":"13:00"}]},"friday":{"working_hours":[{"start":"08:00","end":"17:00"}],"break_times":[{"start":"12:00","end":"13:00"}]},"saturday":{"working_hours":[],"break_times":[]},"sunday":{"working_hours":[],"break_times":[]}}	2026-04-17 14:15:35.627+07	2026-04-22 23:28:00.016+07	3
5	{"monday":{"working_hours":[{"start":"08:00","end":"20:00"}],"break_times":[{"start":"12:00","end":"13:00"},{"start":"15:00","end":"15:15"}]},"tuesday":{"working_hours":[{"start":"08:00","end":"20:00"}],"break_times":[{"start":"12:00","end":"13:00"},{"start":"15:00","end":"15:15"}]},"wednesday":{"working_hours":[{"start":"08:00","end":"20:00"}],"break_times":[{"start":"12:00","end":"13:00"},{"start":"15:00","end":"15:15"}]},"thursday":{"working_hours":[{"start":"08:00","end":"20:00"}],"break_times":[{"start":"12:00","end":"13:00"},{"start":"15:00","end":"15:15"}]},"friday":{"working_hours":[{"start":"08:00","end":"20:00"}],"break_times":[{"start":"12:00","end":"13:00"},{"start":"15:00","end":"15:15"}]},"saturday":{"working_hours":[{"start":"08:00","end":"20:00"}],"break_times":[{"start":"12:00","end":"13:00"},{"start":"15:00","end":"15:15"}]},"sunday":{"working_hours":[{"start":"08:00","end":"20:00"}],"break_times":[{"start":"12:00","end":"13:00"},{"start":"15:00","end":"15:15"}]}}	2026-12-18 11:39:17.117806+07	2026-12-18 11:39:17.117806+07	6
\.


--
-- Name: companies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.companies_id_seq', 6, true);


--
-- Name: dashboard_cards_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dashboard_cards_id_seq', 259, true);


--
-- Name: device_addresses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_addresses_id_seq', 516, true);


--
-- Name: device_alarm_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_alarm_events_id_seq', 1, false);


--
-- Name: device_alarm_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_alarm_rules_id_seq', 188, true);


--
-- Name: device_alarm_states_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_alarm_states_id_seq', 1, false);


--
-- Name: device_connection_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_connection_logs_id_seq', 1, false);


--
-- Name: device_level_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_level_configs_id_seq', 360, true);


--
-- Name: device_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_logs_id_seq', 1, false);


--
-- Name: device_number_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_number_configs_id_seq', 229, true);


--
-- Name: device_types_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.device_types_id_seq', 22, true);


--
-- Name: devices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.devices_id_seq', 655, true);


--
-- Name: downtime_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.downtime_logs_id_seq', 1, false);


--
-- Name: downtime_products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.downtime_products_id_seq', 1, false);


--
-- Name: employees_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.employees_id_seq', 14, true);


--
-- Name: interaction_elements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.interaction_elements_id_seq', 137, true);


--
-- Name: interaction_layouts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.interaction_layouts_id_seq', 6, true);


--
-- Name: oee_daily_snapshots_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.oee_daily_snapshots_id_seq', 1, false);


--
-- Name: oee_hourly_snapshots_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.oee_hourly_snapshots_id_seq', 1, false);


--
-- Name: plc_write_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.plc_write_logs_id_seq', 1, false);


--
-- Name: product_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_logs_id_seq', 1, false);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.products_id_seq', 19, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 18, true);


--
-- Name: rooms_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rooms_id_seq', 9, true);


--
-- Name: user_rooms_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_rooms_id_seq', 39, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 62, true);


--
-- Name: working_time_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.working_time_id_seq', 5, true);


--
-- Name: SequelizeMeta SequelizeMeta_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SequelizeMeta"
    ADD CONSTRAINT "SequelizeMeta_pkey" PRIMARY KEY (name);


--
-- Name: companies companies_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_name_key UNIQUE (name);


--
-- Name: companies companies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_pkey PRIMARY KEY (id);


--
-- Name: dashboard_cards dashboard_cards_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_cards
    ADD CONSTRAINT dashboard_cards_pkey PRIMARY KEY (id);


--
-- Name: device_addresses device_addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_addresses
    ADD CONSTRAINT device_addresses_pkey PRIMARY KEY (id);


--
-- Name: device_alarm_events device_alarm_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_events
    ADD CONSTRAINT device_alarm_events_pkey PRIMARY KEY (id);


--
-- Name: device_alarm_rules device_alarm_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_rules
    ADD CONSTRAINT device_alarm_rules_pkey PRIMARY KEY (id);


--
-- Name: device_alarm_states device_alarm_states_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_states
    ADD CONSTRAINT device_alarm_states_pkey PRIMARY KEY (id);


--
-- Name: device_connection_logs device_connection_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_connection_logs
    ADD CONSTRAINT device_connection_logs_pkey PRIMARY KEY (id);


--
-- Name: device_level_configs device_level_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_level_configs
    ADD CONSTRAINT device_level_configs_pkey PRIMARY KEY (id);


--
-- Name: device_logs device_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_logs
    ADD CONSTRAINT device_logs_pkey PRIMARY KEY (id);


--
-- Name: device_number_configs device_number_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_number_configs
    ADD CONSTRAINT device_number_configs_pkey PRIMARY KEY (id);


--
-- Name: device_types device_types_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_types
    ADD CONSTRAINT device_types_name_key UNIQUE (name);


--
-- Name: device_types device_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_types
    ADD CONSTRAINT device_types_pkey PRIMARY KEY (id);


--
-- Name: devices devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_pkey PRIMARY KEY (id);


--
-- Name: downtime_logs downtime_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downtime_logs
    ADD CONSTRAINT downtime_logs_pkey PRIMARY KEY (id);


--
-- Name: downtime_products downtime_products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downtime_products
    ADD CONSTRAINT downtime_products_pkey PRIMARY KEY (id);


--
-- Name: employees employees_employee_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_employee_id_key UNIQUE (employee_id);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (id);


--
-- Name: interaction_elements interaction_elements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interaction_elements
    ADD CONSTRAINT interaction_elements_pkey PRIMARY KEY (id);


--
-- Name: interaction_layouts interaction_layouts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interaction_layouts
    ADD CONSTRAINT interaction_layouts_pkey PRIMARY KEY (id);


--
-- Name: oee_daily_snapshots oee_daily_snapshots_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_daily_snapshots
    ADD CONSTRAINT oee_daily_snapshots_pkey PRIMARY KEY (id);


--
-- Name: oee_hourly_snapshots oee_hourly_snapshots_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_hourly_snapshots
    ADD CONSTRAINT oee_hourly_snapshots_pkey PRIMARY KEY (id);


--
-- Name: plc_write_logs plc_write_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plc_write_logs
    ADD CONSTRAINT plc_write_logs_pkey PRIMARY KEY (id);


--
-- Name: product_logs product_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_logs
    ADD CONSTRAINT product_logs_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: rooms rooms_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_name_key UNIQUE (name);


--
-- Name: rooms rooms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_pkey PRIMARY KEY (id);


--
-- Name: oee_daily_snapshots unique_product_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_daily_snapshots
    ADD CONSTRAINT unique_product_date UNIQUE (product_id, snapshot_date);


--
-- Name: oee_hourly_snapshots unique_product_hour; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_hourly_snapshots
    ADD CONSTRAINT unique_product_hour UNIQUE (product_id, snapshot_hour);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: working_time working_time_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.working_time
    ADD CONSTRAINT working_time_pkey PRIMARY KEY (id);


--
-- Name: dashboard_cards_address_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX dashboard_cards_address_id ON public.dashboard_cards USING btree (address_id);


--
-- Name: dashboard_cards_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX dashboard_cards_user_id ON public.dashboard_cards USING btree (user_id);


--
-- Name: device_alarm_events_address_id_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX device_alarm_events_address_id_created_at ON public.device_alarm_events USING btree (address_id, created_at);


--
-- Name: device_alarm_events_device_id_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX device_alarm_events_device_id_created_at ON public.device_alarm_events USING btree (device_id, created_at);


--
-- Name: device_alarm_states_alarm_rule_id_address_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX device_alarm_states_alarm_rule_id_address_id ON public.device_alarm_states USING btree (alarm_rule_id, address_id);


--
-- Name: device_logs_address_id_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX device_logs_address_id_created_at ON public.device_logs USING btree (address_id, created_at);


--
-- Name: device_logs_address_timestamp_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX device_logs_address_timestamp_idx ON public.device_logs USING btree (address_id, created_at);


--
-- Name: downtime_logs_address_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX downtime_logs_address_id ON public.downtime_logs USING btree (address_id);


--
-- Name: downtime_logs_device_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX downtime_logs_device_id ON public.downtime_logs USING btree (device_id);


--
-- Name: downtime_logs_device_id_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX downtime_logs_device_id_created_at ON public.downtime_logs USING btree (device_id, created_at);


--
-- Name: idx_device_alarm_rules_address_id_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_device_alarm_rules_address_id_unique ON public.device_alarm_rules USING btree (address_id);


--
-- Name: idx_device_alarm_rules_device_id_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_device_alarm_rules_device_id_unique ON public.device_alarm_rules USING btree (device_id);


--
-- Name: interaction_elements_address_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX interaction_elements_address_id ON public.interaction_elements USING btree (address_id);


--
-- Name: interaction_elements_device_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX interaction_elements_device_id ON public.interaction_elements USING btree (device_id);


--
-- Name: interaction_elements_layout_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX interaction_elements_layout_id ON public.interaction_elements USING btree (layout_id);


--
-- Name: interaction_layouts_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX interaction_layouts_name ON public.interaction_layouts USING btree (name);


--
-- Name: plc_write_logs_company_id_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plc_write_logs_company_id_created_at ON public.plc_write_logs USING btree (company_id, created_at);


--
-- Name: roles_name_company_id_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX roles_name_company_id_unique ON public.roles USING btree (name, company_id);


--
-- Name: user_rooms_room_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_rooms_room_id ON public.user_rooms USING btree (room_id);


--
-- Name: user_rooms_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_rooms_user_id ON public.user_rooms USING btree (user_id);


--
-- Name: dashboard_cards dashboard_cards_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_cards
    ADD CONSTRAINT dashboard_cards_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: dashboard_cards dashboard_cards_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_cards
    ADD CONSTRAINT dashboard_cards_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: device_addresses device_addresses_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_addresses
    ADD CONSTRAINT device_addresses_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.devices(id) ON DELETE CASCADE;


--
-- Name: device_alarm_events device_alarm_events_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_events
    ADD CONSTRAINT device_alarm_events_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.device_addresses(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: device_alarm_events device_alarm_events_alarm_rule_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_events
    ADD CONSTRAINT device_alarm_events_alarm_rule_id_fkey FOREIGN KEY (alarm_rule_id) REFERENCES public.device_alarm_rules(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: device_alarm_events device_alarm_events_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_events
    ADD CONSTRAINT device_alarm_events_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.devices(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: device_alarm_rules device_alarm_rules_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_rules
    ADD CONSTRAINT device_alarm_rules_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.device_addresses(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: device_alarm_rules device_alarm_rules_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_rules
    ADD CONSTRAINT device_alarm_rules_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.devices(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: device_alarm_states device_alarm_states_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_states
    ADD CONSTRAINT device_alarm_states_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.device_addresses(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: device_alarm_states device_alarm_states_alarm_rule_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_states
    ADD CONSTRAINT device_alarm_states_alarm_rule_id_fkey FOREIGN KEY (alarm_rule_id) REFERENCES public.device_alarm_rules(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: device_alarm_states device_alarm_states_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_alarm_states
    ADD CONSTRAINT device_alarm_states_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.devices(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: device_connection_logs device_connection_logs_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_connection_logs
    ADD CONSTRAINT device_connection_logs_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.devices(id) ON DELETE CASCADE;


--
-- Name: device_level_configs device_level_configs_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_level_configs
    ADD CONSTRAINT device_level_configs_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.device_addresses(id) ON DELETE CASCADE;


--
-- Name: device_logs device_logs_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_logs
    ADD CONSTRAINT device_logs_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.device_addresses(id) ON DELETE CASCADE;


--
-- Name: device_number_configs device_number_configs_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_number_configs
    ADD CONSTRAINT device_number_configs_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.device_addresses(id) ON DELETE CASCADE;


--
-- Name: device_types device_types_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_types
    ADD CONSTRAINT device_types_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: device_types device_types_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.device_types
    ADD CONSTRAINT device_types_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: devices devices_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: devices devices_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: devices devices_device_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_device_type_id_fkey FOREIGN KEY (device_type_id) REFERENCES public.device_types(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: devices devices_room_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_room_id_fkey FOREIGN KEY (room_id) REFERENCES public.rooms(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: downtime_logs downtime_logs_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downtime_logs
    ADD CONSTRAINT downtime_logs_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.device_addresses(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: downtime_logs downtime_logs_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downtime_logs
    ADD CONSTRAINT downtime_logs_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.devices(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employees employees_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: employees employees_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: interaction_elements interaction_elements_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interaction_elements
    ADD CONSTRAINT interaction_elements_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.device_addresses(id);


--
-- Name: interaction_elements interaction_elements_device_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interaction_elements
    ADD CONSTRAINT interaction_elements_device_id_fkey FOREIGN KEY (device_id) REFERENCES public.devices(id);


--
-- Name: interaction_elements interaction_elements_layout_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interaction_elements
    ADD CONSTRAINT interaction_elements_layout_id_fkey FOREIGN KEY (layout_id) REFERENCES public.interaction_layouts(id) ON DELETE CASCADE;


--
-- Name: interaction_layouts interaction_layouts_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interaction_layouts
    ADD CONSTRAINT interaction_layouts_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: interaction_layouts interaction_layouts_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interaction_layouts
    ADD CONSTRAINT interaction_layouts_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: oee_daily_snapshots oee_daily_snapshots_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_daily_snapshots
    ADD CONSTRAINT oee_daily_snapshots_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: oee_daily_snapshots oee_daily_snapshots_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_daily_snapshots
    ADD CONSTRAINT oee_daily_snapshots_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: oee_daily_snapshots oee_daily_snapshots_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_daily_snapshots
    ADD CONSTRAINT oee_daily_snapshots_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: oee_hourly_snapshots oee_hourly_snapshots_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_hourly_snapshots
    ADD CONSTRAINT oee_hourly_snapshots_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: oee_hourly_snapshots oee_hourly_snapshots_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_hourly_snapshots
    ADD CONSTRAINT oee_hourly_snapshots_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: oee_hourly_snapshots oee_hourly_snapshots_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oee_hourly_snapshots
    ADD CONSTRAINT oee_hourly_snapshots_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_logs product_logs_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_logs
    ADD CONSTRAINT product_logs_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: products products_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: products products_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: roles roles_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: rooms rooms_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: rooms rooms_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: user_rooms user_rooms_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_rooms
    ADD CONSTRAINT user_rooms_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: user_rooms user_rooms_room_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_rooms
    ADD CONSTRAINT user_rooms_room_id_fkey FOREIGN KEY (room_id) REFERENCES public.rooms(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: user_rooms user_rooms_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_rooms
    ADD CONSTRAINT user_rooms_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: users users_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: users users_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: users users_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: working_time working_time_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.working_time
    ADD CONSTRAINT working_time_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: working_time working_time_company_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.working_time
    ADD CONSTRAINT working_time_company_id_fkey1 FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict dFwEGNR6ItgZmMP97xbzyBLN9xLwnGup5fG7XxRoSLePiagA9ufyTbwNdo2LBF3

