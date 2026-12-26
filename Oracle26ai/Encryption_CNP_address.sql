
ALTER TABLE PATIENT ADD (
    CNP_CIPHER       RAW(2000),
    CNP_IV           RAW(16),
    CNP_MAC          RAW(32),
    ADDRESS_CIPHER   RAW(2000),
    ADDRESS_IV       RAW(16),
    ADDRESS_MAC      RAW(32)
);

CREATE TABLE PATIENT_CRYPTO_KEYS (
    PATIENT_ID NUMBER PRIMARY KEY,
    ROW_KEY    RAW(64) NOT NULL,
    CONSTRAINT FK_PATIENT_CRYPTO
        FOREIGN KEY (PATIENT_ID)
        REFERENCES PATIENT(ID)
);



DECLARE
    v_file          UTL_FILE.FILE_TYPE;
    v_master_hex    VARCHAR2(200);
    v_master_key    RAW(64);

    v_row_key       RAW(64);
    v_hybrid_key    RAW(64);
    v_aes_key       RAW(32);
    v_mac_key       RAW(32);

    v_iv            RAW(16);
    v_cipher        RAW(2000);
    v_mac           RAW(32);

    v_operation     PLS_INTEGER :=
        DBMS_CRYPTO.ENCRYPT_AES256 +
        DBMS_CRYPTO.PAD_PKCS5 +
        DBMS_CRYPTO.CHAIN_CBC;
