
-- ============================================================================
--                              Demo data
-- ============================================================================
-- Matches the demo users in create_auth.sql:
--   admin login 'admin', patient OMS 2000000001, doctor license 1000000001.
-- Additional demo users: doctors 1000000002 / 1000000003 and patients
--   2000000002 / 2000000003.
-- Patient/doctor/medication/procedure rows are created only through the
-- procedures above, with one exception: admin accounts have no create
-- procedure, so the demo admin base row is inserted directly here to satisfy
-- the admin_login FK used for procedure audit fields.
-- Doctor 1000000003 and patient 2000000003 intentionally have no procedures.
-- Patient 2000000002 has procedures with doctors 1000000001 and 1000000002
-- (never 1000000003). The existing patient 2000000001 is left unchanged.
-- The third procedure and the new vitamin medication intentionally have no
-- applications to exercise empty states.

\c medical_lfv21;

DO $$
DECLARE
    v_proc_id int8;
BEGIN
    CALL admin_create_patient(2000000001, 'Иван Игоревич Иванов', DATE '1990-05-14', '+79991234567');
    CALL admin_create_patient(2000000002, 'Пётр Андреевич Сидоров', DATE '1988-08-21', '+79991234568');
    CALL admin_create_patient(2000000003, 'Анна Максимовна Кузнецова', DATE '1995-02-03', '+79991234569');

    CALL admin_create_doctor(1000000001, 'Мария Петровна Петрова', DATE '1984-03-12', '+79997654321');
    CALL admin_create_doctor(1000000002, 'Алексей Дмитриевич Смирнов', DATE '1979-11-05', '+79997654322');
    CALL admin_create_doctor(1000000003, 'Ольга Сергеевна Васильева', DATE '1986-06-17', '+79997654323');

    CALL admin_create_medication('9f1b8c2e-5d6a-4f0b-9a3c-1d2e3f4a5b61'::uuid, 'Парацетамол', 'внутрь');
    CALL admin_create_medication('3c7d9e1a-2b4f-4c8d-8e6a-7f9b0c1d2e34'::uuid, 'Ибупрофен', 'внутрь');
    CALL admin_create_medication('a4b5c6d7-8e9f-4a1b-8c2d-3e4f5a6b7c89'::uuid, 'Гидрокортизон', 'наружно');
    CALL admin_create_medication('b6c7d8e9-0f1a-4b2c-8d3e-4f5a6b7c8d90'::uuid, 'Витамин D3', 'внутрь');

    -- Existing patient: the original three procedures stay untouched.
    CALL doc_create_proc(
        p_oms => 2000000001,
        p_license => 1000000001,
        p_name => 'Консультация',
        p_remarks => 'Плановый осмотр',
        p_recommendations => 'Отдых и обильное питьё',
        p_time => TIMESTAMPTZ '2026-11-10 10:00:00+03',
        p_proc_id => v_proc_id
    );
    CALL doc_create_appl(v_proc_id, '9f1b8c2e-5d6a-4f0b-9a3c-1d2e3f4a5b61'::uuid, 1.0);
    CALL doc_create_appl(v_proc_id, '3c7d9e1a-2b4f-4c8d-8e6a-7f9b0c1d2e34'::uuid, 0.4);

    CALL doc_create_proc(
        p_oms => 2000000001,
        p_license => 1000000001,
        p_name => 'Перевязка',
        p_remarks => 'Небольшая рана на левой руке',
        p_recommendations => 'Держать рану чистой и сухой',
        p_time => TIMESTAMPTZ '2026-11-15 14:30:00+03',
        p_proc_id => v_proc_id
    );
    CALL doc_create_appl(v_proc_id, 'a4b5c6d7-8e9f-4a1b-8c2d-3e4f5a6b7c89'::uuid, 0.1);

    CALL doc_create_proc(
        p_oms => 2000000001,
        p_license => 1000000001,
        p_name => 'Повторная консультация',
        p_remarks => 'Выздоровление подтверждено',
        p_recommendations => 'В дальнейших посещениях врача не нуждается',
        p_time => TIMESTAMPTZ '2026-11-22 09:00:00+03',
        p_proc_id => v_proc_id
    );

    CALL doc_create_proc(
        p_oms => 2000000002,
        p_license => 1000000001,
        p_name => 'Первичный приём',
        p_remarks => 'Жалобы на головную боль',
        p_recommendations => 'Измерить давление и повторить приём через неделю',
        p_time => TIMESTAMPTZ '2026-11-24 11:00:00+03',
        p_proc_id => v_proc_id
    );
    CALL doc_create_appl(v_proc_id, '9f1b8c2e-5d6a-4f0b-9a3c-1d2e3f4a5b61'::uuid, 0.5);

    CALL doc_create_proc(
        p_oms => 2000000002,
        p_license => 1000000002,
        p_name => 'Контрольный осмотр',
        p_remarks => 'Состояние стабильное',
        p_recommendations => 'Продолжить назначенное лечение',
        p_time => TIMESTAMPTZ '2026-11-26 16:15:00+03',
        p_proc_id => v_proc_id
    );
    CALL doc_create_appl(v_proc_id, '3c7d9e1a-2b4f-4c8d-8e6a-7f9b0c1d2e34'::uuid, 0.2);

    INSERT INTO admin_lfv21 (
        admin_login_lfv21,
        admin_fullname_lfv21,
        admin_birthdate_lfv21,
        admin_phone_lfv21
    ) VALUES ('admin', 'Админ Админович Админов', DATE '1990-01-01', '+79990000000');

    INSERT INTO auth_users (id, role, subject_id, credential) VALUES
        ('11111111-1111-4111-8111-111111111111', 'admin', 'admin',
         'fd1253e07b821a9bc318aa669b7237a3:4a67552e9511b01ce9538f4efa95bdb33370016e5da1098ff21b9404470227d2505e60d3b1999626af5437b476aafadd900308d8084b0466983530fa430a3353'),
        ('22222222-2222-4222-8222-222222222222', 'doctor', '1000000001', 'JBSWY3DPEHPK3PXP'),
        ('33333333-3333-4333-8333-333333333333', 'patient', '2000000001', 'GEZDGNBVGY3TQOJQ'),
        ('44444444-4444-4444-8444-444444444444', 'doctor', '1000000002', 'ABCDEFGHIJKLMNOP'),
        ('55555555-5555-4555-8555-555555555555', 'doctor', '1000000003', 'QRSTUVWXYZ234567'),
        ('66666666-6666-4666-8666-666666666666', 'patient', '2000000002', 'MFRGGZDFMZTWQ2LK'),
        ('77777777-7777-4777-8777-777777777777', 'patient', '2000000003', 'ORSXG5DPOJZGK4TJ');
END;
$$;
