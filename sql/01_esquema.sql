--
-- PostgreSQL database dump
--

\restrict azZv7CdihOgYJoC78h3C7daLyXvUdOcRTHvzJW3iAO3iTXmQdQH0I9q9462jbQu

-- Dumped from database version 16.15
-- Dumped by pg_dump version 16.15

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: fn_auditar_cambio_s24(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_auditar_cambio_s24() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO auditoria_establecimiento (
        id_establecimiento,
        operacion,
        usuario_bd,
        datos_anteriores,
        datos_nuevos
    )
    VALUES (
        NEW.id_establecimiento,
        'ACTUALIZACION',
        CURRENT_USER,
        jsonb_build_object(
            'direccion', OLD.direccion_establecimiento,
            'telefono', OLD.telefono_establecimiento,
            'correo', OLD.correo_establecimiento
        ),
        jsonb_build_object(
            'direccion', NEW.direccion_establecimiento,
            'telefono', NEW.telefono_establecimiento,
            'correo', NEW.correo_establecimiento
        )
    );

    RETURN NEW;
END;
$$;


--
-- Name: fn_auditar_sancion(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_auditar_sancion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF OLD.valor_sancion IS DISTINCT FROM NEW.valor_sancion THEN
        INSERT INTO auditoria_sancion (
            id_sancion,
            operacion,
            usuario_bd,
            datos_anteriores,
            datos_nuevos
        )
        VALUES (
            NEW.id_sancion,
            TG_OP,
            CURRENT_USER,
            TO_JSONB(OLD),
            TO_JSONB(NEW)
        );
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: fn_auditar_solicitud_s24(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_auditar_solicitud_s24() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO auditoria_establecimiento (
        id_establecimiento,
        id_solicitud,
        operacion,
        usuario_bd,
        datos_nuevos
    )
    VALUES (
        NEW.id_establecimiento,
        NEW.id_solicitud,
        'SOLICITUD',
        CURRENT_USER,
        jsonb_build_object(
            'direccion', NEW.direccion_nueva,
            'telefono', NEW.telefono_nuevo,
            'correo', NEW.correo_nuevo,
            'estado', NEW.estado_solicitud
        )
    );

    RETURN NEW;
END;
$$;


--
-- Name: fn_buscar_sanciones_seguro(character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_buscar_sanciones_seguro(p_estado character varying) RETURNS TABLE(id_sancion integer, motivo_sancion character varying, valor_sancion numeric, estado_sancion character varying)
    LANGUAGE plpgsql STABLE
    AS $_$
BEGIN
    RETURN QUERY EXECUTE
        'SELECT s.id_sancion,
                s.motivo_sancion,
                s.valor_sancion,
                s.estado_sancion
         FROM public.sancion s
         WHERE s.estado_sancion = $1'
    USING p_estado;
END;
$_$;


--
-- Name: fn_calcular_valor_sancion(numeric, numeric); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_calcular_valor_sancion(p_valor_base numeric, p_porcentaje numeric) RETURNS numeric
    LANGUAGE sql IMMUTABLE
    AS $$
    SELECT ROUND(
        p_valor_base * (1 + p_porcentaje / 100),
        2
    );
$$;


--
-- Name: fn_consultar_establecimientos_s24(character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_consultar_establecimientos_s24(p_estado character varying) RETURNS TABLE(id_establecimiento integer, ruc character varying, razon_social character varying, nombre_comercial character varying, direccion character varying, estado character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    SELECT
        e.id_establecimiento,
        e.ruc_establecimiento::VARCHAR,
        e.razon_social_establecimiento::VARCHAR,
        e.nombre_comercial_establecimiento::VARCHAR,
        e.direccion_establecimiento::VARCHAR,
        e.estado_establecimiento::VARCHAR
    FROM establecimiento e
    WHERE p_estado IS NULL
       OR e.estado_establecimiento = p_estado;
END;
$$;


--
-- Name: fn_consultar_sanciones_s24(character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_consultar_sanciones_s24(p_estado character varying) RETURNS TABLE(id_sancion integer, id_establecimiento integer, motivo character varying, fecha date, valor numeric, estado character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    SELECT
        s.id_sancion,
        s.id_establecimiento,
        s.motivo_sancion::VARCHAR,
        s.fecha_sancion,
        s.valor_sancion,
        s.estado_sancion::VARCHAR
    FROM sancion s
    WHERE p_estado IS NULL
       OR s.estado_sancion = p_estado;
END;
$$;


--
-- Name: fn_controlar_registro_consulta_s24(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_controlar_registro_consulta_s24() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        NEW.fecha_consulta := CURRENT_TIMESTAMP;
    ELSIF TG_OP = 'UPDATE' THEN
        NEW.fecha_actualizacion := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: fn_demo_trigger_incorrecto(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_demo_trigger_incorrecto() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN NEW;
END;
$$;


--
-- Name: fn_fecha_detalle_consulta_s24(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_fecha_detalle_consulta_s24() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.fecha_registro := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: solicitud_actualizacion_establecimiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.solicitud_actualizacion_establecimiento (
    id_solicitud integer NOT NULL,
    id_establecimiento integer NOT NULL,
    direccion_nueva character varying(150) NOT NULL,
    telefono_nuevo character varying(15),
    correo_nuevo character varying(100),
    estado_solicitud character varying(12) DEFAULT 'PENDIENTE'::character varying NOT NULL,
    fecha_solicitud timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_resolucion timestamp without time zone,
    usuario_solicitud character varying(100) DEFAULT CURRENT_USER NOT NULL,
    CONSTRAINT chk_estado_solicitud CHECK (((estado_solicitud)::text = ANY ((ARRAY['PENDIENTE'::character varying, 'APROBADA'::character varying, 'RECHAZADA'::character varying])::text[])))
);


--
-- Name: fn_obtener_solicitud_s24(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_obtener_solicitud_s24(p_id_solicitud integer) RETURNS public.solicitud_actualizacion_establecimiento
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_solicitud solicitud_actualizacion_establecimiento;
BEGIN
    SELECT *
    INTO v_solicitud
    FROM solicitud_actualizacion_establecimiento
    WHERE id_solicitud = p_id_solicitud
      AND estado_solicitud = 'PENDIENTE'
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La solicitud no existe o no esta pendiente';
    END IF;

    RETURN v_solicitud;
END;
$$;


--
-- Name: fn_resumen_sanciones_establecimiento(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_resumen_sanciones_establecimiento() RETURNS TABLE(id_establecimiento integer, nombre_establecimiento character varying, total_sanciones bigint, total_valor_sanciones numeric)
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    RETURN QUERY
    SELECT
        e.id_establecimiento,
        e.nombre_comercial_establecimiento::VARCHAR(100),
        COUNT(s.id_sancion),
        COALESCE(SUM(s.valor_sancion), 0)::NUMERIC(12,2)
    FROM establecimiento e
    LEFT JOIN sancion s
        ON e.id_establecimiento = s.id_establecimiento
    GROUP BY
        e.id_establecimiento,
        e.nombre_comercial_establecimiento
    ORDER BY e.id_establecimiento;
END;
$$;


--
-- Name: fn_saldo_pendiente_sancion(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_saldo_pendiente_sancion(p_id_sancion integer) RETURNS numeric
    LANGUAGE plpgsql STABLE
    AS $$
DECLARE
    v_saldo NUMERIC(10,2);
BEGIN
    SELECT GREATEST(
        s.valor_sancion -
        COALESCE(
            SUM(p.valor_pagado) FILTER (
                WHERE p.estado_pago = 'PAGADO'
            ),
            0
        ),
        0
    )
    INTO v_saldo
    FROM sancion s
    LEFT JOIN pago p
        ON s.id_sancion = p.id_sancion
    WHERE s.id_sancion = p_id_sancion
    GROUP BY s.id_sancion;

    RETURN v_saldo;
END;
$$;


--
-- Name: fn_sanciones_por_estado(character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_sanciones_por_estado(p_estado character varying) RETURNS TABLE(id_sancion integer, establecimiento character varying, fecha_sancion date, valor_sancion numeric, estado_sancion character varying)
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    RETURN QUERY
    SELECT
        s.id_sancion,
        e.nombre_comercial_establecimiento::VARCHAR(100),
        s.fecha_sancion,
        s.valor_sancion,
        s.estado_sancion
    FROM sancion s
    INNER JOIN establecimiento e
        ON s.id_establecimiento = e.id_establecimiento
    WHERE UPPER(s.estado_sancion) = UPPER(p_estado)
    ORDER BY s.fecha_sancion DESC;
END;
$$;


--
-- Name: fn_total_pagado_establecimiento(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_total_pagado_establecimiento(p_id_establecimiento integer) RETURNS numeric
    LANGUAGE plpgsql STABLE
    AS $$
DECLARE
    v_total NUMERIC(12,2);
BEGIN
    SELECT COALESCE(SUM(p.valor_pagado), 0)
    INTO v_total
    FROM pago p
    INNER JOIN sancion s
        ON p.id_sancion = s.id_sancion
    WHERE s.id_establecimiento = p_id_establecimiento;

    RETURN v_total;
END;
$$;


--
-- Name: fn_validar_pago(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validar_pago() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.valor_pagado IS NULL OR NEW.valor_pagado <= 0 THEN
        RAISE EXCEPTION 'El valor del pago debe ser mayor que cero';
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: fn_validar_solicitud_s24(integer, character varying, character varying, character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validar_solicitud_s24(p_id_establecimiento integer, p_direccion character varying, p_telefono character varying, p_correo character varying) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_existe INTEGER;
BEGIN
    SELECT id_establecimiento
    INTO v_existe
    FROM establecimiento
    WHERE id_establecimiento = p_id_establecimiento;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El establecimiento no existe';
    END IF;

    IF p_direccion IS NULL OR BTRIM(p_direccion) = '' THEN
        RAISE EXCEPTION 'La direccion es obligatoria';
    END IF;

    IF p_telefono IS NOT NULL AND BTRIM(p_telefono) = '' THEN
        RAISE EXCEPTION 'El telefono no puede estar vacio';
    END IF;

    IF p_correo IS NOT NULL
       AND POSITION('@' IN p_correo) = 0 THEN
        RAISE EXCEPTION 'El correo no es valido';
    END IF;

    RETURN TRUE;
END;
$$;


--
-- Name: sp_actualizar_estado_sancion(integer, character varying); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_actualizar_estado_sancion(IN p_id_sancion integer, IN p_nuevo_estado character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF p_nuevo_estado NOT IN ('PENDIENTE', 'PAGADA', 'ANULADA') THEN
        RAISE EXCEPTION 'Estado de sancion no valido';
    END IF;

    UPDATE sancion
    SET estado_sancion = p_nuevo_estado
    WHERE id_sancion = p_id_sancion;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La sancion indicada no existe';
    END IF;
END;
$$;


--
-- Name: sp_aprobar_solicitud_s24(integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_aprobar_solicitud_s24(IN p_id_solicitud integer)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_solicitud solicitud_actualizacion_establecimiento;
BEGIN
    v_solicitud := fn_obtener_solicitud_s24(p_id_solicitud);

    UPDATE establecimiento
    SET
        direccion_establecimiento = v_solicitud.direccion_nueva,
        telefono_establecimiento = COALESCE(
            v_solicitud.telefono_nuevo,
            telefono_establecimiento
        ),
        correo_establecimiento = COALESCE(
            v_solicitud.correo_nuevo,
            correo_establecimiento
        )
    WHERE id_establecimiento = v_solicitud.id_establecimiento;

    UPDATE solicitud_actualizacion_establecimiento
    SET
        estado_solicitud = 'APROBADA',
        fecha_resolucion = CURRENT_TIMESTAMP
    WHERE id_solicitud = p_id_solicitud;

    RAISE NOTICE 'Solicitud aprobada y establecimiento actualizado';
END;
$$;


--
-- Name: sp_consultar_establecimientos_s24(character varying, refcursor); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_consultar_establecimientos_s24(IN p_estado character varying, INOUT p_resultado refcursor)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_id_consulta INTEGER;
BEGIN
    INSERT INTO registro_consultas_s24
        (tipo_consulta, filtro_consulta)
    VALUES
        ('ESTABLECIMIENTOS', p_estado)
    RETURNING id_consulta INTO v_id_consulta;

    INSERT INTO detalle_consultas_s24
        (id_consulta, entidad_consultada, id_registro, descripcion)
    SELECT
        v_id_consulta,
        'ESTABLECIMIENTO',
        e.id_establecimiento,
        e.razon_social_establecimiento
    FROM fn_consultar_establecimientos_s24(p_estado) e;

    OPEN p_resultado FOR
        SELECT *
        FROM fn_consultar_establecimientos_s24(p_estado);
END;
$$;


--
-- Name: sp_consultar_sanciones_s24(character varying, refcursor); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_consultar_sanciones_s24(IN p_estado character varying, INOUT p_resultado refcursor)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_id_consulta INTEGER;
BEGIN
    INSERT INTO registro_consultas_s24
        (tipo_consulta, filtro_consulta)
    VALUES
        ('SANCIONES', p_estado)
    RETURNING id_consulta INTO v_id_consulta;

    INSERT INTO detalle_consultas_s24
        (id_consulta, entidad_consultada, id_registro, descripcion)
    SELECT
        v_id_consulta,
        'SANCION',
        s.id_sancion,
        s.motivo
    FROM fn_consultar_sanciones_s24(p_estado) s;

    OPEN p_resultado FOR
        SELECT *
        FROM fn_consultar_sanciones_s24(p_estado);
END;
$$;


--
-- Name: sp_procesar_lotes_establecimiento(); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_procesar_lotes_establecimiento()
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_inicio INTEGER := 0;
    v_total INTEGER;
    v_primer_id INTEGER;
    v_ultimo_id INTEGER;
    v_cantidad INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_total
    FROM public.establecimiento;

    WHILE v_inicio < v_total LOOP

        SELECT
            MIN(id_establecimiento),
            MAX(id_establecimiento),
            COUNT(*)::INTEGER
        INTO
            v_primer_id,
            v_ultimo_id,
            v_cantidad
        FROM (
            SELECT id_establecimiento
            FROM public.establecimiento
            ORDER BY id_establecimiento
            OFFSET v_inicio
            LIMIT 1000
        ) AS lote;

        INSERT INTO public.control_lotes_establecimiento (
            primer_id,
            ultimo_id,
            registros_procesados
        )
        VALUES (
            v_primer_id,
            v_ultimo_id,
            v_cantidad
        );

        COMMIT;

        RAISE NOTICE 'Lote confirmado: % a %, registros: %',
            v_primer_id,
            v_ultimo_id,
            v_cantidad;

        v_inicio := v_inicio + 1000;

    END LOOP;
END;
$$;


--
-- Name: sp_registrar_pago(integer, integer, numeric, character varying); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_registrar_pago(IN p_id_sancion integer, IN p_id_metodo_pago integer, IN p_valor_pagado numeric, IN p_referencia_pago character varying, OUT p_id_pago_generado integer)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE
    v_valor_sancion NUMERIC(10,2);
    v_total_pagado NUMERIC(10,2);
BEGIN
    p_id_pago_generado := NULL;

    SELECT valor_sancion
    INTO v_valor_sancion
    FROM public.sancion
    WHERE id_sancion = p_id_sancion
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La sanción indicada no existe';
    END IF;

    IF v_valor_sancion IS NULL OR v_valor_sancion <= 0 THEN
        RAISE EXCEPTION 'La sanción no tiene un valor válido';
    END IF;

    IF p_valor_pagado IS NULL OR p_valor_pagado <= 0 THEN
        RAISE EXCEPTION 'El valor del pago debe ser mayor que cero';
    END IF;

    IF p_valor_pagado > v_valor_sancion THEN
        RAISE EXCEPTION 'El pago supera el valor de la sanción';
    END IF;

    INSERT INTO public.pago (
        id_sancion,
        id_metodo_pago,
        fecha_pago,
        valor_pagado,
        referencia_pago,
        estado_pago
    )
    VALUES (
        p_id_sancion,
        p_id_metodo_pago,
        CURRENT_TIMESTAMP,
        p_valor_pagado,
        p_referencia_pago,
        'PAGADO'
    )
    RETURNING id_pago INTO p_id_pago_generado;

    SELECT COALESCE(SUM(valor_pagado), 0)
    INTO v_total_pagado
    FROM public.pago
    WHERE id_sancion = p_id_sancion
      AND estado_pago = 'PAGADO';

    IF v_total_pagado >= v_valor_sancion THEN
        UPDATE public.sancion
        SET estado_sancion = 'PAGADA'
        WHERE id_sancion = p_id_sancion;
    END IF;
END;
$$;


--
-- Name: sp_registrar_sancion(integer, integer, character varying, character varying, numeric); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_registrar_sancion(IN p_id_establecimiento integer, IN p_id_tipo_sancion integer, IN p_id_inspeccion character varying, IN p_motivo character varying, IN p_valor numeric)
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM establecimiento
        WHERE id_establecimiento = p_id_establecimiento
    ) THEN
        RAISE EXCEPTION 'El establecimiento indicado no existe';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM tipo_sancion
        WHERE id_tipo_sancion = p_id_tipo_sancion
    ) THEN
        RAISE EXCEPTION 'El tipo de sancion indicado no existe';
    END IF;

    IF p_valor IS NULL OR p_valor <= 0 THEN
        RAISE EXCEPTION 'El valor de la sancion debe ser mayor que cero';
    END IF;

    INSERT INTO sancion (
        id_establecimiento,
        id_tipo_sancion,
        id_inspeccion,
        motivo_sancion,
        fecha_sancion,
        valor_sancion,
        estado_sancion
    )
    VALUES (
        p_id_establecimiento,
        p_id_tipo_sancion,
        p_id_inspeccion,
        p_motivo,
        CURRENT_DATE,
        p_valor,
        'PENDIENTE'
    );
END;
$$;


--
-- Name: sp_registrar_solicitud_s24(integer, character varying, character varying, character varying); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_registrar_solicitud_s24(IN p_id_establecimiento integer, IN p_direccion character varying, IN p_telefono character varying, IN p_correo character varying)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_validacion BOOLEAN;
    v_id_solicitud INTEGER;
BEGIN
    v_validacion := fn_validar_solicitud_s24(
        p_id_establecimiento,
        p_direccion,
        p_telefono,
        p_correo
    );

    IF v_validacion THEN
        INSERT INTO solicitud_actualizacion_establecimiento (
            id_establecimiento,
            direccion_nueva,
            telefono_nuevo,
            correo_nuevo
        )
        VALUES (
            p_id_establecimiento,
            p_direccion,
            p_telefono,
            p_correo
        )
        RETURNING id_solicitud INTO v_id_solicitud;
    END IF;

    RAISE NOTICE 'Solicitud registrada correctamente. ID: %',
        v_id_solicitud;
END;
$$;


--
-- Name: auditoria_establecimiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria_establecimiento (
    id_auditoria bigint NOT NULL,
    id_establecimiento integer NOT NULL,
    id_solicitud integer,
    operacion character varying(20) NOT NULL,
    usuario_bd character varying(100) NOT NULL,
    fecha_operacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    datos_anteriores jsonb,
    datos_nuevos jsonb
);


--
-- Name: auditoria_establecimiento_id_auditoria_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.auditoria_establecimiento ALTER COLUMN id_auditoria ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.auditoria_establecimiento_id_auditoria_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: auditoria_sancion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria_sancion (
    id_auditoria integer NOT NULL,
    id_sancion integer,
    operacion character varying(10) NOT NULL,
    usuario_bd character varying(100) NOT NULL,
    fecha_operacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    datos_anteriores jsonb,
    datos_nuevos jsonb
);


--
-- Name: auditoria_sancion_id_auditoria_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.auditoria_sancion ALTER COLUMN id_auditoria ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.auditoria_sancion_id_auditoria_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: control_concurrencia_demo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.control_concurrencia_demo (
    id integer NOT NULL,
    cupos_disponibles integer NOT NULL
);


--
-- Name: control_lotes_establecimiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.control_lotes_establecimiento (
    id_lote integer NOT NULL,
    primer_id integer,
    ultimo_id integer,
    registros_procesados integer,
    fecha_procesamiento timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: control_lotes_establecimiento_id_lote_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.control_lotes_establecimiento_id_lote_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: control_lotes_establecimiento_id_lote_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.control_lotes_establecimiento_id_lote_seq OWNED BY public.control_lotes_establecimiento.id_lote;


--
-- Name: demo_error_trigger; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.demo_error_trigger (
    id integer NOT NULL,
    descripcion character varying(100) NOT NULL
);


--
-- Name: demo_error_trigger_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.demo_error_trigger_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: demo_error_trigger_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.demo_error_trigger_id_seq OWNED BY public.demo_error_trigger.id;


--
-- Name: detalle_consultas_s24; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detalle_consultas_s24 (
    id_detalle integer NOT NULL,
    id_consulta integer NOT NULL,
    entidad_consultada character varying(50) NOT NULL,
    id_registro integer NOT NULL,
    descripcion character varying(200),
    fecha_registro timestamp without time zone
);


--
-- Name: detalle_consultas_s24_id_detalle_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.detalle_consultas_s24 ALTER COLUMN id_detalle ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.detalle_consultas_s24_id_detalle_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: establecimiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.establecimiento (
    id_establecimiento integer NOT NULL,
    id_tipo integer NOT NULL,
    id_propietario integer NOT NULL,
    id_parroquia integer NOT NULL,
    ruc_establecimiento character varying(13) NOT NULL,
    razon_social_establecimiento character varying(150) NOT NULL,
    nombre_comercial_establecimiento character varying(100),
    direccion_establecimiento character varying(150) NOT NULL,
    telefono_establecimiento character varying(15),
    correo_establecimiento character varying(100),
    estado_establecimiento character varying(15)
);


--
-- Name: establecimiento_id_establecimiento_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.establecimiento ALTER COLUMN id_establecimiento ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.establecimiento_id_establecimiento_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: inspector; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inspector (
    id_inspector integer NOT NULL,
    cedula_inspector character varying(10) NOT NULL,
    nombres_inspector character varying(60) NOT NULL,
    apellidos_inspector character varying(60) NOT NULL,
    telefono_inspector character varying(15),
    correo_inspector character varying(100),
    estado_inspector character varying(15)
);


--
-- Name: inspector_id_inspector_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.inspector ALTER COLUMN id_inspector ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.inspector_id_inspector_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: metodo_pago; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.metodo_pago (
    id_metodo_pago integer NOT NULL,
    nombre_metodo_pago character varying(40) NOT NULL,
    descripcion_metodo_pago character varying(250)
);


--
-- Name: metodo_pago_id_metodo_pago_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.metodo_pago ALTER COLUMN id_metodo_pago ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.metodo_pago_id_metodo_pago_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pago; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pago (
    id_pago integer NOT NULL,
    id_sancion integer NOT NULL,
    id_metodo_pago integer NOT NULL,
    fecha_pago timestamp without time zone,
    valor_pagado numeric(10,2),
    referencia_pago character varying(50),
    estado_pago character varying(15)
);


--
-- Name: pago_id_pago_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pago ALTER COLUMN id_pago ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.pago_id_pago_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: parroquia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.parroquia (
    id_parroquia integer NOT NULL,
    nombre_parroquia character varying(100) NOT NULL
);


--
-- Name: parroquia_id_parroquia_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.parroquia ALTER COLUMN id_parroquia ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.parroquia_id_parroquia_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: permiso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permiso (
    id_permiso integer NOT NULL,
    id_establecimiento integer NOT NULL,
    id_tipo_permiso integer NOT NULL,
    numero_permiso character varying(30) NOT NULL,
    fecha_emision_permiso date,
    fecha_vencimiento_permiso date,
    estado_permiso character varying(15)
);


--
-- Name: permiso_id_permiso_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.permiso ALTER COLUMN id_permiso ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.permiso_id_permiso_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: propietario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.propietario (
    id_propietario integer NOT NULL,
    cedula_propietario character varying(10) NOT NULL,
    nombres_propietario character varying(60) NOT NULL,
    apellidos_propietario character varying(60) NOT NULL,
    telefono_propietario character varying(15),
    correo_propietario character varying(100),
    direccion_propietario character varying(150)
);


--
-- Name: propietario_id_propietario_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.propietario ALTER COLUMN id_propietario ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.propietario_id_propietario_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: prueba_aislamiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prueba_aislamiento (
    id integer NOT NULL,
    saldo numeric(10,2) NOT NULL
);


--
-- Name: prueba_serializable; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prueba_serializable (
    id integer NOT NULL,
    activo boolean NOT NULL
);


--
-- Name: registro_consultas_s24; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.registro_consultas_s24 (
    id_consulta integer NOT NULL,
    tipo_consulta character varying(50) NOT NULL,
    filtro_consulta character varying(100),
    fecha_consulta timestamp without time zone,
    fecha_actualizacion timestamp without time zone
);


--
-- Name: registro_consultas_s24_id_consulta_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.registro_consultas_s24 ALTER COLUMN id_consulta ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.registro_consultas_s24_id_consulta_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: resumen_establecimientos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resumen_establecimientos (
    estado character varying(50) NOT NULL,
    total_establecimientos integer NOT NULL,
    fecha_actualizacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: rol; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rol (
    id_rol integer NOT NULL,
    nombre_rol character varying(40) NOT NULL,
    descripcion_rol character varying(250)
);


--
-- Name: rol_id_rol_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.rol ALTER COLUMN id_rol ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.rol_id_rol_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sancion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sancion (
    id_sancion integer NOT NULL,
    id_establecimiento integer NOT NULL,
    id_tipo_sancion integer NOT NULL,
    id_inspeccion character varying(24),
    motivo_sancion character varying(500),
    fecha_sancion date,
    valor_sancion numeric(10,2),
    estado_sancion character varying(15)
);


--
-- Name: sancion_id_sancion_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sancion ALTER COLUMN id_sancion ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sancion_id_sancion_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: solicitud_actualizacion_establecimiento_id_solicitud_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.solicitud_actualizacion_establecimiento ALTER COLUMN id_solicitud ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.solicitud_actualizacion_establecimiento_id_solicitud_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tipo_establecimiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipo_establecimiento (
    id_tipo integer NOT NULL,
    nombre_tipo_establecimiento character varying(60) NOT NULL,
    descripcion_tipo_establecimiento character varying(250)
);


--
-- Name: tipo_establecimiento_id_tipo_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tipo_establecimiento ALTER COLUMN id_tipo ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tipo_establecimiento_id_tipo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tipo_permiso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipo_permiso (
    id_tipo_permiso integer NOT NULL,
    nombre_tipo_permiso character varying(60) NOT NULL,
    descripcion_tipo_permiso character varying(250)
);


--
-- Name: tipo_permiso_id_tipo_permiso_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tipo_permiso ALTER COLUMN id_tipo_permiso ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tipo_permiso_id_tipo_permiso_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tipo_sancion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipo_sancion (
    id_tipo_sancion integer NOT NULL,
    nombre_tipo_sancion character varying(60) NOT NULL,
    descripcion_tipo_sancion character varying(250)
);


--
-- Name: tipo_sancion_id_tipo_sancion_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tipo_sancion ALTER COLUMN id_tipo_sancion ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tipo_sancion_id_tipo_sancion_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario (
    id_usuario integer NOT NULL,
    id_inspector integer,
    nombre_usuario character varying(50) NOT NULL,
    clave_hash_usuario character varying(255) NOT NULL,
    estado_usuario character varying(15),
    fecha_creacion_usuario timestamp without time zone
);


--
-- Name: usuario_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.usuario ALTER COLUMN id_usuario ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.usuario_id_usuario_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: usuario_rol; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario_rol (
    id_usuario integer NOT NULL,
    id_rol integer NOT NULL
);


--
-- Name: control_lotes_establecimiento id_lote; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.control_lotes_establecimiento ALTER COLUMN id_lote SET DEFAULT nextval('public.control_lotes_establecimiento_id_lote_seq'::regclass);


--
-- Name: demo_error_trigger id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.demo_error_trigger ALTER COLUMN id SET DEFAULT nextval('public.demo_error_trigger_id_seq'::regclass);


--
-- Name: auditoria_establecimiento auditoria_establecimiento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_establecimiento
    ADD CONSTRAINT auditoria_establecimiento_pkey PRIMARY KEY (id_auditoria);


--
-- Name: auditoria_sancion auditoria_sancion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_sancion
    ADD CONSTRAINT auditoria_sancion_pkey PRIMARY KEY (id_auditoria);


--
-- Name: control_concurrencia_demo control_concurrencia_demo_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.control_concurrencia_demo
    ADD CONSTRAINT control_concurrencia_demo_pkey PRIMARY KEY (id);


--
-- Name: control_lotes_establecimiento control_lotes_establecimiento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.control_lotes_establecimiento
    ADD CONSTRAINT control_lotes_establecimiento_pkey PRIMARY KEY (id_lote);


--
-- Name: demo_error_trigger demo_error_trigger_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.demo_error_trigger
    ADD CONSTRAINT demo_error_trigger_pkey PRIMARY KEY (id);


--
-- Name: detalle_consultas_s24 detalle_consultas_s24_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_consultas_s24
    ADD CONSTRAINT detalle_consultas_s24_pkey PRIMARY KEY (id_detalle);


--
-- Name: establecimiento establecimiento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.establecimiento
    ADD CONSTRAINT establecimiento_pkey PRIMARY KEY (id_establecimiento);


--
-- Name: establecimiento establecimiento_ruc_establecimiento_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.establecimiento
    ADD CONSTRAINT establecimiento_ruc_establecimiento_key UNIQUE (ruc_establecimiento);


--
-- Name: inspector inspector_cedula_inspector_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inspector
    ADD CONSTRAINT inspector_cedula_inspector_key UNIQUE (cedula_inspector);


--
-- Name: inspector inspector_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inspector
    ADD CONSTRAINT inspector_pkey PRIMARY KEY (id_inspector);


--
-- Name: metodo_pago metodo_pago_nombre_metodo_pago_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metodo_pago
    ADD CONSTRAINT metodo_pago_nombre_metodo_pago_key UNIQUE (nombre_metodo_pago);


--
-- Name: metodo_pago metodo_pago_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metodo_pago
    ADD CONSTRAINT metodo_pago_pkey PRIMARY KEY (id_metodo_pago);


--
-- Name: pago pago_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pago
    ADD CONSTRAINT pago_pkey PRIMARY KEY (id_pago);


--
-- Name: parroquia parroquia_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parroquia
    ADD CONSTRAINT parroquia_pkey PRIMARY KEY (id_parroquia);


--
-- Name: permiso permiso_numero_permiso_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permiso
    ADD CONSTRAINT permiso_numero_permiso_key UNIQUE (numero_permiso);


--
-- Name: permiso permiso_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permiso
    ADD CONSTRAINT permiso_pkey PRIMARY KEY (id_permiso);


--
-- Name: usuario_rol pk_usuario_rol; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_rol
    ADD CONSTRAINT pk_usuario_rol PRIMARY KEY (id_usuario, id_rol);


--
-- Name: propietario propietario_cedula_propietario_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.propietario
    ADD CONSTRAINT propietario_cedula_propietario_key UNIQUE (cedula_propietario);


--
-- Name: propietario propietario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.propietario
    ADD CONSTRAINT propietario_pkey PRIMARY KEY (id_propietario);


--
-- Name: prueba_aislamiento prueba_aislamiento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prueba_aislamiento
    ADD CONSTRAINT prueba_aislamiento_pkey PRIMARY KEY (id);


--
-- Name: prueba_serializable prueba_serializable_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prueba_serializable
    ADD CONSTRAINT prueba_serializable_pkey PRIMARY KEY (id);


--
-- Name: registro_consultas_s24 registro_consultas_s24_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.registro_consultas_s24
    ADD CONSTRAINT registro_consultas_s24_pkey PRIMARY KEY (id_consulta);


--
-- Name: resumen_establecimientos resumen_establecimientos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resumen_establecimientos
    ADD CONSTRAINT resumen_establecimientos_pkey PRIMARY KEY (estado);


--
-- Name: rol rol_nombre_rol_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_nombre_rol_key UNIQUE (nombre_rol);


--
-- Name: rol rol_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_pkey PRIMARY KEY (id_rol);


--
-- Name: sancion sancion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sancion
    ADD CONSTRAINT sancion_pkey PRIMARY KEY (id_sancion);


--
-- Name: solicitud_actualizacion_establecimiento solicitud_actualizacion_establecimiento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitud_actualizacion_establecimiento
    ADD CONSTRAINT solicitud_actualizacion_establecimiento_pkey PRIMARY KEY (id_solicitud);


--
-- Name: tipo_establecimiento tipo_establecimiento_nombre_tipo_establecimiento_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_establecimiento
    ADD CONSTRAINT tipo_establecimiento_nombre_tipo_establecimiento_key UNIQUE (nombre_tipo_establecimiento);


--
-- Name: tipo_establecimiento tipo_establecimiento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_establecimiento
    ADD CONSTRAINT tipo_establecimiento_pkey PRIMARY KEY (id_tipo);


--
-- Name: tipo_permiso tipo_permiso_nombre_tipo_permiso_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_permiso
    ADD CONSTRAINT tipo_permiso_nombre_tipo_permiso_key UNIQUE (nombre_tipo_permiso);


--
-- Name: tipo_permiso tipo_permiso_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_permiso
    ADD CONSTRAINT tipo_permiso_pkey PRIMARY KEY (id_tipo_permiso);


--
-- Name: tipo_sancion tipo_sancion_nombre_tipo_sancion_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_sancion
    ADD CONSTRAINT tipo_sancion_nombre_tipo_sancion_key UNIQUE (nombre_tipo_sancion);


--
-- Name: tipo_sancion tipo_sancion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_sancion
    ADD CONSTRAINT tipo_sancion_pkey PRIMARY KEY (id_tipo_sancion);


--
-- Name: usuario usuario_id_inspector_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_id_inspector_key UNIQUE (id_inspector);


--
-- Name: usuario usuario_nombre_usuario_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_nombre_usuario_key UNIQUE (nombre_usuario);


--
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario);


--
-- Name: idx_establecimiento_parroquia; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_establecimiento_parroquia ON public.establecimiento USING btree (id_parroquia);


--
-- Name: idx_establecimiento_propietario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_establecimiento_propietario ON public.establecimiento USING btree (id_propietario);


--
-- Name: idx_establecimiento_tipo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_establecimiento_tipo ON public.establecimiento USING btree (id_tipo);


--
-- Name: idx_pago_sancion; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pago_sancion ON public.pago USING btree (id_sancion);


--
-- Name: idx_permiso_establecimiento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_permiso_establecimiento ON public.permiso USING btree (id_establecimiento);


--
-- Name: idx_sancion_establecimiento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sancion_establecimiento ON public.sancion USING btree (id_establecimiento);


--
-- Name: idx_sancion_inspeccion; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sancion_inspeccion ON public.sancion USING btree (id_inspeccion);


--
-- Name: establecimiento trg_auditar_cambio_s24; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_auditar_cambio_s24 AFTER UPDATE OF direccion_establecimiento, telefono_establecimiento, correo_establecimiento ON public.establecimiento FOR EACH ROW WHEN ((((old.direccion_establecimiento)::text IS DISTINCT FROM (new.direccion_establecimiento)::text) OR ((old.telefono_establecimiento)::text IS DISTINCT FROM (new.telefono_establecimiento)::text) OR ((old.correo_establecimiento)::text IS DISTINCT FROM (new.correo_establecimiento)::text))) EXECUTE FUNCTION public.fn_auditar_cambio_s24();


--
-- Name: sancion trg_auditar_sancion; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_auditar_sancion AFTER UPDATE OF valor_sancion ON public.sancion FOR EACH ROW EXECUTE FUNCTION public.fn_auditar_sancion();


--
-- Name: solicitud_actualizacion_establecimiento trg_auditar_solicitud_s24; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_auditar_solicitud_s24 AFTER INSERT ON public.solicitud_actualizacion_establecimiento FOR EACH ROW EXECUTE FUNCTION public.fn_auditar_solicitud_s24();


--
-- Name: demo_error_trigger trg_demo_trigger_incorrecto; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_demo_trigger_incorrecto BEFORE INSERT ON public.demo_error_trigger FOR EACH ROW EXECUTE FUNCTION public.fn_demo_trigger_incorrecto();


--
-- Name: detalle_consultas_s24 trg_fecha_detalle_consulta_s24; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_fecha_detalle_consulta_s24 BEFORE INSERT ON public.detalle_consultas_s24 FOR EACH ROW EXECUTE FUNCTION public.fn_fecha_detalle_consulta_s24();


--
-- Name: registro_consultas_s24 trg_fecha_registro_consulta_s24; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_fecha_registro_consulta_s24 BEFORE INSERT ON public.registro_consultas_s24 FOR EACH ROW EXECUTE FUNCTION public.fn_controlar_registro_consulta_s24();


--
-- Name: pago trg_validar_pago; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validar_pago BEFORE INSERT OR UPDATE ON public.pago FOR EACH ROW EXECUTE FUNCTION public.fn_validar_pago();


--
-- Name: auditoria_establecimiento fk_auditoria_establecimiento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_establecimiento
    ADD CONSTRAINT fk_auditoria_establecimiento FOREIGN KEY (id_establecimiento) REFERENCES public.establecimiento(id_establecimiento);


--
-- Name: auditoria_establecimiento fk_auditoria_solicitud; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_establecimiento
    ADD CONSTRAINT fk_auditoria_solicitud FOREIGN KEY (id_solicitud) REFERENCES public.solicitud_actualizacion_establecimiento(id_solicitud);


--
-- Name: detalle_consultas_s24 fk_detalle_consulta_s24; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_consultas_s24
    ADD CONSTRAINT fk_detalle_consulta_s24 FOREIGN KEY (id_consulta) REFERENCES public.registro_consultas_s24(id_consulta);


--
-- Name: establecimiento fk_establecimiento_parroquia; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.establecimiento
    ADD CONSTRAINT fk_establecimiento_parroquia FOREIGN KEY (id_parroquia) REFERENCES public.parroquia(id_parroquia);


--
-- Name: establecimiento fk_establecimiento_propietario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.establecimiento
    ADD CONSTRAINT fk_establecimiento_propietario FOREIGN KEY (id_propietario) REFERENCES public.propietario(id_propietario);


--
-- Name: establecimiento fk_establecimiento_tipo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.establecimiento
    ADD CONSTRAINT fk_establecimiento_tipo FOREIGN KEY (id_tipo) REFERENCES public.tipo_establecimiento(id_tipo);


--
-- Name: pago fk_pago_metodo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pago
    ADD CONSTRAINT fk_pago_metodo FOREIGN KEY (id_metodo_pago) REFERENCES public.metodo_pago(id_metodo_pago);


--
-- Name: pago fk_pago_sancion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pago
    ADD CONSTRAINT fk_pago_sancion FOREIGN KEY (id_sancion) REFERENCES public.sancion(id_sancion);


--
-- Name: permiso fk_permiso_establecimiento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permiso
    ADD CONSTRAINT fk_permiso_establecimiento FOREIGN KEY (id_establecimiento) REFERENCES public.establecimiento(id_establecimiento);


--
-- Name: permiso fk_permiso_tipo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permiso
    ADD CONSTRAINT fk_permiso_tipo FOREIGN KEY (id_tipo_permiso) REFERENCES public.tipo_permiso(id_tipo_permiso);


--
-- Name: sancion fk_sancion_establecimiento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sancion
    ADD CONSTRAINT fk_sancion_establecimiento FOREIGN KEY (id_establecimiento) REFERENCES public.establecimiento(id_establecimiento);


--
-- Name: sancion fk_sancion_tipo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sancion
    ADD CONSTRAINT fk_sancion_tipo FOREIGN KEY (id_tipo_sancion) REFERENCES public.tipo_sancion(id_tipo_sancion);


--
-- Name: solicitud_actualizacion_establecimiento fk_solicitud_establecimiento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitud_actualizacion_establecimiento
    ADD CONSTRAINT fk_solicitud_establecimiento FOREIGN KEY (id_establecimiento) REFERENCES public.establecimiento(id_establecimiento);


--
-- Name: usuario fk_usuario_inspector; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT fk_usuario_inspector FOREIGN KEY (id_inspector) REFERENCES public.inspector(id_inspector);


--
-- Name: usuario_rol fk_usuario_rol_rol; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_rol
    ADD CONSTRAINT fk_usuario_rol_rol FOREIGN KEY (id_rol) REFERENCES public.rol(id_rol);


--
-- Name: usuario_rol fk_usuario_rol_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_rol
    ADD CONSTRAINT fk_usuario_rol_usuario FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario);


--
-- PostgreSQL database dump complete
--

\unrestrict azZv7CdihOgYJoC78h3C7daLyXvUdOcRTHvzJW3iAO3iTXmQdQH0I9q9462jbQu