BEGIN
    v_file := UTL_FILE.FOPEN(
        'MEDICAL_KEY_DIR',
        'medical_keys_master.hex',
        'R'
    );

    UTL_FILE.GET_LINE(v_file, v_master_hex);
    UTL_FILE.FCLOSE(v_file);

    v_master_key := HEXTORAW(TRIM(v_master_hex));

    FOR r IN (
        SELECT ID, CNP, ADDRESS
        FROM PATIENT
    )
    LOOP
        v_row_key := DBMS_CRYPTO.RANDOMBYTES(64);

        INSERT INTO PATIENT_CRYPTO_KEYS (
            PATIENT_ID,
            ROW_KEY
        )
        VALUES (
            r.ID,
            v_row_key
        );

        v_hybrid_key := UTL_RAW.BIT_XOR(
            v_master_key,
            v_row_key
        );

        v_aes_key := UTL_RAW.SUBSTR(
            v_hybrid_key, 1, 32
        );

     
        v_mac_key := UTL_RAW.SUBSTR(
            v_hybrid_key, 33, 32
        );

  
        IF r.CNP IS NOT NULL THEN
            v_iv := DBMS_CRYPTO.RANDOMBYTES(16);

            v_cipher := DBMS_CRYPTO.ENCRYPT(
                src => UTL_I18N.STRING_TO_RAW(
                    r.CNP,
                    'AL32UTF8'
                ),
                typ => v_operation,
                key => v_aes_key,
                iv  => v_iv
            );

            v_mac := DBMS_CRYPTO.MAC(
                src => UTL_RAW.CONCAT(v_iv, v_cipher),
                typ => DBMS_CRYPTO.HMAC_SH256,
                key => v_mac_key
            );

            UPDATE PATIENT
            SET CNP_CIPHER = v_cipher,
                CNP_IV     = v_iv,
                CNP_MAC    = v_mac
            WHERE ID = r.ID;
        END IF;

        IF r.ADDRESS IS NOT NULL THEN
            v_iv := DBMS_CRYPTO.RANDOMBYTES(16);

            v_cipher := DBMS_CRYPTO.ENCRYPT(
                src => UTL_I18N.STRING_TO_RAW(
                    r.ADDRESS,
                    'AL32UTF8'
                ),
                typ => v_operation,
                key => v_aes_key,
                iv  => v_iv
            );

            v_mac := DBMS_CRYPTO.MAC(
                src => UTL_RAW.CONCAT(v_iv, v_cipher),
                typ => DBMS_CRYPTO.HMAC_SH256,
                key => v_mac_key
            );

            UPDATE PATIENT
            SET ADDRESS_CIPHER = v_cipher,
                ADDRESS_IV     = v_iv,
                ADDRESS_MAC    = v_mac
            WHERE ID = r.ID;
        END IF;
    END LOOP;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE(
        'Encryption of the pacients finished'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF UTL_FILE.IS_OPEN(v_file) THEN
            UTL_FILE.FCLOSE(v_file);
        END IF;

        ROLLBACK;
        RAISE;
END;



SELECT * FROM PATIENT p ;
select * FROM PATIENT_CRYPTO_KEYS;


CREATE OR REPLACE PROCEDURE DECRYPT_PATIENT(p_id IN INTEGER)
as
    v_file          UTL_FILE.FILE_TYPE;
    v_master_hex    VARCHAR2(200);
    v_master_key    RAW(64);

    v_row_key       RAW(64);
    v_hybrid_key    RAW(64);
    v_aes_key       RAW(32);
    v_mac_key       RAW(32);

    v_expected_mac  RAW(32);
    v_plain         RAW(2000);

    v_cnp_cipher    RAW(2000);
    v_cnp_iv        RAW(16);
    v_cnp_mac       RAW(32);

    v_operation     PLS_INTEGER :=
        DBMS_CRYPTO.ENCRYPT_AES256 +
        DBMS_CRYPTO.PAD_PKCS5 +
        DBMS_CRYPTO.CHAIN_CBC;
BEGIN
    
    v_file := UTL_FILE.FOPEN(
        'MEDICAL_KEY_DIR',
        'medical_keys_master.hex',
        'R'
    );

    UTL_FILE.GET_LINE(v_file, v_master_hex);
    UTL_FILE.FCLOSE(v_file);

    v_master_key := HEXTORAW(TRIM(v_master_hex));

   
    SELECT k.ROW_KEY,
           p.CNP_CIPHER,
           p.CNP_IV,
           p.CNP_MAC
    INTO   v_row_key,
           v_cnp_cipher,
           v_cnp_iv,
           v_cnp_mac
    FROM PATIENT p
    JOIN PATIENT_CRYPTO_KEYS k
      ON k.PATIENT_ID = p.ID
    WHERE p.ID = p_id;

    
    v_hybrid_key := UTL_RAW.BIT_XOR(
        v_master_key,
        v_row_key
    );

    v_aes_key := UTL_RAW.SUBSTR(
        v_hybrid_key, 1, 32
    );

    v_mac_key := UTL_RAW.SUBSTR(
        v_hybrid_key, 33, 32
    );

   
    v_expected_mac := DBMS_CRYPTO.MAC(
        src => UTL_RAW.CONCAT(
            v_cnp_iv,
            v_cnp_cipher
        ),
        typ => DBMS_CRYPTO.HMAC_SH256,
        key => v_mac_key
    );

    IF v_expected_mac <> v_cnp_mac THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Invalid MAC'
        );
    END IF;

   
    v_plain := DBMS_CRYPTO.DECRYPT(
        src => v_cnp_cipher,
        typ => v_operation,
        key => v_aes_key,
        iv  => v_cnp_iv
    );

    DBMS_OUTPUT.PUT_LINE(
        'Descypted CNP: ' ||
        UTL_I18N.RAW_TO_CHAR(v_plain, 'AL32UTF8')
    );

EXCEPTION
    WHEN OTHERS THEN
        IF UTL_FILE.IS_OPEN(v_file) THEN
            UTL_FILE.FCLOSE(v_file);
        END IF;
        RAISE;
END;

BEGIN
    DECRYPT_PATIENT(1);
END;

SELECT * FROM PATIENT p ;

CREATE OR REPLACE PROCEDURE INSERT_PATIENT(v_cnp IN VARCHAR2, v_address IN VARCHAR2 )
as
    v_file          UTL_FILE.FILE_TYPE;
    v_master_hex    VARCHAR2(200);
    v_master_key    RAW(64);

    v_row_key       RAW(64);
    v_hybrid_key    RAW(64);
    v_aes_key       RAW(32);
    v_mac_key       RAW(32);

    v_patient_id    NUMBER;

    v_iv            RAW(16);
    v_cipher        RAW(2000);
    v_mac           RAW(32);

    v_operation     PLS_INTEGER :=
        DBMS_CRYPTO.ENCRYPT_AES256 +
        DBMS_CRYPTO.PAD_PKCS5 +
        DBMS_CRYPTO.CHAIN_CBC;

   
BEGIN

    v_file := UTL_FILE.FOPEN(
        'MEDICAL_KEY_DIR',
        'medical_keys_master.hex',
        'R'
    );

    UTL_FILE.GET_LINE(v_file, v_master_hex);
    UTL_FILE.FCLOSE(v_file);

    v_master_key := HEXTORAW(TRIM(v_master_hex));

   
    INSERT INTO PATIENT (
        NAME,
        SURNAME,
        CNP,
        PHONE_NUMBER,
        ADDRESS
    )
    VALUES (
        'Ion',
        'Popescu',
        v_cnp,
        '0712345678',
        v_address
    )
    RETURNING ID INTO v_patient_id;

   
    v_row_key := DBMS_CRYPTO.RANDOMBYTES(64);

    INSERT INTO PATIENT_CRYPTO_KEYS (
        PATIENT_ID,
        ROW_KEY
    )
    VALUES (
        v_patient_id,
        v_row_key
    );

    
    v_hybrid_key := UTL_RAW.BIT_XOR(
        v_master_key,
        v_row_key
    );

    v_aes_key := UTL_RAW.SUBSTR(v_hybrid_key, 1, 32);
    v_mac_key := UTL_RAW.SUBSTR(v_hybrid_key, 33, 32);

   
    v_iv := DBMS_CRYPTO.RANDOMBYTES(16);

    v_cipher := DBMS_CRYPTO.ENCRYPT(
        src => UTL_I18N.STRING_TO_RAW(v_cnp, 'AL32UTF8'),
        typ => v_operation,
        key => v_aes_key,
        iv  => v_iv
    );

    v_mac := DBMS_CRYPTO.MAC(
        src => UTL_RAW.CONCAT(v_iv, v_cipher),
        typ => DBMS_CRYPTO.HMAC_SH256,
        key => v_mac_key
    );

    UPDATE PATIENT
    SET
        CNP_CIPHER = v_cipher,
        CNP_IV = v_iv,
        CNP_MAC = v_mac
    WHERE ID = v_patient_id;

  
    v_iv := DBMS_CRYPTO.RANDOMBYTES(16);

    v_cipher := DBMS_CRYPTO.ENCRYPT(
        src => UTL_I18N.STRING_TO_RAW(v_address, 'AL32UTF8'),
        typ => v_operation,
        key => v_aes_key,
        iv  => v_iv
    );

    v_mac := DBMS_CRYPTO.MAC(
        src => UTL_RAW.CONCAT(v_iv, v_cipher),
        typ => DBMS_CRYPTO.HMAC_SH256,
        key => v_mac_key
    );

    UPDATE PATIENT
    SET
        ADDRESS_CIPHER = v_cipher,
        ADDRESS_IV = v_iv,
        ADDRESS_MAC = v_mac
    WHERE ID = v_patient_id;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE(
        'Patient inserted with encrypted CNP and address,  ID = ' || v_patient_id
    );

EXCEPTION
    WHEN OTHERS THEN
        IF UTL_FILE.IS_OPEN(v_file) THEN
            UTL_FILE.FCLOSE(v_file);
        END IF;

        ROLLBACK;
        RAISE;
END;

BEGIN 
	INSERT_PATIENT('1234567890999', 'str test');
END;



SELECT * FROM PATIENT p ;
